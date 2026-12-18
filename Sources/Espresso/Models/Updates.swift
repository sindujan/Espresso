import AppKit
import Combine
import Sparkle

/// Automatic updates through Sparkle (https://sparkle-project.org).
///
/// Espresso reads the update feed (`SUFeedURL` in Info.plist): an appcast.xml published with each GitHub release.
/// Every update is checked against the EdDSA public key in Info.plist (`SUPublicEDKey`) before it's installed,
/// so only updates signed with the maintainer's private key can replace the app.
@MainActor
final class Updates: NSObject, ObservableObject {
    static let shared = Updates()

    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: nil, userDriverDelegate: self)
    private var updater: SPUUpdater { controller.updater }
    private var observations: [NSKeyValueObservation] = []

    /// Starts Sparkle's scheduled checks. Only in a real app bundle: `swift run` has no Info.plist feed.
    func start() {
        guard Bundle.main.bundleURL.pathExtension == "app" else { return }
        controller.startUpdater()
        // Keep Settings in step when Sparkle changes these itself (for example after its first-run question).
        observations = [
            updater.observe(\.automaticallyChecksForUpdates) { [weak self] _, _ in self?.changed() },
            updater.observe(\.automaticallyDownloadsUpdates) { [weak self] _, _ in self?.changed() },
            updater.observe(\.lastUpdateCheckDate) { [weak self] _, _ in self?.changed() },
            updater.observe(\.canCheckForUpdates) { [weak self] _, _ in self?.changed() },
        ]
    }

    func checkForUpdates() {
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }

    var canCheckForUpdates: Bool { updater.canCheckForUpdates }

    /// Checks once a day in the background. Sparkle asks the user about this on the second launch.
    var automaticallyChecks: Bool {
        get { updater.automaticallyChecksForUpdates }
        set { objectWillChange.send(); updater.automaticallyChecksForUpdates = newValue }
    }

    /// Downloads updates in the background and installs them when Espresso quits.
    var automaticallyDownloads: Bool {
        get { updater.automaticallyDownloadsUpdates }
        set { objectWillChange.send(); updater.automaticallyDownloadsUpdates = newValue }
    }

    var lastCheck: Date? { updater.lastUpdateCheckDate }

    private nonisolated func changed() {
        Task { @MainActor in self.objectWillChange.send() }
    }
}

extension Updates: SPUStandardUserDriverDelegate {
    /// Espresso lives in the menu bar, so a scheduled update must not pop up over whatever the user is doing.
    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    /// When a background check finds an update, bring its window to the front instead of leaving it behind
    /// other apps, where a menu bar app's window would otherwise go unnoticed.
    nonisolated func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        guard handleShowingUpdate, !state.userInitiated else { return }
        Task { @MainActor in NSApp.activate(ignoringOtherApps: true) }
    }
}
