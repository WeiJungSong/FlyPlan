#!/usr/bin/env python3
"""X-40 v5.17 (rev2) On-Board Companion Stall Warning -> DJI Goggles N3 OSD (Raspberry Pi Zero 2 W on UART4 MAVLink2).

Hardening verified by full-flight simulation:
  1. 0.5 m/s hysteresis on STALL and LOW_SPD transitions -> eliminates threshold-chatter OSD flooding.
  2. Pitot-zero / ARSPD_USE=0 airborne fault detection (gspd >= 8.0 and aspd < 2.0 -> ASPD FAULT/OFF instead of false STALL).
  3. Rate-limited MAVLink STATUSTEXT (STALL 2 s, LOW_SPD 3 s, NO_ASPD / ASPD_FAULT 5 s) + FENCE_STATUS priority
     (suppresses LOW_SPD while FC is actively breaching a fence; STALL CRITICAL always breaks through).
  4. Automatic UART/heartbeat reconnect loop so boot order or serial glitches never crash the daemon.

Requirements on Raspberry Pi Zero 2 W:
  pip install pymavlink pyserial
Usage:
  python3 x40_pi_stall_osd.py --port /dev/serial0 --baud 921600 [--vs1g 11.0 --vmin 13.5]
  python3 x40_pi_stall_osd.py --selftest
"""
import argparse, csv, math, sys, time

MAV_SEVERITY_CRITICAL = 2
MAV_SEVERITY_WARNING = 4
MAV_SEVERITY_INFO = 6

REPEAT_INTERVALS = {
    'STALL': 2.0,
    'LOW_SPD': 3.0,
    'NO_ASPD': 5.0,
    'ASPD_FAULT': 5.0,
}

def compute_stall_alert(armed, aspd, gspd, roll_deg, aspd_age_s, att_age_s,
                        vs1g=11.0, vmin=13.5, stale_s=2.0, ground_spd=5.0,
                        prev_state=None, hyst=0.5):
    """Returns (state, vwarn_mps, severity, osd_text_or_None).
    Uses hysteresis (default 0.5 m/s) to prevent rapid OK <-> LOW_SPD <-> STALL chatter.
    """
    if not armed:
        return 'DISARMED', None, None, None
    if aspd is None or aspd_age_s > stale_s:
        return 'NO_ASPD', None, MAV_SEVERITY_WARNING, 'NO AIRSPEED DATA'
    if aspd < ground_spd and (gspd is None or gspd < ground_spd):
        return 'ON_GROUND', None, None, None
    # Airborne pitot-zero / ARSPD_USE=0 guard: flying >= 8 m/s groundspeed with < 2 m/s airspeed is a sensor/config fault
    if gspd is not None and gspd >= 8.0 and aspd < 2.0:
        return 'ASPD_FAULT', None, MAV_SEVERITY_WARNING, 'ASPD FAULT/OFF (CHECK PITOT)'

    bank = min(abs(roll_deg), 75.0) if (roll_deg is not None and att_age_s <= stale_s) else 0.0
    vwarn = 1.1 * vs1g / math.sqrt(math.cos(math.radians(bank)))
    stall_exit = vwarn + hyst if prev_state == 'STALL' else vwarn
    low_exit = vmin + hyst if prev_state in ('LOW_SPD', 'STALL') else vmin

    if aspd < stall_exit:
        return 'STALL', vwarn, MAV_SEVERITY_CRITICAL, f'STALL {aspd:.1f}<{vwarn:.1f} NOSE DN LVL PWR'
    if aspd < low_exit:
        return 'LOW_SPD', vwarn, MAV_SEVERITY_WARNING, f'LOW SPD {aspd:.1f}m/s (BK {bank:.0f})'
    return 'OK', vwarn, None, None

class AlertScheduler:
    """Rate-limits STATUSTEXT pushes so OSD1_MESSAGE and CRSF 0xF1 queue are never flooded."""
    def __init__(self, min_non_crit_gap=1.0):
        self.last_state = None
        self.last_tx = -1e9
        self.min_non_crit_gap = min_non_crit_gap

    def decide_push(self, now, state, sev, txt, fence_breaching=False):
        out = None
        if state == 'OK' and self.last_state == 'STALL':
            out = (MAV_SEVERITY_INFO, 'STALL CLEARED')
            self.last_tx = now
        elif txt is not None:
            if fence_breaching and state == 'LOW_SPD':
                out = None
            else:
                interval = REPEAT_INTERVALS.get(state, 3.0)
                state_changed = (state != self.last_state)
                if state == 'STALL':
                    if state_changed or (now - self.last_tx) >= interval:
                        out = (sev, txt); self.last_tx = now
                else:
                    if (state_changed and (now - self.last_tx) >= self.min_non_crit_gap) or (now - self.last_tx) >= interval:
                        out = (sev, txt); self.last_tx = now
        self.last_state = state
        return out

def selftest():
    ok = True
    cases = [
        ('disarmed',   dict(armed=False, aspd=0.0,  gspd=0.0,  roll_deg=0.0,  aspd_age_s=0.1, att_age_s=0.1), 'DISARMED',   None),
        ('on_ground',  dict(armed=True,  aspd=2.0,  gspd=1.5,  roll_deg=0.0,  aspd_age_s=0.1, att_age_s=0.1), 'ON_GROUND',  None),
        ('aspd_fault', dict(armed=True,  aspd=0.0,  gspd=16.0, roll_deg=10.0, aspd_age_s=0.1, att_age_s=0.1), 'ASPD_FAULT', MAV_SEVERITY_WARNING),
        ('stale_aspd', dict(armed=True,  aspd=16.0, gspd=16.0, roll_deg=0.0,  aspd_age_s=2.5, att_age_s=0.1), 'NO_ASPD',    MAV_SEVERITY_WARNING),
        ('cruise_ok',  dict(armed=True,  aspd=16.2, gspd=15.8, roll_deg=25.0, aspd_age_s=0.1, att_age_s=0.1), 'OK',         None),
        ('low_speed',  dict(armed=True,  aspd=13.2, gspd=13.0, roll_deg=10.0, aspd_age_s=0.1, att_age_s=0.1), 'LOW_SPD',    MAV_SEVERITY_WARNING),
        ('bank_stall', dict(armed=True,  aspd=14.2, gspd=14.0, roll_deg=50.0, aspd_age_s=0.1, att_age_s=0.1), 'STALL',      MAV_SEVERITY_CRITICAL),
    ]
    for name, kw, want_state, want_sev in cases:
        state, vw, sev, txt = compute_stall_alert(**kw)
        good = (state == want_state and sev == want_sev and (txt is None or len(txt) <= 50))
        ok &= good
        print(f'{name:11s} -> state={state:10s} vw={str(round(vw,2)) if vw else "-":>5s} sev={str(sev):>4s} txt={txt!r} {"OK" if good else "FAIL"}')

    # Hysteresis chatter stress test: 10 s oscillating 13.45 <-> 13.55 m/s at 2 Hz
    sched = AlertScheduler(); prev = None; pushes = 0
    for step in range(200):
        t = step * 0.05
        aspd = 13.45 if (int(t * 2) % 2 == 0) else 13.55
        state, vw, sev, txt = compute_stall_alert(True, aspd, 13.5, 5.0, 0.05, 0.05, prev_state=prev)
        prev = state
        if sched.decide_push(t, state, sev, txt, False) is not None:
            pushes += 1
    hyst_ok = (pushes <= 4)
    ok &= hyst_ok
    print(f'hysteresis chatter test (10 s @ 2 Hz): {pushes} pushes (<=4) ->', 'OK' if hyst_ok else 'FAIL')

    # Scheduler priority & recovery checks
    sched2 = AlertScheduler()
    p1 = sched2.decide_push(10.0, 'LOW_SPD', MAV_SEVERITY_WARNING, 'LOW SPD 13.2', fence_breaching=True)
    p2 = sched2.decide_push(10.5, 'LOW_SPD', MAV_SEVERITY_WARNING, 'LOW SPD 13.2', fence_breaching=False)
    p3 = sched2.decide_push(11.0, 'LOW_SPD', MAV_SEVERITY_WARNING, 'LOW SPD 13.2', fence_breaching=False)
    p4 = sched2.decide_push(11.2, 'STALL', MAV_SEVERITY_CRITICAL, 'STALL 14.2<15.1', fence_breaching=True)
    p5 = sched2.decide_push(12.0, 'STALL', MAV_SEVERITY_CRITICAL, 'STALL 14.2<15.1', fence_breaching=True)
    p6 = sched2.decide_push(13.3, 'STALL', MAV_SEVERITY_CRITICAL, 'STALL 14.2<15.1', fence_breaching=True)
    p7 = sched2.decide_push(14.0, 'OK', None, None, fence_breaching=False)
    sched_ok = (p1 is None and p2 is not None and p3 is None and p4 is not None and p5 is None and p6 is not None
                and p7 == (MAV_SEVERITY_INFO, 'STALL CLEARED'))
    ok &= sched_ok
    print('scheduler priority & recovery checks:', 'OK' if sched_ok else 'FAIL')
    return ok

def connect_mav(port, baud):
    from pymavlink import mavutil
    while True:
        try:
            mav = mavutil.mavlink_connection(port, baud=baud, source_system=1, source_component=191)
            hb = mav.wait_heartbeat(timeout=5)
            if hb is None:
                try: mav.close()
                except Exception: pass
                continue
            for msg_id, hz in ((74, 10), (30, 10), (162, 2)):
                mav.mav.command_long_send(
                    mav.target_system, mav.target_component,
                    mavutil.mavlink.MAV_CMD_SET_MESSAGE_INTERVAL,
                    0, msg_id, int(1e6 / hz), 0, 0, 0, 0, 0
                )
            return mav
        except KeyboardInterrupt:
            raise
        except Exception:
            time.sleep(1.0)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', default='/dev/serial0')
    ap.add_argument('--baud', type=int, default=921600)
    ap.add_argument('--vs1g', type=float, default=11.0)
    ap.add_argument('--vmin', type=float, default=13.5)
    ap.add_argument('--log', default='/home/pi/x40_pi_stall_log.csv')
    ap.add_argument('--selftest', action='store_true')
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if selftest() else 1)

    from pymavlink import mavutil
    mav = None
    armed = False; aspd = None; gspd = None; roll_deg = 0.0; fence_breaching = False
    t_aspd = 0.0; t_att = 0.0; last_log = 0.0; prev_state = None
    sched = AlertScheduler()

    with open(a.log, 'w', newline='', encoding='utf-8') as fh:
        wr = csv.writer(fh)
        wr.writerow(['t', 'armed', 'aspd', 'gspd', 'roll_deg', 'vwarn', 'fence_breach', 'state', 'osd_text'])
        fh.flush()
        try:
            while True:
                if mav is None:
                    mav = connect_mav(a.port, a.baud)
                try:
                    msg = mav.recv_match(blocking=True, timeout=0.2)
                except Exception:
                    try: mav.close()
                    except Exception: pass
                    mav = None; continue
                now = time.time()
                if msg is not None:
                    mtype = msg.get_type()
                    if mtype == 'HEARTBEAT' and msg.get_srcSystem() == mav.target_system:
                        armed = bool(msg.base_mode & mavutil.mavlink.MAV_MODE_FLAG_SAFETY_ARMED)
                    elif mtype == 'VFR_HUD':
                        aspd = float(msg.airspeed); gspd = float(msg.groundspeed); t_aspd = now
                    elif mtype == 'ATTITUDE':
                        roll_deg = math.degrees(float(msg.roll)); t_att = now
                    elif mtype == 'FENCE_STATUS':
                        fence_breaching = bool(msg.breach_status)

                state, vw, sev, txt = compute_stall_alert(
                    armed, aspd, gspd, roll_deg, now - t_aspd, now - t_att,
                    a.vs1g, a.vmin, prev_state=prev_state
                )
                prev_state = state
                pushed = sched.decide_push(now, state, sev, txt, fence_breaching)
                if pushed is not None:
                    try:
                        mav.mav.statustext_send(pushed[0], pushed[1].encode('ascii', 'ignore')[:50])
                    except Exception:
                        try: mav.close()
                        except Exception: pass
                        mav = None; continue
                if pushed is not None or (armed and now - last_log >= 0.5):
                    wr.writerow([round(now, 2), int(armed),
                                 round(aspd, 2) if aspd is not None else None,
                                 round(gspd, 2) if gspd is not None else None,
                                 round(roll_deg, 1), round(vw, 2) if vw else None,
                                 int(fence_breaching), state, pushed[1] if pushed else ''])
                    fh.flush(); last_log = now
        except KeyboardInterrupt:
            pass
        finally:
            if mav is not None:
                try: mav.close()
                except Exception: pass

if __name__ == '__main__':
    main()
