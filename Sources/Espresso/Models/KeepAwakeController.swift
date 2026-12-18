import AppKit
import Combine
import EspressoCore

/// Turns Espresso on and off: holds the power assertions and runs the timers.
@MainActor
final class KeepAwakeController: ObservableObject {
    static let shared = KeepAwakeController()

    @Published private(set) var isActive = false
    @Published private(set) var endDate: Date?
    @Published private(set) var duration: KeepAwakeDuration?
    /// Why Espresso last turned itself off (timer ended, low battery), shown in the panel.
    @Published private(set) var lastStopReason: String?

    private let power = PowerAssertions()
    private var heartbeat: Timer?
    private var endTimer: Timer?
    private let prefs = Preferences.shared

    private init() {}

    // MARK: - On / off

    func toggle() {
        if isActive { turnOff() } else { turnOn(for: .with(minutes: prefs.defaultDurationMinutes)) }
    }

    func turnOn(for duration: KeepAwakeDuration) {
        stopTimers()
        do {
            try power.hold(reason: "Espresso is keeping this Mac awake")
        } catch {
            isActive = false
            presentError("macOS refused to keep the Mac awake (\(error)).")
            return
        }
        isActive = true
        lastStopReason = nil
        self.duration = duration

        heartbeat = repeatingTimer(every: 30) { [weak self] in
            self?.power.declareUserActivity()
            self?.checkBattery()
        }

        if duration.minutes > 0 {
            let end = Date().addingTimeInterval(TimeInterval(duration.minutes * 60))
            endDate = end
            let t = Timer(fire: end, interval: 0, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated { self?.turnOff(reason: "Timer ended") }
            }
            RunLoop.main.add(t, forMode: .common)
            endTimer = t
        } else {
            endDate = nil
        }

        checkBattery()
    }

    func turnOff(reason: String? = nil) {
        stopTimers()
        power.release()
        isActive = false
        endDate = nil
        duration = nil
        lastStopReason = reason
    }

    var remainingSeconds: Int? { endDate.map { Int($0.timeIntervalSinceNow) } }

    // MARK: - Status text, shared by the menu bar tooltip and the panel

    var headline: String { isActive ? "Espresso is On" : "Espresso is Off" }

    var subtitle: String {
        if isActive {
            if let end = endDate, let seconds = remainingSeconds {
                let f = DateFormatter()
                f.timeStyle = .short
                f.dateStyle = Calendar.current.isDateInToday(end) ? .none : .short
                return "Until \(f.string(from: end)) · \(TimeText.remaining(seconds: seconds)) left"
            }
            return "Your Mac won't sleep or lock"
        }
        if let reason = lastStopReason { return "Turned off: \(reason)" }
        return "Your Mac can sleep normally"
    }

    // MARK: - Battery guard

    private func checkBattery() {
        guard isActive else { return }
        let status = BatteryStatus.current()
        if BatteryGuard.shouldTurnOff(status, enabled: prefs.batteryGuardEnabled, threshold: prefs.batteryGuardPercent),
           let status {
            turnOff(reason: "Battery at \(status.percent)%")
        }
    }

    // MARK: - Helpers

    private func stopTimers() {
        [heartbeat, endTimer].forEach { $0?.invalidate() }
        heartbeat = nil
        endTimer = nil
    }

    private func repeatingTimer(every interval: TimeInterval, _ block: @escaping @MainActor () -> Void) -> Timer {
        let t = Timer(timeInterval: interval, repeats: true) { _ in MainActor.assumeIsolated { block() } }
        t.tolerance = 2
        RunLoop.main.add(t, forMode: .common)
        return t
    }

    private func presentError(_ message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Espresso couldn't turn on"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.runModal()
    }
}
