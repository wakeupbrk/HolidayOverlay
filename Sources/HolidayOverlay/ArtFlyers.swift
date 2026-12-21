import AppKit
import SpriteKit

/// Flyers, Dock-clearing vehicles and build-up layers for the themes.
extension Art {
    private static func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
    private static func col(_ v: UInt32) -> NSColor { NSColor(cgColor: c(v))! }

    // MARK: - Birds

    struct BirdColors { var body: UInt32; var wing: UInt32; var belly: UInt32; var beak: UInt32 = 0xf2a03d; var owl = false; var goose = false }

    static func drawBird(_ ctx: CGContext, _ k: BirdColors, up: Bool) {
        let body = c(k.body), wing = c(k.wing)
        // tail
        let tail = CGMutablePath(); tail.move(to: p(14, 22)); tail.addLine(to: p(1, 30)); tail.addLine(to: p(3, 18)); tail.closeSubpath()
        solid(ctx, tail, dark(body, 0.15))
        // far wing
        let far = CGMutablePath()
        far.move(to: p(24, 26)); far.addQuadCurve(to: up ? p(30, 44) : p(30, 6), control: up ? p(34, 36) : p(36, 14)); far.addLine(to: p(34, 24)); far.closeSubpath()
        solid(ctx, far, dark(wing, 0.3))
        let b = CGPath(ellipseIn: CGRect(x: 8, y: 12, width: 36, height: k.owl ? 26 : 20), transform: nil)
        shadow(ctx, blur: 2, alpha: 0.3) { solid(ctx, b, body) }
        ball(ctx, b, body, shine: 0.35)
        Tex.fill(ctx, b) { ctx in solid(ctx, CGPath(ellipseIn: CGRect(x: 18, y: 8, width: 30, height: 14), transform: nil), c(k.belly)) }
        if k.goose {
            let neck = CGMutablePath(); neck.move(to: p(40, 24)); neck.addQuadCurve(to: p(54, 34), control: p(48, 24))
            stroke(ctx, neck, c(0x2b2b2b), 5)
        }
        let hc = k.goose ? p(55, 35) : (k.owl ? p(40, 30) : p(44, 29))
        let hr: CGFloat = k.owl ? 12 : (k.goose ? 5 : 8.5)
        let head = CGPath(ellipseIn: CGRect(x: hc.x - hr, y: hc.y - hr, width: 2 * hr, height: 2 * hr), transform: nil)
        ball(ctx, head, k.goose ? c(0x2b2b2b) : body, shine: 0.35)
        if k.owl {
            for dx in [-4.5, 4.5] as [CGFloat] {
                ctx.setFillColor(white); ctx.fillEllipse(in: CGRect(x: hc.x + dx - 4, y: hc.y - 2, width: 8, height: 8))
                ctx.setFillColor(c(0xf2b632)); ctx.fillEllipse(in: CGRect(x: hc.x + dx - 2.6, y: hc.y - 0.6, width: 5.2, height: 5.2))
                ctx.setFillColor(black); ctx.fillEllipse(in: CGRect(x: hc.x + dx - 1.4, y: hc.y + 0.6, width: 2.8, height: 2.8))
            }
            for dx in [-8.0, 8] as [CGFloat] {
                let tuft = CGMutablePath(); tuft.move(to: p(hc.x + dx * 0.6, hc.y + 9)); tuft.addLine(to: p(hc.x + dx, hc.y + 16)); tuft.addLine(to: p(hc.x + dx * 0.25, hc.y + 11)); tuft.closeSubpath()
                solid(ctx, tuft, body)
            }
            let beak = CGMutablePath(); beak.move(to: p(hc.x - 1.6, hc.y - 1)); beak.addLine(to: p(hc.x + 1.6, hc.y - 1)); beak.addLine(to: p(hc.x, hc.y - 5)); beak.closeSubpath()
            solid(ctx, beak, c(k.beak))
        } else {
            if k.goose { ctx.setFillColor(white); ctx.fill(CGRect(x: hc.x - 4, y: hc.y - 3, width: 4, height: 3)) }
            let beak = CGMutablePath(); beak.move(to: p(hc.x + hr - 1, hc.y + 1.5)); beak.addLine(to: p(hc.x + hr + 6, hc.y - 0.5)); beak.addLine(to: p(hc.x + hr - 1, hc.y - 2)); beak.closeSubpath()
            solid(ctx, beak, c(k.beak))
            ctx.setFillColor(k.goose ? white : black); ctx.fillEllipse(in: CGRect(x: hc.x + 1.5, y: hc.y + 1.5, width: 2.6, height: 2.6))
            ctx.setFillColor(black); ctx.fillEllipse(in: CGRect(x: hc.x + 2.1, y: hc.y + 2, width: 1.5, height: 1.5))
        }
        // near wing
        let near = CGMutablePath()
        near.move(to: p(18, 26))
        if up { near.addQuadCurve(to: p(14, 46), control: p(10, 36)); near.addQuadCurve(to: p(36, 26), control: p(32, 40)) }
        else { near.addQuadCurve(to: p(16, 2), control: p(10, 14)); near.addQuadCurve(to: p(36, 22), control: p(32, 8)) }
        near.closeSubpath()
        shadow(ctx, blur: 1.5, alpha: 0.25) { solid(ctx, near, wing) }
        ball(ctx, near, wing, shine: 0.3)
    }

    static func birdFlyer(_ key: String, _ k: BirdColors, scale: CGFloat = 1) -> FlyerArt {
        let frames = [true, false].map { up in tex("bird-\(key)-\(up)", 62, 48) { ctx in drawBird(ctx, k, up: up) } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 62 * scale, height: 48 * scale))
        f.frameTime = 0.18; f.bob = 6; f.bobSpeed = 5.5
        f.drop = p(-2, -14)
        return f
    }

    // MARK: - Balloons

    enum BalloonKind { case stripes([UInt32]), heart(UInt32) }

    static func balloonFlyer(_ key: String, _ kind: BalloonKind, passenger: Bool = false) -> FlyerArt {
        let t = tex("balloon-\(key)", 60, 92) { ctx in
            let bc = p(30, 58)
            // ropes and basket
            let ropes = CGMutablePath()
            for (a, b) in [(16.0, 22.0), (44, 38), (22, 24), (38, 36)] as [(CGFloat, CGFloat)] { ropes.move(to: p(a, 38)); ropes.addLine(to: p(b, 16)) }
            stroke(ctx, ropes, c(0x6b4a33), 0.8)
            if passenger {
                // bunny peeking out
                for dx in [-4.0, 4] as [CGFloat] {
                    let ear = CGPath(ellipseIn: CGRect(x: 30 + dx - 2.6, y: 22, width: 5.2, height: 15), transform: nil)
                    ball(ctx, ear, c(0xf4f1ec), shine: 0.2)
                    ctx.setFillColor(c(0xf7b6c8)); ctx.fillEllipse(in: CGRect(x: 30 + dx - 1.2, y: 25, width: 2.4, height: 9))
                }
                ball(ctx, CGPath(ellipseIn: CGRect(x: 22, y: 12, width: 16, height: 14), transform: nil), c(0xf4f1ec), shine: 0.2)
                ctx.setFillColor(black); ctx.fillEllipse(in: CGRect(x: 26, y: 19, width: 2, height: 2)); ctx.fillEllipse(in: CGRect(x: 32, y: 19, width: 2, height: 2))
                ctx.setFillColor(c(0xf48fb1)); ctx.fillEllipse(in: CGRect(x: 29, y: 16, width: 2.4, height: 1.8))
            }
            let basket = CGPath(roundedRect: CGRect(x: 20, y: 2, width: 20, height: 14), cornerWidth: 2, cornerHeight: 2, transform: nil)
            shadow(ctx) { solid(ctx, basket, c(0xb07a40)) }
            Tex.fill(ctx, basket) { ctx in
                cylinder(ctx, basket, c(0xb98446))
                ctx.setStrokeColor(c(0x7a4e26, 0.7)); ctx.setLineWidth(0.8)
                for y in [6.0, 10] as [CGFloat] { ctx.move(to: p(20, y)); ctx.addLine(to: p(40, y)) }
                ctx.strokePath()
            }
            switch kind {
            case .heart(let color):
                let h = heart(p(30, 60), 54)
                shadow(ctx, blur: 3, dy: -2) { solid(ctx, h, c(color)) }
                ball(ctx, h, c(color), shine: 0.6)
            case .stripes(let colors):
                let env = CGMutablePath()
                env.move(to: p(22, 38))
                env.addCurve(to: p(bc.x - 26, bc.y + 6), control1: p(14, 44), control2: p(bc.x - 26, bc.y - 8))
                env.addArc(center: p(bc.x, bc.y + 6), radius: 26, startAngle: .pi, endAngle: 0, clockwise: true)
                env.addCurve(to: p(38, 38), control1: p(bc.x + 26, bc.y - 8), control2: p(46, 44))
                env.closeSubpath()
                shadow(ctx, blur: 3, dy: -2) { solid(ctx, env, c(colors[0])) }
                Tex.fill(ctx, env) { ctx in
                    let n = colors.count
                    for (i, cc) in colors.enumerated() {
                        let x0 = 4 + 52 * CGFloat(i) / CGFloat(n), x1 = 4 + 52 * CGFloat(i + 1) / CGFloat(n)
                        let g = CGMutablePath(); g.move(to: p(30, 36)); g.addQuadCurve(to: p(30, 92), control: p(x0 * 2 - 30, 64))
                        g.addQuadCurve(to: p(30, 36), control: p(x1 * 2 - 30, 64))
                        solid(ctx, g, c(cc))
                    }
                    Tex.radial(ctx, p(20, 72), 40, [c(0xffffff, 0.45), c(0xffffff, 0), c(0x000000, 0.25)], [0, 0.45, 1])
                }
            }
        }
        var f = FlyerArt(frames: [t], size: CGSize(width: 60, height: 92))
        f.bob = 7; f.bobSpeed = 1.6
        f.drop = p(0, -40)
        return f
    }

    // MARK: - Other flyers

    static func rocket() -> FlyerArt {
        let frames = [0, 1].map { i in tex("rocket\(i)", 84, 34) { ctx in
            let flameLen: CGFloat = i == 0 ? 20 : 14
            let fl = CGMutablePath(); fl.move(to: p(24, 22)); fl.addQuadCurve(to: p(24 - flameLen, 17), control: p(14, 26)); fl.addQuadCurve(to: p(24, 12), control: p(14, 8))
            Tex.fill(ctx, fl) { ctx in Tex.linear(ctx, p(24, 0), p(24 - flameLen, 0), [c(0xfff3b0), c(0xffa733), c(0xff4d2e, 0.2)]) }
            let body = CGPath(roundedRect: CGRect(x: 22, y: 9, width: 44, height: 16), cornerWidth: 6, cornerHeight: 6, transform: nil)
            for (y0, y1) in [(9.0, 0.0), (25, 34)] as [(CGFloat, CGFloat)] {
                let fin = CGMutablePath(); fin.move(to: p(24, y0)); fin.addLine(to: p(18, y1)); fin.addLine(to: p(36, y0)); fin.closeSubpath()
                vfill(ctx, fin, c(0xe53945), c(0xa3152b))
            }
            shadow(ctx) { solid(ctx, body, c(0xeef0f5)) }
            Tex.fill(ctx, body) { ctx in Tex.linear(ctx, p(0, 25), p(0, 9), [c(0xffffff), c(0xdfe3ea), c(0x9aa3b2)], [0, 0.5, 1]) }
            let nose = CGMutablePath(); nose.move(to: p(64, 25)); nose.addQuadCurve(to: p(82, 17), control: p(76, 25)); nose.addQuadCurve(to: p(64, 9), control: p(76, 9)); nose.closeSubpath()
            vfill(ctx, nose, c(0xff5a6a), c(0xa3152b))
            ball(ctx, CGPath(ellipseIn: CGRect(x: 46, y: 12, width: 10, height: 10), transform: nil), c(0x4fa8ff), shine: 0.7)
            stroke(ctx, CGPath(ellipseIn: CGRect(x: 46, y: 12, width: 10, height: 10), transform: nil), c(0xb8c0cc), 1.4)
            ctx.setFillColor(c(0xf6c945)); ctx.fill(CGRect(x: 30, y: 9, width: 3, height: 16))
        } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 84, height: 34))
        f.frameTime = 0.06; f.bob = 3; f.bobSpeed = 4
        f.trailColors = [col(0xfff3b0), col(0xffa733), col(0xff3d6e)]
        f.glitterColor = col(0xffd166)
        f.drop = p(-20, -6)
        return f
    }

    static func dragon() -> FlyerArt {
        let head = tex("dragonHead", 56, 42) { ctx in
            let red = c(0xd8262f), gold = c(0xf2c230)
            for (x, y) in [(14.0, 30.0), (22, 34)] as [(CGFloat, CGFloat)] {
                let horn = CGMutablePath(); horn.move(to: p(x, y)); horn.addQuadCurve(to: p(x - 12, y + 8), control: p(x - 4, y + 10)); horn.addLine(to: p(x + 4, y - 2)); horn.closeSubpath()
                vfill(ctx, horn, light(gold, 0.3), gold)
            }
            let hd = CGMutablePath()
            hd.move(to: p(4, 14)); hd.addQuadCurve(to: p(30, 34), control: p(8, 36)); hd.addQuadCurve(to: p(54, 18), control: p(52, 30))
            hd.addLine(to: p(52, 12)); hd.addQuadCurve(to: p(28, 6), control: p(40, 4)); hd.addQuadCurve(to: p(4, 14), control: p(10, 4)); hd.closeSubpath()
            shadow(ctx) { solid(ctx, hd, red) }
            ball(ctx, hd, red, shine: 0.4)
            let jaw = CGMutablePath(); jaw.move(to: p(28, 8)); jaw.addLine(to: p(52, 12)); jaw.addLine(to: p(30, 12)); jaw.closeSubpath()
            solid(ctx, jaw, c(0xfff3e0))
            ctx.setFillColor(white); ctx.fillEllipse(in: CGRect(x: 30, y: 20, width: 9, height: 8))
            ctx.setFillColor(black); ctx.fillEllipse(in: CGRect(x: 34, y: 21.5, width: 4, height: 5))
            let brow = CGMutablePath(); brow.move(to: p(28, 28)); brow.addQuadCurve(to: p(42, 28), control: p(35, 32))
            stroke(ctx, brow, gold, 2)
            let wh = CGMutablePath(); wh.move(to: p(50, 14)); wh.addCurve(to: p(56, 2), control1: p(56, 12), control2: p(48, 6))
            wh.move(to: p(48, 20)); wh.addCurve(to: p(56, 30), control1: p(56, 20), control2: p(52, 28))
            stroke(ctx, wh, gold, 1.2)
            // mane
            for i in 0..<4 { ball(ctx, CGPath(ellipseIn: CGRect(x: CGFloat(i) * 4, y: 8 + CGFloat(i % 2) * 6, width: 9, height: 9), transform: nil), gold, shine: 0.4) }
        }
        let seg = tex("dragonSeg", 28, 28) { ctx in
            let red = c(0xd8262f), gold = c(0xf2c230)
            let fin = CGMutablePath(); fin.move(to: p(6, 18)); fin.addLine(to: p(14, 28)); fin.addLine(to: p(22, 18)); fin.closeSubpath()
            vfill(ctx, fin, light(gold, 0.2), gold)
            let b = CGPath(ellipseIn: CGRect(x: 2, y: 4, width: 24, height: 18), transform: nil)
            shadow(ctx, blur: 1.5) { solid(ctx, b, red) }
            ball(ctx, b, red, shine: 0.35)
            Tex.fill(ctx, b) { ctx in
                ctx.setStrokeColor(c(0xf2c230, 0.8)); ctx.setLineWidth(1)
                for x in [8.0, 14, 20] as [CGFloat] { ctx.addArc(center: p(x, 16), radius: 4, startAngle: .pi, endAngle: 2 * .pi, clockwise: false) }
                ctx.strokePath()
                ctx.setFillColor(c(0xfff3e0)); ctx.fill(CGRect(x: 0, y: 4, width: 28, height: 4))
            }
        }
        var f = FlyerArt(frames: [head], size: CGSize(width: 56, height: 42))
        f.bob = 5; f.bobSpeed = 3
        f.segment = seg; f.segmentSize = CGSize(width: 28, height: 28); f.segmentCount = 11
        f.segmentSpacing = 15; f.segmentWave = 9; f.segmentShrink = 0.045; f.segmentOrigin = p(-20, -2)
        f.trailColors = [col(0xfff3b0), col(0xf2c230), col(0xd8262f)]
        f.drop = p(-60, -10)
        return f
    }

    static func kite() -> FlyerArt {
        let k = tex("kite", 44, 54) { ctx in
            let pts = [p(22, 52), p(42, 30), p(22, 2), p(2, 30)]
            let cols: [UInt32] = [0xe53935, 0xfdd835, 0x1e88e5, 0x43a047]
            for i in 0..<4 {
                let tri = CGMutablePath(); tri.move(to: p(22, 30)); tri.addLine(to: pts[i]); tri.addLine(to: pts[(i + 1) % 4]); tri.closeSubpath()
                solid(ctx, tri, c(cols[i]))
            }
            let outline = CGMutablePath(); outline.addLines(between: pts + [pts[0]])
            stroke(ctx, outline, c(0x5b3a22), 1)
            let sticks = CGMutablePath(); sticks.move(to: pts[0]); sticks.addLine(to: pts[2]); sticks.move(to: pts[1]); sticks.addLine(to: pts[3])
            stroke(ctx, sticks, c(0x5b3a22, 0.8), 1)
        }
        let bow = tex("kiteBow", 14, 10) { ctx in
            let b = CGMutablePath(); b.move(to: p(7, 5)); b.addLine(to: p(1, 9)); b.addLine(to: p(1, 1)); b.closeSubpath()
            b.move(to: p(7, 5)); b.addLine(to: p(13, 9)); b.addLine(to: p(13, 1)); b.closeSubpath()
            solid(ctx, b, white)
        }
        var f = FlyerArt(frames: [k], size: CGSize(width: 44, height: 54))
        f.bob = 8; f.bobSpeed = 2
        f.segment = bow; f.segmentSize = CGSize(width: 14, height: 10); f.segmentCount = 8
        f.segmentSpacing = 11; f.segmentWave = 6; f.segmentOrigin = p(-4, -26)
        f.trailColors = [col(0xffffff), col(0xfff3b0), col(0xffd166)]
        f.drop = p(0, -24)
        return f
    }

    static func witch() -> FlyerArt {
        let frames = [0, 1].map { i in tex("witch\(i)", 86, 58) { ctx in
            let dark1 = c(0x2a1d38)
            // broom
            let stick = CGMutablePath(); stick.move(to: p(14, 16)); stick.addLine(to: p(84, 24))
            stroke(ctx, stick, c(0x7a4e26), 2.4)
            let bristles = CGMutablePath(); bristles.move(to: p(18, 18)); bristles.addLine(to: p(0, 26)); bristles.addLine(to: p(2, 8)); bristles.closeSubpath()
            Tex.fill(ctx, bristles) { ctx in
                Tex.linear(ctx, p(18, 0), p(0, 0), [c(0xc49a4a), c(0xe8c27a)])
                ctx.setStrokeColor(c(0x8a6428)); ctx.setLineWidth(0.6)
                for k in 0..<6 { ctx.move(to: p(16, 17)); ctx.addLine(to: p(0, 10 + CGFloat(k) * 3)) }
                ctx.strokePath()
            }
            // cape flowing back
            let cape = CGMutablePath(); cape.move(to: p(48, 40))
            cape.addQuadCurve(to: p(16, i == 0 ? 44 : 36), control: p(30, i == 0 ? 50 : 34))
            cape.addQuadCurve(to: p(42, 20), control: p(30, 24)); cape.closeSubpath()
            solid(ctx, cape, c(0x5b2a86))
            // body, head, hat
            let body = CGMutablePath(); body.move(to: p(40, 20)); body.addLine(to: p(56, 20)); body.addLine(to: p(52, 40)); body.addLine(to: p(44, 40)); body.closeSubpath()
            solid(ctx, body, dark1)
            let leg = CGMutablePath(); leg.move(to: p(52, 22)); leg.addLine(to: p(60, 12))
            stroke(ctx, leg, dark1, 3)
            ball(ctx, CGPath(ellipseIn: CGRect(x: 43, y: 38, width: 11, height: 11), transform: nil), c(0x8fd18a), shine: 0.3)
            let brim = CGPath(ellipseIn: CGRect(x: 38, y: 46, width: 22, height: 4), transform: nil)
            solid(ctx, brim, dark1)
            let hat = CGMutablePath(); hat.move(to: p(42, 48)); hat.addLine(to: p(56, 48)); hat.addQuadCurve(to: p(40, 58), control: p(50, 56)); hat.closeSubpath()
            solid(ctx, hat, dark1)
            ctx.setFillColor(c(0xf2c230)); ctx.fill(CGRect(x: 43, y: 48, width: 12, height: 2))
            let arm = CGMutablePath(); arm.move(to: p(50, 34)); arm.addLine(to: p(62, 23))
            stroke(ctx, arm, dark1, 2.6)
        } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 86, height: 58))
        f.frameTime = 0.22; f.bob = 6; f.bobSpeed = 2.4
        f.trailColors = [col(0xd9b3ff), col(0x9b59ff), col(0x5b2a86)]
        f.glitterColor = col(0xb6f24a)
        f.drop = p(4, -14)
        return f
    }

    static func dreidelFlyer() -> FlyerArt {
        let frames = (0..<4).map { i in tex("dreidelF\(i)", 34, 40) { ctx in drawDreidel(ctx, p(17, 2), 26, face: i) } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 34, height: 40))
        f.frameTime = 0.08; f.bob = 6; f.bobSpeed = 3; f.spin = true
        f.trailColors = [col(0xffffff), col(0x9cc2ff), col(0x3d6fd8)]
        f.glitterColor = col(0xdbe8ff)
        f.drop = p(0, -20)
        return f
    }

    static func crescentLantern() -> FlyerArt {
        let t = tex("crescentFlyer", 70, 86) { ctx in
            glow(ctx, p(36, 56), 30, c(0xfff1c4), 0.4)
            ctx.saveGState(); ctx.translateBy(x: 36, y: 56); ctx.rotate(by: -0.5)
            drawCrescent(ctx, .zero, 26, c(0xf6d36b))
            ctx.restoreGState()
            solid(ctx, star(p(58, 72), 5), c(0xf6d36b))
            stroke(ctx, CGPath(rect: CGRect(x: 30, y: 22, width: 0.01, height: 14), transform: nil), c(0xd9a640), 0.8)
            ctx.saveGState(); ctx.translateBy(x: -36, y: 0)
            drawFanous(ctx, 66, 16, glass: [0x1f9e89, 0xc0392b, 0x2e86de])
            ctx.restoreGState()
        }
        var f = FlyerArt(frames: [t], size: CGSize(width: 70, height: 86))
        f.bob = 5; f.bobSpeed = 1.5
        f.trailColors = [col(0xfffbe6), col(0xf6d36b), col(0xd9a640)]
        f.drop = p(-6, -40)
        return f
    }

    static func moonRabbit() -> FlyerArt {
        let t = tex("moonRabbit", 76, 62) { ctx in
            let cl = cloud(CGRect(x: 2, y: 2, width: 72, height: 28))
            shadow(ctx, blur: 3) { solid(ctx, cl, white) }
            vfill(ctx, cl, white, c(0xd6deea))
            let fur = c(0xfbf8f2)
            ball(ctx, CGPath(ellipseIn: CGRect(x: 26, y: 22, width: 22, height: 20), transform: nil), fur, shine: 0.2)
            ball(ctx, CGPath(ellipseIn: CGRect(x: 32, y: 36, width: 16, height: 14), transform: nil), fur, shine: 0.2)
            for dx in [0.0, 6] as [CGFloat] {
                ctx.saveGState(); ctx.translateBy(x: 37 + dx, y: 48); ctx.rotate(by: -0.2 - dx * 0.03)
                ball(ctx, CGPath(ellipseIn: CGRect(x: -2.5, y: 0, width: 5, height: 15), transform: nil), fur, shine: 0.2)
                ctx.setFillColor(c(0xf7b6c8)); ctx.fillEllipse(in: CGRect(x: -1, y: 2, width: 2, height: 10))
                ctx.restoreGState()
            }
            ctx.setFillColor(c(0xe0303a)); ctx.fillEllipse(in: CGRect(x: 42, y: 42, width: 2.6, height: 2.6))
            ctx.setFillColor(c(0xf48fb1)); ctx.fillEllipse(in: CGRect(x: 46.5, y: 39, width: 2, height: 1.6))
            stroke(ctx, CGPath(rect: CGRect(x: 58, y: 28, width: 0.01, height: 12), transform: nil), c(0x5a3a1a), 0.8)
            drawLantern(ctx, p(58, 22), 12, c(0xe0303a))
        }
        var f = FlyerArt(frames: [t], size: CGSize(width: 76, height: 62))
        f.bob = 5; f.bobSpeed = 1.5
        f.trailColors = [col(0xfffbe6), col(0xffe08a), col(0xffb347)]
        f.drop = p(10, -20)
        return f
    }

    static func butterflyFlyer() -> FlyerArt {
        let frames = [1.0, 0.35].map { o in tex("butterfly\(o)", 44, 36) { ctx in drawButterfly(ctx, p(22, 18), 40, open: CGFloat(o)) } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 44, height: 36))
        f.frameTime = 0.12; f.bob = 9; f.bobSpeed = 4
        f.trailColors = [col(0xfff3b0), col(0xffb627), col(0xe8590c)]
        f.drop = p(0, -10)
        return f
    }

    static func rainCloud() -> FlyerArt {
        let frames = [0, 1].map { i in tex("rainCloud\(i)", 76, 54) { ctx in
            for k in 0..<6 {
                let x = 12 + CGFloat(k) * 10 + (i == 0 ? 0 : 5)
                let y = CGFloat((k * 7 + i * 5) % 12) + 2
                let d = CGMutablePath(); d.move(to: p(x, y + 8)); d.addLine(to: p(x - 1.5, y))
                stroke(ctx, d, c(0x6fb6f0, 0.9), 1.6)
            }
            let cl = cloud(CGRect(x: 2, y: 18, width: 72, height: 34))
            shadow(ctx, blur: 3) { solid(ctx, cl, white) }
            vfill(ctx, cl, c(0xffffff), c(0xb9cde0))
            ctx.setFillColor(c(0x3b4a5a)); ctx.fillEllipse(in: CGRect(x: 30, y: 30, width: 3, height: 3)); ctx.fillEllipse(in: CGRect(x: 42, y: 30, width: 3, height: 3))
            let sm = CGMutablePath(); sm.addArc(center: p(37.5, 29), radius: 4, startAngle: .pi * 1.15, endAngle: .pi * 1.85, clockwise: false)
            stroke(ctx, sm, c(0x3b4a5a), 1)
        } }
        var f = FlyerArt(frames: frames, size: CGSize(width: 76, height: 54))
        f.frameTime = 0.16; f.bob = 4; f.bobSpeed = 1.5
        f.trailColors = [col(0xffffff), col(0xbfe3ff), col(0x6fb6f0)]
        f.glitterColor = col(0xbfe3ff)
        f.drop = p(0, -22)
        return f
    }

    // MARK: - Dock-clearing vehicles (same layout as the snowplow: 78×46, tool tip at 72,10)

    static func vehicle(_ key: String, tool: VehicleTool, body: UInt32, accent: UInt32, hat: UInt32, witchHat: Bool = false,
                        spray: UInt32 = 0xffffff, sprayRange: CGFloat = 0, beacon: UInt32? = 0xff9e1a) -> VehicleArt {
        let size = CGSize(width: Tex.plowSize.width, height: 56)
        let t = tex("vehicle-\(key)", size.width, size.height) { ctx in
            let bc = c(body)
            // roll bar with beacon base
            if beacon != nil {
                stroke(ctx, CGPath(rect: CGRect(x: 24, y: 24, width: 0.01, height: 16), transform: nil), c(0x555b66), 2)
                cylinder(ctx, CGPath(roundedRect: CGRect(x: 21, y: 39, width: 9, height: 4), cornerWidth: 1, cornerHeight: 1, transform: nil), c(0x555b66))
            }
            if tool == .blower {
                let tank = CGPath(roundedRect: CGRect(x: 6, y: 22, width: 14, height: 14), cornerWidth: 3, cornerHeight: 3, transform: nil)
                cylinder(ctx, tank, c(accent))
            }
            if tool == .mower {
                let bag = CGPath(roundedRect: CGRect(x: 2, y: 10, width: 16, height: 16), cornerWidth: 3, cornerHeight: 3, transform: nil)
                Tex.fill(ctx, bag) { ctx in ctx.setFillColor(c(0x5b6b4a)); ctx.fill(bag.boundingBox); ctx.setStrokeColor(c(0x46533a)); ctx.setLineWidth(0.6)
                    for k in stride(from: 2, through: 18, by: 3) as StrideThrough<CGFloat> { ctx.move(to: p(k, 10)); ctx.addLine(to: p(k, 26)) }; ctx.strokePath() }
            }
            // driver
            let torso = CGPath(roundedRect: CGRect(x: 30, y: 24, width: 12, height: 11), cornerWidth: 3, cornerHeight: 3, transform: nil)
            ball(ctx, torso, c(0x2f8a4a), shine: 0.3)
            ball(ctx, CGPath(ellipseIn: CGRect(x: 30, y: 33, width: 12, height: 11), transform: nil), c(0xf6c9a4), shine: 0.3)
            ctx.setFillColor(black); ctx.fillEllipse(in: CGRect(x: 38, y: 38, width: 1.6, height: 1.6))
            ctx.setFillColor(c(0xff907b))
            ctx.fillEllipse(in: CGRect(x: 34, y: 35, width: 3, height: 2))
            let scarf = CGPath(roundedRect: CGRect(x: 28, y: 31, width: 15, height: 4), cornerWidth: 2, cornerHeight: 2, transform: nil)
            vfill(ctx, scarf, light(c(accent), 0.35), c(accent))
            if witchHat {
                solid(ctx, CGPath(ellipseIn: CGRect(x: 27, y: 41, width: 18, height: 3.5), transform: nil), c(hat))
                let h = CGMutablePath(); h.move(to: p(30, 43)); h.addLine(to: p(42, 43)); h.addQuadCurve(to: p(28, 54), control: p(38, 52)); h.closeSubpath()
                solid(ctx, h, c(hat))
            } else {
                let h = CGMutablePath(); h.move(to: p(29, 41)); h.addLine(to: p(43, 41)); h.addQuadCurve(to: p(24, 50), control: p(38, 52)); h.closeSubpath()
                vfill(ctx, h, light(c(hat), 0.15), c(hat))
                ball(ctx, CGPath(ellipseIn: CGRect(x: 21.5, y: 47.5, width: 5, height: 5), transform: nil), white, shine: 0.1)
                ctx.setFillColor(white); ctx.fill(CGRect(x: 29, y: 40, width: 14, height: 2.4))
            }
            if tool == .blower {
                let tube = CGMutablePath(); tube.move(to: p(18, 30)); tube.addQuadCurve(to: p(70, 6), control: p(52, 34))
                stroke(ctx, tube, c(0x555b66), 4)
                stroke(ctx, tube, c(0x8a919e), 1.4)
                let arm = CGMutablePath(); arm.move(to: p(38, 30)); arm.addLine(to: p(48, 24))
                stroke(ctx, arm, c(0x2f8a4a), 3)
            }
            // chassis
            let ch = CGPath(roundedRect: CGRect(x: 10, y: 8, width: 50, height: 17), cornerWidth: 5, cornerHeight: 5, transform: nil)
            shadow(ctx, blur: 2) { solid(ctx, ch, bc) }
            Tex.fill(ctx, ch) { ctx in
                Tex.linear(ctx, p(0, 25), p(0, 8), [light(bc, 0.35), bc, dark(bc, 0.3)], [0, 0.45, 1])
                ctx.setFillColor(c(accent)); ctx.fill(CGRect(x: 10, y: 14, width: 50, height: 4))
            }
            ctx.setFillColor(c(0xfff3b0)); ctx.fillEllipse(in: CGRect(x: 54, y: 17, width: 5, height: 4))
            for x in [20.0, 50] as [CGFloat] {
                let w = CGPath(ellipseIn: CGRect(x: x - 7.5, y: 0, width: 15, height: 15), transform: nil)
                shadow(ctx, blur: 1.5) { solid(ctx, w, c(0x24262c)) }
                ball(ctx, w, c(0x30333a), shine: 0.2)
                ball(ctx, CGPath(ellipseIn: CGRect(x: x - 3.5, y: 4, width: 7, height: 7), transform: nil), c(0xb8bfca), shine: 0.5)
            }
            // tool
            switch tool {
            case .blade:
                let bl = CGMutablePath(); bl.move(to: p(62, 2)); bl.addQuadCurve(to: p(66, 26), control: p(74, 12)); bl.addLine(to: p(70, 26)); bl.addQuadCurve(to: p(66, 2), control: p(78, 12)); bl.closeSubpath()
                vfill(ctx, bl, c(0xdfe3ea), c(0x7d8594))
                stroke(ctx, CGPath(rect: CGRect(x: 58, y: 14, width: 6, height: 0.01), transform: nil), c(0x555b66), 2)
            case .brush:
                stroke(ctx, CGPath(rect: CGRect(x: 58, y: 16, width: 8, height: 0.01), transform: nil), c(0x555b66), 2.4)
            case .mower:
                let deck = CGPath(roundedRect: CGRect(x: 56, y: 1, width: 20, height: 10), cornerWidth: 3, cornerHeight: 3, transform: nil)
                cylinder(ctx, deck, c(accent))
                stroke(ctx, CGPath(rect: CGRect(x: 58, y: 1, width: 16, height: 0.01), transform: nil), c(0x30333a), 1.4)
            case .blower:
                ball(ctx, CGPath(ellipseIn: CGRect(x: 66, y: 2, width: 9, height: 8), transform: nil), c(0x555b66), shine: 0.3)
            }
            stroke(ctx, CGPath(rect: CGRect(x: 44, y: 25, width: 0.01, height: 12), transform: nil), c(0x555b66), 2)
        }
        var v = VehicleArt(texture: t, size: size, beacon: beacon == nil ? nil : p(25.5, 43),
                           toolTip: p(72, 10), exhaust: p(44, 38))
        if let b = beacon { v.beaconColor = col(b) }
        v.sprayColor = col(spray); v.sprayColorRange = sprayRange
        if tool == .brush { v.spinBrush = p(68, 9) }
        return v
    }

    static let brushTexture = tex("brushDisc", 22, 22) { ctx in
        let r = CGPath(ellipseIn: CGRect(x: 1, y: 1, width: 20, height: 20), transform: nil)
        solid(ctx, r, c(0x6b4a33))
        ctx.setStrokeColor(c(0xe0b25a)); ctx.setLineWidth(1.4); ctx.setLineCap(.round)
        for i in 0..<16 {
            let a = CGFloat(i) / 16 * 2 * .pi
            ctx.move(to: p(11 + cos(a) * 3, 11 + sin(a) * 3)); ctx.addLine(to: p(11 + cos(a) * 10, 11 + sin(a) * 10))
        }
        ctx.strokePath()
        ball(ctx, CGPath(ellipseIn: CGRect(x: 8, y: 8, width: 6, height: 6), transform: nil), c(0x8a919e))
    }

    static func snowplow() -> VehicleArt {
        VehicleArt(texture: Tex.snowplow, size: Tex.plowSize, beacon: Tex.plowBeacon, toolTip: Tex.plowBladeTip, exhaust: Tex.plowExhaust)
    }

    // MARK: - Build-up layers

    static func drift(_ s: DriftStyle, width: CGFloat, height: CGFloat, seed: UInt64) -> SKTexture {
        Tex.make(width, height + 6) { ctx in
            var rng = SeededRandom(seed: seed)
            let base: CGFloat = 4
            var pts: [CGPoint] = [p(0, base + 1)]
            var x: CGFloat = 0
            while x < width {
                x = min(width, x + CGFloat.random(in: 22...46, using: &rng))
                let edge = min(1, min(x, width - x) / 28)
                let y = base + (height * 0.72 + CGFloat.random(in: 0...(height * 0.28), using: &rng)) * edge
                pts.append(p(x, max(base + 1, y)))
            }
            let path = CGMutablePath()
            path.move(to: p(0, base)); path.addLine(to: pts[0])
            for i in 1..<pts.count {
                let a = pts[i - 1], b = pts[i]
                path.addCurve(to: b, control1: p(a.x + (b.x - a.x) * 0.45, a.y + 1.5), control2: p(a.x + (b.x - a.x) * 0.55, b.y + 1.5))
            }
            path.addLine(to: p(width, base)); path.closeSubpath()
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 3, color: s.shadow)
            ctx.setFillColor(s.mid); ctx.addPath(path); ctx.fillPath()
            ctx.restoreGState()
            Tex.fill(ctx, path) { ctx in
                if s.rainbow {
                    let cols = Art.holiColors.map { light(c($0), 0.15) }
                    Tex.linear(ctx, p(0, 0), p(min(width, 420), 0), cols + [cols[0]])
                    if width > 420 {
                        var x0: CGFloat = 420
                        while x0 < width { Tex.fill(ctx, CGPath(rect: CGRect(x: x0, y: 0, width: 420, height: height + 6), transform: nil)) { ctx in Tex.linear(ctx, p(x0, 0), p(x0 + 420, 0), cols + [cols[0]]) }; x0 += 420 }
                    }
                    Tex.linear(ctx, p(0, base + height), p(0, base), [c(0xffffff, 0.35), c(0xffffff, 0), c(0x000000, 0.15)])
                } else {
                    Tex.linear(ctx, p(0, base + height), p(0, base), [s.top, s.mid, s.bottom], [0, 0.55, 1])
                }
                if s.web {
                    ctx.setStrokeColor(Tex.rgb(1, 1, 1, 0.55)); ctx.setLineWidth(0.4)
                    var wx: CGFloat = 0
                    while wx < width {
                        let w = CGFloat.random(in: 20...36, using: &rng)
                        for k in 0..<4 { ctx.move(to: p(wx + w / 2, base + height)); ctx.addLine(to: p(wx + w * CGFloat(k) / 3, base)) }
                        for k in 1...3 { ctx.move(to: p(wx, base + CGFloat(k) * height / 4)); ctx.addQuadCurve(to: p(wx + w, base + CGFloat(k) * height / 4), control: p(wx + w / 2, base + CGFloat(k) * height / 4 - 2)) }
                        wx += w
                    }
                    ctx.strokePath()
                }
                let n = Int(width / 9 * s.speckleDensity)
                for _ in 0..<n {
                    let gx = CGFloat.random(in: 0...width, using: &rng)
                    let gy = CGFloat.random(in: base...(base + height), using: &rng)
                    ctx.setFillColor(s.speckles[Int.random(in: 0..<s.speckles.count, using: &rng)])
                    let sz = s.speckleSize * .random(in: 0.7...1.4, using: &rng)
                    ctx.fillEllipse(in: CGRect(x: gx, y: gy, width: sz * (s.grass ? 0.8 : 1.4), height: sz))
                }
            }
            if s.grass {
                for i in 1..<pts.count {
                    let a = pts[i - 1], b = pts[i]
                    var gx = a.x
                    while gx < b.x {
                        let u = (gx - a.x) / max(1, b.x - a.x)
                        let gy = a.y + (b.y - a.y) * u
                        let blade = CGMutablePath(); blade.move(to: p(gx, gy - 1.5))
                        blade.addLine(to: p(gx + .random(in: -1.2...1.2, using: &rng), gy + .random(in: 0.8...2.6, using: &rng)))
                        stroke(ctx, blade, s.top, 0.5)
                        gx += .random(in: 1.2...2.4, using: &rng)
                    }
                }
            }
        }
    }

    /// The mound the centerpiece stands on.
    static func mound(_ s: DriftStyle) -> SKTexture {
        tex("mound-\(s.key)", 220, 30) { ctx in
            let path = CGMutablePath()
            path.move(to: p(2, 4))
            path.addCurve(to: p(80, 18), control1: p(20, 14), control2: p(50, 19))
            path.addCurve(to: p(150, 20), control1: p(105, 17), control2: p(125, 23))
            path.addCurve(to: p(218, 4), control1: p(180, 17), control2: p(205, 12))
            path.closeSubpath()
            ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: -1), blur: 3, color: s.shadow)
            ctx.setFillColor(s.mid); ctx.addPath(path); ctx.fillPath(); ctx.restoreGState()
            Tex.fill(ctx, path) { ctx in
                if s.rainbow { Tex.linear(ctx, p(0, 0), p(220, 0), Art.holiColors.map { light(c($0), 0.15) }) }
                else { Tex.linear(ctx, p(0, 22), p(0, 3), [s.top, s.mid, s.bottom], [0, 0.5, 1]) }
                var rng = SeededRandom(seed: 4)
                for _ in 0..<Int(60 * s.speckleDensity) {
                    ctx.setFillColor(s.speckles[Int.random(in: 0..<s.speckles.count, using: &rng)])
                    let sz = s.speckleSize * 1.4
                    ctx.fillEllipse(in: CGRect(x: .random(in: 0...220, using: &rng), y: .random(in: 3...22, using: &rng), width: sz * 1.4, height: sz))
                }
            }
        }
    }
}
