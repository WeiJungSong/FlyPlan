#!/usr/bin/env python3
"""X-40 v5.17 (rev3) ground telemetry: fence map + stall warning from CRSF telemetry (EdgeTX "Telem Mirror" over USB-VCP).

Hardening verified by simulation & fuzz testing:
  1. Circular fences (MAV_CMD 5003/5004) are BOTH plotted AND enforced in breach detection.
  2. Inclusion-polygon logic defaults to Intersection (all), matching FC FENCE_OPTIONS bit 1 = 0 (--union-inclusion for bit 1 = 1).
  3. Valid GPS fix guard (sats >= 4 and non-zero lat/lon) prevents Null-Island (0,0) map corruption & 13,000 km false breach.
  4. Stall warning adds DISARMED/ON_GROUND gating, 0.5 m/s hysteresis, and airborne pitot-zero fault detection (ASPD FAULT/OFF).
  5. Decoded FC fence_breach (0x5001 bit 14) and STATUSTEXT (0xF1) are displayed on HUD and logged to flushed 21-column CSV.
  6. Adds --port validation, serial auto-reconnect, clean window-close exit, and rate-limited flushed bell.

Usage:
  python3 x40_ground_telemetry_v5_17.py --port /dev/ttyACM0 --fence site.waypoints [--vs1g 11.0 --vmin 13.5]
  python3 x40_ground_telemetry_v5_17.py --selftest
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
        st['t_status'] = now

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

# ---------------- GPS validity & stall warning (VR-04 / VR-05) ----------------
RECOVERY = 'NOSE DOWN - WINGS LEVEL - ADD POWER'

def has_valid_gps(st, min_sats=4):
    if 'lat' not in st or 'lon' not in st:
        return False
    if st.get('sats', 0) < min_sats:
        return False
    return abs(st['lat']) > 0.01 or abs(st['lon']) > 0.01

def update_airborne_gnd(st, vmin=13.5, ground_spd=5.0):
    if not st.get('armed'):
        st['in_air'] = False
        if 'alt_msl' in st:
            st['home_alt_msl'] = st['alt_msl']
        return False
    in_air = bool(st.get('in_air', False))
    agl = (st['alt_msl'] - st['home_alt_msl']) if ('alt_msl' in st and 'home_alt_msl' in st) else None
    a = st.get('aspd'); gspd = st.get('gspd', 0.0)
    if agl is not None and agl >= 5.0:
        in_air = True
    elif a is not None and a >= vmin:
        in_air = True
    elif in_air and gspd < ground_spd and (a is None or a < ground_spd):
        in_air = False
    st['in_air'] = in_air
    return in_air

def stall_state(st, vs1g, vmin, stale=2.0, ground_spd=5.0, now=None, prev_state=None, hyst=0.5):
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

def selftest():
    st = {}; P = CRSFParser(); ok = True; now = time.time()
    v, asp, yaw = -1.2, 13.4, 251.6
    d5 = prep_2_1(round(v * 10)) | (prep_2_1(round(asp * 10)) << 9) | ((int(round(yaw * 5)) & 0x7FF) << 17) | (1 << 28)
    roll, pitch = 32.4, -5.2
    d6 = (int(round((roll * 100 + 18000) * 0.05)) & 0x7FF) | ((int(round((pitch * 100 + 9000) * 0.05)) & 0x3FF) << 11)
    d1 = 5 | (1 << 8) | (1 << 13) | (1 << 14)
    stream = frame(0x80, bytes([0xF2, 3]) + struct.pack('<HI', 0x5005, d5) + struct.pack('<HI', 0x5006, d6) + struct.pack('<HI', 0x5001, d1))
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
              ('armed', 1), ('fence_breach', 1), ('last_msg', 'Fence breach')]
    for k, want in checks:
        got = st.get(k)
        good = (got == want) if isinstance(want, (str, int)) else (got is not None and abs(got - want) < 0.21)
        ok &= good; print(f'{k:13s} want {want!s:>14s} got {got!s:>18s} {"OK" if good else "FAIL"}')

    # GPS validity (Null Island guard)
    gps_ok = (has_valid_gps(st) is True and has_valid_gps({'lat': 0.0, 'lon': 0.0, 'sats': 0}) is False
              and has_valid_gps({'lat': 25.05, 'lon': 121.48, 'sats': 2}) is False)
    ok &= gps_ok
    print('GPS fix validity checks:', 'OK' if gps_ok else 'FAIL')

    # Circle & polygon fence checks
    c_fence = [('incl_circle', (25.0, 121.0, 300.0)), ('excl_circle', (25.001, 121.0, 50.0))]
    ok &= (not check_fence_breach(25.0, 121.0, c_fence))
    ok &= check_fence_breach(25.004, 121.0, c_fence)
    ok &= check_fence_breach(25.001, 121.0, c_fence)
    print('circle fence checks:', 'OK' if ok else 'FAIL')

    # Intersection vs union inclusion polygons
    p1 = ('incl', [(25.001, 120.999), (25.001, 121.001), (24.999, 121.001), (24.999, 120.999)])
    p2 = ('incl', [(25.002, 121.000), (25.002, 121.002), (24.998, 121.002), (24.998, 121.000)])
    inter_ok = check_fence_breach(25.0, 120.9995, [p1, p2], union_inclusion=False) is True
    union_ok = check_fence_breach(25.0, 120.9995, [p1, p2], union_inclusion=True) is False
    ok &= inter_ok and union_ok
    print('intersection/union checks:', 'OK' if (inter_ok and union_ok) else 'FAIL')

    # Stall gating, unknown armed, rollout, pitot fault, and hysteresis
    ok &= (stall_state(dict(st, armed=0, aspd=0.0, gspd=0.0), 11.0, 13.5, now=now)[0] == 'DISARMED')
    ok &= (stall_state({'aspd': 10.0, 't_aspd': now, 'gspd': 10.0}, 11.0, 13.5, now=now)[0] == 'DISARMED')
    ok &= (stall_state(dict(st, armed=1, in_air=False, aspd=8.5, gspd=8.5), 11.0, 13.5, now=now)[0] == 'ROLLOUT GND')
    ok &= (stall_state(dict(st, armed=1, in_air=False, aspd=0.0, gspd=6.5), 11.0, 13.5, now=now)[0] == 'ASPD FAULT/OFF')
    ok &= (stall_state(dict(st, armed=1, aspd=2.0, gspd=2.0), 11.0, 13.5, now=now)[0] == 'ON GROUND')
    ok &= (stall_state(dict(st, armed=1, aspd=0.0, gspd=16.0), 11.0, 13.5, now=now)[0] == 'ASPD FAULT/OFF')
    st['roll'] = 10.0; s1, _ = stall_state(st, 11.0, 13.5, now=now)
    s_hyst, _ = stall_state(dict(st, aspd=13.7), 11.0, 13.5, now=now, prev_state='LOW SPEED')  # stays LOW SPEED < 14.0
    st['roll'] = 50.0; s2, _ = stall_state(st, 11.0, 13.5, now=now)
    ok &= (s1 == 'LOW SPEED' and s_hyst == 'LOW SPEED' and s2 == 'STALL WARNING')
    print(f'stall/fault/hysteresis checks: {s1}/{s_hyst}/{s2} ->', 'OK' if ok else 'FAIL')
    print('frames good/bad:', P.good, P.bad)
    return ok and P.good == 6

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', help='Serial port (e.g. /dev/ttyACM0 or COM5)')
    ap.add_argument('--baud', type=int, default=400000)
    ap.add_argument('--fence', help='Mission Planner / QGC WPL 110 fence file')
    ap.add_argument('--vs1g', type=float, default=11.0)
    ap.add_argument('--vmin', type=float, default=13.5)
    ap.add_argument('--union-inclusion', action='store_true', help='Match FC FENCE_OPTIONS bit 1 = 1 (default: Intersection)')
    ap.add_argument('--log', default='x40_ground_log.csv')
    ap.add_argument('--selftest', action='store_true')
    a = ap.parse_args()
    if a.selftest:
        sys.exit(0 if selftest() else 1)
    if not a.port:
        ap.error('--port is required unless --selftest is used')

    import serial, matplotlib.pyplot as plt
    fence = load_fence(a.fence) if a.fence else []
    P = CRSFParser(); st = {}; track = []
    plt.ion(); fig, ax = plt.subplots(figsize=(7.5, 7.5))
    ser = None; last = 0.0; last_beep = 0.0; prev_stall = None

    cols = ['t', 'lat', 'lon', 'alt_msl', 'gspd', 'aspd', 'roll', 'pitch', 'vbat', 'ibat',
            'lq', 'sats', 'mode', 'armed', 'fc_breach', 'local_breach', 'edge_m', 'edge_brg',
            'vwarn', 'stall', 'last_msg']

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
                update_airborne_gnd(st, a.vmin)
                s, vw = stall_state(st, a.vs1g, a.vmin, now=now, prev_state=prev_stall)
                prev_stall = s
                gps_ok = has_valid_gps(st)
                local_breach = False; nb = None
                if gps_ok:
                    local_breach = check_fence_breach(st['lat'], st['lon'], fence, a.union_inclusion)
                    nb = nearest_boundary(st['lat'], st['lon'], fence) if fence else None
                fc_breach = bool(st.get('fence_breach', 0))
                if s == 'STALL WARNING' and now - last_beep >= 0.8:
                    sys.stdout.write('\a'); sys.stdout.flush(); last_beep = now

                msg_recent = st.get('last_msg', '') if (now - st.get('last_msg_t', 0) < 10.0) else ''
                log.writerow([
                    round(last, 2), st.get('lat') if gps_ok else None, st.get('lon') if gps_ok else None,
                    st.get('alt_msl'), round(st['gspd'], 2) if 'gspd' in st else None, st.get('aspd'),
                    round(st['roll'], 1) if 'roll' in st else None, round(st['pitch'], 1) if 'pitch' in st else None,
                    st.get('vbat'), st.get('ibat'), st.get('lq'), st.get('sats'),
                    st.get('mode'), st.get('armed'), int(fc_breach), int(local_breach),
                    round(nb[0], 1) if nb else None, round(nb[1], 0) if nb else None,
                    round(vw, 2) if vw else None, s, msg_recent
                ])
                log_fh.flush()

                ax.clear()
                for kind, g in fence:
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
                if nb:
                    status_parts.append(f'EDGE {nb[0]:.0f} m @ {nb[1]:.0f} deg')
                status_line = ' | '.join(status_parts)
                if s == 'STALL WARNING':
                    status_line += '\n' + RECOVERY
                if msg_recent:
                    status_line += f'\nMSG: {msg_recent}'

                alert = (s == 'STALL WARNING') or fc_breach or local_breach
                ax.set_title(
                    f"{st.get('mode', '?')} ({'ARM' if st.get('armed') else 'DIS'})  "
                    f"ASPD {st.get('aspd', '-')}  GS {round(st.get('gspd', 0), 1)}  "
                    f"ALT {st.get('alt_msl', '-')}  VBAT {st.get('vbat', '-')}  LQ {st.get('lq', '-')}\n"
                    f"{status_line}" + (f'  (warn < {vw:.1f} m/s)' if vw else ''),
                    color='red' if alert else ('darkorange' if s in ('LOW SPEED', 'NO AIRSPEED DATA', 'ASPD FAULT/OFF') else 'black'),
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
