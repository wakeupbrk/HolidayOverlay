import AppKit
import ApplicationServices

enum DockEdge: String { case bottom, left, right }

struct DockInfo: Equatable {
    var screenID: CGDirectDisplayID
    var edge: DockEdge
    var autohide: Bool
    /// The Dock's bar when shown, in global Cocoa coordinates (origin bottom-left of the primary screen).
    var barRect: CGRect
    /// True when the rect came from the Accessibility API (exact), false when estimated.
    var exact: Bool
    var tile: CGFloat
    var zoom: CGFloat
}

/// Works out where the Dock is without needing any permission.
/// The Dock's edge and size come from the screen's visible frame and the Dock's preferences; the
/// bar's length along that edge is estimated from the number of tiles. If the user happens to have
/// granted Accessibility to this app, the exact frame is read instead (we never prompt for it).
enum DockGeometry {
    private static let domain = "com.apple.dock" as CFString

    private static func pref(_ key: String) -> Any? {
        CFPreferencesCopyAppValue(key as CFString, domain)
    }

    static func current() -> DockInfo? {
        CFPreferencesAppSynchronize(domain)
        let edge = DockEdge(rawValue: (pref("orientation") as? String) ?? "bottom") ?? .bottom
        let autohide = (pref("autohide") as? Bool) ?? false
        let tile = CGFloat((pref("tilesize") as? NSNumber)?.doubleValue ?? 48)
        let magnifies = (pref("magnification") as? Bool) ?? false
        let large = CGFloat((pref("largesize") as? NSNumber)?.doubleValue ?? 64)
        let screens = NSScreen.screens
        guard let primary = screens.first else { return nil }

        // Which screen shows the Dock? The one whose visible frame is inset on the Dock's edge.
        func inset(_ s: NSScreen) -> CGFloat {
            switch edge {
            case .bottom: return s.visibleFrame.minY - s.frame.minY
            case .left: return s.visibleFrame.minX - s.frame.minX
            case .right: return s.frame.maxX - s.visibleFrame.maxX
            }
        }
        let dockScreen = screens.first(where: { inset($0) > 2 }) ?? primary
        let screenID = dockScreen.displayID
        let thickness = autohide || inset(dockScreen) <= 2 ? tile + 20 : inset(dockScreen)

        // A crowded Dock can shrink icons below the configured size. Use the visible
        // inset as an upper bound, without sampling individual applications.
        let actualTile = min(tile, max(1, thickness - 20))
        let zoom = magnifies ? max(actualTile, large) : actualTile
        if var exact = accessibilityFrame(primaryHeight: primary.frame.height) {
            if edge == .bottom && autohide {
                // Accessibility can report an off-screen frame while the Dock is hidden.
                exact.origin.y = dockScreen.frame.minY
                exact.size.height = thickness
            }
            return DockInfo(screenID: screenID, edge: edge, autohide: autohide, barRect: exact, exact: true, tile: actualTile, zoom: zoom)
        }

        let length = estimatedLength(tile: tile)
        let f = dockScreen.frame
        let rect: CGRect
        switch edge {
        case .bottom:
            let w = min(length, f.width - 8)
            rect = CGRect(x: f.midX - w / 2, y: f.minY, width: w, height: thickness)
        case .left:
            let h = min(length, f.height - 40)
            rect = CGRect(x: f.minX, y: f.midY - h / 2, width: thickness, height: h)
        case .right:
            let h = min(length, f.height - 40)
            rect = CGRect(x: f.maxX - thickness, y: f.midY - h / 2, width: thickness, height: h)
        }
        return DockInfo(screenID: screenID, edge: edge, autohide: autohide, barRect: rect, exact: false, tile: actualTile, zoom: zoom)
    }

    /// Estimated bar length from the Dock's tile count.
    static func estimatedLength(tile: CGFloat) -> CGFloat {
        let apps = (pref("persistent-apps") as? [[String: Any]]) ?? []
        let others = (pref("persistent-others") as? [[String: Any]]) ?? []
        let showRecents = (pref("show-recents") as? Bool) ?? true
        let recents = (pref("recent-apps") as? [[String: Any]]) ?? []
        let pinned = Set(apps.compactMap { (($0["tile-data"] as? [String: Any])?["bundle-identifier"] as? String) })
        let running = runningRegularApps().filter { !pinned.contains($0) && $0 != "com.apple.finder" }
        let recentIDs = recents.compactMap { (($0["tile-data"] as? [String: Any])?["bundle-identifier"] as? String) }
        var extra = Set(running)
        if showRecents { for id in recentIDs.prefix(3) where !pinned.contains(id) { extra.insert(id) } }

        let tiles = 1 /* Finder */ + apps.count + extra.count + others.count + 1 /* Trash */
        let separators = 1 + (extra.isEmpty ? 0 : 1)
        return CGFloat(tiles) * tile * tileSpacing + CGFloat(separators) * tile * 0.32 + tile * 0.35
    }

    /// Running Dock-visible apps, cached until an app launches or quits (enumerating is slow).
    private static var runningCache: [String]?
    static func invalidateRunningApps() { runningCache = nil }
    private static func runningRegularApps() -> [String] {
        if let c = runningCache { return c }
        // Windows apps running through CrossOver/Wine have no bundle ID but still get a Dock tile,
        // so fall back to the app's name.
        let ids = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
            .map { $0.bundleIdentifier ?? "name:" + ($0.localizedName ?? "\($0.processIdentifier)") }
        runningCache = ids
        return ids
    }

    /// Ratio of a tile's footprint to its icon size (calibrated against a real Dock).
    /// Measured on a real Dock: 43 pt icons sit in 45 pt slots.
    static var tileSpacing: CGFloat = 45.0 / 43.0

    private static func accessibilityFrame(primaryHeight: CGFloat) -> CGRect? {
        guard AXIsProcessTrusted(),
              let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first
        else { return nil }
        let app = AXUIElementCreateApplication(dock.processIdentifier)
        var children: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXChildrenAttribute as CFString, &children) == .success,
              let list = (children as? [AXUIElement])?.first else { return nil }
        var pos: CFTypeRef?, size: CFTypeRef?
        AXUIElementCopyAttributeValue(list, kAXPositionAttribute as CFString, &pos)
        AXUIElementCopyAttributeValue(list, kAXSizeAttribute as CFString, &size)
        guard let pv = pos, let sv = size else { return nil }
        var p = CGPoint.zero, s = CGSize.zero
        AXValueGetValue(pv as! AXValue, .cgPoint, &p)
        AXValueGetValue(sv as! AXValue, .cgSize, &s)
        guard s.width > 10, s.height > 10 else { return nil }
        return CGRect(x: p.x, y: primaryHeight - p.y - s.height, width: s.width, height: s.height)
    }
}

extension NSScreen {
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }
}
