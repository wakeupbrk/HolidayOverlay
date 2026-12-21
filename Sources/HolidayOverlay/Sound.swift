import AVFoundation

/// Tiny synthesized sound effects (no audio files). Silent unless Settings.sound is on.
final class SoundPlayer {
    static let shared = SoundPlayer()

    private lazy var jingle: AVAudioPlayer? = try? AVAudioPlayer(data: SoundPlayer.render(seconds: 2.4, SoundPlayer.sleighBells))
    private lazy var pop: AVAudioPlayer? = try? AVAudioPlayer(data: SoundPlayer.render(seconds: 0.5, SoundPlayer.softPop))

    func playJingle() { play(jingle, volume: 0.3) }
    func playPop() { play(pop, volume: 0.35) }

    private func play(_ p: AVAudioPlayer?, volume: Float) {
        guard Settings.shared.sound, let p = p else { return }
        p.volume = volume
        p.currentTime = 0
        p.play()
    }

    private static let rate = 44_100.0

    /// Sleigh bells: bursts of inharmonic, fast-decaying metallic partials, shaken in a rhythm.
    private static func sleighBells(_ buf: inout [Float]) {
        var rng = SeededRandom(seed: 7)
        let shakes: [Double] = [0, 0.3, 0.6, 0.75, 0.9, 1.2, 1.5, 1.65, 1.8]
        for (k, shake) in shakes.enumerated() {
            let strikes = 7
            for s in 0..<strikes {
                let start = shake + Double(s) * 0.012 + Double.random(in: 0...0.01, using: &rng)
                let f0 = [2350.0, 2780.0, 3150.0, 3520.0][Int.random(in: 0..<4, using: &rng)] * Double.random(in: 0.98...1.02, using: &rng)
                let amp = (k % 3 == 0 ? 0.11 : 0.075) * (1 - Double(s) / Double(strikes) * 0.5)
                addBell(&buf, start: start, f0: f0, amp: amp)
            }
        }
        // a soft low bell under it
        addBell(&buf, start: 0, f0: 1046.5, amp: 0.12, decay: 2.5)
        addBell(&buf, start: 0.9, f0: 1318.5, amp: 0.1, decay: 2.5)
    }

    private static func addBell(_ buf: inout [Float], start: Double, f0: Double, amp: Double, decay: Double = 14) {
        let partials: [(Double, Double)] = [(1, 1), (1.47, 0.55), (2.09, 0.35), (2.56, 0.25), (3.9, 0.12)]
        let i0 = Int(start * rate)
        let n = Int(rate * 0.9)
        for i in 0..<n where i0 + i < buf.count {
            let t = Double(i) / rate
            var v = 0.0
            for (r, a) in partials { v += a * sin(2 * .pi * f0 * r * t) * exp(-t * decay * (0.6 + r * 0.4)) }
            let attack = min(1, t / 0.002)
            buf[i0 + i] += Float(v * amp * attack)
        }
    }

    private static func softPop(_ buf: inout [Float]) {
        for i in buf.indices {
            let t = Double(i) / rate
            let f = 520 * exp(-t * 9) + 260
            buf[i] = Float(sin(2 * .pi * f * t) * exp(-t * 14) * 0.5)
        }
        addBell(&buf, start: 0.03, f0: 1567.98, amp: 0.12, decay: 6)
    }

    /// Render mono 16-bit PCM into an in-memory WAV file.
    private static func render(seconds: Double, _ synth: (inout [Float]) -> Void) -> Data {
        var buf = [Float](repeating: 0, count: Int(seconds * rate))
        synth(&buf)
        let fadeN = Int(rate * 0.15)
        for i in 0..<fadeN { buf[buf.count - 1 - i] *= Float(i) / Float(fadeN) }
        var d = Data()
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        let bytes = UInt32(buf.count * 2)
        d.append(contentsOf: Array("RIFF".utf8)); u32(36 + bytes); d.append(contentsOf: Array("WAVE".utf8))
        d.append(contentsOf: Array("fmt ".utf8)); u32(16); u16(1); u16(1); u32(UInt32(rate)); u32(UInt32(rate) * 2); u16(2); u16(16)
        d.append(contentsOf: Array("data".utf8)); u32(bytes)
        for s in buf { u16(UInt16(bitPattern: Int16(max(-1, min(1, s)) * 32767))) }
        return d
    }
}
