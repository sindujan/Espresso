import Foundation

/// A "keep awake for" choice. `minutes == 0` means until turned off.
public struct KeepAwakeDuration: Hashable, Sendable, Identifiable {
    public let title: String
    public let shortTitle: String
    public let minutes: Int
    public var id: Int { minutes }

    public static let indefinitely = KeepAwakeDuration(title: "Indefinitely", shortTitle: "∞", minutes: 0)

    public static let all: [KeepAwakeDuration] = [
        .indefinitely,
        KeepAwakeDuration(title: "15 Minutes", shortTitle: "15m", minutes: 15),
        KeepAwakeDuration(title: "30 Minutes", shortTitle: "30m", minutes: 30),
        KeepAwakeDuration(title: "1 Hour", shortTitle: "1h", minutes: 60),
        KeepAwakeDuration(title: "2 Hours", shortTitle: "2h", minutes: 120),
        KeepAwakeDuration(title: "4 Hours", shortTitle: "4h", minutes: 240),
        KeepAwakeDuration(title: "8 Hours", shortTitle: "8h", minutes: 480),
        KeepAwakeDuration(title: "12 Hours", shortTitle: "12h", minutes: 720),
    ]

    public static func with(minutes: Int) -> KeepAwakeDuration {
        all.first { $0.minutes == minutes } ?? .indefinitely
    }
}

/// How time left is written. Minutes are rounded up, so "1m" shows until the very end.
public enum TimeText {
    /// "1h 20m", "2h", "45m".
    public static func remaining(seconds: Int) -> String {
        let minutes = roundedUpMinutes(seconds)
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return "\(m)m" }
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }

    /// "1:20" (hours:minutes), for the menu bar.
    public static func compact(seconds: Int) -> String {
        let minutes = roundedUpMinutes(seconds)
        return String(format: "%d:%02d", minutes / 60, minutes % 60)
    }

    private static func roundedUpMinutes(_ seconds: Int) -> Int {
        max(0, (seconds + 59) / 60)
    }
}
