import AppKit
import SwiftUI

/// Espresso's colours, built like Spruce's section gradients: a bright accent and a deep base.
enum Palette {
    /// Crema gold, the accent.
    static let crema = Color(red: 0.96, green: 0.68, blue: 0.33)
    /// Deep roast, the base of the background.
    static let roast = Color(red: 0.32, green: 0.15, blue: 0.07)
    static let colors = [crema, roast]
    static let accent = crema
}

/// Dark gradient background with a soft glow in the corner, the same as Spruce's `ModuleBackground`.
struct EspressoBackground: View {
    var glowSize: CGFloat = 520
    var body: some View {
        LinearGradient(colors: [Palette.roast.opacity(0.95), Color(white: 0.07)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay(alignment: .topTrailing) {
                Circle().fill(Palette.crema.opacity(0.30)).frame(width: glowSize).blur(radius: glowSize / 4.3)
                    .offset(x: glowSize * 0.3, y: -glowSize * 0.38)
            }
            .ignoresSafeArea()
    }
}

/// The big round action button, as in Spruce.
struct RoundActionButton: View {
    let title: String
    var isOn = false
    var size: CGFloat = 110
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: isOn ? Palette.colors.map { $0.opacity(0.95) }
                                                      : [Color(white: 0.32), Color(white: 0.16)],
                                         startPoint: .top, endPoint: .bottom))
                    .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 2))
                    .shadow(color: (isOn ? Palette.accent : .black).opacity(hover ? 0.8 : 0.45), radius: hover ? 24 : 12)
                VStack(spacing: 4) {
                    Image(systemName: isOn ? "cup.and.heat.waves.fill" : "cup.and.saucer")
                        .font(.system(size: size * 0.24, weight: .medium))
                    Text(title).font(.headline)
                }
                .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
            .scaleEffect(hover ? 1.04 : 1)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { h in withAnimation(.easeOut(duration: 0.15)) { hover = h } }
        .accessibilityLabel(title)
    }
}

/// Rings that pulse outward while Espresso is on. Still when Reduce Motion is on. From Spruce.
struct PulseRings: View {
    var color: Color = Palette.accent
    var count = 3
    /// Seconds for one ring to travel out.
    var period: Double = 2.6
    var lineWidth: CGFloat = 2
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { tl in
            Canvas { ctx, size in
                let t = reduceMotion ? 0.4 * period : tl.date.timeIntervalSinceReferenceDate
                let maxR = min(size.width, size.height) / 2
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                for i in 0..<count {
                    let p = (t / period + Double(i) / Double(count)).truncatingRemainder(dividingBy: 1)
                    let r = maxR * CGFloat(0.4 + 0.6 * p)
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                               with: .color(color.opacity(0.55 * (1 - p))), lineWidth: lineWidth)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

struct Card<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.08)))
    }
}

/// An SF Symbol filled with the white-to-crema gradient used for big icons.
struct GradientSymbol: View {
    let name: String
    var size: CGFloat
    var weight: Font.Weight = .light
    var body: some View {
        Image(systemName: name)
            .font(.system(size: size, weight: weight))
            .foregroundStyle(LinearGradient(colors: [.white, Palette.accent], startPoint: .top, endPoint: .bottom))
            .shadow(color: Palette.accent.opacity(0.6), radius: size / 4)
    }
}
