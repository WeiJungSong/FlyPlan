// Loading of textures, field packages and aircraft models into Metal resources.
import Foundation
import Metal
import MetalKit
import simd
import UIKit

typealias F2 = SIMD2<Float>; typealias F3 = SIMD3<Float>; typealias F4 = SIMD4<Float>; typealias M4 = simd_float4x4

enum Paths {
    static let data: URL = { if let d = dev { let u = URL(fileURLWithPath: d + "/../../Data"); if FileManager.default.fileExists(atPath: u.path) { return u.standardizedFileURL } }; return Bundle.main.url(forResource: "Data", withExtension: nil)! }()
    static let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    static let dev: String? = { guard let d = ProcessInfo.processInfo.environment["X40_DEV_DIR"], FileManager.default.fileExists(atPath: d) else { return nil }; return d }()
    /// packages in the app and packages the user copied into Documents (Files app): fields/<id>, aircraft/<id>
    static func packages(_ kind: String, _ file: String) -> [URL] { var out: [URL] = []; for base in [data, docs] { let d = base.appendingPathComponent(kind); for u in (try? FileManager.default.contentsOfDirectory(at: d, includingPropertiesForKeys: nil)) ?? [] where FileManager.default.fileExists(atPath: u.appendingPathComponent(file).path) { out.append(u) } }; return out.sorted { $0.lastPathComponent > $1.lastPathComponent } }
}
func json(_ u: URL) -> [String: Any] { ((try? JSONSerialization.jsonObject(with: Data(contentsOf: u))) as? [String: Any]) ?? [:] }
func num(_ a: Any?) -> Float { Float((a as? NSNumber)?.doubleValue ?? 0) }
func nums(_ a: Any?) -> [Float] { (a as? [Any])?.map { num($0) } ?? [] }

struct TexLoader {
    let dev: MTLDevice
    func u32(_ d: Data, _ o: Int) -> Int { Int(d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
    /// 'XT01' container (see geo/xt.py)
    func xt(_ u: URL, array: Bool = false, skip: Int = 0) -> MTLTexture? {
        guard let d = try? Data(contentsOf: u, options: .mappedIfSafe), d.count > 24 else { return nil }
        let f = u32(d, 4), w = u32(d, 8), h = u32(d, 12), layers = u32(d, 16), mips = u32(d, 20); let t = MTLTextureDescriptor(); let b = f >= 1000 ? (f - 1000) / 10 : 1, srgb = f >= 1000 && f % 10 == 1
        switch f { case 1: t.pixelFormat = .r8Unorm; case 2: t.pixelFormat = .rgba8Unorm; default: t.pixelFormat = b == 8 ? (srgb ? .astc_8x8_srgb : .astc_8x8_ldr) : b == 6 ? (srgb ? .astc_6x6_srgb : .astc_6x6_ldr) : (srgb ? .astc_4x4_srgb : .astc_4x4_ldr) }
        t.textureType = array ? .type2DArray : .type2D; let sk = min(skip, mips - 1); t.width = max(1, w >> sk); t.height = max(1, h >> sk); t.arrayLength = array ? layers : 1; t.mipmapLevelCount = mips - sk; t.usage = .shaderRead; t.storageMode = .shared
        guard let tex = dev.makeTexture(descriptor: t) else { return nil }
        d.withUnsafeBytes { p in var o = 24
            for m in 0..<mips { let mw = max(1, w >> m), mh = max(1, h >> m); let bx = (mw + b - 1) / b, by = (mh + b - 1) / b, bpb = f == 1 ? 1 : f == 2 ? 4 : 16; let row = bx * bpb, sz = row * by
                for l in 0..<layers { if m >= sk && l < t.arrayLength { tex.replace(region: MTLRegionMake2D(0, 0, mw, mh), mipmapLevel: m - sk, slice: l, withBytes: p.baseAddress! + o, bytesPerRow: row, bytesPerImage: sz) }; o += sz } } }
        return tex }
    func raw(_ u: URL, _ fmt: MTLPixelFormat, _ n: Int, _ bpp: Int) -> MTLTexture? { guard let d = try? Data(contentsOf: u), d.count >= n * n * bpp else { return nil }; let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: fmt, width: n, height: n, mipmapped: false); t.storageMode = .shared; let x = dev.makeTexture(descriptor: t); d.withUnsafeBytes { x?.replace(region: MTLRegionMake2D(0, 0, n, n), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: n * bpp) }; return x }
    /// runway markings: signed distance field 4096 x 512 (without file: no markings)
    func r8(_ u: URL, _ w: Int, _ h: Int) -> MTLTexture { let d = (try? Data(contentsOf: u)) ?? Data(); let ok = d.count >= w * h; let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: ok ? w : 4, height: ok ? h : 4, mipmapped: ok); t.storageMode = .shared; t.usage = [.shaderRead, .renderTarget]; let x = dev.makeTexture(descriptor: t)!; if ok { d.withUnsafeBytes { x.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: w) } } else { x.replace(region: MTLRegionMake2D(0, 0, 4, 4), mipmapLevel: 0, withBytes: [UInt8](repeating: 0, count: 16), bytesPerRow: 4) }; return x }
    /// int16 height raster -> 16 bit normalised texture: h = v * range + off
    func height(_ v: [Int16], _ n: Int, _ k: Float, _ off: Float) -> MTLTexture? { let t = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r16Unorm, width: n, height: n, mipmapped: false); t.storageMode = .shared; let x = dev.makeTexture(descriptor: t); let o = Int(off / k); let u = v.map { UInt16(clamping: Int($0) - o) }; u.withUnsafeBytes { x?.replace(region: MTLRegionMake2D(0, 0, n, n), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: n * 2) }; return x }
    func cloud(_ u: URL) -> MTLTexture? { guard let d = try? Data(contentsOf: u) else { return nil }; let n = u32(d, 0); let t = MTLTextureDescriptor(); t.textureType = .type3D; t.pixelFormat = .rg8Unorm; t.width = n; t.height = n; t.depth = n; t.mipmapLevelCount = 1; t.storageMode = .shared; let x = dev.makeTexture(descriptor: t); d.withUnsafeBytes { x?.replace(region: MTLRegionMake3D(0, 0, 0, n, n, n), mipmapLevel: 0, slice: 0, withBytes: $0.baseAddress! + 8, bytesPerRow: n * 2, bytesPerImage: n * n * 2) }; return x }
    /// text -> texture (labels in the scene)
    func text(_ title: String, _ sub: String, _ col: UIColor) -> (MTLTexture, CGSize)? {
        let a = NSMutableAttributedString(string: title, attributes: [.font: UIFont.systemFont(ofSize: 21, weight: .semibold), .foregroundColor: UIColor.white]); if !sub.isEmpty { a.append(NSAttributedString(string: "\n" + sub, attributes: [.font: UIFont.systemFont(ofSize: 15), .foregroundColor: UIColor(white: 1, alpha: 0.85)])) }
        let ps = NSMutableParagraphStyle(); ps.alignment = .center; a.addAttribute(.paragraphStyle, value: ps, range: NSRange(location: 0, length: a.length)); let r = a.boundingRect(with: CGSize(width: 360, height: 400), options: [.usesLineFragmentOrigin], context: nil); let sz = CGSize(width: ceil(r.width) + 26, height: ceil(r.height) + 16); let fm = UIGraphicsImageRendererFormat(); fm.scale = 3; fm.opaque = false
        let im = UIGraphicsImageRenderer(size: sz, format: fm).image { c in let p = UIBezierPath(roundedRect: CGRect(origin: .zero, size: sz).insetBy(dx: 1.5, dy: 1.5), cornerRadius: 9); UIColor(white: 0.04, alpha: 0.62).setFill(); p.fill(); col.setStroke(); p.lineWidth = 2; p.stroke(); a.draw(with: CGRect(x: 13, y: 8, width: r.width + 1, height: r.height + 1), options: [.usesLineFragmentOrigin], context: nil) }
        guard let cg = im.cgImage, let t = try? MTKTextureLoader(device: dev).newTexture(cgImage: cg, options: [.SRGB: false]) else { return nil }; return (t, sz) }
}
struct RasterI { var v: [Int16] = []; var n = 0; var x0: Float = 0, y0: Float = 0, dx: Float = 1, k: Float = 0.01
    init(_ dir: URL, _ j: [String: Any]) { n = Int(num(j["n"])); x0 = num(j["x0"]); y0 = num(j["y0"]); dx = num(j["dx"]); k = num(j["k"]); if let d = try? Data(contentsOf: dir.appendingPathComponent(j["file"] as? String ?? "")) { v = d.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) } } }
    func at(_ e: Float, _ nn: Float) -> Float { let fx = min(max((e - x0) / dx, 0), Float(n) - 1.001), fy = min(max((nn - y0) / dx, 0), Float(n) - 1.001); let i = Int(fx), j = Int(fy), a = fx - Float(i), b = fy - Float(j); let q = j * n + i; func g(_ o: Int) -> Float { Float(v[q + o]) }; return ((g(0) * (1 - a) + g(1) * a) * (1 - b) + (g(n) * (1 - a) + g(n + 1) * a) * b) * k } }

struct TreeInst { var x: Float, y: Float, z: Float; var h: UInt8, r: UInt8, t: UInt8, c: UInt8 }
struct TreeCell { var lo: F3, hi: F3; var start: Int, count: Int }
struct Chunk { var org: F3; var scale: Float; var v0: Int, i0: Int, ni: Int; var lo: F3, hi: F3 }
struct ZoneInfo { var name: String, rule: String; var kind: Int; var limit: Float; var p: [F2]; var lo: F2, hi: F2 }

final class FieldAssets {
    let id: String, name: String, place: String; let dir: URL; let near: RasterI, far: RasterI; let hNear, hFar, pa, pb, pc, pd, pe, mat, wa, wb, paint: MTLTexture
    let bldV: MTLBuffer, bldI: MTLBuffer; let bldIOffset: Int; var chunks: [Chunk] = []; let trees: MTLBuffer; var cells: [TreeCell] = []; let treeArr: [TreeInst]; let wires: MTLBuffer; let wireSeg: Int
    let rw: F4, rw2: F4; let rwHdg: Float; let pilot: F2, sock: F2; var zones: [ZoneInfo] = []; var starts: [String] = [], startPos: [F2] = []; var notes: [String] = []; let alt0: Float; var zmin: [[Float]] = [], zmax: [[Float]] = []; let latlon: (Double, Double)
    static let nOff: Float = -60, nRange: Float = 655.35, fOff: Float = -60, fRange: Float = 6553.5
    func ground(_ e: Float, _ n: Float) -> Float { max(abs(e), abs(n)) < 1535 ? near.at(e, n) : far.at(e, n) }
    init?(_ dir: URL, _ dev: MTLDevice) {
        self.dir = dir; let j = json(dir.appendingPathComponent("field.json")); let L = TexLoader(dev: dev); id = j["id"] as? String ?? "?"; name = j["name"] as? String ?? "?"; place = j["place"] as? String ?? ""; near = RasterI(dir, j["near"] as? [String: Any] ?? [:]); far = RasterI(dir, j["far"] as? [String: Any] ?? [:]); guard near.n > 1, far.n > 1 else { return nil }
        func x(_ f: String) -> MTLTexture? { L.xt(dir.appendingPathComponent(f)) }
        guard let a = L.height(near.v, near.n, near.k, Self.nOff), let b = L.height(far.v, far.n, far.k, Self.fOff), let t1 = x("pa.xt"), let t2 = x("pb.xt"), let t3 = x("pc.xt"), let t4 = x("pd.xt"), let t5 = x("pe.xt"), let t6 = x("mat.xt"), let t7 = L.raw(dir.appendingPathComponent("water_a.r8"), .r8Unorm, 2048, 1), let t8 = L.raw(dir.appendingPathComponent("water_b.r8"), .r8Unorm, 2048, 1) else { return nil }
        hNear = a; hFar = b; pa = t1; pb = t2; pc = t3; pd = t4; pe = t5; mat = t6; wa = t7; wb = t8; paint = L.r8(dir.appendingPathComponent("paint.r8"), 4096, 512)
        let bj = json(dir.appendingPathComponent("bld.json")); let nv = Int(num(bj["nv"])), ni = Int(num(bj["ni"])); guard let bd = try? Data(contentsOf: dir.appendingPathComponent("bld.bin"), options: .mappedIfSafe), bd.count >= nv * 16 + ni * 4 else { return nil }
        bldIOffset = 0; bldV = bd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: nv * 16, options: .storageModeShared)! }; bldI = bd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + nv * 16, length: ni * 4, options: .storageModeShared)! }
        for c in (bj["chunks"] as? [[Any]] ?? []) { let q = c.map { num($0) }; let i = c.map { ($0 as? NSNumber)?.intValue ?? 0 }; chunks.append(Chunk(org: F3(q[0], q[1], q[2]), scale: q[3], v0: i[4], i0: i[6], ni: i[7], lo: F3(q[8], q[9], q[10]), hi: F3(q[11], q[12], q[13]))) }
        let td = (try? Data(contentsOf: dir.appendingPathComponent("trees.bin"))) ?? Data(count: 16); trees = td.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: td.count, options: .storageModeShared)! }; treeArr = td.withUnsafeBytes { Array($0.bindMemory(to: TreeInst.self)) }
        let tj = json(dir.appendingPathComponent("trees.json")); let cs = num(tj["cell"]), x0 = num(tj["x0"]); for c in (tj["cells"] as? [[Any]] ?? []) { let q = nums(c); let lo = F3(x0 + q[0] * cs - 8, x0 + q[1] * cs - 8, q[4]), hi = F3(x0 + (q[0] + 1) * cs + 8, x0 + (q[1] + 1) * cs + 8, q[5]); cells.append(TreeCell(lo: lo, hi: hi, start: Int(q[2]), count: Int(q[3]))) }
        var w: [Float] = []; for x in (j["wires"] as? [[String: Any]] ?? []) { let p = nums(x["p"]); var i = 0; while i + 5 < p.count { w += p[i..<(i + 6)]; i += 3 } }; wireSeg = w.count / 6; if w.isEmpty { w = [0] }; wires = dev.makeBuffer(bytes: w, length: w.count * 4, options: .storageModeShared)!
        let r = j["runway"] as? [String: Any] ?? [:]; rwHdg = num(r["hdg"]); let h = rwHdg * .pi / 180; rw = F4(num(r["e"]), num(r["n"]), sin(h), cos(h)); rw2 = F4(num(r["len"]) / 2, num(r["wid"]) / 2, num(r["mat"]) == 6 ? 1 : 0, 0); let pl = nums(j["pilot"]), so = nums(j["windsock"]); pilot = F2(pl[0], pl[1]); sock = F2(so[0], so[1]); alt0 = num(j["alt0"]); let o = j["origin"] as? [NSNumber] ?? [25, 121]; latlon = (o[0].doubleValue, o[1].doubleValue)
        for z in (j["zones"] as? [[String: Any]] ?? []) { let q = nums(z["p"]); var p: [F2] = []; for i in 0..<(q.count / 2) { p.append(F2(q[2 * i], q[2 * i + 1])) }; if p.count < 3 { continue }; var lo = p[0], hi = p[0]; for v in p { lo = simd_min(lo, v); hi = simd_max(hi, v) }; zones.append(ZoneInfo(name: z["name"] as? String ?? "", rule: z["rule"] as? String ?? "", kind: Int(num(z["kind"])), limit: num(z["limit"]), p: p, lo: lo, hi: hi)) }
        notes = j["notes"] as? [String] ?? []
        for s in (j["starts"] as? [[String: Any]] ?? []) { starts.append(s["name"] as? String ?? "?"); startPos.append(F2(num(s["e"]), num(s["n"]))) }
        // bounds of the terrain quadtree (levels 3...9: node size 256 m ... 16 km) from a coarse sampling
        let base = 128; var mn = [Float](repeating: 1e9, count: base * base), mx = [Float](repeating: -1e9, count: base * base); for y in 0..<base { for x in 0..<base { var a: Float = 1e9, b: Float = -1e9; for v in 0...5 { for u in 0...5 { let e = -16384 + (Float(x) + Float(u) / 5) * 256, n = -16384 + (Float(y) + Float(v) / 5) * 256; let h = ground(e, n); a = min(a, h); b = max(b, h) } }; mn[y * base + x] = a - 8; mx[y * base + x] = b + 8 } }
        zmin = [mn]; zmax = [mx]; var n = base; while n > 1 { let m = n / 2; var a = [Float](repeating: 0, count: m * m), b = a; for y in 0..<m { for x in 0..<m { let i = 2 * y * n + 2 * x; let p = zmin.last!, q = zmax.last!; a[y * m + x] = min(min(p[i], p[i + 1]), min(p[i + n], p[i + n + 1])); b[y * m + x] = max(max(q[i], q[i + 1]), max(q[i + n], q[i + n + 1])) } }; zmin.append(a); zmax.append(b); n = m }
    }
}
/// crash model of the aircraft: rigid pieces (break.json / break.bin), in aircraft axes
final class BreakAssets {
    struct Part { var id = "", name = "", printed = false; var g: Float = 0; var stl = "" }; struct Body { var part = 0, i0 = 0, ni = 0; var c = F3(); var m: Float = 0 }
    var parts: [Part] = [], bodies: [Body] = []; let vb: MTLBuffer, ib: MTLBuffer; var extra: [(Int, MatU)] = []
    init?(_ dir: URL, _ dev: MTLDevice) { let j = json(dir.appendingPathComponent("break.json")); let nv = Int(num(j["nv"])), ni = Int(num(j["ni"])); guard nv > 0, let d = try? Data(contentsOf: dir.appendingPathComponent("break.bin")), d.count >= nv * 28 + ni * 4 else { return nil }
        vb = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: nv * 28, options: .storageModeShared)! }; ib = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + nv * 28, length: ni * 4, options: .storageModeShared)! }
        for p in (j["parts"] as? [[String: Any]] ?? []) { parts.append(Part(id: p["id"] as? String ?? "", name: p["name"] as? String ?? "", printed: p["kind"] as? String == "print", g: num(p["g"]), stl: p["stl"] as? String ?? "")) }
        for b in (j["bodies"] as? [[String: Any]] ?? []) { let c = nums(b["c"]); bodies.append(Body(part: Int(num(b["part"])), i0: Int(num(b["i0"])), ni: Int(num(b["ni"])), c: F3(c[0], c[1], c[2]), m: num(b["m"]))) }
        for m in (j["materials"] as? [[String: Any]] ?? []) { let c = nums(m["rgb"]); extra.append((Int(num(m["id"])), MatU(rgbRough: F4(c[0], c[1], c[2], num(m["rough"])), par: F4(num(m["metal"]), 0, 0, 0)))) } }
}
/// speed and angle-of-attack limits of the airframe (aircraft.json "limits")
struct Limits { var stall: Float = 12, alphaWarn: Float = 11.5, alphaStall: Float = 14, max: Float = 26, ne: Float = 30 }
final class AircraftAssets {
    struct Node { var id: String, kind: String; var ch = 0; var a = F3(), b = F3(); var r: Float = 0; var i0 = 0, ni = 0; var steer = "" }
    var nodes: [Node] = []; var mats: [MatU] = [], mats0: [MatU] = []; var limits = Limits(); let brk: BreakAssets?; let vb: MTLBuffer, ib: MTLBuffer; let cg: F3; var camPos = F3(0, 0.505, 0.03); var camPitch: Float = 0; var camFov: Float = 117; var name = "", version = ""
    init?(_ dir: URL, _ dev: MTLDevice) {
        let j = json(dir.appendingPathComponent("visual.json")); let nv = Int(num(j["nv"])), ni = Int(num(j["ni"])); brk = BreakAssets(dir, dev); guard nv > 0, let d = try? Data(contentsOf: dir.appendingPathComponent("model.bin")), d.count >= nv * 28 + ni * 4 else { return nil }
        vb = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: nv * 28, options: .storageModeShared)! }; ib = d.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + nv * 28, length: ni * 4, options: .storageModeShared)! }; let c = nums(j["cg"]); cg = F3(c[0], c[1], c[2])
        for n in (j["nodes"] as? [[String: Any]] ?? []) { var q = Node(id: n["id"] as? String ?? "", kind: n["kind"] as? String ?? "body"); q.ch = Int(num(n["ch"])); let a = nums(n["a"]), b = nums(n["b"]); if a.count == 3 { q.a = F3(a[0], a[1], a[2]) }; if b.count == 3 { q.b = F3(b[0], b[1], b[2]) }; q.r = num(n["r"]); q.i0 = Int(num(n["i0"])); q.ni = Int(num(n["ni"])); q.steer = n["steer"] as? String ?? ""; nodes.append(q) }
        for m in (j["materials"] as? [[String: Any]] ?? []) { let c = nums(m["rgb"]); mats.append(MatU(rgbRough: F4(c[0], c[1], c[2], num(m["rough"])), par: F4(num(m["metal"]), 0, 0, 0))) }; while mats.count < 16 { mats.append(MatU(rgbRough: F4(0.5, 0.5, 0.5, 0.6), par: F4())) }; for (i, m) in brk?.extra ?? [] where i < 16 { mats[i] = m }; mats0 = mats
        let aj = json(dir.appendingPathComponent("aircraft.json")); name = aj["name"] as? String ?? ""; version = aj["version"] as? String ?? ""; if let c = aj["camera"] as? [String: Any] { let p = nums(c["pos"]); if p.count == 3 { camPos = F3(p[0], p[1], p[2]) / 1000 }; camPitch = num(c["pitch"]); camFov = num(c["fov"]) }; if let l = aj["limits"] as? [String: Any] { limits = Limits(stall: num(l["v_stall"]), alphaWarn: num(l["alpha_warn"]), alphaStall: num(l["alpha_stall"]), max: num(l["v_max"]), ne: num(l["v_ne"])) }
    }
    /// colours of the printed parts: main, accent, covers (sRGB hex, nil = as delivered)
    func paint(_ c: [Int?]) { for (k, i) in [0, 1, 6].enumerated() { var m = mats0[i]; if k < c.count, let h = c[k] { func l(_ s: Int) -> Float { powf(Float((h >> s) & 255) / 255, 2.2) }; m.rgbRough = F4(l(16), l(8), l(0), m.rgbRough.w) }; mats[i] = m } }
}
final class SharedAssets {
    let fac, impA, impN, veg, groundA, groundN, noise, waves, cloud: MTLTexture; let vegV, vegI: MTLBuffer; var vegTypes: [(v0: Int, i0: Int, ni: Int)] = []; var treeU: [TreeTypeU] = []; var groundU: [F4] = []
    init?(_ dev: MTLDevice) {
        let L = TexLoader(dev: dev), s = Paths.data.appendingPathComponent("shared"); func x(_ f: String, _ a: Bool) -> MTLTexture? { L.xt(s.appendingPathComponent(f), array: a) }
        guard let a = x("facades.xt", true), let b = x("imp_a.xt", true), let c = x("imp_n.xt", true), let d = x("veg.xt", true), let e = x("ground_a.xt", true), let f = x("ground_n.xt", true), let g = x("noise.xt", false), let h = x("waves.xt", false), let i = L.cloud(s.appendingPathComponent("cloud.bin")) else { return nil }
        fac = a; impA = b; impN = c; veg = d; groundA = e; groundN = f; noise = g; waves = h; cloud = i
        let j = json(s.appendingPathComponent("veg.json")); let nv = Int(num(j["nv"])), ni = Int(num(j["ni"])); guard let vd = try? Data(contentsOf: s.appendingPathComponent("veg.bin")), vd.count >= nv * 24 + ni * 4 else { return nil }
        vegV = vd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress!, length: nv * 24, options: .storageModeShared)! }; vegI = vd.withUnsafeBytes { dev.makeBuffer(bytes: $0.baseAddress! + nv * 24, length: ni * 4, options: .storageModeShared)! }
        for t in (j["types"] as? [[String: Any]] ?? []) { let c = nums(t["c"]); vegTypes.append((Int(num(t["v0"])), Int(num(t["i0"])), Int(num(t["ni"])))); treeU.append(TreeTypeU(c: F4(c[0], c[1], c[2], num(t["R"])), r: F4(num(t["h"]), num(t["crown"]), 0, 0))) }
        let gj = json(s.appendingPathComponent("ground.json")); let sz = nums(gj["size"]); groundU = sz.map { F4($0, 0, 0, 0) } + ((gj["mean"] as? [[Any]] ?? []).map { let m = nums($0); return F4(m[0], m[1], m[2], 0) })
    }
}
