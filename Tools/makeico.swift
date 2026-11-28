// Gera o tubo.ico do app Windows com a mesma arte do ícone macOS (entradas PNG).
// Uso: swift Tools/makeico.swift windows/Tubo/Assets/tubo.ico
import AppKit

let output = CommandLine.arguments[1]

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    rep.size = NSSize(width: px, height: px)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    let s = CGFloat(px)
    // No Windows o ícone ocupa o quadro todo (sem a margem do macOS).
    let inset = s * 0.02
    let square = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let shape = NSBezierPath(roundedRect: square, xRadius: square.width * 0.2, yRadius: square.width * 0.2)
    NSGradient(
        starting: NSColor(calibratedRed: 0.17, green: 0.17, blue: 0.19, alpha: 1),
        ending: NSColor(calibratedRed: 0.06, green: 0.06, blue: 0.07, alpha: 1)
    )!.draw(in: shape, angle: -90)

    let cx = s / 2, cy = s / 2, r = s * 0.24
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

let sizes = [16, 24, 32, 48, 64, 128, 256]
let images = sizes.map { ($0, render($0)) }

var ico = Data()
func u16(_ v: Int) { ico.append(UInt8(v & 0xFF)); ico.append(UInt8((v >> 8) & 0xFF)) }
func u32(_ v: Int) { u16(v & 0xFFFF); u16((v >> 16) & 0xFFFF) }

u16(0); u16(1); u16(images.count)                 // cabeçalho ICONDIR
var offset = 6 + 16 * images.count
for (px, png) in images {                          // ICONDIRENTRY
    ico.append(UInt8(px == 256 ? 0 : px))
    ico.append(UInt8(px == 256 ? 0 : px))
    ico.append(0); ico.append(0)
    u16(1); u16(32)
    u32(png.count); u32(offset)
    offset += png.count
}
for (_, png) in images { ico.append(png) }

try! ico.write(to: URL(fileURLWithPath: output))
print("gerado \(output) (\(ico.count) bytes)")
