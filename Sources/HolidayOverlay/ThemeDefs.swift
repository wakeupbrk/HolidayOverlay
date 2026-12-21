import AppKit
import SpriteKit

extension Theme {
    private static func ns(_ v: [UInt32]) -> [NSColor] { v.map { NSColor(cgColor: Tex.hex($0))! } }
    private static func cg(_ v: [UInt32]) -> [CGColor] { v.map { Tex.hex($0) } }
    private static func c(_ v: UInt32, _ a: CGFloat = 1) -> CGColor { Tex.hex(v, a) }

    // MARK: Build-up layers

    static let snowDrift = DriftStyle(key: "snow")
    static let confettiDrift = DriftStyle(speckles: cg([0xff4d6d, 0xf6c945, 0x35c27a, 0x3d8bff, 0xb06bff]), speckleSize: 1.6, speckleDensity: 3, key: "confetti")
    static let petalDrift = DriftStyle(top: c(0xffdbe4), mid: c(0xf7a3c0), bottom: c(0xd9708f), shadow: c(0x5a1a2a, 0.4),
                                       speckles: cg([0xffffff, 0xd91e24, 0xffc0d0]), speckleSize: 1.6, speckleDensity: 2, key: "petals")
    static let roseDrift = DriftStyle(top: c(0xffa6bd), mid: c(0xf06d8e), bottom: c(0xb3123a), shadow: c(0x5a0a1e, 0.4),
                                      speckles: cg([0xffd6e2, 0xd81b45, 0xffffff]), speckleSize: 1.6, speckleDensity: 2, key: "roses")
    static let cloverDrift = DriftStyle(top: c(0x9be36b), mid: c(0x4caf50), bottom: c(0x2e7d32), shadow: c(0x0f3312, 0.45),
                                        speckles: cg([0xffffff, 0xc8f0a0, 0xf2c230]), speckleSize: 1.2, speckleDensity: 1.2, grass: true, key: "clover")
    static let holiDrift = DriftStyle(shadow: c(0x2a0a3a, 0.35), speckles: cg(Art.holiColors), speckleSize: 1.6, speckleDensity: 3, rainbow: true, key: "holi")
    static let grassDrift = DriftStyle(top: c(0xa8e878), mid: c(0x6cc24a), bottom: c(0x3f8f35), shadow: c(0x0f3312, 0.45),
                                       speckles: cg([0xffffff, 0xf7a8c4, 0xf9e07f, 0xc9a8f0]), speckleSize: 1.5, speckleDensity: 1.2, grass: true, key: "grass")
    static let sandDrift = DriftStyle(top: c(0xf9e7bd), mid: c(0xeacb8a), bottom: c(0xc9a25e), shadow: c(0x4a3410, 0.4),
                                      speckles: [c(0xffffff, 0.7), c(0xb8874a, 0.8)], speckleSize: 0.8, speckleDensity: 3, key: "sand")
    static let leafDrift = DriftStyle(top: c(0xf8b133), mid: c(0xe8590c), bottom: c(0x9c3d0a), shadow: c(0x3a1405, 0.45),
                                      speckles: cg([0xc92a2a, 0xfab005, 0x7a4e26, 0xf76707]), speckleSize: 1.8, speckleDensity: 3, key: "leaves")
    static let webDrift = DriftStyle(top: c(0xf0ecf6), mid: c(0xbdb3cf), bottom: c(0x6e6484), shadow: c(0x1a0a2a, 0.5),
                                     speckles: [c(0xa64dff, 0.6), c(0xff8a2e, 0.6)], speckleSize: 1.0, speckleDensity: 0.6, web: true, key: "web")
    static let marigoldDrift = DriftStyle(top: c(0xffd36b), mid: c(0xf59a16), bottom: c(0xc25e0a), shadow: c(0x3a1a05, 0.45),
                                          speckles: cg([0xffe08a, 0xe8590c, 0xd81b45]), speckleSize: 1.7, speckleDensity: 2.5, key: "marigold")
    static let sparkleSnowDrift = DriftStyle(speckles: cg([0xffffff, 0x9cc2ff, 0x3d8bff]), speckleSize: 1.1, speckleDensity: 1.8, key: "sparkleSnow")
    static let goldDrift = DriftStyle(top: c(0xfff3d0), mid: c(0xf2d58a), bottom: c(0xc9a246), shadow: c(0x3a2a05, 0.4),
                                      speckles: cg([0xffffff, 0xffe9a8, 0xd9a640]), speckleSize: 1.1, speckleDensity: 2.5, key: "gold")
    static let waterDrift = DriftStyle(top: c(0xd6f0ff), mid: c(0x7cc4f2), bottom: c(0x3a8ad0), shadow: c(0x0a2a4a, 0.4),
                                       speckles: [c(0xffffff, 0.9), c(0xd6f0ff, 0.8)], speckleSize: 1.1, speckleDensity: 1.6, key: "water")

    // MARK: Themes

    static func make(_ id: ThemeID) -> Theme {
        switch id {
        case .christmas:
            return Theme(id: id, lights: cg([0xff3b3b, 0x2fd06a, 0x3d8bff, 0xb06bff, 0xffc531]),
                         centerpiece: Art.christmasTree(), flyer: nil, items: (0..<6).map { Tex.gift($0) },
                         drift: snowDrift, vehicle: Art.snowplow(), bells: true)

        case .winter:
            var t = Theme(id: id, centerpieceName: "Snowman", flyerName: "Owl", greeting: "Hoo hoo!",
                          accent: Art.ns(0x2f6fd0), lights: cg([0xdff0ff, 0x9fd0ff, 0xffffff]),
                          centerpiece: Art.snowman(),
                          flyer: Art.birdFlyer("owl", .init(body: 0xf2f2ee, wing: 0xe0ddd2, belly: 0xffffff, beak: 0x3b3b3b, owl: true), scale: 1.05),
                          items: [Art.mitten(0xd32f3a), Art.mitten(0x2f6fd0), Art.gift(0x2f6fd0, 0xeef2f8)],
                          drift: snowDrift, vehicle: Art.snowplow(), bells: true)
            t.flyer?.trailColors = ns([0xffffff, 0xcfe6ff, 0x9fc8f0])
            return t

        case .newYear:
            var p = ParticleStyle(dot: Art.confettiPiece, dotTints: ns([0xff4d6d, 0xf6c945, 0x35c27a, 0x3d8bff, 0xb06bff, 0xffffff]),
                                  dotScale: 1.5, detailed: [Art.goldStar, Tex.sparkle], detailedChance: 12, count: 0.5, fall: 1.05, spin: 4)
            p.flutter = true
            return Theme(id: id, particleName: "Confetti", centerpieceName: "Clock", flyerName: "Rocket", greeting: "Happy New Year!",
                         accent: Art.ns(0x2f5fd0), particles: p, lights: cg([0xffd36b, 0xfff6e0, 0xbcd4ff, 0xff7aa8]),
                         centerpiece: Art.newYearClock(), flyer: Art.rocket(),
                         items: [Art.partyPopper, Art.gift(0x2f5fd0, 0xe8e8f0), Art.gift(0xf6c945, 0x2d2a40)],
                         drift: confettiDrift,
                         vehicle: Art.vehicle("ny", tool: .brush, body: 0x3d6fd8, accent: 0xf6c945, hat: 0xd32f3a, spray: 0xffffff, sprayRange: 1),
                         landPuff: Art.ns(0xffe08a))

        case .lunarNewYear:
            var p = ParticleStyle(dot: Art.petal, dotTints: ns([0xf7a3c0, 0xe8708f, 0xd91e24, 0xffffff]), dotScale: 2.2,
                                  detailed: [Art.blossom(0xf7a3c0), Art.blossom(0xd91e24, center: 0xf2c230)], detailedChance: 20,
                                  count: 0.4, fall: 0.8, sway: 1.5)
            p.flutter = true
            return Theme(id: id, particleName: "Petals", centerpieceName: "Lanterns", flyerName: "Dragon", greeting: "Gong xi fa cai!",
                         accent: Art.ns(0xd21f2b), particles: p, lights: cg([0xff3b30, 0xffc531, 0xff6a3d]),
                         centerpiece: Art.plumTree(), flyer: Art.dragon(), items: [Art.redEnvelope, Art.mandarin],
                         drift: petalDrift,
                         vehicle: Art.vehicle("lny", tool: .brush, body: 0xd21f2b, accent: 0xf2c230, hat: 0xf2c230, spray: 0xf7a3c0, sprayRange: 0.2),
                         landPuff: Art.ns(0xf7a3c0))

        case .valentines:
            let p = ParticleStyle(dot: Art.tinyHeart, dotTints: ns([0xff6b8b, 0xe0284f, 0xffb3c6]), dotScale: 2,
                                  detailed: [Art.heartParticle(0xe0284f), Art.heartParticle(0xff7fa8)], detailedChance: 18,
                                  count: 0.35, fall: 0.7, sway: 1.3, spin: 0.6)
            return Theme(id: id, particleName: "Hearts", centerpieceName: "Topiary", flyerName: "Balloon", greeting: "Be mine!",
                         accent: Art.ns(0xe0284f), particles: p, lights: cg([0xff4d79, 0xff9ab8, 0xffffff, 0xd81b45]),
                         centerpiece: Art.heartTopiary(), flyer: Art.balloonFlyer("heart", .heart(0xe0284f)),
                         items: [Art.loveLetter, Art.gift(0xe0284f, 0xf7d27a), Art.gift(0xf7b3c8, 0xffffff)],
                         drift: roseDrift,
                         vehicle: Art.vehicle("val", tool: .brush, body: 0xf06d8e, accent: 0xffffff, hat: 0xd81b45, spray: 0xf06d8e, sprayRange: 0.15),
                         landPuff: Art.ns(0xffb3c6))

        case .stPatricks:
            let p = ParticleStyle(dot: Art.tinyShamrock, dotTints: ns([0x2fa84f, 0x6cc24a, 0x1b7a3a]), dotScale: 2.2,
                                  detailed: [Art.shamrock, Art.coinItem], detailedChance: 15, count: 0.35, fall: 0.85, sway: 1.3)
            return Theme(id: id, particleName: "Shamrocks", centerpieceName: "Pot of gold", flyerName: "Balloon", greeting: "Sláinte!",
                         accent: Art.ns(0x2fa84f), particles: p, lights: cg([0x2fd06a, 0x9be36b, 0xffd36b]),
                         centerpiece: Art.potOfGold(),
                         flyer: Art.balloonFlyer("rainbow", .stripes([0xe53935, 0xfb8c00, 0xfdd835, 0x43a047, 0x1e88e5, 0x8e24aa])),
                         items: [Art.coinItem], drift: cloverDrift,
                         vehicle: Art.vehicle("stp", tool: .mower, body: 0x2fa84f, accent: 0xf2c230, hat: 0x1b7a3a, spray: 0x6cc24a, sprayRange: 0.2),
                         landPuff: Art.ns(0x9be36b))

        case .holi:
            let p = ParticleStyle(dot: Tex.softDot, dotTints: ns(Art.holiColors), dotScale: 1.4,
                                  detailed: [Art.ember], detailedTints: ns(Art.holiColors), detailedChance: 25, detailedScale: 1.2,
                                  count: 0.45, fall: 0.5, sway: 1.6)
            return Theme(id: id, particleName: "Colours", centerpieceName: "Colour bowls", flyerName: "Balloon", greeting: "Happy Holi!",
                         accent: Art.ns(0xa64dff), particles: p, lights: cg(Art.holiColors),
                         centerpiece: Art.holiBowls(), flyer: Art.balloonFlyer("holi", .stripes([0xff3d8b, 0xffd23f, 0x3ecf6e, 0x3d7bff, 0xff7a1a, 0xa64dff, 0xff3d8b, 0xffd23f])),
                         items: Art.holiColors.prefix(4).map { Art.waterBalloon($0) }, drift: holiDrift,
                         vehicle: Art.vehicle("holi", tool: .brush, body: 0xa64dff, accent: 0xffd23f, hat: 0xff3d8b, spray: 0xff3d8b, sprayRange: 1),
                         landPuff: Art.ns(0xff7aa8))

        case .easter:
            var p = ParticleStyle(dot: Art.petal, dotTints: ns([0xf7a8c4, 0x9fd8f2, 0xf9e07f, 0xc8e6a0, 0xffffff]), dotScale: 2,
                                  detailed: [Art.blossom(0xf7a8c4), Art.blossom(0xf9e07f, center: 0xf28cb1)], detailedChance: 16,
                                  count: 0.35, fall: 0.75, sway: 1.5)
            p.flutter = true
            return Theme(id: id, particleName: "Petals", centerpieceName: "Egg tree", flyerName: "Bunny", greeting: "Hoppy Easter!",
                         accent: Art.ns(0x8e6bd8), particles: p, lights: cg([0xf7a8c4, 0x9fd8f2, 0xf9e07f, 0xc8e6a0, 0xc9a8f0]),
                         centerpiece: Art.eggTree(),
                         flyer: Art.balloonFlyer("easter", .stripes([0xf7a8c4, 0xfff3c4, 0x9fd8f2, 0xfff3c4, 0xc8e6a0, 0xfff3c4]), passenger: true),
                         items: (0..<6).map { Art.eggItem($0) }, drift: grassDrift,
                         vehicle: Art.vehicle("easter", tool: .mower, body: 0xf9e07f, accent: 0x9fd8f2, hat: 0xf7a8c4, spray: 0x6cc24a, sprayRange: 0.2),
                         landPuff: Art.ns(0xc8e6a0))

        case .spring, .nowruz:
            var p = ParticleStyle(dot: Art.petal, dotTints: ns([0xf7b6c8, 0xffffff, 0xfbd3de]), dotScale: 2.2,
                                  detailed: [Art.blossom(0xf7b6c8), Art.blossom(0xffffff, center: 0xf2c230)], detailedChance: 18,
                                  count: 0.45, fall: 0.7, sway: 1.6)
            p.flutter = true
            if id == .nowruz {
                return Theme(id: id, particleName: "Blossoms", centerpieceName: "Sabzeh", flyerName: "Dove", greeting: "Nowruz mobarak!",
                             accent: Art.ns(0x2e86de), particles: p, lights: cg([0x9be36b, 0xff7aa8, 0xffd36b, 0x7fb8ff]),
                             centerpiece: Art.sabzeh(),
                             flyer: Art.birdFlyer("dove", .init(body: 0xf7f7f4, wing: 0xeceae2, belly: 0xffffff, beak: 0xf2a03d)),
                             items: (0..<6).map { Art.eggItem($0) }, drift: grassDrift,
                             vehicle: Art.vehicle("nowruz", tool: .mower, body: 0x2e86de, accent: 0xf2c230, hat: 0xe53945, spray: 0x6cc24a, sprayRange: 0.2),
                             landPuff: Art.ns(0xc8e6a0))
            }
            return Theme(id: id, particleName: "Blossoms", centerpieceName: "Tulips", flyerName: "Bluebird", greeting: "Tweet tweet!",
                         accent: Art.ns(0x2e86de), particles: p, lights: cg([0xff9ab8, 0xfff3a0, 0xb8f0a0, 0xffffff]),
                         centerpiece: Art.tulips(),
                         flyer: Art.birdFlyer("bluebird", .init(body: 0x3d8bd8, wing: 0x2a6fb8, belly: 0xf2a65a, beak: 0x3b3b3b)),
                         items: [Art.seedPacket(0xe8364d), Art.seedPacket(0x9b6bd6), Art.seedPacket(0xffcc33)], drift: grassDrift,
                         vehicle: Art.vehicle("spring", tool: .mower, body: 0xe8364d, accent: 0xffffff, hat: 0x2f8a4a, spray: 0x6cc24a, sprayRange: 0.2),
                         landPuff: Art.ns(0xc8e6a0))

        case .summer:
            let p = ParticleStyle(dot: Tex.softDot, dotTints: [.white], dotScale: 0.9, detailed: [Art.dandelionSeed], detailedChance: 30,
                                  detailedScale: 1.5, count: 0.25, fall: 0.3, sway: 2, spin: 0.3)
            return Theme(id: id, particleName: "Seeds", centerpieceName: "Beach", flyerName: "Kite", greeting: "Hello sunshine!",
                         accent: Art.ns(0x1fa3b8), particles: p, lights: cg([0xffd36b, 0xff8a5c, 0x5ad1e6]),
                         centerpiece: Art.beach(), flyer: Art.kite(),
                         items: [Art.iceCream(0xf7a8c4), Art.iceCream(0xa8e6cf), Art.iceCream(0x8d5a3b)], drift: sandDrift,
                         vehicle: Art.vehicle("summer", tool: .blade, body: 0xfdd835, accent: 0x1fa3b8, hat: 0xe53935, spray: 0xeacb8a, sprayRange: 0.08),
                         landPuff: Art.ns(0xeacb8a))

        case .midAutumn:
            var p = ParticleStyle(dot: Art.petal, dotTints: ns([0xffc94d, 0xf5a623]), dotScale: 1.4,
                                  detailed: [Art.mapleLeaf(0xc92a2a), Art.mapleLeaf(0xf59f00)], detailedChance: 14, count: 0.3, fall: 0.7, sway: 1.5)
            p.flutter = true
            return Theme(id: id, particleName: "Leaves", centerpieceName: "Moon", flyerName: "Moon rabbit", greeting: "Happy Mid-Autumn!",
                         accent: Art.ns(0xc9302c), particles: p, lights: cg([0xff5a3d, 0xffb347, 0xffd36b]),
                         centerpiece: Art.moonTable(), flyer: Art.moonRabbit(), items: [Art.mooncake], drift: leafDrift,
                         vehicle: Art.vehicle("midautumn", tool: .blower, body: 0xc9302c, accent: 0xf2c230, hat: 0xf2c230, spray: 0xe8590c, sprayRange: 0.3),
                         landPuff: Art.ns(0xf8b133))

        case .autumn, .thanksgiving:
            let leafCols: [UInt32] = id == .autumn ? [0xe8590c, 0xf59f00, 0xc92a2a, 0xfab005] : [0xb5651d, 0xe8590c, 0x8a5a2b, 0xf59f00]
            var p = ParticleStyle(dot: Art.tinyLeaf, dotTints: ns(leafCols + [0x8a5a2b]), dotScale: 1.8,
                                  detailed: leafCols.map { Art.mapleLeaf($0) }, detailedChance: 22, count: 0.3, fall: 0.75, sway: 1.8, spin: 2)
            p.flutter = true
            if id == .thanksgiving {
                var f = Art.birdFlyer("goose", .init(body: 0x8a7a68, wing: 0x6b5d4f, belly: 0xd9d0c2, beak: 0x2b2b2b, goose: true), scale: 0.9)
                f.flock = [.zero, CGPoint(x: -54, y: 30), CGPoint(x: -54, y: -30), CGPoint(x: -106, y: 58)]
                f.trailColors = ns([0xffe08a, 0xf59f00, 0xb5651d])
                return Theme(id: id, particleName: "Leaves", centerpieceName: "Cornucopia", flyerName: "Geese", greeting: "Honk honk!",
                             accent: Art.ns(0xb5651d), particles: p, lights: cg([0xffb347, 0xd9480f, 0xffd36b]),
                             centerpiece: Art.cornucopia(), flyer: f, items: [Art.miniPumpkin, Art.acorn], drift: leafDrift,
                             vehicle: Art.vehicle("thanks", tool: .blower, body: 0x8a5a2b, accent: 0xf59f00, hat: 0x2d2a40, spray: 0xe8590c, sprayRange: 0.3),
                             landPuff: Art.ns(0xf8b133))
            }
            return Theme(id: id, particleName: "Leaves", centerpieceName: "Tree", flyerName: "Crow", greeting: "Caw caw!",
                         accent: Art.ns(0xe8590c), particles: p, lights: cg([0xff8a2e, 0xffc531, 0xd9480f]),
                         centerpiece: Art.autumnTree(),
                         flyer: Art.birdFlyer("crow", .init(body: 0x2b2b33, wing: 0x1f1f26, belly: 0x3a3a44, beak: 0x4a4a4a)),
                         items: [Art.acorn, Art.miniPumpkin], drift: leafDrift,
                         vehicle: Art.vehicle("autumn", tool: .blower, body: 0xe8590c, accent: 0x2d2a40, hat: 0x2f8a4a, spray: 0xe8590c, sprayRange: 0.3),
                         landPuff: Art.ns(0xf8b133))

        case .halloween:
            let p = ParticleStyle(dot: Art.ember, dotTints: ns([0xff8a2e, 0xffb347, 0xb06bff]), dotScale: 1.3,
                                  detailed: [Art.batTexture(true), Art.batTexture(false)], detailedChance: 6, detailedScale: 1.6,
                                  count: 0.22, fall: -0.45, sway: 1.4, spin: 0.2, additive: true)
            return Theme(id: id, particleName: "Embers", centerpieceName: "Pumpkins", flyerName: "Witch", greeting: "Boo!",
                         accent: Art.ns(0x7b2cbf), particles: p, lights: cg([0xff8a2e, 0xa64dff, 0x7cff5a]),
                         centerpiece: Art.jackOLanterns(), flyer: Art.witch(),
                         items: [Art.candy(0xff7a1a), Art.candy(0x8e44ad), Art.candy(0x35c27a)], drift: webDrift,
                         vehicle: Art.vehicle("halloween", tool: .brush, body: 0x2a1d38, accent: 0xff7a1a, hat: 0x5b2a86, witchHat: true,
                                              spray: 0xe8e4f0, beacon: 0xa64dff),
                         landPuff: Art.ns(0xbdb3cf))

        case .diwali:
            let p = ParticleStyle(dot: Art.ember, dotTints: ns([0xffc94d, 0xffe08a, 0xff9a2e]), dotScale: 1.1,
                                  detailed: [Tex.sparkle], detailedTints: ns([0xffd36b]), detailedChance: 15,
                                  count: 0.28, fall: -0.3, sway: 1.2, spin: 0.5, additive: true)
            var f = Art.rocket()
            f.trailColors = ns([0xffffff, 0xffd36b, 0xff3d8b])
            return Theme(id: id, particleName: "Sparks", centerpieceName: "Lamps", flyerName: "Rocket", greeting: "Happy Diwali!",
                         accent: Art.ns(0xd9480f), particles: p, lights: cg([0xffb347, 0xffd36b, 0xff6a3d, 0xff3d8b]),
                         centerpiece: Art.diwaliLamp(), flyer: f, items: [Art.diyaItem, Art.gift(0xff8f1f, 0xf7d27a), Art.gift(0xe91e63, 0xf7d27a)],
                         drift: marigoldDrift,
                         vehicle: Art.vehicle("diwali", tool: .brush, body: 0xff8f1f, accent: 0xe91e63, hat: 0xf2c230, spray: 0xf59a16, sprayRange: 0.15),
                         landPuff: Art.ns(0xffd36b))

        case .hanukkah:
            let p = ParticleStyle(dotTints: ns([0xffffff, 0xcfe0ff]), detailed: [Tex.flake], detailedTints: ns([0xcfe0ff]), count: 0.8)
            return Theme(id: id, particleName: "Snow", centerpieceName: "Menorah", flyerName: "Dreidel", greeting: "Happy Hanukkah!",
                         accent: Art.ns(0x2f5fd0), particles: p, lights: cg([0x3d8bff, 0xffffff, 0x9cc2ff]),
                         centerpiece: Art.menorah(), flyer: Art.dreidelFlyer(), items: [Art.gelt, Art.dreidelItem, Art.gift(0x2f5fd0, 0xdfe6f2)],
                         drift: sparkleSnowDrift,
                         vehicle: Art.vehicle("hanukkah", tool: .brush, body: 0x2f5fd0, accent: 0xdfe6f2, hat: 0x9cc2ff, spray: 0xffffff),
                         landPuff: .white)

        case .ramadanEid:
            let p = ParticleStyle(dot: Art.ember, dotTints: ns([0xffe9a8, 0xffffff]), dotScale: 0.8,
                                  detailed: [Art.goldStar, Art.crescentSmall], detailedChance: 10, count: 0.22, fall: 0.25, sway: 0.8, spin: 0.3, additive: true)
            return Theme(id: id, particleName: "Stars", centerpieceName: "Lanterns", flyerName: "Crescent", greeting: "Eid Mubarak!",
                         accent: Art.ns(0x1f9e89), particles: p, lights: cg([0xffd36b, 0x2ec4a6, 0xfff1c4]),
                         centerpiece: Art.lanterns(), flyer: Art.crescentLantern(),
                         items: [Art.gift(0x1f9e89, 0xf6d36b), Art.gift(0x8e44ad, 0xf6d36b), Art.gift(0xc0392b, 0xf6d36b)], drift: goldDrift,
                         vehicle: Art.vehicle("ramadan", tool: .brush, body: 0x1f9e89, accent: 0xf6d36b, hat: 0xf6d36b, spray: 0xf2d58a, sprayRange: 0.1),
                         landPuff: Art.ns(0xf2d58a))

        case .diaDeMuertos:
            var p = ParticleStyle(dot: Art.petal, dotTints: ns([0xf59a16, 0xffb627, 0xe8590c]), dotScale: 2,
                                  detailed: [Art.marigoldItem, Art.monarch], detailedChance: 14, count: 0.35, fall: 0.7, sway: 1.5)
            p.flutter = true
            return Theme(id: id, particleName: "Petals", centerpieceName: "Marigolds", flyerName: "Butterfly", greeting: "¡Feliz Día de Muertos!",
                         accent: Art.ns(0xd81b60), particles: p, lights: cg([0xff7a1a, 0xff3d8b, 0xa64dff, 0xffd23f, 0x2ec4a6]),
                         centerpiece: Art.marigoldAltar(), flyer: Art.butterflyFlyer(), items: [Art.marigoldItem], drift: marigoldDrift,
                         vehicle: Art.vehicle("muertos", tool: .brush, body: 0xd81b60, accent: 0xffd23f, hat: 0x2ec4a6, spray: 0xf59a16, sprayRange: 0.15),
                         landPuff: Art.ns(0xffd36b))

        case .songkran:
            let p = ParticleStyle(dot: Art.drop, dotScale: 1.5, detailed: [Art.flowerItem(0xffffff)], detailedChance: 6, count: 0.5, fall: 2.2, sway: 0.3, spin: 0)
            return Theme(id: id, particleName: "Water", centerpieceName: "Water bowl", flyerName: "Rain cloud", greeting: "Sawasdee Pi Mai!",
                         accent: Art.ns(0x2e86de), particles: p, lights: cg([0x5ad1e6, 0xffffff, 0x7fb8ff]),
                         centerpiece: Art.waterBowl(), flyer: Art.rainCloud(), items: [Art.flowerItem(0xffffff), Art.flowerItem(0xf7a8c4)],
                         drift: waterDrift,
                         vehicle: Art.vehicle("songkran", tool: .blade, body: 0x2e86de, accent: 0xffffff, hat: 0xe53945, spray: 0x9fd8f5, sprayRange: 0.05),
                         landPuff: Art.ns(0x9fd8f5))
        }
    }

    /// The greeting shown when you click the flyer (Ramadan and Eid differ).
    var currentGreeting: String {
        guard id == .ramadanEid else { return greeting }
        let m = Calendar(identifier: .islamicUmmAlQura).component(.month, from: Date())
        return m == 9 ? "Ramadan Kareem!" : "Eid Mubarak!"
    }
}
