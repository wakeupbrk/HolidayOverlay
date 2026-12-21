import SpriteKit

/// One scene per display. Coordinates are points with the origin at the display's bottom-left.
final class HolidayScene: SKScene {
    let displayID: CGDirectDisplayID
    private(set) var screenFrame: CGRect
    private(set) var visibleFrame: CGRect
    private(set) var dock: DockInfo?

    /// Everything hangs off `root` so the whole overlay can fade as one.
    let root = SKNode()
    let snow = SnowLayer()
    let dockSnow = DockSnowNode()
    private(set) var tree: TreeNode
    private(set) var theme: Theme
    let santa = SantaController()

    weak var overlayWindow: NSWindow?
    /// For offscreen snapshots: a fixed cursor (scene coords) instead of the real mouse.
    var cursorOverride: CGPoint?
    var onSantaLaunch: (() -> Void)?
    var onPresentPop: (() -> Void)?

    private(set) var showSnow = true, showLights = true, showTree = true, showSanta = true
    private var santaFrequencyDelay: () -> Double = { Double.random(in: 30...60) }

    private var lastUpdate: TimeInterval = 0
    private var time: CGFloat = 0
    private var nextSantaAt: CGFloat = .random(in: 8...16)
    private var lastCursor: CGPoint?
    private var cursorVelocity = CGVector.zero
    private var interactive = false
    private var dockReveal: CGFloat = 1
    private var dockRevealTarget: CGFloat = 1
    private var revealTimer: CGFloat = 0
    private var treePlaced = false

    // Snowplow state
    private var plow: SnowPlowNode?
    private var plowFrom: CGFloat = 0, plowTo: CGFloat = 0
    private var plowT: CGFloat = 0, plowDuration: CGFloat = 1
    private var pileDumped = false
    private var nextAutoSweepAt: CGFloat?
    private var lastSweepAt: CGFloat = 0
    private var snowAmount: CGFloat = 0.5
    var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    private var motion = MotionMode.adaptive
    private var smoothUntil: CGFloat = 0
    private var currentFPS = 0
    private static let debug = ProcessInfo.processInfo.environment["HOLIDAY_DEBUG"] != nil
    private var debugFrames = 0, debugStart: CGFloat = 0

    /// Ask for full 60 fps for at least `seconds` (used after clicks and other bursts of motion).
    func requestSmooth(for seconds: CGFloat = 2.5) { smoothUntil = max(smoothUntil, time + seconds) }

    var isDockScreen: Bool { dock?.screenID == displayID }
    private var groundY: CGFloat { tree.position.y + 5 }
    private var treeX: CGFloat? { isDockScreen && showTree ? tree.position.x : nil }

    init(screenFrame: CGRect, visibleFrame: CGRect, displayID: CGDirectDisplayID, dock: DockInfo?, theme: Theme = ThemeID.christmas.theme) {
        self.theme = theme
        tree = TreeNode(art: theme.centerpiece, ground: theme.drift)
        self.displayID = displayID
        self.screenFrame = screenFrame
        self.visibleFrame = visibleFrame
        self.dock = dock
        super.init(size: screenFrame.size)
        backgroundColor = .clear
        scaleMode = .resizeFill
        anchorPoint = .zero

        addChild(root)
        snow.zPosition = 100
        dockSnow.zPosition = 40
        tree.zPosition = 50
        snow.style = theme.particles
        dockSnow.style = theme.drift
        [snow, dockSnow, tree].forEach(root.addChild)
        santa.layer = root
        santa.theme = theme
        layoutContents()
        snow.prefill()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: Layout

    func updateGeometry(screenFrame: CGRect, visibleFrame: CGRect, dock: DockInfo?) {
        let sizeChanged = screenFrame.size != self.screenFrame.size
        self.screenFrame = screenFrame
        self.visibleFrame = visibleFrame
        self.dock = dock
        if sizeChanged { size = screenFrame.size }
        layoutContents()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        if oldSize != size { layoutContents() }
    }

    private func layoutContents() {
        snow.resize(to: size)
        santa.size = size

        guard let dock = dock, isDockScreen else {
            dockSnow.isHidden = true
            tree.isHidden = true
            return
        }
        let bar = dock.barRect.offsetBy(dx: -screenFrame.minX, dy: -screenFrame.minY)
        let margin: CGFloat = 95
        switch dock.edge {
        case .bottom:
            dockSnow.isHidden = false
            dockSnow.place(on: bar)
            var x = bar.maxX + margin
            if x > size.width - margin { x = size.width - margin }
            placeTree(at: CGPoint(x: x, y: 2))
        case .left:
            dockSnow.isHidden = true
            placeTree(at: CGPoint(x: size.width - margin, y: 2))
        case .right:
            dockSnow.isHidden = true
            placeTree(at: CGPoint(x: size.width - bar.width - margin, y: 2))
        }
        tree.isHidden = !showTree
        dockRevealTarget = dock.autohide ? 0 : 1
        if !dock.autohide { dockReveal = 1 }
        applyDockReveal()
    }

    /// Glide the tree when the Dock changes length instead of jumping.
    private func placeTree(at p: CGPoint) {
        guard treePlaced else { tree.position = p; treePlaced = true; return }
        guard hypot(tree.position.x - p.x, tree.position.y - p.y) > 0.5 else { return }
        let move = SKAction.move(to: p, duration: 0.35); move.timingMode = .easeInEaseOut
        tree.run(move, withKey: "move")
    }

    private func applyDockReveal() {
        guard let dock = dock, isDockScreen, dock.edge == .bottom else { return }
        let bar = dock.barRect.offsetBy(dx: -screenFrame.minX, dy: -screenFrame.minY)
        let e = dockReveal * dockReveal * (3 - 2 * dockReveal)
        dockSnow.position.y = bar.maxY - 6 - (1 - e) * (bar.height + 4)
        dockSnow.alpha = e
    }

    // MARK: Theme

    /// Swap every piece over to `newTheme` with a quick cross-fade.
    func applyTheme(_ newTheme: Theme, animated: Bool = true) {
        guard newTheme.id != theme.id else { return }
        let swap = { [weak self] in
            guard let self = self else { return }
            self.theme = newTheme
            self.snow.style = newTheme.particles
            self.dockSnow.style = newTheme.drift
            self.santa.clear()
            self.santa.theme = newTheme
            self.cancelPlow()
            let old = self.tree
            let fresh = TreeNode(art: newTheme.centerpiece, ground: newTheme.drift)
            fresh.position = old.position
            fresh.zPosition = old.zPosition
            fresh.isHidden = old.isHidden
            fresh.alpha = old.alpha
            old.removeFromParent()
            self.tree = fresh
            self.root.addChild(fresh)
        }
        guard animated else { swap(); return }
        root.run(.sequence([.fadeAlpha(to: 0, duration: 0.45), .run(swap), .fadeAlpha(to: 1, duration: 0.7)]), withKey: "themeSwap")
        requestSmooth(for: 1.5)
    }

    // MARK: Settings

    func apply(_ s: Settings) {
        motion = s.motion
        showSnow = s.snow; showLights = s.lights; showTree = s.tree; showSanta = s.santa
        snow.amount = CGFloat(s.snowAmount)
        snowAmount = CGFloat(s.snowAmount)
        snow.wind = CGFloat(s.wind)
        santaFrequencyDelay = { s.nextSantaDelay() }
        fadeNode(snow, visible: showSnow)
        fadeNode(tree, visible: showTree && isDockScreen)
        if !showSanta { santa.clear() }
    }

    private func fadeNode(_ node: SKNode, visible: Bool) {
        let key = "visibility"
        if visible {
            guard node.isHidden || node.alpha < 1 else { return }
            if node.isHidden { node.alpha = 0 }
            node.isHidden = false
            node.run(.fadeIn(withDuration: 0.5), withKey: key)
        } else if !node.isHidden {
            node.run(.sequence([.fadeOut(withDuration: 0.5), .hide()]), withKey: key)
        }
    }

    // MARK: Santa

    func launchSanta() {
        guard isDockScreen || dock == nil, !santa.isFlying else { return }
        santa.launch()
        onSantaLaunch?()
        nextSantaAt = time + CGFloat(santaFrequencyDelay()) + 12
    }

    // MARK: Dock snow build-up and the snowplow

    /// The plow can run when the Dock is along the bottom and currently showing.
    private var canPlow: Bool {
        guard let dock = dock, isDockScreen, dock.edge == .bottom, !dockSnow.isHidden else { return false }
        return !dock.autohide || dockReveal >= 1
    }

    private func updateDockSnow(dt: CGFloat) {
        if let plow = plow { updatePlow(plow, dt: dt); return }
        // Snow settles on the Dock while it's snowing: full in ~7 min at the default amount, ~4 at "Blizzard".
        if showSnow { dockSnow.depth += dt * (0.25 + snowAmount) / 300 }
        if dockSnow.depth >= 1, nextAutoSweepAt == nil { nextAutoSweepAt = time + .random(in: 8...40) }
        // Every so often it also comes by early, once there's a decent layer.
        if nextAutoSweepAt == nil, dockSnow.depth > 0.45, time - lastSweepAt > .random(in: 600...900) {
            nextAutoSweepAt = time + .random(in: 0...20)
        }
        if let at = nextAutoSweepAt, time >= at {
            if canPlow { sendPlow() } else { nextAutoSweepAt = time + 15 }
        }
    }

    /// Send the snowplow along the Dock now. Returns false if the Dock isn't where it can drive.
    @discardableResult
    func sendPlow(ltr forced: Bool? = nil) -> Bool {
        guard plow == nil, canPlow, let dock = dock else { return false }
        nextAutoSweepAt = nil
        let bar = dock.barRect.offsetBy(dx: -screenFrame.minX, dy: -screenFrame.minY)
        let ltr = forced ?? Bool.random()
        let p = SnowPlowNode(art: theme.vehicle, pile: Art.mound(theme.drift), puff: theme.landPuff)
        p.xScale = ltr ? 1 : -1
        p.zPosition = 45
        let half = dockSnow.width / 2
        let margin = 40 * SnowPlowNode.scale
        plowFrom = ltr ? dockSnow.position.x - half - margin : dockSnow.position.x + half + margin
        plowTo = ltr ? dockSnow.position.x + half + margin * 1.6 : dockSnow.position.x - half - margin * 1.6
        plowDuration = abs(plowTo - plowFrom) / 125
        plowT = 0
        pileDumped = false
        p.position = CGPoint(x: plowFrom, y: bar.maxY - 3)
        p.alpha = 0
        p.run(.fadeIn(withDuration: 0.4))
        root.addChild(p)
        root.addChild(p.spray); root.addChild(p.exhaust)
        p.spray.targetNode = root; p.exhaust.targetNode = root
        plow = p
        requestSmooth(for: plowDuration + 2)
        return true
    }

    /// Take the vehicle away mid-run (theme change); the layer keeps whatever wasn't cleared yet.
    private func cancelPlow() {
        guard let p = plow else { return }
        plow = nil
        p.removeFromParent(); p.spray.removeFromParent(); p.exhaust.removeFromParent()
        dockSnow.cancelSweep()
    }

    private func updatePlow(_ p: SnowPlowNode, dt: CGFloat) {
        plowT += dt / plowDuration
        let u = min(1, plowT)
        // ease in at the start, constant speed after
        let e = u < 0.08 ? (u * u) / 0.16 : u - 0.04
        p.position.x = plowFrom + (plowTo - plowFrom) * min(1, e / 0.96)
        let x = p.position.x
        let front = dockSnow.lift(at: x + 25)
        let back = dockSnow.lift(at: x - 25)
        p.position.y = dockSnow.position.y + 3 + dockSnow.lift(at: x)
        p.zRotation = atan2(front - back, 50)
        let ltr = p.direction > 0
        let start = dockSnow.position.x - dockSnow.width / 2
        let along = (p.bladeX - start) / max(1, dockSnow.width)
        let progress = max(0, min(1, ltr ? along : 1 - along))
        let onSnow = progress > 0 && progress < 1
        dockSnow.setSwept(progress, leftToRight: ltr)
        p.update(dt: dt, push: onSnow ? 0.25 + dockSnow.depth * 0.75 : 0,
                 pileAmount: onSnow ? progress * (0.3 + dockSnow.depth * 0.7) : (pileDumped ? 0 : (progress >= 1 ? 1 : 0)) * (0.3 + dockSnow.depth * 0.7))
        if progress >= 1 && !pileDumped {
            pileDumped = true
            p.dumpPile(into: root)
            p.spray.particleBirthRate = 0
        }
        if u >= 1 {
            plow = nil
            lastSweepAt = time
            dockSnow.finishSweep()
            p.exhaust.particleBirthRate = 0
            p.run(.sequence([.fadeOut(withDuration: 0.4), .removeFromParent()]))
            let spray = p.spray, exhaust = p.exhaust
            root.run(.sequence([.wait(forDuration: 1.6), .run { spray.removeFromParent(); exhaust.removeFromParent() }]))
        }
    }

    // MARK: Frame loop

    override func update(_ currentTime: TimeInterval) {
        let dt = CGFloat(lastUpdate == 0 ? 1.0 / 60 : min(1.0 / 15, max(0, currentTime - lastUpdate)))
        lastUpdate = currentTime
        time += dt

        // Cursor in scene coordinates (nil when it's on another display).
        let cursor: CGPoint?
        if let c = cursorOverride {
            cursor = c
        } else {
            let m = NSEvent.mouseLocation
            cursor = screenFrame.insetBy(dx: -2, dy: -2).contains(m) ? CGPoint(x: m.x - screenFrame.minX, y: m.y - screenFrame.minY) : nil
        }
        if let c = cursor, let l = lastCursor, dt > 0 {
            let v = CGVector(dx: (c.x - l.x) / dt, dy: (c.y - l.y) / dt)
            let decay = pow(CGFloat(0.6), dt * 60)
            cursorVelocity = CGVector(dx: cursorVelocity.dx * decay + v.dx * (1 - decay),
                                      dy: cursorVelocity.dy * decay + v.dy * (1 - decay))
        } else {
            cursorVelocity = .zero
        }
        lastCursor = cursor

        if showSnow { snow.update(dt: dt, cursor: cursor, cursorVelocity: cursorVelocity) }

        if isDockScreen {
            if showTree { tree.update(dt: dt) }
            updateDockReveal(dt: dt, cursor: cursor)
            if let dock, dock.edge == .bottom {
                let bar = dock.barRect.offsetBy(dx: -screenFrame.minX, dy: -screenFrame.minY)
                dockSnow.followDock(dock, bar: bar, cursor: cursor, dt: dt)
            }
            if showSanta, !santa.isFlying, time >= nextSantaAt { launchSanta() }
            santa.update(dt: dt, treeX: treeX, groundY: groundY)
            updateDockSnow(dt: dt)
        }
        updateMouseCapture(cursor: cursor)
        updateFrameRate()
    }

    private func updateFrameRate() {
        if showSnow && snow.stirred { requestSmooth(for: 0.35) }
        if santa.isFlying || santa.hasFallingPresents || plow != nil || dockReveal > 0 && dockReveal < 1 { requestSmooth(for: 0.5) }
        let fps = motion.fps(active: time < smoothUntil, lowPower: lowPower)
        if HolidayScene.debug {
            debugFrames += 1
            if time - debugStart >= 5 {
                NSLog("HolidayOverlay: %.1f frames/s (target %d)", Double(debugFrames) / Double(time - debugStart), fps)
                debugFrames = 0; debugStart = time
            }
        }
        if fps != currentFPS, let view = view {
            currentFPS = fps
            view.preferredFramesPerSecond = fps
        }
    }

    /// With an auto-hiding Dock, guess whether it's showing from where the cursor is.
    private func updateDockReveal(dt: CGFloat, cursor: CGPoint?) {
        guard let dock = dock, dock.autohide, dock.edge == .bottom else { return }
        let bar = dock.barRect.offsetBy(dx: -screenFrame.minX, dy: -screenFrame.minY)
        if let c = cursor {
            if c.y <= 1.5 && c.x >= bar.minX - 20 && c.x <= bar.maxX + 20 {
                revealTimer += dt
                if revealTimer > 0.12 { dockRevealTarget = 1 }
            } else {
                revealTimer = 0
                let growth = dock.zoom - dock.tile
                let side = max(30, 2 * growth)
                if c.y > bar.maxY + max(12, growth) || c.x < bar.minX - side || c.x > bar.maxX + side {
                    dockRevealTarget = 0
                }
            }
        } else {
            dockRevealTarget = 0
        }
        let step = dt / 0.28
        dockReveal = dockRevealTarget > dockReveal ? min(1, dockReveal + step) : max(0, dockReveal - step)
        applyDockReveal()
    }

    /// Click-through everywhere except over the tree, Santa and presents.
    private func updateMouseCapture(cursor: CGPoint?) {
        var hit = false
        if let c = cursor, root.alpha > 0.5 {
            hit = interactiveTarget(at: c) != nil
        }
        if hit != interactive {
            interactive = hit
            overlayWindow?.ignoresMouseEvents = !hit
        }
    }

    private enum Target { case santa, present(Present), tree }

    private func interactiveTarget(at p: CGPoint) -> Target? {
        guard isDockScreen else { return nil }
        if showSanta, let r = santa.hitRect, r.contains(p) { return .santa }
        if let pr = santa.present(at: p) { return .present(pr) }
        if showTree, !tree.isHidden, tree.hitRect.contains(p) { return .tree }
        return nil
    }

    // MARK: Clicks

    override func mouseDown(with event: NSEvent) {
        handleClick(at: event.location(in: self))
    }

    func handleClick(at p: CGPoint) {
        requestSmooth(for: 3)
        switch interactiveTarget(at: p) {
        case .santa:
            santa.dropPresent(near: treeX, groundY: groundY, bonus: true)
            if let s = santa.sleigh {
                let holder = SKNode()
                holder.xScale = (s.xScale > 0 ? 1 : -1) / abs(s.xScale)
                holder.yScale = 1 / abs(s.yScale)
                holder.position = CGPoint(x: 6, y: 34)
                holder.zPosition = 50
                holder.addChild(Effects.speechBubble(theme.currentGreeting, color: theme.accent))
                s.addChild(holder)
                holder.run(.sequence([.wait(forDuration: 3), .removeFromParent()]))
                Effects.sparkleBurst(at: s.position, in: root, count: 24)
            }
            onSantaLaunch?()
        case .present(let pr):
            santa.pop(pr, groundY: groundY)
            onPresentPop?()
        case .tree:
            if theme.id == .valentines { openValentine() } else { tree.flash() }
        case nil:
            break
        }
    }
}
