// A throwaway app for tests: crowd <windows> <plain|min|hidden|full|old|frozen> <seconds>
import AppKit
let n = Int(CommandLine.arguments[1])!, mode = CommandLine.arguments[2], secs = Double(CommandLine.arguments[3])!
let app = NSApplication.shared; app.setActivationPolicy(.regular)
var keep: [NSWindow] = []
for i in 0..<n {
  let w = NSWindow(contentRect: NSRect(x: 60 + i * 12, y: 80 + i * 8, width: 320, height: 200), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
  w.title = i == 0 ? String(repeating: "Very long window title ", count: 12) : "Window \(i) 日本語 🩸"
  w.isReleasedWhenClosed = false; w.orderBack(nil); keep.append(w)
}
DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
  if mode == "min" { keep[0].miniaturize(nil) }
  if mode == "closedhidden" { keep[0].close(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { app.hide(nil) } }
  if mode == "hidden" { app.hide(nil) }
  if mode == "old" {
    // Like a browser that has been open for days: thousands of numbered elements, then a new window with a high number.
    let first = keep[0]; app.activate(ignoringOtherApps: true); first.makeKeyAndOrderFront(nil)
    for _ in 0..<2500 { first.contentView!.addSubview(NSButton(title: "b", target: nil, action: nil)) }
    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
      first.close()
      let w = NSWindow(contentRect: NSRect(x: 60, y: 80, width: 320, height: 200), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
      w.isReleasedWhenClosed = false; w.collectionBehavior = .fullScreenPrimary; keep = [w]; w.makeKeyAndOrderFront(nil)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { w.toggleFullScreen(nil) }
    }
  }
  if mode == "full" {
    app.activate(ignoringOtherApps: true); keep[0].collectionBehavior = .fullScreenPrimary; keep[0].makeKeyAndOrderFront(nil)
    // A person has the window open for a moment before the video goes full screen.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { keep[0].toggleFullScreen(nil) }
  }
  if mode == "frozen" { Thread.sleep(forTimeInterval: secs) ; exit(0) }
}
DispatchQueue.main.asyncAfter(deadline: .now() + secs) { exit(0) }
app.run()
