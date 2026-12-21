import AppKit

typealias F = CGFloat
var g: CGContext!
func color(_ n: Int, _ a: F = 1) -> NSColor {
  NSColor(
    srgbRed: F(n >> 16) / 255, green: F((n >> 8) & 255) / 255, blue: F(n & 255) / 255, alpha: a)
}
func pt(_ x: F, _ y: F) -> CGPoint { CGPoint(x: x, y: y) }
func rect(_ x: F, _ y: F, _ w: F, _ h: F) -> CGRect { CGRect(x: x, y: y, width: w, height: h) }
func local(_ x: F, _ y: F, _ s: F = 1, _ body: () -> Void) {
  g.saveGState()
  g.translateBy(x: x, y: y)
  g.scaleBy(x: s, y: s)
  body()
  g.restoreGState()
}
func gradient(_ a: CGPoint, _ b: CGPoint, _ colors: [Int]) {
  let grad = CGGradient(
    colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors.map { color($0).cgColor } as CFArray,
    locations: nil)!
  g.drawLinearGradient(
    grad, start: a, end: b, options: [.drawsAfterEndLocation, .drawsBeforeStartLocation])
}
func dot(_ x: F, _ y: F, _ r: F, _ c: Int, _ a: F = 1) {
  g.setFillColor(color(c, a).cgColor)
  g.fillEllipse(in: rect(x - r, y - r, 2 * r, 2 * r))
}
func glow(_ x: F, _ y: F, _ r: F, _ c: Int, _ strength: F = 0.7) {
  let grad = CGGradient(
    colorsSpace: CGColorSpaceCreateDeviceRGB(),
    colors: [color(c, strength).cgColor, color(c, 0).cgColor] as CFArray, locations: nil)!
  g.drawRadialGradient(
    grad, startCenter: pt(x, y), startRadius: 0, endCenter: pt(x, y), endRadius: r, options: [])
}
func line(_ c: Int, _ w: F, _ ps: CGPoint...) {
  g.setStrokeColor(color(c).cgColor)
  g.setLineWidth(w)
  g.setLineCap(.round)
  g.setLineJoin(.round)
  g.addLines(between: ps)
  g.strokePath()
}
func shape(_ c: Int, _ ps: CGPoint...) {
  g.setFillColor(color(c).cgColor)
  g.addLines(between: ps)
  g.closePath()
  g.fillPath()
}
func star(_ x: F, _ y: F, _ r: F, _ c: Int, _ n: Int = 4) {
  let points = (0..<(2 * n)).map { i -> CGPoint in
    let a = F(i) * .pi / F(n)
    let d = i % 2 == 0 ? r : r * (n == 4 ? 0.29 : 0.51)
    return pt(x + sin(a) * d, y + cos(a) * d)
  }
  g.setFillColor(color(c).cgColor)
  g.addLines(between: points)
  g.fillPath()
}
func pine(_ x: F, _ y: F, _ h: F, _ shade: Int) {
  local(x, y, h / 100) {
    line(shade, 5, pt(0, 2), pt(0, 45))
    for i in 0..<4 {
      let w = F(32 - i * 5)
      let b = F(12 + i * 17)
      shape(shade, pt(-w, b), pt(0, b + 37), pt(w, b), pt(0, b - 5))
      shape(
        0xe7faff, pt(-w * 0.67, b + 12), pt(0, b + 37), pt(w * 0.67, b + 12), pt(4, b + 16),
        pt(-2, b + 10), pt(-7, b + 16))
    }
  }
}
func paint(_ file: String, _ w: Int, _ h: Int, _ scale: Int, _ body: () -> Void) throws {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: w * scale, pixelsHigh: h * scale, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0,
    bitsPerPixel: 0)!
  let context = NSGraphicsContext(bitmapImageRep: rep)!
  NSGraphicsContext.current = context
  g = context.cgContext
  g.scaleBy(x: F(scale), y: F(scale))
  body()
  context.flushGraphics()
  rep.size = NSSize(width: w, height: h)
  try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: file))
}
try paint("Icon.png", 1024, 1024, 1) {
  let edge = CGPath(
    roundedRect: rect(99, 99, 826, 826), cornerWidth: 189, cornerHeight: 189, transform: nil)
  local(0, 0) {
    g.setShadow(
      offset: CGSize(width: 0, height: -13), blur: 27, color: color(0x061a3b, 0.32).cgColor)
    g.addPath(edge)
    g.setFillColor(color(0x13254a).cgColor)
    g.fillPath()
  }
  g.addPath(edge)
  g.clip()
  gradient(pt(400, 925), pt(610, 99), [0x202463, 0x166aa0, 0x11adaf, 0x113268])
  glow(175, 774, 460, 0x4fffd4, 0.58)
  glow(880, 850, 510, 0x806bff, 0.6)
  let globe = rect(185, 206, 654, 654)
  local(0, 0) {
    g.setShadow(
      offset: CGSize(width: 0, height: -13), blur: 32, color: color(0x111c4f, 0.7).cgColor)
    dot(512, 533, 327, 0xf3fcff)
  }
  local(0, 0) {
    g.addEllipse(in: globe)
    g.clip()
    gradient(pt(512, 863), pt(512, 267), [0x144483, 0x227eb4, 0x71efe1, 0xffeda3])
    for i in 0..<55 {
      dot(F(199 + i * 137 % 622), F(300 + i * 79 % 530), F(i % 5 + 3), 0xffffff, 0.8)
    }
    pine(253, 312, 238, 0x267d94)
    pine(764, 330, 236, 0x227e9b)
    dot(327, -250, 653, 0xc6ecff)
    dot(733, -280, 687, 0xffffff)
    for i in 0..<3 {
      let w = F(207 - 40 * i)
      let y = F(354 + i * 99)
      let tree = CGMutablePath()
      tree.move(to: pt(512, y + 187))
      tree.addQuadCurve(to: pt(512 - w, y), control: pt(512 - w * 0.65, y + 42))
      tree.addQuadCurve(to: pt(512 + w, y), control: pt(512, y - 74))
      tree.addQuadCurve(to: pt(512, y + 187), control: pt(512 + w * 0.65, y + 42))
      local(0, 0) {
        g.setShadow(
          offset: CGSize(width: 0, height: -12), blur: 11, color: color(0x041f46, 0.5).cgColor)
        g.setFillColor(color(0x053b50).cgColor)
        g.addPath(tree)
        g.fillPath()
        g.addPath(tree)
        g.clip()
        gradient(pt(410, y + 110), pt(610, y - 20), [0x41f6bb, 0x008775, 0x00405a])
        line(
          0xe8fff6, 20, pt(512 - w, y + 8), pt(512 - w * 0.44, y - 18), pt(512, y - 22),
          pt(512 + w * 0.46, y - 18), pt(512 + w, y + 10))
      }
      for j in 0..<3 {
        let x = 512 + F(j - 1) * w * 0.52
        let cy = y + F(j == 1 ? 14 : 37)
        dot(x, cy, 20, [0xff4762, 0xffcc47, 0xff6579][(j + i) % 3])
        dot(x - 6, cy + 7, 6, 0xfff7d9)
      }
    }
    glow(512, 724, 122, 0xffda69)
    star(512, 724, 86, 0xffb42a, 5)
    star(512, 731, 70, 0xffed83, 5)
    star(343, 640, 40, 0xffffff)
    star(693, 675, 31, 0xffffff)
    g.setStrokeColor(color(0xf5ffff, 0.65).cgColor)
    g.setLineWidth(33)
    g.strokeEllipse(in: globe)
    g.setStrokeColor(color(0xffffff, 0.9).cgColor)
    g.setLineCap(.round)
    g.setLineWidth(22)
    g.addArc(center: pt(512, 533), radius: 282, startAngle: 2.13, endAngle: 2.69, clockwise: false)
    g.strokePath()
  }
  g.setStrokeColor(color(0xe3ffff).cgColor)
  g.setLineWidth(9)
  g.strokeEllipse(in: globe)
  local(0, 0) {
    let base = CGPath(
      roundedRect: rect(266, 182, 492, 115), cornerWidth: 50, cornerHeight: 50, transform: nil)
    g.setShadow(
      offset: CGSize(width: 0, height: -10), blur: 14, color: color(0x193063, 0.6).cgColor)
    g.addPath(base)
    g.setFillColor(color(0xef8422).cgColor)
    g.fillPath()
    g.addPath(base)
    g.clip()
    gradient(pt(266, 0), pt(758, 0), [0xcd6124, 0xffcc57, 0xfff1a4, 0xffc455, 0xc76726])
    line(0x8d3d26, 13, pt(273, 211), pt(750, 211))
  }
  star(806, 769, 63, 0xffffff)
  star(203, 316, 35, 0xffffc6)
}
func caption(_ str: String, _ y: F, _ size: F, _ weight: NSFont.Weight, _ col: Int) {
  let font = NSFont.systemFont(ofSize: size, weight: weight)
  let attrs: [NSAttributedString.Key: Any] = [
    .font: NSFont(descriptor: font.fontDescriptor.withDesign(.rounded)!, size: size)!,
    .foregroundColor: color(col),
  ]
  let text = str as NSString
  text.draw(at: pt(340 - text.size(withAttributes: attrs).width / 2, y), withAttributes: attrs)
}
for scale in 1...2 {
  try paint(scale == 1 ? "Winter.png" : "Winter@2x.png", 680, 420, scale) {
    gradient(pt(0, 420), pt(0, 0), [0x82cce8, 0xd6f3f7, 0xfff0df, 0xffb3a5])
    glow(340, 290, 265, 0xffffff, 0.72)
    for i in 0..<94 { dot(F(i * 193 % 680), F(i * 71 % 420), F(i % 4 + 2) / 2, 0xffffff, 0.83) }
    for (x, y) in [
      (77, 305), (119, 337), (581, 315), (615, 263), (47, 229), (295, 129), (405, 154),
    ] {
      star(F(x), F(y), 8, 0xffffff)
    }
    for i in 0...3 {
      let x = F(i * 170)
      func wire(_ t: F) -> CGPoint { pt(x + 170 * t, 423 - 108 * t * (1 - t)) }
      for k in 0..<40 { line(0x205469, 1.6, wire(F(k) / 40), wire(F(k + 1) / 40)) }
      for k in 0..<6 {
        let a = wire((F(k) + 0.5) / 6)
        let c = [0xf55262, 0xffaf20, 0x14b38d, 0x617bef][(i * 6 + k) % 4]
        line(0x18465b, 3, pt(a.x, a.y), pt(a.x, a.y - 5))
        glow(a.x, a.y - 10, 15, 0xffed98)
        dot(a.x, a.y - 10, 5.2, c)
        dot(a.x - 1, a.y - 8, 1.6, 0xffffff)
      }
    }
    caption("Holiday Overlay", 316, 36, .heavy, 0x123858)
    caption("Drag the app to Applications to install", 288, 17, .medium, 0x335470)
    line(0x087b80, 5, pt(296, 211), pt(380, 211))
    line(0x087b80, 5, pt(365, 225), pt(380, 211), pt(365, 197))
    for i in 0..<8 {
      let x = F(i * 100)
      let y = F(80 + i * 37 % 42)
      shape(0x94b4d4, pt(x - 104, 21), pt(x, y), pt(x + 110, 21))
      shape(
        0xfff6ee, pt(x - 34, y - 23), pt(x, y), pt(x + 34, y - 23), pt(x + 4, y - 13),
        pt(x - 8, y - 21))
    }
    for i in 0..<32 { pine(F(i * 23), 24, F(30 + i * 31 % 57), 0x487f99) }
    dot(150, -1150, 1207, 0xebf9ff)
    dot(550, -1150, 1213, 0xffffff)
    for (x, y, h) in [(19, 14, 174), (70, 33, 111), (640, 19, 165), (602, 36, 109), (676, 3, 122)] {
      pine(F(x), F(y), F(h), 0x155563)
    }
    for (x, y) in [(182, 40), (445, 43), (513, 45)] {
      local(F(x), F(y)) {
        shape(0xa75243, pt(0, 0), pt(0, 30), pt(21, 51), pt(42, 30), pt(42, 0))
        line(0x343c67, 8, pt(-5, 28), pt(21, 54), pt(47, 28))
        line(0xffffff, 5, pt(-6, 32), pt(21, 58), pt(48, 32))
        for j in 0...1 {
          let u = F(j * 18 + 12)
          glow(u, 17, 19, 0xff9731)
          line(0xffed88, 8, pt(u, 14), pt(u, 21))
        }
      }
    }
    dot(332, -1490, 1534, 0xc2e5f2)
    dot(190, -1495, 1530, 0xf1fbff)
    dot(581, -1486, 1524, 0xe1f3ff)
  }
}
