import SpriteKit

/// The uneven strip of snow sitting on the Dock's top edge.
///
/// It thickens over time while it snows (`depth` 0…1), follows the Dock's length smoothly as apps
/// come and go, and can be partially hidden by a mask while the snowplow clears it.
final class DockSnowNode: SKNode {
    static let maxThickness: CGFloat = 7
    private let crop = SKCropNode()
    private let sprite = SKSpriteNode()
    private var mask: SKSpriteNode?
    private(set) var width: CGFloat = 0
    private var seed: UInt64 = 1
    private var placed = false
    /// What builds up (snow, leaves, petals…).
    var style = DriftStyle(key: "snow") { didSet { if style.key != oldValue.key && width > 0 { rebuildTexture() } } }

    /// 0 = a thin dusting, 1 = fully built up.
    var depth: CGFloat = 0.2 { didSet { depth = max(0, min(1, depth)); applyDepth() } }

    override init() {
        super.init()
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        crop.addChild(sprite)
        addChild(crop)
        applyDepth()
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Thicker snow grows upward; the drift's baseline (4 pt up its texture) stays on the Dock's edge.
    /// At depth 0 the Dock is bare; the first bit of snow fades in rather than popping.
    private func applyDepth() {
        sprite.yScale = max(0.01, 0.12 + 0.88 * depth)
        sprite.position.y = 4 * (1 - sprite.yScale)
        sprite.alpha = min(1, depth / 0.12)
    }

    /// Visible thickness right now, in points.
    var thickness: CGFloat { DockSnowNode.maxThickness * sprite.yScale }

    /// `rect` is the Dock bar in scene coordinates. Animates to a new length or position.
    func place(on rect: CGRect) {
        let newWidth = max(40, rect.width - 18)
        let target = CGPoint(x: rect.midX, y: rect.maxY - 6)
        if abs(newWidth - width) > 1 {
            let old = width
            width = newWidth
            rebuildTexture()
            if placed && old > 0 {
                sprite.xScale = old / newWidth
                let grow = SKAction.scaleX(to: 1, duration: 0.35); grow.timingMode = .easeInEaseOut
                sprite.run(grow, withKey: "resize")
            }
        }
        if placed && hypot(position.x - target.x, position.y - target.y) > 0.5 {
            let move = SKAction.move(to: target, duration: 0.35); move.timingMode = .easeInEaseOut
            run(move, withKey: "move")
        } else if !placed {
            position = target
        }
        placed = true
    }

    private func rebuildTexture() {
        // Reset scale first: SpriteKit applies the current scale when `size` is set.
        sprite.removeAction(forKey: "resize")
        sprite.setScale(1)
        sprite.texture = Art.drift(style, width: width, height: DockSnowNode.maxThickness, seed: seed &+ UInt64(width))
        sprite.size = CGSize(width: width, height: DockSnowNode.maxThickness + 6)
        applyDepth()
    }

    // Both rows move together so the drift keeps its thickness while it lifts.
    private var focus: CGFloat = 0
    private var rise: CGFloat = 0
    private var peak: CGFloat = 0
    private var shoulder: CGFloat = 0
    private var previousProfile: [CGFloat] = []

    func lift(at x: CGFloat) -> CGFloat {
        guard rise > 0 else { return 0 }
        let t = min(1, max(0, (abs(x - focus) - peak) / shoulder))
        return rise * (1 - t * t * (3 - 2 * t))
    }

    func followDock(_ dock: DockInfo, bar: CGRect, cursor: CGPoint?, dt: CGFloat) {
        let extra = dock.zoom - dock.tile
        var target: CGFloat = 0
        if extra > 0, let mouse = cursor,
           mouse.y >= 0, mouse.y <= bar.maxY + (rise > 0 ? extra : 3),
           mouse.x >= bar.minX - extra * 2, mouse.x <= bar.maxX + extra * 2 {
            focus = mouse.x
            peak = dock.zoom * 0.77
            shoulder = max(90, dock.zoom * 2.12)
            target = max(extra * 0.68, dock.zoom + 13 - bar.maxY)
        }
        guard target > 0 || rise > 0 else { return }
        rise += (target - rise) * (1 - exp(-dt / (target > rise ? 0.033 : 0.073)))
        if abs(target - rise) < 0.15 { rise = target }
        guard rise > 0 else {
            sprite.warpGeometry = nil
            previousProfile.removeAll(keepingCapacity: true)
            return
        }
        let columns = min(220, max(16, Int(width / 12)))
        let height = (Self.maxThickness + 6) * sprite.yScale
        // Reuse the mesh while the pointer rests. Accumulation changes scale slowly.
        let profile = [focus, peak, shoulder, (rise * 4).rounded(), position.x, width, sprite.xScale,
                       (height * 32).rounded()]
        guard profile != previousProfile else { return }
        previousProfile = profile
        var vertices = [SIMD2<Float>]()
        vertices.reserveCapacity(2 * (columns + 1))
        for i in 0...columns {
            let u = CGFloat(i) / CGFloat(columns)
            let x = position.x + (u - 0.5) * width * sprite.xScale
            let offset = (lift(at: x) * 4).rounded() / 4
            vertices.append(SIMD2(Float(u), Float(offset / height)))
        }
        for i in 0...columns { vertices.append(vertices[i] + SIMD2(0, 1)) }
        sprite.warpGeometry = SKWarpGeometryGrid(columns: columns, rows: 1, destinationPositions: vertices)
    }

    // MARK: Sweeping

    /// Hide the part of the drift the plow has already cleared. `progress` 0…1 from the start end.
    func setSwept(_ progress: CGFloat, leftToRight: Bool) {
        let m: SKSpriteNode
        if let existing = mask { m = existing } else {
            m = SKSpriteNode(color: .white, size: .zero)
            mask = m
            crop.maskNode = m
        }
        let remaining = max(0, width * (1 - progress)) + 4
        m.size = CGSize(width: remaining, height: 200)
        m.anchorPoint = leftToRight ? CGPoint(x: 1, y: 0) : CGPoint(x: 0, y: 0)
        m.position = CGPoint(x: leftToRight ? width / 2 + 2 : -width / 2 - 2, y: -10)
    }

    /// Stop sweeping part-way and show the whole layer again.
    func cancelSweep() {
        crop.maskNode = nil
        mask = nil
    }

    /// The Dock is clear: start again from a light dusting with a fresh drift shape.
    func finishSweep() {
        crop.maskNode = nil
        mask = nil
        seed &+= 7919
        depth = 0           // clean Dock; snow settles back gradually
        rebuildTexture()
    }
}

/// A little snowplow that drives along the top of the Dock pushing the snow off.
/// Faces right; flip `xScale` to drive left. Origin = bottom center of its tracks.
final class SnowPlowNode: SKNode {
    static let scale: CGFloat = 1.18
    private let art: VehicleArt
    private let body: SKSpriteNode
    private let beacon = SKSpriteNode(texture: Tex.glow, size: CGSize(width: 30, height: 30))
    private let pile: SKSpriteNode
    private let pileTexture: SKTexture
    private var brush: SKSpriteNode?
    private var time: CGFloat = 0

    /// Snow spraying off the blade and exhaust puffs; added to the world, not to the plow.
    let spray = SKEmitterNode()
    let exhaust = SKEmitterNode()

    var direction: CGFloat { xScale >= 0 ? 1 : -1 }

    init(art: VehicleArt, pile pileTexture: SKTexture, puff: NSColor) {
        self.art = art
        self.pileTexture = pileTexture
        self.puffColor = puff
        body = SKSpriteNode(texture: art.texture)
        pile = SKSpriteNode(texture: pileTexture)
        super.init()
        let s = SnowPlowNode.scale
        body.size = CGSize(width: art.size.width * s, height: art.size.height * s)
        body.anchorPoint = CGPoint(x: 0.5, y: 0)
        body.zPosition = 2
        addChild(body)

        if let b = art.beacon {
            beacon.color = art.beaconColor
            beacon.colorBlendFactor = 1
            beacon.position = localPoint(b)
            beacon.zPosition = 3
            addChild(beacon)
        }
        if let bp = art.spinBrush {
            let br = SKSpriteNode(texture: Art.brushTexture, size: CGSize(width: 22 * s, height: 22 * s))
            if let charm = art.charm {
                let hub = SKSpriteNode(texture: charm, size: CGSize(width: 18*s, height: 18*s))
                hub.zPosition = 1
                br.addChild(hub)
            }
            br.position = localPoint(bp); br.zPosition = 2.5
            br.run(.repeatForever(.rotate(byAngle: -.pi * 2, duration: 0.35)))
            addChild(br); brush = br
        }

        // the growing heap of snow in front of the blade
        pile.anchorPoint = CGPoint(x: 0.12, y: 0)
        pile.position = CGPoint(x: localPoint(art.toolTip).x - 2, y: -1)
        pile.size = .zero
        pile.zPosition = 1
        addChild(pile)

        spray.particleTexture = Tex.softDot
        spray.particleBirthRate = 0
        spray.particleLifetime = 0.9
        spray.particleLifetimeRange = 0.3
        spray.particleSpeed = 95
        spray.particleSpeedRange = 45
        spray.emissionAngleRange = 0.6
        spray.yAcceleration = -320
        spray.particleAlpha = 0.95
        spray.particleAlphaSpeed = -0.8
        spray.particleScale = 0.22
        spray.particleScaleRange = 0.14
        spray.particleScaleSpeed = 0.1
        spray.particleColor = art.sprayColor
        spray.particleColorBlendFactor = 1
        spray.particleColorRedRange = art.sprayColorRange
        spray.particleColorGreenRange = art.sprayColorRange
        spray.particleColorBlueRange = art.sprayColorRange
        spray.particlePositionRange = CGVector(dx: 4, dy: 6)
        spray.zPosition = 46

        exhaust.particleTexture = Tex.softDot
        exhaust.particleBirthRate = art.exhaust == nil ? 0 : 7
        exhaust.particleLifetime = 1.3
        exhaust.particleSpeed = 22
        exhaust.particleSpeedRange = 8
        exhaust.emissionAngle = .pi / 2
        exhaust.emissionAngleRange = 0.5
        exhaust.particleAlpha = 0.35
        exhaust.particleAlphaSpeed = -0.27
        exhaust.particleScale = 0.25
        exhaust.particleScaleSpeed = 0.35
        exhaust.particleColor = NSColor(white: 0.75, alpha: 1)
        exhaust.particleColorBlendFactor = 1
        exhaust.zPosition = 44
    }

    required init?(coder: NSCoder) { fatalError() }

    /// Texture point → plow-local point.
    private func localPoint(_ p: CGPoint) -> CGPoint {
        let s = SnowPlowNode.scale
        return CGPoint(x: (p.x - art.size.width / 2) * s, y: p.y * s)
    }
    private let puffColor: NSColor

    /// Scene-space x of the blade's leading edge.
    var bladeX: CGFloat { position.x + localPoint(art.toolTip).x * direction + 4 * direction }

    /// `push` 0…1: how much snow is in front of the blade right now.
    func update(dt: CGFloat, push: CGFloat, pileAmount: CGFloat) {
        time += dt
        body.position.y = abs(sin(time * 22)) * 0.7            // engine rumble
        body.zRotation = sin(time * 9) * 0.008
        // rotating beacon: a quick bright sweep each half second
        let phase = (time * 2).truncatingRemainder(dividingBy: 1)
        beacon.alpha = 0.25 + 0.75 * pow(max(0, cos(phase * 2 * .pi)), 6)

        let size = 6 + 26 * pileAmount
        pile.size = CGSize(width: size * 1.5, height: max(0.01, 3 + 11 * pileAmount))
        pile.alpha = pileAmount > 0.02 ? 1 : 0

        guard let world = spray.parent else { return }
        let tip = convert(localPoint(art.toolTip), to: world)
        spray.position = CGPoint(x: tip.x + 6 * direction, y: tip.y + 4)
        spray.emissionAngle = direction > 0 ? .pi * 0.33 : .pi * 0.67
        spray.particleBirthRate = push > 0 ? 12 + 110 * push : 0
        exhaust.position = convert(localPoint(art.exhaust ?? art.toolTip), to: world)
    }

    /// Detach the heap and let it tumble off the end of the Dock.
    func dumpPile(into world: SKNode) {
        guard pile.size.width > 2 else { return }
        let heap = SKSpriteNode(texture: pileTexture, size: pile.size)
        heap.anchorPoint = CGPoint(x: 0.5, y: 0)
        heap.position = convert(CGPoint(x: pile.position.x + pile.size.width / 2, y: pile.position.y), to: world)
        heap.zPosition = 45
        world.addChild(heap)
        pile.size = .zero
        let fall = SKAction.moveBy(x: 30 * direction, y: -40, duration: 0.45); fall.timingMode = .easeIn
        heap.run(.sequence([.group([fall, .rotate(byAngle: -0.6 * direction, duration: 0.45),
                                    .sequence([.wait(forDuration: 0.2), .fadeOut(withDuration: 0.25)])]),
                            .removeFromParent()]))
        Effects.snowPuff(at: heap.position, in: world, color: puffColor)
    }
}
