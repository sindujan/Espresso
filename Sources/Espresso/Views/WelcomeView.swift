import EspressoCore
import SwiftUI

/// First-run screen, in the style of Spruce's hero screens.
struct WelcomeView: View {
    let onFinish: () -> Void
    @ObservedObject private var system = SystemState.shared

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                PulseRings(count: 2, period: 3.2, lineWidth: 1.5).frame(width: 210, height: 210)
                GradientSymbol(name: "cup.and.heat.waves.fill", size: 78)
            }
            .frame(height: 150)
            .padding(.top, 34)

            VStack(spacing: 8) {
                Text("Welcome to Espresso").font(.system(size: 32, weight: .bold))
                Text("Your Mac stays awake and unlocked while Espresso is on.")
                    .font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 480)
            }

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    FeatureRow(symbol: "moon.zzz.fill", title: "No sleep",
                               text: "VPN connections, downloads and background jobs keep running.")
                    FeatureRow(symbol: "lock.open.fill", title: "No screen lock",
                               text: "The screen saver and lock screen stay away until you turn Espresso off.")
                    FeatureRow(symbol: "timer", title: "Timers and battery guard",
                               text: "Keep awake for 15 minutes to 12 hours, and turn off when the battery runs low.")
                }
            }

            Card(padding: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(isOn: Binding(get: { system.openAtLogin }, set: { system.setOpenAtLogin($0) })) {
                        Text("Open Espresso at login").frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .toggleStyle(.switch)
            }

            Spacer(minLength: 4)

            RoundActionButton(title: "Start", isOn: true, size: 96, action: onFinish)
                .keyboardShortcut(.defaultAction)

            Label("Espresso lives in your menu bar. Click the cup to turn it on or off; right-click for more.",
                  systemImage: "menubar.arrow.up.rectangle")
                .font(.caption).foregroundStyle(.secondary)
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 40)
        .frame(width: 600, height: 760)
        .background(EspressoBackground())
        .tint(Palette.accent)
    }
}

private struct FeatureRow: View {
    let symbol: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(LinearGradient(colors: [.white, Palette.accent], startPoint: .top, endPoint: .bottom))
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
