#!/usr/bin/env python3
"""X-40 v5.18 adversarial flight-telemetry simulation for the stall monitors (Pi v5.17 vs v5.18).

Telemetry follows ArduPlane behaviour taken from the source:
  * landed_state = IN_AIR (or TAKEOFF/LANDING) whenever is_flying(); armed is_flying_bool = GPS ground speed
    >= 1.5 m/s (MIN_GROUNDSPEED 0) before first flight, afterwards airspeed >= 0.75*AIRSPEED_MIN; probability
    low-pass p = 0.85 p + 0.15 b at 5 Hz, flying while p >= 0.1 (ArduPlane/is_flying.cpp).
  * VFR_HUD airspeed = sensor value when healthy (GCS_MAVLink_Plane.cpp vfr_hud_airspeed()).
Scenarios cover takeoff roll, climb, circuits, slow flight at height, a 60 deg banked turn at 15 m/s, flare,
touchdown, rollout, baro drift +/-2.5 m, downwind taxi, blocked pitot, FC reboot gap, and noise.
Pass criteria: 0 STALL CRITICAL on the ground; every true low-speed episode at height detected within 0.6 s.
"""
import importlib.util, math, random, sys, json, os

HERE = os.path.dirname(os.path.abspath(__file__))

def load(path, name):
    spec = importlib.util.spec_from_file_location(name, path); m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m); return m

class PlaneTelemetry:
    """Generates 10 Hz samples of the quantities the monitors read."""
    def __init__(self, seed=0, baro_drift_end=0.0, wind=0.0, pitot_blocked=False, reboot_at=None):
        self.r = random.Random(seed); self.drift = baro_drift_end; self.wind = wind
        self.pitot = pitot_blocked; self.reboot_at = reboot_at
        self.p_fly = 0.0; self.flown = False

    def landed_state(self, armed, gspd, aspd):
        if not armed:
            self.p_fly = 0.0; return 1
        b = (aspd >= 0.75 * 13.5) if self.flown else (gspd >= 1.5)
        self.p_fly = 0.85 * self.p_fly + 0.15 * (1.0 if b else 0.0)
        return 2 if self.p_fly >= 0.1 else 1

    def run(self):
        """yield dict(t, armed, aspd, gspd, climb, roll, pitch, rel_alt, landed, truth_phase, truth_low)"""
        dt = 0.1; t = 0.0; out = []
        def add(phase, armed, v, gs, climb, roll, pitch, h, truth_low=None, flying=False, thr=None):
            nonlocal t
            if flying: self.flown = True
            drift = self.drift * min(1.0, t / 120.0)
            aspd = 0.0 if self.pitot else max(0.0, v + self.r.gauss(0, 0.25))
            gsp = max(0.0, gs + self.r.gauss(0, 0.15))
            ls = None
            if int(round(t * 10)) % 5 == 0:
                ls = self.landed_state(armed, gsp, aspd)
            out.append(dict(t=t, armed=armed, aspd=aspd, gspd=gsp, climb=climb + self.r.gauss(0, 0.15),
                            roll=roll + self.r.gauss(0, 0.6), pitch=pitch + self.r.gauss(0, 0.4),
                            rel_alt=h + drift + self.r.gauss(0, 0.25), landed=ls, phase=phase, truth_low=truth_low,
                            thr=thr if thr is not None else THR.get(phase, 50)))
            t += dt
        # 1 armed idle on ground
        for _ in range(100): add('ground_idle', True, 0.5, 0.0, 0, 0, 4.0, 0)
        # 2 takeoff roll 0 -> 13.5 m/s at 3.5 m/s2 (upwind: airspeed = gs + wind)
        gs = 0.0
        while gs + self.wind < 13.5:
            gs += 3.5 * dt; add('takeoff_roll', True, gs + self.wind, gs, 0, 0, 4.0, 0)
        # 3 rotate + liftoff + climb to 40 m at 3 m/s, 14.5 m/s
        h = 0.0
        for k in range(10): add('rotate', True, 13.8 + 0.07 * k, 13.8 + 0.07 * k - self.wind, 0, 0, 4.0 + 0.5 * k, 0, flying=True)
        while h < 40:
            h += 3.0 * dt; add('climb', True, 14.8, 14.8 - self.wind, 3.0, 0, 10.0, h, flying=True)
        # 4 circuits 16 m/s with 30/45 deg banks
        for k in range(600):
            bank = 30 if (k // 100) % 2 == 0 else 45
            add('cruise', True, 16.0, 16.0, 0, bank * math.sin(k / 30.0), 3.5, h, flying=True)
        # 5 slow-flight at height: decelerate to 11.5 then recover (true low speed below 12.1)
        v = 16.0
        while v > 11.5:
            v -= 0.5 * dt; add('slow_flight', True, v, v, 0, 0, 3.5 + (16 - v) * 1.2, h, truth_low=(v < 12.1), flying=True)
        for _ in range(20): add('slow_flight', True, 11.5, 11.5, -0.5, 0, 9.0, h, truth_low=True, flying=True)
        while v < 16.0:
            v += 1.0 * dt; add('recovery', True, v, v, -1.0, 0, 2.0, h, truth_low=(v < 12.1), flying=True)
        # 6 steep turn: 60 deg bank at 15 m/s (vwarn 17.1) -> true stall-margin warning
        for k in range(40): add('steep_turn', True, 15.0, 15.0, 0, 60.0, 6.0, h, truth_low=True, flying=True)
        for k in range(40): add('cruise', True, 16.0, 16.0, 0, 10.0, 3.5, h, flying=True)
        # 7 optional FC reboot gap (no telemetry) - represented by stale samples
        # 8 approach, flare, touchdown, rollout
        while h > 2.0:
            h -= 2.5 * dt; add('approach', True, 13.5, 13.5 - self.wind, -2.5, 0, 2.0, h, flying=True)
        v = 13.5
        while h > 0.0:   # flare 2 m -> 0 while slowing to 11.8
            h -= 0.8 * dt; v = max(11.8, v - 0.8 * dt); add('flare', True, v, v - self.wind, -0.8, 0, 8.0, max(h, 0), flying=True)
        while v - self.wind > 0.3:
            v -= 2.0 * dt; add('rollout', True, max(v, 0), max(v - self.wind, 0), 0, 0, 4.0, 0)
        for _ in range(50): add('ground_idle', True, max(self.wind, 0.3), 0.0, 0, 0, 4.0, 0)
        # 9 downwind taxi back at 6 m/s ground speed with the given wind
        for _ in range(100): add('taxi_downwind', True, max(0.0, 6.0 - abs(self.wind)), 6.0, 0, 0, 4.0, 0)
        for _ in range(30): add('disarmed', False, 0.0, 0.0, 0, 0, 4.0, 0)
        return out

THR = {'ground_idle': 0, 'takeoff_roll': 65, 'rotate': 65, 'climb': 65, 'cruise': 50, 'slow_flight': 45,
       'recovery': 90, 'steep_turn': 70, 'approach': 30, 'flare': 0, 'rollout': 0, 'taxi_downwind': 15, 'disarmed': 0}
GROUND = ('ground_idle', 'takeoff_roll', 'rollout', 'taxi_downwind', 'disarmed')

def eval_v518(samples, mod):
    L = mod.AirborneLatch(); prev = None; S = mod.AlertScheduler(); landed = None
    res = dict(false_crit=0, false_crit_phases={}, detect_lat=[], missed=0, pushes=0, cleared=0, rollout_tail_s=0.0)
    ep_start = None; detected = False; t_td = None
    for s in samples:
        if s['landed'] is not None: landed = s['landed']
        if s['phase'] == 'rollout' and t_td is None: t_td = s['t']
        ina = L.update(s['t'], s['armed'], s['aspd'], s['gspd'], s['rel_alt'], s['climb'], s['pitch'], s['roll'], landed, s['thr'])
        st, vw, sev, txt = mod.stall_state(s['armed'], ina, s['aspd'], s['gspd'], s['roll'], 0.05, 0.05, prev=prev)
        prev = st
        p = S.decide(s['t'], st, sev, txt)
        if p: res['pushes'] += 1
        if p and p[1] == 'STALL CLEARED': res['cleared'] += 1
        if st == 'STALL' and s['phase'] in GROUND + ('rotate',):
            res['false_crit'] += 1; res['false_crit_phases'][s['phase']] = res['false_crit_phases'].get(s['phase'], 0) + 1
        if st == 'STALL' and s['phase'] == 'flare': res['flare_s'] = res.get('flare_s', 0) + 0.1
        if st == 'STALL' and s['phase'] == 'rollout': res['rollout_tail_s'] = max(res['rollout_tail_s'], round(s['t'] - t_td + 0.1, 2))
        tl = s['truth_low']
        if tl and ep_start is None: ep_start = s['t']; detected = False
        if ep_start is not None and not detected and st == 'STALL':
            res['detect_lat'].append(round(s['t'] - ep_start, 2)); detected = True
        if not tl and ep_start is not None:
            if not detected: res['missed'] += 1
            ep_start = None
    return res

def eval_v517(samples, mod):
    prev = None; in_air = False; landed = None
    res = dict(false_crit=0, false_crit_phases={}, detect_lat=[], missed=0)
    ep_start = None; detected = False
    for s in samples:
        if s['landed'] is not None: landed = s['landed']
        in_air = mod.update_airborne(in_air, s['armed'], s['aspd'], s['gspd'], s['rel_alt'], landed, 13.5)
        st, vw, sev, txt = mod.compute_stall_alert(s['armed'], s['aspd'], s['gspd'], s['roll'], 0.05, 0.05,
                                                   prev_state=prev, in_air=in_air, rel_alt_m=s['rel_alt'], landed_state=landed)
        prev = st
        if st == 'STALL' and s['phase'] in GROUND + ('rotate',):
            res['false_crit'] += 1; res['false_crit_phases'][s['phase']] = res['false_crit_phases'].get(s['phase'], 0) + 1
        tl = s['truth_low']
        if tl and ep_start is None: ep_start = s['t']; detected = False
        if ep_start is not None and not detected and st == 'STALL':
            res['detect_lat'].append(round(s['t'] - ep_start, 2)); detected = True
        if not tl and ep_start is not None:
            if not detected: res['missed'] += 1
            ep_start = None
    return res

def eval_ground(samples, g, old=False, seed=0):
    """ground-station stall_state over the same telemetry (aspd quantised like passthrough: 1 m/s above 10 m/s)"""
    rnd = random.Random(seed + 99); st = {}; prev = None; res = dict(false_n=0, tail=0.0, missed=0); t_td = None
    latch = None if old else g.AirborneLatch(); ep = None; det = False
    for s in samples:
        a = s['aspd']; aq = round(a) if a >= 10 else round(a, 1)
        st.update(armed=1 if s['armed'] else 0, aspd=aq, t_aspd=s['t'], gspd=s['gspd'], roll=s['roll'], t_att=s['t'],
                  pitch=s['pitch'], vspd=round(s['climb'], 1), hrel=round(s['rel_alt'], 1), thr=s['thr'],
                  alt_msl=int(round(5 + s['rel_alt'] - s.get('drift', 0) + rnd.gauss(0, 1.5))))
        if old: g.update_airborne_gnd(st, 13.5)
        else: g.update_airborne_gnd(st, latch, s['t'])
        stt, vw = g.stall_state(st, 11.0, 13.5, now=s['t'], prev_state=prev); prev = stt
        if s['phase'] == 'rollout' and t_td is None: t_td = s['t']
        if stt == 'STALL WARNING' and s['phase'] in GROUND + ('rotate',):
            if s['phase'] == 'rollout': res['tail'] = max(res['tail'], round(s['t'] - t_td + 0.1, 2))
            else: res['false_n'] += 1
        if s['truth_low'] and ep is None: ep = s['t']; det = False
        if ep is not None and not det and stt == 'STALL WARNING': det = True
        if not s['truth_low'] and ep is not None:
            if not det: res['missed'] += 1
            ep = None
    return res

def main():
    old = load(sys.argv[1], 'pi517') if len(sys.argv) > 1 else None
    new = load(os.path.join(HERE, 'x40_pi_stall_logger_v5_18.py'), 'pi518')
    cases = []
    for seed in range(40):
        for drift in (0.0, 2.5, -2.5):
            for wind in (0.0, 4.0):
                cases.append((seed, drift, wind))
    tot = dict(v517_false=0, v518_false=0, v518_missed=0, v517_missed=0, lat=[], tail=0.0, roll_false=0)
    phases_old = {}
    for seed, drift, wind in cases:
        smp = PlaneTelemetry(seed, drift, wind).run()
        r = eval_v518(smp, new); tot['v518_missed'] += r['missed']; tot['lat'] += r['detect_lat']
        tot['tail'] = max(tot['tail'], r['rollout_tail_s'])
        tot['v518_false'] += sum(v for k, v in r['false_crit_phases'].items() if k != 'rollout')
        if old:
            o = eval_v517(smp, old); tot['v517_false'] += o['false_crit']; tot['v517_missed'] += o['missed']
            for k, v in o['false_crit_phases'].items(): phases_old[k] = phases_old.get(k, 0) + v
    # blocked pitot on the takeoff roll must raise ASPD_FAULT before rotation in v5.18
    smp = PlaneTelemetry(1, 0, 0, pitot_blocked=True).run()
    L = new.AirborneLatch(); first_fault = None
    for s in smp:
        ina = L.update(s['t'], s['armed'], s['aspd'], s['gspd'], s['rel_alt'], s['climb'], s['pitch'], s['roll'], None, s['thr'])
        st = new.stall_state(s['armed'], ina, s['aspd'], s['gspd'], s['roll'], 0.05, 0.05)[0]
        if st == 'ASPD_FAULT' and first_fault is None: first_fault = (s['phase'], round(s['gspd'], 1))
    g_new = load(os.path.join(HERE, 'x40_ground_telemetry_v5_18.py'), 'gnd518')
    g_old = load(sys.argv[2], 'gnd517') if len(sys.argv) > 2 else None
    gn = dict(false_n=0, tail=0.0, missed=0); go = dict(false_n=0, tail=0.0, missed=0)
    for seed, drift, wind in cases:
        smp = PlaneTelemetry(seed, drift, wind).run()
        r = eval_ground(smp, g_new, seed=seed); gn['false_n'] += r['false_n']; gn['tail'] = max(gn['tail'], r['tail']); gn['missed'] += r['missed']
        if g_old:
            r = eval_ground(smp, g_old, old=True, seed=seed); go['false_n'] += r['false_n']; go['tail'] = max(go['tail'], r['tail']); go['missed'] += r['missed']
    summary = dict(cases=len(cases), ground_v518=gn, ground_v517=go if g_old else None, v518_false_STALL_takeoff_taxi_idle=tot['v518_false'],
                   v518_max_alarm_after_touchdown_s=tot['tail'], v518_missed_episodes=tot['v518_missed'],
                   v518_detect_latency_max_s=max(tot['lat']) if tot['lat'] else None,
                   v518_detect_latency_mean_s=round(sum(tot['lat']) / len(tot['lat']), 3) if tot['lat'] else None,
                   blocked_pitot_first_fault=first_fault)
    if old:
        summary.update(v517_false_STALL_on_ground=tot['v517_false'], v517_false_by_phase=phases_old, v517_missed=tot['v517_missed'])
    print(json.dumps(summary, indent=1))
    return summary

if __name__ == '__main__':
    main()
