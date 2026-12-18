import AppKit
import Combine
import EspressoCore
import ServiceManagement

/// User settings, persisted in UserDefaults and observable from SwiftUI.
@MainActor
final class Preferences: ObservableObject {
    static let shared = Preferences()
    private let store = UserDefaults.standard

    @Published var activateOnLaunch: Bool { didSet { store.set(activateOnLaunch, forKey: Keys.activateOnLaunch) } }
    @Published var defaultDurationMinutes: Int { didSet { store.set(defaultDurationMinutes, forKey: Keys.defaultDuration) } }
    @Published var leftClickToggles: Bool { didSet { store.set(leftClickToggles, forKey: Keys.leftClickToggles) } }
    @Published var showTimeInMenuBar: Bool { didSet { store.set(showTimeInMenuBar, forKey: Keys.showTimeInMenuBar) } }
    @Published var batteryGuardEnabled: Bool { didSet { store.set(batteryGuardEnabled, forKey: Keys.batteryGuard) } }
    @Published var batteryGuardPercent: Int { didSet { store.set(batteryGuardPercent, forKey: Keys.batteryGuardPercent) } }
    @Published var hasCompletedOnboarding: Bool { didSet { store.set(hasCompletedOnboarding, forKey: Keys.onboarded) } }

    private enum Keys {
        static let activateOnLaunch = "activateOnLaunch"
        static let defaultDuration = "defaultDurationMinutes"
        static let leftClickToggles = "leftClickToggles"
        static let showTimeInMenuBar = "showTimeInMenuBar"
        static let batteryGuard = "batteryGuardEnabled"
        static let batteryGuardPercent = "batteryGuardPercent"
        static let onboarded = "hasCompletedOnboarding"
    }

    private init() {
        store.register(defaults: [
            Keys.activateOnLaunch: true,
            Keys.defaultDuration: 0,
            Keys.leftClickToggles: true,
            Keys.showTimeInMenuBar: true,
            Keys.batteryGuard: true,
            Keys.batteryGuardPercent: 10,
            Keys.onboarded: false,
        ])
        // Settings from version 1.0 that no longer exist.
        store.removeObject(forKey: "simulateKeypress")
        store.removeObject(forKey: "keypressIntervalSeconds")
        activateOnLaunch = store.bool(forKey: Keys.activateOnLaunch)
        defaultDurationMinutes = store.integer(forKey: Keys.defaultDuration)
        leftClickToggles = store.bool(forKey: Keys.leftClickToggles)
        showTimeInMenuBar = store.bool(forKey: Keys.showTimeInMenuBar)
        batteryGuardEnabled = store.bool(forKey: Keys.batteryGuard)
        batteryGuardPercent = store.integer(forKey: Keys.batteryGuardPercent)
        hasCompletedOnboarding = store.bool(forKey: Keys.onboarded)
    }
}

/// Live system state the windows show: the login item.
@MainActor
final class SystemState: ObservableObject {
    static let shared = SystemState()
    @Published private(set) var openAtLogin = SMAppService.mainApp.status == .enabled
    @Published private(set) var loginNeedsApproval = SMAppService.mainApp.status == .requiresApproval
    @Published private(set) var loginError: String?

    func setOpenAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = error.localizedDescription
        }
        refreshLoginItem()
    }

    func refreshLoginItem() {
        openAtLogin = SMAppService.mainApp.status == .enabled
        loginNeedsApproval = SMAppService.mainApp.status == .requiresApproval
    }
}

