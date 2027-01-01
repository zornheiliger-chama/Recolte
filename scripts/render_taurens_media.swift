import AppKit
import Foundation

// Convert approved PNG/SVG artwork to power-of-two, straight-alpha TGA for WoW.
// Resampling and format conversion only; source art remains unchanged.
let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 4 else { fatalError("Usage: render_taurens_media.swift source-image output.tga width height") }
let input = URL(fileURLWithPath: arguments[0])
let output = URL(fileURLWithPath: arguments[1])
guard let image = NSImage(contentsOf: input) else { fatalError("Cannot render SVG: \(input.path)") }
guard let width = Int(arguments[2]), let height = Int(arguments[3]), width > 0, height > 0 else { fatalError("Invalid dimensions") }
var proposed = CGRect(x: 0, y: 0, width: width, height: height)
guard let cg = image.cgImage(forProposedRect: &proposed, context: nil, hints: nil) else { fatalError("No raster image") }
var rgba = [UInt8](repeating: 0, count: width * height * 4)
let info = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
let result: CGImage? = rgba.withUnsafeMutableBytes { bytes in
    guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) else { return nil }
    context.interpolationQuality = .high
    context.setShouldAntialias(true)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    return context.makeImage()
}
guard let rendered = result else { fatalError("Cannot draw SVG") }
var tga = [UInt8](repeating: 0, count: 18)
tga[2] = 2 // Uncompressed true color.
tga[12] = UInt8(width & 255); tga[13] = UInt8((width >> 8) & 255)
tga[14] = UInt8(height & 255); tga[15] = UInt8((height >> 8) & 255)
tga[16] = 32; tga[17] = 0x28 // Top-left origin, eight alpha bits.
for row in 0..<height {
    for column in 0..<width {
        let index = (row * width + column) * 4
        let alpha = Int(rgba[index + 3])
        func straight(_ component: UInt8) -> UInt8 {
            return alpha == 0 ? 0 : UInt8(min(255, (Int(component) * 255 + alpha / 2) / alpha))
        }
        tga.append(straight(rgba[index + 2])); tga.append(straight(rgba[index + 1]))
        tga.append(straight(rgba[index])); tga.append(UInt8(alpha))
    }
}
try Data(tga).write(to: output)
if let png = NSBitmapImageRep(cgImage: rendered).representation(using: .png, properties: [:]) {
    try png.write(to: URL(fileURLWithPath: "/tmp/recolte-" + output.deletingPathExtension().lastPathComponent + ".png"))
}
print(output.lastPathComponent, width, height, "RGBA")
