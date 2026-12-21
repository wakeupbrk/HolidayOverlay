import AppKit
import SpriteKit

/// Every piece of art in the app is drawn here with Core Graphics and turned into SKTextures.
/// Textures are rendered at 3× so they stay crisp on Retina displays even when scaled up a little.
enum Tex {
    static let scale: CGFloat = 3

    // MARK: - Helpers

    static func make(_ w: CGFloat, _ h: CGFloat, _ draw: (CGContext) -> Void) -> SKTexture {
        let t = SKTexture(cgImage: image(w, h, draw))
        t.filteringMode = .linear
        return t
    }

    /// Draws into a bitmap `w`×`h` points at `scale`× and returns the image.
    static func image(_ w: CGFloat, _ h: CGFloat, _ draw: (CGContext) -> Void) -> CGImage {
        let pw = max(1, Int(ceil(w * scale))), ph = max(1, Int(ceil(h * scale)))
        let ctx = CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.scaleBy(x: scale, y: scale)
        ctx.setShouldAntialias(true)
        ctx.interpolationQuality = .high
        draw(ctx)
        return ctx.makeImage()!
    }

    static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: r, green: g, blue: b, alpha: a)
    }

    static func hex(_ v: UInt32, _ a: CGFloat = 1) -> CGColor {
        rgb(CGFloat((v >> 16) & 0xff) / 255, CGFloat((v >> 8) & 0xff) / 255, CGFloat(v & 0xff) / 255, a)
    }

    static func mix(_ c: CGColor, _ d: CGColor, _ t: CGFloat) -> CGColor {
        let a = c.converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil)!.components!
        let b = d.converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil)!.components!
        return rgb(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t)
    }

    static func gradient(_ colors: [CGColor], _ locs: [CGFloat]) -> CGGradient {
        CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: colors as CFArray, locations: locs)!
    }

    static func radial(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ colors: [CGColor], _ locs: [CGFloat], from c0: CGPoint? = nil) {
        ctx.drawRadialGradient(gradient(colors, locs), startCenter: c0 ?? c, startRadius: 0, endCenter: c, endRadius: r, options: [])
    }

    static func linear(_ ctx: CGContext, _ p0: CGPoint, _ p1: CGPoint, _ colors: [CGColor], _ locs: [CGFloat]? = nil) {
        let l = locs ?? colors.indices.map { CGFloat($0) / CGFloat(max(1, colors.count - 1)) }
        ctx.drawLinearGradient(gradient(colors, l), start: p0, end: p1, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    /// Fill `path` with a gradient by clipping.
    static func fill(_ ctx: CGContext, _ path: CGPath, _ body: (CGContext) -> Void) {
        ctx.saveGState(); ctx.addPath(path); ctx.clip(); body(ctx); ctx.restoreGState()
    }

    // MARK: - Particles & glows

    static let softDot: SKTexture = make(32, 32) { ctx in
        radial(ctx, CGPoint(x: 16, y: 16), 16,
               [rgb(1, 1, 1, 1), rgb(1, 1, 1, 0.9), rgb(0.92, 0.96, 1, 0.38), rgb(0.8, 0.88, 1, 0.1), rgb(0.8, 0.88, 1, 0)],
               [0, 0.22, 0.5, 0.78, 1])
    }

    static let glow: SKTexture = make(64, 64) { ctx in
        radial(ctx, CGPoint(x: 32, y: 32), 32,
               [rgb(1, 1, 1, 1), rgb(1, 1, 1, 0.55), rgb(1, 1, 1, 0.2), rgb(1, 1, 1, 0.06), rgb(1, 1, 1, 0)],
               [0, 0.12, 0.35, 0.65, 1])
    }

    static let shadow: SKTexture = make(64, 20) { ctx in
        ctx.saveGState()
        ctx.translateBy(x: 32, y: 10); ctx.scaleBy(x: 1, y: 10.0 / 32.0)
        radial(ctx, .zero, 32, [rgb(0, 0, 0, 0.55), rgb(0, 0, 0, 0.25), rgb(0, 0, 0, 0)], [0, 0.5, 1])
        ctx.restoreGState()
    }

    static let sparkle: SKTexture = make(32, 32) { ctx in
        let c = CGPoint(x: 16, y: 16)
        radial(ctx, c, 9, [rgb(1, 1, 1, 0.9), rgb(1, 1, 1, 0.3), rgb(1, 1, 1, 0)], [0, 0.35, 1])
        ctx.setFillColor(rgb(1, 1, 1, 1))
        for angle in [0.0, Double.pi / 2] {
            ctx.saveGState()
            ctx.translateBy(x: 16, y: 16); ctx.rotate(by: CGFloat(angle))
            let p = CGMutablePath()
            p.move(to: CGPoint(x: -15, y: 0)); p.addQuadCurve(to: CGPoint(x: 0, y: 1.6), control: CGPoint(x: -2, y: 0.5))
            p.addQuadCurve(to: CGPoint(x: 15, y: 0), control: CGPoint(x: 2, y: 0.5))
            p.addQuadCurve(to: CGPoint(x: 0, y: -1.6), control: CGPoint(x: 2, y: -0.5))
            p.addQuadCurve(to: CGPoint(x: -15, y: 0), control: CGPoint(x: -2, y: -0.5))
            ctx.addPath(p); ctx.fillPath()
            ctx.restoreGState()
        }
    }

    /// A detailed six-armed snowflake with a faint cool shadow so it still reads on white windows.
    static let flake: SKTexture = make(48, 48) { ctx in
        let path = CGMutablePath()
        for i in 0..<6 {
            let t = CGAffineTransform(translationX: 24, y: 24).rotated(by: CGFloat(i) * .pi / 3)
            path.move(to: CGPoint(x: 2.5, y: 0), transform: t)
            path.addLine(to: CGPoint(x: 19, y: 0), transform: t)
            for (pos, len) in [(8.0, 5.5), (13.0, 4.0)] as [(CGFloat, CGFloat)] {
                path.move(to: CGPoint(x: pos, y: 0), transform: t)
                path.addLine(to: CGPoint(x: pos + len * 0.55, y: len * 0.85), transform: t)
                path.move(to: CGPoint(x: pos, y: 0), transform: t)
                path.addLine(to: CGPoint(x: pos + len * 0.55, y: -len * 0.85), transform: t)
            }
        }
        // hexagonal core
        let hex = CGMutablePath()
        for i in 0..<6 {
            let a = CGFloat(i) * .pi / 3 + .pi / 6
            let p = CGPoint(x: 24 + cos(a) * 3.6, y: 24 + sin(a) * 3.6)
            i == 0 ? hex.move(to: p) : hex.addLine(to: p)
        }
        hex.closeSubpath()
        ctx.setLineCap(.round); ctx.setLineJoin(.round)
        // pass 1: soft cool shadow for contrast on light backgrounds
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -0.6), blur: 2.2, color: rgb(0.1, 0.2, 0.4, 0.55))
        ctx.setStrokeColor(rgb(1, 1, 1, 1)); ctx.setLineWidth(1.7)
        ctx.addPath(path); ctx.strokePath()
        ctx.restoreGState()
        // pass 2: glow
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: 3.5, color: rgb(0.85, 0.93, 1, 0.9))
        ctx.setStrokeColor(rgb(1, 1, 1, 1)); ctx.setLineWidth(1.5)
        ctx.addPath(path); ctx.strokePath()
        ctx.setFillColor(rgb(1, 1, 1, 1)); ctx.addPath(hex); ctx.fillPath()
        ctx.restoreGState()
        for i in 0..<6 {
            let a = CGFloat(i) * .pi / 3
            ctx.setFillColor(rgb(1, 1, 1, 1))
            ctx.fillEllipse(in: CGRect(x: 24 + cos(a) * 19.5 - 1.3, y: 24 + sin(a) * 19.5 - 1.3, width: 2.6, height: 2.6))
        }
    }

    // MARK: - Light bulbs

    private static var bulbCache: [String: SKTexture] = [:]

    /// A C7-style glass bulb hanging downward from a socket. `lit` adds a hot inner core.
    static func bulb(_ color: CGColor, lit: Bool) -> SKTexture {
        let key = "\(color.components ?? [])-\(lit)"
        if let t = bulbCache[key] { return t }
        let t = make(14, 24) { drawBulb($0, color, lit: lit) }
        bulbCache[key] = t
        return t
    }


    /// Draws a bulb in a 14×24 box; the socket's top center is at (7, 22.3).
    static func drawBulb(_ ctx: CGContext, _ color: CGColor, lit: Bool) {
        // glass
        let g = CGMutablePath()
        g.move(to: CGPoint(x: 4, y: 17.5))
        g.addCurve(to: CGPoint(x: 7, y: 1), control1: CGPoint(x: 0.2, y: 12), control2: CGPoint(x: 3.2, y: 3))
        g.addCurve(to: CGPoint(x: 10, y: 17.5), control1: CGPoint(x: 10.8, y: 3), control2: CGPoint(x: 13.8, y: 12))
        g.closeSubpath()
        let dark = mix(color, rgb(0, 0, 0), lit ? 0.35 : 0.62)
        let light = mix(color, rgb(1, 1, 1), lit ? 0.55 : 0.12)
        fill(ctx, g) { ctx in
            radial(ctx, CGPoint(x: 7, y: 9), 10,
                   lit ? [rgb(1, 1, 0.97), light, color, dark] : [light, mix(color, rgb(0, 0, 0), 0.4), dark, dark],
                   [0, 0.3, 0.65, 1], from: CGPoint(x: 6, y: 8))
        }
        ctx.setStrokeColor(mix(dark, rgb(0, 0, 0, 1), 0.3)); ctx.setAlpha(0.35); ctx.setLineWidth(0.5)
        ctx.addPath(g); ctx.strokePath(); ctx.setAlpha(1)
        // specular highlight
        ctx.setFillColor(rgb(1, 1, 1, lit ? 0.75 : 0.45))
        ctx.fillEllipse(in: CGRect(x: 4.2, y: 9.5, width: 1.8, height: 5))
        // socket
        let s = CGPath(roundedRect: CGRect(x: 3.6, y: 16.5, width: 6.8, height: 7), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        fill(ctx, s) { ctx in linear(ctx, CGPoint(x: 3.6, y: 0), CGPoint(x: 10.4, y: 0), [hex(0x2d5a32), hex(0x14361b), hex(0x0b2410)]) }
        ctx.setStrokeColor(rgb(1, 1, 1, 0.15)); ctx.setLineWidth(0.4)
        for y in stride(from: CGFloat(18), to: 23, by: 1.6) { ctx.move(to: CGPoint(x: 4, y: y)); ctx.addLine(to: CGPoint(x: 10, y: y)) }
        ctx.strokePath()
    }

    static let bulbScale: CGFloat = 0.75
    static let litSize = CGSize(width: 60, height: 64)
    static let litAnchor = CGPoint(x: 0.5, y: (30 - 10 * 0.75 + 22.3 * 0.75) / 64)
    private static var litCache: [String: CGImage] = [:]

    /// A lit bulb with its bloom baked in: one sprite per bulb keeps the node count tiny.
    static func litBulb(_ color: CGColor) -> CGImage {
        let key = "\(color.components ?? [])"
        if let t = litCache[key] { return t }
        let t = image(litSize.width, litSize.height) { ctx in
            let c = CGPoint(x: 30, y: 30)
            radial(ctx, c, 30, [mix(color, rgb(1, 1, 1), 0.1).copy(alpha: 0.42)!, color.copy(alpha: 0.2)!, color.copy(alpha: 0.07)!, color.copy(alpha: 0)!],
                   [0, 0.3, 0.62, 1])
            radial(ctx, c, 11, [rgb(1, 1, 1, 0.55), mix(color, rgb(1, 1, 1), 0.5).copy(alpha: 0.3)!, color.copy(alpha: 0)!], [0, 0.45, 1])
            ctx.saveGState()
            ctx.translateBy(x: c.x - 7 * bulbScale, y: c.y - 10 * bulbScale)
            ctx.scaleBy(x: bulbScale, y: bulbScale)
            drawBulb(ctx, color, lit: true)
            ctx.restoreGState()
        }
        litCache[key] = t
        return t
    }

    private static var dotCache: [String: SKTexture] = [:]
    /// A small light point with a colored glow (used on the tree).
    static func glowDot(_ color: CGColor) -> SKTexture {
        let key = "\(color.components ?? [])"
        if let t = dotCache[key] { return t }
        let t = make(30, 30) { ctx in
            let c = CGPoint(x: 15, y: 15)
            radial(ctx, c, 15, [color.copy(alpha: 0.75)!, color.copy(alpha: 0.3)!, color.copy(alpha: 0.08)!, color.copy(alpha: 0)!], [0, 0.18, 0.5, 1])
            radial(ctx, c, 3.4, [rgb(1, 1, 1, 1), mix(color, rgb(1, 1, 1), 0.6), mix(color, rgb(1, 1, 1), 0.3).copy(alpha: 0)!], [0, 0.5, 1])
        }
        dotCache[key] = t
        return t
    }

    // MARK: - Star

    static let star: SKTexture = make(44, 44) { ctx in
        let c = CGPoint(x: 22, y: 22)
        let p = CGMutablePath()
        for i in 0..<10 {
            let r: CGFloat = i % 2 == 0 ? 19 : 8
            let a = CGFloat(i) * .pi / 5 + .pi / 2
            let pt = CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r)
            i == 0 ? p.move(to: pt) : p.addLine(to: pt)
        }
        p.closeSubpath()
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: 4, color: rgb(1, 0.8, 0.3, 0.9))
        ctx.setFillColor(hex(0xffd34d)); ctx.addPath(p); ctx.fillPath()
        ctx.restoreGState()
        fill(ctx, p) { ctx in
            radial(ctx, c, 19, [rgb(1, 1, 0.92), hex(0xffe27a), hex(0xf5b82e), hex(0xc98410)], [0, 0.3, 0.7, 1], from: CGPoint(x: 19, y: 26))
            // facet shading: darken alternate halves of each point
            ctx.setFillColor(rgb(0.55, 0.3, 0, 0.18))
            for i in stride(from: 0, to: 10, by: 2) {
                let a = CGFloat(i) * .pi / 5 + .pi / 2
                let tip = CGPoint(x: c.x + cos(a) * 19, y: c.y + sin(a) * 19)
                let a2 = CGFloat(i + 1) * .pi / 5 + .pi / 2
                let v = CGPoint(x: c.x + cos(a2) * 8, y: c.y + sin(a2) * 8)
                ctx.move(to: c); ctx.addLine(to: tip); ctx.addLine(to: v); ctx.closePath()
            }
            ctx.fillPath()
        }
        ctx.setStrokeColor(hex(0xa86a00, 0.6)); ctx.setLineWidth(0.6); ctx.addPath(p); ctx.strokePath()
    }

    // MARK: - Christmas tree

    static let treeSize = CGSize(width: 150, height: 196)
    struct Tier { let top: CGFloat; let bottom: CGFloat; let half: CGFloat }
    static let tiers: [Tier] = [
        Tier(top: 92, bottom: 26, half: 68),
        Tier(top: 124, bottom: 62, half: 54),
        Tier(top: 154, bottom: 98, half: 41),
        Tier(top: 184, bottom: 130, half: 27),
    ]

    /// Positions (in tree texture points) for the dynamic twinkling lights.
    static let treeLightPoints: [CGPoint] = {
        var pts: [CGPoint] = []
        let cx = treeSize.width / 2
        for (i, t) in tiers.enumerated() {
            let n = 5 - i
            for k in 0..<n {
                let f = (CGFloat(k) + 0.5) / CGFloat(n)
                // follow a gently drooping garland line across the tier
                let x = cx - t.half * 0.86 + f * t.half * 1.72
                let y = t.bottom + 10 + (t.top - t.bottom) * 0.12 + sin(f * .pi) * -4 + (CGFloat(k % 2) * 7)
                pts.append(CGPoint(x: x, y: y))
            }
        }
        return pts
    }()

    private static func tierPath(_ t: Tier, cx: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: cx, y: t.top))
        p.addQuadCurve(to: CGPoint(x: cx - t.half, y: t.bottom + 2), control: CGPoint(x: cx - t.half * 0.3, y: (t.top + t.bottom) / 2 - 4))
        let n = max(3, Int(t.half / 12))
        let seg = (t.half * 2) / CGFloat(n)
        for i in 0..<n {
            let x0 = cx - t.half + seg * CGFloat(i)
            let yEnd = t.bottom + (i == n - 1 ? 2 : 3)
            p.addQuadCurve(to: CGPoint(x: x0 + seg, y: yEnd), control: CGPoint(x: x0 + seg / 2, y: t.bottom - 6))
        }
        p.addQuadCurve(to: CGPoint(x: cx, y: t.top), control: CGPoint(x: cx + t.half * 0.3, y: (t.top + t.bottom) / 2 - 4))
        p.closeSubpath()
        return p
    }

    static let tree: SKTexture = make(treeSize.width, treeSize.height) { ctx in
        let cx = treeSize.width / 2
        // trunk
        let trunk = CGPath(roundedRect: CGRect(x: cx - 9, y: 8, width: 18, height: 26), cornerWidth: 3, cornerHeight: 3, transform: nil)
        fill(ctx, trunk) { ctx in linear(ctx, CGPoint(x: cx - 9, y: 0), CGPoint(x: cx + 9, y: 0), [hex(0x8a5a33), hex(0x6b4024), hex(0x3d2414)]) }

        for t in tiers {
            let path = tierPath(t, cx: cx)
            // drop shadow onto the tier below
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -3), blur: 6, color: rgb(0, 0.08, 0.02, 0.55))
            ctx.setFillColor(hex(0x1f5a33)); ctx.addPath(path); ctx.fillPath()
            ctx.restoreGState()
            fill(ctx, path) { ctx in
                linear(ctx, CGPoint(x: cx - t.half, y: 0), CGPoint(x: cx + t.half, y: 0),
                       [hex(0x4f9a52), hex(0x2f7a3e), hex(0x1d5a2f), hex(0x123f22)], [0, 0.35, 0.7, 1])
                // darker toward the bottom of each tier, highlight near the top
                linear(ctx, CGPoint(x: 0, y: t.top), CGPoint(x: 0, y: t.bottom - 6),
                       [rgb(0.8, 1, 0.8, 0.18), rgb(0, 0, 0, 0), rgb(0, 0.05, 0, 0.32)], [0, 0.45, 1])
                // needle texture: short strokes
                ctx.setLineWidth(0.7); ctx.setLineCap(.round)
                var rng = SeededRandom(seed: UInt64(t.top * 7))
                for _ in 0..<Int(t.half * 2.2) {
                    let y = CGFloat.random(in: t.bottom...t.top, using: &rng)
                    let frac = (t.top - y) / (t.top - t.bottom)
                    let x = cx + CGFloat.random(in: -1...1, using: &rng) * t.half * frac
                    let side: CGFloat = x < cx ? -1 : 1
                    ctx.setStrokeColor(rng.next() % 2 == 0 ? rgb(0.55, 0.85, 0.5, 0.35) : rgb(0, 0.12, 0.05, 0.35))
                    ctx.move(to: CGPoint(x: x, y: y)); ctx.addLine(to: CGPoint(x: x + side * 3, y: y - 2.5))
                    ctx.strokePath()
                }
            }
            // snow resting on the scalloped edge, heavier on the left (lit) side
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -0.8), blur: 1.5, color: rgb(0.2, 0.3, 0.5, 0.45))
            // follow each scallop with a soft cap of snow
            let n = max(3, Int(t.half / 12)); let seg = (t.half * 2) / CGFloat(n)
            ctx.setStrokeColor(rgb(1, 1, 1, 0.95)); ctx.setLineCap(.round)
            for i in 0..<n {
                let x0 = cx - t.half + seg * CGFloat(i)
                let y0 = t.bottom + (i == 0 ? 2 : 3), y1 = t.bottom + (i == n - 1 ? 2 : 3)
                ctx.setLineWidth(i < n / 2 + 1 ? 2.4 : 1.7)
                ctx.move(to: CGPoint(x: x0 + seg * 0.12, y: y0 + 2.2 - (y0 - t.bottom) * 0.6))
                ctx.addQuadCurve(to: CGPoint(x: x0 + seg * 0.88, y: y1 + 2.2 - (y1 - t.bottom) * 0.6),
                                 control: CGPoint(x: x0 + seg / 2, y: t.bottom - 3.2))
                ctx.strokePath()
            }
            // snow line on the left slope
            ctx.setStrokeColor(rgb(1, 1, 1, 0.9)); ctx.setLineWidth(2.2); ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: cx - 2, y: t.top - 3))
            ctx.addQuadCurve(to: CGPoint(x: cx - t.half * 0.55, y: t.bottom + (t.top - t.bottom) * 0.38),
                             control: CGPoint(x: cx - t.half * 0.28, y: (t.top + t.bottom) / 2 + 2))
            ctx.strokePath()
            ctx.restoreGState()

            // golden bead garland
            ctx.setFillColor(hex(0xf7d27a))
            let gy0 = t.bottom + (t.top - t.bottom) * 0.42, gy1 = t.bottom + (t.top - t.bottom) * 0.18
            var s: CGFloat = 0
            while s <= 1 {
                let x = cx - t.half * 0.62 + s * t.half * 1.35
                let y = gy0 + (gy1 - gy0) * s - sin(s * .pi) * 5
                ctx.fillEllipse(in: CGRect(x: x - 1, y: y - 1, width: 2, height: 2))
                s += 0.045
            }
        }

        // baubles
        let baubles: [(CGPoint, CGColor, CGFloat)] = [
            (CGPoint(x: cx - 38, y: 44), hex(0xd62839), 5.5), (CGPoint(x: cx + 30, y: 50), hex(0xf2b632), 5),
            (CGPoint(x: cx + 4, y: 38), hex(0x3a7bd5), 4.5), (CGPoint(x: cx - 22, y: 80), hex(0xf2b632), 4.5),
            (CGPoint(x: cx + 24, y: 86), hex(0xd62839), 4.5), (CGPoint(x: cx - 4, y: 112), hex(0xc0c8d8), 4.2),
            (CGPoint(x: cx + 18, y: 118), hex(0x3a7bd5), 3.8), (CGPoint(x: cx - 18, y: 140), hex(0xd62839), 3.8),
            (CGPoint(x: cx + 6, y: 152), hex(0xf2b632), 3.4), (CGPoint(x: cx + 50, y: 36), hex(0xc0c8d8), 4),
        ]
        for (p, c, r) in baubles {
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0.5, height: -1), blur: 1.5, color: rgb(0, 0, 0, 0.45))
            ctx.setFillColor(c); ctx.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
            ctx.restoreGState()
            ctx.saveGState()
            ctx.addEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)); ctx.clip()
            radial(ctx, p, r * 1.1, [mix(c, rgb(1, 1, 1), 0.7), c, mix(c, rgb(0, 0, 0), 0.5)], [0, 0.45, 1],
                   from: CGPoint(x: p.x - r * 0.35, y: p.y + r * 0.35))
            ctx.restoreGState()
            ctx.setFillColor(rgb(1, 1, 1, 0.85))
            ctx.fillEllipse(in: CGRect(x: p.x - r * 0.55, y: p.y + r * 0.2, width: r * 0.45, height: r * 0.35))
            ctx.setFillColor(hex(0xb8a070)); ctx.fill(CGRect(x: p.x - 1.2, y: p.y + r - 0.5, width: 2.4, height: 1.8))
        }
    }

    // MARK: - Gifts

    static let giftPalettes: [(box: UInt32, ribbon: UInt32)] = [
        (0xd62839, 0xf7d27a), (0x2a8a4a, 0xe8384a), (0x2f6fd0, 0xeef2f8),
        (0xf2b632, 0xc81d2e), (0x8a4fd1, 0xf7d27a), (0xf4f1ea, 0xd62839),
    ]
    private static var giftCache: [Int: SKTexture] = [:]
    static let giftSize = CGSize(width: 30, height: 30)

    static func gift(_ index: Int) -> SKTexture {
        let i = ((index % giftPalettes.count) + giftPalettes.count) % giftPalettes.count
        if let t = giftCache[i] { return t }
        let pal = giftPalettes[i]
        let t = gift(box: hex(pal.box), ribbon: hex(pal.ribbon))
        giftCache[i] = t
        return t
    }

    static func gift(box: CGColor, ribbon rib: CGColor) -> SKTexture {
        make(giftSize.width, giftSize.height) { ctx in
            let body = CGRect(x: 3, y: 1, width: 24, height: 17)
            fill(ctx, CGPath(rect: body, transform: nil)) { ctx in
                linear(ctx, CGPoint(x: 3, y: 0), CGPoint(x: 27, y: 0), [mix(box, rgb(1, 1, 1), 0.18), box, mix(box, rgb(0, 0, 0), 0.35)], [0, 0.5, 1])
                // subtle diagonal stripes pattern
                ctx.setStrokeColor(mix(box, rgb(1, 1, 1), 0.25)); ctx.setAlpha(0.25); ctx.setLineWidth(1.5)
                for k in stride(from: -20, through: 30, by: 6) { ctx.move(to: CGPoint(x: CGFloat(k), y: 0)); ctx.addLine(to: CGPoint(x: CGFloat(k) + 20, y: 20)) }
                ctx.strokePath(); ctx.setAlpha(1)
            }
            // lid
            let lid = CGPath(roundedRect: CGRect(x: 1.5, y: 16.5, width: 27, height: 6), cornerWidth: 1, cornerHeight: 1, transform: nil)
            ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 1.5, color: rgb(0, 0, 0, 0.4))
            ctx.setFillColor(box); ctx.addPath(lid); ctx.fillPath(); ctx.restoreGState()
            fill(ctx, lid) { ctx in linear(ctx, CGPoint(x: 0, y: 22.5), CGPoint(x: 0, y: 16.5), [mix(box, rgb(1, 1, 1), 0.3), mix(box, rgb(0, 0, 0), 0.15)]) }
            // ribbons
            let rv = CGRect(x: 12.5, y: 1, width: 5, height: 21.5)
            fill(ctx, CGPath(rect: rv, transform: nil)) { ctx in linear(ctx, CGPoint(x: 12.5, y: 0), CGPoint(x: 17.5, y: 0), [mix(rib, rgb(1, 1, 1), 0.4), rib, mix(rib, rgb(0, 0, 0), 0.25)]) }
            ctx.setFillColor(mix(rib, rgb(0, 0, 0), 0.1)); ctx.fill(CGRect(x: 1.5, y: 18, width: 27, height: 2.6))
            // bow
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -0.5), blur: 1, color: rgb(0, 0, 0, 0.35))
            for side: CGFloat in [-1, 1] {
                ctx.saveGState()
                ctx.translateBy(x: 15, y: 24); ctx.rotate(by: side * 0.5)
                let loop = CGPath(ellipseIn: CGRect(x: side > 0 ? 0 : -8.5, y: -2.4, width: 8.5, height: 5.2), transform: nil)
                fill(ctx, loop) { ctx in linear(ctx, CGPoint(x: 0, y: 3), CGPoint(x: 0, y: -3), [mix(rib, rgb(1, 1, 1), 0.45), mix(rib, rgb(0, 0, 0), 0.2)]) }
                ctx.setFillColor(mix(rib, rgb(0, 0, 0), 0.35)); ctx.fillEllipse(in: CGRect(x: side > 0 ? 2.5 : -5.5, y: -0.8, width: 3, height: 1.6))
                ctx.restoreGState()
            }
            ctx.setFillColor(mix(rib, rgb(0, 0, 0), 0.1)); ctx.fillEllipse(in: CGRect(x: 12.8, y: 22, width: 4.4, height: 4))
            ctx.restoreGState()
        }
    }

    // MARK: - Santa, sleigh & reindeer

    static let sleighSize = CGSize(width: 124, height: 78)

    static let sleigh: SKTexture = make(sleighSize.width, sleighSize.height) { ctx in
        let red = hex(0xd21f2b), darkRed = hex(0x7a0b14), gold = hex(0xf2c14e), skin = hex(0xf6c9a8)
        // --- sack with presents (behind Santa)
        let sack = CGMutablePath()
        sack.move(to: CGPoint(x: 12, y: 36))
        sack.addCurve(to: CGPoint(x: 22, y: 66), control1: CGPoint(x: 4, y: 46), control2: CGPoint(x: 10, y: 64))
        sack.addCurve(to: CGPoint(x: 40, y: 38), control1: CGPoint(x: 36, y: 68), control2: CGPoint(x: 42, y: 50))
        sack.closeSubpath()
        fill(ctx, sack) { ctx in linear(ctx, CGPoint(x: 6, y: 0), CGPoint(x: 40, y: 0), [hex(0xb07a48), hex(0x8a5a30), hex(0x5e3a1c)]) }
        // presents peeking out
        ctx.setFillColor(hex(0x2a8a4a)); ctx.fill(CGRect(x: 15, y: 60, width: 9, height: 8))
        ctx.setFillColor(hex(0xf7d27a)); ctx.fill(CGRect(x: 18.7, y: 60, width: 1.8, height: 8))
        ctx.setFillColor(hex(0x2f6fd0)); ctx.fill(CGRect(x: 24, y: 62, width: 8, height: 7))
        ctx.setFillColor(hex(0xeef2f8)); ctx.fill(CGRect(x: 27.2, y: 62, width: 1.6, height: 7))

        // --- Santa
        // coat / torso
        let torso = CGPath(ellipseIn: CGRect(x: 40, y: 26, width: 28, height: 32), transform: nil)
        fill(ctx, torso) { ctx in radial(ctx, CGPoint(x: 52, y: 46), 22, [hex(0xf0353f), red, darkRed], [0, 0.55, 1], from: CGPoint(x: 48, y: 50)) }
        // arm reaching forward for the reins
        ctx.setStrokeColor(red); ctx.setLineWidth(6.5); ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 60, y: 46)); ctx.addQuadCurve(to: CGPoint(x: 76, y: 42), control: CGPoint(x: 70, y: 48)); ctx.strokePath()
        ctx.setFillColor(rgb(1, 1, 1)); ctx.fillEllipse(in: CGRect(x: 73, y: 39, width: 6, height: 6))
        ctx.setFillColor(hex(0x2b2b2b)); ctx.fillEllipse(in: CGRect(x: 77, y: 39.5, width: 5.5, height: 5.5)) // mitten
        // beard
        let beard = CGMutablePath()
        beard.move(to: CGPoint(x: 52, y: 60))
        beard.addCurve(to: CGPoint(x: 58, y: 40), control1: CGPoint(x: 48, y: 52), control2: CGPoint(x: 50, y: 40))
        beard.addCurve(to: CGPoint(x: 68, y: 58), control1: CGPoint(x: 66, y: 40), control2: CGPoint(x: 70, y: 50))
        beard.closeSubpath()
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: rgb(0, 0, 0, 0.3))
        ctx.setFillColor(rgb(0.98, 0.98, 1)); ctx.addPath(beard); ctx.fillPath(); ctx.restoreGState()
        // face
        ctx.setFillColor(skin); ctx.fillEllipse(in: CGRect(x: 54, y: 55, width: 12, height: 11))
        ctx.setFillColor(hex(0xf08a8a, 0.8)); ctx.fillEllipse(in: CGRect(x: 61.5, y: 56.5, width: 4, height: 3))
        ctx.setFillColor(hex(0x2b1a12)); ctx.fillEllipse(in: CGRect(x: 61, y: 60.5, width: 1.8, height: 1.8))
        // moustache
        ctx.setFillColor(rgb(1, 1, 1)); ctx.fillEllipse(in: CGRect(x: 59, y: 54.5, width: 9, height: 4))
        ctx.fillEllipse(in: CGRect(x: 66, y: 57, width: 2.6, height: 2.6)) // nose highlight-ish
        ctx.setFillColor(hex(0xf3a99a)); ctx.fillEllipse(in: CGRect(x: 65.5, y: 57.5, width: 3.2, height: 3))
        // hat
        let hat = CGMutablePath()
        hat.move(to: CGPoint(x: 52, y: 64))
        hat.addCurve(to: CGPoint(x: 40, y: 70), control1: CGPoint(x: 54, y: 74), control2: CGPoint(x: 46, y: 76))
        hat.addCurve(to: CGPoint(x: 68, y: 64), control1: CGPoint(x: 52, y: 80), control2: CGPoint(x: 66, y: 74))
        hat.closeSubpath()
        fill(ctx, hat) { ctx in linear(ctx, CGPoint(x: 0, y: 76), CGPoint(x: 0, y: 62), [hex(0xf0353f), darkRed]) }
        ctx.setFillColor(rgb(1, 1, 1)); ctx.fillEllipse(in: CGRect(x: 36, y: 66, width: 7, height: 7))
        ctx.addPath(CGPath(roundedRect: CGRect(x: 51, y: 61.5, width: 18, height: 4.5), cornerWidth: 2.2, cornerHeight: 2.2, transform: nil))
        ctx.fillPath()

        // --- sleigh body
        let body = CGMutablePath()
        body.move(to: CGPoint(x: 6, y: 16))
        body.addLine(to: CGPoint(x: 4, y: 46))
        body.addCurve(to: CGPoint(x: 20, y: 44), control1: CGPoint(x: 8, y: 52), control2: CGPoint(x: 16, y: 50))
        body.addCurve(to: CGPoint(x: 84, y: 34), control1: CGPoint(x: 34, y: 34), control2: CGPoint(x: 64, y: 32))
        body.addCurve(to: CGPoint(x: 100, y: 46), control1: CGPoint(x: 92, y: 36), control2: CGPoint(x: 94, y: 46))
        body.addCurve(to: CGPoint(x: 104, y: 36), control1: CGPoint(x: 106, y: 46), control2: CGPoint(x: 108, y: 40))
        body.addCurve(to: CGPoint(x: 90, y: 16), control1: CGPoint(x: 100, y: 28), control2: CGPoint(x: 96, y: 18))
        body.closeSubpath()
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 3, color: rgb(0, 0, 0, 0.4))
        ctx.setFillColor(red); ctx.addPath(body); ctx.fillPath(); ctx.restoreGState()
        fill(ctx, body) { ctx in
            linear(ctx, CGPoint(x: 0, y: 48), CGPoint(x: 0, y: 14), [hex(0xf2444e), red, darkRed], [0, 0.4, 1])
            radial(ctx, CGPoint(x: 30, y: 36), 30, [rgb(1, 1, 1, 0.18), rgb(1, 1, 1, 0)], [0, 1])
        }
        // gold trim and swirl
        ctx.setStrokeColor(gold); ctx.setLineWidth(1.8); ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 5, y: 44)); ctx.addCurve(to: CGPoint(x: 20, y: 42.5), control1: CGPoint(x: 9, y: 49), control2: CGPoint(x: 16, y: 48))
        ctx.addCurve(to: CGPoint(x: 84, y: 32), control1: CGPoint(x: 34, y: 32.5), control2: CGPoint(x: 64, y: 30.5))
        ctx.strokePath()
        ctx.setLineWidth(1.4)
        ctx.move(to: CGPoint(x: 30, y: 26)); ctx.addCurve(to: CGPoint(x: 62, y: 24), control1: CGPoint(x: 38, y: 34), control2: CGPoint(x: 52, y: 16))
        ctx.addArc(center: CGPoint(x: 64, y: 27), radius: 3, startAngle: -.pi / 2, endAngle: .pi, clockwise: false)
        ctx.strokePath()
        ctx.setFillColor(gold); ctx.fillEllipse(in: CGRect(x: 101, y: 39, width: 4, height: 4))

        // --- runner
        ctx.setStrokeColor(hex(0xb8892a)); ctx.setLineWidth(1.6)
        for x: CGFloat in [22, 74] { ctx.move(to: CGPoint(x: x, y: 16)); ctx.addLine(to: CGPoint(x: x - 2, y: 6)) }
        ctx.strokePath()
        let runner = CGMutablePath()
        runner.move(to: CGPoint(x: 2, y: 8))
        runner.addCurve(to: CGPoint(x: 100, y: 5), control1: CGPoint(x: 30, y: 4), control2: CGPoint(x: 80, y: 4))
        runner.addCurve(to: CGPoint(x: 116, y: 18), control1: CGPoint(x: 112, y: 5), control2: CGPoint(x: 120, y: 12))
        runner.addCurve(to: CGPoint(x: 109, y: 16), control1: CGPoint(x: 114, y: 22), control2: CGPoint(x: 108, y: 20))
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 1.5, color: rgb(0, 0, 0, 0.4))
        ctx.setStrokeColor(gold); ctx.setLineWidth(2.8); ctx.addPath(runner); ctx.strokePath(); ctx.restoreGState()
        ctx.setStrokeColor(rgb(1, 0.95, 0.75, 0.8)); ctx.setLineWidth(0.8); ctx.addPath(runner); ctx.strokePath()
    }

    static let reindeerSize = CGSize(width: 66, height: 56)

    /// Two gallop frames. Faces right.
    static let reindeerFrames: [SKTexture] = [0, 1].map { frame in
        make(reindeerSize.width, reindeerSize.height) { ctx in
            let fur = hex(0x9a6234), dark = hex(0x5e3a1c), belly = hex(0xd6aa78), antler = hex(0x6b4a2a)
            ctx.setLineCap(.round)
            // legs (far side darker)
            let legs: [(CGPoint, CGPoint, CGPoint)] = frame == 0
                ? [(CGPoint(x: 18, y: 20), CGPoint(x: 6, y: 12), CGPoint(x: 2, y: 6)),   // back leg stretched back
                   (CGPoint(x: 44, y: 20), CGPoint(x: 54, y: 12), CGPoint(x: 60, y: 8)),  // front leg stretched forward
                   (CGPoint(x: 21, y: 20), CGPoint(x: 12, y: 12), CGPoint(x: 9, y: 5)),
                   (CGPoint(x: 41, y: 20), CGPoint(x: 50, y: 11), CGPoint(x: 55, y: 5))]
                : [(CGPoint(x: 18, y: 20), CGPoint(x: 22, y: 10), CGPoint(x: 16, y: 5)),  // tucked under
                   (CGPoint(x: 44, y: 20), CGPoint(x: 38, y: 11), CGPoint(x: 44, y: 6)),
                   (CGPoint(x: 21, y: 20), CGPoint(x: 26, y: 11), CGPoint(x: 21, y: 4)),
                   (CGPoint(x: 41, y: 20), CGPoint(x: 34, y: 12), CGPoint(x: 39, y: 5))]
            for (i, l) in legs.enumerated() {
                ctx.setStrokeColor(i < 2 ? mix(fur, rgb(0, 0, 0), 0.35) : fur); ctx.setLineWidth(3.2)
                ctx.move(to: l.0); ctx.addQuadCurve(to: l.2, control: l.1); ctx.strokePath()
                ctx.setFillColor(hex(0x2a1a0e)); ctx.fillEllipse(in: CGRect(x: l.2.x - 2, y: l.2.y - 1.8, width: 4, height: 3))
            }
            // tail
            ctx.setFillColor(rgb(1, 1, 1)); ctx.fillEllipse(in: CGRect(x: 6, y: 25, width: 7, height: 6))
            // body
            let body = CGPath(ellipseIn: CGRect(x: 9, y: 16, width: 42, height: 18), transform: nil)
            ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 2.5, color: rgb(0, 0, 0, 0.35))
            ctx.setFillColor(fur); ctx.addPath(body); ctx.fillPath(); ctx.restoreGState()
            fill(ctx, body) { ctx in
                linear(ctx, CGPoint(x: 0, y: 34), CGPoint(x: 0, y: 16), [mix(fur, rgb(1, 1, 1), 0.2), fur, dark], [0, 0.5, 1])
                ctx.setFillColor(belly); ctx.fillEllipse(in: CGRect(x: 16, y: 12, width: 30, height: 9))
            }
            // neck & head
            let neck = CGMutablePath()
            neck.move(to: CGPoint(x: 40, y: 28)); neck.addCurve(to: CGPoint(x: 52, y: 44), control1: CGPoint(x: 44, y: 34), control2: CGPoint(x: 46, y: 42))
            neck.addLine(to: CGPoint(x: 58, y: 40)); neck.addCurve(to: CGPoint(x: 49, y: 22), control1: CGPoint(x: 54, y: 34), control2: CGPoint(x: 54, y: 26))
            neck.closeSubpath()
            ctx.setFillColor(fur); ctx.addPath(neck); ctx.fillPath()
            var headT = CGAffineTransform(translationX: 56, y: 43).rotated(by: -0.35).translatedBy(x: -56, y: -43)
            let head = CGPath(ellipseIn: CGRect(x: 49, y: 38, width: 15, height: 10), transform: &headT)
            fill(ctx, head) { ctx in linear(ctx, CGPoint(x: 0, y: 48), CGPoint(x: 0, y: 36), [mix(fur, rgb(1, 1, 1), 0.2), fur]) }
            ctx.setFillColor(dark); ctx.fillEllipse(in: CGRect(x: 61.5, y: 37.5, width: 3.6, height: 3.2)) // nose
            ctx.setFillColor(rgb(0.08, 0.05, 0.03)); ctx.fillEllipse(in: CGRect(x: 55.5, y: 44, width: 2.2, height: 2.2)) // eye
            ctx.setFillColor(rgb(1, 1, 1, 0.9)); ctx.fillEllipse(in: CGRect(x: 56.4, y: 45.2, width: 0.8, height: 0.8))
            // ear
            ctx.setFillColor(dark); ctx.fillEllipse(in: CGRect(x: 47, y: 45, width: 7, height: 3.5))
            // antlers
            ctx.setStrokeColor(antler); ctx.setLineWidth(1.8)
            ctx.move(to: CGPoint(x: 52, y: 47)); ctx.addQuadCurve(to: CGPoint(x: 44, y: 55), control: CGPoint(x: 46, y: 50))
            ctx.move(to: CGPoint(x: 48, y: 51)); ctx.addLine(to: CGPoint(x: 50, y: 55.5))
            ctx.move(to: CGPoint(x: 46, y: 53)); ctx.addLine(to: CGPoint(x: 41, y: 54))
            ctx.move(to: CGPoint(x: 54, y: 47)); ctx.addQuadCurve(to: CGPoint(x: 52, y: 55.5), control: CGPoint(x: 51, y: 51))
            ctx.strokePath()
            // harness strap with a gold bell
            ctx.setStrokeColor(hex(0xb3121f)); ctx.setLineWidth(2.6)
            ctx.move(to: CGPoint(x: 42, y: 33)); ctx.addQuadCurve(to: CGPoint(x: 47, y: 21), control: CGPoint(x: 47, y: 28)); ctx.strokePath()
            ctx.setFillColor(hex(0xf2c14e)); ctx.fillEllipse(in: CGRect(x: 46, y: 23, width: 4.2, height: 4.2))
            ctx.setStrokeColor(hex(0xb3121f)); ctx.setLineWidth(2.2)
            ctx.move(to: CGPoint(x: 14, y: 30)); ctx.addLine(to: CGPoint(x: 44, y: 31)); ctx.strokePath()
        }
    }


    // MARK: - Snowplow

    static let plowSize = CGSize(width: 78, height: 46)
    /// Where the beacon sits and where snow leaves the blade, in plow texture points.
    static let plowBeacon = CGPoint(x: 26, y: 43)
    static let plowBladeTip = CGPoint(x: 72, y: 10)
    static let plowExhaust = CGPoint(x: 44, y: 38)

    /// A cheerful little snowplow with an elf at the wheel. Faces right; the blade is at the front.
    static let snowplow: SKTexture = make(plowSize.width, plowSize.height) { ctx in
        let body = hex(0xf5a524), bodyDark = hex(0xc9760e), steel = hex(0x9aa6b4)
        // caterpillar track
        let track = CGPath(roundedRect: CGRect(x: 5, y: 1, width: 50, height: 11), cornerWidth: 5.5, cornerHeight: 5.5, transform: nil)
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: rgb(0, 0, 0, 0.45))
        ctx.setFillColor(hex(0x2b2f36)); ctx.addPath(track); ctx.fillPath(); ctx.restoreGState()
        ctx.setStrokeColor(hex(0x4a515c)); ctx.setLineWidth(0.8)
        for x in stride(from: CGFloat(9), to: 53, by: 4) { ctx.move(to: CGPoint(x: x, y: 1.5)); ctx.addLine(to: CGPoint(x: x, y: 3)); ctx.move(to: CGPoint(x: x, y: 10)); ctx.addLine(to: CGPoint(x: x, y: 11.5)) }
        ctx.strokePath()
        for x: CGFloat in [12, 24, 36, 48] {
            ctx.setFillColor(hex(0x6b7380)); ctx.fillEllipse(in: CGRect(x: x - 3.6, y: 2.9, width: 7.2, height: 7.2))
            ctx.setFillColor(hex(0xc4ccd6)); ctx.fillEllipse(in: CGRect(x: x - 1.5, y: 5, width: 3, height: 3))
        }
        // chassis
        let chassis = CGPath(roundedRect: CGRect(x: 6, y: 11, width: 46, height: 14), cornerWidth: 3.5, cornerHeight: 3.5, transform: nil)
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: rgb(0, 0, 0, 0.35))
        ctx.setFillColor(body); ctx.addPath(chassis); ctx.fillPath(); ctx.restoreGState()
        fill(ctx, chassis) { ctx in linear(ctx, CGPoint(x: 0, y: 25), CGPoint(x: 0, y: 11), [hex(0xffc95a), body, bodyDark], [0, 0.45, 1]) }
        // hazard stripes along the chassis
        ctx.saveGState(); ctx.addPath(chassis); ctx.clip()
        ctx.setFillColor(hex(0x2b2f36, 0.85))
        for x in stride(from: CGFloat(2), to: 56, by: 7) {
            ctx.move(to: CGPoint(x: x, y: 11)); ctx.addLine(to: CGPoint(x: x + 3.5, y: 11)); ctx.addLine(to: CGPoint(x: x + 6, y: 15)); ctx.addLine(to: CGPoint(x: x + 2.5, y: 15)); ctx.closePath()
        }
        ctx.fillPath(); ctx.restoreGState()
        // cab
        let cab = CGMutablePath()
        cab.move(to: CGPoint(x: 10, y: 24)); cab.addLine(to: CGPoint(x: 11, y: 38))
        cab.addQuadCurve(to: CGPoint(x: 14, y: 40), control: CGPoint(x: 11, y: 40))
        cab.addLine(to: CGPoint(x: 34, y: 40)); cab.addQuadCurve(to: CGPoint(x: 37, y: 37), control: CGPoint(x: 37, y: 40))
        cab.addLine(to: CGPoint(x: 39, y: 24)); cab.closeSubpath()
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: rgb(0, 0, 0, 0.3))
        ctx.setFillColor(body); ctx.addPath(cab); ctx.fillPath(); ctx.restoreGState()
        fill(ctx, cab) { ctx in linear(ctx, CGPoint(x: 10, y: 0), CGPoint(x: 39, y: 0), [hex(0xffd06a), body, bodyDark], [0, 0.5, 1]) }
        // window with an elf driver
        let glass = CGPath(roundedRect: CGRect(x: 15, y: 27, width: 19, height: 10), cornerWidth: 2, cornerHeight: 2, transform: nil)
        fill(ctx, glass) { ctx in
            linear(ctx, CGPoint(x: 0, y: 37), CGPoint(x: 0, y: 27), [hex(0xcdeaff), hex(0x7fb4de), hex(0x4f86b8)])
            ctx.setFillColor(hex(0xf6c9a8)); ctx.fillEllipse(in: CGRect(x: 22, y: 27.5, width: 6.5, height: 6.5))       // face
            ctx.setFillColor(hex(0x2a8a4a))                                                                              // pointy hat
            ctx.move(to: CGPoint(x: 21.5, y: 32.5)); ctx.addLine(to: CGPoint(x: 29, y: 32.5)); ctx.addLine(to: CGPoint(x: 31.5, y: 37.5)); ctx.closePath(); ctx.fillPath()
            ctx.setFillColor(rgb(1, 1, 1)); ctx.fill(CGRect(x: 21.5, y: 31.6, width: 7.5, height: 1.4))
            ctx.setFillColor(hex(0x2b1a12)); ctx.fillEllipse(in: CGRect(x: 26.3, y: 29.6, width: 1.2, height: 1.2))
            ctx.setFillColor(rgb(1, 1, 1, 0.45))                                                                         // glare
            ctx.move(to: CGPoint(x: 16, y: 36)); ctx.addLine(to: CGPoint(x: 19, y: 36)); ctx.addLine(to: CGPoint(x: 16.5, y: 28)); ctx.closePath(); ctx.fillPath()
        }
        // snow on the cab roof
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -0.6), blur: 1.2, color: rgb(0.2, 0.3, 0.5, 0.45))
        ctx.setFillColor(rgb(1, 1, 1))
        ctx.addPath(CGPath(roundedRect: CGRect(x: 11.5, y: 39, width: 25, height: 3.2), cornerWidth: 1.6, cornerHeight: 1.6, transform: nil)); ctx.fillPath()
        ctx.restoreGState()
        // beacon base
        ctx.setFillColor(hex(0x3a3f47)); ctx.fill(CGRect(x: 23, y: 41, width: 6, height: 1.6))
        ctx.setFillColor(hex(0xffb020)); ctx.fillEllipse(in: CGRect(x: 23.4, y: 41.5, width: 5.2, height: 4.2))
        // exhaust pipe
        ctx.setFillColor(hex(0x50565f)); ctx.fill(CGRect(x: 42.5, y: 24, width: 3, height: 13))
        ctx.setFillColor(hex(0x2b2f36)); ctx.fill(CGRect(x: 42, y: 36, width: 4, height: 2))
        // headlight
        ctx.setFillColor(hex(0xfff3b0)); ctx.fillEllipse(in: CGRect(x: 47.5, y: 18, width: 4.5, height: 4.5))
        // blade arm
        ctx.setStrokeColor(hex(0x4a515c)); ctx.setLineWidth(3); ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 50, y: 15)); ctx.addLine(to: CGPoint(x: 62, y: 12)); ctx.strokePath()
        // curved blade
        let blade = CGMutablePath()
        blade.move(to: CGPoint(x: 60, y: 0.5)); blade.addLine(to: CGPoint(x: 76, y: 0.5))
        blade.addQuadCurve(to: CGPoint(x: 74, y: 24), control: CGPoint(x: 70, y: 10))
        blade.addLine(to: CGPoint(x: 66, y: 24))
        blade.addQuadCurve(to: CGPoint(x: 60, y: 0.5), control: CGPoint(x: 62, y: 10))
        blade.closeSubpath()
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: rgb(0, 0, 0, 0.4))
        ctx.setFillColor(steel); ctx.addPath(blade); ctx.fillPath(); ctx.restoreGState()
        fill(ctx, blade) { ctx in linear(ctx, CGPoint(x: 60, y: 0), CGPoint(x: 76, y: 0), [hex(0x6b7684), hex(0xdfe6ee), hex(0x8e9aa8)], [0, 0.55, 1]) }
        ctx.setFillColor(hex(0xe8384a)); ctx.fill(CGRect(x: 65.5, y: 22, width: 9, height: 2.2))   // red top edge
        ctx.setFillColor(rgb(1, 1, 1)); ctx.fillEllipse(in: CGRect(x: 66, y: 22.5, width: 8, height: 3)) // snow on blade
    }

    // MARK: - Snow drift

    /// An uneven, softly shaded strip of snow `width` points long.
    static func snowDrift(width: CGFloat, height: CGFloat, seed: UInt64) -> SKTexture {
        make(width, height + 6) { ctx in
            var rng = SeededRandom(seed: seed)
            let base: CGFloat = 4
            let p = CGMutablePath()
            p.move(to: CGPoint(x: 0, y: base))
            // left end tapers in
            var x: CGFloat = 0
            var pts: [CGPoint] = [CGPoint(x: 0, y: base + 1)]
            while x < width {
                x = min(width, x + CGFloat.random(in: 22...46, using: &rng))
                let edge = min(1, min(x, width - x) / 28)
                let y = base + (height * 0.72 + CGFloat.random(in: 0...(height * 0.28), using: &rng)) * edge
                pts.append(CGPoint(x: x, y: max(base + 1, y)))
            }
            p.addLine(to: pts[0])
            for i in 1..<pts.count {
                let a = pts[i - 1], b = pts[i]
                p.addCurve(to: b, control1: CGPoint(x: a.x + (b.x - a.x) * 0.45, y: a.y + 1.5), control2: CGPoint(x: a.x + (b.x - a.x) * 0.55, y: b.y + 1.5))
            }
            p.addLine(to: CGPoint(x: width, y: base)); p.closeSubpath()
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 3, color: rgb(0.1, 0.18, 0.35, 0.4))
            ctx.setFillColor(rgb(0.96, 0.98, 1)); ctx.addPath(p); ctx.fillPath()
            ctx.restoreGState()
            fill(ctx, p) { ctx in
                linear(ctx, CGPoint(x: 0, y: base + height), CGPoint(x: 0, y: base),
                       [rgb(1, 1, 1), rgb(0.95, 0.97, 1), rgb(0.78, 0.86, 0.97)], [0, 0.55, 1])
                // glints
                for _ in 0..<Int(width / 9) {
                    let gx = CGFloat.random(in: 0...width, using: &rng)
                    let gy = CGFloat.random(in: base...(base + height), using: &rng)
                    ctx.setFillColor(rgb(1, 1, 1, 0.9))
                    ctx.fillEllipse(in: CGRect(x: gx, y: gy, width: 0.9, height: 0.9))
                    ctx.setFillColor(rgb(0.7, 0.85, 1, 0.5))
                    ctx.fillEllipse(in: CGRect(x: gx + 3, y: gy - 1.5, width: 0.7, height: 0.7))
                }
            }
        }
    }

    /// A rounded mound of snow for the tree to stand on.
    static let snowMound: SKTexture = make(220, 30) { ctx in
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 2, y: 4))
        p.addCurve(to: CGPoint(x: 80, y: 18), control1: CGPoint(x: 20, y: 14), control2: CGPoint(x: 50, y: 19))
        p.addCurve(to: CGPoint(x: 150, y: 20), control1: CGPoint(x: 105, y: 17), control2: CGPoint(x: 125, y: 23))
        p.addCurve(to: CGPoint(x: 218, y: 4), control1: CGPoint(x: 180, y: 17), control2: CGPoint(x: 205, y: 12))
        p.closeSubpath()
        ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 3, color: rgb(0.1, 0.18, 0.35, 0.45))
        ctx.setFillColor(rgb(1, 1, 1)); ctx.addPath(p); ctx.fillPath(); ctx.restoreGState()
        fill(ctx, p) { ctx in linear(ctx, CGPoint(x: 0, y: 22), CGPoint(x: 0, y: 3), [rgb(1, 1, 1), rgb(0.93, 0.96, 1), rgb(0.76, 0.85, 0.97)], [0, 0.5, 1]) }
    }

    // MARK: - Speech bubble

    static let bubbleSize = CGSize(width: 132, height: 60)
    static func bubble(width w: CGFloat, stroke: CGColor) -> SKTexture {
        make(w, bubbleSize.height) { ctx in
            let p = CGMutablePath()
            p.addRoundedRect(in: CGRect(x: 4, y: 16, width: w - 8, height: 40), cornerWidth: 18, cornerHeight: 18)
            p.move(to: CGPoint(x: 28, y: 18)); p.addQuadCurve(to: CGPoint(x: 14, y: 3), control: CGPoint(x: 26, y: 8))
            p.addQuadCurve(to: CGPoint(x: 46, y: 18), control: CGPoint(x: 32, y: 10)); p.closeSubpath()
            ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 4, color: rgb(0, 0, 0, 0.35))
            ctx.setFillColor(rgb(1, 1, 1)); ctx.addPath(p); ctx.fillPath(); ctx.restoreGState()
            ctx.setStrokeColor(stroke.copy(alpha: 0.85)!); ctx.setLineWidth(1.6); ctx.addPath(p); ctx.strokePath()
        }
    }
}

/// Small deterministic RNG so baked textures look identical every launch.
struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
