import AppKit
import SpriteKit

/// The decoration that stands to the right of the Dock, one per theme.
extension Art {
    private typealias P = CGPoint
    private static func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
    private static func ns(_ v: UInt32, _ a: CGFloat) -> NSColor { NSColor(cgColor: c(v, a))! }
    static let coinItem = tex("coinItem", 30, 30) { ctx in drawCoin(ctx, CGPoint(x: 15, y: 13), 10) }
    private static func extra(_ t: SKTexture, _ w: CGFloat, _ h: CGFloat, _ x: CGFloat, _ y: CGFloat = 0, _ r: CGFloat = 0) -> (SKTexture, CGSize, CGFloat, CGFloat, CGFloat) {
        (t, CGSize(width: w, height: h), x, y, r)
    }

    // MARK: Christmas (the original tree)

    static func christmasTree() -> CenterpieceArt {
        var a = CenterpieceArt(texture: Tex.tree, size: Tex.treeSize)
        a.lights = Tex.treeLightPoints
        a.lightColors = [ns(0xffd973, 1), ns(0xff5959, 1), ns(0x73bfff, 1), ns(0xfff2cc, 1), ns(0x99ff99, 1)]
        a.topper = pt(75, 186); a.topperTexture = Tex.star; a.topperColor = ns(0xffd973, 1)
        let specs: [(CGFloat, CGFloat, CGFloat, Int, CGFloat)] = [(-50, 3, 1.05, 0, 0), (44, 2, 0.95, 2, 0), (-20, -1, 0.8, 3, -0.06), (24, -2, 0.72, 1, 0.08), (66, 0, 0.6, 4, 0)]
        a.extras = specs.map { (Tex.gift($0.3), CGSize(width: 30 * $0.2, height: 30 * $0.2), $0.0, $0.1, $0.4) }
        return a
    }

    // MARK: New Year: clock about to strike midnight

    static func newYearClock() -> CenterpieceArt {
        let now = Date(), cal = Calendar.current
        let year = cal.component(.year, from: now) + (cal.component(.month, from: now) == 12 ? 1 : 0)
        let size = CGSize(width: 150, height: 196)
        let center = pt(75, 128), r: CGFloat = 44
        let t = tex("nyClock\(year)", size.width, size.height) { ctx in
            let gold = c(0xe5b94e)
            // stand
            let plinth = CGPath(roundedRect: CGRect(x: 52, y: 0, width: 46, height: 12), cornerWidth: 3, cornerHeight: 3, transform: nil)
            shadow(ctx) { solid(ctx, plinth, dark(gold, 0.2)) }
            cylinder(ctx, plinth, dark(gold, 0.1))
            let pole = CGPath(rect: CGRect(x: 71, y: 10, width: 8, height: 80), transform: nil)
            cylinder(ctx, pole, c(0x2d2a40))
            for y in [26.0, 58] as [CGFloat] { cylinder(ctx, CGPath(roundedRect: CGRect(x: 67, y: y, width: 16, height: 6), cornerWidth: 3, cornerHeight: 3, transform: nil), gold) }
            // clock
            let ring = CGPath(ellipseIn: CGRect(x: center.x - r - 6, y: center.y - r - 6, width: 2 * r + 12, height: 2 * r + 12), transform: nil)
            shadow(ctx, blur: 4, dy: -2) { solid(ctx, ring, gold) }
            ball(ctx, ring, gold, shine: 0.55)
            let face = CGPath(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r), transform: nil)
            Tex.fill(ctx, face) { ctx in Tex.radial(ctx, pt(center.x - 10, center.y + 12), r * 1.3, [c(0xfffdf4), c(0xf6edd6), c(0xdccba0)], [0, 0.6, 1]) }
            for i in 0..<60 {
                let a = CGFloat(i) / 60 * 2 * .pi
                let long = i % 5 == 0
                let p = CGMutablePath()
                p.move(to: pt(center.x + cos(a) * r * (long ? 0.78 : 0.86), center.y + sin(a) * r * (long ? 0.78 : 0.86)))
                p.addLine(to: pt(center.x + cos(a) * r * 0.93, center.y + sin(a) * r * 0.93))
                stroke(ctx, p, c(0x2d2a40, long ? 1 : 0.5), long ? 2 : 0.7)
            }
            let hands: [(CGFloat, CGFloat, CGFloat)] = [(92, 0.5, 3.4), (102, 0.76, 2.2)]
            for (deg, len, w) in hands {
                let a = deg * .pi / 180, p = CGMutablePath()
                p.move(to: center); p.addLine(to: pt(center.x + cos(a) * r * len, center.y + sin(a) * r * len))
                stroke(ctx, p, c(0x2d2a40), w)
            }
            ball(ctx, CGPath(ellipseIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8), transform: nil), gold)
            // banner with the year
            let b = CGMutablePath()
            b.move(to: pt(18, 86)); b.addLine(to: pt(132, 86)); b.addLine(to: pt(124, 76)); b.addLine(to: pt(132, 66))
            b.addLine(to: pt(18, 66)); b.addLine(to: pt(26, 76)); b.closeSubpath()
            shadow(ctx, blur: 3) { solid(ctx, b, c(0xc8203a)) }
            vfill(ctx, b, c(0xe53a52), c(0xa3152b))
            text(ctx, "\(year)", at: pt(75, 76.5), size: 15, color: NSColor(cgColor: c(0xffe39a))!)
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = (0..<12).map { i in let ang = CGFloat(i) / 12 * 2 * .pi; return pt(center.x + cos(ang) * (r + 3), center.y + sin(ang) * (r + 3)) }
        a.lightColors = [ns(0xffe08a, 1), ns(0xffffff, 1)]
        a.lightSize = 22
        a.topper = pt(75, 184); a.topperTexture = Art.goldStar; a.topperSize = 24; a.topperColor = ns(0xffc94d, 1)
        a.extras = [extra(partyPopper, 30, 30, -52), extra(gift(0x2f5fd0, 0xe8e8f0), 28, 28, 48), extra(partyPopper, 26, 26, 72, 0, 0.4)]
        return a
    }

    // MARK: Winter: snowman

    static func snowman() -> CenterpieceArt {
        let size = CGSize(width: 130, height: 176)
        let t = tex("snowman", size.width, size.height) { ctx in
            let snow = c(0xffffff)
            func snowball(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) {
                let p = CGPath(ellipseIn: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r), transform: nil)
                shadow(ctx, blur: 3, dy: -1.5, alpha: 0.25) { solid(ctx, p, snow) }
                Tex.fill(ctx, p) { ctx in Tex.radial(ctx, pt(cx - r * 0.35, cy + r * 0.4), r * 1.7, [white, c(0xeef4fb), c(0xb9cbe2)], [0, 0.5, 1]) }
            }
            // stick arms behind the middle ball
            drawBranch(ctx, [pt(48, 86), pt(24, 104), pt(12, 118)], 2.6, c(0x5b3a22))
            drawBranch(ctx, [pt(20, 108), pt(10, 104)], 1.6, c(0x5b3a22))
            drawBranch(ctx, [pt(82, 86), pt(106, 106), pt(118, 116)], 2.6, c(0x5b3a22))
            drawBranch(ctx, [pt(110, 110), pt(116, 122)], 1.6, c(0x5b3a22))
            snowball(65, 34, 33); snowball(65, 86, 24); snowball(65, 124, 18)
            // buttons, eyes, smile
            for y in [96.0, 84, 72] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: 62, y: y - 3, width: 6, height: 6), transform: nil), c(0x2b2b33)) }
            for x in [58.0, 71] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: x - 2.5, y: 127, width: 5, height: 5), transform: nil), c(0x1f1f26)) }
            for i in 0..<5 {
                let a = CGFloat.pi * (1.2 + 0.15 * CGFloat(i))
                ctx.setFillColor(c(0x2b2b33)); ctx.fillEllipse(in: CGRect(x: 65 + cos(a) * 9 - 1.3, y: 122 + sin(a) * 7 - 1.3, width: 2.6, height: 2.6))
            }
            let nose = CGMutablePath(); nose.move(to: pt(64, 124)); nose.addLine(to: pt(84, 120)); nose.addLine(to: pt(64, 119)); nose.closeSubpath()
            vfill(ctx, nose, c(0xff9a3c), c(0xd96a10))
            // scarf
            let scarf = CGPath(roundedRect: CGRect(x: 46, y: 103, width: 38, height: 9), cornerWidth: 4, cornerHeight: 4, transform: nil)
            shadow(ctx) { solid(ctx, scarf, c(0xd32f3a)) }
            cylinder(ctx, scarf, c(0xd32f3a))
            let tail = CGPath(roundedRect: CGRect(x: 72, y: 78, width: 10, height: 28), cornerWidth: 3, cornerHeight: 3, transform: nil)
            cylinder(ctx, tail, c(0xc1272f))
            ctx.setFillColor(c(0xffffff, 0.8)); ctx.fill(CGRect(x: 72, y: 84, width: 10, height: 2.5)); ctx.fill(CGRect(x: 72, y: 90, width: 10, height: 2.5))
            // top hat
            let brim = CGPath(ellipseIn: CGRect(x: 44, y: 136, width: 42, height: 8), transform: nil)
            shadow(ctx) { solid(ctx, brim, c(0x22222b)) }
            let crown = CGPath(roundedRect: CGRect(x: 51, y: 140, width: 28, height: 28), cornerWidth: 2, cornerHeight: 2, transform: nil)
            cylinder(ctx, crown, c(0x2a2a35))
            ctx.setFillColor(c(0xd32f3a)); ctx.fill(CGRect(x: 51, y: 143, width: 28, height: 5))
            ball(ctx, brim, c(0x2a2a35), shine: 0.25)
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(14, 60), pt(116, 132), pt(26, 150), pt(110, 46), pt(104, 160)]
        a.lightColors = [ns(0xe8f4ff, 1), ns(0xbfe0ff, 1)]
        a.lightSize = 22
        a.extras = [extra(mitten(0xd32f3a), 26, 26, -46), extra(gift(0x2f6fd0, 0xeef2f8), 26, 26, 50), extra(mitten(0x2f8a4a), 22, 22, 68, 0, 0.3)]
        return a
    }

    // MARK: Lunar New Year: plum blossom tree with lanterns

    static func plumTree() -> CenterpieceArt {
        let size = CGSize(width: 170, height: 186)
        let lanterns: [(CGFloat, CGFloat, CGFloat)] = [(36, 104, 22), (128, 116, 22), (64, 76, 18), (108, 70, 18), (92, 140, 16)]
        let t = tex("plumTree", size.width, size.height) { ctx in
            let bark = c(0x4a2c1c)
            // rock base
            let rock = CGMutablePath()
            rock.move(to: pt(52, 0)); rock.addQuadCurve(to: pt(118, 0), control: pt(85, 26)); rock.closeSubpath()
            vfill(ctx, rock, c(0x8a8f99), c(0x5b606b))
            let branches: [[CGPoint]] = [
                [pt(85, 4), pt(80, 50), pt(88, 92), pt(84, 130), pt(94, 170)],
                [pt(82, 60), pt(54, 92), pt(30, 120), pt(14, 128)],
                [pt(86, 88), pt(120, 112), pt(146, 134), pt(160, 140)],
                [pt(84, 120), pt(62, 150), pt(48, 168)],
                [pt(88, 140), pt(118, 160), pt(136, 176)],
                [pt(60, 90), pt(64, 108), pt(58, 124)],
                [pt(118, 110), pt(114, 92)],
            ]
            for (i, b) in branches.enumerated() { drawBranch(ctx, b, i == 0 ? 8 : (i < 3 ? 4.5 : 2.6), bark) }
            // lantern strings
            for (x, y, w) in lanterns { stroke(ctx, CGPath(rect: CGRect(x: x, y: y, width: 0.01, height: w * 0.6 + 10), transform: nil), c(0x3a2414), 0.6) }
            // blossoms along the branches
            var rng = SeededRandom(seed: 88)
            for b in branches {
                for i in 1..<b.count {
                    let a = b[i - 1], z = b[i]
                    for k in 0..<3 {
                        let f = CGFloat(k + 1) / 3.5
                        let q = pt(a.x + (z.x - a.x) * f + .random(in: -6...6, using: &rng), a.y + (z.y - a.y) * f + .random(in: -5...6, using: &rng))
                        let col: UInt32 = [0xf7a3c0, 0xfbc6d6, 0xe8708f][Int.random(in: 0..<3, using: &rng)]
                        drawFlower(ctx, q, .random(in: 4...6.5, using: &rng), c(col), center: c(0xf7d046), rotation: .random(in: 0...1, using: &rng))
                    }
                }
            }
            for (x, y, w) in lanterns { drawLantern(ctx, pt(x, y), w) }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = lanterns.map { pt($0.0, $0.1) }
        a.lightColors = [ns(0xff8a4d, 1), ns(0xffb15a, 1)]
        a.lightSize = 34
        a.extras = [extra(mandarin, 24, 22, -58), extra(redEnvelope, 26, 26, 52, 0, 0.1), extra(mandarin, 22, 20, -38, 0, 0.2), extra(redEnvelope, 22, 22, 72, 0, -0.2)]
        return a
    }

    // MARK: Valentine's: rose heart topiary

    static func heartTopiary() -> CenterpieceArt {
        let size = CGSize(width: 140, height: 186)
        let hc = pt(70, 124)
        let t = tex("heartTopiary", size.width, size.height) { ctx in
            drawBranch(ctx, [pt(70, 40), pt(70, 90)], 5, c(0x6b4226))
            drawPot(ctx, CGRect(x: 44, y: 0, width: 52, height: 42), c(0xf3d7d3), rim: c(0xe8a8b6))
            drawHeart(ctx, pt(70, 24), 12, c(0xe0284f))
            let h = heart(hc, 112)
            shadow(ctx, blur: 4, dy: -2) { solid(ctx, h, c(0x2f6b3a)) }
            Tex.fill(ctx, h) { ctx in
                ctx.setFillColor(c(0x2f6b3a)); ctx.addPath(h); ctx.fillPath()
                var rng = SeededRandom(seed: 14)
                for _ in 0..<70 {
                    let q = pt(.random(in: 10...130, using: &rng), .random(in: 70...180, using: &rng))
                    let rr = CGFloat.random(in: 6...9, using: &rng)
                    let col: UInt32 = [0xd81b45, 0xe8436a, 0xb3123a, 0xf06d8e][Int.random(in: 0..<4, using: &rng)]
                    let rose = CGPath(ellipseIn: CGRect(x: q.x - rr, y: q.y - rr, width: 2 * rr, height: 2 * rr), transform: nil)
                    ball(ctx, rose, c(col), shine: 0.35)
                    let sp = CGMutablePath()
                    sp.addArc(center: q, radius: rr * 0.55, startAngle: 0, endAngle: 4, clockwise: false)
                    sp.addArc(center: q, radius: rr * 0.28, startAngle: 4, endAngle: 8, clockwise: false)
                    stroke(ctx, sp, dark(c(col), 0.35), 0.9)
                }
            }
            // bow where the stem meets the heart
            for s: CGFloat in [-1, 1] {
                let loop = CGPath(ellipseIn: CGRect(x: 70 + (s > 0 ? 1 : -13), y: 64, width: 12, height: 8), transform: nil)
                ball(ctx, loop, c(0xf48fb1))
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(40, 150), pt(100, 150), pt(70, 135), pt(50, 115), pt(90, 112), pt(70, 92), pt(30, 128), pt(110, 130), pt(70, 160)]
        a.lightColors = [ns(0xffd6e2, 1), ns(0xffffff, 1)]
        a.lightSize = 22
        a.topper = pt(70, 130); a.topperColor = ns(0xff7fa8, 1); a.rays = false; a.topperSize = 0
        a.extras = [extra(loveLetter, 28, 28, -50), extra(gift(0xe0284f, 0xf7d27a), 28, 28, 50), extra(gift(0xf7b3c8, 0xffffff), 22, 22, 72, 0, 0.1)]
        return a
    }

    // MARK: St Patrick's: pot of gold under a rainbow

    static func potOfGold() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 130)
        let t = tex("potOfGold", size.width, size.height) { ctx in
            let rc = pt(82, 28)
            let bands: [UInt32] = [0xe53935, 0xfb8c00, 0xfdd835, 0x43a047, 0x1e88e5, 0x8e24aa]
            for (i, col) in bands.enumerated() {
                let ro = 76 - CGFloat(i) * 7
                let p = CGMutablePath()
                p.addArc(center: rc, radius: ro, startAngle: 0, endAngle: .pi, clockwise: false)
                p.addArc(center: rc, radius: ro - 7, startAngle: .pi, endAngle: 0, clockwise: true)
                p.closeSubpath()
                solid(ctx, p, c(col, 0.92))
            }
            // cloud at the far end
            let cl = cloud(CGRect(x: -2, y: 14, width: 46, height: 34))
            shadow(ctx, blur: 3) { solid(ctx, cl, white) }
            vfill(ctx, cl, white, c(0xdde6f2))
            // cauldron
            let pot = CGPath(ellipseIn: CGRect(x: 118, y: 2, width: 54, height: 44), transform: nil)
            shadow(ctx, blur: 3, dy: -1.5) { solid(ctx, pot, c(0x22232a)) }
            ball(ctx, pot, c(0x33343d), shine: 0.3)
            var rng = SeededRandom(seed: 5)
            for i in 0..<22 {
                let row = CGFloat(i / 7)
                let q = pt(124 + CGFloat(i % 7) * 7 + row * 3 + .random(in: -2...2, using: &rng), 40 + row * 5 + .random(in: -1...2, using: &rng))
                drawCoin(ctx, q, 4.6, mark: false)
            }
            let rim = CGPath(roundedRect: CGRect(x: 116, y: 36, width: 58, height: 7), cornerWidth: 3.5, cornerHeight: 3.5, transform: nil)
            cylinder(ctx, rim, c(0x3d3e48))
            for x in [128.0, 160] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: x - 4, y: 0, width: 8, height: 6), transform: nil), c(0x22232a)) }
            drawShamrock(ctx, pt(110, 14), 18)
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(130, 46), pt(146, 52), pt(160, 46), pt(138, 56), pt(152, 44)]
        a.lightColors = [ns(0xffe680, 1), ns(0xffffff, 1)]
        a.lightSize = 18
        a.topper = pt(145, 50); a.topperColor = ns(0xffd54a, 1); a.topperSize = 0
        a.extras = [extra(coinItem, 20, 20, 46), extra(shamrock, 24, 24, -64), extra(coinItem, 16, 16, 66, 0, 0.3)]
        return a
    }

    // MARK: Holi: bowls of coloured powder

    static let holiColors: [UInt32] = [0xff3d8b, 0xffd23f, 0x3ecf6e, 0x3d7bff, 0xff7a1a, 0xa64dff]

    static func holiBowls() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 92)
        let bowls: [(CGFloat, CGFloat, UInt32)] = [(46, 34, 0xff3d8b), (88, 38, 0xffd23f), (130, 34, 0x3ecf6e), (66, 6, 0x3d7bff), (110, 6, 0xff7a1a)]
        let t = tex("holiBowls", size.width, size.height) { ctx in
            var rng = SeededRandom(seed: 3)
            // spilled powder
            for _ in 0..<26 {
                let col = holiColors[Int.random(in: 0..<holiColors.count, using: &rng)]
                let q = pt(.random(in: 8...168, using: &rng), .random(in: 0...12, using: &rng))
                Tex.radial(ctx, q, .random(in: 6...14, using: &rng), [c(col, 0.75), c(col, 0)], [0, 1])
            }
            for (x, y, col) in bowls {
                // powder heap
                let heap = CGMutablePath()
                heap.move(to: pt(x - 19, y + 14)); heap.addQuadCurve(to: pt(x + 19, y + 14), control: pt(x, y + 44)); heap.closeSubpath()
                ball(ctx, heap, c(col), shine: 0.3)
                Tex.fill(ctx, heap) { ctx in
                    for _ in 0..<40 {
                        ctx.setFillColor(light(c(col), .random(in: 0...0.4, using: &rng)).copy(alpha: 0.7)!)
                        ctx.fillEllipse(in: CGRect(x: x + .random(in: -18...18, using: &rng), y: y + .random(in: 14...34, using: &rng), width: 1.2, height: 1.2))
                    }
                }
                // brass bowl
                let bowl = CGMutablePath()
                bowl.move(to: pt(x - 22, y + 16)); bowl.addQuadCurve(to: pt(x + 22, y + 16), control: pt(x, y - 10)); bowl.closeSubpath()
                shadow(ctx, blur: 2) { solid(ctx, bowl, c(0xc9962e)) }
                Tex.fill(ctx, bowl) { ctx in Tex.linear(ctx, pt(x - 22, 0), pt(x + 22, 0), [c(0xf2cf6b), c(0xd9a640), c(0x9a6c1c)], [0, 0.4, 1]) }
                stroke(ctx, CGPath(ellipseIn: CGRect(x: x - 22, y: y + 13.5, width: 44, height: 5), transform: nil), c(0xf5d982), 1.2)
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = bowls.map { pt($0.0, $0.1 + 34) }
        a.lightColors = bowls.map { ns($0.2, 1) }
        a.lightSize = 26
        a.extras = [extra(waterBalloon(0x3d7bff), 22, 22, -70), extra(waterBalloon(0xff3d8b), 20, 20, 74)]
        return a
    }

    // MARK: Easter: egg tree in a basket

    static func eggTree() -> CenterpieceArt {
        let size = CGSize(width: 156, height: 180)
        let eggs: [(CGFloat, CGFloat)] = [(30, 112), (60, 92), (122, 120), (98, 86), (48, 146), (108, 150), (80, 126)]
        let t = tex("eggTree", size.width, size.height) { ctx in
            let twigs: [[CGPoint]] = [
                [pt(78, 30), pt(76, 90), pt(80, 150), pt(78, 176)],
                [pt(77, 70), pt(50, 100), pt(26, 124)],
                [pt(79, 80), pt(110, 104), pt(132, 132)],
                [pt(78, 110), pt(52, 140), pt(40, 162)],
                [pt(80, 120), pt(106, 142), pt(118, 166)],
                [pt(76, 60), pt(58, 76)],
                [pt(80, 64), pt(100, 72)],
            ]
            for (i, tw) in twigs.enumerated() { drawBranch(ctx, tw, i == 0 ? 4 : 2.2, c(0x6b4a33)) }
            var rng = SeededRandom(seed: 9)
            for tw in twigs { for p in tw.dropFirst() { ctx.saveGState(); ctx.translateBy(x: p.x, y: p.y); ctx.rotate(by: .random(in: 0...6, using: &rng)); vfill(ctx, leafShape(7, 2.4), c(0x8bd06a), c(0x4f9a3a)); ctx.restoreGState() } }
            for (i, e) in eggs.enumerated() {
                stroke(ctx, CGPath(rect: CGRect(x: e.0, y: e.1 + 6, width: 0.01, height: 10), transform: nil), c(0xf2a9c4), 0.7)
                let pals: [(UInt32, UInt32)] = [(0xf7a8c4, 0xffffff), (0x9fd8f2, 0xf7d46b), (0xc8e6a0, 0xf28cb1), (0xf9e07f, 0x8fb8f0), (0xc9a8f0, 0xfff3c4), (0xf6b98a, 0x7cc8a8)]
                let p = pals[i % pals.count]
                drawEgg(ctx, CGRect(x: e.0 - 6, y: e.1 - 9, width: 12, height: 16), c(p.0), c(p.1), style: i)
            }
            // woven basket
            let basket = CGMutablePath()
            basket.move(to: pt(44, 38)); basket.addLine(to: pt(52, 0)); basket.addLine(to: pt(104, 0)); basket.addLine(to: pt(112, 38)); basket.closeSubpath()
            shadow(ctx, blur: 3) { solid(ctx, basket, c(0xc08a4c)) }
            Tex.fill(ctx, basket) { ctx in
                cylinder(ctx, basket, c(0xc79354))
                ctx.setStrokeColor(c(0x8a5a2a, 0.7)); ctx.setLineWidth(1)
                for y in stride(from: 4, through: 38, by: 5) as StrideThrough<CGFloat> { ctx.move(to: pt(40, y)); ctx.addLine(to: pt(116, y)) }
                for x in stride(from: 46, through: 112, by: 6) as StrideThrough<CGFloat> { ctx.move(to: pt(x, 0)); ctx.addLine(to: pt(x + 2, 40)) }
                ctx.strokePath()
            }
            // grass tuft
            for i in 0..<34 {
                let x = 46 + CGFloat(i) * 1.9
                let g = CGMutablePath(); g.move(to: pt(x, 36)); g.addQuadCurve(to: pt(x + .random(in: -4...4, using: &rng), 44 + .random(in: 0...8, using: &rng)), control: pt(x, 42))
                stroke(ctx, g, c([0x6cc24a, 0x8fd65e, 0x4caf50][i % 3]), 1.4)
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = eggs.map { pt($0.0, $0.1) }
        a.lightColors = [ns(0xffe3f0, 1), ns(0xe3f4ff, 1), ns(0xfff7d6, 1)]
        a.lightSize = 22
        a.extras = [extra(eggItem(1), 22, 22, -48), extra(chick, 26, 24, 50), extra(eggItem(4), 20, 20, 70, 0, 0.3), extra(eggItem(2), 18, 18, -66, 0, -0.3)]
        return a
    }

    // MARK: Spring: tulips in a pot

    static let wateringCan = tex("wateringCan", 40, 30) { ctx in
        let body = CGPath(roundedRect: CGRect(x: 8, y: 2, width: 20, height: 18), cornerWidth: 3, cornerHeight: 3, transform: nil)
        shadow(ctx) { solid(ctx, body, c(0x5fa8d3)) }
        cylinder(ctx, body, c(0x5fa8d3))
        let spout = CGMutablePath(); spout.move(to: pt(27, 6)); spout.addLine(to: pt(37, 20)); spout.addLine(to: pt(38, 18)); spout.addLine(to: pt(28, 11)); spout.closeSubpath()
        solid(ctx, spout, c(0x4d93bd))
        stroke(ctx, CGPath(ellipseIn: CGRect(x: 11, y: 14, width: 14, height: 14), transform: nil), c(0x4d93bd), 2)
    }

    static func tulips() -> CenterpieceArt {
        let size = CGSize(width: 146, height: 172)
        let heads: [(CGFloat, CGFloat, UInt32)] = [(40, 120, 0xe8364d), (60, 150, 0xffcc33), (80, 160, 0xf28cb8), (100, 140, 0x9b6bd6), (118, 116, 0xff8a33), (72, 128, 0xffffff)]
        let t = tex("tulips", size.width, size.height) { ctx in
            for (x, y, _) in heads {
                let s = CGMutablePath(); s.move(to: pt(73, 44)); s.addQuadCurve(to: pt(x, y - 8), control: pt((x + 73) / 2, 70))
                stroke(ctx, s, c(0x3f9a45), 2.6)
            }
            for (i, side) in [(-1.0), 1, -0.5, 0.6].enumerated() {
                ctx.saveGState(); ctx.translateBy(x: 73, y: 44); ctx.rotate(by: .pi / 2 - CGFloat(side) * 0.55)
                vfill(ctx, leafShape(CGFloat(56 + i * 6), 8), c(0x6cc24a), c(0x2e7d32)); ctx.restoreGState()
            }
            for (x, y, col) in heads {
                let cup = CGMutablePath()
                cup.move(to: pt(x - 11, y + 10))
                cup.addQuadCurve(to: pt(x, y - 10), control: pt(x - 12, y - 8))
                cup.addQuadCurve(to: pt(x + 11, y + 10), control: pt(x + 12, y - 8))
                cup.addLine(to: pt(x + 5, y + 4)); cup.addLine(to: pt(x, y + 12)); cup.addLine(to: pt(x - 5, y + 4)); cup.closeSubpath()
                shadow(ctx, blur: 1.5) { solid(ctx, cup, c(col)) }
                ball(ctx, cup, c(col), shine: 0.45)
                let mid = CGMutablePath(); mid.move(to: pt(x, y - 8)); mid.addLine(to: pt(x, y + 9))
                stroke(ctx, mid, dark(c(col), 0.2).copy(alpha: 0.5)!, 0.8)
            }
            drawPot(ctx, CGRect(x: 46, y: 0, width: 54, height: 46))
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = heads.map { pt($0.0, $0.1 + 2) }
        a.lightColors = [ns(0xfff6c8, 1)]
        a.lightSize = 16
        a.extras = [extra(wateringCan, 40, 30, -58), extra(seedPacket(0xe8364d), 22, 22, 50, 0, 0.1), extra(seedPacket(0x9b6bd6), 20, 20, 70, 0, -0.15)]
        return a
    }

    // MARK: Summer: beach umbrella and sandcastle

    static let beachBall = tex("beachBall", 30, 30) { ctx in
        let r = CGRect(x: 3, y: 2, width: 24, height: 24), p = CGPath(ellipseIn: r, transform: nil)
        shadow(ctx) { solid(ctx, p, white) }
        Tex.fill(ctx, p) { ctx in
            let cols: [UInt32] = [0xe53935, 0xffffff, 0x1e88e5, 0xffffff, 0xfdd835, 0xffffff]
            for (i, col) in cols.enumerated() {
                let a0 = CGFloat(i) / 6 * 2 * .pi, a1 = CGFloat(i + 1) / 6 * 2 * .pi
                let s = CGMutablePath(); s.move(to: pt(15, 14)); s.addArc(center: pt(15, 14), radius: 14, startAngle: a0, endAngle: a1, clockwise: false); s.closeSubpath()
                solid(ctx, s, c(col))
            }
            Tex.radial(ctx, pt(10, 20), 20, [c(0xffffff, 0.5), c(0xffffff, 0), c(0x000000, 0.25)], [0, 0.5, 1])
        }
    }

    static func beach() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 170)
        let t = tex("beach", size.width, size.height) { ctx in
            // umbrella pole and canopy
            let pole = CGMutablePath(); pole.move(to: pt(58, 0)); pole.addLine(to: pt(66, 140))
            stroke(ctx, pole, c(0xe8e2d0), 3)
            let cc = pt(66, 138), w: CGFloat = 132, h: CGFloat = 46
            let canopy = CGMutablePath()
            canopy.move(to: pt(cc.x - w / 2, cc.y - 4))
            canopy.addQuadCurve(to: pt(cc.x + w / 2, cc.y - 4), control: pt(cc.x, cc.y + h * 1.6))
            let n = 6
            for i in (0..<n).reversed() {
                let x0 = cc.x - w / 2 + w * CGFloat(i + 1) / CGFloat(n), x1 = cc.x - w / 2 + w * CGFloat(i) / CGFloat(n)
                canopy.addQuadCurve(to: pt(x1, cc.y - 4), control: pt((x0 + x1) / 2, cc.y + 4))
            }
            canopy.closeSubpath()
            shadow(ctx, blur: 4, dy: -2) { solid(ctx, canopy, c(0xffffff)) }
            Tex.fill(ctx, canopy) { ctx in
                for i in 0..<n {
                    let x0 = cc.x - w / 2 + w * CGFloat(i) / CGFloat(n), x1 = x0 + w / CGFloat(n)
                    let s = CGMutablePath(); s.move(to: pt(cc.x, cc.y + h)); s.addLine(to: pt(x0 - 6, cc.y - 10)); s.addLine(to: pt(x1 - 6, cc.y - 10)); s.closeSubpath()
                    solid(ctx, s, c(i % 2 == 0 ? 0x1fa3b8 : 0xfff6e6))
                }
                Tex.linear(ctx, pt(0, cc.y + h), pt(0, cc.y - 6), [c(0xffffff, 0.25), c(0x000000, 0.15)])
            }
            ball(ctx, CGPath(ellipseIn: CGRect(x: cc.x - 3 + 4, y: cc.y + h * 0.78, width: 6, height: 6), transform: nil), c(0xfff6e6))
            // sandcastle
            let sand = c(0xe9c98a)
            func tower(_ x: CGFloat, _ wt: CGFloat, _ ht: CGFloat) {
                let body = CGPath(rect: CGRect(x: x, y: 0, width: wt, height: ht), transform: nil)
                cylinder(ctx, body, sand)
                for k in 0..<3 { ctx.setFillColor(sand); ctx.fill(CGRect(x: x + CGFloat(k) * wt / 2.5, y: ht, width: wt / 5, height: 4)) }
                ctx.setFillColor(dark(sand, 0.4)); ctx.fill(CGRect(x: x + wt / 2 - 2, y: ht * 0.5, width: 4, height: 6))
            }
            shadow(ctx, blur: 2) { solid(ctx, CGPath(rect: CGRect(x: 104, y: 0, width: 64, height: 26), transform: nil), sand) }
            tower(104, 64, 26); tower(108, 16, 46); tower(146, 16, 46); tower(126, 18, 60)
            stroke(ctx, CGPath(rect: CGRect(x: 135, y: 64, width: 0.01, height: 16), transform: nil), c(0x5a4630), 1)
            let flag = CGMutablePath(); flag.move(to: pt(135, 80)); flag.addLine(to: pt(147, 76)); flag.addLine(to: pt(135, 72)); flag.closeSubpath()
            solid(ctx, flag, c(0xe53935))
            ctx.setFillColor(dark(sand, 0.4)); ctx.fill(CGRect(x: 131, y: 0, width: 8, height: 12))
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.topper = pt(66, 176); a.topperColor = ns(0xffe066, 1); a.topperSize = 0; a.rays = false; a.topperHalo = false
        a.extras = [extra(beachBall, 26, 26, -62), extra(iceCream(0xf7a8c4), 20, 22, 74, 0, 0.6)]
        return a
    }

    // MARK: Mid-Autumn: moon, table and mooncakes

    static func moonTable() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 176)
        let moonC = pt(96, 118)
        let t = tex("moonTable", size.width, size.height) { ctx in
            glow(ctx, moonC, 58, c(0xfff1b8), 0.5)
            let moon = CGPath(ellipseIn: CGRect(x: moonC.x - 50, y: moonC.y - 50, width: 100, height: 100), transform: nil)
            Tex.fill(ctx, moon) { ctx in
                Tex.radial(ctx, pt(moonC.x - 14, moonC.y + 16), 70, [c(0xfffbe6), c(0xfbe7a6), c(0xe9c76f)], [0, 0.55, 1])
                for (x, y, r) in [(-18.0, 14.0, 9.0), (16, -10, 12), (8, 22, 5), (-24, -18, 6)] as [(CGFloat, CGFloat, CGFloat)] {
                    ctx.setFillColor(c(0xd9b25a, 0.35)); ctx.fillEllipse(in: CGRect(x: moonC.x + x - r, y: moonC.y + y - r, width: 2 * r, height: 2 * r))
                }
            }
            // low table
            let top = CGPath(roundedRect: CGRect(x: 26, y: 38, width: 136, height: 9), cornerWidth: 2, cornerHeight: 2, transform: nil)
            for x in [36.0, 146] as [CGFloat] { cylinder(ctx, CGPath(rect: CGRect(x: x, y: 0, width: 7, height: 40), transform: nil), c(0x6a3418)) }
            shadow(ctx, blur: 3) { solid(ctx, top, c(0x7c3d1c)) }
            vfill(ctx, top, c(0x9a5229), c(0x5e2c12))
            // plate with mooncakes
            let plate = CGPath(ellipseIn: CGRect(x: 54, y: 44, width: 60, height: 12), transform: nil)
            shadow(ctx) { solid(ctx, plate, c(0xf4f4f4)) }
            ball(ctx, plate, c(0xf6f2ea), shine: 0.2)
            stroke(ctx, CGPath(ellipseIn: CGRect(x: 58, y: 46, width: 52, height: 8), transform: nil), c(0x3d6fb3), 0.8)
            for (x, y) in [(62.0, 50.0), (86, 50), (74, 62)] as [(CGFloat, CGFloat)] {
                let side = CGPath(roundedRect: CGRect(x: x, y: y, width: 20, height: 10), cornerWidth: 3, cornerHeight: 3, transform: nil)
                cylinder(ctx, side, c(0xc47a35))
                let tp = CGPath(ellipseIn: CGRect(x: x, y: y + 5, width: 20, height: 9), transform: nil)
                ball(ctx, tp, c(0xd99448), shine: 0.3)
                stroke(ctx, CGPath(ellipseIn: CGRect(x: x + 4, y: y + 7, width: 12, height: 5), transform: nil), c(0xa85e22), 0.7)
            }
            // teapot
            let pot = CGPath(ellipseIn: CGRect(x: 122, y: 46, width: 26, height: 20), transform: nil)
            shadow(ctx) { solid(ctx, pot, c(0x2f7a6b)) }
            ball(ctx, pot, c(0x3a8f7d), shine: 0.4)
            let sp = CGMutablePath(); sp.move(to: pt(124, 54)); sp.addQuadCurve(to: pt(112, 62), control: pt(116, 52))
            stroke(ctx, sp, c(0x2f7a6b), 3)
            stroke(ctx, CGPath(ellipseIn: CGRect(x: 144, y: 50, width: 9, height: 11), transform: nil), c(0x2f7a6b), 2)
            ball(ctx, CGPath(ellipseIn: CGRect(x: 132, y: 64, width: 6, height: 5), transform: nil), c(0x2f7a6b))
            // rabbit lantern on the ground
            let body = CGPath(ellipseIn: CGRect(x: 2, y: 4, width: 30, height: 22), transform: nil)
            glow(ctx, pt(17, 16), 26, c(0xffd27a), 0.4)
            ball(ctx, body, c(0xfff8ef), shine: 0.2)
            for x in [20.0, 25] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: x, y: 22, width: 5, height: 16), transform: nil), c(0xfff2e6), shine: 0.2) }
            ctx.setFillColor(c(0xe0303a)); ctx.fillEllipse(in: CGRect(x: 25, y: 16, width: 3, height: 3))
            stroke(ctx, CGPath(rect: CGRect(x: 5, y: 12, width: 22, height: 0.01), transform: nil), c(0xe0303a, 0.7), 1)
            for x in [8.0, 24] as [CGFloat] { ball(ctx, CGPath(ellipseIn: CGRect(x: x, y: 0, width: 6, height: 6), transform: nil), c(0xc9302c)) }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(17, 16), pt(60, 120), pt(130, 150), pt(140, 96)]
        a.lightColors = [ns(0xffd27a, 1), ns(0xfff4cc, 1)]
        a.lightSize = 24
        a.topper = moonC; a.topperColor = ns(0xfff1b8, 1); a.topperSize = 0; a.rays = false
        a.extras = [extra(mooncake, 24, 24, -74), extra(mooncake, 20, 20, 78, 0, 0.1)]
        return a
    }

    // MARK: Autumn: tree in fall colours

    static func autumnTree(leaves: [UInt32] = [0xe8590c, 0xf59f00, 0xc92a2a, 0xf76707, 0xfab005], key: String = "autumnTree") -> CenterpieceArt {
        let size = CGSize(width: 166, height: 186)
        let t = tex(key, size.width, size.height) { ctx in
            var rng = SeededRandom(seed: 21)
            // leaf pile
            for _ in 0..<40 {
                let q = pt(.random(in: 20...146, using: &rng), .random(in: 0...12, using: &rng))
                ctx.saveGState(); ctx.translateBy(x: q.x, y: q.y); ctx.rotate(by: .random(in: 0...6, using: &rng))
                let col = c(leaves[Int.random(in: 0..<leaves.count, using: &rng)])
                vfill(ctx, leafShape(10, 3.5), light(col, 0.1), dark(col, 0.2)); ctx.restoreGState()
            }
            drawBranch(ctx, [pt(83, 4), pt(80, 60), pt(84, 100)], 12, c(0x5b3a22))
            drawBranch(ctx, [pt(82, 70), pt(56, 100), pt(40, 120)], 5, c(0x5b3a22))
            drawBranch(ctx, [pt(83, 80), pt(112, 106), pt(126, 124)], 5, c(0x5b3a22))
            let blobs: [(CGFloat, CGFloat, CGFloat)] = [(83, 140, 40), (48, 124, 30), (118, 126, 32), (64, 160, 30), (104, 160, 30), (82, 108, 28), (36, 100, 20), (130, 100, 20)]
            for (x, y, r) in blobs {
                let col = c(leaves[Int.random(in: 0..<leaves.count, using: &rng)])
                let p = CGPath(ellipseIn: CGRect(x: x - r, y: y - r * 0.85, width: 2 * r, height: 1.7 * r), transform: nil)
                shadow(ctx, blur: 3, dy: -1.5, alpha: 0.25) { solid(ctx, p, col) }
                ball(ctx, p, col, shine: 0.35)
                Tex.fill(ctx, p) { ctx in
                    for _ in 0..<26 {
                        let q = pt(x + .random(in: -r...r, using: &rng), y + .random(in: -r...r, using: &rng))
                        ctx.saveGState(); ctx.translateBy(x: q.x, y: q.y); ctx.rotate(by: .random(in: 0...6, using: &rng))
                        solid(ctx, leafShape(8, 3), c(leaves[Int.random(in: 0..<leaves.count, using: &rng)], 0.85)); ctx.restoreGState()
                    }
                }
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.extras = [extra(acorn, 22, 22, -56), extra(miniPumpkin, 30, 28, 54), extra(acorn, 18, 18, 76, 0, 0.4)]
        return a
    }

    // MARK: Halloween: jack-o'-lanterns and a black cat

    static func jackOLanterns() -> CenterpieceArt {
        let size = CGSize(width: 160, height: 132)
        let t = tex("jackOLanterns", size.width, size.height) { ctx in
            // cat
            let cat = CGMutablePath()
            cat.addEllipse(in: CGRect(x: 118, y: 0, width: 30, height: 40))
            cat.addEllipse(in: CGRect(x: 122, y: 34, width: 22, height: 20))
            cat.move(to: pt(123, 48)); cat.addLine(to: pt(124, 60)); cat.addLine(to: pt(131, 52)); cat.closeSubpath()
            cat.move(to: pt(143, 48)); cat.addLine(to: pt(142, 60)); cat.addLine(to: pt(135, 52)); cat.closeSubpath()
            solid(ctx, cat, c(0x17121f))
            let tail = CGMutablePath(); tail.move(to: pt(146, 6)); tail.addCurve(to: pt(156, 44), control1: pt(166, 8), control2: pt(146, 30))
            stroke(ctx, tail, c(0x17121f), 4)
            ctx.setFillColor(c(0xb6f24a)); ctx.fillEllipse(in: CGRect(x: 127, y: 43, width: 4, height: 3)); ctx.fillEllipse(in: CGRect(x: 135, y: 43, width: 4, height: 3))
            glow(ctx, pt(60, 30), 60, c(0xff9a2e), 0.35)
            drawPumpkin(ctx, CGRect(x: 12, y: 0, width: 96, height: 72), face: true)
            ctx.saveGState(); ctx.translateBy(x: 82, y: 58); ctx.rotate(by: -0.12)
            drawPumpkin(ctx, CGRect(x: 0, y: 0, width: 46, height: 40), c(0xf59331), face: true)
            ctx.restoreGState()
            drawPumpkin(ctx, CGRect(x: 0, y: 0, width: 26, height: 22), c(0xe0e0d8))
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(44, 40), pt(76, 40), pt(60, 22), pt(96, 76), pt(110, 72)]
        a.lightColors = [ns(0xffa733, 1), ns(0xffd166, 1)]
        a.lightSize = 30
        a.flicker = true
        a.extras = [extra(candy(0xff7a1a), 26, 20, -58), extra(candy(0x8e44ad), 22, 17, 54, 0, 0.3), extra(miniPumpkin, 22, 20, 72)]
        return a
    }

    // MARK: Diwali: brass lamp, diyas and rangoli

    static func diwaliLamp() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 170)
        let diyas: [CGPoint] = [pt(18, 16), pt(48, 4), pt(128, 4), pt(158, 16), pt(88, 0)]
        let wicks: [CGPoint] = [pt(66, 132), pt(76, 136), pt(88, 138), pt(100, 136), pt(110, 132)]
        let t = tex("diwaliLamp", size.width, size.height) { ctx in
            // rangoli
            let rc = pt(88, 20)
            let rings: [(CGFloat, UInt32)] = [(82, 0xe91e63), (68, 0xffc107), (54, 0x4caf50), (40, 0x2196f3), (26, 0xff5722), (12, 0xffffff)]
            for (r, col) in rings { solid(ctx, CGPath(ellipseIn: CGRect(x: rc.x - r, y: rc.y - r * 0.26, width: 2 * r, height: r * 0.52), transform: nil), c(col, 0.92)) }
            for i in 0..<12 {
                let a = CGFloat(i) / 12 * 2 * .pi
                let q = pt(rc.x + cos(a) * 61, rc.y + sin(a) * 61 * 0.26)
                solid(ctx, CGPath(ellipseIn: CGRect(x: q.x - 5, y: q.y - 1.6, width: 10, height: 3.2), transform: nil), c(0xffffff, 0.85))
            }
            // brass lamp
            let brass = c(0xd9a640)
            cylinder(ctx, CGPath(ellipseIn: CGRect(x: 66, y: 14, width: 44, height: 12), transform: nil), brass)
            cylinder(ctx, CGPath(rect: CGRect(x: 84, y: 20, width: 8, height: 104), transform: nil), brass)
            for (y, w) in [(40.0, 18.0), (70, 14), (98, 18)] as [(CGFloat, CGFloat)] { ball(ctx, CGPath(ellipseIn: CGRect(x: 88 - w / 2, y: y, width: w, height: w * 0.7), transform: nil), brass) }
            let dish = CGMutablePath(); dish.move(to: pt(58, 130)); dish.addQuadCurve(to: pt(118, 130), control: pt(88, 108)); dish.closeSubpath()
            shadow(ctx) { solid(ctx, dish, brass) }
            Tex.fill(ctx, dish) { ctx in Tex.linear(ctx, pt(58, 0), pt(118, 0), [c(0xf2cf6b), brass, c(0x9a6c1c)], [0, 0.45, 1]) }
            stroke(ctx, CGPath(ellipseIn: CGRect(x: 58, y: 127, width: 60, height: 6), transform: nil), c(0xf5d982), 1.4)
            let fin = CGMutablePath(); fin.move(to: pt(88, 166)); fin.addQuadCurve(to: pt(88, 132), control: pt(100, 146)); fin.addQuadCurve(to: pt(88, 166), control: pt(76, 146))
            vfill(ctx, fin, c(0xf2cf6b), brass)
            for w in wicks { drawFlame(ctx, base: w, w: 6, h: 13) }
            for d in diyas { drawDiya(ctx, d, 20) }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = wicks.map { pt($0.x, $0.y + 5) } + diyas.map { pt($0.x + 10, $0.y + 12) }
        a.lightColors = [ns(0xffb347, 1), ns(0xffd27a, 1)]
        a.lightSize = 26
        a.flicker = true
        a.topper = pt(88, 160); a.topperColor = ns(0xffc94d, 1); a.topperSize = 0
        a.extras = [extra(gift(0xff8f1f, 0xf7d27a), 24, 24, -70), extra(diyaItem, 26, 24, 74)]
        return a
    }

    // MARK: Thanksgiving: cornucopia

    static func cornucopia() -> CenterpieceArt {
        let size = CGSize(width: 176, height: 110)
        let t = tex("cornucopia", size.width, size.height) { ctx in
            // wheat
            for i in 0..<5 {
                let x = 120 + CGFloat(i) * 9
                let s = CGMutablePath(); s.move(to: pt(x, 10)); s.addQuadCurve(to: pt(x + 10, 100), control: pt(x - 4, 60))
                stroke(ctx, s, c(0xd4a24a), 1.4)
                for k in 0..<6 { ctx.saveGState(); ctx.translateBy(x: x + 7 + CGFloat(k) * 0.6, y: 72 + CGFloat(k) * 5); ctx.rotate(by: k % 2 == 0 ? 0.6 : 2.5); vfill(ctx, leafShape(7, 2.2), c(0xf0c86a), c(0xc4902e)); ctx.restoreGState() }
            }
            // horn
            let horn = CGMutablePath()
            horn.move(to: pt(4, 70))
            horn.addCurve(to: pt(96, 82), control1: pt(10, 40), control2: pt(60, 92))
            horn.addQuadCurve(to: pt(100, 14), control: pt(118, 46))
            horn.addCurve(to: pt(4, 70), control1: pt(50, 6), control2: pt(20, 28))
            shadow(ctx, blur: 3, dy: -2) { solid(ctx, horn, c(0xb57b3a)) }
            Tex.fill(ctx, horn) { ctx in
                Tex.linear(ctx, pt(0, 82), pt(0, 10), [c(0xd9a35b), c(0xa8692a)])
                ctx.setStrokeColor(c(0x7a4a1c, 0.6)); ctx.setLineWidth(1.2)
                for x in stride(from: 10, through: 110, by: 7) as StrideThrough<CGFloat> { ctx.move(to: pt(x, 0)); ctx.addQuadCurve(to: pt(x + 8, 90), control: pt(x + 14, 45)) }
                ctx.strokePath()
            }
            let mouth = CGPath(ellipseIn: CGRect(x: 88, y: 12, width: 24, height: 72), transform: nil)
            solid(ctx, mouth, c(0x5a3410))
            // produce spilling out
            drawPumpkin(ctx, CGRect(x: 100, y: 0, width: 40, height: 34))
            for (x, y) in [(96.0, 30.0), (106, 44)] as [(CGFloat, CGFloat)] {
                let ap = CGPath(ellipseIn: CGRect(x: x, y: y, width: 18, height: 17), transform: nil)
                shadow(ctx) { solid(ctx, ap, c(0xc62828)) }
                ball(ctx, ap, c(0xd32f2f), shine: 0.5)
            }
            for i in 0..<9 {
                let q = pt(116 + CGFloat(i % 3) * 6 + CGFloat(i / 3) * 2, 64 - CGFloat(i / 3) * 6)
                ball(ctx, CGPath(ellipseIn: CGRect(x: q.x, y: q.y, width: 8, height: 8), transform: nil), c(0x6a3d9a), shine: 0.5)
            }
            ctx.saveGState(); ctx.translateBy(x: 140, y: 30); ctx.rotate(by: -0.4)
            let corn = CGPath(roundedRect: CGRect(x: 0, y: -5, width: 30, height: 10), cornerWidth: 5, cornerHeight: 5, transform: nil)
            cylinder(ctx, corn, c(0xf2c230))
            ctx.setFillColor(c(0xc99a1e, 0.6)); for k in 0..<6 { ctx.fillEllipse(in: CGRect(x: 3 + CGFloat(k) * 4.4, y: -2, width: 2, height: 2)) }
            solid(ctx, leafShape(-16, 4), c(0x7cb342))
            ctx.restoreGState()
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.extras = [extra(miniPumpkin, 26, 24, -74), extra(acorn, 20, 20, 76, 0, 0.3)]
        return a
    }

    // MARK: Hanukkah: menorah

    static let dreidelItem = tex("dreidelItem", 26, 30) { ctx in drawDreidel(ctx, pt(13, 2), 18, face: 0) }

    static func drawDreidel(_ ctx: CGContext, _ base: CGPoint, _ w: CGFloat, face: Int) {
        let body = CGMutablePath()
        body.move(to: base)
        body.addLine(to: pt(base.x + w / 2, base.y + w * 0.5)); body.addLine(to: pt(base.x + w / 2, base.y + w * 1.15))
        body.addLine(to: pt(base.x - w / 2, base.y + w * 1.15)); body.addLine(to: pt(base.x - w / 2, base.y + w * 0.5)); body.closeSubpath()
        shadow(ctx) { solid(ctx, body, c(0x3d6fd8)) }
        let cols: [UInt32] = [0x3d6fd8, 0xc8d3e6, 0x2a56b8, 0xe2b84a]
        Tex.fill(ctx, body) { ctx in
            Tex.linear(ctx, pt(base.x - w / 2, 0), pt(base.x + w / 2, 0), [light(c(cols[face % 4]), 0.35), c(cols[face % 4]), dark(c(cols[face % 4]), 0.3)])
        }
        solid(ctx, star(pt(base.x, base.y + w * 0.78), w * 0.2, points: 6, inner: 0.58), c(0xffffff, 0.85))
        cylinder(ctx, CGPath(rect: CGRect(x: base.x - w * 0.08, y: base.y + w * 1.15, width: w * 0.16, height: w * 0.35), transform: nil), c(0xc8d3e6))
    }

    static func menorah() -> CenterpieceArt {
        let size = CGSize(width: 164, height: 150)
        let cx: CGFloat = 82, armY: CGFloat = 92
        var holders: [CGPoint] = []
        for k in (1...4).reversed() { holders.append(pt(cx - CGFloat(k) * 16, armY)) }
        holders.append(pt(cx, armY + 14))
        for k in 1...4 { holders.append(pt(cx + CGFloat(k) * 16, armY)) }
        let t = tex("menorah", size.width, size.height) { ctx in
            let gold = c(0xe2b84a)
            let arms = CGMutablePath()
            for k in 1...4 {
                let r = CGFloat(k) * 16
                arms.move(to: pt(cx - r, armY)); arms.addArc(center: pt(cx, armY), radius: r, startAngle: .pi, endAngle: 0, clockwise: false)
            }
            arms.move(to: pt(cx, 10)); arms.addLine(to: pt(cx, armY + 14))
            shadow(ctx, blur: 2) { stroke(ctx, arms, dark(gold, 0.2), 5) }
            stroke(ctx, arms, gold, 4)
            stroke(ctx, arms, light(gold, 0.4).copy(alpha: 0.6)!, 1.2)
            let foot = CGMutablePath(); foot.move(to: pt(cx - 30, 0)); foot.addQuadCurve(to: pt(cx + 30, 0), control: pt(cx, 22)); foot.closeSubpath()
            shadow(ctx) { solid(ctx, foot, gold) }
            Tex.fill(ctx, foot) { ctx in Tex.linear(ctx, pt(cx - 30, 0), pt(cx + 30, 0), [light(gold, 0.3), gold, dark(gold, 0.3)]) }
            for (i, h) in holders.enumerated() {
                cylinder(ctx, CGPath(roundedRect: CGRect(x: h.x - 6, y: h.y - 2, width: 12, height: 5), cornerWidth: 2, cornerHeight: 2, transform: nil), gold)
                drawCandle(ctx, CGRect(x: h.x - 3, y: h.y + 3, width: 6, height: i == 4 ? 22 : 18), c(i % 2 == 0 ? 0xf4f6ff : 0x6f9be8))
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = holders.enumerated().map { pt($0.element.x, $0.element.y + ($0.offset == 4 ? 30 : 26)) }
        a.lightColors = [ns(0xffc266, 1), ns(0xffe0a0, 1)]
        a.lightSize = 22
        a.flicker = true
        a.extras = [extra(gelt, 22, 22, -66), extra(dreidelItem, 22, 26, 60), extra(gift(0x2f5fd0, 0xdfe6f2), 24, 24, 80, 0, 0.05)]
        return a
    }

    // MARK: Ramadan & Eid: lanterns and crescent

    static func drawFanous(_ ctx: CGContext, _ x: CGFloat, _ w: CGFloat, glass: [UInt32]) {
        let gold = c(0xd9a640), h = w * 1.5
        let base = CGPath(roundedRect: CGRect(x: x - w * 0.4, y: 0, width: w * 0.8, height: w * 0.14), cornerWidth: 2, cornerHeight: 2, transform: nil)
        cylinder(ctx, base, gold)
        let bodyR = CGRect(x: x - w / 2, y: w * 0.14, width: w, height: h * 0.62)
        let body = CGMutablePath()
        body.move(to: pt(bodyR.minX + w * 0.12, bodyR.minY)); body.addLine(to: pt(bodyR.maxX - w * 0.12, bodyR.minY))
        body.addLine(to: pt(bodyR.maxX, bodyR.midY)); body.addLine(to: pt(bodyR.maxX - w * 0.12, bodyR.maxY))
        body.addLine(to: pt(bodyR.minX + w * 0.12, bodyR.maxY)); body.addLine(to: pt(bodyR.minX, bodyR.midY)); body.closeSubpath()
        glow(ctx, pt(x, bodyR.midY), w * 1.1, c(0xffc266), 0.45)
        shadow(ctx, blur: 3) { solid(ctx, body, gold) }
        Tex.fill(ctx, body) { ctx in
            let pw = w / 3
            for (i, g) in glass.prefix(3).enumerated() {
                let r = CGRect(x: bodyR.minX + CGFloat(i) * pw, y: bodyR.minY, width: pw, height: bodyR.height)
                Tex.fill(ctx, CGPath(rect: r, transform: nil)) { ctx in Tex.radial(ctx, pt(r.midX, r.midY), r.height * 0.6, [c(0xfff3c4), light(c(g), 0.15), dark(c(g), 0.25)], [0, 0.45, 1]) }
            }
            ctx.setStrokeColor(gold); ctx.setLineWidth(w * 0.06)
            for i in 1..<3 { ctx.move(to: pt(bodyR.minX + CGFloat(i) * pw, bodyR.minY)); ctx.addLine(to: pt(bodyR.minX + CGFloat(i) * pw, bodyR.maxY)) }
            ctx.move(to: pt(bodyR.minX, bodyR.midY)); ctx.addLine(to: pt(bodyR.maxX, bodyR.midY))
            ctx.strokePath()
        }
        stroke(ctx, body, dark(gold, 0.15), w * 0.05)
        let dome = CGMutablePath()
        dome.move(to: pt(x - w * 0.42, bodyR.maxY)); dome.addQuadCurve(to: pt(x, bodyR.maxY + w * 0.5), control: pt(x - w * 0.42, bodyR.maxY + w * 0.36))
        dome.addQuadCurve(to: pt(x + w * 0.42, bodyR.maxY), control: pt(x + w * 0.42, bodyR.maxY + w * 0.36)); dome.closeSubpath()
        ball(ctx, dome, gold, shine: 0.5)
        stroke(ctx, CGPath(ellipseIn: CGRect(x: x - w * 0.1, y: bodyR.maxY + w * 0.48, width: w * 0.2, height: w * 0.2), transform: nil), gold, w * 0.05)
    }

    static func lanterns() -> CenterpieceArt {
        let size = CGSize(width: 156, height: 186)
        let t = tex("fanous", size.width, size.height) { ctx in
            drawFanous(ctx, 66, 58, glass: [0x1f9e89, 0xc0392b, 0x2e86de])
            ctx.saveGState(); ctx.translateBy(x: 60, y: 0)
            drawFanous(ctx, 66, 36, glass: [0xe67e22, 0x16a085, 0x8e44ad])
            ctx.restoreGState()
            // crescent and star on a slender stand
            stroke(ctx, CGPath(rect: CGRect(x: 22, y: 0, width: 0.01, height: 150), transform: nil), c(0xd9a640), 2)
            cylinder(ctx, CGPath(ellipseIn: CGRect(x: 14, y: 0, width: 16, height: 5), transform: nil), c(0xd9a640))
            glow(ctx, pt(22, 164), 21, c(0xffe9a8), 0.45)
            drawCrescent(ctx, pt(22, 164), 15, c(0xf6d36b))
            let s = star(pt(30, 170), 4.5)
            solid(ctx, s, c(0xf6d36b))
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(66, 56), pt(46, 56), pt(86, 56), pt(126, 38), pt(30, 170)]
        a.lightColors = [ns(0xffd27a, 1), ns(0xfff1c4, 1)]
        a.lightSize = 30
        a.flicker = true
        a.topper = pt(22, 164); a.topperColor = ns(0xffe9a8, 1); a.topperSize = 0; a.rays = false
        a.extras = [extra(gift(0x1f9e89, 0xf6d36b), 24, 24, -64), extra(gift(0x8e44ad, 0xf6d36b), 20, 20, 76, 0, 0.08)]
        return a
    }

    // MARK: Nowruz: sabzeh, painted eggs and a goldfish bowl

    static func sabzeh() -> CenterpieceArt {
        let size = CGSize(width: 170, height: 120)
        let t = tex("sabzeh", size.width, size.height) { ctx in
            var rng = SeededRandom(seed: 31)
            // goldfish bowl
            let bowl = CGPath(ellipseIn: CGRect(x: 118, y: 0, width: 46, height: 44), transform: nil)
            Tex.fill(ctx, bowl) { ctx in
                ctx.setFillColor(c(0x9fd3f0, 0.55)); ctx.fill(CGRect(x: 110, y: 0, width: 60, height: 30))
                ctx.setFillColor(c(0xd9eefa, 0.25)); ctx.fill(CGRect(x: 110, y: 30, width: 60, height: 20))
                let fish = CGMutablePath(); fish.addEllipse(in: CGRect(x: 132, y: 12, width: 14, height: 8))
                fish.move(to: pt(132, 16)); fish.addLine(to: pt(126, 20)); fish.addLine(to: pt(126, 12)); fish.closeSubpath()
                ball(ctx, fish, c(0xff7a1a), shine: 0.5)
            }
            stroke(ctx, bowl, c(0xffffff, 0.75), 1.4)
            ctx.setFillColor(c(0xffffff, 0.6)); ctx.fillEllipse(in: CGRect(x: 124, y: 30, width: 6, height: 8))
            // grass
            for _ in 0..<150 {
                let x = CGFloat.random(in: 34...106, using: &rng)
                let g = CGMutablePath(); g.move(to: pt(x, 20))
                g.addQuadCurve(to: pt(x + .random(in: -8...8, using: &rng), .random(in: 70...104, using: &rng)), control: pt(x, 60))
                stroke(ctx, g, c([0x6cc24a, 0x8fd65e, 0x4caf50, 0x9be36b][Int.random(in: 0..<4, using: &rng)]), 1.2)
            }
            // red ribbon and bow
            ctx.setFillColor(c(0xd32f3a)); ctx.fill(CGRect(x: 34, y: 38, width: 72, height: 6))
            for s: CGFloat in [-1, 1] { ball(ctx, CGPath(ellipseIn: CGRect(x: 70 + (s > 0 ? 0 : -14), y: 36, width: 14, height: 10), transform: nil), c(0xe53945)) }
            // dish
            let dish = CGMutablePath(); dish.move(to: pt(26, 24)); dish.addQuadCurve(to: pt(114, 24), control: pt(70, -12)); dish.closeSubpath()
            shadow(ctx) { solid(ctx, dish, c(0xffffff)) }
            Tex.fill(ctx, dish) { ctx in Tex.linear(ctx, pt(0, 24), pt(0, 2), [c(0xffffff), c(0xc9dff0)]) }
            stroke(ctx, CGPath(ellipseIn: CGRect(x: 26, y: 20, width: 88, height: 8), transform: nil), c(0x2e86de), 1.2)
            drawEgg(ctx, CGRect(x: 4, y: 0, width: 14, height: 19), c(0xe53945), c(0xf6d36b), style: 0)
            drawEgg(ctx, CGRect(x: 14, y: 0, width: 12, height: 16), c(0x2e86de), c(0xffffff), style: 2)
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(60, 96), pt(84, 100), pt(140, 34)]
        a.lightColors = [ns(0xfff6c8, 1)]
        a.lightSize = 18
        a.extras = [extra(eggItem(3), 22, 22, -76), extra(flowerItem(0x8e6bd8), 24, 24, 80)]
        return a
    }

    // MARK: Día de Muertos: marigolds and candles

    static func marigoldAltar() -> CenterpieceArt {
        let size = CGSize(width: 160, height: 150)
        let candles: [CGRect] = [CGRect(x: 14, y: 0, width: 12, height: 36), CGRect(x: 30, y: 0, width: 10, height: 24),
                                 CGRect(x: 120, y: 0, width: 12, height: 42), CGRect(x: 136, y: 0, width: 10, height: 26)]
        let t = tex("marigolds", size.width, size.height) { ctx in
            var rng = SeededRandom(seed: 77)
            // stems and flower heads above the vase
            var heads: [CGPoint] = []
            for _ in 0..<14 {
                let q = pt(.random(in: 46...114, using: &rng), .random(in: 78...140, using: &rng))
                let s = CGMutablePath(); s.move(to: pt(80, 50)); s.addQuadCurve(to: q, control: pt((q.x + 80) / 2, 70))
                stroke(ctx, s, c(0x4f8a2e), 1.6)
                heads.append(q)
            }
            for q in heads.sorted(by: { $0.y > $1.y }) { drawMarigold(ctx, q, .random(in: 8...11, using: &rng), c([0xf59a16, 0xffb627, 0xe8590c][Int.random(in: 0..<3, using: &rng)])) }
            // clay vase
            let v = CGMutablePath()
            v.move(to: pt(64, 60)); v.addQuadCurve(to: pt(58, 30), control: pt(66, 44)); v.addQuadCurve(to: pt(70, 0), control: pt(50, 6))
            v.addLine(to: pt(90, 0)); v.addQuadCurve(to: pt(102, 30), control: pt(110, 6)); v.addQuadCurve(to: pt(96, 60), control: pt(94, 44)); v.closeSubpath()
            shadow(ctx, blur: 3) { solid(ctx, v, c(0xb5542a)) }
            cylinder(ctx, v, c(0xc0643a))
            ctx.setStrokeColor(c(0xf6d36b)); ctx.setLineWidth(1.4)
            ctx.move(to: pt(60, 26)); ctx.addLine(to: pt(100, 26)); ctx.strokePath()
            for i in 0..<6 { ctx.setFillColor(c(i % 2 == 0 ? 0x2e86de : 0xe53945)); ctx.fillEllipse(in: CGRect(x: 62 + CGFloat(i) * 6.4, y: 16, width: 4, height: 4)) }
            for r in candles { drawCandle(ctx, r, c(0xf7efe0)) }
            for _ in 0..<18 {
                ctx.setFillColor(c([0xf59a16, 0xffb627][Int.random(in: 0..<2, using: &rng)]))
                ctx.fillEllipse(in: CGRect(x: .random(in: 0...156, using: &rng), y: .random(in: 0...6, using: &rng), width: 3, height: 2))
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = candles.map { pt($0.midX, $0.maxY + $0.width * 0.9) }
        a.lightColors = [ns(0xffb347, 1), ns(0xffd27a, 1)]
        a.lightSize = 26
        a.flicker = true
        a.extras = [extra(marigoldItem, 22, 22, -74), extra(marigoldItem, 18, 18, 78, 0, 0.3)]
        return a
    }

    // MARK: Songkran: silver bowl of water and garlands

    static func waterBowl() -> CenterpieceArt {
        let size = CGSize(width: 160, height: 120)
        let t = tex("waterBowl", size.width, size.height) { ctx in
            let silver = c(0xc9ced8)
            // pedestal
            cylinder(ctx, CGPath(ellipseIn: CGRect(x: 56, y: 0, width: 48, height: 10), transform: nil), silver)
            cylinder(ctx, CGPath(rect: CGRect(x: 72, y: 6, width: 16, height: 22), transform: nil), silver)
            // bowl
            let bowl = CGMutablePath(); bowl.move(to: pt(28, 70)); bowl.addQuadCurve(to: pt(132, 70), control: pt(80, 4)); bowl.closeSubpath()
            shadow(ctx, blur: 3) { solid(ctx, bowl, silver) }
            Tex.fill(ctx, bowl) {
                ctx in Tex.linear(ctx, pt(28, 0), pt(132, 0), [c(0xf4f6fa), silver, c(0x8a909c)], [0, 0.4, 1])
                ctx.setStrokeColor(c(0xffffff, 0.5)); ctx.setLineWidth(1)
                for i in 0..<5 { ctx.addArc(center: pt(80, 70), radius: 20 + CGFloat(i) * 8, startAngle: .pi * 1.15, endAngle: .pi * 1.85, clockwise: false) }
                ctx.strokePath()
            }
            let water = CGPath(ellipseIn: CGRect(x: 30, y: 64, width: 100, height: 12), transform: nil)
            Tex.fill(ctx, water) { ctx in Tex.linear(ctx, pt(0, 76), pt(0, 64), [c(0x9fd8f5), c(0x3a9ad9)]) }
            stroke(ctx, water, c(0xeef2f8), 2)
            for (x, col) in [(56.0, 0xffffff), (76, 0xf7a8c4), (98, 0xffffff), (112, 0xf6d36b)] as [(CGFloat, UInt32)] {
                drawFlower(ctx, pt(x, 71), 5, petals: 6, c(col), center: c(0xf6d36b))
            }
            // garland draped over the rim
            for i in 0..<16 {
                let u = CGFloat(i) / 15
                let q = pt(26 + u * 108, 64 - sin(u * .pi) * 28)
                ball(ctx, CGPath(ellipseIn: CGRect(x: q.x - 3.5, y: q.y - 3.5, width: 7, height: 7), transform: nil), c(0xfffdf4), shine: 0.2)
            }
            for x in [26.0, 134] as [CGFloat] {
                stroke(ctx, CGPath(rect: CGRect(x: x, y: 34, width: 0.01, height: 28), transform: nil), c(0xe53945), 2)
                drawFlower(ctx, pt(x, 34), 5, petals: 5, c(0xe53945), center: c(0xf6d36b))
            }
        }
        var a = CenterpieceArt(texture: t, size: size)
        a.lights = [pt(50, 84), pt(80, 90), pt(110, 84), pt(66, 100), pt(96, 102)]
        a.lightColors = [ns(0xd6f0ff, 1), ns(0xffffff, 1)]
        a.lightSize = 18
        a.extras = [extra(flowerItem(0xffffff), 22, 22, -70), extra(waterBalloon(0x3a9ad9), 20, 20, 72)]
        return a
    }
}
