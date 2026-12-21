import SpriteKit

_ = NSApplication.shared
let snow = DockSnowNode()
var count = 0
for tile: CGFloat in [16, 24, 43, 64, 96, 128] {
  for pref: CGFloat in [16, 43, 64, 74, 96, 128] {
    for autohide in [true, false] {
      for fps: CGFloat in [15, 20, 30, 60] {
        let bar = CGRect(x: 100, y: 0, width: 1200, height: tile + 20)
        let dock = DockInfo(
          screenID: 1, edge: .bottom, autohide: autohide, barRect: bar, exact: false, tile: tile,
          zoom: max(tile, pref))
        snow.place(on: bar)
        for x: CGFloat in [100, 700, 1299] {
          for _ in 0..<Int(fps) {
            snow.followDock(dock, bar: bar, cursor: CGPoint(x: x, y: tile / 2), dt: 1 / fps)
          }
          let lift = snow.lift(at: x)
          precondition(lift.isFinite && lift >= 0 && lift <= max(0, pref - tile))
          precondition((pref > tile) == (lift > 0))
          precondition(snow.lift(at: x + 500) == 0)
          for _ in 0..<Int(fps) { snow.followDock(dock, bar: bar, cursor: nil, dt: 1 / fps) }
          precondition(snow.lift(at: x) == 0)
          count += 1
        }
      }
    }
  }
}
print(count, "Dock profile cases passed")
