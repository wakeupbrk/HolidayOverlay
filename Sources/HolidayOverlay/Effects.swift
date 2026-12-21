import SpriteKit

enum Effects {
    static let gold = NSColor(srgbRed: 1, green: 0.84, blue: 0.4, alpha: 1)

    /// A continuous trail of golden sparkles. Set `targetNode` so particles stay in world space.
    static func sparkleTrail(colors: [NSColor]? = nil) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = Tex.sparkle
        e.particleBirthRate = 60
        e.particleLifetime = 1.7
        e.particleLifetimeRange = 0.8
        e.particlePositionRange = CGVector(dx: 18, dy: 18)
        e.particleSpeed = 14
        e.particleSpeedRange = 12
        e.emissionAngleRange = .pi * 2
        e.yAcceleration = -22
        e.particleAlpha = 0.95
        e.particleAlphaSpeed = -0.55
        e.particleScale = 0.34
        e.particleScaleRange = 0.2
        e.particleScaleSpeed = -0.16
        e.particleRotationRange = .pi
        e.particleRotationSpeed = 1.2
        e.particleColorBlendFactor = 1
        let cols = colors ?? [NSColor(srgbRed: 1, green: 0.98, blue: 0.85, alpha: 1), gold,
                              NSColor(srgbRed: 1, green: 0.62, blue: 0.25, alpha: 1)]
        e.particleColorSequence = SKKeyframeSequence(keyframeValues: cols,
                                                     times: cols.indices.map { NSNumber(value: Double($0) / Double(max(1, cols.count - 1)) * ($0 == 1 && cols.count == 3 ? 0.7 : 1)) })
        e.particleBlendMode = .alpha
        return e
    }

    static func glitterTrail(color: NSColor = NSColor(srgbRed: 1, green: 0.9, blue: 0.55, alpha: 1)) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = Tex.softDot
        e.particleBirthRate = 90
        e.particleLifetime = 1.2
        e.particleLifetimeRange = 0.6
        e.particlePositionRange = CGVector(dx: 14, dy: 14)
        e.particleSpeed = 8
        e.particleSpeedRange = 8
        e.emissionAngleRange = .pi * 2
        e.yAcceleration = -30
        e.particleAlpha = 0.9
        e.particleAlphaSpeed = -0.75
        e.particleScale = 0.13
        e.particleScaleRange = 0.08
        e.particleColorBlendFactor = 1
        e.particleColor = color
        e.particleBlendMode = .alpha
        return e
    }

    /// One-shot radial sparkle burst.
    static func sparkleBurst(at p: CGPoint, in parent: SKNode, count: Int = 46, color: NSColor = gold, speed: CGFloat = 150) {
        let e = SKEmitterNode()
        e.particleTexture = Tex.sparkle
        e.numParticlesToEmit = count
        e.particleBirthRate = CGFloat(count) * 8
        e.particleLifetime = 1.0
        e.particleLifetimeRange = 0.5
        e.particleSpeed = speed
        e.particleSpeedRange = speed * 0.6
        e.emissionAngleRange = .pi * 2
        e.yAcceleration = -90
        e.particleAlphaSpeed = -0.9
        e.particleScale = 0.42
        e.particleScaleRange = 0.25
        e.particleScaleSpeed = -0.25
        e.particleRotationRange = .pi
        e.particleRotationSpeed = 2
        e.particleColor = color
        e.particleColorBlendFactor = 1
        e.particleColorSequence = SKKeyframeSequence(keyframeValues: [NSColor.white, color, color], times: [0, 0.25, 1])
        e.position = p
        e.zPosition = 500
        parent.addChild(e)
        e.run(.sequence([.wait(forDuration: 2.2), .removeFromParent()]))
    }

    static let confettiColors: [NSColor] = [
        NSColor(srgbRed: 1, green: 0.25, blue: 0.3, alpha: 1), NSColor(srgbRed: 1, green: 0.8, blue: 0.2, alpha: 1),
        NSColor(srgbRed: 0.2, green: 0.8, blue: 0.45, alpha: 1), NSColor(srgbRed: 0.3, green: 0.6, blue: 1, alpha: 1),
        NSColor(srgbRed: 0.75, green: 0.45, blue: 1, alpha: 1), NSColor.white,
    ]

    /// Paper confetti that pops up, flutters and falls.
    static func confetti(at p: CGPoint, in parent: SKNode, groundY: CGFloat) {
        for i in 0..<54 {
            let piece = SKSpriteNode(color: confettiColors[i % confettiColors.count],
                                     size: i % 3 == 0 ? CGSize(width: 4, height: 4) : CGSize(width: 3, height: 7))
            piece.position = p
            piece.zPosition = 600
            piece.zRotation = .random(in: 0...(2 * .pi))
            parent.addChild(piece)
            let angle = CGFloat.random(in: (.pi * 0.18)...(.pi * 0.82))
            let v = CGFloat.random(in: 160...360)
            let up = sin(angle) * v * 0.38
            let dx = cos(angle) * v * 0.75
            let riseT = Double.random(in: 0.3...0.45)
            let fall = (p.y + up) - (groundY + .random(in: -4...30))
            let fallT = Double(max(0.6, fall / 160))
            let rise = SKAction.moveBy(x: dx * 0.55, y: up, duration: riseT); rise.timingMode = .easeOut
            let drop = SKAction.moveBy(x: dx * 0.45 + .random(in: -30...30), y: -fall, duration: fallT); drop.timingMode = .easeIn
            let flutter = SKAction.repeatForever(.sequence([.scaleX(to: 0.15, duration: 0.12), .scaleX(to: 1, duration: 0.12)]))
            piece.run(flutter)
            piece.run(.repeatForever(.rotate(byAngle: .random(in: -8...8), duration: 1)))
            piece.run(.sequence([.group([.sequence([rise, drop]),
                                         .sequence([.wait(forDuration: riseT + fallT * 0.6), .fadeOut(withDuration: fallT * 0.4 + 0.3)])]),
                                 .removeFromParent()]))
        }
        sparkleBurst(at: p, in: parent, count: 18, color: .white, speed: 90)
    }

    /// A soft puff of snow (used when presents land).
    static func snowPuff(at p: CGPoint, in parent: SKNode, color: NSColor = .white) {
        for _ in 0..<12 {
            let d = SKSpriteNode(texture: Tex.softDot, size: CGSize(width: 7, height: 7))
            d.position = p
            d.zPosition = 450
            d.alpha = 0.9
            if color != .white { d.color = color; d.colorBlendFactor = 1 }
            parent.addChild(d)
            let dx = CGFloat.random(in: -26...26), dy = CGFloat.random(in: 2...16)
            let m = SKAction.moveBy(x: dx, y: dy, duration: 0.5); m.timingMode = .easeOut
            d.run(.sequence([.group([m, .fadeOut(withDuration: 0.6), .scale(to: 1.6, duration: 0.6)]), .removeFromParent()]))
        }
    }

    /// Speech bubble node sized to its text; caller positions it (tail tip at the origin).
    static func speechBubble(_ text: String = "Ho ho ho!", color: NSColor = NSColor(srgbRed: 0.82, green: 0.1, blue: 0.16, alpha: 1)) -> SKNode {
        let n = SKNode()
        let label = SKLabelNode(text: text)
        label.fontName = NSFont(name: "AvenirNext-Heavy", size: 18) != nil ? "AvenirNext-Heavy" : "HelveticaNeue-Bold"
        label.fontSize = 19
        label.fontColor = color
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        let width = max(132, ceil(label.frame.width) + 40)
        let bg = SKSpriteNode(texture: Tex.bubble(width: width, stroke: color.cgColor), size: CGSize(width: width, height: Tex.bubbleSize.height))
        bg.anchorPoint = CGPoint(x: 14 / width, y: 3 / Tex.bubbleSize.height)
        n.addChild(bg)
        label.position = CGPoint(x: width / 2 - 14, y: 36 - 3)
        label.zPosition = 1
        n.addChild(label)
        n.setScale(0.1)
        n.alpha = 0
        let pop = SKAction.scale(to: 1.0, duration: 0.28); pop.timingMode = .easeOut
        n.run(.sequence([
            .group([.fadeIn(withDuration: 0.12), .sequence([.scale(to: 1.12, duration: 0.18), .scale(to: 1, duration: 0.12)])]),
            .wait(forDuration: 1.8),
            .group([.fadeOut(withDuration: 0.35), .scale(to: 0.85, duration: 0.35)]),
            .removeFromParent(),
        ]))
        return n
    }
}
