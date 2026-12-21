import ServiceManagement
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBar: MenuBarController?
    private var hotKey: HotKey?

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if canImport(Sparkle)
        Updates.shared.start()
        #endif
        OverlayManager.shared.start()
        menuBar = MenuBarController()
        hotKey = HotKey { OverlayManager.shared.toggle() }
    }
}

if let i = CommandLine.arguments.firstIndex(of: "--panel-snapshot"), i + 1 < CommandLine.arguments.count {
    _ = NSApplication.shared
    exit(PanelSnapshot.run(CommandLine.arguments[i + 1]))
}
if CommandLine.arguments.contains("--debug-windows") {
    let l = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
    for w in l { print(w[kCGWindowOwnerName as String] ?? "<no owner>", w[kCGWindowLayer as String] ?? "?", w[kCGWindowOwnerPID as String] ?? "?") }
    print("full-screen displays:", FullScreenDetector.displaysShowingFullScreenApps())
    exit(0)
}
if CommandLine.arguments.contains("--debug-dock") {
    print("estimate:", DockGeometry.estimatedLength(tile: 43), "info:", DockGeometry.current().map { "\($0.barRect) exact=\($0.exact)" } ?? "nil")
    exit(0)
}
if let i = CommandLine.arguments.firstIndex(of: "--calendar"), i + 1 < CommandLine.arguments.count, let year = Int(CommandLine.arguments[i + 1]) {
    // Prints each run of days that share a theme, with every opt-in theme turned on.
    let cal = Calendar(identifier: .gregorian)
    let all = Set(ThemeID.allCases.filter(\.optIn))
    var day = cal.date(from: DateComponents(year: year, month: 1, day: 1, hour: 12))!
    var runStart = day, current = ThemeCalendar.theme(on: day, optIns: all)
    let f = DateFormatter(); f.dateFormat = "MMM d"
    while cal.component(.year, from: day) == year {
        let next = cal.date(byAdding: .day, value: 1, to: day)!
        let t = ThemeCalendar.theme(on: next, optIns: all)
        if t != current || cal.component(.year, from: next) != year {
            print("\(f.string(from: runStart)) – \(f.string(from: day)): \(current.emoji) \(current.title)")
            runStart = next; current = t
        }
        day = next
    }
    exit(0)
}
if CommandLine.arguments.contains("--relink-login") {
    // Re-register the login item so it points at this copy of the app (after moving it).
    let svc = SMAppService.mainApp
    try? svc.unregister()
    do { try svc.register(); print("login item:", svc.status == .enabled ? "enabled" : "status \(svc.status.rawValue)") }
    catch { print("login item error:", error.localizedDescription) }
    exit(0)
}
if CommandLine.arguments.contains("--snapshot") {
    _ = NSApplication.shared
    exit(Snapshot.run(CommandLine.arguments))
}

// Only one overlay at a time: a second copy (from any build) would draw a second scene on top.
let lockPath = (NSTemporaryDirectory() as NSString).appendingPathComponent("HolidayOverlay.lock")
let lockFD = open(lockPath, O_CREAT | O_RDWR, 0o600)
if lockFD < 0 || flock(lockFD, LOCK_EX | LOCK_NB) != 0 {
    print("Holiday Overlay is already running; this copy is quitting.")
    exit(0)
}
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)   // menu bar only, no Dock icon
app.run()
