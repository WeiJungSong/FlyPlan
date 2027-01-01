// USB HID reader for the T.Flight Hotas NEO only. IOHIDManager is public on Mac Catalyst and is not in the public iOS SDK.
// Other joysticks and gamepads stay on the GameController path.
import Foundation
#if targetEnvironment(macCatalyst)
import IOKit
import IOKit.hid
#endif

final class HidStick: ObservableObject {
    static let shared = HidStick()
    static let vendorID = 0x044F
    static let productIDs: Set<Int> = [0x2800, 0x2801]
    @Published private(set) var connected = false
    @Published private(set) var name = ""
    @Published private(set) var modeLabel = ""
    @Published private(set) var hidStatus = "尚未偵測到 T.Flight Hotas NEO"
    @Published private(set) var sample = HidSample()
    @Published var profile = HotasProfile.load(HotasProfile.deviceKey)
    @Published var calibrating = false
    private(set) var deviceKey = HotasProfile.deviceKey
    private var calBefore: [HidAxis: AxisCal] = [:]
    #if targetEnvironment(macCatalyst)
    private var manager: IOHIDManager?
    private var device: IOHIDDevice?
    private var reportBuf: UnsafeMutablePointer<UInt8>?
    private var reportLen = 0
    private var layout: HidLayout?
    private var openVID = 0
    private var openPID = 0
    private var lastLog = Date.distantPast
    private var logHID: Bool { ProcessInfo.processInfo.environment["X40_HID_LOG"] == "1" }
    #endif

    func start() {
        #if targetEnvironment(macCatalyst)
        guard manager == nil else { return }
        let m = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let match: [[String: Any]] = [
            [kIOHIDVendorIDKey: HidStick.vendorID, kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Joystick],
            [kIOHIDVendorIDKey: HidStick.vendorID, kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_GamePad]
        ]
        IOHIDManagerSetDeviceMatchingMultiple(m, match as CFArray)
        let ctx = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(m, { ctx, _, _, dev in
            Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue().attach(dev)
        }, ctx)
        IOHIDManagerRegisterDeviceRemovalCallback(m, { ctx, _, _, dev in
            Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue().detach(dev)
        }, ctx)
        IOHIDManagerScheduleWithRunLoop(m, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
        let opened = IOHIDManagerOpen(m, IOOptionBits(kIOHIDOptionsTypeNone))
        manager = m
        if opened != kIOReturnSuccess {
            hidStatus = "無法開啟 HID（\(opened)）"
        }
        #endif
    }

    func saveProfile() { profile.save(deviceKey) }

    func assign(_ ax: HidAxis, _ ch: FlightChannel) {
        profile.assignChannel(ax, ch)
        saveProfile()
    }

    func beginCalibration() {
        calibrating = true
        calBefore = profile.cal
        for ax in HidAxis.allCases {
            let v = sample.raw[ax] ?? profile.cal[ax]?.center ?? 0.5
            profile.cal[ax] = AxisCal(min: v, center: v, max: v)
        }
    }

    func finishCalibration() {
        calibrating = false
        for ax in HidAxis.allCases {
            var c = profile.cal[ax] ?? AxisCal()
            if c.max - c.min < 0.2 {
                if let old = calBefore[ax] { profile.cal[ax] = old } else { profile.cal.removeValue(forKey: ax) }
                continue
            }
            let now = sample.raw[ax] ?? c.center
            c.center = now
            if c.center <= c.min || c.center >= c.max { c.center = (c.min + c.max) / 2 }
            profile.cal[ax] = c
        }
        saveProfile()
    }

    func noteCalibrationSample() {
        guard calibrating else { return }
        for ax in HidAxis.allCases {
            guard let v = sample.raw[ax] else { continue }
            var c = profile.cal[ax] ?? AxisCal(min: v, center: v, max: v)
            c.min = min(c.min, v); c.max = max(c.max, v)
            profile.cal[ax] = c
        }
    }

    /// Capture the current stick position as the centre. Call while the stick is released.
    func captureCenter() {
        for ax in HidAxis.allCases {
            guard let v = sample.raw[ax] else { continue }
            var c = profile.cal[ax] ?? AxisCal()
            c.center = v
            profile.cal[ax] = c
        }
        saveProfile()
    }

    #if targetEnvironment(macCatalyst)
    private func attach(_ dev: IOHIDDevice) {
        if IOHIDDeviceGetProperty(dev, "GCSyntheticDevice" as CFString) as? Bool == true { return }
        let vid = IOHIDDeviceGetProperty(dev, kIOHIDVendorIDKey as CFString) as? Int ?? 0
        let pid = IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int ?? 0
        let usagePage = IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsagePageKey as CFString) as? Int ?? 0
        let usage = IOHIDDeviceGetProperty(dev, kIOHIDPrimaryUsageKey as CFString) as? Int ?? 0
        let joystick = usagePage == kHIDPage_GenericDesktop && (usage == kHIDUsage_GD_Joystick || usage == kHIDUsage_GD_GamePad)
        guard vid == HidStick.vendorID && (HidStick.productIDs.contains(pid) || joystick) else { return }
        if let open = device { detach(open) }
        let opened = IOHIDDeviceOpen(dev, IOOptionBits(kIOHIDOptionsTypeNone))
        guard opened == kIOReturnSuccess else {
            DispatchQueue.main.async { self.connected = false; self.hidStatus = "搖桿開啟失敗（\(opened)）" }
            return
        }
        let reported = IOHIDDeviceGetProperty(dev, kIOHIDMaxInputReportSizeKey as CFString) as? Int ?? 64
        let len = max(64, reported)
        releaseBuffer()
        let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: len)
        buf.initialize(repeating: 0, count: len)
        reportBuf = buf
        reportLen = len
        let ctx = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(dev, buf, len, { ctx, _, _, _, _, report, count in
            let stick = Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue()
            let bytes = Array(UnsafeBufferPointer(start: report, count: count))
            stick.ingest(bytes)
        }, ctx)
        device = dev
        openVID = vid
        openPID = pid
        deviceKey = String(format: "%04X:%04X", vid, pid)
        profile = HotasProfile.load(deviceKey)
        if let data = IOHIDDeviceGetProperty(dev, kIOHIDReportDescriptorKey as CFString) as? Data {
            layout = HidLayout.parse(Array(data))
        } else {
            layout = nil
        }
        let product = IOHIDDeviceGetProperty(dev, kIOHIDProductKey as CFString) as? String ?? "T.Flight Hotas NEO"
        let mode = String(format: "%04X:%04X", vid, pid)
        if logHID { NSLog("X40_HID connect %@ %@", mode, product) }
        DispatchQueue.main.async {
            self.connected = false
            self.name = product
            self.modeLabel = mode
            self.sample = HidSample()
            self.hidStatus = self.layout == nil ? "讀不到 \(product) 的報告描述" : "已找到 \(product)，等待第一筆資料"
        }
    }

    private func detach(_ dev: IOHIDDevice) {
        guard device == dev else { return }
        if let buf = reportBuf {
            IOHIDDeviceRegisterInputReportCallback(dev, buf, reportLen, nil, nil)
        }
        IOHIDDeviceClose(dev, IOOptionBits(kIOHIDOptionsTypeNone))
        device = nil
        layout = nil
        releaseBuffer()
        if logHID { NSLog("X40_HID disconnect %04X:%04X", openVID, openPID) }
        DispatchQueue.main.async {
            self.connected = false
            self.name = ""
            self.modeLabel = ""
            self.sample = HidSample()
            self.hidStatus = "尚未偵測到 T.Flight Hotas NEO"
        }
    }

    private func releaseBuffer() {
        if let buf = reportBuf {
            buf.deinitialize(count: reportLen)
            buf.deallocate()
        }
        reportBuf = nil
        reportLen = 0
    }

    private func ingest(_ bytes: [UInt8]) {
        guard let layout, let parsed = HidReport.parse(bytes, layout: layout) else { return }
        DispatchQueue.main.async {
            self.sample = parsed
            self.noteCalibrationSample()
            if !self.connected {
                self.connected = true
                self.hidStatus = "已連接 \(self.name)"
            }
            self.logSample(parsed)
        }
    }

    private func logSample(_ sample: HidSample) {
        guard logHID, Date().timeIntervalSince(lastLog) >= 0.2 else { return }
        lastLog = Date()
        let axes = HidAxis.allCases.map { String(format: "%@=%.3f", $0.title, sample.raw[$0] ?? -1) }.joined(separator: " ")
        let pressed = sample.buttons.enumerated().compactMap { $0.element ? String($0.offset + 1) : nil }.joined(separator: ",")
        let roll = HidReport.channel(sample, profile, .roll)
        let pitch = HidReport.channel(sample, profile, .pitch)
        let yaw = HidReport.channel(sample, profile, .yaw)
        let thr = HidReport.channel(sample, profile, .throttle)
        NSLog("X40_HID %@ hat=%d buttons=%@ map roll=%.3f pitch=%.3f yaw=%.3f thr=%.3f", axes, sample.hat, pressed.isEmpty ? "-" : pressed, roll, pitch, yaw, thr)
    }
    #endif
}
