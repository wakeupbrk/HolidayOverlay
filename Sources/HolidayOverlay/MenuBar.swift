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

    var body: some View {
        VStack(spacing: 10) {
            masterSwitch
            Group {
                themeRow
                featureGrid
                sliders
                Picker("Lights", selection: $settings.lightStyle) {
                    ForEach(LightStyle.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .controlSize(.small)
                HStack(spacing: 8) {
                    Button(action: sendSanta) {
                        Label("Send \(theme.flyerName)", systemImage: "gift.fill")
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .font(.system(size: 12, weight: .semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(nsColor: theme.accent))
                    Button {
                        plowNote = clearDock() ? nil : "The sweeper needs the Dock along the bottom of the screen and showing."
                    } label: {
                        Label("Clear Dock", systemImage: "truck.pickup.side.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.93, green: 0.6, blue: 0.1))
                    .help("Send the little machine to clear the Dock")
                }
                if let note = plowNote {
                    Text(note).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .disabled(!settings.enabled)
            .opacity(settings.enabled ? 1 : 0.45)
            .animation(.easeInOut(duration: 0.2), value: settings.enabled)

            Divider()
            VStack(spacing: 6) {
                Toggle(isOn: $settings.sound) { Label("Sound effects", systemImage: "bell.fill") }
                Toggle(isOn: Binding(get: { launchAtLogin }, set: setLaunchAtLogin)) { Label("Launch at login", systemImage: "power") }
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

            Divider()
            Button(action: quit) {
                HStack { Text("Quit Holiday Overlay"); Spacer(); Text("⌘Q").foregroundStyle(.secondary) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q")
            .font(.system(size: 12))
        }
        .padding(12)
        .frame(width: 290)
        .onAppear { exactDock = AXIsProcessTrusted() }
    }

    private var masterSwitch: some View {
        Button { settings.enabled.toggle() } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(settings.enabled
                                  ? AnyShapeStyle(LinearGradient(colors: [Color(red: 0.9, green: 0.2, blue: 0.25), Color(red: 0.6, green: 0.05, blue: 0.12)], startPoint: .top, endPoint: .bottom))
                                  : AnyShapeStyle(Color.secondary.opacity(0.25)))
                    Image(systemName: "snowflake").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                }
                .frame(width: 34, height: 34)
                .shadow(color: settings.enabled ? Color.red.opacity(0.35) : .clear, radius: 6, y: 2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Holiday Overlay").font(.system(size: 14, weight: .bold))
                        .fixedSize()
                    Text(settings.enabled ? "On" : "Off")
                        .font(.system(size: 12)).foregroundStyle(.secondary)
                }
                Spacer()
                Toggle("", isOn: $settings.enabled).toggleStyle(.switch).labelsHidden()
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.primary.opacity(0.05)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var theme: Theme { settings.activeThemeID.theme }

    private var featureGrid: some View {
        HStack(spacing: 6) {
            FeatureChip(title: theme.particleName, symbol: theme.id == .christmas || theme.id == .winter || theme.id == .hanukkah ? "snowflake" : "sparkles",
                        isOn: $settings.snow, tint: .cyan)
            FeatureChip(title: "Lights", symbol: "lightbulb.fill", isOn: $settings.lights, tint: .yellow)
            FeatureChip(title: theme.centerpieceName, symbol: theme.id == .christmas ? "tree.fill" : "star.fill", isOn: $settings.tree, tint: .green)
            FeatureChip(title: theme.flyerName, symbol: "gift.fill", isOn: $settings.santa, tint: .red)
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
        return HStack(spacing: 8) {
            Text(active.emoji).font(.system(size: 22))
            VStack(alignment: .leading, spacing: 1) {
                Text(active.title).font(.system(size: 12.5, weight: .semibold)).lineLimit(1)
                Text(subtitle).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 4)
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
                Text("Change")
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
        .padding(.horizontal, 10).padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.05)))
    }

    private var sliders: some View {
        VStack(spacing: 4) {
            LabeledSlider(title: theme.particleName, symbol: "cloud.snow.fill", value: $settings.snowAmount, range: 0...1)
            LabeledSlider(title: "Wind", symbol: "wind", value: $settings.wind, range: -1...1)
            LabeledSlider(title: theme.flyerName, symbol: "sparkles", value: $settings.santaFrequency, range: 0...1)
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
                Text(title).font(.system(size: 10, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7)
                    .foregroundStyle(isOn ? .primary : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 8).fill(isOn ? tint.opacity(0.16) : Color.primary.opacity(0.04)))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(isOn ? tint.opacity(0.4) : Color.primary.opacity(0.08)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(isOn ? "Turn \(title.lowercased()) off" : "Turn \(title.lowercased()) on")
    }
}

/// One-line slider: icon + label on the left, slider filling the rest.
private struct LabeledSlider: View {
    let title: String
    let symbol: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        HStack(spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.75)
                .frame(width: 78, alignment: .leading)
            Slider(value: $value, in: range).controlSize(.mini)
        }
    }
}
