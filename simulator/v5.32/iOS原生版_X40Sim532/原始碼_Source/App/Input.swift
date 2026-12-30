// Transmitter emulation: Backbone One (or any extended game controller) and touch sticks -> sticks and switches of the RadioMaster Pocket.
import Foundation
import GameController
import simd

final class Input {
    var radio = X40Radio(); var zoom = false; var settings = Settings(); var onButton: ((Game.Btn) -> Void)?; private(set) var connected = false; var touchL = F2(), touchR = F2(); var touchThr: Float = 0; var orbit = F2(), orbitZoom: Float = 0; var ignorePad = false; var held = -1 /* gimbal of the 3D transmitter held by a finger: goes before the controller */; private var l1: Float = 0, l1Done = false; private var last: [String: Bool] = [:]; private var hold: Float = 0; private var padBrake: Int32 = 0; private var fired = false; private(set) var name = ""; private(set) var stickL = F2(0, -1), stickR = F2()            // position of the gimbals as drawn
    init() { radio.sb_mode = 0; GCController.startWirelessControllerDiscovery {} }
    func reset() { radio.throttle = 0; radio.sa_arm = 0; radio.sc_auto = 0; radio.sb_mode = 0; radio.sd_manual = 0; radio.se_fence_off = 0; radio.s1_knob = 0; radio.se_brake = 0; touchThr = 0; touchL = F2(); touchR = F2(); stickL = F2(0, -1); stickR = F2() }
    private func shape(_ x: Float) -> Float { let d: Float = 0.045; let a = abs(x); if a < d { return 0 }; let v = min(1, (a - d) / (0.97 - d)); let e = settings.expo; return (x < 0 ? -1 : 1) * (v * (1 - e) + v * v * v * e) }
    private func edge(_ k: String, _ v: Bool, _ b: Game.Btn) { if v && !(last[k] ?? false) { onButton?(b) }; last[k] = v }
    func poll(_ dt: Float, flying: Bool) {
        orbit = F2(); orbitZoom = 0
        let pad = ignorePad ? nil : GCController.controllers().first { $0.extendedGamepad != nil }?.extendedGamepad; connected = pad != nil; name = pad?.controller?.vendorName ?? ""; var l = touchL, r = touchR
        if let g = pad { if held != 0 { l = F2(g.leftThumbstick.xAxis.value, g.leftThumbstick.yAxis.value) }; if held != 1 { r = F2(g.rightThumbstick.xAxis.value, g.rightThumbstick.yAxis.value) }
            edge("a", g.buttonA.isPressed, .arm); edge("b", g.buttonB.isPressed, .manual); edge("x", g.buttonX.isPressed, .camera); edge("y", g.buttonY.isPressed, .airspace); if g.leftShoulder.isPressed { l1 += dt; if l1 > 0.45 && !l1Done { l1Done = true; onButton?(.land) } } else { if l1 > 0 && !l1Done { onButton?(.rtl) }; l1 = 0; l1Done = false }; orbit = F2(r.x, -r.y); orbitZoom = l.y; if simd_length(orbit) < 0.08 { orbit = F2() }; if abs(orbitZoom) < 0.08 { orbitZoom = 0 }; edge("r1", g.rightShoulder.isPressed, .sb); let bk: Int32 = g.leftTrigger.value > 0.4 ? 1 : 0; if bk != padBrake { padBrake = bk; radio.se_brake = bk }; let z = g.rightTrigger.value > 0.3; if z != zoom { onButton?(z ? .zoomOn : .zoomOff) }; edge("du", g.dpad.up.isPressed, .hud); edge("dd", g.dpad.down.isPressed, .knob); edge("dr", g.dpad.right.isPressed, .map); edge("menu", g.buttonMenu.isPressed, .pause)
            if g.dpad.left.isPressed || (g.buttonOptions?.isPressed ?? false) { hold += dt; if hold > 0.7 && !fired { fired = true; onButton?(.resetHold) } } else { if hold > 0 && !fired { onButton?(.fails) }; hold = 0; fired = false } }
        guard flying else { radio.roll = 0; radio.pitch = 0; radio.yaw = 0; return }
        let thr: Float, yaw: Float, pit: Float, rol: Float; switch settings.rcMode { case 1: (pit, yaw, thr, rol) = (l.y, l.x, r.y, r.x); case 3: (pit, rol, thr, yaw) = (l.y, l.x, r.y, r.x); case 4: (thr, rol, pit, yaw) = (l.y, l.x, r.y, r.x); default: (thr, yaw, pit, rol) = (l.y, l.x, r.y, r.x) }
        radio.roll = shape(rol); radio.pitch = -shape(pit); radio.yaw = shape(yaw)
        if pad != nil && held != (settings.rcMode == 2 || settings.rcMode == 4 ? 0 : 1) { switch settings.throttle { case 1: radio.throttle = min(1, max(0, 0.5 + 0.5 * thr / 0.97)); case 2: radio.throttle = min(1, max(0, (thr - 0.04) / 0.93)); default: let d: Float = 0.10; if abs(thr) > d { let v = (abs(thr) - d) / (0.97 - d); radio.throttle = min(1, max(0, radio.throttle + (thr < 0 ? -1 : 1) * v * v * dt * 1.25)) } } } else { radio.throttle = touchThr }; let t = radio.throttle * 2 - 1; if settings.rcMode == 2 || settings.rcMode == 4 { l.y = t } else { r.y = t }; stickL = l; stickR = r }
}
