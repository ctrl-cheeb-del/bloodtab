// Draws the app icon: icon <out.iconset>
import AppKit
let out = CommandLine.arguments[1]; try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
for (pt, sc) in [(16,1),(16,2),(32,1),(32,2),(128,1),(128,2),(256,1),(256,2),(512,1),(512,2)] {
  let s = CGFloat(pt * sc)
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(s), pixelsHigh: Int(s), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  let r = NSRect(x: s*0.1, y: s*0.1, width: s*0.8, height: s*0.8)
  NSGradient(starting: NSColor(red: 0.80, green: 0.07, blue: 0.13, alpha: 1), ending: NSColor(red: 0.36, green: 0.0, blue: 0.06, alpha: 1))!.draw(in: NSBezierPath(roundedRect: r, xRadius: s*0.18, yRadius: s*0.18), angle: -90)
  let c = NSImage.SymbolConfiguration(pointSize: s*0.42, weight: .medium).applying(.init(paletteColors: [.white]))
  let g = NSImage(systemSymbolName: "drop.fill", accessibilityDescription: nil)!.withSymbolConfiguration(c)!
  g.draw(in: NSRect(x: (s-g.size.width)/2, y: (s-g.size.height)/2, width: g.size.width, height: g.size.height))
  NSGraphicsContext.restoreGraphicsState()
  try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/icon_\(pt)x\(pt)\(sc == 2 ? "@2x" : "").png"))
}
