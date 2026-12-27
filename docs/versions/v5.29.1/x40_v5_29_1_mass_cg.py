"""X-40 v5.29.1 weigh-in: all-up weight, CG and the place of the battery from the weighed parts.
  1. Weigh every printed part and component, write the grams in the column weighed_g of x40_v5_29_1_mass_budget.csv
     (an empty cell uses target_g). 2. python3 x40_v5_29_1_mass_cg.py x40_v5_29_1_mass_budget.csv
The battery slides in its bay (y 258 .. 411 mm). No lead is needed: move the battery until the CG is right, then fix it with foam blocks in front and behind and with the battery_bar on top.
Coordinates (SCAD): x right, y forward, z up, mm. Final check is always the balance test on the finished aircraft."""
import csv, math, sys
CG_TARGET, CG_MIN, CG_MAX = -8.0, -13.0, -2.0   # mm; range flown in the firmware simulations
M_PLAN, M_SIM = 1885.0, 1950.0                  # g: plan / heaviest aircraft in the simulations
BAR = (346.0, 364.0); BAY = (258.0, 411.0); PACK = 76.0; LEAD_GAP = 14.0   # bay from .. to, pack length, room for the balance lead behind the pack (the 5 V regulator is no longer there)
def load(path):
    R = []
    for r in csv.DictReader(open(path, encoding='utf-8-sig')):
        w = (r.get('weighed_g') or '').strip()
        R.append([r['type'], r['name'], float(r['target_g']), float(w) if w else None, float(r['x_mm']), float(r['y_mm']), float(r['z_mm'])])
    return R
g = lambda r: r[3] if r[3] is not None else r[2]
def main():
    R = load(sys.argv[1]); B = [r for r in R if r[1].startswith('battery 4S1P')]
    if len(B) != 1: print('the table needs one line "battery 4S1P ..."'); return 1
    b = B[0]; O = [r for r in R if r is not b]; m = sum(g(r) for r in R); c = lambda i: sum(g(r)*r[i] for r in R)/m
    print('weighed %d of %d items' % (sum(r[3] is not None for r in R), len(R)))
    for r in R:
        if r[0] == 'print' and r[3] is not None and abs(r[3]-r[2]) > max(0.12*r[2], 1.0): print('  part %-22s target %6.1f g  weighed %6.1f g  (%+.0f %%)' % (r[1], r[2], r[3], 100*(r[3]/r[2]-1)))
    y = (CG_TARGET*m - sum(g(r)*r[5] for r in O))/g(b); lo, hi = BAY[0]+LEAD_GAP+PACK/2, BAY[1]-PACK/2; y1 = min(hi, max(lo, y)); cy = (sum(g(r)*r[5] for r in O)+g(b)*y1)/m
    print('all-up weight %.0f g (plan %.0f g), printed foam parts %.0f g (target %.0f g)' % (m, M_PLAN, sum(g(r) for r in R if r[0] == 'print'), sum(r[2] for r in R if r[0] == 'print')))
    print('battery: middle of the pack at y = %.0f mm, that is %.0f mm of foam in front of it (front wall y = 411) and %.0f mm behind it' % (y1, BAY[1]-y1-PACK/2, y1-PACK/2-BAY[0]))
    n = min(BAR[1], y1+PACK/2) - max(BAR[0], y1-PACK/2); print('battery_bar presses on %.0f of 18 mm of the pack%s' % (max(n, 0), '' if n >= 10 else ': NOT ENOUGH, move weight so that the battery sits further forward'))
    print('CG x %+.1f y %+.1f z %+.1f mm (y allowed %.0f .. %+.0f)' % (c(4), cy, c(6), CG_MIN, CG_MAX))
    if abs(y-y1) > 0.5: print('the bay is too short for the target CG: wanted battery place y = %.0f mm' % y)
    if abs(c(4)) > 4: print('side offset over 4 mm: put %.0f g in the %s wing tip' % (abs(c(4))*m/660, 'left' if c(4) > 0 else 'right'))
    print('lowest level speed in the flight model %.1f m/s, AIRSPEED_STALL 11' % (10.0*math.sqrt(m/1815)))
    ok = m <= M_SIM and CG_MIN <= cy <= CG_MAX and abs(c(4)) <= 4 and n >= 10
    if m > 1940: print('over 1940 g: set AIRSPEED_STALL 11.4 or more, or save weight')
    if m > M_SIM: print('STOP: more than %.0f g was not simulated with these parameters' % M_SIM)
    print('RESULT', 'OK' if ok else 'NOT OK'); return 0 if ok else 1
if __name__ == '__main__': sys.exit(main())
