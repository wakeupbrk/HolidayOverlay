import AppKit
import SpriteKit

/// Compact contact sheet tile, built from the same textures and nodes as the desktop.
enum ThemePreview {
  static let size = CGSize(width: 536, height: 298)

  static func scene(_ theme: Theme) -> SKScene {
    let s = SKScene(size: size)
    s.backgroundColor = .clear
    let ground = SKSpriteNode(
      texture: Art.drift(theme.drift, width: 340, height: 7, seed: 72),
      size: CGSize(width: 340, height: 13))
    ground.position = CGPoint(x: 170, y: 22)
    s.addChild(ground)
    let tree = TreeNode(art: theme.centerpiece, ground: theme.drift)
    tree.position = CGPoint(x: 427, y: 17)
    tree.setScale(1.24)
    s.addChild(tree)
    let machine = SnowPlowNode(
      art: theme.vehicle, pile: Art.mound(theme.drift), puff: theme.landPuff)
    machine.position = CGPoint(x: 115, y: 25)
    s.addChild(machine)
    let flyer: Flyer = theme.flyer.map { FlyerNode(art: $0) } ?? SleighNode()
    let bounds = flyer.localBounds
    let scale = min(1.56, min(314 / bounds.width, 134 / bounds.height))
    flyer.setScale(scale)
    flyer.position = CGPoint(x: 172 - bounds.midX * scale, y: 168 - bounds.midY * scale)
    flyer.update(dt: 0.17)
    s.addChild(flyer)
    for (i, tex) in theme.items.prefix(3).enumerated() {
      let item = SKSpriteNode(texture: tex, size: theme.itemSize)
      item.position = CGPoint(x: 210 + i * 37, y: 44)
      item.zRotation = CGFloat(i - 1) * 0.1
      s.addChild(item)
    }
    return s
  }

  static func background(_ ctx: CGContext, _ theme: Theme) {
    let tint = theme.lights.first ?? Tex.hex(0x627691)
    Tex.linear(
      ctx, .zero, CGPoint(x: size.width, y: size.height),
      [Tex.hex(0x0c1929), Tex.hex(0x1b2644), Tex.mix(Tex.hex(0x23284b), tint, 0.34)])
    let studio = Studio(ctx, theme.id)
    for i in 0..<54 {
      let x = CGFloat(i * 193 % 536)
      let y = CGFloat(i * 71 % 250)
      ctx.setFillColor(Tex.hex(0xffffff, 0.35))
      ctx.fillEllipse(in: CGRect(x: x, y: y, width: 2, height: 2))
      if i % 9 == 0 { studio.charm(x, y, 4) }
    }
    ctx.setFillColor(Tex.hex(0xffffff, 0.18))
    ctx.fill(CGRect(x: 0, y: 0, width: 536, height: 20))
  }
}
