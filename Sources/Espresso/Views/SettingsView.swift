import Combine
import EspressoCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject private var prefs = Preferences.shared
    @ObservedObject private var system = SystemState.shared
    private let poll = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                GradientSymbol(name: "cup.and.heat.waves.fill", size: 30, weight: .regular)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Espresso Settings").font(.title2.weight(.bold))
                    Text("Keep your Mac awake, unlocked and available.").font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 28)
            .padding(.top, 34)
            .padding(.bottom, 6)

            Form {
                Section("Startup") {
                    Toggle("Open Espresso at login", isOn: Binding(
                        get: { system.openAtLogin }, set: { system.setOpenAtLogin($0) }))
                    if system.loginNeedsApproval {
                        Text("Approve Espresso in System Settings › General › Login Items.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    if let error = system.loginError {
                        Text("Couldn't change the login item: \(error). Move Espresso to your Applications folder and try again.")
                            .font(.caption).foregroundStyle(.red)
                    }
                    Toggle("Turn on when Espresso opens", isOn: $prefs.activateOnLaunch)
                }

                Section("Behaviour") {
                    Picker("Default duration", selection: $prefs.defaultDurationMinutes) {
                        ForEach(KeepAwakeDuration.all) { Text($0.title).tag($0.minutes) }
                    }
                    Picker("Clicking the menu bar cup", selection: $prefs.leftClickToggles) {
                        Text("Turns Espresso on or off").tag(true)
                        Text("Opens the panel").tag(false)
                    }
                    Toggle("Show time remaining in the menu bar", isOn: $prefs.showTimeInMenuBar)
                }

                Section {
                    Toggle("Turn off when the battery is low", isOn: $prefs.batteryGuardEnabled)
                    Picker("Battery level", selection: $prefs.batteryGuardPercent) {
                        ForEach([5, 10, 20, 30, 50], id: \.self) { Text("\($0)%").tag($0) }
                    }
                    .disabled(!prefs.batteryGuardEnabled)
                } header: {
                    Text("Battery")
                } footer: {
                    Text("Only applies when running on battery. Closing the lid still puts a MacBook to sleep unless it's connected to power and an external display.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section {
                    Toggle("Simulate a keypress to stay Available", isOn: $prefs.simulateKeypress)
                        .onChange(of: prefs.simulateKeypress) { _, on in
                            if on && !system.hasAccessibility { system.requestAccessibility() }
                        }
                    Picker("Send it every", selection: $prefs.keypressIntervalSeconds) {
                        Text("30 seconds").tag(30)
                        Text("1 minute").tag(60)
                        Text("2 minutes").tag(120)
                        Text("4 minutes").tag(240)
                    }
                    .disabled(!prefs.simulateKeypress)
                    HStack(spacing: 10) {
                        Image(systemName: system.hasAccessibility ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(system.hasAccessibility ? .green : .orange)
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(system.hasAccessibility ? "\(Keypress.permissionName()) access is on" : "\(Keypress.permissionName()) access is needed")
                            Text("In System Settings › Privacy & Security. macOS needs it before an app can send keystrokes.")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !system.hasAccessibility {
                            Button("Allow Access…") { system.requestAccessibility() }
                        }
                    }
                } header: {
                    Text("Citrix & Teams")
                } footer: {
                    Text("Sends an invisible F15 key, like Caffeine on Windows. It does nothing in apps, but it stops Citrix, Remote Desktop and the Teams running inside them from marking you Away. Some Citrix setups only count input while the Citrix window is in front.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("About") {
                    LabeledContent("Version", value: "\(AppInfo.version) (\(AppInfo.build))")
                    LabeledContent("Developer", value: "\(AppInfo.developer), \(AppInfo.company)")
                    LabeledContent("Contact") {
                        Link(AppInfo.contactEmail, destination: AppInfo.contact)
                    }
                    LabeledContent("License", value: AppInfo.license)
                    HStack {
                        Button("About Espresso") { AppInfo.showAboutPanel() }
                        Button("Privacy Policy") { AppInfo.open(AppInfo.privacyPolicy) }
                        Button("GitHub") { AppInfo.open(AppInfo.repository) }
                    }
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .frame(width: 540, height: 680)
        .background(EspressoBackground())
        .tint(Palette.accent)
        .onReceive(poll) { _ in system.refreshAccessibility() }
        .onAppear { system.refreshLoginItem() }
    }
}
