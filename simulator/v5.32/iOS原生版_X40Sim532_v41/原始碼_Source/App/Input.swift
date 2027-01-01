// Transmitter emulation: extended game controller, touch sticks, and (Mac) keyboard -> sticks and switches of the RadioMaster Pocket.
import Foundation
import GameController
import simd

final class Input {
    var radio = X40Radio(); var zoom = false; var settings = Settings(); var onButton: ((Game.Btn) -> Void)?; var onKey: ((KeyAct) -> Void)?; private(set) var connected = false; var touchL = F2(), touchR = F2(); var touchThr: Float = 0; var orbit = F2(), orbitZoom: Float = 0; var ignorePad = false; var held = -1 /* gimbal of the 3D transmitter held by a finger: goes before the controller */; private var l1: Float = 0, l1Done = false; private var last: [String: Bool] = [:]; private var hold: Float = 0; private var padBrake: Int32 = 0; private var fired = false; private(set) var name = ""; private(set) var stickL = F2(0, -1), stickR = F2()            // position of the gimbals as drawn
    var virtualPad: PadSample?; var useVirtualPad = false
    var typing = false; var replaying = false
    private var keyThrottle: Float?
    private var leverAnchor: Float = -1
    private var keys: Set<UInt16> = []; private var keyChars: Set<String> = []; private var pressChars: Set<String> = []; private var gcKeys: Set<UInt16> = []; private var gcChars: Set<String> = []; private var keyLast: [String: Bool] = [:]
    enum KeyAct { case help, pause, space, replaySeek(Float), replayRateStep(Int), hangarOrbit(Float, Float), hangarZoom(Float), lessonNext, lessonPrev, startFly }
    init() {
        radio.sb_mode = 0; GCController.startWirelessControllerDiscovery {}
        NotificationCenter.default.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] _ in self?.refreshPad() }
        NotificationCenter.default.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] _ in self?.refreshPad() }
        if ProcessInfo.processInfo.environment["X40_VIRTUAL_PAD"] == "1" { useVirtualPad = true; virtualPad = PadSample() }
    }
    func reset() { radio.throttle = 0; radio.sa_arm = 0; radio.sc_auto = 0; radio.sb_mode = 0; radio.sd_manual = 0; radio.se_fence_off = 0; radio.s1_knob = 0; radio.se_brake = 0; touchThr = 0; touchL = F2(); touchR = F2(); stickL = F2(0, -1); stickR = F2(); keyThrottle = nil; leverAnchor = -1 }
    func noteKey(_ code: UInt16, down: Bool, chars: String) { let c = chars.lowercased(); if down { keys.insert(code); if !c.isEmpty { keyChars.insert(c); pressChars.insert(c) } } else { keys.remove(code); if !c.isEmpty { pressChars.remove(c); keyChars.remove(c) } } }
    func noteChars(_ s: String, down: Bool) { let c = s.lowercased(); if down { keyChars.insert(c) } else if !pressChars.contains(c) { keyChars.remove(c) } }
    private func refreshPad() { let pad = currentPad(); connected = pad != nil || useVirtualPad; name = useVirtualPad ? "虛擬搖桿" : (GCController.controllers().first { $0.extendedGamepad != nil }?.vendorName ?? "") }
    private func currentPad() -> PadSample? {
        if ignorePad { return nil }
        if useVirtualPad { return virtualPad ?? PadSample() }
        guard let g = GCController.controllers().first(where: { $0.extendedGamepad != nil })?.extendedGamepad else { return nil }
        var p = PadSample(); p.lx = g.leftThumbstick.xAxis.value; p.ly = g.leftThumbstick.yAxis.value; p.rx = g.rightThumbstick.xAxis.value; p.ry = g.rightThumbstick.yAxis.value
        p.a = g.buttonA.isPressed; p.b = g.buttonB.isPressed; p.x = g.buttonX.isPressed; p.y = g.buttonY.isPressed; p.lb = g.leftShoulder.isPressed; p.rb = g.rightShoulder.isPressed; p.menu = g.buttonMenu.isPressed; p.options = g.buttonOptions?.isPressed ?? false
        p.lt = g.leftTrigger.value; p.rt = g.rightTrigger.value; p.du = g.dpad.up.isPressed; p.dd = g.dpad.down.isPressed; p.dl = g.dpad.left.isPressed; p.dr = g.dpad.right.isPressed; return p
    }
    private func shape(_ x: Float) -> Float { StickMap.shape(x, expo: settings.expo, dead: settings.deadzone) }
    private func edge(_ k: String, _ v: Bool, _ b: Game.Btn) { if v && !(last[k] ?? false) { onButton?(b) }; last[k] = v }
    private func keyEdge(_ k: String, _ v: Bool, _ act: KeyAct) { if v && !(keyLast[k] ?? false) { onKey?(act) }; keyLast[k] = v }
    private func keyBtn(_ k: String, _ v: Bool, _ b: Game.Btn) { if v && !(keyLast[k] ?? false) { onButton?(b) }; keyLast[k] = v }
    private func heldKey(_ codes: UInt16..., chars: String...) -> Bool { codes.contains { keys.contains($0) || gcKeys.contains($0) } || chars.contains { keyChars.contains($0) || gcChars.contains($0) } }
    private func pollKeyboard(_ dt: Float, flying: Bool) {
        #if targetEnvironment(macCatalyst)
        if typing { keyLast["kfly"] = true; keyLast["knext"] = true; return }
        if let kb = GCKeyboard.coalesced?.keyboardInput {
            func p(_ c: GCKeyCode) -> Bool { kb.button(forKeyCode: c)?.isPressed ?? false }
            func ch(_ on: Bool, _ s: String) { if on { gcChars.insert(s) } else { gcChars.remove(s) } }
            func cd(_ on: Bool, _ c: UInt16) { if on { gcKeys.insert(c) } else { gcKeys.remove(c) } }
            ch(p(.keyW), "w"); ch(p(.keyS), "s"); ch(p(.keyA), "a"); ch(p(.keyD), "d"); ch(p(.keyQ), "q"); ch(p(.keyE), "e")
            ch(p(.keyR), "r"); ch(p(.keyF), "f"); ch(p(.keyC), "c"); ch(p(.keyH), "h"); ch(p(.keyP), "p"); ch(p(.keyB), "b"); ch(p(.keyZ), "z"); ch(p(.keyM), "m")
            cd(p(.spacebar), 44); cd(p(.escape), 41); cd(p(.leftShift) || p(.rightShift), 225); cd(p(.leftControl) || p(.rightControl), 224)
            ch(p(.one), "1"); ch(p(.two), "2"); ch(p(.three), "3"); ch(p(.four), "4"); ch(p(.five), "5")
            cd(p(.leftArrow), 80); cd(p(.rightArrow), 79); cd(p(.upArrow), 82); cd(p(.downArrow), 81)
            ch(p(.equalSign) || p(.keypadPlus), "="); ch(p(.hyphen) || p(.keypadHyphen), "-"); ch(p(.openBracket), "["); ch(p(.closeBracket), "]")
            cd(p(.returnOrEnter), 40); cd(p(.tab), 43)
        }
        keyEdge("kspace", heldKey(44, chars: " "), .space)
        keyBtn("kcam", heldKey(chars: "c"), .camera)
        keyBtn("kman", heldKey(chars: "3"), .manual)
        keyBtn("krtl", heldKey(chars: "4"), .rtl)
        keyBtn("kland", heldKey(chars: "5"), .land)
        keyBtn("kmap", heldKey(chars: "m"), .map)
        keyBtn("kair", heldKey(43), .airspace)
        if heldKey(chars: "1") && !(keyLast["m1"] ?? false) { radio.sb_mode = 0; radio.sd_manual = 0; radio.sc_auto = 0 }; keyLast["m1"] = heldKey(chars: "1")
        if heldKey(chars: "2") && !(keyLast["m2"] ?? false) { onButton?(.takeoff) }; keyLast["m2"] = heldKey(chars: "2")
        keyEdge("khelp", heldKey(chars: "h") || heldKey(chars: "?") || heldKey(chars: "/"), .help)
        keyEdge("kpause", heldKey(41) || heldKey(chars: "p"), .pause)
        if heldKey(80) { if replaying { onKey?(.replaySeek(-dt * 4)) } else { onKey?(.hangarOrbit(-dt * 40, 0)) } }
        if heldKey(79) { if replaying { onKey?(.replaySeek(dt * 4)) } else { onKey?(.hangarOrbit(dt * 40, 0)) } }
        if heldKey(82) { onKey?(.hangarOrbit(0, -dt * 30)) }; if heldKey(81) { onKey?(.hangarOrbit(0, dt * 30)) }
        if heldKey(chars: "=") { onKey?(.hangarZoom(1 + dt * 0.8)) }; if heldKey(chars: "-") { onKey?(.hangarZoom(1 - dt * 0.6)) }
        if heldKey(chars: "[") && !(keyLast["rr-"] ?? false) { onKey?(.replayRateStep(-1)) }; keyLast["rr-"] = heldKey(chars: "[")
        if heldKey(chars: "]") && !(keyLast["rr+"] ?? false) { onKey?(.replayRateStep(1)) }; keyLast["rr+"] = heldKey(chars: "]")
        keyEdge("knext", heldKey(chars: ".") || heldKey(40), .lessonNext)
        keyEdge("kprev", heldKey(chars: ","), .lessonPrev)
        keyEdge("kfly", heldKey(40) && !flying, .startFly)
        let brake = heldKey(chars: "b")
        if brake { radio.se_brake = 1 } else if keyLast["kb"] == true { radio.se_brake = 0 }
        keyLast["kb"] = brake
        let z = heldKey(chars: "z"); if z != zoom && !connected { onButton?(z ? .zoomOn : .zoomOff) }
        #endif
    }
    /// Keyboard axes win over touch/gamepad for the channels the keys are holding, and throttle keys are applied after the stick mix so a centred stick cannot zero them.
    private func applyKeyboardFlight(_ dt: Float) {
        #if targetEnvironment(macCatalyst)
        let axis = heldKey(chars: "w") || heldKey(chars: "s") || heldKey(chars: "a") || heldKey(chars: "d") || heldKey(chars: "q") || heldKey(chars: "e")
        if axis {
            let ax = StickMap.keyboardAxes(w: heldKey(chars: "w"), s: heldKey(chars: "s"), a: heldKey(chars: "a"), d: heldKey(chars: "d"), q: heldKey(chars: "q"), e: heldKey(chars: "e"))
            radio.pitch = -ax.pit; radio.roll = ax.rol; radio.yaw = ax.yaw
        }
        let up = heldKey(225, chars: "r"); let dn = heldKey(224, chars: "f")
        if up || dn { radio.throttle = StickMap.throttleRate(up: up, down: dn, current: radio.throttle, dt: dt); touchThr = radio.throttle }
        #endif
    }
    func poll(_ dt: Float, flying: Bool) {
        orbit = F2(); orbitZoom = 0
        let sample = currentPad(); connected = sample != nil; name = useVirtualPad && sample != nil ? "虛擬搖桿" : (GCController.controllers().first { $0.extendedGamepad != nil }?.vendorName ?? ""); var l = touchL, r = touchR
        if let g = sample { if held != 0 { l = F2(g.lx, g.ly) }; if held != 1 { r = F2(g.rx, g.ry) }
            edge("a", g.a, button(settings.padArm)); edge("b", g.b, button(settings.padManual)); edge("x", g.x, button(settings.padCam)); edge("y", g.y, .airspace); if g.lb { l1 += dt; if l1 > 0.45 && !l1Done { l1Done = true; onButton?(.land) } } else { if l1 > 0 && !l1Done { onButton?(.rtl) }; l1 = 0; l1Done = false }; orbit = F2(r.x, -r.y); orbitZoom = l.y; if simd_length(orbit) < 0.08 { orbit = F2() }; if abs(orbitZoom) < 0.08 { orbitZoom = 0 }; edge("r1", g.rb, .sb); let bk: Int32 = g.lt > 0.4 ? 1 : 0; if bk != padBrake { padBrake = bk; radio.se_brake = bk }; let z = g.rt > 0.3; if z != zoom { onButton?(z ? .zoomOn : .zoomOff) }; edge("du", g.du, .hud); edge("dd", g.dd, .knob); edge("dr", g.dr, .map); edge("menu", g.menu, button(settings.padPause))
            if g.dl || g.options { hold += dt; if hold > 0.7 && !fired { fired = true; onButton?(.resetHold) } } else { if hold > 0 && !fired { onButton?(.fails) }; hold = 0; fired = false } }
        pollKeyboard(dt, flying: flying)
        let hotas = pollHotas(dt)
        guard flying else { radio.roll = 0; radio.pitch = 0; radio.yaw = 0; return }
        if hotas { return }
        let usingKeys: Bool = {
            #if targetEnvironment(macCatalyst)
            return heldKey(chars: "w") || heldKey(chars: "s") || heldKey(chars: "a") || heldKey(chars: "d") || heldKey(chars: "q") || heldKey(chars: "e")
            #else
            return false
            #endif
        }()
        let keyThr: Bool = {
            #if targetEnvironment(macCatalyst)
            return heldKey(225, chars: "r") || heldKey(224, chars: "f")
            #else
            return false
            #endif
        }()
        let keptThr = radio.throttle
        if !usingKeys {
            var thr: Float, yaw: Float, pit: Float, rol: Float
            (thr, yaw, pit, rol) = StickMap.axes(mode: settings.rcMode, left: l, right: r)
            (pit, rol, yaw, thr) = StickMap.applyInvert(pit: pit, rol: rol, yaw: yaw, thr: thr, invP: settings.invPitch, invR: settings.invRoll, invY: settings.invYaw, invT: settings.invThr)
            radio.roll = shape(rol); radio.pitch = -shape(pit); radio.yaw = shape(yaw)
            if sample != nil && held != (settings.rcMode == 2 || settings.rcMode == 4 ? 0 : 1) { switch settings.throttle { case 1: radio.throttle = min(1, max(0, 0.5 + 0.5 * thr / 0.97)); case 2: radio.throttle = min(1, max(0, (thr - 0.04) / 0.93)); default: let d: Float = 0.10; if abs(thr) > d { let v = (abs(thr) - d) / (0.97 - d); radio.throttle = min(1, max(0, radio.throttle + (thr < 0 ? -1 : 1) * v * v * dt * 1.25)) } } } else { radio.throttle = touchThr }
        }
        if keyThr { radio.throttle = keptThr }
        applyKeyboardFlight(dt)
        let t = radio.throttle * 2 - 1
        if usingKeys || keyThr {
            switch settings.rcMode {
            case 1: stickL = F2(radio.yaw, -radio.pitch); stickR = F2(radio.roll, t)
            case 3: stickL = F2(radio.roll, -radio.pitch); stickR = F2(radio.yaw, t)
            case 4: stickL = F2(radio.roll, t); stickR = F2(radio.yaw, -radio.pitch)
            default: stickL = F2(radio.yaw, t); stickR = F2(radio.roll, -radio.pitch)
            }
        } else {
            if settings.rcMode == 2 || settings.rcMode == 4 { l.y = t } else { r.y = t }; stickL = l; stickR = r
        }
    }
    private func button(_ i: Int) -> Game.Btn { [.arm, .manual, .camera, .pause, .airspace, .rtl, .land][max(0, min(6, i))] }
    /// Apply the HOTAS when it is present. Keyboard axes still win while those keys are held.
    /// Returns true when the HOTAS, not the touch sticks or a gamepad, owns the flight channels.
    private func pollHotas(_ dt: Float) -> Bool {
        var roll: Float = 0, pitch: Float = 0, yaw: Float = 0, thr: Float = 0
        var buttons: [Bool] = []
        var hat = -1
        var active = false
        #if targetEnvironment(macCatalyst)
        HotasLink.shared.tick()
        let stick = HidStick.shared
        if stick.connected {
            active = true
            let s = stick.sample, p = stick.profile
            roll = HidReport.channel(s, p, .roll)
            pitch = HidReport.channel(s, p, .pitch)
            yaw = HidReport.channel(s, p, .yaw)
            thr = HidReport.channel(s, p, .throttle)
            buttons = s.buttons; hat = s.hat
            connected = true
            if name.isEmpty || name == stick.name { name = stick.name }
        }
        #else
        let link = HotasLink.shared
        link.tick()
        if link.linkAlive, let pkt = link.remote {
            active = true
            roll = pkt.roll; pitch = pkt.pitch; yaw = pkt.yaw; thr = pkt.throttle
            buttons = (0..<15).map { (pkt.buttons & (1 << $0)) != 0 }
            hat = Int(pkt.hat)
            connected = true
            name = "Mac 飛行搖桿"
        }
        #endif
        guard active else { return false }
        radio.roll = roll
        radio.pitch = -pitch
        radio.yaw = yaw
        radio.throttle = thr
        touchThr = thr
        #if targetEnvironment(macCatalyst)
        let pitchKeys = heldKey(chars: "w") || heldKey(chars: "s")
        let rollKeys = heldKey(chars: "a") || heldKey(chars: "d")
        let yawKeys = heldKey(chars: "q") || heldKey(chars: "e")
        let thrKeys = heldKey(225, chars: "r") || heldKey(224, chars: "f")
        if pitchKeys || rollKeys || yawKeys {
            let ax = StickMap.keyboardAxes(w: heldKey(chars: "w"), s: heldKey(chars: "s"), a: heldKey(chars: "a"), d: heldKey(chars: "d"), q: heldKey(chars: "q"), e: heldKey(chars: "e"))
            if pitchKeys { radio.pitch = -ax.pit }
            if rollKeys { radio.roll = ax.rol }
            if yawKeys { radio.yaw = ax.yaw }
        }
        if abs(thr - leverAnchor) > 0.02 { keyThrottle = nil }
        if thrKeys {
            if keyThrottle == nil { keyThrottle = radio.throttle; leverAnchor = thr }
            let up = heldKey(225, chars: "r"); let dn = heldKey(224, chars: "f")
            keyThrottle = StickMap.throttleRate(up: up, down: dn, current: keyThrottle ?? radio.throttle, dt: dt)
            radio.throttle = keyThrottle ?? radio.throttle
            touchThr = radio.throttle
        } else if let held = keyThrottle {
            radio.throttle = held
            touchThr = held
        }
        #endif
        let t = radio.throttle * 2 - 1
        switch settings.rcMode {
        case 1: stickL = F2(radio.yaw, -radio.pitch); stickR = F2(radio.roll, t)
        case 3: stickL = F2(radio.roll, -radio.pitch); stickR = F2(radio.yaw, t)
        case 4: stickL = F2(radio.roll, t); stickR = F2(radio.yaw, -radio.pitch)
        default: stickL = F2(radio.yaw, t); stickR = F2(radio.roll, -radio.pitch)
        }
        func down(_ i: Int) -> Bool { i >= 0 && i < buttons.count && buttons[i] }
        let p = HidStick.shared.profile
        edge("hArm", down(p.armButton), .arm)
        edge("hCam", down(p.camButton), .camera)
        edge("hPause", down(p.pauseButton), .pause)
        edge("hRtl", down(p.rtlButton), .rtl)
        edge("hMode", down(p.modeButton), .sb)
        edge("hHat", hat == 2 || hat == 6, .camera)
        return true
    }
}
