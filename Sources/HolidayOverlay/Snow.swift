import SpriteKit

/// Parallax snowfall driven by a tiny custom particle simulation so flakes can react to the cursor.
final class SnowLayer: SKNode {
    private struct Flake {
        let node: SKSpriteNode
        var depth: CGFloat          // 0 = far, 1 = near
        var fall: CGFloat           // points / second
        var swayAmp: CGFloat
        var swayFreq: CGFloat
        var phase: CGFloat
        var spin: CGFloat
        var vx: CGFloat = 0         // impulse velocity from the cursor
        var vy: CGFloat = 0
        var retiring = false
        var flip: CGFloat = 0
    }

    private var retiringCount = 0
    private var flakes: [Flake] = []
    private var size: CGSize = .zero
    private var time: CGFloat = 0

    /// 0...1 from settings.
    var amount: CGFloat = 0.5
    /// -1...1 from settings.
    var wind: CGFloat = 0.15
    /// What falls (snow, leaves, hearts…). Changing it swaps the particles over.
    var style = ParticleStyle() {
        didSet { removeAllFlakes(); prefill() }
    }

    func resize(to size: CGSize) {
        self.size = size
        for i in flakes.indices { flakes[i].node.position.x = .random(in: 0...size.width) }
    }

    private var targetCount: Int {
        let area = max(1, size.width * size.height) / (1728 * 1117)
        let a = max(0, min(1, amount))
        return Int((30 + a * a * 520 + a * 120) * min(2.2, max(0.4, area)) * style.count)
    }

    private func makeFlake(anywhere: Bool) -> Flake {
        let st = style
        let depth = CGFloat.random(in: 0...1)
        let detailed = !st.detailed.isEmpty && depth > 0.55 && Int.random(in: 0..<100) < st.detailedChance
        let charm = detailed && Int.random(in: 0..<3) == 0 ? st.charm : nil
        let node = SKSpriteNode(texture: charm ?? (detailed ? st.detailed.randomElement()! : st.dot))
        let px: CGFloat
        if detailed {
            px = (9 + depth * 13 + .random(in: 0...4)) * st.detailedScale
        } else {
            px = (2.2 + depth * depth * 6.5 + .random(in: 0...1.2)) * st.dotScale
        }
        let aspect = (node.texture?.size()).map { $0.height / max(1, $0.width) } ?? 1
        node.size = CGSize(width: px, height: px * aspect)
        let tints = detailed ? st.detailedTints : st.dotTints
        if charm == nil, let tint = tints.randomElement() { node.color = tint; node.colorBlendFactor = 1 }
        node.alpha = detailed ? 0.55 + depth * 0.4 : 0.28 + depth * 0.62
        if st.dotScale > 1.3 || detailed && st.detailed.first !== Tex.flake { node.alpha = min(1, node.alpha + 0.25) }
        node.zPosition = detailed ? 1 : 0   // shared z values keep all flakes in 1–2 draw calls
        node.blendMode = st.additive ? .add : .alpha
        let windSpread = abs(wind) * size.height * 0.6
        let rising = st.fall < 0
        node.position = CGPoint(
            x: .random(in: (wind > 0 ? -windSpread : 0)...(size.width + (wind < 0 ? windSpread : 0))),
            y: anywhere ? .random(in: 0...size.height) : (rising ? -px - .random(in: 0...40) : size.height + px + .random(in: 0...40)))
        node.zRotation = st.spin == 0 ? 0 : .random(in: 0...(2 * .pi))
        addChild(node)
        return Flake(node: node, depth: depth,
                     fall: (14 + depth * 52) * .random(in: 0.8...1.2) * (detailed ? 0.85 : 1) * st.fall,
                     swayAmp: (6 + depth * 16) * .random(in: 0.6...1.3) * st.sway,
                     swayFreq: .random(in: 0.35...0.9),
                     phase: .random(in: 0...(2 * .pi)),
                     spin: (detailed ? 0.5 : 0.2) * .random(in: -1...1) * st.spin,
                     flip: st.flutter ? .random(in: 2...5) : 0)
    }

    func prefill() {
        while flakes.count < targetCount { flakes.append(makeFlake(anywhere: true)) }
    }

    /// `cursor` and `cursorVelocity` are in scene coordinates; cursor is nil when off this screen.
    private(set) var stirred = false

    func update(dt: CGFloat, cursor: CGPoint?, cursorVelocity: CGVector) {
        stirred = false
        time += dt
        // grow gradually toward the target count, retire extras as they leave the screen
        let target = targetCount
        var active = flakes.count - retiringCount
        if active < target {
            let add = min(target - active, max(1, Int(CGFloat(target) * dt * 0.6)))
            for _ in 0..<add { flakes.append(makeFlake(anywhere: false)) }
            active += add
        } else if active > target {
            var excess = active - target
            for i in flakes.indices where excess > 0 && !flakes[i].retiring { flakes[i].retiring = true; retiringCount += 1; excess -= 1 }
        }

        let windSpeed = wind * 70
        let radius: CGFloat = 120
        let speed = hypot(cursorVelocity.dx, cursorVelocity.dy)
        let damping = exp(-2.2 * dt)
        var i = 0
        while i < flakes.count {
            var f = flakes[i]
            var p = f.node.position
            if let c = cursor {
                let dx = p.x - c.x, dy = p.y - c.y
                if abs(dx) < radius && abs(dy) < radius {
                    let d = max(6, hypot(dx, dy))
                    if d < radius {
                        let falloff = (1 - d / radius) * (1 - d / radius)
                        if speed > 80 && falloff > 0.1 { stirred = true }
                        let strength = falloff * (220 + min(speed, 2500) * 0.9) * (0.4 + f.depth * 0.6)
                        // push outward plus a swirl along the cursor's motion
                        f.vx += (dx / d * strength + cursorVelocity.dx * falloff * 0.5 - dy / d * strength * 0.6) * dt
                        f.vy += (dy / d * strength + cursorVelocity.dy * falloff * 0.5 + dx / d * strength * 0.6) * dt
                    }
                }
            }
            f.vx *= damping; f.vy *= damping
            let depthScale = 0.45 + f.depth * 0.75
            p.x += (windSpeed * depthScale + sin(time * f.swayFreq + f.phase) * f.swayAmp + f.vx) * dt
            p.y += (-f.fall + f.vy) * dt
            f.node.position = p
            if f.spin != 0 { f.node.zRotation += f.spin * dt }
            if f.flip != 0 { f.node.xScale = 0.25 + 0.75 * abs(sin(time * f.flip + f.phase)) }

            let margin: CGFloat = 60
            let out = p.y < -margin || p.y > size.height + margin * 2 || p.x < -size.width * 0.5 - margin || p.x > size.width * 1.5 + margin
            let wrappedX = p.x < -margin || p.x > size.width + margin
            if out || (wrappedX && !f.retiring && abs(wind) < 0.05) {
                if f.retiring {
                    f.node.removeFromParent()
                    flakes.swapAt(i, flakes.count - 1)
                    flakes.removeLast()
                    retiringCount -= 1
                    continue
                }
                // recycle at the top (or the bottom, for things that rise)
                let windSpread = abs(wind) * size.height * 0.6
                f.node.position = CGPoint(
                    x: .random(in: (wind > 0 ? -windSpread : 0)...(size.width + (wind < 0 ? windSpread : 0))),
                    y: f.fall < 0 ? -f.node.size.height - .random(in: 0...30) : size.height + f.node.size.height + .random(in: 0...30))
                f.vx = 0; f.vy = 0
            }
            flakes[i] = f
            i += 1
        }
    }

    func removeAllFlakes() {
        flakes.forEach { $0.node.removeFromParent() }
        flakes.removeAll()
        retiringCount = 0
    }
}
