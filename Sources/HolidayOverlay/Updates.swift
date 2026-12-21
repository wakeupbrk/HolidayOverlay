#if canImport(Sparkle)
import Sparkle
import SwiftUI

@MainActor
final class Updates {
    static let shared = Updates()
    private let controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
    var updater: SPUUpdater { controller.updater }

    func start() { controller.startUpdater() }

    func check() {
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }
}

struct UpdateControls: View {
    @State private var mode = 1
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Label("Updates · " + version, systemImage: "arrow.triangle.2.circlepath")
                Spacer()
                Button("Check Now…") { Updates.shared.check() }
            }
            Picker("Updates", selection: Binding(get: { mode }, set: { newMode in
                let updater = Updates.shared.updater
                if newMode == 0 { updater.automaticallyDownloadsUpdates = false }
                updater.automaticallyChecksForUpdates = newMode != 0
                if newMode != 0 { updater.automaticallyDownloadsUpdates = newMode == 2 }
                mode = newMode
            })) {
                Text("Manual").tag(0)
                Text("Notify me").tag(1)
                Text("Automatic").tag(2)
            }.pickerStyle(.segmented).labelsHidden()
            Text(mode == 0 ? "Only check when you ask." :
                 mode == 1 ? "Check daily and ask before installing." :
                 "Download updates and install when you quit.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .font(.system(size: 12))
        .controlSize(.small)
        .onAppear {
            guard !CommandLine.arguments.contains("--panel-snapshot") else { return }
            let updater = Updates.shared.updater
            mode = !updater.automaticallyChecksForUpdates ? 0 : (updater.automaticallyDownloadsUpdates ? 2 : 1)
        }
    }
}
#endif
