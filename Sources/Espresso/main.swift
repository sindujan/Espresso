import AppKit
import ServiceManagement

// Used by "Uninstall Espresso": remove the login item (macOS keeps it listed even after the
// app is deleted) and exit without showing any UI.
if CommandLine.arguments.contains("--uninstall-cleanup") {
    try? SMAppService.mainApp.unregister()
    exit(0)
}

MainActor.assumeIsolated {
    if let folder = Snapshot.folder {
        NSApplication.shared.setActivationPolicy(.accessory)
        Snapshot.run(into: folder)
        exit(0)
    }
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)  // menu bar only, no Dock icon
    app.run()
}
