// Pure stick / keyboard mapping used by Input and by the Mac input self-test.
import Foundation
import simd

enum StickMap {
    /// Dead-zone then expo. `dead` defaults to the original 0.045 of the iOS transmitter.
    static func shape(_ x: Float, expo: Float, dead: Float = 0.045) -> Float {
        let d = max(0, min(0.4, dead)); let a = abs(x); if a < d { return 0 }
        let v = min(1, (a - d) / max(0.01, 0.97 - d)); let e = max(0, min(1, expo))
        return (x < 0 ? -1 : 1) * (v * (1 - e) + v * v * v * e)
    }
    static func invert(_ x: Float, _ on: Bool) -> Float { on ? -x : x }
    /// Mode 1–4: left/right stick → throttle, yaw, pitch, roll (same as the iOS app).
    static func axes(mode: Int, left: SIMD2<Float>, right: SIMD2<Float>) -> (thr: Float, yaw: Float, pit: Float, rol: Float) {
        switch mode {
        case 1: return (right.y, left.x, left.y, right.x)
        case 3: return (right.y, right.x, left.y, left.x)
        case 4: return (left.y, right.x, right.y, left.x)
        default: return (left.y, left.x, right.y, right.x)   // Mode 2
        }
    }
    /// Keyboard: W/S pitch, A/D roll, Q/E yaw. W gives pitch +1 here; the radio sign flip makes W nose down.
    static func keyboardAxes(w: Bool, s: Bool, a: Bool, d: Bool, q: Bool, e: Bool) -> (pit: Float, rol: Float, yaw: Float) {
        ((w ? 1 : 0) + (s ? -1 : 0), (d ? 1 : 0) + (a ? -1 : 0), (e ? 1 : 0) + (q ? -1 : 0))
    }
    static func throttleRate(up: Bool, down: Bool, current: Float, dt: Float) -> Float {
        var t = current; if up { t += dt * 0.55 }; if down { t -= dt * 0.55 }; return min(1, max(0, t))
    }
    /// Apply invert flags after mapping.
    static func applyInvert(pit: Float, rol: Float, yaw: Float, thr: Float, invP: Bool, invR: Bool, invY: Bool, invT: Bool) -> (Float, Float, Float, Float) {
        (invert(pit, invP), invert(rol, invR), invert(yaw, invY), invert(thr, invT))
    }
}

/// Snapshot of an extended gamepad, real or virtual, so mapping can be tested without hardware.
struct PadSample {
    var lx: Float = 0, ly: Float = 0, rx: Float = 0, ry: Float = 0
    var a = false, b = false, x = false, y = false
    var lb = false, rb = false, menu = false, options = false
    var lt: Float = 0, rt: Float = 0
    var du = false, dd = false, dl = false, dr = false
}

enum InputSelfTest {
    /// Returns nil on success, otherwise a short failure reason. Used by the Mac debug path and CI-style checks.
    static func run() -> String? {
        if abs(StickMap.shape(0.02, expo: 0.25, dead: 0.045)) > 1e-5 { return "deadzone should zero small stick" }
        let mid = StickMap.shape(0.5, expo: 0, dead: 0.045); if mid <= 0.4 || mid >= 0.6 { return "linear expo mid \(mid)" }
        let expo = StickMap.shape(0.5, expo: 0.6, dead: 0.045); if expo >= mid { return "expo should soften centre" }
        let m2 = StickMap.axes(mode: 2, left: SIMD2(0.1, 0.8), right: SIMD2(-0.3, 0.4))
        if abs(m2.thr - 0.8) > 1e-5 || abs(m2.yaw - 0.1) > 1e-5 || abs(m2.pit - 0.4) > 1e-5 || abs(m2.rol + 0.3) > 1e-5 { return "Mode 2 axes" }
        let m1 = StickMap.axes(mode: 1, left: SIMD2(0.2, 0.7), right: SIMD2(-0.4, 0.5))
        if abs(m1.pit - 0.7) > 1e-5 || abs(m1.yaw - 0.2) > 1e-5 || abs(m1.thr - 0.5) > 1e-5 || abs(m1.rol + 0.4) > 1e-5 { return "Mode 1 axes" }
        let k = StickMap.keyboardAxes(w: true, s: false, a: false, d: true, q: true, e: false)
        if k.pit != 1 || k.rol != 1 || k.yaw != -1 { return "keyboard axes" }
        let t = StickMap.throttleRate(up: true, down: false, current: 0.2, dt: 0.1)
        if t <= 0.2 { return "throttle up" }
        let inv = StickMap.applyInvert(pit: 0.5, rol: -0.2, yaw: 0.1, thr: 0.3, invP: true, invR: false, invY: true, invT: false)
        if inv.0 != -0.5 || inv.1 != -0.2 || inv.2 != -0.1 || inv.3 != 0.3 { return "invert" }
        var pad = PadSample(); pad.lx = 0.9; pad.ly = -0.4; pad.a = true
        let ax = StickMap.axes(mode: 2, left: SIMD2(pad.lx, pad.ly), right: SIMD2(pad.rx, pad.ry))
        if abs(ax.yaw - 0.9) > 1e-5 || abs(ax.thr + 0.4) > 1e-5 { return "virtual pad Mode 2" }
        if !pad.a { return "virtual pad button" }
        if let e = HotasSelfTest.run() { return e }
        #if targetEnvironment(macCatalyst)
        if let e = pollChecks() { return e }
        #endif
        return nil
    }
    /// Keyboard throttle must stay after the key is released; replay keys must not arm or orbit.
    private static func pollChecks() -> String? {
        let inp = Input(); inp.ignorePad = true
        var buttons: [Game.Btn] = []; var acts: [String] = []
        inp.onButton = { buttons.append($0) }
        inp.onKey = { k in
            switch k {
            case .space: acts.append("space")
            case .replaySeek: acts.append("seek")
            case .hangarOrbit: acts.append("orbit")
            default: break
            }
        }
        inp.noteChars("r", down: true)
        for _ in 0..<90 { inp.poll(1 / 60, flying: true) }
        let held = inp.radio.throttle
        if held < 0.7 { return "throttle did not rise \(held)" }
        inp.noteChars("r", down: false)
        inp.poll(1 / 60, flying: true)
        if abs(inp.radio.throttle - held) > 0.02 { return "throttle dropped after release \(inp.radio.throttle)" }
        buttons.removeAll(); acts.removeAll()
        inp.replaying = true
        inp.noteKey(44, down: true, chars: " ")
        inp.poll(1 / 60, flying: true)
        if buttons.contains(where: { if case .arm = $0 { return true }; return false }) { return "replay space sent arm" }
        if !acts.contains("space") { return "replay space missing" }
        inp.noteKey(44, down: false, chars: " ")
        inp.poll(1 / 60, flying: true)
        acts.removeAll()
        inp.noteKey(80, down: true, chars: "")
        inp.poll(1 / 60, flying: false)
        if !acts.contains("seek") { return "replay left missing seek" }
        if acts.contains("orbit") { return "replay left also orbited" }
        return nil
    }
}
