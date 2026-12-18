import Foundation
import IOKit.ps

public struct BatteryStatus: Equatable, Sendable {
    public var percent: Int
    public var onBattery: Bool

    public init(percent: Int, onBattery: Bool) {
        self.percent = percent
        self.onBattery = onBattery
    }

    /// The internal battery, or nil on a Mac without one.
    public static func current() -> BatteryStatus? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return nil }
        for source in sources {
            guard let d = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                  let current = d[kIOPSCurrentCapacityKey] as? Int,
                  let max = d[kIOPSMaxCapacityKey] as? Int, max > 0 else { continue }
            let onBattery = (d[kIOPSPowerSourceStateKey] as? String) == kIOPSBatteryPowerValue
            return BatteryStatus(percent: current * 100 / max, onBattery: onBattery)
        }
        return nil
    }
}

/// Turns Espresso off when a MacBook running on battery gets low, so it can't drain the battery flat.
public enum BatteryGuard {
    public static func shouldTurnOff(_ status: BatteryStatus?, enabled: Bool, threshold: Int) -> Bool {
        guard enabled, let status else { return false }
        return status.onBattery && status.percent <= threshold
    }
}
