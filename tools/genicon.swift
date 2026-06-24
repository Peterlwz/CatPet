import Foundation
import AppKit

// Icon sizes required for icns
let sizes: [(name: String, size: Int)] = [
    ("icon_16x16", 16),
    ("icon_16x16@2x", 32),
    ("icon_32x32", 32),
    ("icon_32x32@2x", 64),
    ("icon_128x128", 128),
    ("icon_128x128@2x", 256),
    ("icon_256x256", 256),
    ("icon_256x256@2x", 512),
    ("icon_512x512", 512),
    ("icon_512x512@2x", 1024),
]

let args = CommandLine.arguments
guard args.count == 3 else {
    print("Usage: genicon <input.png> <output_iconset_dir>")
    exit(1)
}

let inputPath = args[1]
let outputDir = args[2]

guard let image = NSImage(contentsOfFile: inputPath),
      let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
else {
    print("Error: cannot load \(inputPath)")
    exit(1)
}

let fm = FileManager.default
try? fm.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

for spec in sizes {
    let size = NSSize(width: spec.size, height: spec.size)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: spec.size,
        pixelsHigh: spec.size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(origin: .zero, size: size))
    NSGraphicsContext.restoreGraphicsState()
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        print("Error: PNG encoding failed for \(spec.name)")
        exit(1)
    }
    let path = "\(outputDir)/\(spec.name).png"
    try? pngData.write(to: URL(fileURLWithPath: path))
}

print("Generated \(sizes.count) icon sizes in \(outputDir)")
