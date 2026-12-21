import Foundation
import Combine

enum MotionMode: String, CaseIterable {
    case eco = "Eco", adaptive = "Adaptive", smooth = "Smooth"

    func fps(active: Bool, lowPower: Bool) -> Int {
        switch self {
        case .eco: return active ? 30 : 15
        case .adaptive: return lowPower ? (active ? 30 : 15) : (active ? 60 : 20)
        case .smooth: return active ? 60 : 30
        }
    }
}

enum LightStyle: String, CaseIterable, Identifiable {
    case warm, cool, multicolor
    var id: String { rawValue }
    var title: String {
        switch self {
        case .warm: return "Warm white"
        case .cool: return "Cool"
        case .multicolor: return "Theme"
        }
    }
}

/// All user-facing settings, persisted to UserDefaults on every change.
final class Settings: ObservableObject {
    static let shared = Settings()

    private let defaults = UserDefaults.standard

    @Published var motion: MotionMode { didSet { save(motion.rawValue, "motion") } }
    @Published var enabled: Bool { didSet { save(enabled, "enabled") } }
    @Published var snow: Bool { didSet { save(snow, "snow") } }
    @Published var lights: Bool { didSet { save(lights, "lights") } }
    @Published var tree: Bool { didSet { save(tree, "tree") } }
    @Published var santa: Bool { didSet { save(santa, "santa") } }
    @Published var sound: Bool { didSet { save(sound, "sound") } }

    /// 0...1
    @Published var snowAmount: Double { didSet { save(snowAmount, "snowAmount") } }
    /// -1 (blowing left) ... 1 (blowing right)
    @Published var wind: Double { didSet { save(wind, "wind") } }
    /// 0 (rare, ~every 2 min) ... 1 (often, ~every 15 s). 0.5 ≈ every 30–60 s.
    @Published var santaFrequency: Double { didSet { save(santaFrequency, "santaFrequency") } }
    @Published var lightStyle: LightStyle { didSet { save(lightStyle.rawValue, "lightStyle") } }
    /// "auto" follows the calendar; otherwise a ThemeID raw value pinned by the user.
    @Published var themeMode: String { didSet { save(themeMode, "themeMode") } }
    /// Opt-in holidays the calendar may switch to.
    @Published var optInThemes: Set<String> { didSet { save(Array(optInThemes).sorted(), "optInThemes") } }

    var optIns: Set<ThemeID> { Set(optInThemes.compactMap(ThemeID.init(rawValue:))) }
    var pinnedTheme: ThemeID? { ThemeID(rawValue: themeMode) }
    /// The theme that should be showing right now.
    var activeThemeID: ThemeID { pinnedTheme ?? ThemeCalendar.theme(on: Date(), optIns: optIns) }

    private init() {
        defaults.register(defaults: [
            "enabled": true, "snow": true, "lights": true, "tree": true, "santa": true,
            "sound": false, "snowAmount": 0.5, "wind": 0.15, "santaFrequency": 0.5,
            "lightStyle": LightStyle.multicolor.rawValue, "themeMode": "auto", "optInThemes": [String](),
        ])
        motion = MotionMode(rawValue: defaults.string(forKey: "motion") ?? "") ?? .adaptive
        enabled = defaults.bool(forKey: "enabled")
        snow = defaults.bool(forKey: "snow")
        lights = defaults.bool(forKey: "lights")
        tree = defaults.bool(forKey: "tree")
        santa = defaults.bool(forKey: "santa")
        sound = defaults.bool(forKey: "sound")
        snowAmount = defaults.double(forKey: "snowAmount")
        wind = defaults.double(forKey: "wind")
        santaFrequency = defaults.double(forKey: "santaFrequency")
        lightStyle = LightStyle(rawValue: defaults.string(forKey: "lightStyle") ?? "") ?? .multicolor
        themeMode = defaults.string(forKey: "themeMode") ?? "auto"
        optInThemes = Set(defaults.stringArray(forKey: "optInThemes") ?? [])
    }

    private func save(_ value: Any, _ key: String) { defaults.set(value, forKey: key) }

    /// Seconds between Santa flights, randomized within a window that the slider shifts.
    func nextSantaDelay() -> Double {
        // f = 0.5 → 30...60 s; f = 0 → 90...150 s; f = 1 → 12...22 s
        let f = santaFrequency
        let lo = f < 0.5 ? 90 - (90 - 30) * (f / 0.5) : 30 - (30 - 12) * ((f - 0.5) / 0.5)
        let hi = f < 0.5 ? 150 - (150 - 60) * (f / 0.5) : 60 - (60 - 22) * ((f - 0.5) / 0.5)
        return Double.random(in: lo...hi)
    }
}
