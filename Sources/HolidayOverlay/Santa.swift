import SpriteKit

/// Anything that crosses the sky: Santa's sleigh or a theme's flyer.
protocol Flyer: SKNode {
    var trail: SKEmitterNode { get }
    var glitter: SKEmitterNode { get }
    /// Hit-test box in local coordinates (facing right).
    var localBounds: CGRect { get }
    /// Where dropped items appear, local coordinates (facing right).
    var dropPoint: CGPoint { get }
    func update(dt: CGFloat)
}

/// A theme's flyer: animated frames, an optional trailing body (dragon, kite tail) and an
/// optional formation (geese). Faces right; flip `xScale` to fly left.
final class FlyerNode: SKNode, Flyer {
    private let art: FlyerArt
    private var sprites: [(node: SKSpriteNode, base: CGPoint, phase: CGFloat)] = []
    private var segments: [SKSpriteNode] = []
    let trail: SKEmitterNode
    let glitter: SKEmitterNode
    private var time: CGFloat = 0
    private var frameIndex = 0, frameTimer: CGFloat = 0
    let localBounds: CGRect
    var dropPoint: CGPoint { art.drop }

    init(art: FlyerArt) {
        self.art = art
        trail = Effects.sparkleTrail(colors: art.trailColors)
        glitter = Effects.glitterTrail(color: art.glitterColor)
        var bounds = CGRect(x: -art.size.width / 2, y: -art.size.height / 2, width: art.size.width, height: art.size.height)
        for o in art.flock { bounds = bounds.union(bounds.offsetBy(dx: o.x, dy: o.y)) }
        if art.segmentCount > 0 {
            let len = CGFloat(art.segmentCount) * art.segmentSpacing
            bounds = bounds.union(CGRect(x: art.segmentOrigin.x - len, y: art.segmentOrigin.y - art.segmentSize.height,
                                         width: len, height: art.segmentSize.height * 2))
        }
        localBounds = bounds.insetBy(dx: -4, dy: -4)
        super.init()
        if let seg = art.segment {
            for i in 0..<art.segmentCount {
                let n = SKSpriteNode(texture: seg, size: art.segmentSize)
                n.setScale(max(0.3, 1 - CGFloat(i) * art.segmentShrink))
                n.zPosition = 18 - CGFloat(i) * 0.01
                addChild(n); segments.append(n)
            }
        }
        for (i, o) in art.flock.enumerated() {
            let sp = SKSpriteNode(texture: art.frames[0], size: art.size)
            sp.position = o; sp.zPosition = 20
            addChild(sp)
            sprites.append((sp, o, CGFloat(i) * 1.3))
        }
        trail.position = CGPoint(x: art.segmentCount > 0 ? art.segmentOrigin.x - CGFloat(art.segmentCount) * art.segmentSpacing : -art.size.width / 2,
                                 y: art.segmentCount > 0 ? art.segmentOrigin.y : 0)
        glitter.position = trail.position
        addChild(trail); addChild(glitter)
        update(dt: 0)
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(dt: CGFloat) {
        time += dt
        frameTimer += dt
        if art.frames.count > 1, frameTimer >= art.frameTime {
            let steps = Int(frameTimer / art.frameTime)
            frameTimer -= CGFloat(steps) * art.frameTime
            frameIndex = (frameIndex + steps) % art.frames.count
        }
        for (i, s) in sprites.enumerated() {
            let f = art.frames[(frameIndex + i) % art.frames.count]
            if s.node.texture !== f { s.node.texture = f }
            s.node.position = CGPoint(x: s.base.x, y: s.base.y + sin(time * art.bobSpeed + s.phase) * art.bob)
            if art.spin { s.node.xScale = 0.55 + 0.45 * abs(cos(time * 9)) }
        }
        for (i, n) in segments.enumerated() {
            let x = art.segmentOrigin.x - CGFloat(i) * art.segmentSpacing
            let y = art.segmentOrigin.y + sin(time * 4 - CGFloat(i) * 0.6) * art.segmentWave * min(1, CGFloat(i + 1) / 3)
                + sin(time * art.bobSpeed) * art.bob
            n.position = CGPoint(x: x, y: y)
            let ny = art.segmentOrigin.y + sin(time * 4 - CGFloat(i + 1) * 0.6) * art.segmentWave
            n.zRotation = atan2(y - ny, art.segmentSpacing) * 0.8
        }
    }
}

/// Santa's sleigh team. Faces right; flip `xScale` to fly left. Origin = center of the sleigh.
final class SleighNode: SKNode, Flyer {
    private let sleigh = SKSpriteNode(texture: Tex.sleigh, size: Tex.sleighSize)
    private var deer: [(node: SKSpriteNode, base: CGPoint, phase: CGFloat)] = []
    private let reins = SKShapeNode()
    private let noseGlow = SKSpriteNode(texture: Tex.glow, size: CGSize(width: 22, height: 22))
    private let noseDot = SKSpriteNode(texture: Tex.softDot, size: CGSize(width: 6, height: 6))
    let trail = Effects.sparkleTrail()
    let glitter = Effects.glitterTrail()
    private var time: CGFloat = 0
    static let localBounds = CGRect(x: -64, y: -43, width: 367, height: 94)
    var localBounds: CGRect { SleighNode.localBounds }
    var dropPoint: CGPoint { CGPoint(x: -20, y: -10) }

    override init() {
        super.init()
        sleigh.zPosition = 20
        addChild(sleigh)

        reins.strokeColor = NSColor(srgbRed: 0.95, green: 0.78, blue: 0.35, alpha: 0.9)
        reins.lineWidth = 1.1
        reins.zPosition = 14
        addChild(reins)

        // Stagger the team so every silhouette reads even on a small screen.
        let spots: [(CGFloat, CGFloat)] = [(100, -4), (180, 5), (260, 16)]
        for (i, s) in spots.enumerated() {
            let d = SKSpriteNode(texture: Tex.reindeerFrames[i % 2], size: CGSize(width: Tex.reindeerSize.width * 0.92, height: Tex.reindeerSize.height * 0.92))
            d.position = CGPoint(x: s.0, y: s.1)
            d.zPosition = 16
            addChild(d)
            deer.append((d, d.position, CGFloat(i) * 0.9))
        }
        noseGlow.color = NSColor(srgbRed: 1, green: 0.15, blue: 0.1, alpha: 1); noseGlow.colorBlendFactor = 1
        noseGlow.zPosition = 17
        noseDot.color = NSColor(srgbRed: 1, green: 0.25, blue: 0.2, alpha: 1); noseDot.colorBlendFactor = 1
        noseDot.zPosition = 18
        addChild(noseGlow); addChild(noseDot)

        trail.position = CGPoint(x: -48, y: -10)
        glitter.position = CGPoint(x: -40, y: -14)
        addChild(trail); addChild(glitter)
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(dt: CGFloat) {
        time += dt
        sleigh.zRotation = sin(time * 3) * 0.035
        for d in deer {
            let phase = time * 10.5 + d.phase
            d.node.position.y = d.base.y + sin(phase) * 3.6
            d.node.zRotation = cos(phase) * 0.09
            let frames = Tex.reindeerFrames
            let index = Int(phase * CGFloat(frames.count) / (2 * .pi)) % frames.count
            if d.node.texture !== frames[index] { d.node.texture = frames[index] }
        }
        // lead deer's nose sits at the tip of its snout
        if let lead = deer.last {
            let nose = lead.node.convert(CGPoint(x: 27.2, y: 10.4), to: self)
            noseGlow.position = nose; noseDot.position = nose
            noseGlow.alpha = 0.7 + 0.3 * sin(time * 5)
        }
        // reins from Santa's hands to each deer's harness
        let path = CGMutablePath()
        var hand = sleigh.convert(CGPoint(x: 22, y: 2), to: self)
        for d in deer {
            let harness = d.node.convert(CGPoint(x: 11, y: 0), to: self)
            path.move(to: hand)
            path.addQuadCurve(to: harness, control: CGPoint(x: (hand.x + harness.x) / 2, y: min(hand.y, harness.y) - 10))
            hand = harness
        }
        reins.path = path
    }
}

/// A present falling, landed, or popping.
final class Present {
    let node: SKSpriteNode
    var landed = false
    var landedAt: CGFloat = 0
    var start: CGPoint
    var target: CGPoint
    var t: CGFloat = 0
    let duration: CGFloat
    let spin: CGFloat
    var fading = false

    init(node: SKSpriteNode, start: CGPoint, target: CGPoint, gravity: CGFloat = 900) {
        self.node = node; self.start = start; self.target = target
        duration = max(0.45, sqrt(2 * max(10, start.y - target.y) / gravity))
        spin = CGFloat.random(in: 1.5...2.8) * (Bool.random() ? 1 : -1) * .pi
    }
}

/// Owns the flyer (Santa or the theme's), the items it drops and the timing between flights.
final class SantaController {
    weak var layer: SKNode?
    private(set) var sleigh: Flyer?
    var theme: Theme = ThemeID.christmas.theme
    private var t: CGFloat = 0
    private var duration: CGFloat = 12
    private var from = CGPoint.zero, to = CGPoint.zero
    private var arc: CGFloat = 100
    private var dropsLeft = 0
    private var lastDrop: CGFloat = -10
    private(set) var presents: [Present] = []
    private var time: CGFloat = 0
    var size: CGSize = .zero
    var maxLanded = 8
    var presentLifetime: CGFloat = 45

    var isFlying: Bool { sleigh != nil }
    var hasFallingPresents: Bool { presents.contains { !$0.landed && !$0.fading } }

    /// Starts a flight across the screen. `ltr` = left to right.
    func launch(ltr: Bool = .random()) {
        guard let layer = layer, sleigh == nil, size.width > 0 else { return }
        let s: Flyer = theme.flyer.map { FlyerNode(art: $0) } ?? SleighNode()
        let scale: CGFloat = min(1.18, max(0.85, size.width / 1350))
        s.setScale(scale)
        s.xScale = ltr ? scale : -scale
        s.zPosition = 300
        s.trail.particleBirthRate *= 0.62
        s.glitter.particleBirthRate *= 0.52
        if let charm = theme.particles.charm {
            s.glitter.particleTexture = charm
            s.glitter.particleColorBlendFactor = 0
            s.glitter.particleScale = 0.105
            s.glitter.particleScaleRange = 0.06
            s.glitter.particleBirthRate = 14
        }
        s.trail.targetNode = layer
        s.glitter.targetNode = layer
        layer.addChild(s)
        sleigh = s
        let span = s.localBounds.width * scale
        from = CGPoint(x: ltr ? -span : size.width + span, y: size.height * .random(in: 0.48...0.7))
        to = CGPoint(x: ltr ? size.width + span : -span, y: size.height * .random(in: 0.52...0.74))
        arc = .random(in: 60...150)
        duration = (size.width + span * 2) / (CGFloat.random(in: 190...240) * theme.id.flightSpeed)
        t = 0
        dropsLeft = Int.random(in: 2...3)
        s.position = position(at: 0)
    }

    private func position(at u: CGFloat) -> CGPoint {
        CGPoint(x: from.x + (to.x - from.x) * u,
                y: from.y + (to.y - from.y) * u + arc * sin(u * .pi) + sin(u * .pi * 7) * 6)
    }

    /// Scene rect of the visible team, for hit testing.
    var hitRect: CGRect? {
        guard let s = sleigh, let scene = s.scene else { return nil }
        let b = s.localBounds
        let a = s.convert(CGPoint(x: b.minX, y: b.minY), to: scene)
        let c = s.convert(CGPoint(x: b.maxX, y: b.maxY), to: scene)
        return CGRect(x: min(a.x, c.x), y: min(a.y, c.y), width: abs(c.x - a.x), height: abs(c.y - a.y)).insetBy(dx: 0, dy: -6)
    }

    /// The sleigh body's scene position (where presents fall from).
    var sleighPoint: CGPoint? { sleigh.map { $0.position } }

    func update(dt: CGFloat, treeX: CGFloat?, groundY: CGFloat) {
        time += dt
        if let s = sleigh {
            t += dt / duration
            let u = min(1, t)
            let p = position(at: u)
            let ahead = position(at: min(1, u + 0.01))
            let angle = atan2(ahead.y - p.y, abs(ahead.x - p.x))
            s.position = p
            s.zRotation = (s.xScale > 0 ? angle : -angle) * 0.8
            s.update(dt: dt)
            if let tx = treeX, dropsLeft > 0, abs(p.x - tx) < 160, time - lastDrop > 0.45 {
                dropPresent(near: tx, groundY: groundY)
            }
            if u >= 1 {
                // let the trail fade before removing
                s.trail.particleBirthRate = 0; s.glitter.particleBirthRate = 0
                sleigh = nil
                s.run(.sequence([.wait(forDuration: 2.5), .removeFromParent()]))
            }
        }
        updatePresents(dt: dt, groundY: groundY)
    }

    /// Drop a present from the sleigh. Lands next to the tree if there is one, else straight down.
    func dropPresent(near treeX: CGFloat?, groundY: CGFloat, bonus: Bool = false) {
        guard let s = sleigh, let layer = layer else { return }
        dropsLeft -= bonus ? 0 : 1
        lastDrop = time
        let start = s.convert(s.dropPoint, to: layer)
        var x: CGFloat
        if let tx = treeX {
            let side: CGFloat = Bool.random() ? 1 : -1
            x = tx + side * .random(in: 78...128)
        } else {
            x = start.x + (s.xScale > 0 ? 80 : -80)
        }
        x = max(20, min(size.width - 20, x))
        let scale = CGFloat.random(in: 0.75...0.95)
        let node = SKSpriteNode(texture: theme.items.randomElement() ?? Tex.gift(0),
                                size: CGSize(width: theme.itemSize.width * scale, height: theme.itemSize.height * scale))
        node.anchorPoint = CGPoint(x: 0.5, y: 0.03)
        node.position = start
        node.zPosition = 200
        layer.addChild(node)
        // stack on top of an existing present if we'd overlap one
        var y = groundY
        for p in presents where p.landed && !p.fading && abs(p.node.position.x - x) < 22 {
            y = max(y, p.node.position.y + p.node.size.height * 0.78)
        }
        if y > groundY + 40 { x += 30; y = groundY }   // don't build towers
        presents.append(Present(node: node, start: start, target: CGPoint(x: x, y: y)))
        // retire the oldest if we're over the limit
        let alive = presents.filter { !$0.fading }
        if alive.count > maxLanded, let oldest = alive.first { fade(oldest) }
    }

    private func fade(_ p: Present) {
        p.fading = true
        p.node.run(.sequence([.group([.fadeOut(withDuration: 1.2), .scale(to: 0.8, duration: 1.2)]), .removeFromParent()]))
    }

    private func updatePresents(dt: CGFloat, groundY: CGFloat) {
        for p in presents where !p.landed && !p.fading {
            p.t += dt / p.duration
            let u = min(1, p.t)
            let ex = 1 - (1 - u) * (1 - u)           // ease-out horizontally
            p.node.position = CGPoint(x: p.start.x + (p.target.x - p.start.x) * ex,
                                      y: p.start.y + (p.target.y - p.start.y) * u * u)
            p.node.zRotation = p.spin * (1 - u) * (1 - u)
            if u >= 1 {
                p.landed = true
                p.landedAt = time
                p.node.zRotation = .random(in: -0.06...0.06)
                p.node.zPosition = 30
                p.node.run(.sequence([.scaleX(to: 1.18, y: 0.8, duration: 0.07), .scaleX(to: 0.95, y: 1.06, duration: 0.1),
                                      .scale(to: 1, duration: 0.12)]))
                if let layer = layer { Effects.snowPuff(at: p.node.position, in: layer, color: theme.landPuff) }
            }
        }
        for p in presents where p.landed && !p.fading && time - p.landedAt > presentLifetime { fade(p) }
        presents.removeAll { $0.fading && $0.node.parent == nil }
    }

    func present(at point: CGPoint) -> Present? {
        presents.last { !$0.fading && $0.node.frame.insetBy(dx: -4, dy: -4).contains(point) }
    }

    func pop(_ p: Present, groundY: CGFloat) {
        guard let layer = layer else { return }
        p.fading = true
        let center = CGPoint(x: p.node.position.x, y: p.node.position.y + p.node.size.height / 2)
        p.node.run(.sequence([.scale(to: 1.25, duration: 0.08), .group([.scale(to: 0.2, duration: 0.12), .fadeOut(withDuration: 0.12)]),
                              .removeFromParent()]))
        Effects.confetti(at: center, in: layer, groundY: groundY)
    }

    func clear() {
        sleigh?.removeFromParent(); sleigh = nil
        presents.forEach { $0.node.removeFromParent() }
        presents.removeAll()
    }
}
