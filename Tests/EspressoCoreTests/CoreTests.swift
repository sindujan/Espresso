import EspressoCore
import IOKit.pwr_mgt
import Testing

@Suite struct TimeTextTests {
    @Test(arguments: [
        (0, "0m"), (1, "1m"), (59, "1m"), (60, "1m"), (61, "2m"),
        (45 * 60, "45m"), (3600, "1h"), (3601, "1h 1m"), (80 * 60, "1h 20m"), (12 * 3600, "12h"),
    ])
    func remaining(seconds: Int, expected: String) {
        #expect(TimeText.remaining(seconds: seconds) == expected)
    }

    @Test(arguments: [(0, "0:00"), (30, "0:01"), (3600, "1:00"), (80 * 60, "1:20"), (12 * 3600 - 1, "12:00")])
    func compact(seconds: Int, expected: String) {
        #expect(TimeText.compact(seconds: seconds) == expected)
    }

    @Test func negativeSecondsShowZero() {
        #expect(TimeText.remaining(seconds: -30) == "0m")
    }
}

@Suite struct DurationTests {
    @Test func indefinitelyComesFirstAndMinutesAreUnique() {
        #expect(KeepAwakeDuration.all.first == .indefinitely)
        #expect(Set(KeepAwakeDuration.all.map(\.minutes)).count == KeepAwakeDuration.all.count)
    }

    @Test func unknownMinutesFallBackToIndefinitely() {
        #expect(KeepAwakeDuration.with(minutes: 60).title == "1 Hour")
        #expect(KeepAwakeDuration.with(minutes: 7) == .indefinitely)
    }
}

@Suite struct BatteryGuardTests {
    @Test func turnsOffOnlyOnLowBattery() {
        let low = BatteryStatus(percent: 8, onBattery: true)
        #expect(BatteryGuard.shouldTurnOff(low, enabled: true, threshold: 10))
        #expect(BatteryGuard.shouldTurnOff(BatteryStatus(percent: 10, onBattery: true), enabled: true, threshold: 10))
        #expect(!BatteryGuard.shouldTurnOff(BatteryStatus(percent: 11, onBattery: true), enabled: true, threshold: 10))
    }

    @Test func neverTurnsOffWhenChargingDisabledOrNoBattery() {
        #expect(!BatteryGuard.shouldTurnOff(BatteryStatus(percent: 3, onBattery: false), enabled: true, threshold: 10))
        #expect(!BatteryGuard.shouldTurnOff(BatteryStatus(percent: 3, onBattery: true), enabled: false, threshold: 10))
        #expect(!BatteryGuard.shouldTurnOff(nil, enabled: true, threshold: 10))
    }
}

@Suite struct PermissionNameTests {
    @Test func namesThePermissionAsSystemSettingsDoes() {
        #expect(Keypress.permissionName(macOSMajorVersion: 14) == "Accessibility")
        #expect(Keypress.permissionName(macOSMajorVersion: 26) == "Accessibility")
        #expect(Keypress.permissionName(macOSMajorVersion: 27) == "Device Control and Data Access")
    }
}

@Suite struct RemoteClientTests {
    @Test(arguments: [
        "com.citrix.receiver.icaviewer.mac", "com.citrix.ReceiverHelper", "com.microsoft.rdc.macos",
        "com.microsoft.windowsapp", "com.vmware.horizon", "com.omnissa.horizon.client.mac",
    ])
    func recognisesRemoteClients(id: String) {
        #expect(RemoteClients.isRemoteClient(bundleID: id))
    }

    @Test(arguments: ["com.microsoft.teams2", "com.apple.Safari", "com.example.wordcraft", "org.citrixfans.app", ""])
    func ignoresOtherApps(id: String) {
        #expect(!RemoteClients.isRemoteClient(bundleID: id))
    }

    @Test func ignoresMissingBundleID() {
        #expect(!RemoteClients.isRemoteClient(bundleID: nil))
    }
}

@Suite(.serialized) struct PowerAssertionTests {
    @Test func holdsAndReleasesTheSleepAssertions() throws {
        let power = PowerAssertions(activityName: "EspressoCoreTests")
        try power.hold(reason: "EspressoCoreTests")
        #expect(power.isHeld)
        let held = PowerAssertions.typesHeldByThisProcess()
        #expect(held.contains(kIOPMAssertionTypePreventUserIdleSystemSleep))
        #expect(held.contains(kIOPMAssertionTypePreventUserIdleDisplaySleep))

        power.release()
        #expect(!power.isHeld)
        let after = PowerAssertions.typesHeldByThisProcess()
        #expect(!after.contains(kIOPMAssertionTypePreventUserIdleSystemSleep))
        #expect(!after.contains(kIOPMAssertionTypePreventUserIdleDisplaySleep))
    }

    @Test func releasesWhenDeallocated() throws {
        do {
            let power = PowerAssertions()
            try power.hold(reason: "EspressoCoreTests")
            #expect(PowerAssertions.typesHeldByThisProcess().contains(kIOPMAssertionTypePreventUserIdleSystemSleep))
        }
        #expect(!PowerAssertions.typesHeldByThisProcess().contains(kIOPMAssertionTypePreventUserIdleSystemSleep))
    }

    @Test func holdingTwiceDoesNotLeak() throws {
        let power = PowerAssertions()
        try power.hold(reason: "first")
        try power.hold(reason: "second")
        power.release()
        #expect(!PowerAssertions.typesHeldByThisProcess().contains(kIOPMAssertionTypePreventUserIdleSystemSleep))
    }
}
