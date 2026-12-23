"""X-40 v5.21 checks (all v5.20 checks that still apply + v5.21 HA..HI).
Usage:
  python3 x40_v5_21_param_check.py x40_v5_21_arduplane_baseline.param \
          [x40s21.lua] [x40_pi_stall_logger_v5_21.py] [x40_ground_telemetry_v5_21.py] [x40_rc_airframe_v5_21_parametric.scad]
"""
import os
import sys, json, re

p = {}
for line in open(sys.argv[1]):
    line = line.split('#')[0].strip()
    if ',' in line:
        k, v = line.split(',')[:2]
        p[k.strip()] = float(v)

R = []
def chk(name, ok, val=None):
    R.append((name, bool(ok), val))
    print(('PASS ' if ok else 'FAIL ') + name, '' if val is None else val)

rv, bm = int(p.get('SERVO_BLH_RVMASK', 0)), int(p.get('SERVO_BLH_MASK', 0))
chk('FA SERVO_BLH_RVMASK = S4 only (right ESC, APC 7x5EP)', rv == 8, rv)
chk('FA S4 is throttle right (SERVO4_FUNCTION 74), S3 throttle left (73)', p.get('SERVO4_FUNCTION') == 74 and p.get('SERVO3_FUNCTION') == 73)
chk('FA RVMASK within SERVO_BLH_MASK', rv & ~bm == 0, (rv, bm))
chk('FA SERVO_DSHOT_ESC 1..4 (DSHOT_REVERSE is sent only for BLHeli-family types)', p.get('SERVO_DSHOT_ESC') in (1, 2, 3, 4), p.get('SERVO_DSHOT_ESC'))
chk('FA DShot output type (SERVO_BLH_OTYPE 4..7)', p.get('SERVO_BLH_OTYPE') in (4, 5, 6, 7), p.get('SERVO_BLH_OTYPE'))
chk('FC THR_MAX >= 82.7 % (thrust >= rev2 THR_MAX 90 at all speeds)', p['THR_MAX'] >= 82.7, p['THR_MAX'])
chk('FC TKOFF_THR_MAX >= 61.0 % (thrust >= rev2 65 %)', p['TKOFF_THR_MAX'] >= 61.0, p['TKOFF_THR_MAX'])
chk('FC THR_MAX <= 91 % (battery <= 45 A full pack in auto modes)', p['THR_MAX'] <= 91, p['THR_MAX'])
cap = (2012 - p['RC3_MIN']) / (p['RC3_MAX'] - p['RC3_MIN']) * 100
chk('FE MANUAL full stick (2012 us) between 90.7 % and 93 %', 90.7 <= cap <= 93.0, round(cap, 2))
chk('HB TRIM_THROTTLE within modelled cruise band 43..52 % (17 m/s, 1.72 kg)', 43 <= p['TRIM_THROTTLE'] <= 52, p['TRIM_THROTTLE'])
chk('FB BATT_CAPACITY <= P50B minimum 4850 mAh', p['BATT_CAPACITY'] <= 4850, p['BATT_CAPACITY'])
chk('FB BATT_LOW_MAH 25..27 % of BATT_CAPACITY', 0.25 <= p['BATT_LOW_MAH'] / p['BATT_CAPACITY'] <= 0.27, round(p['BATT_LOW_MAH'] / p['BATT_CAPACITY'], 3))
chk('FB BATT_CRT_MAH 9..11 % of BATT_CAPACITY', 0.09 <= p['BATT_CRT_MAH'] / p['BATT_CAPACITY'] <= 0.11, round(p['BATT_CRT_MAH'] / p['BATT_CAPACITY'], 3))
chk('FG FENCE_ALT_MAX + 16.5 m overshoot + 1.5 m baro < 60 m', p['FENCE_ALT_MAX'] + 16.5 + 1.5 < 60, p['FENCE_ALT_MAX'] + 18.0)
chk('FG RTL_ALTITUDE <= margin warning - 5 m', p['RTL_ALTITUDE'] <= p['FENCE_ALT_MAX'] - p['FENCE_MARGIN'] - 5, (p['RTL_ALTITUDE'], p['FENCE_ALT_MAX'] - p['FENCE_MARGIN']))
chk('FG FENCE_RET_ALT == RTL_ALTITUDE', p['FENCE_RET_ALT'] == p['RTL_ALTITUDE'])
chk('FG TKOFF_ALT < FENCE_ALT_MAX - 2*FENCE_MARGIN and <= RTL_ALTITUDE', p['TKOFF_ALT'] < p['FENCE_ALT_MAX'] - 2 * p['FENCE_MARGIN'] and p['TKOFF_ALT'] <= p['RTL_ALTITUDE'], (p['TKOFF_ALT'], p['RTL_ALTITUDE']))
# rev3.1 checks
rdt = p.get('RUDD_DT_GAIN', 99)
chk('FK RUDD_DT_GAIN <= 10 (MANUAL+full-rudder motor <= 96 %)', 0 <= rdt <= 10, rdt)
slew = p.get('THR_SLEWRATE', 100)
chk('FL THR_SLEWRATE in 30..80 %/s (smooth TAKEOFF ramp, no inrush spike)', 30 <= slew <= 80, slew)
modes = [int(p.get(f'FLTMODE{i}', -1)) for i in range(1, 7)]
chk('FM CRUISE (7) present in FLTMODE1..6 while preserving 3-pos (0/13/5)', 7 in modes and modes[0] == 0 and modes[3] == 13 and modes[5] == 5, modes)

# ---- v5.20 checks ----
chk('GA MIXING_GAIN = 1.0 (full elevon throw for pure pitch / roll)', p.get('MIXING_GAIN') == 1.0, p.get('MIXING_GAIN'))
chk('GA MIXING_OFFSET = 0', p.get('MIXING_OFFSET', 0) == 0, p.get('MIXING_OFFSET'))
chk('GA elevon functions 77 / 78 on SERVO1 / SERVO2', p.get('SERVO1_FUNCTION') == 77 and p.get('SERVO2_FUNCTION') == 78)
chk('HC YAW2SRV_DAMP in 0.2..0.35 (damped in turbulence, stable with a halved airspeed estimate)', 0.2 <= p.get('YAW2SRV_DAMP', 0) <= 0.35, p.get('YAW2SRV_DAMP'))
chk('GB KFF_RDDRMIX = 0.5 explicit', p.get('KFF_RDDRMIX') == 0.5, p.get('KFF_RDDRMIX'))
chk('GC RLL_RATE_FF in 0.12..0.18 (identified ideal with MIXING_GAIN 1.0)', 0.12 <= p.get('RLL_RATE_FF', 0.345) <= 0.18, p.get('RLL_RATE_FF'))
chk('GC roll P / I / D = 0.08 / 0.15 / 0', (p.get('RLL_RATE_P'), p.get('RLL_RATE_I'), p.get('RLL_RATE_D')) == (0.08, 0.15, 0.0))
chk('GC pitch FF / P / I / D = 0.345 / 0.04 / 0.15 / 0', (p.get('PTCH_RATE_FF'), p.get('PTCH_RATE_P'), p.get('PTCH_RATE_I'), p.get('PTCH_RATE_D')) == (0.345, 0.04, 0.15, 0.0))
chk('GD PTCH2SRV_RMAX_UP / _DN in 30..60 deg/s (FBWA pull <= 3.5 g at 34 m/s)', 30 <= p.get('PTCH2SRV_RMAX_UP', 0) <= 60 and 30 <= p.get('PTCH2SRV_RMAX_DN', 0) <= 60, (p.get('PTCH2SRV_RMAX_UP'), p.get('PTCH2SRV_RMAX_DN')))
used = {int(p[k]) for k in p if k.startswith('RC') and k.endswith('_OPTION')}
chk('GE one RCx_OPTION = 107 (AutoTune switch), no duplicate RC option', 107 in used and len(used) == sum(1 for k in p if k.startswith('RC') and k.endswith('_OPTION')), sorted(used))
chk('GE AutoTune channel is not the mode channel', all(not (k == 'RC%d_OPTION' % int(p['FLTMODE_CH']) ) for k in p if k.startswith('RC') and p[k] == 107))

if len(sys.argv) > 2:
    lua = open(sys.argv[2]).read()
    stem = os.path.splitext(os.path.basename(sys.argv[2]))[0]
    chk('GF radio Function-script file name <= 6 characters (EdgeTX)', len(stem) <= 6, stem)
    chk('GF install / Special Function text uses the file name', ('/SCRIPTS/FUNCTIONS/%s.lua' % stem) in lua and ('value %s,' % stem) in lua)
    m = re.search(r'local VS1G, VMIN = ([\d.]+), ([\d.]+)', lua)
    f = re.search(r'local VFAST, VMAX = ([\d.]+), ([\d.]+)', lua)
    chk('FF radio script VS1G / VMIN = AIRSPEED_STALL / AIRSPEED_MIN', m and (float(m[1]), float(m[2])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), m and m.groups())
    chk('FF radio script VMAX = AIRSPEED_MAX, VFAST < VMAX', f and float(f[2]) == p['AIRSPEED_MAX'] and float(f[1]) < float(f[2]), f and f.groups())
    chk('FK/rev3.1 radio script implements ASPD_FAULT and nil-safe L.href', "'ASPD_FAULT'" in lua and 'if L.href == nil and T.hrel ~= nil then L.href = T.hrel end' in lua)

if len(sys.argv) > 3:
    py = open(sys.argv[3]).read()
    m = re.search(r"'--vmax', type=float, default=([\d.]+)", py)
    chk('FF Pi logger --vmax default = AIRSPEED_MAX', m and float(m[1]) == p['AIRSPEED_MAX'], m and m[1])
    chk('R5 Pi logger OVERSPEED bypasses min_gap on entry', "if state in ('STALL', 'OVERSPEED'):" in py)

if len(sys.argv) > 4:
    gnd = open(sys.argv[4]).read()
    ma = re.search(r"'--alt-max', type=float, default=([\d.]+)", gnd)
    mv = re.search(r"'--vmax', type=float, default=([\d.]+)", gnd)
    chk('G5 Ground telemetry --alt-max default = FENCE_ALT_MAX', ma and float(ma[1]) == p['FENCE_ALT_MAX'], ma and ma[1])
    chk('G6 Ground telemetry --vmax default = AIRSPEED_MAX', mv and float(mv[1]) == p['AIRSPEED_MAX'], mv and mv[1])


# rev3.2 CG & takeoff checks
gp = p.get('TKOFF_GND_PITCH', 0)
chk('FP TKOFF_GND_PITCH in 6.0..7.0 deg (6.5 optimal for CG y=0.0 mm)', 6.0 <= gp <= 7.0, gp)
if len(sys.argv) > 5:
    sc = open(sys.argv[5]).read()
    md = re.search(r'cg_dimple_y\s*=\s*([-\d.]+)', sc)
    mr = re.search(r'cg_dimple_r\s*=\s*([\d.]+)', sc)
    ok_d = bool(md and mr and -1.5 <= float(md[1]) <= 0.0 and float(md[1]) + float(mr[1]) < 2.0)
    chk('FO SCAD cg_dimple_y in -1.5..0.0 mm and clear of I2/I3 y=2.0 seam', ok_d, (md and md[1], mr and mr[1]))
    g = {k: float(re.search(r'%s\s*=\s*([-\d.]+)' % k, sc)[1]) for k in ('nose_ballast_w', 'nose_ballast_l', 'nose_ballast_h', 'nose_ballast_xc', 'nose_ballast_yc', 'nose_ballast_z0')}
    x0 = g['nose_ballast_xc'] - g['nose_ballast_w'] / 2; y0 = g['nose_ballast_yc'] - g['nose_ballast_l'] / 2; y1 = g['nose_ballast_yc'] + g['nose_ballast_l'] / 2
    chk('GG nose ballast outside riser opening (x > 6.5) and VTX vent / airspeed mount (y > 431), ahead of camera seat (y < 448.5)', x0 > 6.5 and y0 > 431 and y1 < 448.5, (x0, y0, y1))
    sa = float(re.search(r'static_attitude\s*=\s*([\d.]+)', sc)[1])
    chk('HI SCAD static_attitude 1..2 deg (mains touch first)', 1.0 <= sa <= 2.0, sa)

# ---- v5.21 checks ----
INT = ('AIRSPEED_MIN', 'AIRSPEED_MAX', 'TRIM_THROTTLE', 'THR_MAX', 'WP_LOITER_RAD', 'RTL_RADIUS', 'TKOFF_DIST', 'TKOFF_ALT', 'TKOFF_THR_MAX', 'RC3_MIN', 'RC3_MAX', 'MAN_EXPO_ROLL', 'MAN_EXPO_PITCH', 'PTCH2SRV_RMAX_UP', 'PTCH2SRV_RMAX_DN', 'RUDD_DT_GAIN')
bad = [k for k in INT if k in p and p[k] != int(p[k])]
chk('HB no fraction in integer parameters (Plane 4.7.3 AP_Int8 / AP_Int16 drops it)', not bad, bad)
chk('HB AIRSPEED_STALL 11.5..12.2 (1.72..1.95 kg)', 11.5 <= p['AIRSPEED_STALL'] <= 12.2, p['AIRSPEED_STALL'])
chk('HB 1.1 x AIRSPEED_STALL < AIRSPEED_MIN < AIRSPEED_CRUISE - 2 < AIRSPEED_MAX', 1.1*p['AIRSPEED_STALL'] < p['AIRSPEED_MIN'] < p['AIRSPEED_CRUISE'] - 2 < p['AIRSPEED_MAX'], (p['AIRSPEED_STALL'], p['AIRSPEED_MIN'], p['AIRSPEED_CRUISE'], p['AIRSPEED_MAX']))
chk('HA RC_FS_TIMEOUT 0.3..0.5 s', 0.3 <= p.get('RC_FS_TIMEOUT', 1) <= 0.5, p.get('RC_FS_TIMEOUT'))
chk('HA MAN_EXPO_ROLL 50..70 and MAN_EXPO_PITCH 60..70', 50 <= p.get('MAN_EXPO_ROLL', 0) <= 70 and 60 <= p.get('MAN_EXPO_PITCH', 0) <= 70, (p.get('MAN_EXPO_ROLL'), p.get('MAN_EXPO_PITCH')))
chk('HD ARSPD_USE = 1 (only after the ground pressure check)', p.get('ARSPD_USE') == 1, p.get('ARSPD_USE'))
chk('HD ARSPD_RATIO 1.5..1.9 (default 2 reads about 10 % high)', 1.5 <= p.get('ARSPD_RATIO', 2) <= 1.9, p.get('ARSPD_RATIO'))
chk('HE THROTTLE_NUDGE = 0', p.get('THROTTLE_NUDGE', 1) == 0, p.get('THROTTLE_NUDGE'))
chk('HE WP_LOITER_RAD = RTL_RADIUS = 60 and TKOFF_DIST + radius + 20 m drift <= FENCE_RADIUS', p['WP_LOITER_RAD'] == p['RTL_RADIUS'] == 60 and p['TKOFF_DIST'] + 80 <= p['FENCE_RADIUS'], (p['WP_LOITER_RAD'], p['TKOFF_DIST'], p['FENCE_RADIUS']))
chk('HJ TKOFF_THR_MAX 70..83, STEER2SRV_P 6..12, STEER2SRV_I 0.5..3', 70 <= p.get('TKOFF_THR_MAX', 0) <= 83 and 6 <= p.get('STEER2SRV_P', 0) <= 12 and 0.5 <= p.get('STEER2SRV_I', 0) <= 3, (p.get('TKOFF_THR_MAX'), p.get('STEER2SRV_P'), p.get('STEER2SRV_I')))
chk('HE TECS_SINK_MIN 2.5..3.5, TECS_RLL2THR 3..7', 2.5 <= p.get('TECS_SINK_MIN', 2) <= 3.5 and 3 <= p.get('TECS_RLL2THR', 10) <= 7, (p.get('TECS_SINK_MIN'), p.get('TECS_RLL2THR')))
chk('HF PTCH_LIM_MAX_DEG <= 18 and PTCH2SRV_RMAX_UP <= 35', p.get('PTCH_LIM_MAX_DEG', 20) <= 18 and p.get('PTCH2SRV_RMAX_UP', 99) <= 35, (p.get('PTCH_LIM_MAX_DEG'), p.get('PTCH2SRV_RMAX_UP')))
chk('HG FENCE_MARGIN_XY >= 94 m (crossing distance at <= 20 m/s, 8 m/s tailwind)', p.get('FENCE_MARGIN_XY', 0) >= 94, p.get('FENCE_MARGIN_XY'))
if len(sys.argv) > 3:
    a = re.search(r"'--vs1g', type=float, default=([\d.]+)", py); b = re.search(r"'--vmin', type=float, default=([\d.]+)", py)
    chk('HB Pi logger thresholds = parameters', (float(a[1]), float(b[1])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), (a[1], b[1]))
if len(sys.argv) > 4:
    a = re.search(r"'--vs1g', type=float, default=([\d.]+)", gnd); b = re.search(r"'--vmin', type=float, default=([\d.]+)", gnd); c = re.search(r"'--inset', type=float, default=([\d.]+)", gnd)
    chk('HB ground telemetry thresholds = parameters', (float(a[1]), float(b[1])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), (a[1], b[1]))
    chk('HG ground telemetry --inset >= 140 m', float(c[1]) >= 140, c[1])

n = sum(1 for r in R if r[1])
print(json.dumps({'passed': n, 'failed': len(R) - n}))
sys.exit(0 if n == len(R) else 1)
