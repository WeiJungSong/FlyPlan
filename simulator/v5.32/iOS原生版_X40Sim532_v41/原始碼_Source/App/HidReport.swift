// HID report parsing, HOTAS mapping, calibration, and the Mac-to-iPhone control packet.
// The T.Flight Hotas NEO has two modes measured on the owner's Mac:
// 044F:2801 is the 8-bit Game Pad layout; 044F:2800 is the 16-bit Joystick layout.
// Reports are parsed from the HID report descriptor, not from a fixed byte layout.
import Foundation

enum HidAxis: String, CaseIterable, Codable {
    case x, y, z, rz, rx, ry, slider
    var title: String {
        switch self {
        case .x: return "X"; case .y: return "Y"; case .z: return "Z"
        case .rz: return "Rz"; case .rx: return "Rx"; case .ry: return "Ry"
        case .slider: return "Slider"
        }
    }
    static func fromGD(_ usage: UInt32) -> HidAxis? {
        switch usage {
        case 0x30: return .x; case 0x31: return .y; case 0x32: return .z
        case 0x33: return .rx; case 0x34: return .ry; case 0x35: return .rz
        case 0x36: return .slider
        default: return nil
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
    /// Measured on the owner's stick in 044F:2800 on 2027-01-01: X right = 1, Y pull back = 1, Rz clockwise = 1, Z forward = 0.
    /// Y is inverted so pull-back becomes a negative pitch channel. Input then sends -pitch, and positive radio pitch is nose up.
    /// Z is inverted so pushing the lever forward is full throttle. 2801 was not in that movement test; it uses the same inversion until measured.
    /// Rx/Ry are the ministick and Slider did not move. Both stay unused.
    var assign: [HidAxis: FlightChannel] = [.x: .roll, .y: .pitch, .rz: .yaw, .z: .throttle, .rx: .none, .ry: .none, .slider: .none]
    var invert: [HidAxis: Bool] = [.y: true, .z: true]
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
    static let deviceKey = "044F:2800"
    static func load(_ key: String) -> HotasProfile {
        guard let d = UserDefaults.standard.data(forKey: "hotas." + key),
              var p = try? JSONDecoder().decode(HotasProfile.self, from: d) else { return HotasProfile() }
        // Profiles saved before the 2027-01-01 measurement have no Z invert flag. Forward is Z = 0, so add the inversion once.
        if p.invert[.z] == nil { p.invert[.z] = true }
        return p
    }
    func save(_ key: String) {
        if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: "hotas." + key) }
    }
}

struct HidSample: Equatable {
    var raw: [HidAxis: Float] = [:]          // 0...1
    var buttons: [Bool] = Array(repeating: false, count: 15)
    var hat: Int = -1                        // -1 centered, else 0...7
    var vendor: [UInt8] = []
    var bytes: [UInt8] = []
}

/// Input fields extracted from a HID report descriptor.
struct HidField: Equatable {
    var reportID: UInt8
    var usagePage: UInt32
    var usage: UInt32
    var bitOffset: Int
    var bitSize: Int
    var logicalMin: Int
    var logicalMax: Int
}

struct HidLayout: Equatable {
    var fields: [HidField] = []
    var usesReportID = false

    static func hex(_ text: String) -> [UInt8] {
        var out: [UInt8] = []
        var i = text.startIndex
        while i < text.endIndex {
            let j = text.index(i, offsetBy: 2)
            out.append(UInt8(text[i..<j], radix: 16) ?? 0)
            i = j
        }
        return out
    }

    /// 044F:2800 Joystick descriptor measured on the owner's Mac.
    static let neo2800 = hex("05010904a10185010939150025073500463b016514750495018142650005091901290f15002501350045017501950f81029505810305010930093109320933093409350936150027ffff0000350047ffff000075109507810206f0ff0950150026ff00350046ff007508952e8103094785f2150026ff007508953fb102094885f37508953fb10285bf06bfff0901150026ff007508953f81020902910285040903810209049102c0")
    /// 044F:2801 Game Pad descriptor measured earlier the same day.
    static let neo2801 = hex("05010905a1018501093009310932093509330934150026ff007508950681020600ff09209501810205010939150025073500463b016514750495018142650005091901290e150025017501950e81020600ff0921950e81020600ff0922150026ff0075089534810285020923952f910285030a2128952fb102c006f0ff0940a10185f00947953fb10285f10948953fb10285f20949950fb102c0")

    static func parse(_ descriptor: [UInt8]) -> HidLayout? {
        var layout = HidLayout()
        var usagePage: UInt32 = 0
        var usages: [UInt32] = []
        var usageMin: UInt32?
        var usageMax: UInt32?
        var logicalMin = 0
        var logicalMax = 0
        var reportSize = 0
        var reportCount = 0
        var reportID: UInt8 = 0
        var bitOffset: [UInt8: Int] = [:]
        var i = 0
        func u32(_ n: Int, signed: Bool) -> Int {
            var v = 0
            for b in 0..<n { v |= Int(descriptor[i + b]) << (8 * b) }
            if signed && n > 0 && n < 4 {
                let bits = n * 8
                if (v & (1 << (bits - 1))) != 0 { v -= 1 << bits }
            }
            return v
        }
        while i < descriptor.count {
            let prefix = descriptor[i]
            i += 1
            if prefix == 0xFE {
                guard i + 1 < descriptor.count else { return nil }
                let size = Int(descriptor[i])
                i += 2 + size
                continue
            }
            let sizeCode = Int(prefix & 0x03)
            let size = sizeCode == 3 ? 4 : sizeCode
            let type = (prefix >> 2) & 0x03
            let tag = prefix >> 4
            guard i + size <= descriptor.count else { return nil }
            let raw = u32(size, signed: false)
            let signedValue = u32(size, signed: true)
            i += size
            if type == 0 { // Main
                if tag == 0x8 { // Input
                    let constant = (raw & 0x01) != 0
                    var assigned: [UInt32] = []
                    if let lo = usageMin, let hi = usageMax, hi >= lo {
                        assigned = (0..<reportCount).map { lo + UInt32(min($0, Int(hi - lo))) }
                    } else if !usages.isEmpty {
                        assigned = (0..<reportCount).map { usages[min($0, usages.count - 1)] }
                    }
                    var offset = bitOffset[reportID] ?? 0
                    if !constant {
                        for n in 0..<reportCount {
                            let usage = n < assigned.count ? assigned[n] : 0
                            layout.fields.append(HidField(reportID: reportID, usagePage: usagePage, usage: usage, bitOffset: offset, bitSize: reportSize, logicalMin: logicalMin, logicalMax: logicalMax))
                            offset += reportSize
                        }
                    } else {
                        offset += reportSize * reportCount
                    }
                    bitOffset[reportID] = offset
                }
                usages.removeAll()
                usageMin = nil
                usageMax = nil
            } else if type == 1 { // Global
                switch tag {
                case 0x0: usagePage = UInt32(raw)
                case 0x1: logicalMin = signedValue
                case 0x2: logicalMax = logicalMin < 0 ? signedValue : raw
                case 0x7: reportSize = raw
                case 0x8:
                    reportID = UInt8(raw & 0xff)
                    layout.usesReportID = true
                case 0x9: reportCount = raw
                default: break
                }
            } else if type == 2 { // Local
                switch tag {
                case 0x0: usages.append(UInt32(raw))
                case 0x1: usageMin = UInt32(raw)
                case 0x2: usageMax = UInt32(raw)
                default: break
                }
            }
        }
        return layout.fields.isEmpty ? nil : layout
    }

    func sample(_ report: [UInt8]) -> HidSample? {
        guard !report.isEmpty else { return nil }
        let id: UInt8
        let payload: ArraySlice<UInt8>
        if usesReportID {
            id = report[0]
            payload = report.dropFirst()
        } else {
            id = 0
            payload = report[...]
        }
        let mine = fields.filter { $0.reportID == id }
        guard !mine.isEmpty else { return nil }
        let bytes = Array(payload)
        var s = HidSample()
        s.bytes = report
        s.hat = -1
        for field in mine {
            guard field.bitSize > 0, field.bitSize <= 32 else { continue }
            let value = Self.bits(bytes, field.bitOffset, field.bitSize)
            if field.usagePage == 0x01, let axis = HidAxis.fromGD(field.usage) {
                let span = field.logicalMax - field.logicalMin
                let signed = Self.signed(value, field.bitSize, field.logicalMin < 0)
                s.raw[axis] = span > 0 ? min(1, max(0, Float(signed - field.logicalMin) / Float(span))) : 0
            } else if field.usagePage == 0x01 && field.usage == 0x39 {
                let hat = Self.signed(value, field.bitSize, field.logicalMin < 0)
                s.hat = (hat >= 0 && hat <= 7) ? hat : -1
            } else if field.usagePage == 0x09, field.usage >= 1, field.usage <= 15 {
                s.buttons[Int(field.usage) - 1] = value != 0
            }
        }
        return s.raw.isEmpty ? nil : s
    }

    private static func bits(_ bytes: [UInt8], _ start: Int, _ count: Int) -> UInt32 {
        var v: UInt32 = 0
        for i in 0..<count {
            let bit = start + i
            let byte = bit / 8
            if byte < bytes.count, (bytes[byte] & (1 << (bit % 8))) != 0 { v |= 1 << i }
        }
        return v
    }

    private static func signed(_ value: UInt32, _ size: Int, _ signed: Bool) -> Int {
        if signed && size > 0 && size < 32 && (value & (1 << (size - 1))) != 0 {
            return Int(value) - (1 << size)
        }
        return Int(value)
    }
}

enum HidReport {
    /// Parse one input report with a layout built from the device descriptor.
    static func parse(_ report: [UInt8], layout: HidLayout) -> HidSample? {
        layout.sample(report)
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
        guard let layout2801 = HidLayout.parse(HidLayout.neo2801) else { return "2801 descriptor" }
        // Synthetic 2801 report: ID 1, X centred, Y at the low extreme, Z full, Rz centred, Rx/Ry centred, hat centred (8), button 1 down.
        var report: [UInt8] = [1, 128, 0, 255, 128, 128, 128, 0, 0x18, 0, 0, 0]
        // hat nibble 8 = centred. button 1 is bit 0 of the button field, which starts at the high nibble of byte 8.
        // 0x18 means hat=8 and button bit 0 set.
        guard let s = HidReport.parse(report, layout: layout2801) else { return "parse failed" }
        if abs((s.raw[.x] ?? -1) - 128 / 255) > 0.01 { return "X \(s.raw[.x] ?? -1)" }
        if (s.raw[.y] ?? 1) > 0.01 { return "Y not at extreme" }
        if (s.raw[.z] ?? 0) < 0.99 { return "Z not full" }
        if s.hat != -1 { return "hat should be centred, got \(s.hat)" }
        if !s.buttons[0] || s.buttons[1] { return "button 1" }
        var profile = HotasProfile()
        let roll = HidReport.channel(s, profile, .roll)
        if abs(roll) > 0.05 { return "centred roll \(roll)" }
        // 2801 Z direction was not remeasured. The default profile inverts Z, so raw 255 is idle throttle.
        let thr = HidReport.channel(s, profile, .throttle)
        if thr > 0.02 { return "2801 inverted throttle \(thr)" }
        // Measured: pull back is Y = 1. The synthetic report uses Y = 0, the forward extreme. After the default invert that channel is positive; Input sends -pitch, so forward is nose down.
        let pit = HidReport.channel(s, profile, .pitch)
        if pit < 0.9 { return "pitch invert \(pit)" }
        report[8] = 0x08 // hat centred, no buttons
        guard let s2 = HidReport.parse(report, layout: layout2801), !s2.buttons[0] else { return "button release" }
        var pkt = HotasPacket(); pkt.seq = 7; pkt.roll = 0.25; pkt.pitch = -0.5; pkt.yaw = 0.1; pkt.throttle = 0.8; pkt.buttons = 0x5; pkt.hat = 2
        guard let back = HotasPacket.decode(pkt.encode()), back == pkt else { return "packet round trip" }
        if HotasPacket.decode(Data([0, 1, 2])) != nil { return "short packet accepted" }
        if HidReport.parse([2, 128, 0, 255, 128, 128, 128, 0, 0x18, 0, 0, 0], layout: layout2801) != nil { return "other report id accepted" }
        guard let layout2800 = HidLayout.parse(HidLayout.neo2800) else { return "2800 descriptor" }
        // Idle 044F:2800 report captured on the owner's Mac. Hat 8 is null. Z is the only off-centre axis.
        // Forward is Z = 0, so throttle is inverted. Rest Z 39386/65535 is about 0.601, and inverted throttle is about 0.399.
        var rest: [UInt8] = [0x01, 0x08, 0x00, 0x00, 0x00, 0x80, 0x00, 0x80, 0xda, 0x99, 0x00, 0x80, 0x00, 0x80, 0x00, 0x80, 0x00, 0x80, 0x00, 0xff, 0xff, 0xff, 0xff, 0x00, 0x80]
        rest += Array(repeating: 0, count: 39)
        guard rest.count == 64, let idle = HidReport.parse(rest, layout: layout2800) else { return "2800 rest parse" }
        let centre = Float(32768) / 65535
        for ax in [HidAxis.x, .y, .rx, .ry, .rz, .slider] {
            if abs((idle.raw[ax] ?? -1) - centre) > 0.001 { return "2800 \(ax.title) \(idle.raw[ax] ?? -1)" }
        }
        let z = Float(39386) / 65535
        if abs((idle.raw[.z] ?? -1) - z) > 0.001 { return "2800 Z \(idle.raw[.z] ?? -1)" }
        if idle.hat != -1 { return "2800 hat \(idle.hat)" }
        if idle.buttons.contains(true) { return "2800 buttons" }
        let restProfile = HotasProfile()
        if abs(HidReport.channel(idle, restProfile, .roll)) > 0.02 { return "2800 roll" }
        if abs(HidReport.channel(idle, restProfile, .pitch)) > 0.02 { return "2800 pitch" }
        if abs(HidReport.channel(idle, restProfile, .yaw)) > 0.02 { return "2800 yaw" }
        let restThr = HidReport.channel(idle, restProfile, .throttle)
        if abs(restThr - 0.399) > 0.01 { return "2800 throttle \(restThr)" }
        var forward = rest
        forward[8] = 0; forward[9] = 0 // Z = 0, lever fully forward
        guard let fwd = HidReport.parse(forward, layout: layout2800) else { return "2800 forward parse" }
        let fwdThr = HidReport.channel(fwd, restProfile, .throttle)
        if fwdThr < 0.99 { return "2800 forward throttle \(fwdThr)" }
        // Pull back is Y = 1. After invert and the radio sign flip, that must be nose up. Check the channel here; Input applies the sign.
        var pulled = rest
        pulled[6] = 0xff; pulled[7] = 0xff
        guard let backStick = HidReport.parse(pulled, layout: layout2800) else { return "2800 pull parse" }
        if HidReport.channel(backStick, restProfile, .pitch) > -0.9 { return "2800 pull pitch" }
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
