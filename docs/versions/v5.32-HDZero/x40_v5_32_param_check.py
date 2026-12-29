"""X-40 v5.32 checks for both video versions (DJI and HDZero) = v5.28 checks with the 4.0 mm main gear wire and the weight of 1.89 .. 1.91 kg.  v5.28: v5.27 checks + QC (two rudder servos).  v5.27: the v5.26 checks with the limits of the 1.82 kg aircraft + v5.27 PF..PI.
Exit code 0 = no FAIL. A line with WARN is no fault of the file: something still has to be done on the aircraft.
Usage:
  python3 x40_v5_32_param_check.py x40_v5_32_arduplane_baseline.param \
          [x40s27.lua] [x40_pi_stall_logger_v5_28.py] [x40_ground_telemetry_v5_28.py] [x40_rc_airframe_v5_32_parametric.scad]
The height sensor TFmini-S belongs to v5.27. Without it set RNGFND1_TYPE 0, RNGFND_LANDING 0 and SERIAL6_PROTOCOL -1; the check then says so.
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
def warn(name, ok, val=None):
    print(('PASS ' if ok else 'WARN ') + name, '' if val is None else val)

rv, bm = int(p.get('SERVO_BLH_RVMASK', 0)), int(p.get('SERVO_BLH_MASK', 0))
chk('FA SERVO_BLH_RVMASK = S4 only (right ESC, APC 7x5EP)', rv == 8, rv)
chk('FA S4 is throttle right (SERVO4_FUNCTION 74), S3 throttle left (73)', p.get('SERVO4_FUNCTION') == 74 and p.get('SERVO3_FUNCTION') == 73)
chk('FA RVMASK within SERVO_BLH_MASK', rv & ~bm == 0, (rv, bm))
chk('FA SERVO_DSHOT_ESC 1..4 (DSHOT_REVERSE is sent only for BLHeli-family types)', p.get('SERVO_DSHOT_ESC') in (1, 2, 3, 4), p.get('SERVO_DSHOT_ESC'))
chk('FA DShot output type (SERVO_BLH_OTYPE 4..7)', p.get('SERVO_BLH_OTYPE') in (4, 5, 6, 7), p.get('SERVO_BLH_OTYPE'))
chk('NQ THR_MAX 70..78 (EMAX ECO II 2306 1700KV + APC 7x5E: 75 % = 21 N static, level 28 m/s)', 70 <= p['THR_MAX'] <= 78, p['THR_MAX'])
chk('PI TKOFF_THR_MAX 47..50 and TKOFF_THR_SLEW 38..42 (start protection sees a stopped motor)', 47 <= p['TKOFF_THR_MAX'] <= 50 and 38 <= p.get('TKOFF_THR_SLEW', 0) <= 42, (p['TKOFF_THR_MAX'], p.get('TKOFF_THR_SLEW')))

cap = (2012 - p['RC3_MIN']) / (p['RC3_MAX'] - p['RC3_MIN']) * 100
chk('NQ MANUAL full stick (2012 us) between 82 % and 86 % (model: 47 A full battery; 91 % would be 55 A)', 82 <= cap <= 86, round(cap, 2))
chk('WD TRIM_THROTTLE 33..43 % (16 m/s at 1.89 .. 1.91 kg: 33 % in the model; a higher value is the safe side when the airspeed sensor fails)', 33 <= p['TRIM_THROTTLE'] <= 43, p['TRIM_THROTTLE'])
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
m = [int(p['FLTMODE%d' % i]) for i in range(1, 7)]
chk('JF mode switch: low FBWA, middle TAKEOFF, high CRUISE; INITIAL_MODE FBWA; MANUAL not on the mode switch', m == [5, 5, 13, 13, 7, 7] and p.get('INITIAL_MODE') == 5, m)
chk('JF MANUAL on its own switch (RC10_OPTION 51), AUTOLAND on RC11 (183), EKF source set on RC9 (90)', (p.get('RC10_OPTION'), p.get('RC11_OPTION'), p.get('RC9_OPTION')) == (51, 183, 90))

# ---- v5.20 checks ----
chk('GA MIXING_GAIN = 1.0 (full elevon throw for pure pitch / roll)', p.get('MIXING_GAIN') == 1.0, p.get('MIXING_GAIN'))
chk('GA MIXING_OFFSET = 0', p.get('MIXING_OFFSET', 0) == 0, p.get('MIXING_OFFSET'))
chk('GA elevon functions 77 / 78 on SERVO1 / SERVO2', p.get('SERVO1_FUNCTION') == 77 and p.get('SERVO2_FUNCTION') == 78)
chk('HC YAW2SRV_DAMP in 0.2..0.35 (damped in turbulence, stable with a halved airspeed estimate)', 0.2 <= p.get('YAW2SRV_DAMP', 0) <= 0.35, p.get('YAW2SRV_DAMP'))
chk('GB KFF_RDDRMIX = 0.5 explicit', p.get('KFF_RDDRMIX') == 0.5, p.get('KFF_RDDRMIX'))
chk('GC RLL_RATE_FF in 0.12..0.18 (identified ideal with MIXING_GAIN 1.0)', 0.12 <= p.get('RLL_RATE_FF', 0.345) <= 0.18, p.get('RLL_RATE_FF'))
chk('PF roll P 0.16..0.26, D 0.004..0.0085, I >= 0.28, RLL2SRV_TCONST 0.2..0.4 (I takes over the load of a jammed panel; AutoTune must not leave I below 0.28)', 0.16 <= p.get('RLL_RATE_P', 0) <= 0.26 and 0.004 <= p.get('RLL_RATE_D', 0) <= 0.0085 and p.get('RLL_RATE_I', 0) >= 0.28 and 0.2 <= p.get('RLL2SRV_TCONST', 0) <= 0.4, (p.get('RLL_RATE_P'), p.get('RLL_RATE_I'), p.get('RLL_RATE_D'), p.get('RLL2SRV_TCONST')))
chk('PF pitch FF 0.24..0.3, P 0.18..0.26, I 0.7..1, D 0, PTCH2SRV_TCONST 0.3..0.4 (the weak loop of v5.26 made the hard landings)', 0.24 <= p.get('PTCH_RATE_FF', 0) <= 0.3 and 0.18 <= p.get('PTCH_RATE_P', 0) <= 0.26 and 0.7 <= p.get('PTCH_RATE_I', 0) <= 1 and p.get('PTCH_RATE_D') == 0 and 0.3 <= p.get('PTCH2SRV_TCONST', 0) <= 0.4, (p.get('PTCH_RATE_FF'), p.get('PTCH_RATE_P'), p.get('PTCH_RATE_I'), p.get('PTCH2SRV_TCONST')))
chk('GD PTCH2SRV_RMAX_UP / _DN in 30..60 deg/s (FBWA pull <= 3.5 g at 34 m/s)', 30 <= p.get('PTCH2SRV_RMAX_UP', 0) <= 60 and 30 <= p.get('PTCH2SRV_RMAX_DN', 0) <= 60, (p.get('PTCH2SRV_RMAX_UP'), p.get('PTCH2SRV_RMAX_DN')))
used = {int(p[k]) for k in p if k.startswith('RC') and k.endswith('_OPTION')}
RO = [int(p[k]) for k in p if re.fullmatch(r'RC\d+_OPTION', k) and p[k]]
chk('PH brake switch: RC8_OPTION 64, no duplicate RC option, no AutoTune switch (107)', p.get('RC8_OPTION') == 64 and 107 not in RO and len(RO) == len(set(RO)), sorted(RO))
chk('PH THR_MIN -1 only together with the reverse switch RC8_OPTION 64 (without it the lower half of the throttle stick is reverse thrust)', p.get('THR_MIN') == -1 and p.get('RC8_OPTION') == 64, (p.get('RC8_OPTION'), p.get('THR_MIN')))
warn('PH FLTMODE6 is 7 (CRUISE); 8 (AUTOTUNE) is only for the tuning flight', p.get('FLTMODE6') == 7)
chk('PH brake in FBWA: USE_REV_THRUST has bit 12 (4096) and no other bit, THR_PASS_STAB 1 (without them the brake button only stops the motors)', p.get('USE_REV_THRUST') == 4096 and p.get('THR_PASS_STAB') == 1, (p.get('USE_REV_THRUST'), p.get('THR_PASS_STAB')))
chk('PH reverse thrust: SERVO3/4_TRIM 1500, SERVO_BLH_3DMASK 12, THR_SUPP_MAN 0', (p.get('SERVO3_TRIM'), p.get('SERVO4_TRIM'), p.get('SERVO_BLH_3DMASK'), p.get('THR_SUPP_MAN', 0)) == (1500, 1500, 12, 0), (p.get('THR_MIN'), p.get('SERVO3_TRIM'), p.get('SERVO4_TRIM'), p.get('SERVO_BLH_3DMASK'), p.get('THR_SUPP_MAN', 0)))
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

if len(sys.argv) > 3 and sys.argv[3] != '-':   # '-' = no companion logger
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
    md = re.search(r'cg_dimple_x = 95;\s*cg_dimple_y\s*=\s*([-\d.]+)', sc)
    mr = re.search(r'cg_dimple_r\s*=\s*([\d.]+)', sc)
    ok_d = bool(md and mr and -1.5 <= float(md[1]) <= 0.0 and float(md[1]) + float(mr[1]) < 2.0)
    chk('FO SCAD cg_dimple_y -8.0 mm and clear of I2/I3 y=2.0 seam', md is not None and abs(float(md[1]) + 8.0) < 0.6, (md and md[1], mr and mr[1]))
    sa = float(re.search(r'static_attitude\s*=\s*(-?[\d.]+)', sc)[1])
    chk('PC SCAD static_attitude -2..-1 deg (nose low on the ground, the aircraft stays down after the touch-down)', -2.0 <= sa <= -1.0, sa)

# ---- v5.21 checks ----
INT = ('AIRSPEED_MIN', 'AIRSPEED_MAX', 'TRIM_THROTTLE', 'THR_MAX', 'WP_LOITER_RAD', 'RTL_RADIUS', 'TKOFF_DIST', 'TKOFF_ALT', 'TKOFF_THR_MAX', 'RC3_MIN', 'RC3_MAX', 'MAN_EXPO_ROLL', 'MAN_EXPO_PITCH', 'PTCH2SRV_RMAX_UP', 'PTCH2SRV_RMAX_DN', 'RUDD_DT_GAIN')
bad = [k for k in INT if k in p and p[k] != int(p[k])]
chk('HB no fraction in integer parameters (Plane 4.7.3 AP_Int8 / AP_Int16 drops it)', not bad, bad)
chk('NP AIRSPEED_STALL 10.7..11.4 (lowest level speed of the flight model at 1.92 kg: 10.2 m/s)', 10.7 <= p['AIRSPEED_STALL'] <= 11.4, p['AIRSPEED_STALL'])
chk('NP 1.1 x AIRSPEED_STALL < AIRSPEED_MIN < AIRSPEED_CRUISE - 2 < AIRSPEED_MAX <= 28', 1.1*p['AIRSPEED_STALL'] < p['AIRSPEED_MIN'] < p['AIRSPEED_CRUISE'] - 2 < p['AIRSPEED_MAX'] <= 28, (p['AIRSPEED_STALL'], p['AIRSPEED_MIN'], p['AIRSPEED_CRUISE'], p['AIRSPEED_MAX']))
chk('HA RC_FS_TIMEOUT 0.3..0.5 s', 0.3 <= p.get('RC_FS_TIMEOUT', 1) <= 0.5, p.get('RC_FS_TIMEOUT'))
chk('HA MAN_EXPO_ROLL 50..70 and MAN_EXPO_PITCH 60..70', 50 <= p.get('MAN_EXPO_ROLL', 0) <= 70 and 60 <= p.get('MAN_EXPO_PITCH', 0) <= 70, (p.get('MAN_EXPO_ROLL'), p.get('MAN_EXPO_PITCH')))
chk('HD ARSPD_USE = 1 (only after the ground pressure check)', p.get('ARSPD_USE') == 1, p.get('ARSPD_USE'))
chk('HD ARSPD_RATIO 1.5..1.9 (default 2 reads about 10 % high)', 1.5 <= p.get('ARSPD_RATIO', 2) <= 1.9, p.get('ARSPD_RATIO'))
chk('HE THROTTLE_NUDGE = 0', p.get('THROTTLE_NUDGE', 1) == 0, p.get('THROTTLE_NUDGE'))
chk('HE WP_LOITER_RAD = RTL_RADIUS = 60 and TKOFF_DIST + radius + 20 m drift <= FENCE_RADIUS', p['WP_LOITER_RAD'] == p['RTL_RADIUS'] == 60 and p['TKOFF_DIST'] + 80 <= p['FENCE_RADIUS'], (p['WP_LOITER_RAD'], p['TKOFF_DIST'], p['FENCE_RADIUS']))
chk('LF STEER2SRV_P 6..12, STEER2SRV_I 0.5..3', 6 <= p.get('STEER2SRV_P', 0) <= 12 and 0.5 <= p.get('STEER2SRV_I', 0) <= 3, (p.get('STEER2SRV_P'), p.get('STEER2SRV_I')))
chk('HE TECS_SINK_MIN 2.5..3.5, TECS_RLL2THR 3..7', 2.5 <= p.get('TECS_SINK_MIN', 2) <= 3.5 and 3 <= p.get('TECS_RLL2THR', 10) <= 7, (p.get('TECS_SINK_MIN'), p.get('TECS_RLL2THR')))
chk('HF PTCH_LIM_MAX_DEG <= 18 and PTCH2SRV_RMAX_UP <= 35', p.get('PTCH_LIM_MAX_DEG', 20) <= 18 and p.get('PTCH2SRV_RMAX_UP', 99) <= 35, (p.get('PTCH_LIM_MAX_DEG'), p.get('PTCH2SRV_RMAX_UP')))
chk('JH fence 180 m, warning 30 m before it, FENCE_OPTIONS bit 0 off', p.get('FENCE_RADIUS') == 180 and p.get('FENCE_MARGIN_XY') == 30 and int(p.get('FENCE_OPTIONS', 1)) & 1 == 0, (p.get('FENCE_RADIUS'), p.get('FENCE_MARGIN_XY'), p.get('FENCE_OPTIONS')))
chk('JH 2026-12-23: the fence only warns, FENCE_ACTION 0 (1 = automatic RTL)', p.get('FENCE_ACTION') == 0, p.get('FENCE_ACTION'))
chk('JE 2026-12-23: AUTOLAND_WP_ALT 24, TECS_APPR_SMAX 3', (p.get('AUTOLAND_WP_ALT'), p.get('TECS_APPR_SMAX')) == (24, 3), (p.get('AUTOLAND_WP_ALT'), p.get('TECS_APPR_SMAX')))
if len(sys.argv) > 2:
    d = re.search(r'local FAR_M, RADIUS_M = ([\d.]+), ([\d.]+)', lua); h = re.search(r'local HIGH_M = ([\d.]+)', lua)
    chk('JH radio script warns at FENCE_RADIUS - FENCE_MARGIN_XY and at FENCE_ALT_MAX - FENCE_MARGIN', d and h and (float(d[1]), float(d[2]), float(h[1])) == (p['FENCE_RADIUS'] - p['FENCE_MARGIN_XY'], p['FENCE_RADIUS'], p['FENCE_ALT_MAX'] - p['FENCE_MARGIN']), (d and d.groups(), h and h[1]))
# ---- v5.26 checks ----
LANDV = 15
chk('NE position of the GPS antenna and of the flight controller (GPS1_POS_X -0.237, INS_POS1_X 0.064)', (p.get('GPS1_POS_X'), p.get('INS_POS1_X')) == (-0.237, 0.064), (p.get('GPS1_POS_X'), p.get('INS_POS1_X')))
if len(sys.argv) > 5:
    chk('PA SCAD: upright fins, 2306 motor stack 30.5, spars 6 / 5 mm, main gear wire 4.0, tip at x 680', all(re.search(q, sc) for q in (r'fin_cant\s*=\s*0;', r'motor_stack\s*=\s*30.5;', r'main_spar_d = 6.4;\s*aft_spar_d = 5.4;', r'gear_wire_d\s*=\s*4.0;', r'X_TIP = 680;')))
# ---- v5.25 checks ----
chk('MF TKOFF_TIMEOUT 2 (a motor that stops at the start of the run: disarm on the ground; 3 s caught only 1 of 24 cases)', p.get('TKOFF_TIMEOUT') == 2, p.get('TKOFF_TIMEOUT'))
# ---- v5.24 checks ----
lidar = p.get('RNGFND1_TYPE', 0) != 0
print('landing height from:', 'range finder' if lidar else 'barometer')
want = dict(LAND_FLARE_ALT=4.5, TECS_FLARE_HGT=2.25, LAND_PITCH_DEG=7, LAND_FLARE_AIM=25)   # same set with and without the sensor
off = {k: p.get(k) for k, v in want.items() if p.get(k) != v}
chk('LE landing values are the simulated set for this height source', not off and p.get('TECS_LAND_ARSPD') == LANDV, off or p.get('TECS_LAND_ARSPD'))
if lidar:
    chk('LE range finder: Benewake serial (20) on UART6, 115200, looking down, used for landing', (p.get('RNGFND1_TYPE'), p.get('SERIAL6_PROTOCOL'), p.get('SERIAL6_BAUD'), p.get('RNGFND1_ORIENT'), p.get('RNGFND_LANDING')) == (20, 9, 115, 25, 1))
    chk('LE range finder: longest range <= 6 m', 5 <= p.get('RNGFND1_MAX', 0) <= 6, p.get('RNGFND1_MAX'))
else:
    chk('LE no range finder: UART6 not set to range finder', p.get('SERIAL6_PROTOCOL') != 9, p.get('SERIAL6_PROTOCOL'))
chk('LG BRD_ALT_CONFIG 0 (the SBUS pad is not used)', p.get('BRD_ALT_CONFIG', 0) == 0, p.get('BRD_ALT_CONFIG'))
ends = {i: tuple(p.get('SERVO%d_%s' % (i, q)) for q in ('MIN', 'TRIM', 'MAX')) for i in (1, 2, 7, 8)}
warn('JA BENCH elevon end points measured on the aircraft (1100 / 1500 / 1900 on all four = start values, NOT ready to fly)', any(v not in ((1100, 1500, 1900), (None, None, None)) for v in ends.values()), 'not in this file: check the list saved from the aircraft' if all(v == (None, None, None) for v in ends.values()) else ends)
# ---- v5.23 checks ----
hdz = p.get('MSP_OPTIONS') == 0
print('video version:', 'HDZero' if hdz else 'DJI O4')
chk('KE ESC telemetry on UART6 (R6), none on the inverted SBUS pad', p.get('SERIAL2_PROTOCOL') == -1 and p.get('SERIAL6_PROTOCOL') in (16, 9, -1), (p.get('SERIAL2_PROTOCOL'), p.get('SERIAL6_PROTOCOL')))
chk('KF/KH screen on UART5, 115200, 50 x 18', (p.get('SERIAL5_PROTOCOL'), p.get('SERIAL5_BAUD'), p.get('OSD_TYPE'), p.get('OSD1_TXT_RES')) == (42, 115, 5, 1))
chk('KF/KH character table: DJI 4 / 33, HDZero 0 / 1', (p.get('MSP_OPTIONS'), p.get('OSD_OPTIONS')) in ((4, 33), (0, 1)), (p.get('MSP_OPTIONS'), p.get('OSD_OPTIONS')))
chk('KF fence symbol only on HDZero (the DJI font has no such symbol)', p.get('OSD1_FENCE_EN') == (1 if hdz else 0), p.get('OSD1_FENCE_EN'))
W = dict(FLTMODE=5, CLK=6, LINK_Q=6, SATS=4, HOME=8, HEADING=5, COMPASS=9, BAT_VOLT=7, CURRENT=6, BATUSED=8, THROTTLE=5, ASPEED=6, GSPEED=8, ASPD1=6, ALTITUDE=6, VSPEED=6, MESSAGE=26, ESCTEMP=6, ESCAMPS=6, GPSLAT=13, GPSLONG=13, FENCE=1)
B = [(k, p['OSD1_%s_X' % k] - (4 if k == 'COMPASS' else 0), p['OSD1_%s_Y' % k], w) for k, w in W.items() if 'OSD1_%s_X' % k in p and p.get('OSD1_%s_EN' % k, 1)]
hit = [(a[0], b[0]) for i, a in enumerate(B) for b in B[i+1:] if a[2] == b[2] and a[1] < b[1] + b[3] and b[1] < a[1] + a[3]]
chk('KF/KH no two screen items on the same characters, all inside 50 x 18', not hit and all(x >= 0 and x + w <= 50 and 0 <= y <= 17 for _, x, y, w in B), hit)
chk('JA four elevon outputs: S1 77, S2 78, S7 77, S8 78', [p.get('SERVO%d_FUNCTION' % i) for i in (1, 2, 7, 8)] == [77, 78, 77, 78])
chk('QC two rudder servos: S5 and S9 function 21, no other', [i for i in range(1, 17) if p.get('SERVO%d_FUNCTION' % i) == 21] == [5, 9])
chk('QC S9 shares its timer with S8 (group PWM 8-10): neither is a DShot output', not int(p.get('SERVO_BLH_MASK', 0)) & 0b1110000000)
chk('QC both rudder servos turn the same way (mirror-image mounting)', p.get('SERVO5_REVERSED', 0) == p.get('SERVO9_REVERSED', 0))
chk('JE radio loss and low battery land by themselves (FS_LONG_ACTN 5, BATT_FS_*_ACT 7)', (p.get('FS_LONG_ACTN'), p.get('BATT_FS_LOW_ACT'), p.get('BATT_FS_CRT_ACT')) == (5, 7, 7))
chk('target 03 TKOFF_THR_DELAY 20 (2 s)', p.get('TKOFF_THR_DELAY') == 20)
chk('target 21 radio loss: level wings first (FS_SHORT_ACTN 4), climb before turning below 10 m (AUTOLAND_CLIMB 10)', (p.get('FS_SHORT_ACTN'), p.get('AUTOLAND_CLIMB')) == (4, 10))
chk('LE TECS_PITCH_MIN -4..-2 (never nose first; also limits the dive with a blocked pitot)', -4 <= p.get('TECS_PITCH_MIN', 0) <= -2, p.get('TECS_PITCH_MIN'))
chk('target 08 ARSPD_AUTOCAL 0', p.get('ARSPD_AUTOCAL') == 0)
chk('target 16 STICK_MIXING 0', p.get('STICK_MIXING') == 0)
chk('target 10 second EKF source set uses GPS height', p.get('EK3_SRC2_POSZ') == 3 and p.get('EK3_SRC2_VELZ') == 3)
if len(sys.argv) > 3 and sys.argv[3] != '-':   # '-' = no companion logger
    a = re.search(r"'--vs1g', type=float, default=([\d.]+)", py); b = re.search(r"'--vmin', type=float, default=([\d.]+)", py)
    chk('HB Pi logger thresholds = parameters', (float(a[1]), float(b[1])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), (a[1], b[1]))
if len(sys.argv) > 4:
    a = re.search(r"'--vs1g', type=float, default=([\d.]+)", gnd); b = re.search(r"'--vmin', type=float, default=([\d.]+)", gnd); c = re.search(r"'--inset', type=float, default=([\d.]+)", gnd)
    chk('HB ground telemetry thresholds = parameters', (float(a[1]), float(b[1])) == (p['AIRSPEED_STALL'], p['AIRSPEED_MIN']), (a[1], b[1]))
    chk('HG ground telemetry --inset >= 140 m', float(c[1]) >= 140, c[1])

n = sum(1 for r in R if r[1])
print(json.dumps({'passed': n, 'failed': len(R) - n}))
sys.exit(0 if n == len(R) else 1)
