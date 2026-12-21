import SpriteKit

/// The theme's centerpiece by the Dock (the Christmas tree, a snowman, a menorah…) with its
/// blinking lights, pulsing topper and the things around its base. Origin = center of its base.
final class TreeNode: SKNode {
    private let art: CenterpieceArt
    private let body: SKSpriteNode
    private var topper: SKSpriteNode?
    private var topperGlow: SKSpriteNode?
    private var topperRays: SKSpriteNode?
    private var lights: [(dot: SKSpriteNode, phase: CGFloat, period: CGFloat, rank: Int)] = []
    private var time: CGFloat = 0
    private var flashStart: CGFloat = -10

    init(art: CenterpieceArt, ground: DriftStyle) {
        self.art = art
        body = SKSpriteNode(texture: art.texture)
        super.init()
        let s = art.scale
        let size = CGSize(width: art.size.width * s, height: art.size.height * s)

        let mound = SKSpriteNode(texture: Art.mound(ground), size: CGSize(width: max(200, art.size.width * 1.3) * s * 1.25, height: 30 * s))
        mound.anchorPoint = CGPoint(x: 0.5, y: 0)
        mound.position = CGPoint(x: 0, y: -2)
        mound.zPosition = 3
        addChild(mound)

        let shadow = SKSpriteNode(texture: Tex.shadow, size: CGSize(width: art.size.width * s, height: 18 * s))
        shadow.position = CGPoint(x: 6, y: 12 * s)
        shadow.alpha = 0.6
        shadow.zPosition = 3.5
        addChild(shadow)

        body.size = size
        body.anchorPoint = CGPoint(x: 0.5, y: 0)
        body.position = CGPoint(x: 0, y: 4 * s)
        body.zPosition = 4
        addChild(body)

        let sorted = art.lights.enumerated().sorted { $0.element.y < $1.element.y }
        var rankOf = [Int: Int](); for (r, e) in sorted.enumerated() { rankOf[e.offset] = r }
        for (i, p) in art.lights.enumerated() {
            let c = art.lightColors[i % art.lightColors.count]
            let dot = SKSpriteNode(texture: Tex.glowDot(c.cgColor), size: CGSize(width: art.lightSize, height: art.lightSize))
            dot.position = local(p); dot.zPosition = 6
            addChild(dot)
            lights.append((dot, .random(in: 0...(2 * .pi)), .random(in: 1.4...3.2), rankOf[i] ?? i))
        }

        if let tp = art.topper {
            let top = local(tp)
            let glow = SKSpriteNode(texture: Tex.glow, size: CGSize(width: 96, height: 96))
            glow.color = art.topperColor; glow.colorBlendFactor = 1
            glow.position = top; glow.zPosition = art.topperTexture == nil ? 3.8 : 7
            glow.isHidden = !art.topperHalo
            addChild(glow); topperGlow = glow
            if art.rays {
                let rays = SKSpriteNode(texture: Tex.sparkle, size: CGSize(width: 64, height: 64))
                rays.alpha = 0.55; rays.color = art.topperColor.blended(withFraction: 0.5, of: .white) ?? art.topperColor
                rays.colorBlendFactor = 1; rays.position = top; rays.zPosition = 8
                addChild(rays); topperRays = rays
            }
            if let tex = art.topperTexture {
                let star = SKSpriteNode(texture: tex, size: CGSize(width: art.topperSize, height: art.topperSize))
                star.position = top; star.zPosition = 9
                addChild(star); topper = star
            }
        }

        for (tex, size, x, y, rot) in art.extras {
            let g = SKSpriteNode(texture: tex, size: size)
            g.anchorPoint = CGPoint(x: 0.5, y: 0.03)
            g.position = CGPoint(x: x * s, y: y * s + 4)
            g.zRotation = rot
            g.zPosition = y < 0 ? 12 : 10
            addChild(g)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Texture point → node point.
    private func local(_ p: CGPoint) -> CGPoint {
        CGPoint(x: (p.x - art.size.width / 2) * art.scale, y: p.y * art.scale + body.position.y)
    }

    /// The scene-space rect that responds to clicks.
    var hitRect: CGRect {
        guard let scene = scene else { return .zero }
        var f = body.frame.insetBy(dx: 6, dy: 0)
        if let t = topper { f = f.union(t.frame) }
        let o = convert(f.origin, to: scene)
        return CGRect(origin: o, size: f.size)
    }

    /// Where the sparkle burst comes from when clicked.
    var starScenePosition: CGPoint {
        let p = art.topper.map(local) ?? CGPoint(x: 0, y: body.frame.maxY - 10)
        return scene.map { convert(p, to: $0) } ?? p
    }

    func flash() {
        flashStart = time
        topper?.run(.sequence([.scale(to: 1.5, duration: 0.15), .scale(to: 1, duration: 0.45)]))
        if let scene = scene {
            let color = art.lightColors.first.map { $0.blended(withFraction: 0.4, of: Effects.gold) ?? Effects.gold } ?? Effects.gold
            Effects.sparkleBurst(at: starScenePosition, in: scene, count: 60, color: color)
        }
        let wiggle = SKAction.sequence([.rotate(toAngle: 0.025, duration: 0.07), .rotate(toAngle: -0.02, duration: 0.1),
                                        .rotate(toAngle: 0.01, duration: 0.1), .rotate(toAngle: 0, duration: 0.1)])
        body.run(wiggle)
    }

    func update(dt: CGFloat) {
        time += dt
        let flashT = time - flashStart
        let n = CGFloat(max(1, lights.count))
        for l in lights {
            var v: CGFloat
            if flashT < 0.7 {
                // chase from the bottom to the top
                let head = flashT / 0.7 * (n + 3)
                let d = head - CGFloat(l.rank)
                v = d >= 0 && d < 4 ? 1.25 - d * 0.15 : (d >= 4 ? 0.55 : 0.15)
            } else if flashT < 1.6 {
                v = sin((flashT - 0.7) * .pi * 6.5) > 0 ? 1.3 : 0.25   // three quick flashes
            } else if art.flicker {
                // candle flicker: two fast, slightly random waves
                v = 0.75 + 0.15 * sin(time * 13 + l.phase * 3) + 0.12 * sin(time * 7.3 / l.period + l.phase)
            } else {
                let s = sin(time * 2 * .pi / l.period + l.phase)
                v = 0.55 + 0.45 * max(-0.2, s)                          // soft blink
            }
            l.dot.alpha = min(1, 0.2 + v * 0.8)
            l.dot.setScale(0.8 + min(1.3, v) * 0.3)
        }
        let pulse = 0.5 + 0.5 * sin(time * 1.6)
        if let g = topperGlow {
            g.alpha = 0.55 + 0.35 * pulse + (flashT < 1.6 ? 0.3 : 0)
            g.setScale(0.9 + 0.18 * pulse)
        }
        if let r = topperRays {
            r.zRotation = time * 0.25
            r.alpha = 0.35 + 0.3 * pulse
        }
    }
}
