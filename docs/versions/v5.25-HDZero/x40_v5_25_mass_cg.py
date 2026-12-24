"""X-40 v5.25 weigh-in: AUW, CG and nose / lateral ballast from the weighed parts.
  1. Weigh every printed part and component, write the grams in the column weighed_g of x40_v5_25_mass_budget.csv
     (an empty cell uses target_g). 2. python3 x40_v5_25_mass_cg.py x40_v5_25_mass_budget.csv
Coordinates (SCAD): x right, y forward, z up, mm. Final check is always the balance test on the finished aircraft."""
import csv, math, sys
CG_TARGET, CG_MIN, CG_MAX = -2.0, -5.0, 5.0     # mm; range flown in the v5.25 firmware simulations, up to 2.04 kg
M_MAX = 2000.0     # g. In Taiwan a private drone of 2 kg or more with navigation equipment needs an operator certificate; the aircraft itself was simulated up to 2.04 kg
NOSE_Y, LAT_X = 435.0, 361.0                   # lead slab position (2 x 11.3 g at most, 3.0 x 19 x 17.5 mm) / ballast bay under cover_rx(_L)
def load(path):
    R = []
    for r in csv.DictReader(open(path, encoding='utf-8-sig')):
        w = (r.get('weighed_g') or '').strip()
        R.append((r['type'], r['name'], float(r['target_g']), float(w) if w else None, float(r['x_mm']), float(r['y_mm']), float(r['z_mm'])))
    return R
def cg(R, extra=()):
    L = [((w if w is not None else t), x, y, z) for _, _, t, w, x, y, z in R] + list(extra)
    m = sum(a[0] for a in L); return m, tuple(sum(a[0]*a[i] for a in L)/m for i in (1, 2, 3))
def evaluate(R):
    m, c = cg(R); need = 0.0; extra = []
    if c[1] < CG_MIN or c[1] < -3.0:            # tail heavy: lead in the nose
        need = m*(CG_TARGET - c[1])/(NOSE_Y - CG_TARGET); extra.append((need, 0.0, NOSE_Y, 33.5))
    m1, c1 = cg(R, extra); lat = -m1*c1[0]/LAT_X  # + = right bay, - = left bay
    if abs(c1[0]) > 0.5: extra.append((abs(lat), math.copysign(LAT_X, lat), -239.0, 7.0))
    else: lat = 0.0
    m2, c2 = cg(R, extra); vs = 8.25*math.sqrt(m2/1000)   # level speed at alpha 12 deg in the flight model
    ok = m2 < M_MAX and CG_MIN <= c2[1] <= CG_MAX and abs(c2[0]) <= 1.5
    return dict(m=m, cg=c, nose=need, lat=lat, m2=m2, cg2=c2, vs=vs, ok=ok)
def main():
    R = load(sys.argv[1]); e = evaluate(R); P = [r for r in R if r[0] == 'print']
    print('weighed %d of %d items' % (sum(r[3] is not None for r in R), len(R)))
    for r in P:
        if r[3] is not None and abs(r[3]-r[2]) > max(0.12*r[2], 1.0): print('  part %-22s target %6.1f g  weighed %6.1f g  (%+.0f %%)' % (r[1], r[2], r[3], 100*(r[3]/r[2]-1)))
    print('printed shell %.0f g (target %.0f g)' % (sum((r[3] if r[3] is not None else r[2]) for r in P), sum(r[2] for r in P)))
    print('without extra ballast: %.0f g, CG x %+.2f y %+.2f z %+.2f mm' % (e['m'], *e['cg']))
    print('nose ballast at y=435 (both slabs together 22.6 g at most): %.1f g' % e['nose'])
    b = [r for r in R if 'lateral ballast' in r[1]]       # already part of the table and of the numbers above
    for r in b: print('lateral ballast in the table: %.1f g in the %s bay' % (r[3] if r[3] is not None else r[2], 'right' if r[4] > 0 else 'left'))
    print('lateral ballast to add on top of the table: %s' % ('none' if e['lat'] == 0 else '%.1f g in the %s bay' % (abs(e['lat']), 'right' if e['lat'] > 0 else 'left')))
    print('with ballast: %.0f g, CG x %+.2f y %+.2f mm; lowest level speed (alpha 12 deg) %.1f m/s, AIRSPEED_STALL 12' % (e['m2'], e['cg2'][0], e['cg2'][1], e['vs']))
    if e['m2'] >= 2040: print('STOP: 2.04 kg or more was never simulated')
    elif e['m2'] >= M_MAX: print('2.00 kg or more: flyable in the simulation, but an operator certificate is needed; or save weight')
    print('RESULT', 'OK' if e['ok'] else 'NOT OK'); return 0 if e['ok'] else 1
if __name__ == '__main__': sys.exit(main())
