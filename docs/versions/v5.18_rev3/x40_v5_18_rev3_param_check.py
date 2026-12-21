"""X-40 v5.18 rev3 checks (APC 7x5E/7x5EP counter-rotating props, P50B pack) on top of
x40_v5_18_param_check.py and x40_v5_18_rev2_param_check.py.
Usage: python3 x40_v5_18_rev3_param_check.py x40_v5_18_rev3_arduplane_baseline.param [x40st3.lua] [x40_pi_stall_logger_v5_18_rev3.py]
Limits come from rev3_prop.py / rev3_perf.py (verification zip). Note: the v5.18 check 'TRIM_THROTTLE 47..56 %' is the
APC 7x4E band and fails by design for rev3; the rev3 band is checked here."""
import sys, json, re
p = {}
for line in open(sys.argv[1]):
    line = line.split('#')[0].strip()
    if ',' in line: k, v = line.split(',')[:2]; p[k.strip()] = float(v)
R = []
def chk(name, ok, val=None): R.append((name, bool(ok), val)); print(('PASS ' if ok else 'FAIL ') + name, '' if val is None else val)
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
chk('FE MANUAL full stick (2012 us) between 90.7 % (thrust >= rev2 100 %) and 93 % (motor <= 25 A)', 90.7 <= cap <= 93.0, round(cap, 2))
chk('FD TRIM_THROTTLE within modelled 7x5E cruise band 41..49 %', 41 <= p['TRIM_THROTTLE'] <= 49, p['TRIM_THROTTLE'])
chk('FB BATT_CAPACITY <= P50B minimum 4850 mAh', p['BATT_CAPACITY'] <= 4850, p['BATT_CAPACITY'])
chk('FB BATT_LOW_MAH 25..27 % of BATT_CAPACITY', 0.25 <= p['BATT_LOW_MAH'] / p['BATT_CAPACITY'] <= 0.27, round(p['BATT_LOW_MAH'] / p['BATT_CAPACITY'], 3))
chk('FB BATT_CRT_MAH 9..11 % of BATT_CAPACITY', 0.09 <= p['BATT_CRT_MAH'] / p['BATT_CAPACITY'] <= 0.11, round(p['BATT_CRT_MAH'] / p['BATT_CAPACITY'], 3))
chk('FG FENCE_ALT_MAX + 16.5 m overshoot + 1.5 m baro < 60 m', p['FENCE_ALT_MAX'] + 16.5 + 1.5 < 60, p['FENCE_ALT_MAX'] + 18.0)
chk('FG RTL_ALTITUDE <= margin warning - 5 m', p['RTL_ALTITUDE'] <= p['FENCE_ALT_MAX'] - p['FENCE_MARGIN'] - 5, (p['RTL_ALTITUDE'], p['FENCE_ALT_MAX'] - p['FENCE_MARGIN']))
chk('FG FENCE_RET_ALT == RTL_ALTITUDE', p['FENCE_RET_ALT'] == p['RTL_ALTITUDE'])
chk('FG TKOFF_ALT < FENCE_ALT_MAX - 2*FENCE_MARGIN and <= RTL_ALTITUDE', p['TKOFF_ALT'] < p['FENCE_ALT_MAX'] - 2 * p['FENCE_MARGIN'] and p['TKOFF_ALT'] <= p['RTL_ALTITUDE'], (p['TKOFF_ALT'], p['RTL_ALTITUDE']))
if len(sys.argv) > 2:
    lua = open(sys.argv[2]).read()
    m = re.search(r'local VS1G, VMIN = ([\d.]+), ([\d.]+)', lua); f = re.search(r'local VFAST, VMAX = ([\d.]+), ([\d.]+)', lua)
    chk('FF x40st3.lua VS1G / VMIN = AIRSPEED_STALL / AIRSPEED_MIN', m and (float(m[1]), float(m[2])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), m and m.groups())
    chk('FF x40st3.lua VMAX = AIRSPEED_MAX, VFAST < VMAX', f and float(f[2]) == p['AIRSPEED_MAX'] and float(f[1]) < float(f[2]), f and f.groups())
if len(sys.argv) > 3:
    py = open(sys.argv[3]).read(); m = re.search(r"'--vmax', type=float, default=([\d.]+)", py)
    chk('FF Pi logger --vmax default = AIRSPEED_MAX', m and float(m[1]) == p['AIRSPEED_MAX'], m and m[1])
n = sum(1 for r in R if r[1]); print(json.dumps({'passed': n, 'failed': len(R) - n}))
