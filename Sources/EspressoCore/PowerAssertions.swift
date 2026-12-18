import Foundation
import IOKit.pwr_mgt

/// The macOS power assertions that keep the Mac awake while Espresso is on.
///
/// * `PreventUserIdleSystemSleep`: the Mac stays awake, so VPN, downloads and background jobs keep running.
/// * `PreventUserIdleDisplaySleep`: the display stays on.
/// * `DeclareUserActivity`, refreshed by the caller every 30 s: resets the idle timer, so the screen saver
///   never starts, the screen never locks and local apps don't mark the user as idle.
///
/// Use it from one actor. Everything is released by `release()`, on deinit, and by macOS when the process exits.
public final class PowerAssertions {
    public enum Failure: Error, Equatable {
        case refused(system: IOReturn, display: IOReturn)
    }

    public private(set) var isHeld = false
    private var system: IOPMAssertionID = 0
    private var display: IOPMAssertionID = 0
    private var activity: IOPMAssertionID = 0
    private let activityName: String

    public init(activityName: String = "Espresso: preventing screen saver and lock") {
        self.activityName = activityName
    }

    deinit { release() }

    /// Takes the sleep assertions and declares user activity once. Throws, holding nothing, if macOS refuses.
    public func hold(reason: String) throws {
        release()
        let level = IOPMAssertionLevel(kIOPMAssertionLevelOn)
        let r1 = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                                             level, reason as CFString, &system)
        let r2 = IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                             level, reason as CFString, &display)
        guard r1 == kIOReturnSuccess, r2 == kIOReturnSuccess else {
            release()
            throw Failure.refused(system: r1, display: r2)
        }
        isHeld = true
        declareUserActivity()
    }

    /// Resets the idle timer. Call it about every 30 seconds while held.
    public func declareUserActivity() {
        guard isHeld else { return }
        // Passing the same ID back refreshes the existing assertion.
        IOPMAssertionDeclareUserActivity(activityName as CFString, kIOPMUserActiveLocal, &activity)
    }

    public func release() {
        for id in [system, display, activity] where id != 0 {
            IOPMAssertionRelease(id)
        }
        system = 0
        display = 0
        activity = 0
        isHeld = false
    }

    /// Assertion types this process holds right now, as macOS reports them. For tests and diagnostics.
    public static func typesHeldByThisProcess() -> Set<String> {
        var byProcess: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&byProcess) == kIOReturnSuccess,
              let all = byProcess?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return [] }
        let mine = all[NSNumber(value: ProcessInfo.processInfo.processIdentifier)] ?? []
        return Set(mine.compactMap { $0[kIOPMAssertionTypeKey] as? String })
    }
}
