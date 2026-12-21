// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HolidayOverlay",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "HolidayOverlay",
            path: "Sources/HolidayOverlay",
            linkerSettings: [
                .linkedFramework("SpriteKit"),
                .linkedFramework("Carbon"),
                .linkedFramework("ServiceManagement"),
                .linkedFramework("AVFoundation"),
            ]
        )
    ]
)
