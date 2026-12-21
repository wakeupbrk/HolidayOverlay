import SpriteKit

extension HolidayScene {
  /// The card is part of the tree, so switching themes also removes an in-progress reveal.
  func openValentine() {
    guard let heart = theme.particles.charm, tree.childNode(withName: "reveal") == nil else {
      return
    }
    let group = SKNode()
    group.name = "reveal"
    group.zPosition = 80
    group.position = CGPoint(x: 0, y: 4 + 92 * theme.centerpiece.scale)
    tree.addChild(group)

    let lid = SKSpriteNode(
      texture: Art.tex("openFlap", 60, 26) { ctx in
        let a = Studio(ctx, .valentines)
        a.poly(0xffe3c8, 0, 26, 30, 0, 60, 26)
        a.line(0xcc756b, 1, 0, 26, 30, 0, 60, 26)
      }, size: CGSize(width: 55, height: 21))
    lid.anchorPoint = CGPoint(x: 0.5, y: 1)
    lid.position.y = 16
    group.addChild(lid)
    lid.run(
      .sequence([
        .scaleY(to: -1, duration: 0.32), .wait(forDuration: 2.1), .scaleY(to: 1, duration: 0.3),
      ]))

    let count = Settings.shared.motion == .eco || lowPower ? 20 : 28
    let petal = theme.particles.detailed[0]
    let radius = min(72, min(tree.position.x, size.width - tree.position.x) - 10)
    // Sample by arc length to keep petals separated at the two cusps.
    var points: [(CGFloat, CGFloat, CGFloat, CGFloat)] = []
    var distance: CGFloat = 0
    for j in 0...256 {
      let a = CGFloat(j) * 2 * .pi / 256
      let u = sin(a)
      let x = radius * u * u * u
      let y = (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * radius / 16
      if let prev = points.last { distance += hypot(x - prev.0, y - prev.1) }
      points.append((x, y, a, distance))
    }
    var index = 0
    for i in 0..<count {
      let target = distance * CGFloat(i) / CGFloat(count)
      while index + 1 < points.count && points[index].3 < target { index += 1 }
      let (x, y, a, _) = points[index]
      let u = sin(a)
      let small = i % 3 != 0
      let node = SKSpriteNode(
        texture: small ? petal : heart,
        size: CGSize(width: small ? 13 : 19, height: small ? 16 : 19))
      node.zPosition = 1
      node.setScale(0.01)
      group.addChild(node)
      let bloom = SKAction.move(to: CGPoint(x: x, y: y + 162), duration: 0.95)
      bloom.timingMode = .easeOut
      let turn = SKAction.rotate(byAngle: small ? a + 2 : 0, duration: 1.1)
      node.run(
        .sequence([
          .wait(forDuration: 0.19 + 0.12 * abs(u)),
          .group([bloom, turn, .scale(to: 1, duration: 0.54)]),
          .scale(to: 1.18, duration: 0.19), .scale(to: 1, duration: 0.2), .wait(forDuration: 0.62),
          .group([.moveBy(x: u * 26, y: -40, duration: 0.76), .fadeOut(withDuration: 0.76)]),
        ]))
    }
    let seal = SKSpriteNode(texture: heart, size: CGSize(width: 39, height: 39))
    seal.zPosition = 2
    group.addChild(seal)
    seal.run(
      .sequence([
        .wait(forDuration: 0.15), .moveBy(x: 0, y: 158, duration: 0.86),
        .repeat(
          .sequence([.scale(to: 1.25, duration: 0.16), .scale(to: 1, duration: 0.23)]), count: 3),
        .fadeOut(withDuration: 0.45),
      ]))
    group.run(.sequence([.wait(forDuration: 3.3), .removeFromParent()]))
  }
}

extension ThemeID {
  /// Drop, lateral drift, tumble and light spacing are tuned together for each scene.
  var rhythm: (fall: CGFloat, sway: CGFloat, spin: CGFloat, span: CGFloat, sag: CGFloat) {
    switch self {
    case .christmas: return (0.87, 1.1, 0.65, 254, 19)
    case .winter: return (0.71, 1.45, 0.42, 310, 10)
    case .newYear: return (1.22, 0.85, 1.4, 224, 16)
    case .lunarNewYear: return (0.82, 1.32, 0.8, 240, 22)
    case .valentines: return (1, 1, 0.68, 218, 23)
    case .stPatricks: return (0.97, 1.15, 1.2, 265, 17)
    case .holi: return (1.08, 1.28, 1.5, 232, 13)
    case .easter: return (0.78, 0.82, 0.45, 280, 21)
    case .spring: return (0.8, 1.35, 0.83, 248, 18)
    case .summer: return (0.85, 1.22, 0.92, 326, 11)
    case .midAutumn: return (0.65, 1.08, 0.57, 267, 22)
    case .autumn: return (1.05, 1.32, 1.26, 298, 16)
    case .halloween: return (0.89, 1.5, 0.84, 246, 24)
    case .diwali: return (1.14, 0.73, 1.2, 220, 18)
    case .thanksgiving: return (0.82, 0.92, 0.75, 295, 19)
    case .hanukkah: return (0.68, 0.79, 0.54, 272, 13)
    case .ramadanEid: return (0.73, 0.94, 0.4, 304, 23)
    case .nowruz: return (0.93, 1.12, 0.69, 258, 17)
    case .diaDeMuertos: return (0.79, 1.29, 1.31, 230, 21)
    case .songkran: return (1.24, 0.61, 0.22, 280, 14)
    }
  }
}
