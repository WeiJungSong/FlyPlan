#!/usr/bin/env python3
"""Consistency checks for x40 ArduPlane baseline param files (run: python3 x40_v5_18_param_check.py file.param)."""
import sys, json
def load(p):
    d = {}; dup = []
    for l in open(p, encoding='utf-8'):
        l = l.split('#')[0].strip()
        if not l: continue
        k, v = [x.strip() for x in l.split(',')[:2]]
        if k in d: dup.append(k)
        d[k] = float(v)
    return d, dup
def check(p, climb_overshoot_m=12.4, baro_err_m=1.5, ceiling_m=60.0, turnback_m=65.0, vlos_m=300.0):
    d, dup = load(p); R = []
    def t(name, ok, info): R.append(dict(check=name, ok=bool(ok), info=info))
    t('no duplicate parameters', not dup, dup)
    ro = int(d['RC_OPTIONS'])
    t('RC_OPTIONS bit 5 throttle-zero arming check', ro & 32, ro)
    t('RC_OPTIONS bit 1 ignore MAVLink overrides', ro & 2, ro)
    t('RC_OPTIONS bit 8 CRSF passthrough (radio stall alert)', ro & 256, ro)
    t('FENCE_MARGIN_XY within 0..50', 0 <= d.get('FENCE_MARGIN_XY', 0) <= 50, d.get('FENCE_MARGIN_XY'))
    t('FENCE_MARGIN within 1..10', 1 <= d['FENCE_MARGIN'] <= 10, d['FENCE_MARGIN'])
    t('pre-arm 2*FENCE_MARGIN < FENCE_ALT_MAX', 2 * d['FENCE_MARGIN'] < d['FENCE_ALT_MAX'], (d['FENCE_MARGIN'], d['FENCE_ALT_MAX']))
    peak = d['FENCE_ALT_MAX'] + climb_overshoot_m + baro_err_m
    t(f'FENCE_ALT_MAX + {climb_overshoot_m} m overshoot + {baro_err_m} m baro <= {ceiling_m} m', peak <= ceiling_m, round(peak, 1))
    t('RTL_ALTITUDE below vertical-margin warning', d['RTL_ALTITUDE'] <= d['FENCE_ALT_MAX'] - d['FENCE_MARGIN'] - 5, (d['RTL_ALTITUDE'], d['FENCE_ALT_MAX'] - d['FENCE_MARGIN']))
    t('FENCE_RET_ALT == RTL_ALTITUDE', d['FENCE_RET_ALT'] == d['RTL_ALTITUDE'], (d['FENCE_RET_ALT'], d['RTL_ALTITUDE']))
    t(f'FENCE_RADIUS + {turnback_m} m turn-back <= {vlos_m} m', d['FENCE_RADIUS'] + turnback_m <= vlos_m, d['FENCE_RADIUS'] + turnback_m)
    t('RTL_RADIUS <= FENCE_RADIUS/2', d['RTL_RADIUS'] <= d['FENCE_RADIUS'] / 2, (d['RTL_RADIUS'], d['FENCE_RADIUS']))
    t('AIRSPEED_STALL < AIRSPEED_MIN < AIRSPEED_CRUISE < AIRSPEED_MAX', d['AIRSPEED_STALL'] < d['AIRSPEED_MIN'] < d['AIRSPEED_CRUISE'] < d['AIRSPEED_MAX'], None)
    t('AIRSPEED_MIN >= 1.25 x CFD min trim speed 10.62 m/s', d['AIRSPEED_MIN'] >= 1.25 * 10.62, d['AIRSPEED_MIN'])
    t('TRIM_THROTTLE within modelled cruise band 47..56 %', 47 <= d['TRIM_THROTTLE'] <= 56, d['TRIM_THROTTLE'])
    t('BATT_FS_VOLTSRC = 1 (sag compensated)', d['BATT_FS_VOLTSRC'] == 1, d['BATT_FS_VOLTSRC'])
    t('BATT_ARM_VOLT > BATT_LOW_VOLT > BATT_CRT_VOLT', d.get('BATT_ARM_VOLT', 0) > d['BATT_LOW_VOLT'] > d['BATT_CRT_VOLT'], None)
    t('BATT_LOW_MAH > BATT_CRT_MAH', d['BATT_LOW_MAH'] > d['BATT_CRT_MAH'], None)
    t('THR_MAX >= TKOFF_THR_MAX', d['THR_MAX'] >= d['TKOFF_THR_MAX'], None)
    t('SERVO_BLH_MASK = outputs 3,4 = throttle L/R', int(d['SERVO_BLH_MASK']) == 12 and d['SERVO3_FUNCTION'] == 73 and d['SERVO4_FUNCTION'] == 74, None)
    t('DShot group 2 (S3,S4) holds no servo function', all(d.get(f'SERVO{i}_FUNCTION') in (73, 74) for i in (3, 4)), None)
    t('FS_GCS_ENABL 0 and RC11 override switch', d['FS_GCS_ENABL'] == 0 and d.get('RC11_OPTION') == 46, None)
    return R
if __name__ == '__main__':
    R = check(sys.argv[1])
    for r in R: print(('PASS ' if r['ok'] else 'FAIL ') + r['check'] + ('' if r['info'] is None else f'  [{r["info"]}]'))
    print(json.dumps(dict(passed=sum(r['ok'] for r in R), failed=sum(not r['ok'] for r in R))))
    sys.exit(0 if all(r['ok'] for r in R) else 1)
