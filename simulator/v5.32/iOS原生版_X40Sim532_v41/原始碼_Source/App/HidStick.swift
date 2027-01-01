// Generic USB HID joystick reader. IOHIDManager is public on Mac Catalyst and is not in the public iOS SDK.
import Foundation
#if targetEnvironment(macCatalyst)
import IOKit
import IOKit.hid
#endif

final class HidStick: ObservableObject {
    static let shared = HidStick()
    @Published private(set) var connected = false
    @Published private(set) var name = ""
    @Published private(set) var sample = HidSample()
    @Published var profile = HotasProfile.load(HotasProfile.deviceKey)
    @Published var calibrating = false
    private(set) var deviceKey = HotasProfile.deviceKey
    #if targetEnvironment(macCatalyst)
    private var manager: IOHIDManager?
    private var device: IOHIDDevice?
    private var buffer = [UInt8](repeating: 0, count: 64)
    #endif

    func start() {
        #if targetEnvironment(macCatalyst)
        guard manager == nil else { return }
        let m = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let match: [[String: Any]] = [
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Joystick],
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_GamePad]
        ]
        IOHIDManagerSetDeviceMatchingMultiple(m, match as CFArray)
        let ctx = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(m, { ctx, _, _, dev in
            Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue().attach(dev)
        }, ctx)
        IOHIDManagerRegisterDeviceRemovalCallback(m, { ctx, _, _, dev in
            Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue().detach(dev)
        }, ctx)
        IOHIDManagerScheduleWithRunLoop(m, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDManagerOpen(m, IOOptionBits(kIOHIDOptionsTypeNone))
        manager = m
        #endif
    }

    func saveProfile() { profile.save(deviceKey) }

    func beginCalibration() {
        calibrating = true
        for ax in HidAxis.allCases { profile.cal[ax] = AxisCal(min: 0.5, center: 0.5, max: 0.5) }
    }

    func finishCalibration() {
        calibrating = false
        for ax in HidAxis.allCases {
            var c = profile.cal[ax] ?? AxisCal()
            if c.max - c.min < 0.2 { c = AxisCal() }
            if c.center <= c.min || c.center >= c.max { c.center = (c.min + c.max) / 2 }
            profile.cal[ax] = c
        }
        saveProfile()
    }

    func noteCalibrationSample() {
        guard calibrating else { return }
        for ax in HidAxis.allCases {
            let v = sample.raw[ax] ?? 0.5
            var c = profile.cal[ax] ?? AxisCal(min: v, center: v, max: v)
            c.min = min(c.min, v); c.max = max(c.max, v)
            profile.cal[ax] = c
        }
    }

    /// Capture the current stick position as the centre. Call while the stick is released.
    func captureCenter() {
        for ax in HidAxis.allCases {
            var c = profile.cal[ax] ?? AxisCal()
            c.center = sample.raw[ax] ?? 0.5
            profile.cal[ax] = c
        }
        saveProfile()
    }

    #if targetEnvironment(macCatalyst)
    private func attach(_ dev: IOHIDDevice) {
        if IOHIDDeviceGetProperty(dev, "GCSyntheticDevice" as CFString) as? Bool == true { return }
        let vid = IOHIDDeviceGetProperty(dev, kIOHIDVendorIDKey as CFString) as? Int ?? 0
        let pid = IOHIDDeviceGetProperty(dev, kIOHIDProductIDKey as CFString) as? Int ?? 0
        // Prefer the owner's stick. Other generic joysticks are accepted if nothing is open yet.
        if device != nil && !(vid == 0x044F && pid == 0x2801) { return }
        if device != nil && vid == 0x044F && pid == 0x2801 { detach(device!) }
        IOHIDDeviceOpen(dev, IOOptionBits(kIOHIDOptionsTypeNone))
        let ctx = Unmanaged.passUnretained(self).toOpaque()
        buffer.withUnsafeMutableBufferPointer { buf in
            IOHIDDeviceRegisterInputReportCallback(dev, buf.baseAddress!, buf.count, { ctx, _, _, _, _, report, len in
                let stick = Unmanaged<HidStick>.fromOpaque(ctx!).takeUnretainedValue()
                let bytes = Array(UnsafeBufferPointer(start: report, count: len))
                stick.ingest(bytes)
            }, ctx)
        }
        device = dev
        deviceKey = String(format: "%04X:%04X", vid, pid)
        profile = HotasProfile.load(deviceKey)
        let product = IOHIDDeviceGetProperty(dev, kIOHIDProductKey as CFString) as? String ?? "HID 搖桿"
        DispatchQueue.main.async { self.connected = true; self.name = product }
    }

    private func detach(_ dev: IOHIDDevice) {
        guard device == dev else { return }
        IOHIDDeviceClose(dev, IOOptionBits(kIOHIDOptionsTypeNone))
        device = nil
        DispatchQueue.main.async { self.connected = false; self.name = ""; self.sample = HidSample() }
    }

    private func ingest(_ bytes: [UInt8]) {
        let parsed = HidReport.parseNEO(bytes, hasID: true) ?? HidReport.parseNEO(bytes, hasID: false)
        guard let parsed else { return }
        DispatchQueue.main.async {
            self.sample = parsed
            self.noteCalibrationSample()
        }
    }
    #endif
}
