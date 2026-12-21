import AppKit
import SpriteKit
import Metal
import ImageIO
import UniformTypeIdentifiers

/// Developer tool: renders the overlay offscreen over a mock desktop and writes a PNG.
///   HolidayOverlay --snapshot out.png [--seconds 8] [--santa 4] [--cursor x,y] [--click-tree 7.5]
///                  [--style warm|cool|multicolor] [--crop x,y,w,h]
/// Lets you check the art without Screen Recording permission.
enum Snapshot {
    static func run(_ args: [String]) -> Int32 {
        func value(_ name: String) -> String? {
            guard let i = args.firstIndex(of: name), i + 1 < args.count else { return nil }
            return args[i + 1]
        }
        guard let out = value("--snapshot"), let screen = NSScreen.screens.first else { return 1 }
        let seconds = Double(value("--seconds") ?? "6") ?? 6
        let santaAt = value("--santa").flatMap(Double.init)
        let clickTreeAt = value("--click-tree").flatMap(Double.init)
        let clickSantaAt = value("--click-santa").flatMap(Double.init)
        let leaveDockAt = value("--cursor-exit").flatMap(Double.init)
        let plowAt = value("--plow").flatMap(Double.init)

        let settings = Settings.shared
        if let s = value("--style"), let st = LightStyle(rawValue: s) { settings.lightStyle = st }

        let dock = DockGeometry.current()
        let themeID = value("--theme").flatMap(ThemeID.init(rawValue:)) ?? .christmas
        let scene = HolidayScene(screenFrame: screen.frame, visibleFrame: screen.visibleFrame, displayID: screen.displayID, dock: dock,
                                 theme: themeID.theme)
        let flyerAtTree = CommandLine.arguments.contains("--flyer-at-tree")
        let plowLTR = CommandLine.arguments.contains("--plow-ltr")
        var stopAt: Double?
        let flyerMidX = value("--flyer-x").flatMap(Double.init).map { CGFloat($0) }
        scene.scaleMode = .fill
        scene.apply(settings)
        if let d = value("--dock-depth").flatMap(Double.init) { scene.dockSnow.depth = CGFloat(d) }
        if let c = value("--cursor")?.split(separator: ",").compactMap({ Double($0) }), c.count == 2 {
            scene.cursorOverride = CGPoint(x: c[0], y: c[1])
        } else {
            scene.cursorOverride = CGPoint(x: -999, y: -999)
        }

        let scale: CGFloat = 2
        let preview = args.contains("--showcase")
        let canvas = preview ? ThemePreview.size : screen.frame.size
        let pw = Int(canvas.width * scale), ph = Int(canvas.height * scale)
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else { return 2 }
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: pw, height: ph, mipmapped: false)
        desc.usage = [.renderTarget, .shaderRead]
        desc.storageMode = .shared
        let texture = device.makeTexture(descriptor: desc)!
        let renderer = SKRenderer(device: device)
        renderer.scene = preview ? ThemePreview.scene(themeID.theme) : scene

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        pass.colorAttachments[0].storeAction = .store

        let fps = Double(value("--fps") ?? "").flatMap { [15, 20, 30, 60].contains($0) ? $0 : nil } ?? 60.0
        var gpuTime = 0.0, samples = 0
        var launched = false, clickedTree = false, clickedSanta = false, plowed = false
        for frame in 0...Int(seconds * fps) {
            let t = Double(frame) / fps
            if let exit = leaveDockAt, t >= exit { scene.cursorOverride = CGPoint(x: -999, y: -999) }
            if let p = plowAt, !plowed, t >= p { print("plow sent:", scene.sendPlow(ltr: plowLTR ? true : nil)); plowed = true }
            if let s = santaAt, !launched, t >= s { scene.launchSanta(); launched = true }
            if flyerAtTree, stopAt == nil, let f = scene.santa.sleigh, abs(f.position.x - scene.tree.position.x) < 130 { stopAt = t + 0.5 }
            if let mx = flyerMidX, stopAt == nil, let f = scene.santa.sleigh, abs(f.position.x - mx) < 40 { stopAt = t }
            if let st = stopAt, t >= st { break }
            if let c = clickTreeAt, !clickedTree, t >= c { scene.handleClick(at: scene.tree.hitRect.center); clickedTree = true }
            if let c = clickSantaAt, !clickedSanta, t >= c, let r = scene.santa.hitRect { scene.handleClick(at: CGPoint(x: r.midX, y: r.midY)); clickedSanta = true }
            renderer.update(atTime: 1000 + t)
            let cb = queue.makeCommandBuffer()!
            renderer.render(withViewport: CGRect(x: 0, y: 0, width: pw, height: ph), commandBuffer: cb, renderPassDescriptor: pass)
            cb.commit()
            cb.waitUntilCompleted()
            guard cb.status == .completed else { return 3 }
            if frame > 5, cb.gpuEndTime > cb.gpuStartTime {
                gpuTime += cb.gpuEndTime - cb.gpuStartTime
                samples += 1
            }
        }

        if samples > 0 {
            print(String(format: "%.2f GPU ms/frame, %.1f GPU ms/s at %.0f simulated fps (%d samples)",
                         gpuTime * 1000 / Double(samples), gpuTime * 1000 * fps / Double(samples), fps, samples))
        }

        // read back (BGRA, premultiplied)
        let bytesPerRow = pw * 4
        var data = [UInt8](repeating: 0, count: bytesPerRow * ph)
        texture.getBytes(&data, bytesPerRow: bytesPerRow, from: MTLRegionMake2D(0, 0, pw, ph), mipmapLevel: 0)
        let cs = CGColorSpace(name: CGColorSpace.sRGB)!
        let provider = CGDataProvider(data: Data(data) as CFData)!
        let overlay = CGImage(width: pw, height: ph, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: bytesPerRow, space: cs,
                              bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
                              provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!

        let ctx = CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.scaleBy(x: scale, y: scale)
        if preview { ThemePreview.background(ctx,themeID.theme) } else { drawMockDesktop(ctx, screen: screen, dock: dock) }
        ctx.scaleBy(x: 1 / scale, y: 1 / scale)
        ctx.draw(overlay, in: CGRect(x: 0, y: 0, width: pw, height: ph))
        if settings.lights || preview {
            let strand = LightsPanel()
            strand.layout(on: screen, style: settings.lightStyle, theme: themeID.theme)
            ctx.scaleBy(x: scale, y: scale)
            ctx.translateBy(x: 0, y: preview ? canvas.height-LightsPanel.height : strand.frame.minY - screen.frame.minY)
            strand.renderPreview(in: ctx)
        }
        var image = ctx.makeImage()!
        if let c = value("--crop")?.split(separator: ",").compactMap({ Double($0) }), c.count == 4 {
            // crop given in points with a top-left origin
            image = image.cropping(to: CGRect(x: c[0] * scale, y: c[1] * scale, width: c[2] * scale, height: c[3] * scale)) ?? image
        }
        let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dest, image, nil)
        CGImageDestinationFinalize(dest)
        if let f = scene.santa.sleigh { print("flyer at", f.position) }
        print("wrote \(out) dock=\(String(describing: dock)) tree=\(scene.tree.position)")
        return 0
    }

    private static func drawMockDesktop(_ ctx: CGContext, screen: NSScreen, dock: DockInfo?) {
        let f = CGRect(origin: .zero, size: screen.frame.size)
        Tex.linear(ctx, CGPoint(x: 0, y: f.height), CGPoint(x: f.width, y: 0), [Tex.hex(0x1b2a4e), Tex.hex(0x3d3f73), Tex.hex(0x7a5c8c)])
        if !CommandLine.arguments.contains("--clean") {
        // a light window and a dark window to judge contrast
        ctx.setFillColor(Tex.rgb(0.97, 0.97, 0.98)); ctx.addPath(CGPath(roundedRect: CGRect(x: f.width * 0.52, y: f.height * 0.3, width: f.width * 0.4, height: f.height * 0.45), cornerWidth: 12, cornerHeight: 12, transform: nil)); ctx.fillPath()
        ctx.setFillColor(Tex.rgb(0.16, 0.16, 0.18)); ctx.addPath(CGPath(roundedRect: CGRect(x: f.width * 0.06, y: f.height * 0.22, width: f.width * 0.34, height: f.height * 0.4), cornerWidth: 12, cornerHeight: 12, transform: nil)); ctx.fillPath()
        }
        // menu bar
        let mb = max(0, screen.frame.maxY - screen.visibleFrame.maxY)
        ctx.setFillColor(Tex.rgb(1, 1, 1, 0.18)); ctx.fill(CGRect(x: 0, y: f.height - mb, width: f.width, height: mb))
        // dock
        if let d = dock {
            let r = d.barRect.offsetBy(dx: -screen.frame.minX, dy: -screen.frame.minY).insetBy(dx: 0, dy: 4)
            ctx.setFillColor(Tex.rgb(1, 1, 1, 0.3)); ctx.addPath(CGPath(roundedRect: r, cornerWidth: 18, cornerHeight: 18, transform: nil)); ctx.fillPath()
        }
    }
}

extension CGRect {
    var center: CGPoint { CGPoint(x: midX, y: midY) }
}

import SwiftUI

/// Developer tool: `HolidayOverlay --panel-snapshot out.png` renders the control panel.
enum PanelSnapshot {
    static func run(_ out: String) -> Int32 {
        let host = NSHostingView(rootView: ControlPanel(settings: Settings.shared, sendSanta: {}, clearDock: { true }, quit: {}).background(Color(white: 0.14)))
        host.appearance = NSAppearance(named: .darkAqua)
        let size = host.fittingSize
        host.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = host.appearance
        window.backgroundColor = NSColor(white: 0.16, alpha: 1)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        host.display()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return 1 }
        host.cacheDisplay(in: host.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: out))
        print("panel size: \(size)")
        return 0
    }
}
