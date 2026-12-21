import AppKit
import SpriteKit

/// Drawing helpers plus the small art shared by the themes: particles and dropped items.
/// Everything is Core Graphics, y up, in points (Tex renders at 3×).
enum Art {
    static func c(_ v: UInt32, _ a: CGFloat = 1) -> CGColor { Tex.hex(v, a) }
    static func ns(_ v: UInt32) -> NSColor { NSColor(cgColor: Tex.hex(v))! }
    static let white = Tex.rgb(1, 1, 1)
    static let black = Tex.rgb(0, 0, 0)
    static func light(_ c: CGColor, _ t: CGFloat) -> CGColor { Tex.mix(c, white, t) }
    static func dark(_ c: CGColor, _ t: CGFloat) -> CGColor { Tex.mix(c, black, t) }

    private static var cache: [String: SKTexture] = [:]
    /// A texture drawn once and cached under `key`.
    static func tex(_ key: String, _ w: CGFloat, _ h: CGFloat, _ draw: (CGContext) -> Void) -> SKTexture {
        if let t = cache[key] { return t }
        let t = Tex.make(w, h, draw)
        cache[key] = t
        return t
    }

    // MARK: Fills

    static func shadow(_ ctx: CGContext, blur: CGFloat = 2, dy: CGFloat = -1, alpha: CGFloat = 0.35, _ body: () -> Void) {
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: dy), blur: blur, color: Tex.rgb(0, 0, 0, alpha))
        body()
        ctx.restoreGState()
    }

    static func solid(_ ctx: CGContext, _ path: CGPath, _ color: CGColor) {
        ctx.setFillColor(color); ctx.addPath(path); ctx.fillPath()
    }

    /// Vertical gradient, top to bottom.
    static func vfill(_ ctx: CGContext, _ path: CGPath, _ top: CGColor, _ bottom: CGColor) {
        let b = path.boundingBox
        Tex.fill(ctx, path) { ctx in Tex.linear(ctx, CGPoint(x: 0, y: b.maxY), CGPoint(x: 0, y: b.minY), [top, bottom]) }
    }

    /// Horizontal gradient: light left, base, dark right (a cylinder).
    static func cylinder(_ ctx: CGContext, _ path: CGPath, _ color: CGColor) {
        let b = path.boundingBox
        Tex.fill(ctx, path) { ctx in
            Tex.linear(ctx, CGPoint(x: b.minX, y: 0), CGPoint(x: b.maxX, y: 0),
                       [light(color, 0.25), light(color, 0.45), color, dark(color, 0.35)], [0, 0.25, 0.6, 1])
        }
    }

    /// Rounded "3D" shading with a highlight at the upper left.
    static func ball(_ ctx: CGContext, _ path: CGPath, _ color: CGColor, shine: CGFloat = 0.5) {
        let b = path.boundingBox
        Tex.fill(ctx, path) { ctx in
            let hi = CGPoint(x: b.minX + b.width * 0.35, y: b.maxY - b.height * 0.3)
            Tex.radial(ctx, hi, max(b.width, b.height) * 0.95, [light(color, shine), color, dark(color, 0.38)], [0, 0.42, 1])
        }
    }

    static func stroke(_ ctx: CGContext, _ path: CGPath, _ color: CGColor, _ width: CGFloat, round: Bool = true) {
        ctx.setStrokeColor(color); ctx.setLineWidth(width)
        if round { ctx.setLineCap(.round); ctx.setLineJoin(.round) }
        ctx.addPath(path); ctx.strokePath()
    }

    static func glow(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ color: CGColor, _ alpha: CGFloat = 0.6) {
        Tex.radial(ctx, c, r, [Tex.mix(color, white, 0.2).copy(alpha: alpha)!, color.copy(alpha: alpha * 0.4)!, color.copy(alpha: 0)!], [0, 0.4, 1])
    }

    static func text(_ ctx: CGContext, _ s: String, at p: CGPoint, size: CGFloat, color: NSColor, weight: NSFont.Weight = .heavy) {
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        let font = NSFont.systemFont(ofSize: size, weight: weight)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let str = NSAttributedString(string: s, attributes: attrs)
        let sz = str.size()
        str.draw(at: CGPoint(x: p.x - sz.width / 2, y: p.y - sz.height / 2))
        NSGraphicsContext.restoreGraphicsState()
    }

    // MARK: Paths

    static func heart(_ c: CGPoint, _ w: CGFloat) -> CGPath {
        let h = w * 0.92, p = CGMutablePath()
        let top = c.y + h * 0.18
        p.move(to: CGPoint(x: c.x, y: c.y - h * 0.5))
        p.addCurve(to: CGPoint(x: c.x - w / 2, y: top),
                   control1: CGPoint(x: c.x - w * 0.14, y: c.y - h * 0.32), control2: CGPoint(x: c.x - w / 2, y: c.y - h * 0.1))
        p.addArc(center: CGPoint(x: c.x - w / 4, y: top), radius: w / 4, startAngle: .pi, endAngle: 0, clockwise: true)
        p.addArc(center: CGPoint(x: c.x + w / 4, y: top), radius: w / 4, startAngle: .pi, endAngle: 0, clockwise: true)
        p.addCurve(to: CGPoint(x: c.x, y: c.y - h * 0.5),
                   control1: CGPoint(x: c.x + w / 2, y: c.y - h * 0.1), control2: CGPoint(x: c.x + w * 0.14, y: c.y - h * 0.32))
        p.closeSubpath()
        return p
    }

    static func star(_ c: CGPoint, _ r: CGFloat, points: Int = 5, inner: CGFloat = 0.45, rotation: CGFloat = .pi / 2) -> CGPath {
        let p = CGMutablePath()
        for i in 0..<(points * 2) {
            let a = rotation + CGFloat(i) * .pi / CGFloat(points)
            let rr = i % 2 == 0 ? r : r * inner
            let q = CGPoint(x: c.x + cos(a) * rr, y: c.y + sin(a) * rr)
            i == 0 ? p.move(to: q) : p.addLine(to: q)
        }
        p.closeSubpath()
        return p
    }

    static func egg(_ r: CGRect) -> CGPath {
        let p = CGMutablePath(), cx = r.midX, w = r.width, h = r.height
        p.move(to: CGPoint(x: cx, y: r.maxY))
        p.addCurve(to: CGPoint(x: r.maxX, y: r.minY + h * 0.38),
                   control1: CGPoint(x: cx + w * 0.36, y: r.maxY), control2: CGPoint(x: r.maxX, y: r.minY + h * 0.7))
        p.addCurve(to: CGPoint(x: cx, y: r.minY),
                   control1: CGPoint(x: r.maxX, y: r.minY + h * 0.1), control2: CGPoint(x: cx + w * 0.3, y: r.minY))
        p.addCurve(to: CGPoint(x: r.minX, y: r.minY + h * 0.38),
                   control1: CGPoint(x: cx - w * 0.3, y: r.minY), control2: CGPoint(x: r.minX, y: r.minY + h * 0.1))
        p.addCurve(to: CGPoint(x: cx, y: r.maxY),
                   control1: CGPoint(x: r.minX, y: r.minY + h * 0.7), control2: CGPoint(x: cx - w * 0.36, y: r.maxY))
        p.closeSubpath()
        return p
    }

    /// A pointed leaf from the origin along +x.
    static func leafShape(_ len: CGFloat, _ wid: CGFloat) -> CGPath {
        let p = CGMutablePath()
        p.move(to: .zero)
        p.addQuadCurve(to: CGPoint(x: len, y: 0), control: CGPoint(x: len * 0.42, y: wid))
        p.addQuadCurve(to: .zero, control: CGPoint(x: len * 0.42, y: -wid))
        return p
    }

    /// A maple leaf pointing up, radius `r`.
    static func maple(_ c: CGPoint, _ r: CGFloat) -> CGPath {
        let p = CGMutablePath()
        var pts: [CGPoint] = []
        // five lobes at 90°, 30°, 150°, -20°, 200°; valleys between; stem at the bottom
        let order: [CGFloat] = [-22, 28, 90, 152, 202]
        for (i, a) in order.enumerated() {
            let rad = a * .pi / 180
            let len: CGFloat = a == 90 ? 1 : (a == 28 || a == 152 ? 0.9 : 0.62)
            let side1 = rad - 0.22, side2 = rad + 0.22
            if i == 0 { pts.append(CGPoint(x: c.x + 0.12 * r, y: c.y - 0.2 * r)) }
            pts.append(CGPoint(x: c.x + cos(side1) * r * len * 0.66, y: c.y + sin(side1) * r * len * 0.66))
            pts.append(CGPoint(x: c.x + cos(rad) * r * len, y: c.y + sin(rad) * r * len))
            pts.append(CGPoint(x: c.x + cos(side2) * r * len * 0.66, y: c.y + sin(side2) * r * len * 0.66))
            if i < order.count - 1 {
                let mid = (a + order[i + 1]) / 2 * .pi / 180
                pts.append(CGPoint(x: c.x + cos(mid) * r * 0.36, y: c.y + sin(mid) * r * 0.36))
            }
        }
        pts.append(CGPoint(x: c.x - 0.12 * r, y: c.y - 0.2 * r))
        p.addLines(between: pts)
        p.closeSubpath()
        return p
    }

    static func bat(_ c: CGPoint, _ w: CGFloat, wingsUp: Bool) -> CGPath {
        let p = CGMutablePath()
        let tipY = c.y + (wingsUp ? w * 0.3 : -w * 0.02)
        let s: CGFloat = w / 2
        p.move(to: CGPoint(x: c.x - s * 0.12, y: c.y + s * 0.1))
        p.addQuadCurve(to: CGPoint(x: c.x - s, y: tipY), control: CGPoint(x: c.x - s * 0.5, y: tipY + s * 0.15))
        // scalloped trailing edge
        let n = 3
        var x = c.x - s
        for i in 0..<n {
            let nx = c.x - s + (s * 0.88) * CGFloat(i + 1) / CGFloat(n)
            let y = i == n - 1 ? c.y - s * 0.1 : tipY - s * 0.18 * CGFloat(i + 1) / CGFloat(n) - s * 0.08
            p.addQuadCurve(to: CGPoint(x: nx, y: y), control: CGPoint(x: (x + nx) / 2, y: y + s * 0.14))
            x = nx
        }
        p.addLine(to: CGPoint(x: c.x, y: c.y - s * 0.22))
        x = c.x + s * 0.12
        p.addLine(to: CGPoint(x: x, y: c.y - s * 0.1))
        for i in 0..<n {
            let nx = c.x + s * 0.12 + (s * 0.88) * CGFloat(i + 1) / CGFloat(n)
            let y = i == n - 1 ? tipY : tipY - s * 0.18 * CGFloat(n - 1 - i) / CGFloat(n) - s * 0.08
            p.addQuadCurve(to: CGPoint(x: nx, y: y), control: CGPoint(x: (x + nx) / 2, y: y + s * 0.14))
            x = nx
        }
        p.addQuadCurve(to: CGPoint(x: c.x + s * 0.12, y: c.y + s * 0.1), control: CGPoint(x: c.x + s * 0.5, y: tipY + s * 0.15))
        // ears
        p.addLine(to: CGPoint(x: c.x + s * 0.1, y: c.y + s * 0.3))
        p.addLine(to: CGPoint(x: c.x + s * 0.02, y: c.y + s * 0.16))
        p.addLine(to: CGPoint(x: c.x - s * 0.02, y: c.y + s * 0.16))
        p.addLine(to: CGPoint(x: c.x - s * 0.1, y: c.y + s * 0.3))
        p.closeSubpath()
        return p
    }

    static func cloud(_ r: CGRect) -> CGPath {
        let p = CGMutablePath()
        let h = r.height
        p.addRoundedRect(in: CGRect(x: r.minX, y: r.minY, width: r.width, height: h * 0.5), cornerWidth: h * 0.25, cornerHeight: h * 0.25)
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.1, y: r.minY + h * 0.1, width: r.width * 0.38, height: h * 0.7))
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.32, y: r.minY + h * 0.2, width: r.width * 0.42, height: h * 0.8))
        p.addEllipse(in: CGRect(x: r.minX + r.width * 0.58, y: r.minY + h * 0.08, width: r.width * 0.34, height: h * 0.6))
        return p
    }

    // MARK: Composite drawings used in several places

    static func drawHeart(_ ctx: CGContext, _ c: CGPoint, _ w: CGFloat, _ color: CGColor) {
        let p = heart(c, w)
        shadow(ctx, blur: w * 0.08, dy: -w * 0.03, alpha: 0.3) { solid(ctx, p, color) }
        ball(ctx, p, color, shine: 0.55)
    }

    static func drawCoin(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ color: CGColor = c(0xf2c230), mark: Bool = true) {
        let p = CGPath(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r), transform: nil)
        shadow(ctx, blur: r * 0.25, alpha: 0.35) { solid(ctx, p, color) }
        ball(ctx, p, color, shine: 0.6)
        stroke(ctx, CGPath(ellipseIn: CGRect(x: c.x - r * 0.72, y: c.y - r * 0.72, width: r * 1.44, height: r * 1.44), transform: nil),
               dark(color, 0.25).copy(alpha: 0.7)!, max(0.5, r * 0.1))
        if mark { solid(ctx, star(c, r * 0.4, points: 5, inner: 0.5), light(color, 0.35)) }
    }

    static func drawFlower(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, petals: Int = 5, _ color: CGColor, center: CGColor = c(0xf7c948), rotation: CGFloat = 0) {
        for i in 0..<petals {
            let a = rotation + CGFloat(i) * 2 * .pi / CGFloat(petals)
            ctx.saveGState()
            ctx.translateBy(x: c.x, y: c.y); ctx.rotate(by: a)
            let petal = CGPath(ellipseIn: CGRect(x: r * 0.1, y: -r * 0.36, width: r * 0.95, height: r * 0.72), transform: nil)
            Tex.fill(ctx, petal) { ctx in
                Tex.linear(ctx, CGPoint(x: 0, y: 0), CGPoint(x: r, y: 0), [dark(color, 0.12), light(color, 0.25)])
            }
            ctx.restoreGState()
        }
        let cp = CGPath(ellipseIn: CGRect(x: c.x - r * 0.3, y: c.y - r * 0.3, width: r * 0.6, height: r * 0.6), transform: nil)
        ball(ctx, cp, center)
    }

    /// A marigold-style pom-pom flower.
    static func drawMarigold(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ color: CGColor = c(0xf59a16)) {
        var rng = SeededRandom(seed: UInt64(abs(c.x * 97 + c.y * 13)))
        let base = CGPath(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r), transform: nil)
        shadow(ctx, blur: r * 0.2, alpha: 0.25) { solid(ctx, base, dark(color, 0.08)) }
        for ring in stride(from: 1.0, through: 0.25, by: -0.25) {
            let rr = r * CGFloat(ring)
            let n = Int(10 * ring) + 4
            for i in 0..<n {
                let a = CGFloat(i) / CGFloat(n) * 2 * .pi + CGFloat.random(in: 0...0.4, using: &rng)
                let q = CGPoint(x: c.x + cos(a) * rr * 0.62, y: c.y + sin(a) * rr * 0.62)
                let pr = r * 0.34
                let col = Tex.mix(color, light(color, 0.35), CGFloat(1 - ring) + 0.1)
                let petal = CGPath(ellipseIn: CGRect(x: q.x - pr, y: q.y - pr, width: 2 * pr, height: 2 * pr), transform: nil)
                solid(ctx, petal, col)
                ctx.saveGState(); ctx.addPath(petal); ctx.setStrokeColor(dark(color, 0.18)); ctx.setLineWidth(max(0.5, r * 0.05)); ctx.strokePath(); ctx.restoreGState()
            }
        }
    }

    static func drawEgg(_ ctx: CGContext, _ r: CGRect, _ base: CGColor, _ band: CGColor, style: Int) {
        let p = egg(r)
        shadow(ctx, blur: r.width * 0.12, alpha: 0.3) { solid(ctx, p, base) }
        ball(ctx, p, base, shine: 0.5)
        Tex.fill(ctx, p) { ctx in
            let y = r.minY + r.height * 0.45
            switch style % 3 {
            case 0:  // zigzag band
                let z = CGMutablePath()
                let n = 6
                z.move(to: CGPoint(x: r.minX - 2, y: y))
                for i in 0...n {
                    let x = r.minX + r.width * CGFloat(i) / CGFloat(n)
                    z.addLine(to: CGPoint(x: x, y: y + (i % 2 == 0 ? r.height * 0.08 : -r.height * 0.08)))
                }
                stroke(ctx, z, band, r.width * 0.12, round: false)
            case 1:  // stripes
                ctx.setFillColor(band)
                ctx.fill(CGRect(x: r.minX, y: y - r.height * 0.05, width: r.width, height: r.height * 0.1))
                ctx.fill(CGRect(x: r.minX, y: y + r.height * 0.18, width: r.width, height: r.height * 0.06))
                ctx.fill(CGRect(x: r.minX, y: y - r.height * 0.24, width: r.width, height: r.height * 0.06))
            default: // dots
                ctx.setFillColor(band)
                let d = r.width * 0.16
                for (fx, fy) in [(0.3, 0.6), (0.65, 0.55), (0.45, 0.35), (0.25, 0.3), (0.72, 0.28), (0.5, 0.78)] as [(CGFloat, CGFloat)] {
                    ctx.fillEllipse(in: CGRect(x: r.minX + r.width * fx - d / 2, y: r.minY + r.height * fy - d / 2, width: d, height: d))
                }
            }
        }
        Tex.fill(ctx, p) { ctx in
            ctx.setFillColor(Tex.rgb(1, 1, 1, 0.35))
            ctx.fillEllipse(in: CGRect(x: r.minX + r.width * 0.22, y: r.minY + r.height * 0.6, width: r.width * 0.18, height: r.height * 0.22))
        }
    }

    static func drawPumpkin(_ ctx: CGContext, _ r: CGRect, _ color: CGColor = c(0xf07f1a), face: Bool = false, glow: CGColor = c(0xffd25a)) {
        let lobes: [(CGFloat, CGFloat)] = [(0.0, 0.42), (0.58, 0.42), (0.14, 0.5), (0.36, 0.5), (0.25, 0.5)]
        let all = CGMutablePath()
        for (fx, fw) in lobes { all.addEllipse(in: CGRect(x: r.minX + r.width * fx, y: r.minY, width: r.width * fw, height: r.height * 0.9)) }
        shadow(ctx, blur: r.width * 0.06, dy: -1.5, alpha: 0.35) { solid(ctx, all, color) }
        for (fx, fw) in lobes {
            let e = CGPath(ellipseIn: CGRect(x: r.minX + r.width * fx, y: r.minY, width: r.width * fw, height: r.height * 0.9), transform: nil)
            ball(ctx, e, color, shine: 0.35)
            stroke(ctx, e, dark(color, 0.3).copy(alpha: 0.5)!, max(0.5, r.width * 0.012))
        }
        // stem
        let stem = CGMutablePath()
        stem.move(to: CGPoint(x: r.midX - r.width * 0.05, y: r.minY + r.height * 0.84))
        stem.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.08, y: r.maxY), control: CGPoint(x: r.midX - r.width * 0.02, y: r.maxY))
        stem.addLine(to: CGPoint(x: r.midX + r.width * 0.13, y: r.maxY - r.height * 0.04))
        stem.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.06, y: r.minY + r.height * 0.84), control: CGPoint(x: r.midX + r.width * 0.04, y: r.maxY - r.height * 0.06))
        stem.closeSubpath()
        vfill(ctx, stem, c(0x7a8a3a), c(0x3f4a1c))
        guard face else { return }
        let f = CGMutablePath()
        let ey = r.minY + r.height * 0.52, ew = r.width * 0.16
        for side: CGFloat in [-1, 1] {
            let ex = r.midX + side * r.width * 0.17
            f.move(to: CGPoint(x: ex - ew / 2, y: ey)); f.addLine(to: CGPoint(x: ex + ew / 2, y: ey))
            f.addLine(to: CGPoint(x: ex + side * ew * 0.1, y: ey + ew * 0.9)); f.closeSubpath()
        }
        f.move(to: CGPoint(x: r.midX - ew * 0.3, y: ey - r.height * 0.08)); f.addLine(to: CGPoint(x: r.midX + ew * 0.3, y: ey - r.height * 0.08))
        f.addLine(to: CGPoint(x: r.midX, y: ey + r.height * 0.02)); f.closeSubpath()
        // jagged grin
        let my = r.minY + r.height * 0.26, mw = r.width * 0.56
        f.move(to: CGPoint(x: r.midX - mw / 2, y: my + r.height * 0.08))
        let teeth = 5
        for i in 0...teeth {
            let x = r.midX - mw / 2 + mw * CGFloat(i) / CGFloat(teeth)
            f.addLine(to: CGPoint(x: x, y: my + (i % 2 == 0 ? r.height * 0.02 : r.height * 0.07) + sin(CGFloat(i) / CGFloat(teeth) * .pi) * -r.height * 0.06))
        }
        f.addQuadCurve(to: CGPoint(x: r.midX - mw / 2, y: my + r.height * 0.08), control: CGPoint(x: r.midX, y: my - r.height * 0.2))
        f.closeSubpath()
        Tex.fill(ctx, f) { ctx in Tex.radial(ctx, CGPoint(x: r.midX, y: r.minY + r.height * 0.35), r.width * 0.5, [Tex.rgb(1, 0.97, 0.75), glow, dark(glow, 0.3)], [0, 0.5, 1]) }
    }

    static func drawFlame(_ ctx: CGContext, base: CGPoint, w: CGFloat, h: CGFloat) {
        glow(ctx, CGPoint(x: base.x, y: base.y + h * 0.45), h * 1.1, c(0xffb347), 0.45)
        let p = CGMutablePath()
        p.move(to: CGPoint(x: base.x, y: base.y + h))
        p.addCurve(to: CGPoint(x: base.x, y: base.y), control1: CGPoint(x: base.x + w * 0.2, y: base.y + h * 0.6), control2: CGPoint(x: base.x + w * 0.6, y: base.y))
        p.addCurve(to: CGPoint(x: base.x, y: base.y + h), control1: CGPoint(x: base.x - w * 0.6, y: base.y), control2: CGPoint(x: base.x - w * 0.2, y: base.y + h * 0.6))
        Tex.fill(ctx, p) { ctx in
            Tex.radial(ctx, CGPoint(x: base.x, y: base.y + h * 0.25), h * 0.8,
                       [Tex.rgb(1, 1, 0.92), c(0xffe066), c(0xff9a2e), c(0xe8521d)], [0, 0.35, 0.7, 1])
        }
    }

    static func drawCandle(_ ctx: CGContext, _ r: CGRect, _ color: CGColor, flame: Bool = true) {
        let body = CGPath(roundedRect: r, cornerWidth: r.width * 0.2, cornerHeight: r.width * 0.2, transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, body, color) }
        cylinder(ctx, body, color)
        stroke(ctx, CGPath(rect: CGRect(x: r.midX - 0.3, y: r.maxY, width: 0.6, height: r.width * 0.35), transform: nil), c(0x333333), 0.6)
        if flame { drawFlame(ctx, base: CGPoint(x: r.midX, y: r.maxY + r.width * 0.25), w: r.width * 0.75, h: r.width * 1.5) }
    }

    /// A clay oil lamp with a flame.
    static func drawDiya(_ ctx: CGContext, _ c0: CGPoint, _ w: CGFloat, flame: Bool = true) {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: c0.x - w / 2, y: c0.y + w * 0.22))
        p.addQuadCurve(to: CGPoint(x: c0.x + w * 0.42, y: c0.y + w * 0.24), control: CGPoint(x: c0.x, y: c0.y - w * 0.32))
        p.addLine(to: CGPoint(x: c0.x + w * 0.58, y: c0.y + w * 0.36))   // spout
        p.addQuadCurve(to: CGPoint(x: c0.x - w / 2, y: c0.y + w * 0.22), control: CGPoint(x: c0.x, y: c0.y + w * 0.32))
        p.closeSubpath()
        shadow(ctx, blur: 1.5, alpha: 0.35) { solid(ctx, p, c(0xb5542a)) }
        vfill(ctx, p, c(0xd9743a), c(0x8a3415))
        // painted rim
        let rim = CGMutablePath()
        rim.move(to: CGPoint(x: c0.x - w * 0.44, y: c0.y + w * 0.16))
        rim.addQuadCurve(to: CGPoint(x: c0.x + w * 0.4, y: c0.y + w * 0.17), control: CGPoint(x: c0.x, y: c0.y - w * 0.2))
        stroke(ctx, rim, c(0xf5c542), w * 0.06)
        ctx.setFillColor(c(0xf5c542))
        for i in 0..<4 {
            let x = c0.x - w * 0.24 + w * 0.16 * CGFloat(i)
            ctx.fillEllipse(in: CGRect(x: x - w * 0.03, y: c0.y + w * 0.01, width: w * 0.06, height: w * 0.06))
        }
        if flame { drawFlame(ctx, base: CGPoint(x: c0.x + w * 0.5, y: c0.y + w * 0.36), w: w * 0.3, h: w * 0.6) }
    }

    /// A round paper lantern (Lunar New Year / Mid-Autumn).
    static func drawLantern(_ ctx: CGContext, _ c0: CGPoint, _ w: CGFloat, _ color: CGColor = c(0xd91e24), tassel: Bool = true, string: CGFloat = 0) {
        let h = w * 0.82
        if string > 0 { stroke(ctx, CGPath(rect: CGRect(x: c0.x, y: c0.y + h / 2, width: 0.01, height: string), transform: nil), c(0x5a3a1a), 0.6) }
        if tassel {
            let t = CGMutablePath()
            t.move(to: CGPoint(x: c0.x, y: c0.y - h / 2 - w * 0.08))
            t.addLine(to: CGPoint(x: c0.x, y: c0.y - h / 2 - w * 0.42))
            stroke(ctx, t, c(0xf2c230), w * 0.07)
        }
        let body = CGPath(ellipseIn: CGRect(x: c0.x - w / 2, y: c0.y - h / 2, width: w, height: h), transform: nil)
        glow(ctx, c0, w * 0.95, light(color, 0.3), 0.35)
        shadow(ctx, blur: 2, alpha: 0.3) { solid(ctx, body, color) }
        Tex.fill(ctx, body) { ctx in
            Tex.radial(ctx, c0, w * 0.6, [light(color, 0.55), light(color, 0.1), dark(color, 0.35)], [0, 0.5, 1])
            ctx.setStrokeColor(dark(color, 0.35).copy(alpha: 0.55)!); ctx.setLineWidth(max(0.5, w * 0.025))
            for k in [-0.3, 0, 0.3] as [CGFloat] {
                ctx.addEllipse(in: CGRect(x: c0.x - w * (0.5 - abs(k)) * 0.95 + w * k * 0.5, y: c0.y - h / 2, width: w * (0.5 - abs(k) * 0.6), height: h))
            }
            ctx.strokePath()
        }
        let capW = w * 0.46, capH = w * 0.12
        for y in [c0.y + h / 2 - capH * 0.4, c0.y - h / 2 - capH * 0.6] {
            let cap = CGPath(roundedRect: CGRect(x: c0.x - capW / 2, y: y, width: capW, height: capH), cornerWidth: capH * 0.3, cornerHeight: capH * 0.3, transform: nil)
            cylinder(ctx, cap, c(0xe0a526))
        }
    }

    static func drawBranch(_ ctx: CGContext, _ pts: [CGPoint], _ width: CGFloat, _ color: CGColor = c(0x5b3a22)) {
        guard pts.count > 1 else { return }
        let p = CGMutablePath()
        p.move(to: pts[0])
        for i in 1..<pts.count {
            let a = pts[i - 1], b = pts[i]
            p.addQuadCurve(to: b, control: CGPoint(x: (a.x + b.x) / 2 + (b.y - a.y) * 0.12, y: (a.y + b.y) / 2))
        }
        stroke(ctx, p, color, width)
        stroke(ctx, p, light(color, 0.25).copy(alpha: 0.5)!, width * 0.3)
    }

    static func drawPot(_ ctx: CGContext, _ r: CGRect, _ color: CGColor = c(0xc0643a), rim: CGColor? = nil) {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: r.minX, y: r.maxY - r.height * 0.18))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.12, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - r.width * 0.12, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - r.height * 0.18))
        p.closeSubpath()
        shadow(ctx, blur: 2, alpha: 0.35) { solid(ctx, p, color) }
        cylinder(ctx, p, color)
        let rimP = CGPath(roundedRect: CGRect(x: r.minX - r.width * 0.05, y: r.maxY - r.height * 0.24, width: r.width * 1.1, height: r.height * 0.24),
                          cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        cylinder(ctx, rimP, rim ?? light(color, 0.1))
    }

    // MARK: - Particles (white ones are tinted per particle)

    static let confettiPiece = tex("confetti", 10, 16) { ctx in
        let p = CGPath(roundedRect: CGRect(x: 2, y: 2, width: 6, height: 12), cornerWidth: 1, cornerHeight: 1, transform: nil)
        Art.vfill(ctx, p, white, Tex.rgb(0.8, 0.8, 0.8))
    }
    static let streamer = tex("streamer", 24, 24) { ctx in
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 3, y: 4))
        p.addCurve(to: CGPoint(x: 21, y: 20), control1: CGPoint(x: 18, y: 2), control2: CGPoint(x: 6, y: 22))
        stroke(ctx, p, white, 2.4)
    }
    static let tinyHeart = tex("tinyHeart", 16, 16) { ctx in solid(ctx, heart(CGPoint(x: 8, y: 8), 13), white) }
    static let petal = tex("petal", 14, 14) { ctx in
        ctx.translateBy(x: 7, y: 7); ctx.rotate(by: 0.6)
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -6, y: 0))
        p.addQuadCurve(to: CGPoint(x: 6, y: 1.2), control: CGPoint(x: 0, y: 5.5))
        p.addQuadCurve(to: CGPoint(x: 4.2, y: -0.4), control: CGPoint(x: 5.6, y: -0.2))
        p.addQuadCurve(to: CGPoint(x: 6, y: -1.4), control: CGPoint(x: 5.4, y: -0.9))
        p.addQuadCurve(to: CGPoint(x: -6, y: 0), control: CGPoint(x: 0, y: -4.5))
        vfill(ctx, p, white, Tex.rgb(0.85, 0.85, 0.85))
    }
    static let tinyLeaf = tex("tinyLeaf", 16, 16) { ctx in
        ctx.translateBy(x: 2, y: 3); ctx.rotate(by: 0.75)
        vfill(ctx, leafShape(15, 5), white, Tex.rgb(0.78, 0.78, 0.78))
        stroke(ctx, CGPath(rect: CGRect(x: 1, y: 0, width: 11, height: 0.01), transform: nil), Tex.rgb(0.6, 0.6, 0.6, 0.8), 0.6)
    }
    static let tinyShamrock = tex("tinyShamrock", 16, 16) { ctx in
        for a in [CGFloat.pi / 2, CGFloat.pi / 2 + 2.1, CGFloat.pi / 2 - 2.1] {
            solid(ctx, heart(CGPoint(x: 8 + cos(a) * 3.4, y: 8.5 + sin(a) * 3.4), 6.6), white)
        }
        stroke(ctx, CGPath(rect: CGRect(x: 8, y: 2, width: 0.01, height: 5), transform: nil), white, 1.2)
    }
    static let drop = tex("drop", 12, 16) { ctx in
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 6, y: 15))
        p.addCurve(to: CGPoint(x: 6, y: 1), control1: CGPoint(x: 7, y: 11), control2: CGPoint(x: 11.5, y: 1))
        p.addCurve(to: CGPoint(x: 6, y: 15), control1: CGPoint(x: 0.5, y: 1), control2: CGPoint(x: 5, y: 11))
        Tex.fill(ctx, p) { ctx in Tex.radial(ctx, CGPoint(x: 4.5, y: 5), 9, [white, Tex.rgb(0.75, 0.88, 1), Tex.rgb(0.45, 0.68, 0.95)], [0, 0.4, 1]) }
    }
    static let dandelionSeed = tex("seed", 22, 30) { ctx in
        stroke(ctx, CGPath(rect: CGRect(x: 11, y: 4, width: 0.01, height: 14), transform: nil), Tex.rgb(0.95, 0.95, 0.9, 0.9), 0.6)
        ctx.setFillColor(Tex.rgb(0.6, 0.5, 0.35)); ctx.fillEllipse(in: CGRect(x: 10, y: 1, width: 2, height: 4))
        for i in 0..<11 {
            let a = CGFloat.pi * (0.1 + 0.8 * CGFloat(i) / 10)
            let q = CGPoint(x: 11 + cos(a) * 9, y: 18 + sin(a) * 9)
            let p = CGMutablePath(); p.move(to: CGPoint(x: 11, y: 18)); p.addLine(to: q)
            stroke(ctx, p, Tex.rgb(1, 1, 1, 0.85), 0.4)
            ctx.setFillColor(Tex.rgb(1, 1, 1, 0.7)); ctx.fillEllipse(in: CGRect(x: q.x - 1, y: q.y - 1, width: 2, height: 2))
        }
    }
    static let ember = tex("ember", 24, 24) { ctx in
        Tex.radial(ctx, CGPoint(x: 12, y: 12), 12, [white, Tex.rgb(1, 1, 1, 0.55), Tex.rgb(1, 1, 1, 0)], [0, 0.25, 1])
    }
    static let crescentSmall = tex("crescentS", 20, 20) { ctx in drawCrescent(ctx, CGPoint(x: 10, y: 10), 8, c(0xf6d36b)) }

    static func drawCrescent(_ ctx: CGContext, _ c0: CGPoint, _ r: CGFloat, _ color: CGColor) {
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        let disc = CGPath(ellipseIn: CGRect(x: c0.x - r, y: c0.y - r, width: 2 * r, height: 2 * r), transform: nil)
        ball(ctx, disc, color, shine: 0.4)
        ctx.setBlendMode(.clear)
        ctx.fillEllipse(in: CGRect(x: c0.x - r * 0.55, y: c0.y - r * 0.85 + r * 0.25, width: r * 1.8, height: r * 1.8))
        ctx.setBlendMode(.normal)
        ctx.endTransparencyLayer()
    }

    static func heartParticle(_ color: UInt32) -> SKTexture {
        tex("heartP\(color)", 26, 26) { ctx in drawHeart(ctx, CGPoint(x: 13, y: 13), 20, c(color)) }
    }
    static let shamrock = tex("shamrock", 28, 28) { ctx in drawShamrock(ctx, CGPoint(x: 14, y: 15), 22) }
    static func drawShamrock(_ ctx: CGContext, _ c0: CGPoint, _ w: CGFloat) {
        let green = c(0x2fa84f)
        let stem = CGMutablePath(); stem.move(to: c0); stem.addQuadCurve(to: CGPoint(x: c0.x + w * 0.12, y: c0.y - w * 0.5), control: CGPoint(x: c0.x + w * 0.02, y: c0.y - w * 0.3))
        stroke(ctx, stem, dark(green, 0.2), w * 0.07)
        for a in [CGFloat.pi / 2, CGFloat.pi / 2 + 2.15, CGFloat.pi / 2 - 2.15] {
            ctx.saveGState()
            ctx.translateBy(x: c0.x + cos(a) * w * 0.2, y: c0.y + sin(a) * w * 0.2)
            ctx.rotate(by: a - .pi / 2 + .pi)
            let h = heart(.zero, w * 0.46)
            shadow(ctx, blur: 1, alpha: 0.25) { solid(ctx, h, green) }
            ball(ctx, h, green, shine: 0.4)
            ctx.restoreGState()
        }
    }
    static func blossom(_ color: UInt32, center: UInt32 = 0xf7c948, petals: Int = 5) -> SKTexture {
        tex("blossom\(color)-\(petals)", 26, 26) { ctx in drawFlower(ctx, CGPoint(x: 13, y: 13), 11, petals: petals, c(color), center: c(center)) }
    }
    static func mapleLeaf(_ color: UInt32) -> SKTexture {
        tex("maple\(color)", 28, 28) { ctx in
            let p = maple(CGPoint(x: 14, y: 14), 12)
            shadow(ctx, blur: 1, alpha: 0.25) { solid(ctx, p, c(color)) }
            ball(ctx, p, c(color), shine: 0.3)
            let v = CGMutablePath()
            for a in [90.0, 28, 152, -22, 202] as [CGFloat] {
                v.move(to: CGPoint(x: 14, y: 12)); v.addLine(to: CGPoint(x: 14 + cos(a * .pi / 180) * 9, y: 12 + sin(a * .pi / 180) * 9))
            }
            v.move(to: CGPoint(x: 14, y: 12)); v.addLine(to: CGPoint(x: 15, y: 3))
            stroke(ctx, v, dark(c(color), 0.3).copy(alpha: 0.6)!, 0.6)
        }
    }
    static func batTexture(_ up: Bool) -> SKTexture {
        tex("bat\(up)", 34, 22) { ctx in
            let p = bat(CGPoint(x: 17, y: 11), 32, wingsUp: up)
            solid(ctx, p, c(0x2a1d38))
            ctx.setFillColor(c(0xffcf4a)); ctx.fillEllipse(in: CGRect(x: 15.2, y: 11.5, width: 1.4, height: 1.4)); ctx.fillEllipse(in: CGRect(x: 17.6, y: 11.5, width: 1.4, height: 1.4))
        }
    }
    static let goldStar = tex("goldStar", 24, 24) { ctx in
        let p = star(CGPoint(x: 12, y: 12), 10)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, p, c(0xf6c945)) }
        ball(ctx, p, c(0xf6c945), shine: 0.6)
    }
    static let monarch = tex("monarch", 30, 24) { ctx in drawButterfly(ctx, CGPoint(x: 15, y: 12), 28, open: 1) }

    static func drawButterfly(_ ctx: CGContext, _ c0: CGPoint, _ w: CGFloat, open: CGFloat) {
        let orange = c(0xf28a1b), vein = c(0x231814)
        for side: CGFloat in [-1, 1] {
            ctx.saveGState()
            ctx.translateBy(x: c0.x, y: c0.y); ctx.scaleBy(x: side * open, y: 1)
            let up = CGMutablePath()
            up.move(to: CGPoint(x: 0, y: w * 0.02))
            up.addCurve(to: CGPoint(x: w * 0.48, y: w * 0.3), control1: CGPoint(x: w * 0.1, y: w * 0.35), control2: CGPoint(x: w * 0.4, y: w * 0.42))
            up.addCurve(to: CGPoint(x: 0, y: -w * 0.02), control1: CGPoint(x: w * 0.5, y: w * 0.05), control2: CGPoint(x: w * 0.2, y: -w * 0.02))
            let low = CGMutablePath()
            low.move(to: CGPoint(x: 0, y: -w * 0.02))
            low.addCurve(to: CGPoint(x: w * 0.22, y: -w * 0.32), control1: CGPoint(x: w * 0.3, y: -w * 0.02), control2: CGPoint(x: w * 0.34, y: -w * 0.26))
            low.addCurve(to: CGPoint(x: 0, y: -w * 0.05), control1: CGPoint(x: w * 0.1, y: -w * 0.38), control2: CGPoint(x: w * 0.02, y: -w * 0.2))
            for p in [up, low] {
                solid(ctx, p, vein)
                Tex.fill(ctx, p) { ctx in
                    ctx.setFillColor(orange)
                    ctx.addPath(p); ctx.fillPath()
                    ctx.setStrokeColor(vein); ctx.setLineWidth(w * 0.03)
                    ctx.move(to: .zero); ctx.addLine(to: CGPoint(x: w * 0.4, y: w * 0.28))
                    ctx.move(to: .zero); ctx.addLine(to: CGPoint(x: w * 0.3, y: w * 0.06))
                    ctx.move(to: .zero); ctx.addLine(to: CGPoint(x: w * 0.18, y: -w * 0.28))
                    ctx.strokePath()
                }
                stroke(ctx, p, vein, w * 0.05)
            }
            ctx.setFillColor(white)
            for (x, y) in [(0.44, 0.27), (0.38, 0.33), (0.46, 0.2)] as [(CGFloat, CGFloat)] {
                ctx.fillEllipse(in: CGRect(x: w * x - w * 0.015, y: w * y - w * 0.015, width: w * 0.03, height: w * 0.03))
            }
            ctx.restoreGState()
        }
        let body = CGPath(ellipseIn: CGRect(x: c0.x - w * 0.025, y: c0.y - w * 0.2, width: w * 0.05, height: w * 0.38), transform: nil)
        solid(ctx, body, vein)
    }

    // MARK: - Dropped items (about 30×30)

    static func gift(_ box: UInt32, _ ribbon: UInt32) -> SKTexture { Tex.gift(box: c(box), ribbon: c(ribbon)) }

    static let partyPopper = tex("popper", 30, 30) { ctx in
        ctx.translateBy(x: 15, y: 13); ctx.rotate(by: -0.5)
        let cone = CGMutablePath()
        cone.move(to: CGPoint(x: 0, y: -12)); cone.addLine(to: CGPoint(x: 6, y: 8)); cone.addLine(to: CGPoint(x: -6, y: 8)); cone.closeSubpath()
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, cone, c(0x3d7be0)) }
        Tex.fill(ctx, cone) { ctx in
            cylinder(ctx, cone, c(0x3d7be0))
            ctx.setStrokeColor(c(0xf6c945)); ctx.setLineWidth(1.6)
            for y in stride(from: -10, through: 8, by: 4.5) { ctx.move(to: CGPoint(x: -8, y: y)); ctx.addLine(to: CGPoint(x: 8, y: y + 4)) }
            ctx.strokePath()
        }
        let cols: [UInt32] = [0xff4d6d, 0xf6c945, 0x35c27a, 0xb06bff]
        for (i, col) in cols.enumerated() {
            let a = CGFloat(i) * 0.45 - 0.7 + .pi / 2
            let s = CGMutablePath(); s.move(to: CGPoint(x: 0, y: 9))
            s.addQuadCurve(to: CGPoint(x: cos(a) * 11, y: 9 + sin(a) * 11), control: CGPoint(x: cos(a) * 3 + 3, y: 9 + sin(a) * 8))
            stroke(ctx, s, c(col), 1.3)
        }
    }

    static let redEnvelope = tex("hongbao", 30, 30) { ctx in
        let r = CGRect(x: 6, y: 2, width: 18, height: 26)
        let body = CGPath(roundedRect: r, cornerWidth: 2, cornerHeight: 2, transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.35) { solid(ctx, body, c(0xd21f2b)) }
        vfill(ctx, body, c(0xe8343e), c(0xa8121c))
        let flap = CGMutablePath(); flap.move(to: CGPoint(x: 6, y: 28)); flap.addLine(to: CGPoint(x: 15, y: 19)); flap.addLine(to: CGPoint(x: 24, y: 28)); flap.closeSubpath()
        vfill(ctx, flap, c(0xc4182a), c(0x9c0f1b))
        drawCoin(ctx, CGPoint(x: 15, y: 16), 4.2, mark: false)
        stroke(ctx, CGPath(rect: r.insetBy(dx: 1.5, dy: 1.5), transform: nil), c(0xf2c230, 0.7), 0.5)
    }

    static let loveLetter = tex("loveLetter", 30, 30) { ctx in
        let r = CGRect(x: 3, y: 6, width: 24, height: 17)
        let body = CGPath(roundedRect: r, cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, body, c(0xfff4ef)) }
        vfill(ctx, body, c(0xfffaf6), c(0xf3dcd6))
        let f = CGMutablePath(); f.move(to: CGPoint(x: 3, y: 23)); f.addLine(to: CGPoint(x: 15, y: 13)); f.addLine(to: CGPoint(x: 27, y: 23))
        stroke(ctx, f, c(0xe3b9b0), 0.8)
        drawHeart(ctx, CGPoint(x: 15, y: 14), 8, c(0xe0284f))
    }

    static func waterBalloon(_ color: UInt32) -> SKTexture {
        tex("wb\(color)", 30, 30) { ctx in
            let p = CGPath(ellipseIn: CGRect(x: 7, y: 3, width: 16, height: 20), transform: nil)
            shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, p, c(color)) }
            ball(ctx, p, c(color), shine: 0.65)
            let knot = CGMutablePath(); knot.move(to: CGPoint(x: 13.5, y: 23)); knot.addLine(to: CGPoint(x: 16.5, y: 23)); knot.addLine(to: CGPoint(x: 15, y: 26)); knot.closeSubpath()
            solid(ctx, knot, dark(c(color), 0.2))
        }
    }

    static func eggItem(_ i: Int) -> SKTexture {
        let pals: [(UInt32, UInt32)] = [(0xf7a8c4, 0xffffff), (0x9fd8f2, 0xf7d46b), (0xc8e6a0, 0xf28cb1), (0xf9e07f, 0x8fb8f0), (0xc9a8f0, 0xfff3c4), (0xf6b98a, 0x7cc8a8)]
        let p = pals[i % pals.count]
        return tex("egg\(i % pals.count)", 30, 30) { ctx in drawEgg(ctx, CGRect(x: 7, y: 2, width: 16, height: 22), c(p.0), c(p.1), style: i) }
    }

    static func seedPacket(_ flower: UInt32) -> SKTexture {
        tex("packet\(flower)", 30, 30) { ctx in
            let r = CGRect(x: 7, y: 2, width: 16, height: 24)
            let p = CGPath(roundedRect: r, cornerWidth: 1, cornerHeight: 1, transform: nil)
            shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, p, c(0xf4ead2)) }
            vfill(ctx, p, c(0xfbf4e2), c(0xe2d3b0))
            ctx.setFillColor(c(0x7fb36a)); ctx.fill(CGRect(x: 7, y: 2, width: 16, height: 6))
            drawFlower(ctx, CGPoint(x: 15, y: 16), 5.5, c(flower))
            ctx.setFillColor(dark(c(0xe2d3b0), 0.15)); ctx.fill(CGRect(x: 7, y: 24, width: 16, height: 2))
        }
    }

    static func iceCream(_ scoop: UInt32) -> SKTexture {
        tex("ice\(scoop)", 30, 32) { ctx in
            let cone = CGMutablePath(); cone.move(to: CGPoint(x: 15, y: 1)); cone.addLine(to: CGPoint(x: 22, y: 17)); cone.addLine(to: CGPoint(x: 8, y: 17)); cone.closeSubpath()
            shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, cone, c(0xd9a35b)) }
            Tex.fill(ctx, cone) { ctx in
                cylinder(ctx, cone, c(0xd9a35b))
                ctx.setStrokeColor(c(0xa8752f)); ctx.setLineWidth(0.7)
                for k in stride(from: 0, through: 20, by: 3.5) {
                    ctx.move(to: CGPoint(x: 4 + k, y: 18)); ctx.addLine(to: CGPoint(x: 4 + k + 8, y: 0))
                    ctx.move(to: CGPoint(x: 26 - k, y: 18)); ctx.addLine(to: CGPoint(x: 26 - k - 8, y: 0))
                }
                ctx.strokePath()
            }
            let s = CGMutablePath()
            s.addEllipse(in: CGRect(x: 7, y: 14, width: 16, height: 14))
            ball(ctx, s, c(scoop), shine: 0.55)
            for x in [9.0, 13, 17, 20] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: x - 2.2, y: 13.5, width: 4.4, height: 4), transform: nil), c(scoop), shine: 0.4) }
            ctx.setFillColor(c(0xd8263a)); ctx.fillEllipse(in: CGRect(x: 13, y: 26, width: 4, height: 4))
        }
    }

    static let mooncake = tex("mooncake", 30, 30) { ctx in
        let side = CGPath(roundedRect: CGRect(x: 4, y: 3, width: 22, height: 12), cornerWidth: 4, cornerHeight: 4, transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.35) { solid(ctx, side, c(0xb56b2a)) }
        cylinder(ctx, side, c(0xc47a35))
        let top = CGPath(ellipseIn: CGRect(x: 4, y: 9, width: 22, height: 12), transform: nil)
        ball(ctx, top, c(0xd99448), shine: 0.35)
        stroke(ctx, CGPath(ellipseIn: CGRect(x: 8, y: 11, width: 14, height: 8), transform: nil), c(0xa85e22), 0.8)
        solid(ctx, star(CGPoint(x: 15, y: 15), 3, points: 6, inner: 0.5), c(0xa85e22))
    }

    static let acorn = tex("acorn", 30, 30) { ctx in
        let nut = CGPath(ellipseIn: CGRect(x: 8, y: 2, width: 14, height: 18), transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, nut, c(0xb8742f)) }
        ball(ctx, nut, c(0xc9843a), shine: 0.45)
        let cap = CGMutablePath(); cap.addEllipse(in: CGRect(x: 6, y: 13, width: 18, height: 10))
        Tex.fill(ctx, cap) { ctx in
            ctx.setFillColor(c(0x7a4e26)); ctx.fill(CGRect(x: 0, y: 0, width: 30, height: 30))
            ctx.setStrokeColor(c(0x5a3618)); ctx.setLineWidth(0.7)
            for k in stride(from: -10, through: 30, by: 3) { ctx.move(to: CGPoint(x: k, y: 12)); ctx.addLine(to: CGPoint(x: k + 10, y: 24)); ctx.move(to: CGPoint(x: k + 10, y: 12)); ctx.addLine(to: CGPoint(x: k, y: 24)) }
            ctx.strokePath()
        }
        stroke(ctx, CGPath(rect: CGRect(x: 15, y: 22, width: 1, height: 4), transform: nil), c(0x5a3618), 1.2)
    }

    static let miniPumpkin = tex("miniPumpkin", 30, 28) { ctx in drawPumpkin(ctx, CGRect(x: 3, y: 2, width: 24, height: 22)) }

    static func candy(_ color: UInt32) -> SKTexture {
        tex("candy\(color)", 32, 24) { ctx in
            for side: CGFloat in [-1, 1] {
                let w = CGMutablePath()
                w.move(to: CGPoint(x: 16 + side * 6, y: 12)); w.addLine(to: CGPoint(x: 16 + side * 14, y: 18)); w.addLine(to: CGPoint(x: 16 + side * 14, y: 6)); w.closeSubpath()
                vfill(ctx, w, light(c(color), 0.3), dark(c(color), 0.15))
            }
            let b = CGPath(ellipseIn: CGRect(x: 9, y: 6, width: 14, height: 12), transform: nil)
            shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, b, c(color)) }
            ball(ctx, b, c(color), shine: 0.6)
            Tex.fill(ctx, b) { ctx in
                ctx.setStrokeColor(Tex.rgb(1, 1, 1, 0.65)); ctx.setLineWidth(1.4)
                for k in stride(from: 4, through: 28, by: 4.5) { ctx.move(to: CGPoint(x: k, y: 4)); ctx.addLine(to: CGPoint(x: k + 6, y: 20)) }
                ctx.strokePath()
            }
        }
    }

    static let diyaItem = tex("diyaItem", 32, 30) { ctx in drawDiya(ctx, CGPoint(x: 15, y: 6), 22) }
    static let gelt = tex("gelt", 30, 30) { ctx in
        drawCoin(ctx, CGPoint(x: 15, y: 13), 10, c(0xe8c25a), mark: false)
        solid(ctx, star(CGPoint(x: 15, y: 13), 4.5, points: 6, inner: 0.58, rotation: .pi / 2), c(0xc99a2e))
    }
    static func flowerItem(_ color: UInt32, petals: Int = 6) -> SKTexture {
        tex("flowerItem\(color)-\(petals)", 30, 30) { ctx in
            shadow(ctx, blur: 1.5, alpha: 0.3) { drawFlower(ctx, CGPoint(x: 15, y: 13), 12, petals: petals, c(color)) }
        }
    }
    static let marigoldItem = tex("marigoldItem", 30, 30) { ctx in drawMarigold(ctx, CGPoint(x: 15, y: 13), 11) }
    static func mitten(_ color: UInt32) -> SKTexture {
        tex("mitten\(color)", 30, 30) { ctx in
            let m = CGMutablePath()
            m.addRoundedRect(in: CGRect(x: 8, y: 7, width: 13, height: 19), cornerWidth: 6, cornerHeight: 6)
            m.addEllipse(in: CGRect(x: 17, y: 12, width: 7, height: 10))
            shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, m, c(color)) }
            ball(ctx, m, c(color), shine: 0.35)
            let cuff = CGPath(roundedRect: CGRect(x: 7, y: 3, width: 15, height: 6), cornerWidth: 2, cornerHeight: 2, transform: nil)
            ball(ctx, cuff, white, shine: 0.1)
            ctx.setStrokeColor(Tex.rgb(1, 1, 1, 0.8)); ctx.setLineWidth(1.2)
            ctx.move(to: CGPoint(x: 9, y: 17)); ctx.addLine(to: CGPoint(x: 20, y: 17)); ctx.strokePath()
        }
    }
    static let mandarin = tex("mandarin", 30, 28) { ctx in
        let p = CGPath(ellipseIn: CGRect(x: 5, y: 2, width: 20, height: 18), transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, p, c(0xf58a1f)) }
        ball(ctx, p, c(0xf7941d), shine: 0.5)
        ctx.saveGState(); ctx.translateBy(x: 15, y: 19); ctx.rotate(by: 0.5)
        vfill(ctx, leafShape(9, 3), c(0x4caf50), c(0x2e7d32))
        ctx.restoreGState()
    }
    static let chick = tex("chick", 30, 28) { ctx in
        let body = CGPath(ellipseIn: CGRect(x: 5, y: 2, width: 18, height: 15), transform: nil)
        shadow(ctx, blur: 1.5, alpha: 0.3) { solid(ctx, body, c(0xffd84a)) }
        ball(ctx, body, c(0xffd84a), shine: 0.5)
        let head = CGPath(ellipseIn: CGRect(x: 13, y: 12, width: 12, height: 12), transform: nil)
        ball(ctx, head, c(0xffdc55), shine: 0.5)
        let beak = CGMutablePath(); beak.move(to: CGPoint(x: 24.5, y: 19)); beak.addLine(to: CGPoint(x: 28, y: 17.5)); beak.addLine(to: CGPoint(x: 24.5, y: 16.5)); beak.closeSubpath()
        solid(ctx, beak, c(0xf08a24))
        ctx.setFillColor(c(0x2b2b2b)); ctx.fillEllipse(in: CGRect(x: 20.5, y: 18.5, width: 2, height: 2))
        let wing = CGPath(ellipseIn: CGRect(x: 8, y: 6, width: 9, height: 6), transform: nil)
        ball(ctx, wing, c(0xf5c431), shine: 0.2)
    }
}
