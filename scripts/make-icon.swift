// Draws the Espresso app icon (1024×1024 PNG) with Core Graphics: a white steaming cup on a saucer, on an
// espresso squircle from deep roast to crema, with two small sparkles. Built like Spruce's icon.
// Usage: swift scripts/make-icon.swift <output.png> [uninstall]
//   uninstall: adds a red trash badge, for the "Uninstall Espresso" app.
import AppKit
import CoreGraphics

let size: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png"
let uninstallBadge = CommandLine.arguments.dropFirst(2).first == "uninstall"

let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: r, green: g, blue: b, alpha: a) }

// macOS icon grid: 824pt body centred in the 1024 canvas, corner radius ≈ 185.
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let squircle = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)

// Drop shadow.
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: color(0, 0, 0, 0.35))
ctx.addPath(squircle)
ctx.setFillColor(color(0.20, 0.09, 0.04))
ctx.fillPath()
ctx.restoreGState()

// Background: deep roast → espresso brown → crema gold (top right).
ctx.saveGState()
ctx.addPath(squircle)
ctx.clip()
let bg = CGGradient(colorsSpace: space,
                    colors: [color(0.14, 0.06, 0.03), color(0.45, 0.22, 0.09), color(0.97, 0.70, 0.36)] as CFArray,
                    locations: [0, 0.6, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 160, y: 100), end: CGPoint(x: 880, y: 924), options: [])

// Soft glow behind the cup.
let glow = CGGradient(colorsSpace: space, colors: [color(1, 0.86, 0.62, 0.45), color(1, 0.86, 0.62, 0)] as CFArray, locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 500, y: 470), startRadius: 0,
                       endCenter: CGPoint(x: 500, y: 470), endRadius: 380, options: [])

// A faint wave across the lower body (Spruce has a heartbeat line here).
ctx.setStrokeColor(color(1, 1, 1, 0.13))
ctx.setLineWidth(20)
ctx.setLineCap(.round)
let wave = CGMutablePath()
wave.move(to: CGPoint(x: 150, y: 175))
var x: CGFloat = 150
while x < 870 {
    wave.addCurve(to: CGPoint(x: x + 120, y: 175), control1: CGPoint(x: x + 40, y: 215), control2: CGPoint(x: x + 80, y: 135))
    x += 120
}
ctx.addPath(wave)
ctx.strokePath()
ctx.restoreGState()

// The cup, saucer and steam, in white with a soft shadow. Shifted left and down a little so the cup itself
// (not the cup plus handle) sits in the optical centre.
let white = color(1, 1, 1)
let shadow = color(0.15, 0.05, 0.0, 0.45)
ctx.saveGState()
ctx.translateBy(x: -26, y: -22)

// Steam: three wavy strokes.
let steam = CGMutablePath()
for sx: CGFloat in [432, 512, 592] {
    steam.move(to: CGPoint(x: sx, y: 640))
    steam.addCurve(to: CGPoint(x: sx, y: 740), control1: CGPoint(x: sx - 40, y: 670), control2: CGPoint(x: sx + 40, y: 710))
    steam.addCurve(to: CGPoint(x: sx, y: 830), control1: CGPoint(x: sx - 40, y: 770), control2: CGPoint(x: sx + 30, y: 800))
}
// Handle: a ring on the right, partly behind the cup.
let handle = CGPath(ellipseIn: CGRect(x: 660, y: 405, width: 150, height: 160), transform: nil)
// Cup body: a bowl with a flat top, under an elliptical rim.
let cup = CGMutablePath()
cup.move(to: CGPoint(x: 296, y: 590))
cup.addLine(to: CGPoint(x: 728, y: 590))
cup.addCurve(to: CGPoint(x: 612, y: 330), control1: CGPoint(x: 728, y: 430), control2: CGPoint(x: 690, y: 330))
cup.addLine(to: CGPoint(x: 412, y: 330))
cup.addCurve(to: CGPoint(x: 296, y: 590), control1: CGPoint(x: 334, y: 330), control2: CGPoint(x: 296, y: 430))
cup.closeSubpath()
// Saucer.
let saucer = CGPath(roundedRect: CGRect(x: 236, y: 268, width: 552, height: 50), cornerWidth: 25, cornerHeight: 25, transform: nil)

ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: shadow)
ctx.setStrokeColor(white)
ctx.setLineCap(.round)
ctx.setLineJoin(.round)
ctx.setLineWidth(34)
ctx.addPath(steam)
ctx.strokePath()
ctx.setLineWidth(42)
ctx.addPath(handle)
ctx.strokePath()
ctx.setFillColor(white)
ctx.addPath(cup)
ctx.addPath(saucer)
ctx.addEllipse(in: CGRect(x: 296, y: 556, width: 432, height: 68))   // rim
ctx.fillPath()
ctx.setShadow(offset: .zero, blur: 0, color: nil)

// Espresso in the cup, with a crema highlight.
let surface = CGRect(x: 322, y: 566, width: 380, height: 48)
let crema = CGGradient(colorsSpace: space, colors: [color(0.86, 0.58, 0.30), color(0.42, 0.20, 0.08)] as CFArray, locations: [0, 1])!
ctx.saveGState()
ctx.addEllipse(in: surface)
ctx.clip()
ctx.drawLinearGradient(crema, start: CGPoint(x: 512, y: surface.maxY), end: CGPoint(x: 512, y: surface.minY), options: [])
ctx.restoreGState()
ctx.restoreGState()

/// Four-point sparkle built from quadratic curves (from Spruce's icon).
func sparkle(center c: CGPoint, radius r: CGFloat, pinch: CGFloat = 0.18) -> CGPath {
    let p = CGMutablePath()
    let pts = [CGPoint(x: c.x, y: c.y + r), CGPoint(x: c.x + r, y: c.y), CGPoint(x: c.x, y: c.y - r), CGPoint(x: c.x - r, y: c.y)]
    p.move(to: pts[0])
    for i in 0..<4 {
        let next = pts[(i + 1) % 4]
        let ctrl = CGPoint(x: c.x + (pts[i].x - c.x + next.x - c.x) * pinch, y: c.y + (pts[i].y - c.y + next.y - c.y) * pinch)
        p.addQuadCurve(to: next, control: ctrl)
    }
    p.closeSubpath()
    return p
}

for (c, r) in [(CGPoint(x: 790, y: 770), CGFloat(66)), (CGPoint(x: 712, y: 856), CGFloat(34))] {
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -6), blur: 22, color: shadow)
    ctx.addPath(sparkle(center: c, radius: r))
    ctx.setFillColor(white)
    ctx.fillPath()
    ctx.restoreGState()
}

// Top highlight for depth.
ctx.saveGState()
ctx.addPath(squircle)
ctx.clip()
let sheen = CGGradient(colorsSpace: space, colors: [color(1, 1, 1, 0.20), color(1, 1, 1, 0)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(sheen, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 600), options: [])
ctx.restoreGState()

// Uninstaller variant: a red badge with a white bin in the bottom-right corner.
if uninstallBadge {
    let badge = CGRect(x: 600, y: 60, width: 340, height: 340)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: 20, color: color(0, 0, 0, 0.4))
    ctx.addEllipse(in: badge)
    ctx.setFillColor(color(0.86, 0.20, 0.16))
    ctx.fillPath()
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addEllipse(in: badge)
    ctx.clip()
    let red = CGGradient(colorsSpace: space, colors: [color(1, 0.36, 0.30), color(0.80, 0.15, 0.12)] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(red, start: CGPoint(x: 0, y: badge.maxY), end: CGPoint(x: 0, y: badge.minY), options: [])
    ctx.restoreGState()
    ctx.setStrokeColor(white)
    ctx.setLineWidth(12)
    ctx.strokeEllipse(in: badge.insetBy(dx: 6, dy: 6))
    // Bin: lid, handle, body with three slots.
    let cx = badge.midX, cy = badge.midY
    ctx.setFillColor(white)
    ctx.fill(CGRect(x: cx - 92, y: cy + 52, width: 184, height: 26))
    ctx.fill(CGRect(x: cx - 34, y: cy + 74, width: 68, height: 22))
    let bin = CGMutablePath()
    bin.move(to: CGPoint(x: cx - 72, y: cy + 40))
    bin.addLine(to: CGPoint(x: cx + 72, y: cy + 40))
    bin.addLine(to: CGPoint(x: cx + 60, y: cy - 92))
    bin.addLine(to: CGPoint(x: cx - 60, y: cy - 92))
    bin.closeSubpath()
    ctx.addPath(bin)
    ctx.fillPath()
    ctx.setStrokeColor(color(0.86, 0.20, 0.16))
    ctx.setLineWidth(14)
    for dx: CGFloat in [-30, 0, 30] {
        ctx.move(to: CGPoint(x: cx + dx, y: cy + 16))
        ctx.addLine(to: CGPoint(x: cx + dx * 0.85, y: cy - 66))
    }
    ctx.strokePath()
}

let image = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: image)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("Wrote \(out)")
