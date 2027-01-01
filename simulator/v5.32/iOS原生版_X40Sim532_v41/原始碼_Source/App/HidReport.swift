// HID report parsing, HOTAS mapping, calibration, and the Mac-to-iPhone control packet.
// Report layout is the T.Flight Hotas NEO descriptor measured on the owner's Mac:
// report ID 1, six 8-bit axes X Y Z Rz Rx Ry, one vendor byte, a 4-bit hat, 14 buttons, then vendor bytes.
import Foundation

enum HidAxis: String, CaseIterable, Codable {
    case x, y, z, rz, rx, ry
    var title: String {
        switch self {
        case .x: return "X"; case .y: return "Y"; case .z: return "Z"
        case .rz: return "Rz"; case .rx: return "Rx"; case .ry: return "Ry"
        }
    }
}

enum FlightChannel: String, CaseIterable, Codable {
    case roll, pitch, yaw, throttle, none
    var title: String {
        switch self {
        case .roll: return "副翼"; case .pitch: return "升降"; case .yaw: return "方向"
        case .throttle: return "油門"; case .none: return "不用"
        }
    }
}

struct AxisCal: Codable, Equatable {
    var min: Float = 0
    var center: Float = 0.5
    var max: Float = 1
}

struct HotasProfile: Codable, Equatable {
    /// Best guess from the Thrustmaster PC mapping diagram: X roll, Y pitch, twist Rz yaw, throttle lever Z.
    /// Rx/Ry are the ministick and are unused until the owner assigns them. Not verified on the physical stick.
    var assign: [HidAxis: FlightChannel] = [.x: .roll, .y: .pitch, .rz: .yaw, .z: .throttle, .rx: .none, .ry: .none]
    var invert: [HidAxis: Bool] = [.y: true]   // HID convention: Y grows when the stick is pulled back. Invert, then Input sends -pitch, so pull is nose up. Not verified on the stick.
    /// Give `ch` to `ax` and clear that channel from every other axis.
    mutating func assignChannel(_ ax: HidAxis, _ ch: FlightChannel) {
        if ch != .none {
            for other in HidAxis.allCases where other != ax && assign[other] == ch { assign[other] = FlightChannel.none }
        }
        assign[ax] = ch
    }
    var deadzone: Float = 0.04
    var cal: [HidAxis: AxisCal] = [:]
    var armButton = 0      // button 1, index 0
    var camButton = 1
    var pauseButton = 2
    var rtlButton = 3
    var modeButton = 4
    static let deviceKey = "044F:2801"
    static func load(_ key: String) -> HotasProfile {
        guard let d = UserDefaults.standard.data(forKey: "hotas." + key),
              let p = try? JSONDecoder().decode(HotasProfile.self, from: d) else { return HotasProfile() }
        return p
    }
    func save(_ key: String) {
        if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: "hotas." + key) }
    }
}

struct HidSample: Equatable {
    var raw: [HidAxis: Float] = [:]          // 0...1
    var buttons: [Bool] = Array(repeating: false, count: 14)
    var hat: Int = -1                        // -1 centered, else 0...7
    var vendor: [UInt8] = []
    var bytes: [UInt8] = []
}

enum HidReport {
    /// Parse a T.Flight Hotas NEO style report. `report` includes the report ID byte when `hasID` is true.
    static func parseNEO(_ report: [UInt8], hasID: Bool = true) -> HidSample? {
        var i = 0
        if hasID {
            guard report.count >= 11, report[0] == 1 else { return nil }
            i = 1
        } else {
            guard report.count >= 10 else { return nil }
        }
        guard report.count >= i + 10 else { return nil }
        var s = HidSample()
        let order: [HidAxis] = [.x, .y, .z, .rz, .rx, .ry]
        for (n, ax) in order.enumerated() { s.raw[ax] = Float(report[i + n]) / 255 }
        let hatButtons = i + 7
        let hat = Int(report[hatButtons] & 0x0f)
        s.hat = hat <= 7 ? hat : -1
        var bits = (UInt32(report[hatButtons]) >> 4)
        if report.count > hatButtons + 1 { bits |= UInt32(report[hatButtons + 1]) << 4 }
        if report.count > hatButtons + 2 { bits |= UInt32(report[hatButtons + 2]) << 12 }
        for b in 0..<14 { s.buttons[b] = (bits & (1 << b)) != 0 }
        if report.count > hatButtons + 3 { s.vendor = Array(report[(hatButtons + 3)...]) }
        s.bytes = report
        return s
    }

    static func channel(_ sample: HidSample, _ profile: HotasProfile, _ ch: FlightChannel) -> Float {
        guard let axis = HidAxis.allCases.first(where: { profile.assign[$0] == ch }) else { return 0 }
        guard let raw = sample.raw[axis] else { return 0 }
        let cal = profile.cal[axis] ?? AxisCal()
        var v: Float
        if ch == .throttle {
            let span = max(0.05, cal.max - cal.min)
            v = min(1, max(0, (raw - cal.min) / span))
        } else {
            if raw >= cal.center {
                let span = max(0.05, cal.max - cal.center)
                v = min(1, (raw - cal.center) / span)
            } else {
                let span = max(0.05, cal.center - cal.min)
                v = max(-1, (raw - cal.center) / span)
            }
            let d = max(0, min(0.4, profile.deadzone))
            if abs(v) < d { v = 0 } else { v = (v < 0 ? -1 : 1) * (abs(v) - d) / max(0.01, 1 - d) }
        }
        if profile.invert[axis] == true { v = ch == .throttle ? 1 - v : -v }
        return v
    }
}

/// One control frame sent from the Mac app to the iPhone app.
struct HotasPacket: Equatable {
    var token: UInt64 = 0
    var seq: UInt32 = 0
    var roll: Float = 0
    var pitch: Float = 0
    var yaw: Float = 0
    var throttle: Float = 0
    var buttons: UInt16 = 0
    var hat: Int8 = -1
    static let magic: [UInt8] = [0x58, 0x34, 0x30, 0x48] // X40H
    static let size = 35
    func encode() -> Data {
        var d = Data(HotasPacket.magic)
        func put32(_ v: UInt32) { var x = v.littleEndian; withUnsafeBytes(of: &x) { d.append(contentsOf: $0) } }
        func put64(_ v: UInt64) { var x = v.littleEndian; withUnsafeBytes(of: &x) { d.append(contentsOf: $0) } }
        func putf(_ v: Float) { put32(v.bitPattern) }
        put64(token); put32(seq); putf(roll); putf(pitch); putf(yaw); putf(throttle)
        var b = buttons.littleEndian; withUnsafeBytes(of: &b) { d.append(contentsOf: $0) }
        d.append(UInt8(bitPattern: hat))
        return d
    }
    static func decode(_ data: Data) -> HotasPacket? {
        guard data.count >= size, Array(data.prefix(4)) == magic else { return nil }
        func u32(_ o: Int) -> UInt32 { data.subdata(in: o..<(o + 4)).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self).littleEndian } }
        func u64(_ o: Int) -> UInt64 { data.subdata(in: o..<(o + 8)).withUnsafeBytes { $0.loadUnaligned(as: UInt64.self).littleEndian } }
        var p = HotasPacket()
        p.token = u64(4)
        p.seq = u32(12)
        p.roll = Float(bitPattern: u32(16)); p.pitch = Float(bitPattern: u32(20)); p.yaw = Float(bitPattern: u32(24)); p.throttle = Float(bitPattern: u32(28))
        guard p.roll.isFinite, p.pitch.isFinite, p.yaw.isFinite, p.throttle.isFinite else { return nil }
        p.roll = min(1, max(-1, p.roll)); p.pitch = min(1, max(-1, p.pitch)); p.yaw = min(1, max(-1, p.yaw))
        p.throttle = min(1, max(0, p.throttle))
        p.buttons = data.subdata(in: 32..<34).withUnsafeBytes { $0.loadUnaligned(as: UInt16.self).littleEndian }
        p.hat = Int8(bitPattern: data[34])
        guard p.hat >= -1 && p.hat <= 7 else { return nil }
        return p
    }
}

enum HotasSelfTest {
    static func run() -> String? {
        // Synthetic report: ID 1, X centred, Y at the low extreme, Z full, Rz centred, Rx/Ry centred, hat centred (8), button 1 down.
        var report: [UInt8] = [1, 128, 0, 255, 128, 128, 128, 0, 0x18, 0, 0, 0]
        // hat nibble 8 = centred. button 1 is bit 0 of the button field, which starts at the high nibble of byte 8.
        // 0x18 means hat=8 and button bit 0 set.
        guard let s = HidReport.parseNEO(report) else { return "parse failed" }
        if abs((s.raw[.x] ?? -1) - 128 / 255) > 0.01 { return "X \(s.raw[.x] ?? -1)" }
        if (s.raw[.y] ?? 1) > 0.01 { return "Y not at extreme" }
        if (s.raw[.z] ?? 0) < 0.99 { return "Z not full" }
        if s.hat != -1 { return "hat should be centred, got \(s.hat)" }
        if !s.buttons[0] || s.buttons[1] { return "button 1" }
        var profile = HotasProfile()
        let roll = HidReport.channel(s, profile, .roll)
        if abs(roll) > 0.05 { return "centred roll \(roll)" }
        let thr = HidReport.channel(s, profile, .throttle)
        if thr < 0.98 { return "throttle \(thr)" }
        // Default invert on Y: raw 0 becomes a positive channel. Input then sends -pitch. HID convention is that pull-back raises Y; that direction is not verified on the stick.
        let pit = HidReport.channel(s, profile, .pitch)
        if pit < 0.9 { return "pitch invert \(pit)" }
        report[8] = 0x08 // hat centred, no buttons
        guard let s2 = HidReport.parseNEO(report), !s2.buttons[0] else { return "button release" }
        var pkt = HotasPacket(); pkt.seq = 7; pkt.roll = 0.25; pkt.pitch = -0.5; pkt.yaw = 0.1; pkt.throttle = 0.8; pkt.buttons = 0x5; pkt.hat = 2
        guard let back = HotasPacket.decode(pkt.encode()), back == pkt else { return "packet round trip" }
        if HotasPacket.decode(Data([0, 1, 2])) != nil { return "short packet accepted" }
        if HidReport.parseNEO([2, 128, 0, 255, 128, 128, 128, 0, 0x18, 0, 0, 0]) != nil { return "other report id accepted" }
        let empty = HidReport.channel(HidSample(), profile, .throttle)
        if empty != 0 { return "empty throttle \(empty)" }
        profile.assignChannel(.rx, .throttle)
        if profile.assign[.z] != FlightChannel.none || profile.assign[.rx] != FlightChannel.throttle { return "axis conflict" }
        var nan = pkt; nan.roll = .nan
        if HotasPacket.decode(nan.encode()) != nil { return "nan packet accepted" }
        var wide = pkt; wide.roll = 4; wide.throttle = -2
        guard let clamped = HotasPacket.decode(wide.encode()), clamped.roll == 1, clamped.throttle == 0 else { return "packet clamp" }
        return nil
    }
}
