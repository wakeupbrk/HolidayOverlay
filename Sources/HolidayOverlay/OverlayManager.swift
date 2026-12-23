import AppKit
import SpriteKit
import Combine

/// Borderless, transparent, click-through panel covering one display.
final class OverlayPanel: NSPanel {
    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        // Just above the Dock (so the drift can sit on it) and below the menu bar.
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.dockWindow)) + 1)
        // All desktop Spaces, but deliberately not full-screen ones (no .fullScreenAuxiliary).
        // Belongs to the desktop Space only, so macOS slides it away with the desktop and never
        // shows it over full-screen apps.
        collectionBehavior = [.stationary, .ignoresCycle, .fullScreenNone]
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        animationBehavior = .none
        isExcludedFromWindowsMenu = true
        setFrame(screen.frame, display: false)
    }
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// SKView that accepts the first click without activating the app.
final class OverlaySKView: SKView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// Owns one overlay per display and everything about showing, hiding, pausing and layout.
final class OverlayManager {
    static let shared = OverlayManager()

    private struct Overlay {
        let panel: OverlayPanel
        let view: OverlaySKView
        let scene: HolidayScene
        let lights: LightsPanel

        /// Bring both windows on screen, lights underneath so snow falls in front of them.
        func orderFront() {
            lights.orderFrontRegardless()
            panel.orderFrontRegardless()
        }
        func orderOut() {
            panel.orderOut(nil)
            lights.orderOut(nil)
        }
        /// Fade both windows (the window server animates this, so it stays smooth while we resume).
        func setWindowAlpha(_ alpha: CGFloat, duration: TimeInterval) {
            guard duration > 0 else { panel.alphaValue = alpha; lights.alphaValue = alpha; return }
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = duration
                ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
                panel.animator().alphaValue = alpha
                lights.animator().alphaValue = alpha
            }
        }
    }

    private let settings = Settings.shared
    private var overlays: [CGDirectDisplayID: Overlay] = [:]
    private var dock: DockInfo?
    private var dockTimer: Timer?
    /// The theme on screen now (follows the calendar unless the user pinned one).
    private(set) var currentTheme: ThemeID = Settings.shared.activeThemeID
    private var bag = Set<AnyCancellable>()
    private var visible = false
    private var screensAsleep = false
    private var sessionLocked = false
    /// Displays currently showing a full-screen app; their overlays are hidden.
    private var fullScreenDisplays = Set<CGDirectDisplayID>()

    func start() {
        let nc = NotificationCenter.default
        nc.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            self?.rebuild()
        }
        nc.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            let lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            for overlay in self.overlays.values { overlay.scene.lowPower = lowPower }
        }
        let ws = NSWorkspace.shared.notificationCenter
        ws.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in
            self?.screensAsleep = true; self?.updatePaused()
        }
        ws.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.screensAsleep = false; self?.updatePaused()
        }
        ws.addObserver(forName: NSWorkspace.sessionDidResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.sessionLocked = true; self?.updatePaused()
        }
        ws.addObserver(forName: NSWorkspace.sessionDidBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.sessionLocked = false; self?.updatePaused()
        }
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                DockGeometry.invalidateRunningApps()
                // the Dock animates the new tile in; re-measure once it settles
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self?.refreshDock() }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { self?.refreshDock() }
            }
        }
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didActivateApplicationNotification] {
            ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.checkFullScreenSoon()
            }
        }
        let dnc = DistributedNotificationCenter.default()
        dnc.addObserver(forName: .init("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in
            self?.sessionLocked = true; self?.updatePaused()
        }
        dnc.addObserver(forName: .init("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            self?.sessionLocked = false; self?.updatePaused()
        }

        // @Published fires before the value is stored, so apply on the next runloop turn.
        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.settingsChanged() }
            .store(in: &bag)

        if settings.enabled { show() }
    }

    private func settingsChanged() {
        if settings.enabled != visible {
            settings.enabled ? show() : hide()
        }
        refreshTheme()
        for o in overlays.values {
            o.scene.apply(settings)
            applyLights(o)
        }
    }

    /// Switch every display to the theme that should be showing (date change or user choice).
    private func refreshTheme() {
        let id = settings.activeThemeID
        guard id != currentTheme else { return }
        currentTheme = id
        for o in overlays.values {
            o.scene.applyTheme(id.theme, animated: visible)
            applyLights(o)
        }
    }

    private func applyLights(_ o: Overlay) {
        guard let screen = NSScreen.screens.first(where: { $0.displayID == o.scene.displayID }) else { return }
        o.lights.layout(on: screen, style: settings.lightStyle, theme: currentTheme.theme)
        if visible { o.lights.setVisible(settings.lights) }
    }

    func toggle() { settings.enabled.toggle() }

    func sendSanta() {
        if !settings.santa { settings.santa = true }
        if !settings.enabled {
            settings.enabled = true
            show()
        }
        let target = overlays.values.first { $0.scene.isDockScreen } ?? overlays.values.first
        target?.scene.apply(settings)
        target?.scene.launchSanta()
    }

    /// Send the snowplow along the Dock. Returns false if the Dock isn't somewhere it can drive.
    func sendPlow() -> Bool {
        if !settings.enabled { settings.enabled = true; show() }
        refreshDock()
        let target = overlays.values.first { $0.scene.isDockScreen }
        return target?.scene.sendPlow() ?? false
    }

    // MARK: Show / hide

    private func show() {
        visible = true
        fullScreenDisplays = FullScreenDetector.displaysShowingFullScreenApps()
        rebuild()
        for (id, o) in overlays {
            if !fullScreenDisplays.contains(id) { o.orderFront() }
            fadeIn(o)
        }
        updatePaused()
        startDockPolling()
    }

    private func fadeIn(_ o: Overlay) {
        o.lights.setVisible(settings.lights)
        o.scene.root.run(.fadeIn(withDuration: 0.8), withKey: "fade")
    }

    private func hide() {
        visible = false
        dockTimer?.invalidate(); dockTimer = nil
        for o in overlays.values {
            o.panel.ignoresMouseEvents = true
            o.lights.setVisible(false)
            o.scene.root.run(.sequence([.fadeOut(withDuration: 0.7), .run { [weak self] in
                guard let self = self, !self.visible else { return }
                // Fully stop rendering: pause the view and take the window off screen.
                o.view.isPaused = true
                o.orderOut()
            }]), withKey: "fade")
        }
    }

    private func updatePaused() {
        for (id, o) in overlays {
            let shouldRun = visible && !screensAsleep && !sessionLocked && !fullScreenDisplays.contains(id)
                && (o.panel.occlusionState.contains(.visible) || !o.panel.isVisible)
            if o.view.isPaused == shouldRun { o.view.isPaused = !shouldRun }
        }
    }

    // MARK: Full-screen apps

    /// Hide the overlay on any display whose front Space is a full-screen app; bring it back after.
    private func checkFullScreen() {
        guard visible else { return }
        let now = FullScreenDetector.displaysShowingFullScreenApps()
        guard now != fullScreenDisplays else { return }
        fullScreenDisplays = now
        // The windows live on the desktop Space, so macOS hides and slides them for us. The only
        // job here is placing a window that was created while a full-screen app was in front
        // (it must be first shown on the desktop, or it would belong to the full-screen Space).
        for (id, o) in overlays where !now.contains(id) && !o.panel.isVisible { o.orderFront() }
        updatePaused()
    }

    /// After a Space switch, check a few times in quick succession: the window list settles
    /// partway through the swipe animation, and catching it early keeps the return seamless.
    private func checkFullScreenSoon() {
        checkFullScreen()
        for delay in [0.1, 0.25, 0.45, 0.75, 1.2] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in self?.checkFullScreen() }
        }
    }

    // MARK: Screens & Dock

    private func startDockPolling() {
        dockTimer?.invalidate()
        let t = Timer(timeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self, !self.screensAsleep, !self.sessionLocked else { return }
            self.refreshDock()
            self.checkFullScreen()
            self.refreshTheme()
        }
        t.tolerance = 0.5
        RunLoop.main.add(t, forMode: .common)
        dockTimer = t
    }

    private func refreshDock() {
        let d = DockGeometry.current()
        guard d != dock else { return }
        dock = d
        for o in overlays.values {
            if let screen = NSScreen.screens.first(where: { $0.displayID == o.scene.displayID }) {
                o.scene.updateGeometry(screenFrame: screen.frame, visibleFrame: screen.visibleFrame, dock: d)
                o.scene.apply(settings)
            }
        }
    }

    /// Match overlays to the current set of displays (added, removed, resized).
    func rebuild() {
        dock = DockGeometry.current()
        let screens = NSScreen.screens
        let ids = Set(screens.map(\.displayID))
        for (id, o) in overlays where !ids.contains(id) {
            o.view.isPaused = true
            o.orderOut()
            o.view.presentScene(nil)
            overlays[id] = nil
        }
        for screen in screens {
            let id = screen.displayID
            if let o = overlays[id] {
                o.panel.setFrame(screen.frame, display: false)
                o.scene.updateGeometry(screenFrame: screen.frame, visibleFrame: screen.visibleFrame, dock: dock)
                o.scene.apply(settings)
                applyLights(o)
            } else if visible {
                // New overlays start out transparent. This display may have been connected long after `show()`.
                let o = makeOverlay(for: screen)
                overlays[id] = o
                fadeIn(o)
            }
        }
        updatePaused()
    }

    private func makeOverlay(for screen: NSScreen) -> Overlay {
        let panel = OverlayPanel(screen: screen)
        let view = OverlaySKView(frame: CGRect(origin: .zero, size: screen.frame.size))
        view.allowsTransparency = true
        view.ignoresSiblingOrder = true
        view.preferredFramesPerSecond = settings.motion.fps(active: false, lowPower: ProcessInfo.processInfo.isLowPowerModeEnabled)
        view.shouldCullNonVisibleNodes = false  // everything is on screen; culling checks are wasted work
        view.autoresizingMask = [.width, .height]
        panel.contentView = view

        let scene = HolidayScene(screenFrame: screen.frame, visibleFrame: screen.visibleFrame, displayID: screen.displayID, dock: dock,
                                 theme: currentTheme.theme)
        scene.overlayWindow = panel
        scene.root.alpha = 0
        scene.onSantaLaunch = { [weak scene] in if scene?.theme.bells == true { SoundPlayer.shared.playJingle() } }
        scene.onPresentPop = { SoundPlayer.shared.playPop() }
        scene.apply(settings)
        view.presentScene(scene)
        let lights = LightsPanel()
        lights.layout(on: screen, style: settings.lightStyle, theme: currentTheme.theme)
        lights.setVisible(false, animated: false)
        let overlay = Overlay(panel: panel, view: view, scene: scene, lights: lights)
        overlay.panel.alphaValue = 1; overlay.lights.alphaValue = 1
        if visible && !fullScreenDisplays.contains(screen.displayID) { overlay.orderFront() }
        NotificationCenter.default.addObserver(forName: NSWindow.didChangeOcclusionStateNotification,
                                               object: overlay.panel, queue: .main) { [weak self] _ in
            self?.updatePaused()   // stop drawing while the desktop isn't on screen
        }
        return overlay
    }
}

/// Detects full-screen Spaces without any permission. On a normal desktop these windows cover each
/// display: the Dock's own window, Finder's desktop-icons window and the Wallpaper process's window.
/// In a full-screen Space all three are gone. (Verified against a real full-screen window.)
enum FullScreenDetector {
    static func displaysShowingFullScreenApps() -> Set<CGDirectDisplayID> {
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]],
              !list.isEmpty else { return [] }
        let dockLevel = Int(CGWindowLevelForKey(.dockWindow))
        let iconLevel = Int(CGWindowLevelForKey(.desktopIconWindow))
        var desktopMarkers: [CGRect] = []
        for w in list {
            let owner = w[kCGWindowOwnerName as String] as? String ?? ""
            let layer = w[kCGWindowLayer as String] as? Int ?? 0
            let isMarker = (owner == "Dock" && layer == dockLevel)
                || (owner == "Finder" && layer == iconLevel)
                || owner == "Wallpaper"
            guard isMarker, let b = w[kCGWindowBounds as String] as? NSDictionary,
                  let r = CGRect(dictionaryRepresentation: b) else { continue }
            desktopMarkers.append(r)
        }
        var result = Set<CGDirectDisplayID>()
        for screen in NSScreen.screens {
            let bounds = CGDisplayBounds(screen.displayID)
            let covered = desktopMarkers.contains { r in
                let i = r.intersection(bounds)
                return !i.isNull && i.width * i.height > bounds.width * bounds.height * 0.5
            }
            if !covered { result.insert(screen.displayID) }
        }
        return result
    }
}
