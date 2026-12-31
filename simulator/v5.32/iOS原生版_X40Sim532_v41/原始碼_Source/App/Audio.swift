// Synthesised sound: propeller tones with Doppler, broadband noise, wind.
import AVFoundation
import CoreAudio

final class Audio {
    private struct P { var f0: Float = 0, f1: Float = 0, a0: Float = 0, a1: Float = 0, noise: Float = 0, lp: Float = 0.3, wind: Float = 0, pan: Float = 0, crash: Float = 0, alarm: Float = 0, beepF: Float = 0 }
    private let p = UnsafeMutablePointer<P>.allocate(capacity: 1); private let engine = AVAudioEngine(); private var node: AVAudioSourceNode?; var volume: Float = 0.8 { didSet { engine.mainMixerNode.outputVolume = volume } }
    init() { p.initialize(to: P()) }
    func start() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers]); try? AVAudioSession.sharedInstance().setActive(true); let sr = Float(44100); let fmt = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!; let p = self.p; var c = P(); var ph: (Float, Float) = (0, 0.37); var seed: UInt32 = 12345; var n1: Float = 0, n2: Float = 0, w1: Float = 0, w2: Float = 0, lf: Float = 0, cr: Float = 0, crn: Float = 0, am: Float = 0, al: Float = 0, ap: Float = 0, at: Float = 0, bp: Float = 0, bl: Float = 0, bf: Float = 1000
        let nd = AVAudioSourceNode(format: fmt) { _, _, count, abl -> OSStatus in
            let t = p.pointee; if t.crash > 0 { cr = 1; p.pointee.crash = 0 }; let bufs = UnsafeMutableAudioBufferListPointer(abl); let L = bufs[0].mData!.assumingMemoryBound(to: Float.self), R = bufs[1].mData!.assumingMemoryBound(to: Float.self); let k: Float = 0.0012
            for i in 0..<Int(count) {
                c.f0 += (t.f0 - c.f0) * k; c.f1 += (t.f1 - c.f1) * k; c.a0 += (t.a0 - c.a0) * k; c.a1 += (t.a1 - c.a1) * k; c.noise += (t.noise - c.noise) * k; c.wind += (t.wind - c.wind) * k; c.pan += (t.pan - c.pan) * k; c.lp += (t.lp - c.lp) * k
                ph.0 += c.f0 / sr; if ph.0 >= 1 { ph.0 -= 1 }; ph.1 += c.f1 / sr; if ph.1 >= 1 { ph.1 -= 1 }; seed = seed &* 1664525 &+ 1013904223; let wn = Float(Int32(bitPattern: seed)) / 2147483648
                func tone(_ x: Float) -> Float { let a = x * 2 * .pi; return 0.55 * sin(a) + 0.42 * sin(2 * a + 0.7) + 0.26 * sin(3 * a + 1.9) + 0.17 * sin(4 * a + 0.4) + 0.11 * sin(5 * a + 2.2) + 0.07 * sin(6 * a) + 0.10 * sin(0.5 * a) }
                var s = tone(ph.0) * c.a0 + tone(ph.1) * c.a1; n1 += (wn - n1) * 0.38; n2 += (n1 - n2) * 0.10; let mod = 0.75 + 0.25 * sin(ph.0 * 2 * .pi); s += (n1 - n2) * c.noise * 2.2 * mod; lf += (s - lf) * c.lp; s = lf
                w1 += (wn - w1) * 0.020; w2 += (w1 - w2) * 0.006; am += (wn - am) * 0.00004; s += (w1 - w2) * c.wind * (1 + am * 60); if cr > 0.0005 { crn += (wn - crn) * 0.25; s += crn * cr * 1.6; cr *= 0.99986 }
                if t.alarm > 0 || al > 0.001 { at += 1 / sr; if at > 1 { at -= 1 }; let on: Float = t.alarm == 1 ? (sin(at * 2 * .pi * 9) > -0.2 ? 1 : 0) : t.alarm == 2 ? 1 : 0; al += (on - al) * 0.004; let f: Float = t.alarm == 2 ? (sin(at * 2 * .pi * 5) > 0 ? 1450 : 1050) : 820; ap += f / sr; if ap >= 1 { ap -= 1 }; let q = sin(ap * 2 * .pi); s += al * 0.16 * (q + 0.35 * sin(ap * 6 * .pi)) }
                if t.beepF > 0 { bf = t.beepF }; bl += ((t.beepF > 0 ? 1 : 0) - bl) * 0.006; if bl > 0.001 { bp += bf / sr; if bp >= 1 { bp -= 1 }; let q = sin(bp * 2 * .pi); s += bl * 0.10 * (q + 0.3 * sin(bp * 6 * .pi)) }
                s = s / (1 + abs(s) * 0.7); L[i] = s * (1 - max(0, c.pan) * 0.55); R[i] = s * (1 + min(0, c.pan) * 0.55) }
            return noErr }
        node = nd; engine.attach(nd); engine.connect(nd, to: engine.mainMixerNode, format: fmt); engine.mainMixerNode.outputVolume = volume; try? engine.start() }
    func crash() { p.pointee.crash = 1 }
    /// start tune of the speed controllers: pairs of frequency (0 = pause) and seconds
    func beep(_ n: [(Float, Double)]) { var t = 0.0; let p = self.p; for q in n { DispatchQueue.main.asyncAfter(deadline: .now() + t) { p.pointee.beepF = q.0 }; t += q.1 }; DispatchQueue.main.asyncAfter(deadline: .now() + t) { p.pointee.beepF = 0 } }
    func alarm(_ k: Int) { p.pointee.alarm = Float(k) }      // 0 off 1 stall 2 overspeed
    func set(rpm: (Float, Float), thrust: (Float, Float), dist: Float, radial: Float, speed: Float, pan: Float, wind: Float, on: Bool) {
        let dop = 1 / (1 + radial / 343), g = on ? min(1, 5.5 / dist) : 0; func amp(_ r: Float, _ t: Float) -> Float { r < 200 ? 0 : 0.20 * powf(r / 11000, 2.2) * (0.6 + 0.05 * max(0, t)) * g }
        var q = P(); q.f0 = rpm.0 / 60 * 2 * dop; q.f1 = rpm.1 / 60 * 2 * dop; q.a0 = amp(rpm.0, thrust.0); q.a1 = amp(rpm.1, thrust.1); q.noise = (q.a0 + q.a1) * 0.55 + 0.0009 * speed * g; q.lp = max(0.05, min(0.7, 0.75 - dist * 0.0022)); q.wind = on ? 0.05 + 0.055 * wind : 0; q.pan = pan; q.crash = p.pointee.crash; q.alarm = on ? p.pointee.alarm : 0; q.beepF = p.pointee.beepF; p.pointee = q }
}
