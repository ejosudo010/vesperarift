import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assetRoot = root.appendingPathComponent("VesperaRift/Assets.xcassets")
let logoSet = assetRoot.appendingPathComponent("VesperaRiftLogo.imageset")
let iconSet = assetRoot.appendingPathComponent("AppIcon.appiconset")

try FileManager.default.createDirectory(at: logoSet, withIntermediateDirectories: true)
try FileManager.default.createDirectory(at: iconSet, withIntermediateDirectories: true)

let logo = drawVesperaLogo(size: CGSize(width: 1024, height: 1024), rounded: false)
savePNG(logo, to: logoSet.appendingPathComponent("vespera-rift-logo.png"))
savePNG(logo, to: iconSet.appendingPathComponent("icon-1024.png"))

let contents = """
{
  "images" : [
    {
      "filename" : "vespera-rift-logo.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "vespera-rift-logo.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "vespera-rift-logo.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""
try contents.write(to: logoSet.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)

func drawVesperaLogo(size: CGSize, rounded: Bool) -> NSImage {
    let image = NSImage(size: size)
    image.lockFocus()
    NSGraphicsContext.current?.imageInterpolation = .high

    let rect = CGRect(origin: .zero, size: size)
    NSGradient(colors: [
        NSColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 1),
        NSColor(red: 0.03, green: 0.10, blue: 0.14, alpha: 1),
        NSColor(red: 0.01, green: 0.01, blue: 0.03, alpha: 1)
    ])?.draw(in: NSBezierPath(rect: rect), angle: -35)

    for index in 0..<120 {
        let x = CGFloat((index * 73) % Int(size.width))
        let y = CGFloat((index * 191) % Int(size.height))
        let radius = CGFloat(index % 5 == 0 ? 3 : 1)
        NSColor.white.withAlphaComponent(index % 7 == 0 ? 0.45 : 0.2).setFill()
        NSBezierPath(ovalIn: CGRect(x: x, y: y, width: radius, height: radius)).fill()
    }

    let center = CGPoint(x: size.width / 2, y: size.height / 2)
    let planetRect = CGRect(x: 174, y: 166, width: 676, height: 676)
    NSGradient(colors: [
        NSColor(red: 0.03, green: 0.09, blue: 0.12, alpha: 1),
        NSColor(red: 0.08, green: 0.28, blue: 0.30, alpha: 1),
        NSColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1)
    ])?.draw(in: NSBezierPath(ovalIn: planetRect), angle: 28)

    NSColor(red: 0.62, green: 0.90, blue: 0.20, alpha: 0.9).setStroke()
    let ring = NSBezierPath(ovalIn: planetRect.insetBy(dx: -22, dy: 36))
    ring.lineWidth = 9
    ring.stroke()

    let rift = NSBezierPath()
    rift.move(to: CGPoint(x: center.x - 108, y: center.y + 310))
    rift.curve(
        to: CGPoint(x: center.x - 34, y: center.y + 72),
        controlPoint1: CGPoint(x: center.x - 148, y: center.y + 226),
        controlPoint2: CGPoint(x: center.x + 32, y: center.y + 174)
    )
    rift.curve(
        to: CGPoint(x: center.x - 80, y: center.y - 44),
        controlPoint1: CGPoint(x: center.x - 92, y: center.y + 26),
        controlPoint2: CGPoint(x: center.x - 162, y: center.y + 14)
    )
    rift.curve(
        to: CGPoint(x: center.x + 80, y: center.y - 310),
        controlPoint1: CGPoint(x: center.x + 44, y: center.y - 84),
        controlPoint2: CGPoint(x: center.x + 18, y: center.y - 222)
    )

    NSColor(red: 0.64, green: 1.0, blue: 0.18, alpha: 0.28).setStroke()
    rift.lineWidth = 58
    rift.stroke()
    NSColor(red: 0.20, green: 0.92, blue: 0.92, alpha: 0.9).setStroke()
    rift.lineWidth = 26
    rift.stroke()
    NSColor.white.withAlphaComponent(0.92).setStroke()
    rift.lineWidth = 8
    rift.stroke()

    let base = NSBezierPath(roundedRect: CGRect(x: center.x - 118, y: 186, width: 236, height: 64), xRadius: 16, yRadius: 16)
    NSColor(red: 0.03, green: 0.04, blue: 0.09, alpha: 0.9).setFill()
    base.fill()
    NSColor(red: 0.20, green: 0.92, blue: 0.92, alpha: 0.55).setStroke()
    base.lineWidth = 4
    base.stroke()

    image.unlockFocus()
    return image
}

func savePNG(_ image: NSImage, to url: URL) {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let data = bitmap.representation(using: .png, properties: [:]) else {
        return
    }
    try? data.write(to: url)
}
