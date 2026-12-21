import AppKit
import QuartzCore

/// A swagged strand of glowing bulbs along the top of a screen, under the menu bar.
///
/// Built on Core Animation rather than SpriteKit: the wires and unlit bulbs are one baked image,
/// and each bulb's lit glass (bloom baked in) twinkles with a looping opacity animation that the
/// system runs by itself. That costs this app essentially no CPU per frame.
final class LightsPanel: NSPanel {
    static let height: CGFloat = 72        // strip height below the menu bar
    private let root = CALayer()
    private var key: String?
    private var builtWidth: CGFloat = 0

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.dockWindow)) + 1)
        // Belongs to the desktop Space only, so macOS slides it away with the desktop and never
        // shows it over full-screen apps.
        collectionBehavior = [.stationary, .ignoresCycle, .fullScreenNone]
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        animationBehavior = .none
        let view = NSView()
        view.wantsLayer = true
        view.layer?.addSublayer(root)
        contentView = view
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    /// Place the strip just under the menu bar of `screen` and (re)build if needed.
    func layout(on screen: NSScreen, style: LightStyle, theme: Theme) {
        let menuBar = max(0, screen.frame.maxY - screen.visibleFrame.maxY)
        let frame = CGRect(x: screen.frame.minX, y: screen.frame.maxY - menuBar - LightsPanel.height,
                           width: screen.frame.width, height: LightsPanel.height)
        if self.frame != frame { setFrame(frame, display: false) }
        let colors = style == .multicolor && !theme.lights.isEmpty ? theme.lights : LightsPanel.palette(style)
        let key = "\(style.rawValue)-\(theme.id.rawValue)"
        guard key != self.key || abs(frame.width - builtWidth) > 0.5 else { return }
        self.key = key
        builtWidth = frame.width
        build(width: frame.width, id: theme.id, colors: colors)
    }

    func setVisible(_ visible: Bool, animated: Bool = true) {
        setVisible(visible, duration: animated ? 0.5 : 0)
    }

    func setVisible(_ visible: Bool, duration: Double) {
        CATransaction.begin()
        CATransaction.setAnimationDuration(duration)
        CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeOut))
        root.opacity = visible ? 1 : 0
        CATransaction.commit()
    }

    private func build(width: CGFloat, id: ThemeID, colors: [CGColor]) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        root.sublayers?.forEach { $0.removeFromSuperlayer() }
        root.frame = CGRect(x: 0, y: 0, width: width, height: LightsPanel.height)

        let swagCount = max(2, Int((width / id.rhythm.span).rounded()))
        let swag = width / CGFloat(swagCount)
        let anchorY = LightsPanel.height - 4     // wire hangs from just under the menu bar
        let sag = id.rhythm.sag
        let perSwag = 7

        struct Spot { let pos: CGPoint; let angle: CGFloat; let color: CGColor }
        var spots: [Spot] = []
        var cursor = 0
        for i in 0..<swagCount {
            let p0 = CGPoint(x: CGFloat(i) * swag, y: anchorY)
            let p1 = CGPoint(x: p0.x + swag, y: anchorY)
            let c = CGPoint(x: p0.x + swag / 2, y: anchorY - 2 * sag)
            for k in 0..<perSwag {
                let t = (CGFloat(k) + 0.5) / CGFloat(perSwag), u = 1 - t
                let pos = CGPoint(x: u * u * p0.x + 2 * u * t * c.x + t * t * p1.x, y: u * u * p0.y + 2 * u * t * c.y + t * t * p1.y)
                let tan = CGVector(dx: 2 * u * (c.x - p0.x) + 2 * t * (p1.x - c.x), dy: 2 * u * (c.y - p0.y) + 2 * t * (p1.y - c.y))
                let ci = cursor % colors.count
                cursor += 1
                spots.append(Spot(pos: pos, angle: atan2(tan.dy, tan.dx) * 0.38, color: colors[ci]))
            }
        }

        // Wires + unlit bulbs, baked.
        let base = CALayer()
        base.frame = root.bounds
        base.contentsScale = Tex.scale
        base.contents = Tex.image(width, LightsPanel.height) { ctx in
            for (extra, color, lw) in [(CGFloat(0), Tex.hex(0x162636, 0.85), CGFloat(1.8)),
                                       (CGFloat(-0.45), Tex.hex(0xffdf9f, 0.83), CGFloat(0.72))] {
                ctx.move(to: CGPoint(x: -4, y: anchorY))
                for i in 0..<swagCount {
                    let x0 = CGFloat(i) * swag
                    ctx.addQuadCurve(to: CGPoint(x: x0 + swag, y: anchorY), control: CGPoint(x: x0 + swag / 2, y: anchorY - 2 * (sag + extra)))
                }
                ctx.setStrokeColor(color); ctx.setLineWidth(lw); ctx.strokePath()
            }
            // Star pendants and small gold beads live on the static wire layer.
            for i in 0..<swagCount {
                let x = CGFloat(i) * swag
                if i > 0 {
                    ctx.setFillColor(Tex.hex(0xf1bb67))
                    ctx.fill(CGRect(x: x - 0.5, y: anchorY - 19, width: 1, height: 19))
                    let center = CGPoint(x: x, y: anchorY - 23)
                    Art.glow(ctx, center, 22, Tex.hex(0xffbd52), 0.55)
                    Studio(ctx,id).charm(center.x,center.y,12)
                }
                for k in 1..<perSwag {
                    let t = CGFloat(k) / CGFloat(perSwag)
                    let bead = CGPoint(x: x + t * swag, y: anchorY - 4 * sag * t * (1 - t))
                    Art.glow(ctx, bead, 6, Tex.hex(0xffcd76))
                    ctx.setFillColor(Tex.hex(0xfff2c6))
                    ctx.fillEllipse(in: CGRect(x: bead.x - 1.25, y: bead.y - 1.25, width: 2.5, height: 2.5))
                }
            }
            for (index,s) in spots.enumerated() {
                if index % perSwag == 3 {
                    let y = s.pos.y - 17
                    ctx.setFillColor(Tex.hex(0xffdf98))
                    ctx.fill(CGRect(x:s.pos.x-0.5,y:y,width:1,height:17))
                    Art.glow(ctx,CGPoint(x:s.pos.x,y:y),22,s.color)
                    Studio(ctx,id).charm(s.pos.x,y,13)
                    continue
                }
                ctx.saveGState()
                ctx.translateBy(x: s.pos.x, y: s.pos.y)
                ctx.rotate(by: s.angle)
                ctx.scaleBy(x: Tex.bulbScale, y: Tex.bulbScale)
                ctx.translateBy(x: -7, y: -22.3)
                Tex.drawBulb(ctx, s.color, lit: false)
                ctx.restoreGState()
            }
        }
        root.addSublayer(base)

        // Lit bulbs, each twinkling on its own randomized loop.
        for (index,s) in spots.enumerated() {
            if index % perSwag == 3 { continue }
            let lit = CALayer()
            lit.contents = Tex.litBulb(s.color)
            lit.contentsScale = Tex.scale
            lit.bounds = CGRect(origin: .zero, size: Tex.litSize)
            lit.anchorPoint = Tex.litAnchor
            lit.position = s.pos
            lit.setAffineTransform(CGAffineTransform(rotationAngle: s.angle))
            root.addSublayer(lit)
            lit.add(LightsPanel.twinkle(), forKey: "twinkle")
        }
        CATransaction.commit()
    }

    func renderPreview(in context: CGContext) {
        root.render(in: context)
    }

    // Gentle breathing without abrupt dark frames.
    private static func twinkle() -> CAKeyframeAnimation {
        let a = CAKeyframeAnimation(keyPath: "opacity")
        a.values = [0.65, 1, 0.82, 0.96, 0.65]
        a.keyTimes = [0, 0.32, 0.54, 0.72, 1]
        a.calculationMode = .cubic
        a.duration = .random(in: 4...8)
        a.timeOffset = .random(in: 0...a.duration)
        a.repeatCount = .infinity
        return a
    }

    static func palette(_ style: LightStyle) -> [CGColor] {
        switch style {
        case .warm: return [Tex.hex(0xffcf8a), Tex.hex(0xffd99e), Tex.hex(0xffc777)]
        case .cool: return [Tex.hex(0xdff0ff), Tex.hex(0x7fb8ff), Tex.hex(0xb8dcff), Tex.hex(0x5d9dff)]
        case .multicolor: return [Tex.hex(0xff3b3b), Tex.hex(0x2fd06a), Tex.hex(0x3d8bff), Tex.hex(0xb06bff), Tex.hex(0xffc531)]
        }
    }
}
