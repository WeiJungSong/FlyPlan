// The hangar: detailed model of every part, baked room, moving parts, what the visitor can touch.
import Foundation
import Metal
import MetalKit
import simd
import SwiftUI

// ---------------------------------------------------------------------------------------------- moving parts (shared by the flight view and the hangar)
struct AcPose { var el: [Float] = [0, 0, 0, 0]; var rud: Float = 0, rudL: Float = 0, steer: Float = 0, yaw: Float = 0; var trav: [Float] = [0, 0, 0], wheel: [Float] = [0, 0, 0], prop: [Float] = [0, 0] }   // deg, m, rad; surfaces: trailing edge down / left positive; rud right fin, rudL left fin; yaw: nose wheel turned against its elastic rod
struct HNode {
    var key = "", kind = "body", part = 0, ch = 0; var a = F3(), b = F3(), pa = F3(), pb = F3(), tab: [F2] = []; var r: Float = 0, len: Float = 0, side: Float = 1; var steer = false; var led = ""; var i0 = 0, ni = 0; var lo = F3(), hi = F3()
    init(_ n: [String: Any]) { func v(_ k: String) -> F3 { let q = nums(n[k]); return q.count == 3 ? F3(q[0], q[1], q[2]) : F3() }
        key = n["id"] as? String ?? ""; kind = n["kind"] as? String ?? "body"; part = Int(num(n["part"])); ch = Int(num(n["ch"])); a = v("a"); b = v("b"); pa = v("pa"); pb = v("pb"); tab = (n["tab"] as? [[Any]] ?? []).map { let q = nums($0); return q.count == 2 ? F2(q[0], q[1]) : F2() }; r = num(n["r"]); len = num(n["len"]); side = n["side"] == nil ? 1 : num(n["side"]); steer = num(n["steer"]) > 0; led = n["led"] as? String ?? ""; i0 = Int(num(n["i0"])); ni = Int(num(n["ni"])); lo = v("lo"); hi = v("hi") }
}
enum Kin {
    static let rad = Float.pi / 180, steerAxis = F3(0, 0.202, 0), nosePivot = F3(0, 0.230, -0.060), up = F3(0, 0, 1), xx = F3(1, 0, 0)
    static func turn(_ c: F3, _ ax: F3, _ a: Float) -> M4 { translate(c) * rotate(a, ax) * translate(-c) }
    /// elevon angle -> servo arm angle (8 mm arm, 18 mm horn)
    static func arm(_ e: Float) -> Float { let T: [(Float, Float)] = [(-25.5, -51.5), (-15, -22.8), (-5, 0), (7, 27.4), (15, 48.5)]; for i in 1..<T.count where e <= T[i].0 || i == T.count - 1 { let k = max(0, min(1, (e - T[i - 1].0) / (T[i].0 - T[i - 1].0))); return T[i - 1].1 + (T[i].1 - T[i - 1].1) * k }; return 0 }
    /// servo arm angle of a push rod linkage: table of the aircraft package (angle of the surface -> angle of the arm), deg
    static func look(_ T: [F2], _ e: Float) -> Float { if T.count < 2 { return arm(e) }; for i in 1..<T.count where e <= T[i].x || i == T.count - 1 { let k = max(0, min(1, (e - T[i - 1].x) / (T[i].x - T[i - 1].x))); return T[i - 1].y + (T[i].y - T[i - 1].y) * k }; return 0 }
    /// nose wheel travel -> angle of the trailing arm, travel of the spring cap
    static func nose(_ t: Float) -> (Float, Float) { let t = max(-0.004, min(0.046, t)); let a = asin((0.0492 - t) / 0.06097) - asin(Float(0.0492 / 0.06097)); return (a, -0.0059 * (cos(a) - 1) - 0.0138 * sin(a)) }
    /// main wheel travel -> angle of the sprung wire about its coil
    static func leg(_ t: Float, _ c: F3 = F3(), _ w: F3 = F3()) -> Float { if w != F3() { let h = c.z - w.z, l = simd_length(F2(w.x - c.x, h)); return asin(h / l) - asin(max(-1, min(1, (h - max(-0.01, min(0.09, t))) / l))) }; return -asin(max(-1, min(1, (0.0665 - max(-0.01, min(0.06, t))) / 0.08807))) - atan2(-0.0665, 0.05775) }
    static func rod(_ p: F3, _ q: F3) -> M4 { let y = simd_normalize(q - p), x = simd_normalize(xx - y * y.x), z = simd_cross(x, y); return M4(columns: (F4(x, 0), F4(y, 0), F4(z, 0), F4(p, 1))) }
    static func rx(_ a: Float, _ v: F3) -> F3 { F3(v.x, v.y * cos(a) - v.z * sin(a), v.y * sin(a) + v.z * cos(a)) }
    static func matrix(_ n: HNode, _ s: AcPose) -> M4 {
        let S = n.steer ? turn(steerAxis, up, -(s.steer + s.yaw) * rad) : matrix_identity_float4x4; let d = -s.steer * rad, dw = -(s.steer + s.yaw) * rad
        switch n.kind {
        case "elevon": return turn(n.a, n.b - n.a, s.el[min(n.ch, 3)] * rad)
        case "rudder": return turn(n.a, n.b - n.a, -(n.ch == 0 ? s.rud : s.rudL) * rad)
        // v5.28: one servo beside each fin; angles of the arm count towards the outside of the aircraft
        case "rsarm": return turn(n.a, xx, -look(n.tab, n.ch == 0 ? -s.rud : s.rudL) * rad)
        case "rrod": let o = n.ch == 0 ? -s.rud : s.rudL; let b = look(n.tab, o) * rad; let h = turn(n.pa, n.pb - n.pa, -(n.ch == 0 ? s.rud : s.rudL) * rad) * F4(n.b, 1); return rod(n.a + F3(0, 0.010 * sin(b), 0.010 * cos(b)), F3(h.x, h.y, h.z))
        case "sarm": return turn(n.a, xx, look(n.tab, s.el[min(n.ch, 3)]) * rad)
        case "rod": let e = s.el[min(n.ch, 3)]; return rod(n.a + rx(look(n.tab, e) * rad, F3(0, 0, -0.008)), n.b + rx(e * rad, F3(0, 0, -0.018)))
        case "rudarm": return turn(n.a, up, -s.rud * 0.9 * rad)
        case "steer": return turn(steerAxis, up, dw)
        case "starm": if n.len > 0 { return turn(n.a, up, d) }; return turn(n.a, up, asin(max(-1, min(1, 1.5 * sin(d)))))
        case "strod": if n.pa != F3() { let c = n.pa, l = n.a.x - c.x; return rod(F3(c.x + l * cos(d), c.y + l * sin(d), n.a.z), F3(l * cos(dw), steerAxis.y + l * sin(dw), n.b.z)) }   // v5.28: two 10 mm arms, the rod between them is a spring
            let f = asin(max(-1, min(1, 1.5 * sin(d)))); let p = F3(0.012 + 0.008 * cos(f), 0.1706 + 0.008 * sin(f), n.a.z), q = F3(0.012 * cos(d), 0.202 + 0.012 * sin(d), n.b.z); return rod(p, q)
        case "leg": return turn(n.a, F3(0, 1, 0), (n.ch == 2 ? -1 : 1) * leg(s.trav[n.ch], n.a, n.pa))
        case "wheel": return turn(F3(n.pa.x, 0, n.pa.z), F3(0, 1, 0), (n.ch == 2 ? -1 : 1) * leg(s.trav[n.ch], n.pa, (n.a + n.b) / 2)) * turn((n.a + n.b) / 2, xx, -s.wheel[n.ch])
        case "narm": return S * turn(n.a, xx, nose(s.trav[0]).0)
        case "ncap": return S * translate(F3(0, nose(s.trav[0]).1, 0))
        case "spring": var k = matrix_identity_float4x4; k.columns.1.y = max(0.3, (n.len - nose(s.trav[0]).1) / max(n.len, 1e-4)); return S * translate(n.b) * k * translate(-n.b)
        case "nwheel": return S * turn(nosePivot, xx, nose(s.trav[0]).0) * turn((n.a + n.b) / 2, xx, -s.wheel[0])
        case "prop", "spin": return turn(n.a, n.b - n.a, s.prop[min(n.ch, 1)])
        default: return matrix_identity_float4x4 } }
}
// ---------------------------------------------------------------------------------------------- data
struct HPart: Identifiable { var id = 0; var key = "", name = "", cat = 0; var mass: Float = 0; var spec: [String] = [], covers: [String] = []; var focus: F3?; var dist: Float = 0.35; var az: Float?, el: Float?; var stl = "" }
final class HangarAssets {
    let vb: MTLBuffer, ib: MTLBuffer; var nodes: [HNode] = [], parts: [HPart] = [], cats: [String] = [], mats: [MatU] = [], mats0: [MatU] = []; let nv: Int
    let rvb: MTLBuffer, rib: MTLBuffer; let rni: Int; var rmats: [MatU] = []; let lm: [MTLTexture], env: MTLTexture; var lights: [(d: F3, p: F3, r: Float)] = []; var irr = F3(), sky = F3(), box0 = F3(), box1 = F3(), envc = F3(); var bench = F4(), levels: Float = 6
    init?(_ dir: URL, _ dev: MTLDevice) {
        let j = json(dir.appendingPathComponent("hangar.json")); let nv = Int(num(j["nv"])), ni = Int(num(j["ni"])); guard nv > 0, let d = try? Data(contentsOf: dir.appendingPathComponent("hangar.bin"), options: .mappedIfSafe), d.count >= nv * 28 + ni * 4 else { return nil }; self.nv = nv
        vb = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: nv * 28, options: .storageModeShared)! }; ib = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + nv * 28, length: ni * 4, options: .storageModeShared)! }
        for n in (j["nodes"] as? [[String: Any]] ?? []) { nodes.append(HNode(n)) }; cats = j["cats"] as? [String] ?? []; func mat(_ m: [String: Any]) -> MatU { let c = nums(m["rgb"]); return MatU(rgbRough: F4(c[0], c[1], c[2], num(m["rough"])), par: F4(num(m["metal"]), num(m["pat"]), 0, 0)) }
        for m in (j["materials"] as? [[String: Any]] ?? []) { mats.append(mat(m)) }; mats0 = mats
        for (i, p) in (j["parts"] as? [[String: Any]] ?? []).enumerated() { var q = HPart(id: i); q.key = p["id"] as? String ?? ""; q.name = p["name"] as? String ?? ""; q.cat = Int(num(p["cat"])); q.mass = num(p["mass"]); q.spec = p["spec"] as? [String] ?? []; q.covers = p["covers"] as? [String] ?? []; let f = nums(p["focus"]); if f.count == 3 { q.focus = F3(f[0], f[1], f[2]) / 1000 }; q.dist = num(p["dist"]); if let a = p["az"] as? NSNumber { q.az = a.floatValue }; if let a = p["el"] as? NSNumber { q.el = a.floatValue }; q.stl = p["stl"] as? String ?? ""; parts.append(q) }
        let s = Paths.data.appendingPathComponent("shared/hangar"); let r = json(s.appendingPathComponent("room.json")); let rn = Int(num(r["nv"])); rni = Int(num(r["ni"])); let rb = rni * 4; guard rn > 0, let rd = try? Data(contentsOf: s.appendingPathComponent("room.bin"), options: .mappedIfSafe), rd.count >= rn * 32 + rb else { return nil }
        rvb = rd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: rn * 32, options: .storageModeShared)! }; rib = rd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + rn * 32, length: rb, options: .storageModeShared)! }
        for m in (r["materials"] as? [[String: Any]] ?? []) { rmats.append(mat(m)) }
        func tex(_ f: String, _ w: Int, _ h: Int, _ lv: Int) -> MTLTexture? { guard let d = try? Data(contentsOf: s.appendingPathComponent(f)) else { return nil }; let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: w, height: h, mipmapped: lv > 1); t.mipmapLevelCount = lv; t.usage = .shaderRead; t.storageMode = .shared; guard let x = dev.makeTexture(descriptor: t) else { return nil }; var o = 0; d.withUnsafeBytes { p in for l in 0..<lv { let a = max(1, w >> l), b = max(1, h >> l); if o + a * b * 8 <= d.count { x.replace(region: MTLRegionMake2D(0, 0, a, b), mipmapLevel: l, withBytes: p.baseAddress! + o, bytesPerRow: a * 8) }; o += a * b * 8 } }; return x }
        let ch = (r["charts"] as? [[Any]] ?? []).map { nums($0) }; let e = r["env"] as? [String: Any] ?? [:]; let lv = Int(num(e["levels"])); guard ch.count == 2, let l0 = tex("lm0.bin", Int(ch[0][0]), Int(ch[0][1]), 1), let l1 = tex("lm1.bin", Int(ch[1][0]), Int(ch[1][1]), 1), let ev = tex("env.bin", Int(num(e["w"])), Int(num(e["h"])), lv) else { return nil }
        lm = [l0, l1]; env = ev; levels = Float(lv - 1); let c = nums(e["c"]), x = nums(r["box"]), k = nums(r["sky"]), u = nums(r["irr_up"]); envc = F3(c[0], c[1], c[2]); box0 = F3(x[0], x[1], x[2]); box1 = F3(x[3], x[4], x[5]); sky = F3(k[0], k[1], k[2]); irr = F3(u[0], u[1], u[2]) / .pi
        let b = r["bench"] as? [String: Any] ?? [:]; bench = F4(num(b["z"]), num(b["w"]) / 2, num(b["l"]) / 2, num(b["mat"])); for l in (r["lights"] as? [[String: Any]] ?? []) { let d = nums(l["d"]), p = nums(l["p"]); lights.append((simd_normalize(F3(d[0], d[1], d[2])), F3(p[0], p[1], p[2]), num(l["r"]))) }; guard lights.count == 32 else { return nil } }
    func paint(_ c: [Int?]) { for (k, i) in [0, 1, 6].enumerated() where i < mats0.count { var m = mats0[i]; if k < c.count, let h = c[k] { func l(_ s: Int) -> Float { powf(Float((h >> s) & 255) / 255, 2.2) }; m.rgbRough = F4(l(16), l(8), l(0), m.rgbRough.w) }; mats[i] = m } }
    /// nearest triangle of a node hit by the ray (node axes); distance or nil
    func hit(_ n: HNode, _ o: F3, _ d: F3, _ tmax: Float) -> Float? {
        var a: Float = 0, b = tmax; for k in 0..<3 { let i = 1 / (abs(d[k]) < 1e-9 ? 1e-9 : d[k]); let t0 = (n.lo[k] - 0.0004 - o[k]) * i, t1 = (n.hi[k] + 0.0004 - o[k]) * i; a = max(a, min(t0, t1)); b = min(b, max(t0, t1)) }; if a > b { return nil }
        let v = vb.contents(), ix = ib.contents().bindMemory(to: UInt32.self, capacity: n.i0 + n.ni); var best = tmax; @inline(__always) func p(_ i: Int) -> F3 { let q = (v + Int(ix[i]) * 28).assumingMemoryBound(to: Float.self); return F3(q[0], q[1], q[2]) }
        var i = n.i0; while i < n.i0 + n.ni { let p0 = p(i), e1 = p(i + 1) - p0, e2 = p(i + 2) - p0; i += 3; let q = simd_cross(d, e2), det = simd_dot(e1, q); if abs(det) < 1e-14 { continue }; let f = 1 / det, s = o - p0, u = f * simd_dot(s, q); if u < 0 || u > 1 { continue }; let w = simd_cross(s, e1), z = f * simd_dot(d, w); if z < 0 || u + z > 1 { continue }; let t = f * simd_dot(e2, w); if t > 1e-5 && t < best { best = t } }
        return best < tmax ? best : nil }
}
/// everything the renderer needs for one picture
struct HangarFrame { var draws: [(n: NodeU, i0: Int, ni: Int, clear: Bool, c: F3)] = []; var center = F3(), half: Float = 1.05; var detail = F3(), detailHalf: Float = 0; var xray: Float = 0, dim: Float = 1, glow: Float = 0.6; var lamp: Float = 0.1; var time: Float = 0; var discs: [NodeU] = []; var vb: MTLBuffer?, ib: MTLBuffer?, mats: [MatU]?, screen: MTLTexture?, per = 0 /* the assembly lesson brings its own parts */ }
