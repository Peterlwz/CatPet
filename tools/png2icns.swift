import Foundation
import AppKit

// .icns format: https://en.wikipedia.org/wiki/Apple_Icon_Image_format
// Icon types for PNG data
let iconTypes: [(name: String, ostype: String, size: Int)] = [
    ("icon_16x16",     "icp4",  16),
    ("icon_16x16@2x",  "icp5",  32),
    ("icon_32x32",     "icp5",  32),
    ("icon_32x32@2x",  "icp6",  64),
    ("icon_128x128",   "ic07",  128),
    ("icon_128x128@2x","ic08",  256),
    ("icon_256x256",   "ic08",  256),
    ("icon_256x256@2x","ic09",  512),
    ("icon_512x512",   "ic09",  512),
    ("icon_512x512@2x","ic10",  1024),
]

let args = CommandLine.arguments
guard args.count == 3 else {
    print("Usage: png2icns <input.png> <output.icns>")
    exit(1)
}

let inputPath = args[1]
let outputPath = args[2]

guard let sourceImage = NSImage(contentsOfFile: inputPath) else {
    print("Error: cannot load \(inputPath)")
    exit(1)
}

var icnsData = Data()
// 'icns' magic
icnsData.append(contentsOf: [0x69, 0x63, 0x6e, 0x73]) // "icns"
// Placeholder for total size (4 bytes, big-endian) — will fill at end
let sizeOffset = 4
icnsData.append(contentsOf: [0, 0, 0, 0])

// Deduplicate by ostype — use largest size for each
var entries: [String: (ostype: String, data: Data)] = [:]
for spec in iconTypes {
    let ostype = spec.ostype
    if entries[ostype] != nil { continue } // larger size already stored
    guard let cgImage = sourceImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        print("Error: cannot get CGImage")
        exit(1)
    }
    let w = spec.size, h = spec.size
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: w, pixelsHigh: h,
        bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    )!
    rep.size = NSSize(width: w, height: h)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    sourceImage.draw(in: NSRect(x: 0, y: 0, width: w, height: h))
    NSGraphicsContext.restoreGraphicsState()
    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        print("Error: PNG encoding failed for \(spec.name)")
        exit(1)
    }
    entries[ostype] = (ostype, pngData)
}

// Write icon entries sorted by size (largest first is typical)
for (ostype, pngData) in entries.values.sorted(by: { $0.data.count > $1.data.count }) {
    let tag = ostype.utf8.map { UInt8($0) }
    precondition(tag.count == 4)
    icnsData.append(contentsOf: tag)
    let entryLen = UInt32(8 + pngData.count).bigEndian
    withUnsafeBytes(of: entryLen) { icnsData.append(contentsOf: $0) }
    icnsData.append(pngData)
}

// Write total file length
let totalLen = UInt32(icnsData.count).bigEndian
withUnsafeBytes(of: totalLen) { icnsData.replaceSubrange(sizeOffset..<sizeOffset+4, with: $0) }

try icnsData.write(to: URL(fileURLWithPath: outputPath))
print("Generated \(outputPath) (\(icnsData.count) bytes, \(entries.count) icon sizes)")
