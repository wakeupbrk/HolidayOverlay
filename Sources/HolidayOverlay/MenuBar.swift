import AppKit
import SwiftUI
import ServiceManagement
import ApplicationServices

/// The snowflake in the menu bar and its control popover.
final class MenuBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let popover = NSPopover()
    private var bag: Any?

    override init() {
        super.init()
        if let button = item.button {
            button.image = MenuBarController.icon(on: Settings.shared.enabled)
            button.action = #selector(togglePopover(_:))
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.toolTip = "Holiday Overlay: click for settings, right-click or \(HotKey.displayString) to turn on/off"
        }
        popover.behavior = .transient
        popover.animates = true
        let host = NSHostingController(rootView: ControlPanel(
            settings: Settings.shared,
            sendSanta: { OverlayManager.shared.sendSanta() },
            clearDock: { OverlayManager.shared.sendPlow() },
            quit: { NSApp.terminate(nil) }))
        // Size the popover up front. If SwiftUI grows it after it opens, a popover anchored to the
        // menu bar grows upward and its top ends up hidden under the menu bar.
        host.sizingOptions = [.preferredContentSize]
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize
        bag = Settings.shared.$enabled.sink { [weak self] on in
            self?.item.button?.image = MenuBarController.icon(on: on)
        }
    }

    static func icon(on: Bool) -> NSImage? {
        let img = NSImage(systemSymbolName: on ? "snowflake" : "snowflake.slash", accessibilityDescription: "Holiday Overlay")
            ?? NSImage(systemSymbolName: "snowflake", accessibilityDescription: "Holiday Overlay")
        img?.isTemplate = true
        return img?.withSymbolConfiguration(.init(pointSize: 15, weight: .medium))
    }

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        // Right-click (or ⌃-click) on the snowflake: instant on/off without opening the panel.
        if let e = NSApp.currentEvent, e.type == .rightMouseUp || e.modifierFlags.contains(.control) {
            popover.performClose(sender)
            OverlayManager.shared.toggle()
            return
        }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            if let view = popover.contentViewController?.view {
                view.layoutSubtreeIfNeeded()
                popover.contentSize = view.fittingSize
            }
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}

// MARK: - SwiftUI panel

struct ControlPanel: View {
    @ObservedObject var settings: Settings
    let sendSanta: () -> Void
    let clearDock: () -> Bool
    let quit: () -> Void
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var plowNote: String?
    @State private var exactDock = AXIsProcessTrusted()

    @State private var preferences = CommandLine.arguments.contains("--preferences")
    private let mint = Color(red: 0.53, green: 0.94, blue: 0.81)

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "snowflake").foregroundStyle(mint)
                Text("Holiday Overlay").font(.system(size: 14, weight: .semibold))
                Spacer()
                Toggle("Enable overlay", isOn: $settings.enabled).labelsHidden().toggleStyle(.switch).controlSize(.small)
            }
            themeRow
            HStack(spacing: 20) {
                tab("Scene", selected: true)
                tab("Preferences", selected: false)
                Spacer()
                Text(HotKey.displayString).font(.caption.monospaced()).foregroundStyle(.secondary)
                    .help("Toggle decorations")
            }
            .overlay(alignment: .bottom) { Divider() }
            ZStack(alignment: .top) {
                sceneControls.opacity(preferences ? 0 : 1).allowsHitTesting(!preferences).accessibilityHidden(preferences)
                preferencesView.opacity(preferences ? 1 : 0).allowsHitTesting(preferences).accessibilityHidden(!preferences)
            }
            Divider()
            HStack {
                Circle().fill(settings.enabled ? mint : .secondary).frame(width: 6, height: 6)
                Text(settings.enabled ? settings.motion.rawValue + " motion" : "Paused")
                Spacer()
                Button("Quit  ⌘Q", action: quit).buttonStyle(.plain).keyboardShortcut("q")
            }.font(.caption).foregroundStyle(.secondary)
        }
        .padding(18).frame(width: 364)
        .background(Color(red: 0.065, green: 0.093, blue: 0.13))
        .environment(\.colorScheme, .dark).tint(mint)
        .onAppear { exactDock = AXIsProcessTrusted() }
    }

    private func tab(_ title: String, selected scene: Bool) -> some View {
        let active = scene != preferences
        return Button { preferences = !scene } label: {
            Text(title).font(.system(size: 13, weight: .semibold))
                .foregroundStyle(active ? mint : .secondary).padding(.bottom, 10)
                .overlay(alignment: .bottom) { Capsule().fill(active ? mint : .clear).frame(height: 2) }
        }.buttonStyle(.plain).accessibilityAddTraits(active ? .isSelected : [])
    }

    private var sceneControls: some View {
        VStack(spacing: 14) {
            featureGrid
            sliders
            HStack {
                Text("Light color").font(.system(size: 12))
                Spacer()
                Picker("Light color", selection: $settings.lightStyle) {
                    ForEach(LightStyle.allCases) { Text($0.title).tag($0) }
                }.labelsHidden().pickerStyle(.segmented).controlSize(.small).frame(width: 215)
            }.disabled(!settings.lights)
            HStack(spacing: 10) {
                action("Send \(theme.flyerName)", "paperplane.fill", true, sendSanta)
                action("Clear Dock", "sparkles", false) {
                    plowNote = clearDock() ? nil : "Show the Dock along the bottom of the screen to sweep it."
                }
            }
            if let note = plowNote { Text(note).font(.caption) }
        }
    }

    private func action(_ title: String, _ symbol: String, _ primary: Bool, _ perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Label(title, systemImage: symbol).font(.system(size: 12, weight: .semibold))
                .lineLimit(1).minimumScaleFactor(0.75).frame(maxWidth: .infinity, minHeight: 34)
                .foregroundStyle(primary ? Color.black : .white)
                .background(primary ? mint : .white.opacity(0.09), in: RoundedRectangle(cornerRadius: 9))
        }.buttonStyle(.plain)
    }

    private var preferencesView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Motion", systemImage: "speedometer").font(.system(size: 12, weight: .medium))
                Picker("Motion", selection: $settings.motion) {
                    ForEach(MotionMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .labelsHidden().pickerStyle(.segmented).controlSize(.small)
                .help("Eco saves power. Adaptive follows Low Power Mode. Smooth keeps a higher resting frame rate.")
            }
            Text(settings.motion == .adaptive ? "20 fps at rest, up to 60 during action. Follows Low Power Mode." : settings.motion == .eco ? "15 fps at rest, up to 30 during action." : "30 fps at rest, up to 60 during action.")
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Divider()
            #if canImport(Sparkle)
            UpdateControls()
            Divider()
            #endif
            VStack(spacing: 10) {
                HStack { Label("Sound effects", systemImage: "bell.fill"); Spacer(); Toggle("Sound effects", isOn: $settings.sound).labelsHidden() }
                HStack { Label("Launch at login", systemImage: "power"); Spacer(); Toggle("Launch at login", isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin)).labelsHidden() }
                if !exactDock {
                    HStack {
                        Label("Fit snow to Dock exactly", systemImage: "dock.rectangle")
                        Spacer()
                        Button("Allow…") {
                            // Asks macOS to show its Accessibility prompt; the user decides in System Settings.
                            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
                            exactDock = AXIsProcessTrustedWithOptions(opts)
                        }
                        .controlSize(.small)
                    }
                    .help("Optional. With Accessibility access the app reads the Dock's exact size instead of estimating it.")
                }
                if let e = loginError {
                    Text(e).font(.caption2).foregroundStyle(.red).frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack {
                    Label("On/off shortcut", systemImage: "keyboard").foregroundStyle(.secondary)
                    Spacer()
                    Text(HotKey.displayString)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 6).padding(.vertical, 1)
                        .background(RoundedRectangle(cornerRadius: 4).fill(Color.primary.opacity(0.08)))
                }
            }
            .toggleStyle(.switch)
            .controlSize(.mini)
            .font(.system(size: 12))

        }
    }

    private var theme: Theme { settings.activeThemeID.theme }

    private static var preview: (ThemeID, CGImage)?
    private var previewImage: CGImage {
        let id = settings.activeThemeID
        if let (cachedID, image) = Self.preview, cachedID == id { return image }
        let image = id.theme.centerpiece.texture.cgImage()
        Self.preview = (id, image)
        return image
    }

    private var featureGrid: some View {
        HStack(spacing: 6) {
            FeatureChip(title: theme.particleName, symbol: theme.id == .christmas || theme.id == .winter || theme.id == .hanukkah ? "snowflake" : "sparkles",
                        isOn: $settings.snow, tint: mint)
            FeatureChip(title: "Lights", symbol: "lightbulb.fill", isOn: $settings.lights, tint: mint)
            FeatureChip(title: theme.centerpieceName, symbol: theme.id == .christmas ? "tree.fill" : "star.fill", isOn: $settings.tree, tint: mint)
            FeatureChip(title: theme.flyerName, symbol: "gift.fill", isOn: $settings.santa, tint: mint)
        }
    }

    /// Which theme is showing, what comes next, and a menu to pick one.
    private var themeRow: some View {
        let active = settings.activeThemeID
        let pinned = settings.pinnedTheme != nil
        var subtitle = "Picked by you"
        if !pinned {
            subtitle = "Automatic"
            if let n = ThemeCalendar.next(after: Date(), optIns: settings.optIns) {
                let f = DateFormatter(); f.setLocalizedDateFormatFromTemplate("MMMd")
                subtitle += " · next: \(n.id.title), \(f.string(from: n.date))"
            }
        }
        return ZStack(alignment: .leading) {
            LinearGradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.26), Color(nsColor: theme.accent).opacity(0.55)], startPoint: .leading, endPoint: .bottomTrailing)
            Canvas { context, size in
                for i in 0..<52 {
                    let point = CGPoint(x: (i * 137) % 328, y: (i * 47) % 110)
                    let r: CGFloat = i % 5 == 0 ? 2 : 1
                    context.fill(Path(ellipseIn: CGRect(origin: point, size: CGSize(width: r, height: r))), with: .color(.white.opacity(0.55)))
                }
                for i in 0...2 {
                    let rect = CGRect(x: 110 + i * 54, y: 83 + i * 6, width: 290, height: 85)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.13)))
                }
            }
            HStack {
                Spacer()
                Image(decorative: previewImage, scale: 3)
                    .resizable().scaledToFit().frame(width: 102, height: 102)
            }.padding(.trailing, 6)
            VStack(alignment: .leading, spacing: 5) {
                Text(active.title).font(.system(size: 24, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.65)
                Text(subtitle).font(.system(size: 11)).foregroundStyle(.white.opacity(0.8)).lineLimit(1).minimumScaleFactor(0.8)
            Menu {
                Picker("Theme", selection: $settings.themeMode) {
                    Text("📅  Automatic (follows the calendar)").tag("auto")
                    Divider()
                    ForEach(ThemeID.allCases.filter { !$0.optIn }) { t in Text("\(t.emoji)  \(t.title)").tag(t.rawValue) }
                    Divider()
                    ForEach(ThemeID.allCases.filter(\.optIn)) { t in Text("\(t.emoji)  \(t.title)").tag(t.rawValue) }
                }
                .pickerStyle(.inline)
                Divider()
                Menu("Include in Automatic") {
                    ForEach(ThemeID.allCases.filter(\.optIn)) { t in
                        Toggle("\(t.emoji)  \(t.title)", isOn: Binding(
                            get: { settings.optInThemes.contains(t.rawValue) },
                            set: { on in if on { settings.optInThemes.insert(t.rawValue) } else { settings.optInThemes.remove(t.rawValue) } }))
                    }
                }
            } label: {
                Text("Change theme").font(.caption.weight(.semibold))
            }.menuStyle(.borderlessButton).fixedSize().padding(.horizontal, 9).padding(.vertical, 4)
                .background(.white.opacity(0.15), in: Capsule()).padding(.top, 5).tint(.white)
            }.frame(width: 198, alignment: .leading).padding(.leading, 15)
        }.frame(height: 110).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var sliders: some View {
        VStack(spacing: 8) {
            LabeledSlider(title: theme.particleName, symbol: "cloud.snow.fill", value: $settings.snowAmount, range: 0...1)
            LabeledSlider(title: "Wind", symbol: "wind", value: $settings.wind, range: -1...1)
            LabeledSlider(title: "Frequency", symbol: "sparkles", value: $settings.santaFrequency, range: 0...1)
        }
    }

    private func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = "Couldn't change login item: \(error.localizedDescription)"
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }
}

private struct FeatureChip: View {
    let title: String
    let symbol: String
    @Binding var isOn: Bool
    let tint: Color

    var body: some View {
        Button { withAnimation(.easeInOut(duration: 0.15)) { isOn.toggle() } } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isOn ? tint : .secondary)
                Text(title).font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    .foregroundStyle(isOn ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 8).fill(isOn ? tint.opacity(0.09) : Color.primary.opacity(0.04)))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(isOn ? tint.opacity(0.22) : Color.primary.opacity(0.08)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOn ? "On" : "Off")
        .help(isOn ? "Turn \(title.lowercased()) off" : "Turn \(title.lowercased()) on")
    }
}

/// One-line slider: icon + label on the left, slider filling the rest.
private struct LabeledSlider: View {
    let title: String
    let symbol: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    private var readout: String {
        let n = Int((value * 100).rounded())
        if range.lowerBound < 0 {
            return n == 0 ? "Calm" : (n < 0 ? "← " : "→ ") + "\(abs(n))%"
        }
        return "\(n)%"
    }

    var body: some View {
        HStack(spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.75)
                .frame(width: 90, alignment: .leading)
            Slider(value: $value, in: range)
                .controlSize(.small).accessibilityLabel(title)
                .accessibilityValue(readout)
            Text(readout).monospacedDigit().font(.caption)
                .frame(width: 48, alignment: .trailing)
        }
    }
}
