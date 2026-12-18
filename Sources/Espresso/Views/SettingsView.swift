import EspressoCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject private var prefs = Preferences.shared
    @ObservedObject private var system = SystemState.shared
    @ObservedObject private var updates = Updates.shared

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                GradientSymbol(name: "cup.and.heat.waves.fill", size: 30, weight: .regular)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Espresso Settings").font(.title2.weight(.bold))
                    Text("Keep your Mac awake and unlocked.").font(.callout).foregroundStyle(.secondary)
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
                    Toggle("Check for updates automatically", isOn: Binding(
                        get: { updates.automaticallyChecks }, set: { updates.automaticallyChecks = $0 }))
                    Toggle("Download and install updates automatically", isOn: Binding(
                        get: { updates.automaticallyDownloads }, set: { updates.automaticallyDownloads = $0 }))
                        .disabled(!updates.automaticallyChecks)
                    HStack {
                        Text(lastCheckText).foregroundStyle(.secondary)
                        Spacer()
                        Button("Check Now") { updates.checkForUpdates() }
                            .disabled(!updates.canCheckForUpdates)
                    }
                } header: {
                    Text("Updates")
                } footer: {
                    Text("Espresso checks GitHub once a day for a new version. Updates are signed, and Espresso installs only ones signed by its developer. Automatic updates install when Espresso quits or restarts.")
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
        .onAppear { system.refreshLoginItem() }
    }

    private var lastCheckText: String {
        guard let date = updates.lastCheck else { return "Not checked yet" }
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .full
        return "Last checked \(f.localizedString(for: date, relativeTo: Date()))"
    }
}
