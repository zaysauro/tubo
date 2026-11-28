// Gera o AppIcon.icns: quadrado escuro arredondado com o triângulo de play em vermelho.
// Uso: swift Tools/makeicon.swift caminho/para/AppIcon.icns
import AppKit

let output = CommandLine.arguments[1]
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("TuboIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    rep.size = NSSize(width: px, height: px)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    let s = CGFloat(px)
    let inset = s * 0.09
    let square = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let shape = NSBezierPath(roundedRect: square, xRadius: square.width * 0.2237, yRadius: square.width * 0.2237)
    NSGradient(
        starting: NSColor(calibratedRed: 0.17, green: 0.17, blue: 0.19, alpha: 1),
        ending: NSColor(calibratedRed: 0.06, green: 0.06, blue: 0.07, alpha: 1)
    )!.draw(in: shape, angle: -90)

    let cx = s / 2, cy = s / 2, r = s * 0.21
    let tri = NSBezierPath()
    tri.move(to: NSPoint(x: cx - r * 0.75, y: cy + r))
    tri.line(to: NSPoint(x: cx + r * 1.05, y: cy))
    tri.line(to: NSPoint(x: cx - r * 0.75, y: cy - r))
    tri.close()
    NSColor(calibratedRed: 1.0, green: 0.0, blue: 0.0, alpha: 1).setFill()
    tri.fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let sizes: [(String, Int)] = [
    ("16x16", 16), ("16x16@2x", 32), ("32x32", 32), ("32x32@2x", 64),
    ("128x128", 128), ("128x128@2x", 256), ("256x256", 256), ("256x256@2x", 512),
    ("512x512", 512), ("512x512@2x", 1024),
]
for (name, px) in sizes {
    try! render(px).write(to: iconset.appendingPathComponent("icon_\(name).png"))
}

let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", "-o", output, iconset.path]
try! p.run()
p.waitUntilExit()
exit(p.terminationStatus)
