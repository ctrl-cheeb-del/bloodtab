// A throwaway app for tests: crowd <windows> <plain|min|hidden|frozen> <seconds>
import AppKit
let n = Int(CommandLine.arguments[1])!, mode = CommandLine.arguments[2], secs = Double(CommandLine.arguments[3])!
let app = NSApplication.shared; app.setActivationPolicy(.regular)
var keep: [NSWindow] = []
for i in 0..<n {
  let w = NSWindow(contentRect: NSRect(x: 60 + i * 12, y: 80 + i * 8, width: 320, height: 200), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
  w.title = i == 0 ? String(repeating: "Very long window title ", count: 12) : "Window \(i) 日本語 🩸"
  w.isReleasedWhenClosed = false; w.orderBack(nil); keep.append(w)
}
DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
  if mode == "min" { keep[0].miniaturize(nil) }
  if mode == "closedhidden" { keep[0].close(); DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { app.hide(nil) } }
  if mode == "hidden" { app.hide(nil) }
  if mode == "frozen" { Thread.sleep(forTimeInterval: secs) ; exit(0) }
}
DispatchQueue.main.asyncAfter(deadline: .now() + secs) { exit(0) }
app.run()
