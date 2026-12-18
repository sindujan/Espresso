import EspressoCore
import SwiftUI

/// The panel that opens from the menu bar cup (right-click, or any click if set in Settings).
struct PanelView: View {
    @ObservedObject private var controller = KeepAwakeController.shared
    let close: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            header
            ZStack {
                if controller.isActive { PulseRings(count: 3, period: 2.6, lineWidth: 1.5) }
                RoundActionButton(title: controller.isActive ? "Turn Off" : "Turn On", isOn: controller.isActive) {
                    controller.toggle()
                }
            }
            .frame(height: 170)

            VStack(spacing: 3) {
                Text(controller.headline).font(.title3.weight(.semibold))
                Text(controller.subtitle).font(.callout).foregroundStyle(.secondary)
            }

            Card(padding: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Keep awake for", systemImage: "timer").font(.caption).foregroundStyle(.secondary)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(KeepAwakeDuration.all) { d in
                            DurationChip(duration: d, selected: controller.isActive && controller.duration == d) {
                                controller.turnOn(for: d)
                            }
                        }
                    }
                }
            }

            HStack {
                Button { close(); WindowManager.shared.showSettings() } label: { Label("Settings", systemImage: "gearshape") }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(width: 300)
        .background(EspressoBackground(glowSize: 320))
        .environment(\.colorScheme, .dark)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "cup.and.heat.waves.fill")
                .foregroundStyle(LinearGradient(colors: Palette.colors, startPoint: .top, endPoint: .bottom))
            Text("Espresso").font(.headline)
            Spacer()
            Menu {
                Button("Settings…") { close(); WindowManager.shared.showSettings() }
                Button("About Espresso") { close(); AppInfo.showAboutPanel() }
                Divider()
                Button("Espresso on GitHub") { AppInfo.open(AppInfo.repository) }
                Button("Privacy Policy") { AppInfo.open(AppInfo.privacyPolicy) }
                Button("Check for Updates…") { close(); Updates.shared.checkForUpdates() }
                Button("Report a Problem") { AppInfo.open(AppInfo.issues) }
                Button("Contact the Developer") { AppInfo.open(AppInfo.contact) }
                Divider()
                Button("Quit Espresso") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "ellipsis.circle").font(.system(size: 15))
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
    }
}

private struct DurationChip: View {
    let duration: KeepAwakeDuration
    let selected: Bool
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            Text(duration.shortTitle)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: 26)
                .foregroundStyle(selected ? Color.black.opacity(0.85) : .white)
                .background(
                    Capsule().fill(selected ? AnyShapeStyle(LinearGradient(colors: [Palette.crema, Palette.crema.opacity(0.8)],
                                                                             startPoint: .top, endPoint: .bottom))
                                            : AnyShapeStyle(Color.white.opacity(hover ? 0.16 : 0.08)))
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help(duration.title)
        .accessibilityLabel("Keep awake for \(duration.title)")
    }
}
