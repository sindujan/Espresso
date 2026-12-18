import AppKit
import Combine
import EspressoCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let popover = NSPopover()
    private let controller = KeepAwakeController.shared
    private let prefs = Preferences.shared
    private var subscriptions = Set<AnyCancellable>()
    private var clockTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.imagePosition = .imageLeading
        }

        popover.behavior = .transient
        popover.animates = true
        popover.appearance = NSAppearance(named: .darkAqua)
        popover.contentViewController = NSHostingController(rootView: PanelView { [weak self] in
            self?.popover.performClose(nil)
        })

        // Redraw the menu bar item whenever state or settings change.
        controller.objectWillChange.merge(with: prefs.objectWillChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.refreshStatusItem() }
            .store(in: &subscriptions)
        // Keypress settings take effect immediately.
        prefs.$simulateKeypress.combineLatest(prefs.$keypressIntervalSeconds)
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.controller.restartKeypressTimer() }
            .store(in: &subscriptions)

        let clock = Timer(timeInterval: 15, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refreshStatusItem() }
        }
        RunLoop.main.add(clock, forMode: .common)
        clockTimer = clock

        if prefs.activateOnLaunch { controller.turnOn(for: .with(minutes: prefs.defaultDurationMinutes)) }
        refreshStatusItem()

        if !prefs.hasCompletedOnboarding {
            WindowManager.shared.showWelcome()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.turnOff()
    }

    /// Opening the app again from Finder or Spotlight shows Settings (there is no Dock window).
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        WindowManager.shared.showSettings()
        return true
    }

    // MARK: - Menu bar item

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        let secondary = event.type == .rightMouseUp || event.modifierFlags.contains(.control)
            || event.modifierFlags.contains(.option)
        if prefs.leftClickToggles && !secondary {
            if popover.isShown { popover.performClose(nil) }
            controller.toggle()
        } else {
            togglePopover(from: sender)
        }
    }

    private func togglePopover(from button: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func refreshStatusItem() {
        guard let button = statusItem?.button else { return }
        let on = controller.isActive
        // The "on" cup shares its height with steam, so draw it larger to match the "off" cup's width.
        let config = NSImage.SymbolConfiguration(pointSize: on ? 17 : 14, weight: .medium)
        let image = NSImage(systemSymbolName: on ? "cup.and.heat.waves.fill" : "cup.and.saucer",
                            accessibilityDescription: on ? "Espresso is on" : "Espresso is off")?
            .withSymbolConfiguration(config)
        image?.isTemplate = true
        button.image = image
        button.appearsDisabled = !on

        if on, prefs.showTimeInMenuBar, let seconds = controller.remainingSeconds {
            button.attributedTitle = NSAttributedString(
                string: " " + TimeText.compact(seconds: seconds),
                attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)])
        } else {
            button.title = ""
        }

        let hint = prefs.leftClickToggles ? "Click to turn on or off · Right-click for more" : "Click for options"
        button.toolTip = "\(controller.headline)\n\(controller.subtitle)\n\(hint)"
    }
}

/// Opens and reuses the app's windows. As a menu bar app, Espresso has to bring itself forward.
@MainActor
final class WindowManager {
    static let shared = WindowManager()
    private var settingsWindow: NSWindow?
    private var welcomeWindow: NSWindow?

    func showSettings() {
        if settingsWindow == nil {
            settingsWindow = makeWindow(title: "Espresso Settings", content: SettingsView())
        }
        present(settingsWindow!)
    }

    func showWelcome() {
        if welcomeWindow == nil {
            welcomeWindow = makeWindow(title: "Welcome to Espresso", content: WelcomeView {
                Preferences.shared.hasCompletedOnboarding = true
                if !KeepAwakeController.shared.isActive {
                    KeepAwakeController.shared.turnOn(for: .with(minutes: Preferences.shared.defaultDurationMinutes))
                }
                self.welcomeWindow?.close()
            })
        }
        present(welcomeWindow!)
    }

    /// Dark, title-less windows like Spruce's (`.hiddenTitleBar`).
    private func makeWindow<V: View>(title: String, content: V) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: content))
        window.title = title
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.appearance = NSAppearance(named: .darkAqua)
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }

    private func present(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }
}
