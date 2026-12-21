import AppKit
import SpriteKit

/// Drawing commands in points, bottom left origin. Only used when artwork is built.
struct Studio {
  let g: CGContext
  let id: ThemeID
  let ink: UInt32 = 0x19253c
  let ivory: UInt32 = 0xfff5dc
  let gold: UInt32 = 0xffcb57
  let red: UInt32 = 0xe53d56
  let teal: UInt32 = 0x168c82

  init(_ context: CGContext, _ theme: ThemeID) {
    g = context
    id = theme
  }
  func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
  func c(_ v: UInt32) -> CGColor { Tex.hex(v) }
  func at(
    _ x: CGFloat, _ y: CGFloat, _ scale: CGFloat = 1, _ angle: CGFloat = 0, _ body: () -> Void
  ) {
    g.saveGState()
    g.translateBy(x: x, y: y)
    g.rotate(by: angle)
    g.scaleBy(x: scale, y: scale)
    body()
    g.restoreGState()
  }
  func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: UInt32) {
    let path = CGPath(
      ellipseIn: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h), transform: nil)
    Art.vfill(g, path, Art.light(c(color), 0.13), Art.dark(c(color), 0.12))
  }
  func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ color: UInt32) {
    let path = CGPath(
      roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r,
      transform: nil)
    Art.vfill(g, path, Art.light(c(color), 0.15), Art.dark(c(color), 0.18))
  }
  func path(_ xy: [CGFloat]) -> CGMutablePath {
    let result = CGMutablePath()
    result.move(to: p(xy[0], xy[1]))
    for i in stride(from: 2, to: xy.count, by: 2) { result.addLine(to: p(xy[i], xy[i + 1])) }
    return result
  }
  func poly(_ color: UInt32, _ xy: CGFloat...) {
    let a = path(xy)
    a.closeSubpath()
    Art.vfill(g, a, Art.light(c(color), 0.12), Art.dark(c(color), 0.15))
  }
  func line(_ color: UInt32, _ w: CGFloat, _ xy: CGFloat...) {
    Art.stroke(g, path(xy), c(color), w)
  }
  func star(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: UInt32, _ n: Int = 5) {
    Art.solid(g, Art.star(p(x, y), r, points: n), c(color))
  }
  func eye(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat = 2) {
    oval(x, y, 2 * r, 2.3 * r, ink)
    oval(x - r / 4, y + r / 3, r * 0.7, r * 0.7, 0xffffff)
  }
  func radial(_ count: Int, _ body: (Int) -> Void) {
    for i in 0..<count { at(0, 0, 1, CGFloat(i) * 2 * .pi / CGFloat(count)) { body(i) } }
  }

  /// Twenty little pendants, also used as occasional foreground particles.
  func charm(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
    at(x, y, r / 10) {
      switch id {
      case .christmas:
        poly(0x12715d, -10, -7, -5, 0, -8, 0, -3, 5, -5, 5, 0, 10, 5, 5, 3, 5, 8, 0, 5, 0, 10, -7)
        box(-2, -10, 4, 4, 1, gold)
        line(gold, 1.4, -6, -2, 5, 1)
        star(0, 8, 3, gold)
        oval(-3, 2, 3, 3, red)
        oval(4, -4, 3, 3, red)
      case .winter:
        radial(6) { _ in
          line(0xd3faff, 1.6, 0, 0, 0, 10)
          line(0x97dfff, 1.3, -3, 7, 0, 4, 3, 7)
        }
      case .newYear:
        radial(12) { i in line(i % 2 == 0 ? gold : 0xff7196, 1.6, 0, 4, 0, i % 2 == 0 ? 10 : 7) }
        star(0, 0, 4, ivory, 4)
      case .lunarNewYear:
        Art.drawLantern(g, .zero, 16, c(0xe82636))
        star(0, 0, 4, gold, 4)
      case .valentines:
        Art.ball(g, Art.heart(.zero, 19), c(0xff4978))
        oval(-4, 5, 4, 2, ivory)
      case .stPatricks:
        Art.drawShamrock(g, .zero, 19)
        oval(0, 0, 4, 4, gold)
      case .holi:
        radial(8) { i in oval(0, 6, 4, 8, [0xff3277, 0xf9cd29, 0x29dcc2, 0xbd67ff][i % 4]) }
        oval(0, 0, 6, 6, ivory)
      case .easter:
        Art.drawEgg(
          g, CGRect(x: -7, y: -10, width: 14, height: 20), c(0x99e6dc), c(0xf35285), style: 1)
      case .spring: Art.drawFlower(g, .zero, 9, petals: 6, c(0xffbddf), center: c(gold))
      case .summer:
        radial(10) { _ in line(gold, 1.6, 0, 7, 0, 10) }
        oval(0, 0, 12, 12, 0xffae22)
      case .midAutumn:
        oval(0, 0, 18, 18, 0xffda83)
        oval(-3, 3, 5, 4, 0xf2b954)
        box(-9, -5, 16, 3, 1.5, ivory)
        box(1, -3, 9, 3, 1.5, ivory)
      case .autumn:
        poly(0xff8423, 0, -7, -10, 0, -6, 1, -7, 6, -3, 4, 0, 10, 3, 4, 7, 6, 6, 1, 10, 0)
        line(0xffdd79, 1.4, 0, -10, 0, 5)
      case .halloween: Art.drawPumpkin(g, CGRect(x: -10, y: -8, width: 20, height: 16), face: true)
      case .diwali: Art.drawDiya(g, p(0, -4), 19)
      case .thanksgiving:
        oval(0, -1, 13, 17, 0xd58030)
        box(-8, 2, 16, 6, 3, 0x673729)
        line(0xfbc65d, 2, 0, 6, 3, 10)
      case .hanukkah:
        for a: CGFloat in [0, .pi] {
          at(0, 0, 1, a) { line(0xbdeaff, 1.8, 0, 10, -8.66, -5, 8.66, -5, 0, 10) }
        }
      case .ramadanEid:
        Art.drawCrescent(g, .zero, 10, c(gold))
        star(4, 2, 4, ivory)
      case .nowruz:
        poly(red, -3, 0, -10, 6, -9, -6)
        oval(2, 0, 15, 11, 0xff7534)
        eye(5, 1, 1.5)
      case .diaDeMuertos: Art.drawMarigold(g, .zero, 9, c(0xff9719))
      case .songkran:
        poly(0x5edaff, -7, 0, 0, 10, 7, 0)
        oval(0, -2, 14, 14, 0x37baf7)
        oval(-3, -2, 3, 6, ivory)
      }
    }
  }

  func pine(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, _ shade: UInt32) {
    at(x, y, h / 100) {
      box(-4, 0, 8, 32, 1, 0x77452c)
      for i in 0..<4 {
        let w = CGFloat(34 - i * 6)
        let b = CGFloat(11 + i * 18)
        poly(shade, -w, b, 0, b + 35, w, b, 0, b - 4)
        poly(
          0xd7f5ff, -w * 0.68, b + 11, 0, b + 35, w * 0.68, b + 11, 4, b + 16, -2, b + 11, -8,
          b + 15)
      }
    }
  }
  func burst(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: UInt32) {
    at(x, y, r / 30) {
      radial(14) { i in
        line(color, 1.4, 0, 6, 1, 15, 3, i % 2 == 0 ? 27 : 21)
        oval(4, 30, 2, 2, ivory)
      }
    }
  }
  func blossom(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: UInt32) {
    Art.drawFlower(g, p(x, y), r, petals: 5, c(color))
  }
  func arch(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ colors: [UInt32]) {
    for (i, tone) in colors.enumerated() {
      let a = CGMutablePath()
      a.addArc(
        center: p(x, y), radius: r - CGFloat(i) * 4, startAngle: 0, endAngle: .pi, clockwise: false)
      Art.stroke(g, a, c(tone), 4.2)
    }
  }
  func fan(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ a: UInt32, _ b: UInt32) {
    at(x, y, r / 40) {
      radial(16) { i in
        poly(i % 2 == 0 ? a : b, 0, 12, -6, 28, 0, 40, 6, 28)
        oval(0, 28, 3, 3, ivory)
      }
    }
  }

  func rose(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ tone: UInt32) {
    at(x, y, r / 10) {
      radial(5) { _ in oval(0, 5, 11, 10, tone) }
      oval(0, 0, 13, 13, 0xb41c52)
      line(0xffb2bb, 1.7, -5, 1, -2, 4, 3, 4, 5, 0, 2, -3, -2, -2, 0, 0)
    }
  }
  func letter(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
    at(x, y, s) {
      box(-20, -13, 40, 26, 3, 0xffcfb8)
      poly(ivory, -19, -12, 0, 3, 19, -12)
      poly(0xfff3de, -19, 12, 0, -3, 19, 12)
      line(0xc87168, 1, -19, 12, 0, -3, 19, 12)
      oval(0, 0, 12, 12, 0xad163e)
      Art.solid(g, Art.heart(.zero, 8), c(0xff9e99))
    }
  }

  /// Each illustration is composited into one sprite, retaining the original light anchors.
  func landscape(_ original: CGImage, _ size: CGSize) {
    let w = size.width
    let h = size.height
    g.scaleBy(x: w / 180, y: h / 190)
    switch id {
    case .christmas:
      pine(28, 14, 103, 0x196757)
      pine(151, 12, 127, 0x155c54)
      pine(13, 8, 59, 0x228971)
    case .winter:
      arch(90, 67, 82, [0x49b4c1, 0x85f8d5, 0x90a8ff])
      pine(31, 3, 105, 0x467695)
      pine(154, 4, 80, 0x254871)
    case .newYear:
      burst(30, 145, 27, 0xff7c99)
      burst(147, 157, 29, gold)
      for i in 0..<12 {
        let x = CGFloat(i * 14 + 6)
        let height = CGFloat(25 + i * 47 % 50)
        box(x, 8, 13, height, 2, ink)
        for j in 0..<Int(height / 9) { box(x + 3, 11 + CGFloat(j * 9), 6, 3, 1, gold) }
      }
    case .lunarNewYear:
      oval(98, 111, 132, 132, 0xffcf82)
      for x: CGFloat in [17, 147] { box(x, 27, 15, 74, 3, 0xa8202c) }
      poly(0x1b3944, 3, 116, 36, 104, 90, 135, 144, 104, 177, 116, 160, 87, 20, 87)
      line(gold, 3, 6, 112, 35, 100, 90, 129, 145, 100, 174, 112)
    case .valentines:
      arch(90, 96, 70, [0xffb98b, 0x8c3453, 0xffce90])
      for x: CGFloat in [20, 160] {
        box(x - 3, 8, 6, 88, 3, 0xd29669)
        for i in 0..<7 { rose(x, 22 + CGFloat(i * 12), 8, i % 2 == 0 ? red : 0xff829a) }
      }
      for i in 0...18 {
        let a = CGFloat(i) * .pi / 18
        let x = 90 + 70 * cos(a)
        let y = 96 + 70 * sin(a)
        oval(x, y, 26, 22, 0x295d4b)
        rose(x, y, 11, [red, 0xffb3b2, 0xe84473][i % 3])
      }
      Art.solid(g, Art.heart(p(90, 90), 112), c(0x971c46))
      Art.solid(g, Art.heart(p(90, 90), 102), c(0xff698b))
      Art.solid(g, Art.heart(p(90, 90), 90), c(0xbd214d))
      letter(90, 92, 1.64)
      for x: CGFloat in [45, 135] {
        Art.drawCandle(g, CGRect(x: x - 6, y: 10, width: 12, height: 34), c(ivory))
      }
    case .stPatricks:
      for i in 0..<7 {
        let a = CGFloat(i) * .pi / 6
        Art.drawCoin(g, p(90 + 74 * cos(a), 90 + 75 * sin(a)), 8)
      }
      for x: CGFloat in [20, 160] {
        oval(x, 60, 39, 28, ivory)
        oval(x, 40, 28, 32, ivory)
      }
    case .holi:
      for i in 0..<7 {
        let x = CGFloat(22 + i * 23)
        let y = CGFloat(112 + i * 29 % 48)
        let tone: UInt32 = [0xfa296c, 0x52cfc1, gold, 0x9261e7][i % 4]
        Art.glow(g, p(x, y), 42, c(tone), 0.8)
        burst(x, y, 20, tone)
      }
    case .easter:
      for x: CGFloat in [19, 157] {
        box(x - 6, 22, 12, 80, 6, ivory)
        box(x - 16, 60, 32, 7, 2, ivory)
        oval(x, 106, 16, 26, 0xffa9bf)
      }
    case .spring:
      arch(90, 66, 78, [0xfd96a3, gold, 0x7fcfbb, 0x88caff])
      for x: CGFloat in [22, 158] {
        oval(x, 65, 42, 23, ivory)
        oval(x, 76, 28, 23, ivory)
      }
    case .summer:
      oval(133, 135, 72, 72, 0xff9b54)
      for i in 0..<4 { box(94, 110 + CGFloat(i * 9), 79, 3, 1, 0xffdb92) }
      for i in 0..<4 {
        box(3, 18 + CGFloat(i * 10), 174, 12, 5, [0x086798, 0x109eba, 0x30cccb, 0x84ece5][i])
      }
    case .midAutumn:
      for i in 0..<6 { oval(CGFloat(i * 31 + 14), CGFloat(32 + i % 3 * 8), 39, 84, 0x294f69) }
      Art.glow(g, p(90, 128), 80, c(gold))
    case .autumn:
      oval(60, 121, 117, 117, 0xffc777)
      pine(150, 8, 123, 0x6c4231)
      pine(20, 10, 88, 0x8e4823)
    case .halloween:
      oval(121, 137, 91, 91, 0xffc979)
      for i in 0..<3 {
        let x = CGFloat(17 + i * 31)
        let y = CGFloat(i == 1 ? 155 : 134)
        box(x, 61, 28, y - 61, 1, 0x251c43)
        poly(0x291638, x - 5, y, x + 12, y + 30, x + 33, y)
        for j in 0...2 { box(x + 9, y - 14 - CGFloat(j * 17), 7, 10, 3, 0xff9c32) }
      }
    case .diwali:
      fan(90, 97, 86, 0xe72b70, 0xfa892b)
      fan(90, 97, 64, 0x823684, gold)
    case .thanksgiving:
      for i in 0..<11 {
        let x = CGFloat(i * 15 + 15)
        line(0xad5d23, 3, 90, 23, x, 131)
        at(x, 128, 1, (90 - x) / 110) {
          for j in 0..<4 { oval(0, CGFloat(j * 9), 9, 14, gold) }
        }
      }
    case .hanukkah:
      for x: CGFloat in [37, 90, 143] {
        Art.glow(g, p(x, 123), 52, c(0x76baff))
        charm(x, 158, 17)
      }
    case .ramadanEid:
      for x: CGFloat in [32, 90, 148] {
        box(x - 25, 18, 50, 71, 4, 0x124954)
        oval(x, 91, 50, 54, 0x13736b)
        line(gold, 2, x, 110, x, 133)
        star(x, 135, 6, gold)
      }
    case .nowruz:
      fan(90, 110, 76, 0x268bb7, 0x3ec9ac)
      oval(90, 110, 96, 90, 0xc7faff)
      charm(70, 120, 16)
      charm(108, 103, 14)
    case .diaDeMuertos:
      arch(90, 98, 78, [0xff7f22, 0xeb336a, 0xffba32])
      for i in 0...10 {
        let a = CGFloat(i) * .pi / 10
        charm(90 + 76 * cos(a), 98 + 76 * sin(a), 11)
      }
    case .songkran:
      for i in 0..<9 {
        let x = CGFloat(i * 18 + 18)
        let y = CGFloat(120 + i * 37 % 51)
        let curve = CGMutablePath()
        curve.move(to: p(90, 48))
        curve.addQuadCurve(to: p(x, y - 18), control: p(x, y + 20))
        Art.stroke(g, curve, c(0x56c3eb), 3)
        charm(x, y, 8)
      }
    }
    if id != .valentines {
      let height = id.artHeight
      g.draw(original, in: CGRect(x: 0, y: 0, width: 180, height: height))
    }
    switch id {
    case .christmas:
      for i in 0..<4 {
        let y = CGFloat(138 - i * 29)
        let w = CGFloat(24 + i * 13)
        let ribbon = CGMutablePath()
        ribbon.move(to: p(90 - w, y))
        ribbon.addQuadCurve(to: p(90 + w, y), control: p(90, y - 35))
        Art.stroke(g, ribbon, c(gold), 2.8)
        for k in 1...5 {
          let t = CGFloat(k) / 6
          let x = 90 - w + 2 * w * t
          let py = y - 70 * t * (1 - t)
          oval(x, py - 4, 8, 9, k % 2 == 0 ? red : gold)
          oval(x - 1, py - 2, 2, 2, ivory)
        }
      }
    case .winter: for x: CGFloat in [20, 155] { charm(x, 143, 13) }
    case .newYear:
      star(18, 92, 9, gold, 4)
      star(160, 105, 8, ivory, 4)
    case .lunarNewYear: for x: CGFloat in [18, 162] { charm(x, 69, 16) }
    case .valentines:
      for i in 0...10 {
        rose(CGFloat(20 + 14 * i), 13 + CGFloat(i % 2 * 7), 12, i % 2 == 0 ? red : 0xff97a1)
      }
    case .stPatricks:
      charm(30, 56, 17)
      charm(147, 43, 14)
    case .holi: for i in 0..<5 { charm(CGFloat(22 + i * 34), CGFloat(14 + i % 2 * 7), 12) }
    case .easter:
      for x: CGFloat in [28, 148] {
        for d: CGFloat in [-6, 6] {
          oval(x + d, 54, 10, 31, ivory)
          oval(x + d, 54, 5, 22, 0xff9aaf)
        }
        oval(x, 34, 33, 28, ivory)
        eye(x - 6, 36)
        eye(x + 6, 36)
        oval(x, 32, 5, 4, red)
      }
    case .spring:
      Art.drawButterfly(g, p(30, 132), 34, open: 1)
      Art.drawButterfly(g, p(148, 107), 24, open: 0.8)
    case .summer:
      star(37, 21, 13, 0xf75f4c)
      star(60, 14, 7, ivory)
    case .midAutumn:
      for x: CGFloat in [18, 162] { Art.drawLantern(g, p(x, 108), 26, c(red), string: 42) }
    case .autumn:
      for x: CGFloat in [23, 155] {
        Art.drawPumpkin(g, CGRect(x: x - 16, y: 13, width: 30, height: 24))
      }
    case .halloween:
      for x: CGFloat in [124, 155] {
        poly(ink, x - 12, 153, x, 149, x + 12, 153, x + 5, 144, x, 147, x - 5, 144)
      }
    case .diwali: for x: CGFloat in [23, 157] { Art.drawDiya(g, p(x, 22), 38) }
    case .thanksgiving: for x: CGFloat in [24, 152] { charm(x, 27, 16) }
    case .hanukkah: for x: CGFloat in [20, 160] { Art.drawCoin(g, p(x, 18), 13) }
    case .ramadanEid:
      charm(30, 150, 18)
      star(151, 148, 12, gold, 8)
    case .nowruz: for x: CGFloat in [20, 160] { blossom(x, 56, 14, 0xff4b71) }
    case .diaDeMuertos: for x: CGFloat in [16, 164] { rose(x, 48, 13, red) }
    case .songkran: for x: CGFloat in [30, 150] { blossom(x, 46, 17, ivory) }
    }
  }

  // 84 × 60 point chassis. Tool meets the drift at (78, 10).
  func cart(_ accent: UInt32) {
    line(ink, 6, 12, 11, 73, 11)
    line(0x8fa9c2, 2.5, 51, 12, 74, 12)
    func wheel(_ x: CGFloat, _ r: CGFloat) {
      oval(x, r, r * 2, r * 2, ink)
      oval(x, r, r * 1.44, r * 1.44, ivory)
      oval(x, r, r, r, accent)
      oval(x, r, 4, 4, gold)
    }
    func hull(_ color: UInt32) {
      poly(color, 4, 28, 20, 20, 48, 20, 66, 30, 56, 9, 16, 9)
      line(gold, 2, 8, 24, 31, 17, 51, 18, 61, 24)
    }
    func face(_ x: CGFloat, _ y: CGFloat, _ color: UInt32) {
      oval(x, y, 26, 24, color)
      eye(x - 4, y + 1)
      eye(x + 6, y + 1)
      oval(x + 1, y - 3, 4, 3, 0xff7786)
    }
    switch id {
    case .christmas:
      box(7, 12, 54, 19, 5, red)
      box(18, 30, 31, 19, 5, teal)
      face(34, 35, ivory)
      poly(0xf47922, 35, 36, 47, 33, 35, 32)
      box(22, 44, 24, 5, 2, ivory)
      poly(red, 23, 48, 44, 48, 20, 58)
      oval(20, 55, 6, 6, ivory)
      pine(11, 22, 32, 0x156657)
      line(ivory, 3, 10, 19, 54, 19)
    case .winter:
      hull(0x47c9f3)
      oval(30, 32, 30, 40, ink)
      oval(32, 30, 24, 28, ivory)
      eye(29, 38)
      eye(37, 38)
      poly(0xff9838, 30, 34, 37, 34, 34, 30)
      box(15, 26, 33, 6, 3, red)
      charm(51, 28, 10)
    case .newYear:
      box(6, 9, 57, 20, 6, 0x163981)
      box(16, 28, 30, 16, 4, 0x8bc6ff)
      for i in 0...2 {
        at(CGFloat(16 + i * 13), 30, 1, 0.42) {
          box(-4, 0, 8, 16, 2, red)
          box(-5, 12, 10, 5, 1, gold)
        }
      }
      burst(49, 46, 11, gold)
      star(34, 20, 8, gold)
    case .lunarNewYear:
      hull(red)
      line(gold, 4, 44, 20, 49, 40, 60, 47)
      poly(gold, 43, 40, 35, 55, 54, 40, 58, 57, 63, 39)
      oval(53, 35, 28, 19, red)
      eye(55, 38, 3)
      line(gold, 2, 64, 34, 69, 29, 76, 31)
      for x: CGFloat in [15, 30] { Art.drawLantern(g, p(x, 30), 18, c(red)) }
    case .valentines:
      box(4, 13, 58, 19, 6, 0xbf2452)
      letter(33, 35, 1.16)
      for i in 0...5 { rose(CGFloat(i * 10 + 8), 20, 6, i % 2 == 0 ? 0xf84f72 : 0xff9daf) }
      charm(50, 49, 9)
    case .stPatricks:
      oval(33, 26, 52, 30, 0x133b32)
      box(6, 35, 54, 6, 3, 0x0c7654)
      for i in 0..<6 { Art.drawCoin(g, p(CGFloat(13 + i * 8), 42), 6) }
      charm(32, 26, 12)
    case .holi:
      box(6, 12, 55, 20, 4, 0x632aa0)
      for i in 0..<3 {
        let x = CGFloat(i * 18 + 16)
        box(x - 8, 20, 16, 23, 3, [red, gold, teal][i])
        oval(x, 43, 16, 8, ivory)
        oval(x, 44, 13, 6, [red, gold, teal][i])
      }
      charm(36, 27, 12)
    case .easter:
      box(8, 11, 52, 21, 7, 0xd99042)
      arch(34, 28, 20, [gold])
      for x: CGFloat in [25, 39] {
        oval(x, 47, 10, 24, ivory)
        oval(x, 47, 4, 17, 0xffadbb)
      }
      face(32, 30, ivory)
      charm(51, 24, 10)
      charm(13, 20, 9)
    case .spring:
      box(6, 14, 54, 16, 4, 0x39855a)
      for i in 0..<4 {
        let x = CGFloat(13 + i * 13)
        let y = CGFloat(30 + i % 2 * 9)
        line(teal, 3, x, 20, x, y)
        blossom(x, y, 10, [red, gold, 0xff93cb, ivory][i])
      }
    case .summer:
      hull(0x0cbcc7)
      line(ink, 2, 30, 19, 30, 56)
      poly(0xff7442, 28, 55, 7, 28, 28, 28)
      poly(ivory, 33, 50, 55, 26, 33, 26)
      star(20, 36, 5, ivory)
    case .midAutumn:
      Art.drawCrescent(g, p(32, 30), 26, c(gold))
      oval(39, 40, 7, 20, ivory)
      oval(49, 42, 7, 20, ivory)
      face(44, 30, ivory)
      oval(33, 13, 56, 13, 0xf1d3ab)
    case .autumn:
      box(7, 13, 50, 19, 4, 0x994124)
      for i in 0...4 {
        at(CGFloat(12 + i * 10), CGFloat(30 + i % 2 * 9), 1, CGFloat(i - 2) * 0.4) {
          charm(0, 0, 12)
        }
      }
      line(gold, 2, 10, 24, 54, 24)
    case .halloween:
      Art.drawPumpkin(g, CGRect(x: 6, y: 10, width: 55, height: 38), face: true)
      poly(0x56288a, 14, 40, 54, 40, 25, 60)
      box(11, 39, 47, 6, 3, ink)
      star(31, 47, 4, gold)
    case .diwali:
      box(8, 11, 50, 17, 4, 0xa22a63)
      fan(34, 29, 27, red, gold)
      Art.drawDiya(g, p(34, 19), 41)
    case .thanksgiving:
      box(4, 15, 56, 17, 3, 0xa75b30)
      for i in 0..<3 {
        Art.drawPumpkin(g, CGRect(x: CGFloat(6 + i * 16), y: 26, width: 19, height: 19))
      }
      for x: CGFloat in [10, 26, 42, 58] { line(gold, 2, x, 17, x, 30) }
    case .hanukkah:
      box(7, 12, 52, 18, 4, 0x3155bb)
      box(12, 28, 24, 17, 4, 0x638dfc)
      box(14, 30, 19, 11, 2, 0xbdeaff)
      box(9, 44, 30, 4, 2, ivory)
      box(46, 30, 7, 15, 2, ink)
      charm(48, 40, 11)
      charm(20, 20, 7)
    case .ramadanEid:
      hull(0x118678)
      box(20, 20, 26, 24, 4, 0x0d5148)
      oval(33, 43, 26, 20, gold)
      charm(33, 32, 10)
      for x: CGFloat in [14, 52] {
        box(x, 20, 4, 23, 2, ivory)
        star(x + 2, 46, 5, gold)
      }
    case .nowruz:
      oval(32, 29, 50, 36, 0xb6f6ff)
      oval(32, 27, 46, 29, 0x319bd5)
      box(10, 40, 44, 4, 2, ivory)
      charm(34, 27, 15)
      blossom(13, 42, 8, red)
    case .diaDeMuertos:
      box(6, 12, 54, 17, 3, 0x07777e)
      face(33, 33, ivory)
      for x: CGFloat in [28, 39] {
        oval(x, 35, 8, 8, ink)
        star(x, 35, 3, red)
      }
      for i in 0...4 { charm(CGFloat(11 + i * 11), CGFloat(42 + i % 2 * 6), 8) }
    case .songkran:
      poly(0x94daff, 3, 28, 36, 17, 66, 28, 51, 9, 19, 9)
      poly(ivory, 5, 28, 35, 16, 64, 28, 29, 40)
      poly(0x57bdee, 29, 40, 35, 16, 46, 23)
      charm(17, 43, 8)
      charm(52, 46, 10)
    }
    let rear: CGFloat = [.spring, .autumn, .stPatricks, .thanksgiving].contains(id) ? 12 : 9
    wheel(17, rear)
    wheel(51, 8)
    if [.christmas, .winter, .summer, .songkran].contains(id) {
      poly(0x80b0c6, 68, 1, 83, 1, 78, 13, 81, 23, 72, 23)
      line(ivory, 2, 73, 22, 79, 22)
      line(accent, 3, 69, 3, 81, 3)
    } else if [.autumn, .thanksgiving, .midAutumn].contains(id) {
      line(ink, 8, 55, 25, 60, 21, 76, 6)
      line(gold, 3, 55, 26, 61, 22, 77, 7)
    }
  }

}
