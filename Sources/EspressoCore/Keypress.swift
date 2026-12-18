import ApplicationServices
import CoreGraphics
import Foundation

/// Remote-desktop clients whose sessions have their own idle timer (Teams inside Citrix, for example).
public enum RemoteClients {
    /// Bundle ID prefixes of Citrix Workspace, Microsoft Remote Desktop / Windows App and VMware/Omnissa Horizon.
    public static let bundlePrefixes = [
        "com.citrix.",
        "com.microsoft.rdc.",
        "com.microsoft.windowsapp",
        "com.vmware.horizon",
        "com.omnissa.horizon",
    ]

    public static func isRemoteClient(bundleID: String?) -> Bool {
        guard let id = bundleID?.lowercased(), !id.isEmpty else { return false }
        return bundlePrefixes.contains { id.hasPrefix($0) }
    }
}

/// The invisible keypress that keeps remote sessions from marking the user Away, like Caffeine on Windows.
public enum Keypress {
    /// kVK_F15: no default action in macOS or Windows apps.
    public static let keyCode: CGKeyCode = 0x71

    /// macOS only delivers synthetic key events from apps the user has allowed under Accessibility.
    public static var hasAccessibilityAccess: Bool { AXIsProcessTrusted() }

    /// What System Settings calls this permission: "Accessibility" until macOS 26,
    /// "Device Control and Data Access" from macOS 27.
    public static func permissionName(macOSMajorVersion: Int = ProcessInfo.processInfo.operatingSystemVersion.majorVersion) -> String {
        macOSMajorVersion >= 27 ? "Device Control and Data Access" : "Accessibility"
    }

    /// Shows macOS's prompt that leads to Privacy & Security › Accessibility.
    public static func requestAccessibilityAccess() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    /// Presses and releases F15 for the app in front, and directly for each remote client in `extraPIDs`
    /// (remote clients in the background don't see the global event). Does nothing without Accessibility access.
    @discardableResult
    public static func sendF15(alsoTo extraPIDs: [pid_t] = []) -> Bool {
        guard hasAccessibilityAccess else { return false }
        let source = CGEventSource(stateID: .hidSystemState)
        for keyDown in [true, false] {
            guard let event = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: keyDown) else { return false }
            event.post(tap: .cghidEventTap)
            for pid in extraPIDs { event.postToPid(pid) }
        }
        return true
    }
}
