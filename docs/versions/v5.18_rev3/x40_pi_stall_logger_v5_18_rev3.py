#!/usr/bin/env python3
"""X-40 v5.18 rev3 on-board companion: stall / overspeed / airspeed-fault monitor + crash-analysis logger
(Raspberry Pi Zero 2 W on FC UART4, MAVLink2, 921600 baud).

rev3 (APC 7x5E/7x5EP counter-rotating props): overspeed states added. ArduPlane applies AIRSPEED_MAX only in
auto-throttle modes; in MANUAL / FBWA the faster props can exceed the verified 26 m/s envelope. FAST >= 24 m/s
(warning), OVERSPEED >= 26 m/s (critical, exit < 25.5 m/s) are written to the FC log and to the CSV; the
pilot-facing alert is the radio script x40st3.lua. Selftest covers the new states. Otherwise as v5.18.

v5.18 corrections to v5.17 x40_pi_stall_osd.py (all verified by x40_v5_18_sw_sim.py):
  R1. Role corrected. ArduPilot's GCS_MAVLINK::handle_statustext() only writes an incoming STATUSTEXT
      to the FC dataflash log ("SRC=1/191: ..."). It is NOT passed to AP_Notify, so it never reaches the
      DJI O4 / N3 OSD MESSAGE panel, and it is NOT queued for CRSF passthrough. F405 boards cannot run Lua.
      The pilot-facing stall alert therefore runs on the radio (x40stl.lua; rev3 x40st3.lua, haptic + tones) and on
      the ground station; this script annotates the FC log and keeps an independent crash log.
  R2. Airborne gate no longer trusts EXTENDED_SYS_STATE.landed_state. ArduPlane reports IN_AIR / TAKEOFF /
      LANDING whenever is_flying() is true, and is_flying() is true while armed as soon as GPS ground speed
      >= 1.5 m/s (MIN_GROUNDSPEED 0) - i.e. during the takeoff roll - and after landing until airspeed has
      been below 0.75*AIRSPEED_MIN for ~2.8 s. v5.17 therefore raised STALL CRITICAL on the takeoff roll and
      the landing rollout. v5.18 uses an EKF relative-altitude liftoff latch plus a rollout signature
      (low height, level attitude, no vertical speed). landed_state ON_GROUND is still honoured.
  R3. Log file is never overwritten: one numbered CSV per boot (x40_log_0001.csv, ...), fsync every 2 s,
      so the file of a crashed flight survives the power-cycle that follows.
  R4. Message intervals are re-requested whenever data goes stale while the FC heartbeat is present
      (FC reboot / brown-out), HEARTBEAT is taken only from the autopilot component, and all timing uses
      time.monotonic().

Requirements on the Pi:  pip install pymavlink pyserial
  /boot/firmware/config.txt: enable_uart=1, dtoverlay=disable-bt  (PL011 on GPIO14/15 for 921600 baud)
Usage:
  python3 x40_pi_stall_logger_v5_18_rev3.py --port /dev/serial0 --baud 921600 [--vs1g 11.0 --vmin 13.5 --vmax 26]
  python3 x40_pi_stall_logger_v5_18_rev3.py --selftest
"""
import argparse, csv, math, os, sys, time

MAV_SEVERITY_CRITICAL = 2
MAV_SEVERITY_WARNING = 4
MAV_SEVERITY_INFO = 6
LANDED_STATE_ON_GROUND = 1
MAV_COMP_ID_AUTOPILOT1 = 1
MAV_TYPE_GCS = 6

REPEAT_S = {'STALL': 2.0, 'LOW_SPD': 4.0, 'NO_ASPD': 5.0, 'ASPD_FAULT': 5.0, 'OVERSPEED': 2.0, 'FAST': 4.0}


class AirborneLatch:
    """Liftoff / touchdown detection that does not depend on ArduPlane's speed-based landed_state.

    h_ref is the EKF relative altitude of the ground, captured at arming and at every touchdown, so baro
    drift during a flight does not move the thresholds of the next takeoff.
    airborne  <- rel_alt >= h_ref + 3.0 m, or (no height data) aspd >= vmin with pitch >= 6 deg and
                 climb >= 1 m/s for 1 s.
    on ground <- disarmed, landed_state == ON_GROUND, both speeds < 5 m/s, rel_alt < h_ref + 1.5 m for 0.3 s,
                 or the rollout signature for 0.4 s: rel_alt < h_ref + 4 m, |climb| < 0.7 m/s,
                 1.5 <= pitch <= 7.5 deg, |roll| < 4 deg, and (throttle <= 20 % or decelerating > 0.8 m/s2).
    """
    def __init__(self, up_m=3.0, down_m=1.5, sig_alt_m=4.0, vmin=13.5, ground_spd=5.0):
        self.up_m, self.down_m, self.sig_alt_m = up_m, down_m, sig_alt_m
        self.vmin, self.ground_spd = vmin, ground_spd
        self.in_air = False; self.h_ref = None; self._armed = False
        self._t_low = None; self._t_sig = None; self._t_climb = None
        self._v_hist = []; self._h_hist = []

    def _decel(self, now, gspd):
        if gspd is None:
            return False
        self._v_hist.append((now, gspd)); self._v_hist = [x for x in self._v_hist if now - x[0] <= 0.6]
        if len(self._v_hist) < 3 or now - self._v_hist[0][0] < 0.4:
            return False
        return (self._v_hist[-1][1] - self._v_hist[0][1]) / (self._v_hist[-1][0] - self._v_hist[0][0]) < -0.8

    def update(self, now, armed, aspd, gspd, rel_alt, climb, pitch, roll, landed_state=None, throttle=None):
        if not armed:
            self.in_air = False; self._armed = False; self.h_ref = None
            self._t_low = self._t_sig = self._t_climb = None
            return False
        if not self._armed:
            self._armed = True; self.h_ref = rel_alt if rel_alt is not None else 0.0
        if self.h_ref is None and rel_alt is not None:
            self.h_ref = rel_alt
        h = None if rel_alt is None else rel_alt - (self.h_ref or 0.0)
        decel = self._decel(now, gspd)
        if landed_state == LANDED_STATE_ON_GROUND:
            if self.in_air and rel_alt is not None:
                self.h_ref = rel_alt
            self.in_air = False; self._t_low = self._t_sig = None
            return False
        slow = (gspd is not None and gspd < self.ground_spd) and (aspd is None or aspd < self.ground_spd)
        if not self.in_air:
            if h is not None and h >= self.up_m and not slow:
                self.in_air = True
            elif h is None and aspd is not None and aspd >= self.vmin and pitch is not None \
                    and pitch >= 6.0 and climb is not None and climb >= 1.0:
                self._t_climb = self._t_climb if self._t_climb is not None else now
                if now - self._t_climb >= 1.0:
                    self.in_air = True
            else:
                self._t_climb = None
            if self.in_air:
                self._t_low = self._t_sig = None; self._h_hist = []
            return self.in_air
        # airborne: look for touchdown / rollout
        if rel_alt is not None:
            self._h_hist.append((now, rel_alt)); self._h_hist = [x for x in self._h_hist if now - x[0] <= 1.0]
        def touchdown():
            self.in_air = False
            if self._h_hist:
                self.h_ref = sum(x[1] for x in self._h_hist) / len(self._h_hist)
            self._t_low = self._t_sig = None
        if slow:
            touchdown(); return False
        if h is not None and h < self.down_m:
            self._t_low = self._t_low if self._t_low is not None else now
        else:
            self._t_low = None
        sig = (h is None or h < self.sig_alt_m) and climb is not None and abs(climb) < 0.7 \
            and pitch is not None and 1.5 <= pitch <= 7.5 and roll is not None and abs(roll) < 4.0 \
            and ((throttle is not None and throttle <= 20) or decel)
        if sig:
            self._t_sig = self._t_sig if self._t_sig is not None else now
        else:
            self._t_sig = None
        if (self._t_low is not None and now - self._t_low >= 0.3) or \
           (self._t_sig is not None and now - self._t_sig >= 0.4):
            touchdown()
        return self.in_air


def stall_state(armed, in_air, aspd, gspd, roll, aspd_age, att_age, vs1g=11.0, vmin=13.5,
                stale=2.0, ground_spd=5.0, prev=None, hyst=0.5, vfast=24.0, vmax=26.0):
    """Returns (state, vwarn, severity, text<=50 chars)."""
    if not armed:
        return 'DISARMED', None, None, None
    if aspd is None or aspd_age > stale:
        return 'NO_ASPD', None, MAV_SEVERITY_WARNING, 'NO AIRSPEED DATA'
    if aspd < ground_spd and (gspd is None or gspd < ground_spd):
        return 'ON_GROUND', None, None, None
    if gspd is not None and gspd >= 6.0 and aspd < 2.0:
        return 'ASPD_FAULT', None, MAV_SEVERITY_WARNING, 'ASPD FAULT/OFF (CHECK PITOT)'
    if not in_air:
        return 'GROUND_ROLL', None, None, None
    bank = min(abs(roll), 75.0) if (roll is not None and att_age <= stale) else 0.0
    vwarn = 1.1 * vs1g / math.sqrt(math.cos(math.radians(bank)))
    stall_exit = vwarn + hyst if prev == 'STALL' else vwarn
    low_exit = vmin + hyst if prev in ('LOW_SPD', 'STALL') else vmin
    if aspd < stall_exit:
        return 'STALL', vwarn, MAV_SEVERITY_CRITICAL, f'STALL {aspd:.1f}<{vwarn:.1f} NOSE DN LVL PWR'
    if aspd < low_exit:
        return 'LOW_SPD', vwarn, MAV_SEVERITY_WARNING, f'LOW SPD {aspd:.1f}m/s (BK {bank:.0f})'
    ovs_exit = vmax - hyst if prev == 'OVERSPEED' else vmax
    fast_exit = vfast - hyst if prev in ('FAST', 'OVERSPEED') else vfast
    if aspd >= ovs_exit:
        return 'OVERSPEED', vwarn, MAV_SEVERITY_CRITICAL, f'OVERSPEED {aspd:.1f}>{vmax:.0f} THR DN PITCH UP'
    if aspd >= fast_exit:
        return 'FAST', vwarn, MAV_SEVERITY_WARNING, f'FAST {aspd:.1f}m/s (MAX {vmax:.0f})'
    return 'OK', vwarn, None, None


class AlertScheduler:
    """Rate-limits log annotations; one STALL CLEARED per stall episode; LOW_SPD muted during a fence breach."""
    def __init__(self, min_gap=1.0):
        self.last_state = None; self.in_stall = False; self.last_tx = -1e9; self.min_gap = min_gap

    def decide(self, now, state, sev, txt, fence_breach=False):
        if state == 'STALL':
            self.in_stall = True
        if self.in_stall and state in ('OK', 'ON_GROUND', 'DISARMED', 'GROUND_ROLL', 'LOW_SPD'):
            if state != 'LOW_SPD':
                self.in_stall = False; self.last_state = state; self.last_tx = now
                return (MAV_SEVERITY_INFO, 'STALL CLEARED')
        if txt is None:
            self.last_state = state
            return None
        if fence_breach and state == 'LOW_SPD':
            return None
        changed = state != self.last_state
        due = (now - self.last_tx) >= REPEAT_S.get(state, 3.0)
        if state == 'STALL':
            ok = changed or due
        else:
            ok = (changed and (now - self.last_tx) >= self.min_gap) or due
        if ok:
            self.last_tx = now; self.last_state = state
            return (sev, txt)
        return None


def next_log_path(directory):
    os.makedirs(directory, exist_ok=True)
    n = 1
    for f in os.listdir(directory):
        if f.startswith('x40_log_') and f.endswith('.csv'):
            try:
                n = max(n, int(f[8:12]) + 1)
            except ValueError:
                pass
    return os.path.join(directory, f'x40_log_{n:04d}.csv')


def selftest():
    ok = True
    L = AirborneLatch()
    # takeoff roll: armed, gspd 9, rel_alt 0.3, landed_state IN_AIR (ArduPlane) -> must stay on ground
    for k in range(30):
        L.update(k * 0.1, True, 9.0, 9.0, 0.3, 0.0, 4.0, 0.0, 2)
    ok &= (L.in_air is False)
    st = stall_state(True, L.in_air, 9.0, 9.0, 0.0, 0.1, 0.1)[0]
    ok &= (st == 'GROUND_ROLL')
    # climb out -> airborne
    L.update(5.0, True, 14.5, 14.5, 3.6, 2.5, 9.0, 0.0, 2, 65); ok &= L.in_air
    ok &= (stall_state(True, True, 11.5, 11.5, 0.0, 0.1, 0.1)[0] == 'STALL')
    ok &= (stall_state(True, True, 14.2, 14.0, 50.0, 0.1, 0.1)[0] == 'STALL')
    ok &= (stall_state(True, True, 13.2, 13.0, 10.0, 0.1, 0.1)[0] == 'LOW_SPD')
    ok &= (stall_state(True, True, 16.0, 16.0, 30.0, 0.1, 0.1)[0] == 'OK')
    ok &= (stall_state(True, False, 0.0, 6.5, 0.0, 0.1, 0.1)[0] == 'ASPD_FAULT')
    ok &= (stall_state(True, True, 16.0, 16.0, 0.0, 2.5, 0.1)[0] == 'NO_ASPD')
    # rev3 overspeed: thresholds, hysteresis, never on the ground roll
    ok &= (stall_state(True, True, 23.9, 23.9, 0.0, 0.1, 0.1)[0] == 'OK')
    ok &= (stall_state(True, True, 24.0, 24.0, 0.0, 0.1, 0.1)[0] == 'FAST')
    ok &= (stall_state(True, True, 26.0, 26.0, 0.0, 0.1, 0.1)[0] == 'OVERSPEED')
    ok &= (stall_state(True, True, 25.7, 25.7, 0.0, 0.1, 0.1, prev='OVERSPEED')[0] == 'OVERSPEED')
    ok &= (stall_state(True, True, 25.4, 25.4, 0.0, 0.1, 0.1, prev='OVERSPEED')[0] == 'FAST')
    ok &= (stall_state(True, True, 23.6, 23.6, 0.0, 0.1, 0.1, prev='FAST')[0] == 'FAST')
    ok &= (stall_state(True, True, 23.4, 23.4, 0.0, 0.1, 0.1, prev='FAST')[0] == 'OK')
    ok &= (stall_state(True, False, 27.0, 27.0, 0.0, 0.1, 0.1)[0] == 'GROUND_ROLL')
    # rollout with baro reading +2.2 m after touchdown: signature must unlatch within 1.6 s
    t0 = 100.0
    for k in range(20):
        L.update(t0 + k * 0.1, True, 11.0, 11.0, 2.2, 0.1, 4.0, 0.5, 2, 0)
    ok &= (L.in_air is False)
    S = AlertScheduler(); seq = [(0, 'STALL'), (0.5, 'STALL'), (2.1, 'STALL'), (3, 'LOW_SPD'), (4, 'OK')]
    out = [S.decide(t, s, 2 if s == 'STALL' else 4, s, False) for t, s in seq]
    ok &= (out[0] is not None and out[1] is None and out[2] is not None and out[4] == (MAV_SEVERITY_INFO, 'STALL CLEARED'))
    print('selftest', 'OK' if ok else 'FAIL')
    return ok


def request_streams(mav, mavutil):
    # 74 VFR_HUD 10 Hz, 30 ATTITUDE 10 Hz, 162 FENCE_STATUS 2 Hz, 33 GLOBAL_POSITION_INT 5 Hz, 245 EXTENDED_SYS_STATE 2 Hz
    for msg_id, hz in ((74, 10), (30, 10), (162, 2), (33, 5), (245, 2)):
        mav.mav.command_long_send(mav.target_system, mav.target_component,
                                  mavutil.mavlink.MAV_CMD_SET_MESSAGE_INTERVAL, 0, msg_id, int(1e6 / hz), 0, 0, 0, 0, 0)


def connect(port, baud):
    from pymavlink import mavutil
    while True:
        try:
            mav = mavutil.mavlink_connection(port, baud=baud, source_system=1, source_component=191)
            if mav.wait_heartbeat(timeout=5) is None:
                mav.close(); continue
            request_streams(mav, mavutil)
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
    ap.add_argument('--vfast', type=float, default=24.0)
    ap.add_argument('--vmax', type=float, default=26.0, help='AIRSPEED_MAX')
    ap.add_argument('--logdir', default='/home/pi/x40_logs')
    ap.add_argument('--selftest', action='store_true')
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if selftest() else 1)
    from pymavlink import mavutil
    mav = None; armed = False; aspd = gspd = climb = thr = None; roll = pitch = None; rel_alt = None
    landed = None; fence = False; t_aspd = t_att = 0.0; t_hb = 0.0; t_req = 0.0
    prev = None; latch = AirborneLatch(vmin=a.vmin); sched = AlertScheduler()
    path = next_log_path(a.logdir); last_log = 0.0; last_sync = 0.0
    with open(path, 'w', newline='', encoding='utf-8') as fh:
        wr = csv.writer(fh)
        wr.writerow(['t_mono', 'armed', 'in_air', 'rel_alt', 'aspd', 'gspd', 'climb', 'throttle', 'roll', 'pitch',
                     'landed_state', 'fence_breach', 'vwarn', 'state', 'note'])
        try:
            while True:
                if mav is None:
                    mav = connect(a.port, a.baud); t_req = time.monotonic()
                try:
                    msg = mav.recv_match(blocking=True, timeout=0.2)
                except Exception:
                    try: mav.close()
                    except Exception: pass
                    mav = None; continue
                now = time.monotonic()
                if msg is not None:
                    mt = msg.get_type()
                    if mt == 'HEARTBEAT':
                        if msg.get_srcSystem() == mav.target_system and msg.get_srcComponent() == MAV_COMP_ID_AUTOPILOT1 \
                                and msg.type != MAV_TYPE_GCS:
                            armed = bool(msg.base_mode & mavutil.mavlink.MAV_MODE_FLAG_SAFETY_ARMED); t_hb = now
                    elif mt == 'VFR_HUD':
                        aspd = float(msg.airspeed); gspd = float(msg.groundspeed); climb = float(msg.climb)
                        thr = float(msg.throttle); t_aspd = now
                    elif mt == 'ATTITUDE':
                        roll = math.degrees(msg.roll); pitch = math.degrees(msg.pitch); t_att = now
                    elif mt == 'FENCE_STATUS':
                        fence = bool(msg.breach_status)
                    elif mt == 'GLOBAL_POSITION_INT':
                        rel_alt = msg.relative_alt / 1000.0
                    elif mt == 'EXTENDED_SYS_STATE':
                        landed = int(msg.landed_state)
                # FC alive but streams stale (reboot / brown-out): re-request, at most every 3 s
                if now - t_hb < 2.0 and now - t_aspd > 2.0 and now - t_req > 3.0:
                    try: request_streams(mav, mavutil)
                    except Exception: pass
                    t_req = now
                in_air = latch.update(now, armed, aspd, gspd, rel_alt, climb, pitch, roll, landed, thr)
                state, vw, sev, txt = stall_state(armed, in_air, aspd, gspd, roll, now - t_aspd, now - t_att,
                                                  a.vs1g, a.vmin, prev=prev, vfast=a.vfast, vmax=a.vmax)
                prev = state
                push = sched.decide(now, state, sev, txt, fence)
                if push is not None:
                    try:   # lands in the FC dataflash log as "SRC=1/191: <text>" (not shown on the OSD)
                        mav.mav.statustext_send(push[0], push[1].encode('ascii', 'ignore')[:50])
                    except Exception:
                        try: mav.close()
                        except Exception: pass
                        mav = None; continue
                if push is not None or (armed and now - last_log >= 0.2) or (not armed and now - last_log >= 2.0):
                    wr.writerow([round(now, 2), int(armed), int(in_air),
                                 None if rel_alt is None else round(rel_alt, 2),
                                 None if aspd is None else round(aspd, 2), None if gspd is None else round(gspd, 2),
                                 None if climb is None else round(climb, 2), thr,
                                 None if roll is None else round(roll, 1), None if pitch is None else round(pitch, 1),
                                 landed, int(fence), None if vw is None else round(vw, 2), state,
                                 push[1] if push else ''])
                    last_log = now
                    if now - last_sync >= 2.0:
                        fh.flush(); os.fsync(fh.fileno()); last_sync = now
        except KeyboardInterrupt:
            pass
        finally:
            fh.flush()
            if mav is not None:
                try: mav.close()
                except Exception: pass


if __name__ == '__main__':
    main()
