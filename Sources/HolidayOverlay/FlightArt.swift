import SpriteKit

extension Studio {
  func bird(_ x: CGFloat, _ y: CGFloat, _ shade: UInt32, _ chest: UInt32, _ wing: CGFloat) {
    at(x, y) {
      poly(shade, -8, 5, -28, 10, -22, 1, -26, -4, -6, -3)
      oval(0, 0, 33, 22, shade)
      oval(3, -4, 24, 13, chest)
      oval(12, 8, 19, 18, shade)
      poly(gold, 20, 10, 28, 6, 20, 5)
      eye(15, 10, 2.2)
      at(-4, 3, 1, wing) {
        for j in 0..<3 {
          oval(-8, CGFloat(j * 4), CGFloat(19 + j * 4), 8, j == 1 ? chest : shade)
        }
      }
    }
  }

  func flight(_ image: CGImage, _ size: CGSize, _ phase: CGFloat) {
    func original() { g.draw(image, in: CGRect(origin: .zero, size: size)) }
    let flap = sin(phase)
    switch id {
    case .valentines:
      line(0xff98a8, 1.6, 27, 45, 48, 17, 74, 45)
      bird(26, 48, ivory, 0xffb1be, -0.85 * flap)
      bird(75, 49, 0xff95ad, ivory, -0.82 * flap)
      letter(50, 16, 0.98)
      charm(51, 61, 7)
    case .winter:
      at(40, 31) {
        for k: CGFloat in [-1, 1] {
          at(11 * k, 0, 1, k * flap * 0.74) {
            for i in 0..<4 {
              oval(
                k * 11, CGFloat(i * 4 - 5), CGFloat(20 + i * 3), 8, i % 2 == 0 ? 0xbfdae9 : ivory)
            }
          }
        }
        oval(0, -4, 29, 34, ivory)
        oval(0, 6, 35, 26, 0xdcedff)
        for k: CGFloat in [-7, 7] {
          oval(k, 6, 14, 15, gold)
          eye(k, 6, 4)
        }
        poly(ink, -3, 3, 3, 3, 0, -3)
        box(-15, -9, 30, 5, 2, 0x3793bf)
        charm(8, -11, 6)
      }
    case .newYear:
      original()
      star(40, 17, 6, 0x245ed2)
      oval(51, 17, 6, 6, ink)
      star(51, 17, 3, ivory, 4)
    case .lunarNewYear:
      original()
      line(gold, 1.4, 38, 16, 47, 8, 53, 11)
      star(22, 28, 5, gold, 4)
      oval(42, 26, 5, 5, ivory)
      eye(43, 26, 1.7)
    case .stPatricks:
      original()
      Art.drawShamrock(g, p(30, 63), 31)
      Art.drawCoin(g, p(30, 10), 9)
    case .holi:
      fan(39, 47, 31, 0xe74c95, 0x7f4bf1)
      fan(39, 47, 21, teal, gold)
      charm(39, 47, 14)
      for x: CGFloat in [23, 39, 55] {
        line(gold, 1, x, 26, x + flap * 5, 8)
        oval(x + flap * 5, 7, 6, 11, red)
      }
    case .easter:
      original()
      Art.drawEgg(
        g, CGRect(x: 12, y: 39, width: 36, height: 50), c(0xffdfa0), c(0xf8799c), style: 2)
      blossom(30, 62, 9, ivory)
    case .spring:
      bird(31, 21, 0x389ce6, 0xffb056, -0.88 * flap)
      line(teal, 1.4, 53, 26, 48, 10)
      blossom(48, 10, 7, 0xff93aa)
    case .nowruz:
      bird(31, 21, 0xfefefe, 0xc9e1f6, -0.73 * flap)
      line(0x267d55, 2, 55, 31, 52, 12)
      oval(49, 17, 8, 4, 0x38bb65)
      oval(56, 21, 7, 4, 0x53b968)
      blossom(52, 12, 5, red)
    case .summer:
      poly(0xff6544, 0, 6, 7, 23, 1, 40, 34, 25)
      oval(43, 24, 57, 34, 0x10a6bf)
      for i in 0..<4 {
        oval(CGFloat(23 + i * 7), 24, 11, CGFloat(24 - i), i % 2 == 0 ? ivory : 0xf86f40)
      }
      oval(59, 26, 13, 13, ivory)
      eye(61, 26, 4)
      poly(gold, 37, 19, 27, 4 + flap * 3, 47, 12)
    case .midAutumn:
      Art.glow(g, p(43, 37), 31, c(gold))
      original()
      box(30, 34, 18, 4, 2, red)
      star(17, 34, 7, gold, 4)
      star(63, 48, 4, ivory, 4)
    case .autumn:
      bird(31, 21, 0x28263b, 0x504060, -0.85 * flap)
      box(33, 23, 16, 4, 2, 0xe26635)
      charm(53, 15, 7)
    case .halloween:
      oval(48, 31, 50, 50, 0xffc367)
      original()
      oval(69, 29, 15, 15, ink)
      poly(ink, 62, 31, 61, 41, 68, 35, 76, 41, 76, 30)
      for x: CGFloat in [66, 72] { oval(x, 30, 2, 4, 0x87f667) }
      star(48, 51, 4, gold)
    case .diwali:
      fan(40, 31, 30, red, gold)
      fan(40, 31, 21, 0x932066, 0xf99242)
      Art.drawDiya(g, p(40, 20), 39)
      for x: CGFloat in [10, 70] { star(x, 32 + flap * 4, 6, ivory, 4) }
    case .thanksgiving:
      original()
      line(0xd5532c, 3, 38, 25, 48, 24, 41, 19)
      line(gold, 2, 36, 24, 22, 16)
    case .hanukkah:
      Art.glow(g, p(17, 20), 20, c(0x7acbff))
      original()
      star(5, 34, 4, gold, 4)
      star(29, 7, 4, ivory, 4)
    case .ramadanEid:
      original()
      for x: CGFloat in [10, 57] {
        line(gold, 1, x, 49, x, 28)
        star(x, 24, 6, gold, 8)
      }
    case .diaDeMuertos:
      original()
      charm(22, 18, 6)
      for x: CGFloat in [9, 35] { star(x, 24, 3, ivory, 4) }
    case .songkran:
      arch(40, 24, 25, [0xff7191, gold, 0x37b9e9])
      original()
      for x: CGFloat in [25, 48] {
        eye(x, 30, 3)
        oval(x - 2, 24, 6, 3, 0xff95aa)
      }
      blossom(58, 37, 9, ivory)
    case .christmas: break
    }
  }
}

extension Theme {
  mutating func illustrate() {
    let key = id
    let colors = lights
    let primary = colors.first ?? Tex.hex(0xffcf60)
    let pigment = NSColor(cgColor: primary)?.usingColorSpace(.sRGB) ?? .orange
    let image = centerpiece.texture.cgImage()
    let old = centerpiece.size
    let canvas = CGSize(width: 180, height: 190)
    let h = key.artHeight
    func anchor(_ point: CGPoint) -> CGPoint {
      CGPoint(x: point.x * 180 / old.width, y: point.y * h / old.height)
    }
    centerpiece.texture = Tex.make(180, 190) { Studio($0, key).landscape(image, canvas) }
    centerpiece.lights = centerpiece.lights.map(anchor)
    centerpiece.topper = centerpiece.topper.map(anchor)
    centerpiece.size = canvas
    centerpiece.scale = 0.84
    if key == .valentines {
      centerpieceName = "Letter"
      flyerName = "Lovebirds"
      greeting = "♥"
      centerpiece.extras = []
      centerpiece.lights = (0...8).map { i in
        let a = CGFloat(i) * .pi / 8
        return CGPoint(x: 90 + 70 * cos(a), y: 96 + 70 * sin(a))
      }
      centerpiece.topper = CGPoint(x: 90, y: 92)
      centerpiece.topperTexture = nil
      centerpiece.rays = false
      centerpiece.topperHalo = false
      let mail = Tex.make(44, 44) { Studio($0, key).letter(22, 22, 1) }
      items = [mail, Art.heartParticle(0xe64265)]
    }
    let token = Tex.make(28, 28) { Studio($0, key).charm(14, 14, 11) }
    particles.charm = token
    particles.detailedChance = min(46, particles.detailedChance + 10)
    particles.count *= 0.9
    particles.sway *= key.rhythm.sway
    particles.spin *= key.rhythm.spin
    particles.fall *= key.rhythm.fall
    if key == .valentines {
      let petal = Tex.make(24, 24) { ctx in
        let a = Studio(ctx, key)
        a.oval(11, 12, 13, 19, 0xff7895)
        a.poly(0xffb4b5, 5, 15, 8, 20, 19, 22, 15, 12)
      }
      particles.detailed = [petal, petal, Art.heartParticle(0xff7da2)]
      particles.detailedChance = 53
      particles.count = 0.44
      particles.flutter = true
      particles.sway = 1.85
      particles.fall = 0.61
    }
    vehicle.charm = token
    if var f = flyer {
      switch key {
      case .valentines:
        f.size = CGSize(width: 104, height: 72)
        f.drop = CGPoint(x: 0, y: -22)
      case .winter: f.size = CGSize(width: 80, height: 62)
      case .summer:
        f.size = CGSize(width: 74, height: 48)
        f.segmentOrigin = CGPoint(x: -31, y: 0)
        flyerName = "Koi kite"
      case .diwali:
        f.size = CGSize(width: 80, height: 62)
        f.frameTime = 0.15
        flyerName = "Diya"
      case .holi:
        f.size = CGSize(width: 78, height: 80)
        flyerName = "Pinwheel"
      case .diaDeMuertos: f.flock = [.zero, CGPoint(x: -43, y: 19), CGPoint(x: -51, y: -23)]
      default: break
      }
      let size = f.size
      let images = f.frames.map { $0.cgImage() }
      let wings = [ThemeID.valentines, .winter, .spring, .nowruz, .autumn].contains(key)
      let n = wings ? 8 : max(images.count, [.holi, .summer].contains(key) ? 4 : 1)
      if wings { f.frameTime = key == .winter ? 0.11 : 0.075 }
      f.frames = (0..<n).map { i in
        Tex.make(size.width, size.height) {
          Studio($0, key).flight(images[i % images.count], size, CGFloat(i) * 2 * .pi / CGFloat(n))
        }
      }
      f.glitterColor = pigment
      f.bobSpeed *= key.flightSpeed
      flyer = f
    }
  }
}

extension ThemeID {
  func sweeper(_ color: UInt32, spray: UInt32 = 0xffffff, variation: CGFloat = 0) -> VehicleArt {
    let cart = Tex.make(84, 60) { Studio($0, self).cart(color) }
    let brush = ![
      ThemeID.christmas, .winter, .summer, .songkran, .autumn, .thanksgiving, .midAutumn,
    ].contains(self)
    return VehicleArt(
      texture: cart, size: CGSize(width: 84, height: 60),
      beacon: nil, toolTip: CGPoint(x: 78, y: 10), exhaust: nil,
      sprayColor: Art.ns(spray), sprayColorRange: variation,
      spinBrush: brush ? CGPoint(x: 73, y: 11) : nil)
  }
  var artHeight: CGFloat {
    switch self {
    case .holi, .thanksgiving, .songkran, .nowruz: return 119
    case .halloween, .stPatricks: return 132
    case .hanukkah, .diaDeMuertos: return 155
    default: return 190
    }
  }
  var flightSpeed: CGFloat {
    switch self {
    case .valentines, .ramadanEid, .midAutumn, .winter: return 0.74
    case .newYear, .halloween, .summer, .spring: return 1.17
    default: return 1
    }
  }
}
