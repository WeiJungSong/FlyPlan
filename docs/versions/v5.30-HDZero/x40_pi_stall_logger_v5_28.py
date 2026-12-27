#!/usr/bin/env python3
"""X-40 v5.23 on-board companion: stall / overspeed / airspeed-fault monitor + crash-analysis logger
(Raspberry Pi Zero 2 W on FC UART4, MAVLink2, 921600 baud).

v5.27 / v5.28: back on board (v5.26 had no place for the Pi); same code
v5.26: thresholds 11 / 13 / 26 / 28 m/s
v5.24: GPS alarm also when no new position arrives for 5 s
v5.25: Wi-Fi and Bluetooth of the Pi are switched off while the aircraft is armed (2.4 GHz, next to the radio receiver) and come back after disarming; --keep-wifi leaves them on
v5.23: SensorWatch: barometer / GPS height difference, GPS faults and a frozen airspeed value are sent as STATUSTEXT (OSD, radio, ground).
v5.21: thresholds 12.0 / 14.0 m/s (AIRSPEED_STALL / AIRSPEED_MIN of v5.21); logic identical to v5.20.
v5.19 fixes on top of v5.18 rev3:
  R5. AlertScheduler: OVERSPEED (CRITICAL) now bypasses min_gap on entry just like STALL, preventing a 2.0 s
      suppression when transitioning FAST -> OVERSPEED within 1.0 s.
  R6. AlertScheduler: steep dive recovery STALL -> FAST / OVERSPEED now clears in_stall immediately without
      blocking the incoming FAST/OVERSPEED alert.
  R7. AirborneLatch: fixed arming-before-GLOBAL_POSITION_INT race (h_ref now remains None until first rel_alt
      arrives instead of locking to 0.0).

Requirements on the Pi:  pip install pymavlink pyserial
  /boot/firmware/config.txt: enable_uart=1, dtoverlay=disable-bt  (PL011 on GPIO14/15 for 921600 baud)
Usage:
  python3 x40_pi_stall_logger_v5_28.py --port /dev/serial0 --baud 921600 [--vs1g 11.0 --vmin 13.0 --vmax 28]
  python3 x40_pi_stall_logger_v5_28.py --selftest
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

    h_ref is the EKF relative altitude of the ground, captured at arming (or on first rel_alt after arming)
    and at every touchdown, so baro drift during a flight does not move the thresholds of the next takeoff.
    """
    def __init__(self, up_m=3.0, down_m=1.5, sig_alt_m=4.0, vmin=13.0, ground_spd=5.0):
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
            self._armed = True; self.h_ref = rel_alt
        if self.h_ref is None and rel_alt is not None:
            self.h_ref = rel_alt
        h = None if (rel_alt is None or self.h_ref is None) else rel_alt - self.h_ref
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


def stall_state(armed, in_air, aspd, gspd, roll, aspd_age, att_age, vs1g=11.0, vmin=13.0,
                stale=2.0, ground_spd=5.0, prev=None, hyst=0.5, vfast=26.0, vmax=28.0):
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


class SensorWatch:
    """v5.23 targets 10, 11, 20, 26: faults that the autopilot does not act on by itself.
    BARO    barometer height and GPS height (both from arming) differ by more than 10 m for 3 s
    GPS     fewer than 6 satellites for 2 s, no 3D fix, no new position for 5 s (v5.24), or two positions further apart than 60 m/s allows
    FROZEN  airspeed value unchanged (within 0.02 m/s) for 5 s in the air; a working sensor is never that steady"""
    TEXT = {'BARO': 'BARO/GPS HGT DIFF: CH9 GPS HEIGHT', 'GPS': 'GPS BAD: FBWA, FLY BY EYE', 'FROZEN': 'ASPD FROZEN: FBWA, KEEP 50% THR'}

    def __init__(self, baro_m=10.0, baro_s=3.0, sats_min=6, sats_s=2.0, jump_ms=60.0, frozen_s=5.0, repeat_s=6.0, lost_s=5.0):
        self.k = (baro_m, baro_s, sats_min, sats_s, jump_ms, frozen_s, repeat_s)
        self.g0 = self.b0 = self.t_baro = self.t_sats = self.pos = None
        self.t_jump = -1e9; self.v = None; self.t_v = None; self.last = {}; self.lost_s = lost_s; self.t_seen = None

    def update(self, now, armed, in_air, rel_alt, gps_alt, sats, lat, lon, aspd, fix=3, new_pos=True):
        bm, bs, sm, ss, jm, fs, rep = self.k; on = []
        if not armed:
            self.g0 = self.b0 = self.t_baro = self.t_sats = self.pos = self.v = self.t_seen = None; return []
        if self.g0 is None and gps_alt is not None and rel_alt is not None and not in_air:
            self.g0, self.b0 = gps_alt, rel_alt
        if in_air and self.g0 is not None and gps_alt is not None and rel_alt is not None:
            d = abs((gps_alt - self.g0) - (rel_alt - self.b0))
            if d > bm: self.t_baro = now if self.t_baro is None else self.t_baro
            elif d < bm - 3: self.t_baro = None
            if self.t_baro is not None and now - self.t_baro >= bs: on.append('BARO')
        if self.t_seen is None or (new_pos and lat is not None): self.t_seen = now
        bad = (sats is not None and sats < sm) or fix < 3
        self.t_sats = (now if self.t_sats is None else self.t_sats) if bad else None
        if lat is not None and new_pos:
            if self.pos is not None and 0.05 < now - self.pos[0] < 3.0:
                r = math.hypot((lat - self.pos[1]) * 111320.0, (lon - self.pos[2]) * 111320.0 * math.cos(math.radians(lat)))
                if r > 15 and r / (now - self.pos[0]) > jm: self.t_jump = now
            self.pos = (now, lat, lon)
        if in_air and ((self.t_sats is not None and now - self.t_sats >= ss) or now - self.t_jump < 6.0 or now - self.t_seen > self.lost_s): on.append('GPS')
        if aspd is not None:
            if self.v is None or abs(aspd - self.v) > 0.02: self.v = aspd; self.t_v = now
            elif in_air and now - self.t_v >= fs: on.append('FROZEN')
        return on

    def due(self, now, on):
        """alerts to speak or send now: at once when new, then every repeat_s"""
        out = [k for k in on if now - self.last.get(k, -1e9) >= self.k[6]]
        for k in out: self.last[k] = now
        return out


class AlertScheduler:
    """Rate-limits log annotations; one STALL CLEARED per stall episode; LOW_SPD muted during a fence breach."""
    def __init__(self, min_gap=1.0):
        self.last_state = None; self.in_stall = False; self.last_tx = -1e9; self.min_gap = min_gap

    def decide(self, now, state, sev, txt, fence_breach=False):
        if state == 'STALL':
            self.in_stall = True
        elif self.in_stall and state in ('FAST', 'OVERSPEED'):
            self.in_stall = False
        elif self.in_stall and state in ('OK', 'ON_GROUND', 'DISARMED', 'GROUND_ROLL'):
            self.in_stall = False; self.last_state = state; self.last_tx = now
            return (MAV_SEVERITY_INFO, 'STALL CLEARED')
        if txt is None:
            self.last_state = state
            return None
        if fence_breach and state == 'LOW_SPD':
            return None
        changed = state != self.last_state
        due = (now - self.last_tx) >= REPEAT_S.get(state, 3.0)
        if state in ('STALL', 'OVERSPEED'):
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
    _ss = globals()['stall_state']; stall_state = lambda *a, **k: _ss(*a, **{**dict(vs1g=12.0, vmin=14.0, vfast=24.0, vmax=26.0), **k})   # logic test with fixed limits
    _al = globals()['AirborneLatch']; AirborneLatch = lambda *a, **k: _al(*a, **{**dict(vmin=14.0), **k})
    ok = True
    L = AirborneLatch()
    # rev3.1 R7: arming before first rel_alt arrives must not lock h_ref to 0.0
    L.update(0.0, True, 0.0, 0.0, None, 0.0, 4.0, 0.0, 1)
    L.update(0.1, True, 8.0, 8.0, 3.2, 0.0, 4.0, 0.0, 2)
    ok &= (L.h_ref == 3.2 and L.in_air is False)
    L.update(0.2, False, 0.0, 0.0, 3.2, 0.0, 4.0, 0.0, 1)
    # takeoff roll: armed, gspd 9, rel_alt 0.3, landed_state IN_AIR (ArduPlane) -> must stay on ground
    for k in range(30):
        L.update(1.0 + k * 0.1, True, 9.0, 9.0, 0.3, 0.0, 4.0, 0.0, 2)
    ok &= (L.in_air is False)
    st = stall_state(True, L.in_air, 9.0, 9.0, 0.0, 0.1, 0.1)[0]
    ok &= (st == 'GROUND_ROLL')
    # climb out -> airborne
    L.update(5.0, True, 14.5, 14.5, 3.6, 2.5, 9.0, 0.0, 2, 65); ok &= L.in_air
    ok &= (stall_state(True, True, 11.5, 11.5, 0.0, 0.1, 0.1)[0] == 'STALL')
    ok &= (stall_state(True, True, 14.2, 14.0, 50.0, 0.1, 0.1)[0] == 'STALL')
    ok &= (stall_state(True, True, 13.7, 13.5, 10.0, 0.1, 0.1)[0] == 'LOW_SPD')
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
    # rev3.1 R5: FAST -> OVERSPEED within 0.3 s must fire OVERSPEED immediately (bypass min_gap)
    S2 = AlertScheduler()
    o_fast = S2.decide(10.0, 'FAST', MAV_SEVERITY_WARNING, 'FAST')
    o_ovs = S2.decide(10.3, 'OVERSPEED', MAV_SEVERITY_CRITICAL, 'OVERSPEED')
    ok &= (o_fast == (MAV_SEVERITY_WARNING, 'FAST') and o_ovs == (MAV_SEVERITY_CRITICAL, 'OVERSPEED'))
    # rev3.1 R6: STALL -> OVERSPEED dive recovery clears in_stall and emits OVERSPEED immediately
    S3 = AlertScheduler()
    S3.decide(20.0, 'STALL', MAV_SEVERITY_CRITICAL, 'STALL')
    o_dive = S3.decide(20.5, 'OVERSPEED', MAV_SEVERITY_CRITICAL, 'OVERSPEED')
    o_ok = S3.decide(22.0, 'OK', None, None)
    ok &= (o_dive == (MAV_SEVERITY_CRITICAL, 'OVERSPEED') and S3.in_stall is False and o_ok is None)
    print('selftest', 'OK' if ok else 'FAIL')
    return ok


def sensor_selftest():
    ok = True
    def run(f, n=600):
        S = SensorWatch(); first = {}
        for i in range(n):
            t = i * 0.1; h = 0.0 if t < 5 else min(30.0, (t - 5) * 5)
            s = dict(armed=t > 1, in_air=h > 3, rel_alt=h, gps_alt=h + 12, sats=14, lat=25.0 + 60 * math.sin(.28 * t) / 111320, lon=121.4 + 60 * math.cos(.28 * t) / 100900,
                     aspd=17 + 0.3 * math.sin(7 * t)); f(s, t)
            for k in S.update(t, **s): first.setdefault(k, t)
        return first
    ok &= run(lambda s, t: None) == {}
    a = run(lambda s, t: s.update(rel_alt=min(s['rel_alt'], 10.0))); ok &= set(a) == {'BARO'} and a['BARO'] < 13
    a = run(lambda s, t: s.update(sats=4) if t > 20 else None); ok &= set(a) == {'GPS'} and 21.9 < a['GPS'] < 22.5
    a = run(lambda s, t: s.update(lat=s['lat'] + 0.0009) if t > 20 else None); ok &= set(a) == {'GPS'} and a['GPS'] < 20.4
    a = run(lambda s, t: s.update(aspd=17.0) if t > 20 else None); ok &= set(a) == {'FROZEN'} and 24.9 < a['FROZEN'] < 25.6
    # v5.24: position frames stop at t = 10 s while the last values (satellites, fix) stay valid
    S = SensorWatch(); t_al = None
    for k in range(400):
        n = k*0.1; r = S.update(n, True, n > 2, 30.0, 40.0, 12, 25.0, 121.0, 17.0 + 0.1*(k % 7), new_pos=n < 10)
        if 'GPS' in r and t_al is None: t_al = n
    ok &= t_al is not None and 14.5 < t_al < 15.6; print('  GPS frames stop at 10.0 s -> alarm at', t_al)
    S = SensorWatch(); ok &= S.due(0, ['GPS']) == ['GPS'] and S.due(3, ['GPS']) == [] and S.due(6.1, ['GPS']) == ['GPS']
    print('sensor selftest', 'OK' if ok else 'FAIL'); return ok


def request_streams(mav, mavutil):
    # 74 VFR_HUD 10 Hz, 30 ATTITUDE 10 Hz, 162 FENCE_STATUS 2 Hz, 33 GLOBAL_POSITION_INT 5 Hz, 245 EXTENDED_SYS_STATE 2 Hz
    for msg_id, hz in ((74, 10), (30, 10), (162, 2), (33, 5), (245, 2), (24, 5)):   # 24 GPS_RAW_INT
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


def radios(off, run=None):
    """v5.25: rfkill block / unblock of Wi-Fi and Bluetooth. Never stops the logger: a missing program or missing rights only give False."""
    import subprocess
    try:
        r = (run or subprocess.run)(['rfkill', 'block' if off else 'unblock', 'all'], timeout=2, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return r.returncode == 0
    except Exception:
        return False


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', default='/dev/serial0')
    ap.add_argument('--baud', type=int, default=921600)
    ap.add_argument('--vs1g', type=float, default=11.0)
    ap.add_argument('--vmin', type=float, default=13.0)
    ap.add_argument('--vfast', type=float, default=26.0)
    ap.add_argument('--vmax', type=float, default=28.0, help='AIRSPEED_MAX')
    ap.add_argument('--logdir', default='/home/pi/x40_logs')
    ap.add_argument('--selftest', action='store_true')
    ap.add_argument('--keep-wifi', action='store_true', help='leave Wi-Fi and Bluetooth on while armed')
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if (selftest() and sensor_selftest()) else 1)
    from pymavlink import mavutil
    mav = None; armed = False; aspd = gspd = climb = thr = None; roll = pitch = None; rel_alt = None
    landed = None; fence = False; t_aspd = t_att = 0.0; t_hb = 0.0; t_req = 0.0
    prev = None; latch = AirborneLatch(vmin=a.vmin); sched = AlertScheduler()
    watch = SensorWatch(); gps = dict(gps_alt=None, sats=None, lat=None, lon=None, fix=3); new_pos = False
    path = next_log_path(a.logdir); last_log = 0.0; last_sync = 0.0
    with open(path, 'w', newline='', encoding='utf-8') as fh:
        wr = csv.writer(fh)
        wr.writerow(['t_mono', 'armed', 'in_air', 'rel_alt', 'aspd', 'gspd', 'climb', 'throttle', 'roll', 'pitch',
                     'landed_state', 'fence_breach', 'vwarn', 'state', 'note', 'sats', 'gps_alt', 'sensor_alerts'])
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
                            was = armed; armed = bool(msg.base_mode & mavutil.mavlink.MAV_MODE_FLAG_SAFETY_ARMED); t_hb = now
                            if armed != was and not a.keep_wifi: radios(armed)
                    elif mt == 'VFR_HUD':
                        aspd = float(msg.airspeed); gspd = float(msg.groundspeed); climb = float(msg.climb)
                        thr = float(msg.throttle); t_aspd = now
                    elif mt == 'ATTITUDE':
                        roll = math.degrees(msg.roll); pitch = math.degrees(msg.pitch); t_att = now
                    elif mt == 'FENCE_STATUS':
                        fence = bool(msg.breach_status)
                    elif mt == 'GLOBAL_POSITION_INT':
                        rel_alt = msg.relative_alt / 1000.0
                    elif mt == 'GPS_RAW_INT':
                        gps = dict(gps_alt=msg.alt / 1000.0, sats=int(msg.satellites_visible), lat=msg.lat / 1e7, lon=msg.lon / 1e7, fix=int(msg.fix_type)); new_pos = True
                    elif mt == 'EXTENDED_SYS_STATE':
                        landed = int(msg.landed_state)
                if now - t_hb < 2.0 and now - t_aspd > 2.0 and now - t_req > 3.0:
                    try: request_streams(mav, mavutil)
                    except Exception: pass
                    t_req = now
                in_air = latch.update(now, armed, aspd, gspd, rel_alt, climb, pitch, roll, landed, thr)
                state, vw, sev, txt = stall_state(armed, in_air, aspd, gspd, roll, now - t_aspd, now - t_att,
                                                  a.vs1g, a.vmin, prev=prev, vfast=a.vfast, vmax=a.vmax)
                prev = state
                push = sched.decide(now, state, sev, txt, fence)
                bad = watch.update(now, armed, in_air, rel_alt, aspd=aspd, new_pos=new_pos, **gps); new_pos = False
                for k in watch.due(now, bad):
                    try: mav.mav.statustext_send(MAV_SEVERITY_CRITICAL, SensorWatch.TEXT[k].encode('ascii')[:50])
                    except Exception: pass
                if push is not None:
                    try:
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
                                 push[1] if push else '', gps['sats'], gps['gps_alt'], '+'.join(bad)])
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
