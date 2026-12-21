import AppKit
import SpriteKit

enum ThemeID: String, CaseIterable, Identifiable {
    case newYear, winter, lunarNewYear, valentines, stPatricks, holi, easter, spring, summer
    case midAutumn, autumn, halloween, diwali, thanksgiving, christmas, hanukkah
    case ramadanEid, nowruz, diaDeMuertos, songkran

    var id: String { rawValue }

    /// Shown only if the user turns them on (religious or regional observances).
    var optIn: Bool { [.ramadanEid, .nowruz, .diaDeMuertos, .songkran].contains(self) }

    var title: String {
        switch self {
        case .newYear: return "New Year"
        case .winter: return "Winter"
        case .lunarNewYear: return "Lunar New Year"
        case .valentines: return "Valentine's Day"
        case .stPatricks: return "St Patrick's Day"
        case .holi: return "Holi"
        case .easter: return "Easter"
        case .spring: return "Spring"
        case .summer: return "Summer"
        case .midAutumn: return "Mid-Autumn Festival"
        case .autumn: return "Autumn"
        case .halloween: return "Halloween"
        case .diwali: return "Diwali"
        case .thanksgiving: return "Thanksgiving"
        case .christmas: return "Christmas"
        case .hanukkah: return "Hanukkah"
        case .ramadanEid: return "Ramadan & Eid"
        case .nowruz: return "Nowruz"
        case .diaDeMuertos: return "Día de Muertos"
        case .songkran: return "Songkran"
        }
    }

    var emoji: String {
        switch self {
        case .newYear: return "🎆"
        case .winter: return "⛄️"
        case .lunarNewYear: return "🏮"
        case .valentines: return "💘"
        case .stPatricks: return "☘️"
        case .holi: return "🎨"
        case .easter: return "🐣"
        case .spring: return "🌷"
        case .summer: return "☀️"
        case .midAutumn: return "🥮"
        case .autumn: return "🍂"
        case .halloween: return "🎃"
        case .diwali: return "🪔"
        case .thanksgiving: return "🦃"
        case .christmas: return "🎄"
        case .hanukkah: return "🕎"
        case .ramadanEid: return "🌙"
        case .nowruz: return "🌱"
        case .diaDeMuertos: return "🌼"
        case .songkran: return "💦"
        }
    }

    /// The built theme (textures are drawn the first time it's used, then cached).
    var theme: Theme {
        if let t = Theme.cache[self] { return t }
        var t = Theme.make(self)
        t.illustrate()
        Theme.cache[self] = t
        return t
    }
}

/// How the falling particles look and move.
struct ParticleStyle {
    var charm: SKTexture? = nil
    var dot: SKTexture = Tex.softDot
    var dotTints: [NSColor] = []
    var dotScale: CGFloat = 1
    var detailed: [SKTexture] = [Tex.flake]
    var detailedTints: [NSColor] = []
    /// Percent of near particles that use a detailed texture.
    var detailedChance: Int = 9
    var detailedScale: CGFloat = 1
    var count: CGFloat = 1
    /// Fall speed multiplier; negative values drift upward (embers, sparks).
    var fall: CGFloat = 1
    var sway: CGFloat = 1
    var spin: CGFloat = 1
    /// Leaves, petals and confetti flip over as they fall.
    var flutter = false
    var additive = false
}

/// The decoration standing to the right of the Dock.
struct CenterpieceArt {
    var texture: SKTexture
    var size: CGSize
    var scale: CGFloat = 0.82
    /// Blinking light positions, in texture points (origin bottom-left).
    var lights: [CGPoint] = []
    var lightColors: [NSColor] = [.white]
    var lightSize: CGFloat = 30
    /// Candle-like flicker instead of a slow twinkle.
    var flicker = false
    /// Pulsing glow (and optional sprite) on top, in texture points.
    var topper: CGPoint? = nil
    var topperTexture: SKTexture? = nil
    var topperSize: CGFloat = 30
    var topperColor: NSColor = Effects.gold
    var rays = true
    /// Soft halo behind the topper (off for things like an umbrella tip).
    var topperHalo = true
    /// Things arranged around the base: texture, size, x, y (points from the base center), rotation.
    var extras: [(SKTexture, CGSize, CGFloat, CGFloat, CGFloat)] = []
}

/// The thing that crosses the sky and drops items.
struct FlyerArt {
    var frames: [SKTexture]
    var size: CGSize
    var frameTime: CGFloat = 0.14
    var bob: CGFloat = 4
    var bobSpeed: CGFloat = 3
    /// A trailing body or tail made of repeated pieces (dragon, kite bows).
    var segment: SKTexture? = nil
    var segmentSize: CGSize = .zero
    var segmentCount = 0
    var segmentSpacing: CGFloat = 0
    var segmentWave: CGFloat = 0
    var segmentShrink: CGFloat = 0
    /// Where the first segment attaches, relative to the flyer's center.
    var segmentOrigin: CGPoint = .zero
    /// Extra copies flying in formation (geese).
    var flock: [CGPoint] = [.zero]
    /// Squash horizontally like something spinning (dreidel).
    var spin = false
    var trailColors: [NSColor] = [NSColor(srgbRed: 1, green: 0.98, blue: 0.85, alpha: 1), Effects.gold,
                                  NSColor(srgbRed: 1, green: 0.62, blue: 0.25, alpha: 1)]
    var glitterColor = NSColor(srgbRed: 1, green: 0.9, blue: 0.55, alpha: 1)
    /// Where dropped items appear, relative to the flyer's center (facing right).
    var drop = CGPoint(x: -10, y: -16)
}

/// The layer that builds up on the Dock (and the mound under the centerpiece).
struct DriftStyle {
    var top: CGColor = Tex.rgb(1, 1, 1)
    var mid: CGColor = Tex.rgb(0.95, 0.97, 1)
    var bottom: CGColor = Tex.rgb(0.78, 0.86, 0.97)
    var shadow: CGColor = Tex.rgb(0.1, 0.18, 0.35, 0.4)
    var speckles: [CGColor] = [Tex.rgb(1, 1, 1, 0.9), Tex.rgb(0.7, 0.85, 1, 0.5)]
    var speckleSize: CGFloat = 0.9
    var speckleDensity: CGFloat = 1
    var rainbow = false
    var grass = false
    var web = false
    var key: String
}


/// The little machine that clears the Dock.
struct VehicleArt {
    var charm: SKTexture? = nil
    var texture: SKTexture
    var size: CGSize
    var beacon: CGPoint?
    var beaconColor = NSColor(srgbRed: 1, green: 0.62, blue: 0.1, alpha: 1)
    var toolTip: CGPoint
    var exhaust: CGPoint?
    var sprayColor: NSColor = .white
    var sprayColorRange: CGFloat = 0
    var spinBrush: CGPoint? = nil
}

struct Theme {
    let id: ThemeID
    var particleName = "Snow"
    var centerpieceName = "Tree"
    var flyerName = "Santa"
    var greeting = "Ho ho ho!"
    var accent = NSColor(srgbRed: 0.82, green: 0.1, blue: 0.16, alpha: 1)
    var particles = ParticleStyle()
    var lights: [CGColor] = []
    var centerpiece: CenterpieceArt
    /// nil = Santa's sleigh and reindeer.
    var flyer: FlyerArt?
    var items: [SKTexture]
    var itemSize = CGSize(width: 30, height: 30)
    var drift: DriftStyle
    var vehicle: VehicleArt
    var landPuff: NSColor = .white
    var bells = false

    static var cache: [ThemeID: Theme] = [:]
}
