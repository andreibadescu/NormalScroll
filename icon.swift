// Generates AppIcon.icns: swift icon.swift
import AppKit

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px) / 1024
    let plate = NSRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let shape = NSBezierPath(roundedRect: plate, xRadius: 185 * s, yRadius: 185 * s)
    NSGradient(starting: NSColor(red: 0.20, green: 0.55, blue: 1.00, alpha: 1),
               ending: NSColor(red: 0.35, green: 0.20, blue: 0.85, alpha: 1))!.draw(in: shape, angle: -90)
    let config = NSImage.SymbolConfiguration(pointSize: 460 * s, weight: .regular)
        .applying(.init(paletteColors: [.white]))
    let mouse = NSImage(systemSymbolName: "computermouse.fill", accessibilityDescription: nil)!.withSymbolConfiguration(config)!
    let arrows = NSImage(systemSymbolName: "arrow.up.arrow.down", accessibilityDescription: nil)!
        .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 230 * s, weight: .bold).applying(.init(paletteColors: [.white])))!
    let gap = 40 * s, total = mouse.size.width + gap + arrows.size.width
    let x = plate.midX - total / 2
    mouse.draw(in: NSRect(x: x, y: plate.midY - mouse.size.height / 2, width: mouse.size.width, height: mouse.size.height))
    arrows.draw(in: NSRect(x: x + mouse.size.width + gap, y: plate.midY - arrows.size.height / 2,
                           width: arrows.size.width, height: arrows.size.height))
    NSGraphicsContext.current = nil
    return rep.representation(using: .png, properties: [:])!
}

let set = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("AppIcon.iconset")
try? FileManager.default.removeItem(at: set)
try! FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try! render(size).write(to: set.appendingPathComponent("icon_\(size)x\(size).png"))
    try! render(size * 2).write(to: set.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", set.path, "-o", "AppIcon.icns"]
try! p.run()
p.waitUntilExit()
