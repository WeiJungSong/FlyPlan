#!/usr/bin/env python3
"""X-40 v5.24 ground telemetry: fence map + stall / overspeed warning from CRSF telemetry
(EdgeTX "Telem Mirror" over USB-VCP).

v5.26: thresholds 11 / 13 / 26 / 28 m/s
v5.24: GPS alarm also when no new position arrives for 5 s
v5.23: SensorWatch (barometer / GPS height difference, GPS faults); default --radius 235 -> 180 m, --inset 140 m unchanged
v5.21: thresholds 12.0 / 14.0 m/s; default --inset 65 -> 140 m (simulated crossing: 46-94 m at <= 20 m/s, 137 m at full throttle
       with 8 m/s tailwind); logic identical to v5.20.
v5.19 updates on top of v5.18:
  G5. Default --alt-max updated 45.0 -> 41.0 m to match v5.18 v5.19 FENCE_ALT_MAX = 41.
  G6. Added rev3 overspeed envelope monitoring (--vfast 24.0 / --vmax 26.0, 0.5 m/s hysteresis, gated on in_air):
      FAST (>= 24 m/s, orange warning) and OVERSPEED (>= 26 m/s, red alert + audio bell + recovery cue).
  G7. Fixed AirborneLatch arming-before-0x5004 race (h_ref stays None until first hrel arrives).

Usage:
  python3 x40_ground_telemetry_v5_28.py --port /dev/ttyACM0 --fence fc_fence.waypoints --legal legal_area.waypoints \
          [--radius 180 --alt-max 41 --inset 140 --vs1g 11.0 --vmin 13.0 --vfast 26.0 --vmax 28.0]
  python3 x40_ground_telemetry_v5_28.py --selftest
"""
import argparse, csv, math, struct, sys, time

# ---------------- CRSF framing ----------------
def crc8_dvb_s2(data):
    crc = 0
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = ((crc << 1) ^ 0xD5) & 0xFF if crc & 0x80 else (crc << 1) & 0xFF
    return crc

def frame(ftype, payload, addr=0xEA):
    body = bytes([ftype]) + payload
    return bytes([addr, len(body) + 1]) + body + bytes([crc8_dvb_s2(body)])

class CRSFParser:
    ADDRS = (0x00, 0xC8, 0xEA, 0xEC, 0xEE)
    def __init__(self):
        self.buf = bytearray(); self.bad = 0; self.good = 0
    def feed(self, data):
        self.buf += data; out = []
        while len(self.buf) >= 4:
            if self.buf[0] not in self.ADDRS:
                del self.buf[0]; continue
            n = self.buf[1]
            if n < 2 or n > 62:
                del self.buf[0]; continue
            if len(self.buf) < n + 2:
                break
            body = bytes(self.buf[2:2 + n - 1]); crc = self.buf[n + 1]
            if crc8_dvb_s2(body) == crc:
                out.append((body[0], body[1:])); self.good += 1; del self.buf[:n + 2]
            else:
                self.bad += 1; del self.buf[0]
        return out

# ---------------- passthrough decoding (inverse of AP_Frsky_SPort::prep_number) ----------------
def dec_2_1(raw):
    v = (raw >> 1) & 0x7F
    if raw & 1:
        v *= 10
    return -v if raw & 0x100 else v

def dec_3_2(raw):
    v = ((raw >> 2) & 0x3FF) * (10 ** (raw & 0x3))
    return -v if raw & 0x1000 else v

def decode_did(appid, d, st, now=None):
    now = time.time() if now is None else now
    if appid == 0x5005:
        st['vspd'] = dec_2_1(d & 0x1FF) / 10.0
        h = dec_2_1((d >> 9) & 0xFF) / 10.0
        st['yaw_pt'] = ((d >> 17) & 0x7FF) * 0.2
        if (d >> 28) & 1:
            st['aspd'] = h; st['t_aspd'] = now
        else:
            st['gspd_pt'] = h
    elif appid == 0x5006:
        st['roll'] = (d & 0x7FF) * 0.2 - 180.0
        st['pitch'] = ((d >> 11) & 0x3FF) * 0.2 - 90.0
        st['t_att'] = now
    elif appid == 0x5001:
        st['mode_num'] = d & 0x1F
        st['armed'] = (d >> 8) & 1
        st['fence_present'] = (d >> 13) & 1
        st['fence_breach'] = (d >> 14) & 1
        th = (d >> 19) & 0x7F
        st['thr'] = (-(th & 0x3F) if th & 0x40 else (th & 0x3F)) / 0.63
        st['t_status'] = now
    elif appid == 0x5004:
        st['home_dist'] = dec_3_2(d & 0xFFF)
        st['hrel'] = dec_3_2((d >> 12) & 0x1FFF) / 10.0
        st['t_home'] = now

def handle(ftype, p, st, now=None):
    now = time.time() if now is None else now
    if ftype == 0x02 and len(p) >= 15:
        lat, lon, gs, hd, alt, sats = struct.unpack('>iiHHHB', p[:15])
        st.update(lat=lat / 1e7, lon=lon / 1e7, gspd=gs / 36.0, hdg=hd / 100.0, alt_msl=alt - 1000, sats=sats, t_gps=now)
    elif ftype == 0x08 and len(p) >= 8:
        v, i = struct.unpack('>HH', p[:4])
        st.update(vbat=v / 10.0, ibat=i / 10.0, mah=(p[4] << 16) | (p[5] << 8) | p[6], rem=p[7])
    elif ftype == 0x1E and len(p) >= 6:
        pi, ro, ya = struct.unpack('>hhh', p[:6])
        st.update(pitch=math.degrees(pi / 1e4), roll=math.degrees(ro / 1e4), yaw=math.degrees(ya / 1e4), t_att=now)
    elif ftype == 0x21:
        st['mode'] = p.split(b'\0')[0].decode(errors='replace')
    elif ftype == 0x14 and len(p) >= 10:
        st.update(rssi1=-p[0], lq=p[2], snr=struct.unpack('b', p[3:4])[0], tx_pwr=p[6], d_lq=p[8])
    elif ftype in (0x80, 0x7F) and len(p) >= 1:
        sub = p[0]
        if sub == 0xF0 and len(p) >= 7:
            appid, d = struct.unpack('<HI', p[1:7]); decode_did(appid, d, st, now)
        elif sub == 0xF2 and len(p) >= 2:
            n = p[1]
            for k in range(n):
                o = 2 + 6 * k
                if o + 6 <= len(p):
                    appid, d = struct.unpack('<HI', p[o:o + 6]); decode_did(appid, d, st, now)
        elif sub == 0xF1 and len(p) >= 2:
            sev = p[1]
            txt = p[2:].split(b'\0')[0].decode(errors='replace').strip()
            if txt:
                st.setdefault('msgs', []).append((now, sev, txt))
                st['msgs'][:] = st['msgs'][-20:]
                st['last_msg'] = txt; st['last_msg_t'] = now

# ---------------- GPS validity & stall / overspeed warning ----------------
RECOVERY = 'NOSE DOWN - WINGS LEVEL - ADD POWER'
OVERSPEED_RECOVERY = 'THROTTLE DOWN - PITCH UP'

def has_valid_gps(st, min_sats=4):
    if 'lat' not in st or 'lon' not in st:
        return False
    if st.get('sats', 0) < min_sats:
        return False
    return abs(st['lat']) > 0.01 or abs(st['lon']) > 0.01

class AirborneLatch:
    """Same rules as x40_pi_stall_logger_v5_28.AirborneLatch (ground reference re-captured at touchdown)."""
    def __init__(self, up_m=3.0, down_m=1.5, sig_alt_m=4.0, ground_spd=5.0):
        self.up_m, self.down_m, self.sig_alt_m, self.ground_spd = up_m, down_m, sig_alt_m, ground_spd
        self.in_air = False; self.h_ref = None; self._armed = False; self._t_low = self._t_sig = None; self._h = []
    def update(self, now, armed, aspd, gspd, hrel, climb, pitch, roll, thr):
        if not armed:
            self.in_air = False; self._armed = False; self.h_ref = None; self._t_low = self._t_sig = None
            return False
        if not self._armed:
            self._armed = True; self.h_ref = hrel
        if self.h_ref is None and hrel is not None:
            self.h_ref = hrel
        h = None if (hrel is None or self.h_ref is None) else hrel - self.h_ref
        slow = (gspd is not None and gspd < self.ground_spd) and (aspd is None or aspd < self.ground_spd)
        if not self.in_air:
            if h is not None and h >= self.up_m and not slow:
                self.in_air = True; self._t_low = self._t_sig = None; self._h = []
            return self.in_air
        if hrel is not None:
            self._h.append((now, hrel)); self._h = [x for x in self._h if now - x[0] <= 1.0]
        def touchdown():
            self.in_air = False; self._t_low = self._t_sig = None
            if self._h:
                self.h_ref = sum(x[1] for x in self._h) / len(self._h)
        if slow:
            touchdown(); return False
        self._t_low = (self._t_low if self._t_low is not None else now) if (h is not None and h < self.down_m) else None
        sig = (h is None or h < self.sig_alt_m) and climb is not None and abs(climb) < 0.7 and pitch is not None \
            and 1.5 <= pitch <= 7.5 and roll is not None and abs(roll) < 4.0 and thr is not None and thr <= 20
        self._t_sig = (self._t_sig if self._t_sig is not None else now) if sig else None
        if (self._t_low is not None and now - self._t_low >= 0.3) or (self._t_sig is not None and now - self._t_sig >= 0.4):
            touchdown()
        return self.in_air

def update_airborne_gnd(st, latch, now):
    st['in_air'] = latch.update(now, bool(st.get('armed')), st.get('aspd'), st.get('gspd'), st.get('hrel'),
                                st.get('vspd'), st.get('pitch'), st.get('roll'), st.get('thr'))
    return st['in_air']

def stall_state(st, vs1g, vmin, stale=2.0, ground_spd=5.0, now=None, prev_state=None, hyst=0.5,
                vfast=24.0, vmax=26.0):
    now = time.time() if now is None else now
    if not st.get('armed'):
        return 'DISARMED', None
    a = st.get('aspd'); t = st.get('t_aspd', 0)
    if a is None or now - t > stale:
        return 'NO AIRSPEED DATA', None
    gspd = st.get('gspd', 0.0)
    if a < ground_spd and gspd < ground_spd:
        return 'ON GROUND', None
    if gspd >= 6.0 and a < 2.0:
        return 'ASPD FAULT/OFF', None
    if not st.get('in_air', True):
        return 'ROLLOUT GND', None

    att_fresh = (now - st.get('t_att', 0)) <= stale
    bank = abs(st.get('roll', 0.0)) if att_fresh else 0.0
    bank = min(bank, 75.0)
    vwarn = 1.1 * vs1g / math.sqrt(math.cos(math.radians(bank)))
    stall_exit = vwarn + hyst if prev_state == 'STALL WARNING' else vwarn
    low_exit = vmin + hyst if prev_state in ('LOW SPEED', 'STALL WARNING') else vmin

    if a < stall_exit:
        return 'STALL WARNING', vwarn
    if a < low_exit:
        return 'LOW SPEED', vwarn
    ovs_exit = vmax - hyst if prev_state == 'OVERSPEED' else vmax
    fast_exit = vfast - hyst if prev_state in ('FAST', 'OVERSPEED') else vfast
    if a >= ovs_exit:
        return 'OVERSPEED', vwarn
    if a >= fast_exit:
        return 'FAST', vwarn
    return 'OK', vwarn

# ---------------- fence geometry (Mission Planner / QGC WPL 110) ----------------
def flat_dist_m(lat1, lon1, lat2, lon2):
    k = 111320.0
    kx = k * math.cos(math.radians(0.5 * (lat1 + lat2)))
    return math.hypot((lon2 - lon1) * kx, (lat2 - lat1) * k)

def nearest_boundary(lat, lon, fence):
    k = 111320.0; kx = k * math.cos(math.radians(lat)); best = None
    for kind, g in fence:
        if kind in ('incl', 'excl'):
            if len(g) < 2:
                continue
            pts = [((q[1] - lon) * kx, (q[0] - lat) * k) for q in g]
            for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
                dx, dy = x2 - x1, y2 - y1; L2 = dx * dx + dy * dy
                t = 0.0 if L2 == 0 else max(0.0, min(1.0, -(x1 * dx + y1 * dy) / L2))
                px, py = x1 + t * dx, y1 + t * dy; d = math.hypot(px, py)
                if best is None or d < best[0]:
                    best = (d, math.degrees(math.atan2(px, py)) % 360)
        else:
            clat, clon, r = g; x, y = (clon - lon) * kx, (clat - lat) * k; dc = math.hypot(x, y)
            d = abs(dc - r); brg = math.degrees(math.atan2(x, y)) % 360
            if dc < r:
                brg = (brg + 180) % 360
            if best is None or d < best[0]:
                best = (d, brg)
    return best

def load_fence(path):
    polys = []; cur = None; need = 0
    with open(path, 'r', encoding='utf-8', errors='replace') as fh:
        for line in fh:
            f = line.split()
            if len(f) < 12 or not f[0].isdigit():
                continue
            cmd = int(f[3]); p1 = float(f[4]); lat = float(f[8]); lon = float(f[9])
            if cmd in (5001, 5002):
                kind = 'incl' if cmd == 5001 else 'excl'
                if cur is None or need <= 0 or cur[0] != kind:
                    cur = (kind, []); need = int(p1); polys.append(cur)
                cur[1].append((lat, lon)); need -= 1
            elif cmd in (5003, 5004):
                cur = None; need = 0
                polys.append(('incl_circle' if cmd == 5003 else 'excl_circle', (lat, lon, p1)))
    return [item for item in polys if (item[0].endswith('circle') or len(item[1]) >= 3)]

def inside(lat, lon, poly):
    c = False; n = len(poly)
    for i in range(n):
        y1, x1 = poly[i]; y2, x2 = poly[(i + 1) % n]
        if (y1 > lat) != (y2 > lat) and lon < (x2 - x1) * (lat - y1) / (y2 - y1) + x1:
            c = not c
    return c

def check_fence_breach(lat, lon, fence, union_inclusion=False):
    if not fence:
        return False
    incl_results = []
    for kind, g in fence:
        if kind == 'incl':
            incl_results.append(inside(lat, lon, g))
        elif kind == 'incl_circle':
            clat, clon, r = g
            incl_results.append(flat_dist_m(lat, lon, clat, clon) <= r)
        elif kind == 'excl':
            if inside(lat, lon, g):
                return True
        elif kind == 'excl_circle':
            clat, clon, r = g
            if flat_dist_m(lat, lon, clat, clon) <= r:
                return True
    if incl_results:
        return (not any(incl_results)) if union_inclusion else (not all(incl_results))
    return False

def to_xy(lat, lon, lat0, lon0):
    k = 111320.0
    return ((lon - lon0) * k * math.cos(math.radians(lat0)), (lat - lat0) * k)

def dist_to_boundary(lat, lon, item):
    kind, g = item
    if kind.endswith('circle'):
        clat, clon, r = g; dc = flat_dist_m(lat, lon, clat, clon)
        return abs(r - dc), dc <= r
    pts = [to_xy(q[0], q[1], lat, lon) for q in g]; best = None
    for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
        dx, dy = x2 - x1, y2 - y1; L2 = dx * dx + dy * dy
        t = 0.0 if L2 == 0 else max(0.0, min(1.0, -(x1 * dx + y1 * dy) / L2))
        d = math.hypot(x1 + t * dx, y1 + t * dy); best = d if best is None else min(best, d)
    return best, inside(lat, lon, g)

def sample_fence(item, step_m=5.0):
    kind, g = item
    if kind.endswith('circle'):
        clat, clon, r = g; xs, ys = circle_coords(clat, clon, r, n=max(36, int(2 * math.pi * r / step_m)))
        return list(zip(ys, xs))
    out = []
    for a, b in zip(g, g[1:] + g[:1]):
        L = flat_dist_m(a[0], a[1], b[0], b[1]); n = max(1, int(L / step_m))
        out += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
    return out

def check_inset(fc_items, legal_items, inset_m):
    worst = None
    legal_incl = [it for it in legal_items if it[0] in ('incl', 'incl_circle')]
    for it in fc_items:
        if it[0] not in ('incl', 'incl_circle'):
            continue
        for lat, lon in sample_fence(it):
            for lg in legal_incl:
                d, ins = dist_to_boundary(lat, lon, lg); c = d if ins else -d
                worst = c if worst is None else min(worst, c)
    return worst, (worst is not None and worst >= inset_m - 0.5)

def circle_coords(clat, clon, radius_m, n=72):
    k = 111320.0; kx = k * math.cos(math.radians(clat))
    xs, ys = [], []
    for i in range(n + 1):
        th = 2.0 * math.pi * i / n
        xs.append(clon + (radius_m * math.cos(th)) / kx)
        ys.append(clat + (radius_m * math.sin(th)) / k)
    return xs, ys

# ---------------- self test ----------------
def prep_2_1(n):
    a = abs(int(n))
    r = a << 1 if a < 100 else ((int(round(a * 0.1)) << 1) | 1 if a < 1270 else 0xFF)
    return r | 0x100 if n < 0 else r

def prep_3_2(n):
    a = abs(int(round(n)))
    if a < 1000: r = a << 2
    elif a < 10000: r = (int(round(a * 0.1)) << 2) | 1
    elif a < 100000: r = (int(round(a * 0.01)) << 2) | 2
    else: r = (int(round(a * 0.001)) << 2) | 3
    return r | 0x1000 if n < 0 else r

def selftest():
    # 11.0 / 13.5 m/s below are test inputs of the state machine, not the flight limits (those are the --vs1g / --vmin defaults 12.0 / 14.0)
    st = {}; P = CRSFParser(); ok = True; now = time.time()
    v, asp, yaw = -1.2, 13.4, 251.6
    d5 = prep_2_1(round(v * 10)) | (prep_2_1(round(asp * 10)) << 9) | ((int(round(yaw * 5)) & 0x7FF) << 17) | (1 << 28)
    roll, pitch = 32.4, -5.2
    d6 = (int(round((roll * 100 + 18000) * 0.05)) & 0x7FF) | ((int(round((pitch * 100 + 9000) * 0.05)) & 0x3FF) << 11)
    d1 = 5 | (1 << 8) | (1 << 13) | (1 << 14) | (int(round(35 * 0.63)) << 19)
    d4 = prep_3_2(120) | (prep_3_2(round(41.7 * 10)) << 12)
    stream = frame(0x80, bytes([0xF2, 4]) + struct.pack('<HI', 0x5005, d5) + struct.pack('<HI', 0x5006, d6)
                   + struct.pack('<HI', 0x5001, d1) + struct.pack('<HI', 0x5004, d4))
    stream += frame(0x80, bytes([0xF1, 2]) + b'Fence breach\0')
    stream += frame(0x02, struct.pack('>iiHHHB', 250612345, 1214987654, int(round(14.0 * 36)), 9000, 1000 + 52, 14))
    stream += frame(0x08, struct.pack('>HH', 158, 123) + bytes([0, 4, 0x10, 77]))
    stream += frame(0x21, b'FBWA\0')
    stream += b'\x55\x12garbage' + frame(0x1E, struct.pack('>hhh', int(-0.05 * 1e4), int(0.4 * 1e4), int(1.0 * 1e4)))
    for i in range(0, len(stream), 7):
        for t, p in P.feed(stream[i:i + 7]):
            handle(t, p, st, now)

    checks = [('vspd', v), ('aspd', 13.0), ('yaw_pt', yaw), ('gspd', 14.0), ('vbat', 15.8), ('ibat', 12.3),
              ('alt_msl', 52), ('lat', 25.0612345), ('lon', 121.4987654), ('mode', 'FBWA'),
              ('armed', 1), ('fence_breach', 1), ('last_msg', 'Fence breach'), ('hrel', 41.7), ('home_dist', 120),
              ('thr', 34.9)]
    for k, want in checks:
        got = st.get(k)
        good = (got == want) if isinstance(want, str) else (got is not None and abs(got - want) < 0.21)
        ok &= good; print(f'{k:13s} want {want!s:>14s} got {got!s:>18s} {"OK" if good else "FAIL"}')

    gps_ok = (has_valid_gps(st) is True and has_valid_gps({'lat': 0.0, 'lon': 0.0, 'sats': 0}) is False
              and has_valid_gps({'lat': 25.05, 'lon': 121.48, 'sats': 2}) is False)
    ok &= gps_ok
    print('GPS fix validity checks:', 'OK' if gps_ok else 'FAIL')

    c_fence = [('incl_circle', (25.0, 121.0, 300.0)), ('excl_circle', (25.001, 121.0, 50.0))]
    ok &= (not check_fence_breach(25.0, 121.0, c_fence))
    ok &= check_fence_breach(25.004, 121.0, c_fence)
    ok &= check_fence_breach(25.001, 121.0, c_fence)
    print('circle fence checks:', 'OK' if ok else 'FAIL')

    p1 = ('incl', [(25.001, 120.999), (25.001, 121.001), (24.999, 121.001), (24.999, 120.999)])
    p2 = ('incl', [(25.002, 121.000), (25.002, 121.002), (24.998, 121.002), (24.998, 121.000)])
    inter_ok = check_fence_breach(25.0, 120.9995, [p1, p2], union_inclusion=False) is True
    union_ok = check_fence_breach(25.0, 120.9995, [p1, p2], union_inclusion=True) is False
    ok &= inter_ok and union_ok
    print('intersection/union checks:', 'OK' if (inter_ok and union_ok) else 'FAIL')

    ok &= (stall_state(dict(st, armed=0, aspd=0.0, gspd=0.0), 11.0, 13.5, now=now)[0] == 'DISARMED')
    ok &= (stall_state({'aspd': 10.0, 't_aspd': now, 'gspd': 10.0}, 11.0, 13.5, now=now)[0] == 'DISARMED')
    ok &= (stall_state(dict(st, armed=1, in_air=False, aspd=8.5, gspd=8.5), 11.0, 13.5, now=now)[0] == 'ROLLOUT GND')
    # rev3.1 G7: arming before hrel arrives
    La = AirborneLatch()
    La.update(0.0, True, 0.0, 0.0, None, 0.0, 4.0, 0.0, 0)
    La.update(0.1, True, 8.0, 8.0, 3.2, 0.0, 4.0, 0.0, 65)
    ok &= (La.h_ref == 3.2 and not La.in_air)
    La.update(0.2, False, 0.0, 0.0, 3.2, 0.0, 4.0, 0.0, 0)
    for k in range(20): La.update(1.0 + k * 0.1, True, 9.0, 9.0, 0.2, 0.0, 4.0, 0.0, 65)
    ok &= not La.in_air
    La.update(4.0, True, 14.5, 14.5, 3.8, 2.5, 9.0, 0.0, 65); ok &= La.in_air
    for k in range(6): La.update(10.0 + k * 0.1, True, 11.0, 11.0, 2.2, 0.1, 4.0, 0.5, 0)
    ok &= not La.in_air
    worst, good_inset = check_inset([('incl_circle', (25.0, 121.0, 235.0))], [('incl_circle', (25.0, 121.0, 300.0))], 65.0)
    ok &= good_inset and abs(worst - 65.0) < 1.0
    worst2, bad = check_inset([('incl_circle', (25.0, 121.0, 300.0))], [('incl_circle', (25.0, 121.0, 300.0))], 65.0)
    ok &= (not bad)
    print(f'latch + legal inset checks: worst clearance {worst:.1f} m / {worst2:.1f} m ->', 'OK' if ok else 'FAIL')
    ok &= (stall_state(dict(st, armed=1, in_air=False, aspd=0.0, gspd=6.5), 11.0, 13.5, now=now)[0] == 'ASPD FAULT/OFF')
    ok &= (stall_state(dict(st, armed=1, aspd=2.0, gspd=2.0), 11.0, 13.5, now=now)[0] == 'ON GROUND')
    ok &= (stall_state(dict(st, armed=1, aspd=0.0, gspd=16.0), 11.0, 13.5, now=now)[0] == 'ASPD FAULT/OFF')
    st['roll'] = 10.0; s1, _ = stall_state(st, 11.0, 13.5, now=now)
    s_hyst, _ = stall_state(dict(st, aspd=13.7), 11.0, 13.5, now=now, prev_state='LOW SPEED')
    st['roll'] = 50.0; s2, _ = stall_state(st, 11.0, 13.5, now=now)
    ok &= (s1 == 'LOW SPEED' and s_hyst == 'LOW SPEED' and s2 == 'STALL WARNING')
    # rev3.1 G6: overspeed thresholds, hysteresis, ground-roll gating
    ovs_ok = (
        stall_state(dict(st, in_air=True, aspd=23.9, gspd=23.9, roll=0.0), 11.0, 13.5, now=now)[0] == 'OK'
        and stall_state(dict(st, in_air=True, aspd=24.0, gspd=24.0, roll=0.0), 11.0, 13.5, now=now)[0] == 'FAST'
        and stall_state(dict(st, in_air=True, aspd=26.0, gspd=26.0, roll=0.0), 11.0, 13.5, now=now)[0] == 'OVERSPEED'
        and stall_state(dict(st, in_air=True, aspd=25.6, gspd=25.6, roll=0.0), 11.0, 13.5, now=now, prev_state='OVERSPEED')[0] == 'OVERSPEED'
        and stall_state(dict(st, in_air=True, aspd=25.4, gspd=25.4, roll=0.0), 11.0, 13.5, now=now, prev_state='OVERSPEED')[0] == 'FAST'
        and stall_state(dict(st, in_air=True, aspd=23.4, gspd=23.4, roll=0.0), 11.0, 13.5, now=now, prev_state='FAST')[0] == 'OK'
        and stall_state(dict(st, in_air=False, aspd=27.0, gspd=27.0, roll=0.0), 11.0, 13.5, now=now)[0] == 'ROLLOUT GND'
    )
    ok &= ovs_ok
    print(f'stall/fault/overspeed/hysteresis checks: {s1}/{s_hyst}/{s2} ovs={ovs_ok} ->', 'OK' if ok else 'FAIL')
    print('frames good/bad:', P.good, P.bad)
    return ok and P.good == 6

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

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', help='Serial port (e.g. /dev/ttyACM0 or COM5)')
    ap.add_argument('--baud', type=int, default=400000)
    ap.add_argument('--fence', help='Mission Planner / QGC WPL 110 fence file')
    ap.add_argument('--vs1g', type=float, default=11.0)
    ap.add_argument('--vmin', type=float, default=13.0)
    ap.add_argument('--vfast', type=float, default=26.0)
    ap.add_argument('--vmax', type=float, default=28.0, help='AIRSPEED_MAX')
    ap.add_argument('--union-inclusion', action='store_true', help='Match FC FENCE_OPTIONS bit 1 = 1 (default: Intersection)')
    ap.add_argument('--radius', type=float, default=180.0, help='FENCE_RADIUS (m), circle around home; 0 = off')
    ap.add_argument('--alt-max', type=float, default=41.0, help='FENCE_ALT_MAX (m above home, v5.19)')
    ap.add_argument('--legal', help='legal flying-area boundary file (WPL 110)')
    ap.add_argument('--inset', type=float, default=140.0, help='required FC-fence inset from the legal boundary (m)')
    ap.add_argument('--log', default='x40_ground_log.csv')
    ap.add_argument('--selftest', action='store_true')
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if (selftest() and sensor_selftest()) else 1)
    if not a.port:
        ap.error('--port is required unless --selftest is used')

    import serial, matplotlib.pyplot as plt
    fence = load_fence(a.fence) if a.fence else []
    legal = load_fence(a.legal) if a.legal else []
    inset_msg = ''
    if legal and fence:
        w, good = check_inset(fence, legal, a.inset)
        inset_msg = f'FC fence inset {w:.0f} m ' + ('OK' if good else f'< {a.inset:.0f} m REQUIRED')
        print(inset_msg)
    P = CRSFParser(); st = {}; track = []; latch = AirborneLatch(); watch = SensorWatch(); t_pos = 0.0; home = None; was_armed = False
    plt.ion(); fig, ax = plt.subplots(figsize=(7.5, 7.5))
    ser = None; last = 0.0; last_beep = 0.0; prev_stall = None

    cols = ['t', 'lat', 'lon', 'hrel', 'gspd', 'aspd', 'roll', 'pitch', 'vbat', 'ibat',
            'lq', 'sats', 'mode', 'armed', 'fc_breach', 'local_breach', 'edge_m', 'edge_brg',
            'vwarn', 'stall', 'last_msg', 'alt_msl', 'sensor_alerts']

    with open(a.log, 'w', newline='', encoding='utf-8') as log_fh:
        log = csv.writer(log_fh); log.writerow(cols); log_fh.flush()
        try:
            while plt.fignum_exists(fig.number):
                if ser is None:
                    try:
                        ser = serial.Serial(a.port, a.baud, timeout=0.05)
                    except Exception as e:
                        ax.clear(); ax.set_title(f'Waiting for {a.port}: {e}', color='red')
                        plt.pause(0.5); continue
                try:
                    chunk = ser.read(256)
                except Exception:
                    try: ser.close()
                    except Exception: pass
                    ser = None; continue
                now = time.time()
                for t, p in P.feed(chunk):
                    handle(t, p, st, now)
                if now - last < 0.2:
                    continue
                last = now
                update_airborne_gnd(st, latch, now)
                s, vw = stall_state(st, a.vs1g, a.vmin, now=now, prev_state=prev_stall, vfast=a.vfast, vmax=a.vmax)
                prev_stall = s
                gps_ok = has_valid_gps(st)
                armed_now = bool(st.get('armed'))
                if armed_now and not was_armed and gps_ok:
                    home = (st['lat'], st['lon'])
                was_armed = armed_now
                fence_all = list(fence) + ([('incl_circle', (home[0], home[1], a.radius))] if (home and a.radius > 0) else [])
                local_breach = False; nb = None
                if gps_ok:
                    local_breach = check_fence_breach(st['lat'], st['lon'], fence_all, a.union_inclusion)
                    nb = nearest_boundary(st['lat'], st['lon'], fence_all) if fence_all else None
                # CRSF airspeed has a 1 m/s step above 10 m/s: the frozen-airspeed check needs the Pi logger (MAVLink)
                bad = watch.update(now, armed_now, bool(getattr(latch, 'in_air', False)), st.get('hrel'), st.get('alt_msl'), st.get('sats'), st.get('lat'), st.get('lon'), None, new_pos=st.get('t_gps', 0) != t_pos); t_pos = st.get('t_gps', 0)
                if watch.due(now, bad):
                    sys.stdout.write('\a\a'); sys.stdout.flush()
                alt_breach = st.get('hrel') is not None and st['hrel'] > a.alt_max
                fc_breach = bool(st.get('fence_breach', 0))
                if s in ('STALL WARNING', 'OVERSPEED') and now - last_beep >= 0.8:
                    sys.stdout.write('\a'); sys.stdout.flush(); last_beep = now

                msg_recent = st.get('last_msg', '') if (now - st.get('last_msg_t', 0) < 10.0) else ''
                log.writerow([
                    round(last, 2), st.get('lat') if gps_ok else None, st.get('lon') if gps_ok else None,
                    st.get('hrel'), round(st['gspd'], 2) if 'gspd' in st else None, st.get('aspd'),
                    round(st['roll'], 1) if 'roll' in st else None, round(st['pitch'], 1) if 'pitch' in st else None,
                    st.get('vbat'), st.get('ibat'), st.get('lq'), st.get('sats'),
                    st.get('mode'), st.get('armed'), int(fc_breach), int(local_breach),
                    round(nb[0], 1) if nb else None, round(nb[1], 0) if nb else None,
                    round(vw, 2) if vw else None, s, msg_recent, st.get('alt_msl'), '+'.join(bad)
                ])
                log_fh.flush()

                ax.clear()
                for kind, g in legal:
                    if kind == 'incl':
                        ax.plot([q[1] for q in g] + [g[0][1]], [q[0] for q in g] + [g[0][0]], color='0.5', lw=1.0, ls=':')
                    elif kind == 'incl_circle':
                        xs, ys = circle_coords(g[0], g[1], g[2]); ax.plot(xs, ys, color='0.5', lw=1.0, ls=':')
                for kind, g in fence_all:
                    if kind in ('incl', 'excl'):
                        ys = [q[0] for q in g] + [g[0][0]]; xs = [q[1] for q in g] + [g[0][1]]
                        ax.plot(xs, ys, 'g-' if kind == 'incl' else 'r-', lw=1.5)
                    elif kind in ('incl_circle', 'excl_circle'):
                        xs, ys = circle_coords(g[0], g[1], g[2])
                        ax.plot(xs, ys, 'g--' if kind == 'incl_circle' else 'r--', lw=1.5)
                if gps_ok:
                    track.append((st['lon'], st['lat'])); track[:] = track[-600:]
                    ax.plot([q[0] for q in track], [q[1] for q in track], 'b-', lw=0.9)
                    ax.plot(st['lon'], st['lat'], 'ko', ms=6)

                status_parts = [s]
                if not gps_ok:
                    status_parts.append(f"NO GPS FIX (sats={st.get('sats', 0)})")
                if fc_breach:
                    status_parts.append('FC FENCE BREACH')
                if local_breach:
                    status_parts.append('OUTSIDE FENCE')
                if alt_breach:
                    status_parts.append(f"ALT {st['hrel']:.0f} m > {a.alt_max:.0f} m")
                status_parts += [SensorWatch.TEXT[k] for k in bad]
                if inset_msg and not inset_msg.endswith('OK'):
                    status_parts.append(inset_msg)
                if nb:
                    status_parts.append(f'EDGE {nb[0]:.0f} m @ {nb[1]:.0f} deg')
                status_line = ' | '.join(status_parts)
                if s == 'STALL WARNING':
                    status_line += '\n' + RECOVERY
                elif s == 'OVERSPEED':
                    status_line += '\n' + OVERSPEED_RECOVERY
                if msg_recent:
                    status_line += f'\nMSG: {msg_recent}'

                alert = (s in ('STALL WARNING', 'OVERSPEED')) or fc_breach or local_breach or alt_breach or bool(bad)
                ax.set_title(
                    f"{st.get('mode', '?')} ({'ARM' if st.get('armed') else 'DIS'})  "
                    f"ASPD {st.get('aspd', '-')}  GS {round(st.get('gspd', 0), 1)}  "
                    f"H {st.get('hrel', '-')}m  VBAT {st.get('vbat', '-')}  LQ {st.get('lq', '-')}\n"
                    f"{status_line}" + (f'  (warn < {vw:.1f} m/s)' if vw else ''),
                    color='red' if alert else ('darkorange' if s in ('LOW SPEED', 'FAST', 'NO AIRSPEED DATA', 'ASPD FAULT/OFF') else 'black'),
                    fontsize=10
                )
                ref_lat = st['lat'] if gps_ok else 25.0
                ax.set_aspect(1 / max(0.2, math.cos(math.radians(ref_lat))))
                ax.grid(True, alpha=0.3)
                plt.pause(0.01)
        except KeyboardInterrupt:
            pass
        finally:
            if ser is not None:
                try: ser.close()
                except Exception: pass

if __name__ == '__main__':
    main()
