// Draws the DMG window background (660×480 pt) at the given scale, in Espresso's colours.
// It's light on purpose: Finder draws the icon names in dark text, which a dark background would hide.
// Usage: swift scripts/make-dmg-background.swift <output.png> <scale>
// Icon centres used by build-dmg.sh: Espresso (170,190), Applications (490,190), Uninstall (330,356).
import AppKit

let out = CommandLine.arguments[1]
let scale = CGFloat(Double(CommandLine.arguments[2]) ?? 1)
let W: CGFloat = 660, H: CGFloat = 480

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)  // points, so Finder treats the 2x file as Retina
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: r, green: g, blue: b, alpha: a)
}
/// Converts a top-left based y (as Finder uses) to AppKit's bottom-left.
func y(_ top: CGFloat) -> CGFloat { H - top }

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, centreY: CGFloat) {
    let p = NSMutableParagraphStyle(); p.alignment = .center
    let a = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                                        .foregroundColor: color, .paragraphStyle: p])
    let h = a.size().height
    a.draw(in: NSRect(x: 0, y: y(centreY) - h / 2, width: W, height: h))
}

let crema = rgb(0.96, 0.68, 0.33)
let roast = rgb(0.29, 0.15, 0.08)       // the icon's dark coffee
let arrowBrown = rgb(0.62, 0.38, 0.18)

// Milk foam to latte, with a crema glow in the top right.
NSGradient(colors: [rgb(0.99, 0.97, 0.93), rgb(0.93, 0.87, 0.79)], atLocations: [0, 1], colorSpace: .sRGB)!
    .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -60)
let glowCentre = NSPoint(x: W - 40, y: H + 20)
NSGradient(colors: [crema.withAlphaComponent(0.30), crema.withAlphaComponent(0)], atLocations: [0, 1], colorSpace: .sRGB)!
    .draw(fromCenter: glowCentre, radius: 0, toCenter: glowCentre, radius: 320, options: [])

text("Install Espresso", size: 22, weight: .bold, color: roast, centreY: 42)
text("Drag Espresso into your Applications folder", size: 13, weight: .regular, color: rgb(0.42, 0.30, 0.21), centreY: 70)

// Arrow from the app to Applications.
let arrow = NSBezierPath()
arrow.move(to: NSPoint(x: 250, y: y(190)))
arrow.line(to: NSPoint(x: 398, y: y(190)))
arrow.lineWidth = 5
arrow.lineCapStyle = .round
arrowBrown.setStroke()
arrow.setLineDash([2, 11], count: 2, phase: 0)
arrow.stroke()
let head = NSBezierPath()
head.move(to: NSPoint(x: 412, y: y(190)))
head.line(to: NSPoint(x: 394, y: y(178)))
head.line(to: NSPoint(x: 394, y: y(202)))
head.close()
arrowBrown.setFill()
head.fill()

// Divider and uninstall section.
roast.withAlphaComponent(0.16).setFill()
NSRect(x: 60, y: y(270), width: W - 120, height: 1).fill()
text("To remove Espresso later, open Uninstall Espresso", size: 11.5, weight: .regular,
     color: rgb(0.45, 0.34, 0.25), centreY: 288)

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
