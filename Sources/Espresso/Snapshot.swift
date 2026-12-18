import AppKit
import SwiftUI

/// Developer flag: `--snapshot=<folder>` draws the panel, Settings and Welcome windows to PNGs and quits.
/// Used for checking the design and for README screenshots, e.g.
/// `build/Espresso.app/Contents/MacOS/Espresso --snapshot=$HOME/Desktop/espresso-shots`
@MainActor
enum Snapshot {
    static var folder: URL? {
        CommandLine.arguments.first { $0.hasPrefix("--snapshot=") }
            .map { URL(fileURLWithPath: String($0.dropFirst("--snapshot=".count))) }
    }

    static func run(into folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        render(PanelView {}, size: NSSize(width: 300, height: 600), to: folder.appendingPathComponent("panel.png"))
        render(SettingsView(), size: NSSize(width: 540, height: 680), to: folder.appendingPathComponent("settings.png"))
        render(WelcomeView {}, size: NSSize(width: 600, height: 760), to: folder.appendingPathComponent("welcome.png"))
        print("Wrote snapshots to \(folder.path)")
    }

    private static func render<V: View>(_ view: V, size: NSSize, to url: URL) {
        let host = NSHostingView(rootView: view.environment(\.colorScheme, .dark))
        let fitting = host.fittingSize
        host.frame = NSRect(origin: .zero, size: NSSize(width: size.width, height: max(fitting.height, 100)))
        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        window.orderFrontRegardless()
        RunLoop.main.run(until: Date().addingTimeInterval(1.0))
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return }
        host.cacheDisplay(in: host.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
        window.close()
    }
}
