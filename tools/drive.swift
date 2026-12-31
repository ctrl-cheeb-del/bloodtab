// Presses real keys and watches the screen from outside, the same way for any switcher.
//   drive idle | look <pid> <opt|cmd> <png> | race <pid> <opt|cmd> <rounds> | flick <opt|cmd> <rounds>
//   drive hop <opt|cmd> <rounds> [pause ms] | see <pid> <ms>
//   drive burst x <opt|cmd> <rounds> <apps> [gaps] | keys <pid> <opt|cmd> <codes> <release|esc|click:N/COUNT>
import AppKit
@_silgen_name("GetFrontProcess") func GetFrontProcess(_ p: UnsafeMutablePointer<ProcessSerialNumber>) -> OSStatus
@_silgen_name("GetProcessPID") func GetProcessPID(_ p: UnsafePointer<ProcessSerialNumber>, _ pid: UnsafeMutablePointer<pid_t>) -> OSStatus
func front() -> pid_t { var p = ProcessSerialNumber(); var pid: pid_t = 0; _ = GetFrontProcess(&p); _ = GetProcessPID(&p, &pid); return pid }
/// The owner of the window that is really on top. An app can be active with its window still underneath.
func top() -> pid_t {
  for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as! [[String: Any]] where w["kCGWindowLayer"] as! Int == 0 {
    let r = CGRect(dictionaryRepresentation: w["kCGWindowBounds"] as! CFDictionary)!
    if r.width >= 100 && r.height >= 50 && (w["kCGWindowAlpha"] as? Double ?? 1) > 0.05 { return w["kCGWindowOwnerPID"] as! pid_t }
  }
  return 0
}
var under = 0
func ms() -> Double { Double(DispatchTime.now().uptimeNanoseconds) / 1e6 }
func idle() -> Double { CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: CGEventType(rawValue: ~0)!) }
func panel(_ pid: pid_t) -> CGRect? {
  for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]] where w["kCGWindowOwnerPID"] as? pid_t == pid && (w["kCGWindowLayer"] as! Int) >= 3 && (w["kCGWindowLayer"] as! Int) != 25 {
    if (w["kCGWindowAlpha"] as? Double ?? 1) > 0.05 { return CGRect(dictionaryRepresentation: w["kCGWindowBounds"] as! CFDictionary) }
  }
  return nil
}
let a = CommandLine.arguments
let src = CGEventSource(stateID: .hidSystemState)
func key(_ k: CGKeyCode, _ down: Bool, _ f: CGEventFlags) { let e = CGEvent(keyboardEventSource: src, virtualKey: k, keyDown: down)!; e.flags = f; e.post(tap: .cghidEventTap) }
func wait(_ limit: Double, _ ok: () -> Bool) -> Double? { let t = ms(); while ms() - t < limit { if ok() { return ms() - t }; usleep(200) }; return nil }
func med(_ x: [Double]) -> String { let s = x.sorted(); return s.isEmpty ? "none" : String(format: "median %.1f  p95 %.1f  n=%d", s[s.count/2], s[min(s.count-1, s.count*95/100)], s.count) }
if a[1] == "idle" { print(idle()); exit(0) }
if a[1] == "number" {
  // Asks an app for everything in its windows, which is what makes it number them.
  func walk(_ e: AXUIElement) -> Int { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, "AXChildren" as CFString, &v); return ((v as? [AXUIElement]) ?? []).reduce(1) { var r: CFTypeRef?; AXUIElementCopyAttributeValue($1, "AXRole" as CFString, &r); return $0 + (r as? String == "AXButton" ? 1 : walk($1)) } }
  var n = 0
  _ = wait(4000) { var v: CFTypeRef?; AXUIElementCopyAttributeValue(AXUIElementCreateApplication(pid_t(a[2])!), "AXWindows" as CFString, &v); n = ((v as? [AXUIElement]) ?? []).reduce(0) { $0 + walk($1) }; return n > 1000 }
  print("numbered", n); exit(0)
}
if a[1] == "see" {
  // Whether this app's window ends up on the desktop in view, active, and stays there.
  let p = pid_t(a[2])!, ok = { front() == p && top() == p }
  let t = wait(Double(a[3])!, ok); usleep(500000)
  print(t != nil && ok() ? "ok after \(Int(t!)) ms" : "FAILED: front \(front()) top \(top()) want \(p)"); exit(0)
}
if ProcessInfo.processInfo.environment["CHAIN"] == nil && idle() < 45 { print("BUSY: someone is using this Mac"); exit(3) }
let m = a[["flick", "hop"].contains(a[1]) ? 2 : 3]
let mk: CGKeyCode = m == "cmd" ? 55 : 58, mf: CGEventFlags = m == "cmd" ? .maskCommand : .maskAlternate
func hold(_ d: Bool) { key(mk, d, d ? mf : []) }
func tab() { key(48, true, mf); usleep(8000); key(48, false, mf) }
if a[1] == "look" {
  let f0 = front(); hold(true); tab()
  let t = wait(900) { panel(pid_t(a[2])!) != nil }
  usleep(150000)
  let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); p.arguments = ["-x", a[4]]; try! p.run(); p.waitUntilExit()
  print("panel after", t ?? -1, "ms at", panel(pid_t(a[2])!) as Any)
  key(53, true, mf); key(53, false, mf); usleep(60000); hold(false); usleep(150000)
  print("front unchanged:", f0 == front(), "panel gone:", panel(pid_t(a[2])!) == nil)
}
if a[1] == "race" {
  var shows: [Double] = [], focuses: [Double] = [], miss = 0
  for _ in 0..<Int(a[4])! {
    let f0 = front(); hold(true); usleep(20000)
    let t = ms(); tab()
    let s = wait(700) { panel(pid_t(a[2])!) != nil }.map { _ in ms() - t }
    usleep(120000); hold(false)
    let f = wait(900) { front() != f0 }
    if let s { shows.append(s) }; if f != nil && wait(400, { top() == front() }) == nil { under += 1 }
    if let f { focuses.append(f) } else { miss += 1 }
    usleep(250000)
  }
  print("show ms:", med(shows)); print("release to switched ms:", med(focuses), " missed", miss, " left underneath", under)
}
if a[1] == "flick" {
  // Fast taps: every one must land on the other app.
  var ok = 0, times: [Double] = []; let n = Int(a[3])!
  for _ in 0..<n {
    let f0 = front(); hold(true); usleep(15000); let t = ms(); tab(); usleep(15000); hold(false)
    if wait(700, { front() != f0 }) != nil { ok += 1; times.append(ms() - t) }
    usleep(120000)
  }
  print("flicks landed \(ok)/\(n); press to switched ms:", med(times))
}

if a[1] == "hop" {
  // Back and forth between two apps on different desktops. The window has to come into view, not just the app become active.
  var ok = 0, times: [Double] = []; let n = Int(a[3])!, pause = a.count > 4 ? UInt32(a[4])! : 500
  for _ in 0..<n {
    let f0 = front(); hold(true); usleep(15000); let t = ms(); tab(); usleep(15000); hold(false)
    if wait(2000, { front() != f0 && top() == front() }) != nil { ok += 1; times.append(ms() - t) } else { print("stuck: front \(front()) top \(top()) was \(f0)") }
    usleep(pause * 1000)
  }
  print("hops that arrived \(ok)/\(n), including the desktop animation:", med(times))
}
if a[1] == "burst" {
  // drive burst x <opt|cmd> <rounds> <apps>: learns the order, then predicts where every burst of tabs must land.
  let gaps: [useconds_t] = a.count > 6 ? a[6].split(separator: ",").map { useconds_t($0)! } : [1000, 2500, 6000, 12000]
  let n = Int(a[5])!; var order: [pid_t] = []
  func go(_ k: Int, _ gap: useconds_t) { hold(true); usleep(4000); for _ in 0..<k { key(48, true, mf); usleep(gap); key(48, false, mf); usleep(gap) }; hold(false) }
  for _ in 0..<n { go(n - 1, 4000); usleep(260000); order.insert(front(), at: 0) }
  print("distinct apps", Set(order).count, "of", n)
  var ok = 0; let rounds = Int(a[4])!
  for r in 0..<rounds {
    let k = Int.random(in: 1...(n + 3)); let want = order[k % n]
    go(k, gaps[r % gaps.count]); 
    let active = wait(400) { front() == want } != nil
    let seen = active && wait(400) { top() == want } != nil
    if active && !seen { under += 1 }
    let hit = active && seen
    usleep(r % 3 == 0 ? 20000 : 90000)
    print("R \(r) gap \(gaps[r % gaps.count]) sent \(k) \(hit ? "ok" : "MISS want \(want) got \(front()) order \(order)")")
    if hit { ok += 1 } else { usleep(300000) }
    let now = front(); order.removeAll { $0 == now }; order.insert(now, at: 0)
  }
  print("active but left underneath: \(under)")
  print("bursts landed \(ok)/\(rounds)")
}
if a[1] == "keys" {
  // drive keys <pid> <opt|cmd> <code,code,...> <end: release|esc|click:N/COUNT>: presses each while holding, then prints who is in front.
  hold(true); usleep(20000); tab(); usleep(200000)
  for c in a[4].split(separator: ",") where c != "-" { let k = CGKeyCode(c)!; key(k, true, mf); usleep(8000); key(k, false, mf); usleep(180000) }
  if a[5].hasPrefix("click") {
    let p = a[5].dropFirst(6).split(separator: "/").map { Double($0)! }, r = panel(pid_t(a[2])!)!, was = CGEvent(source: nil)!.location
    let at = CGPoint(x: r.minX + 22 + (p[0] + 0.5) * (r.width - 44) / p[1], y: r.midY - 10)
    for t in [CGEventType.leftMouseDown, .leftMouseUp] { let e = CGEvent(mouseEventSource: src, mouseType: t, mouseCursorPosition: at, mouseButton: .left)!; e.flags = mf; e.post(tap: .cghidEventTap); usleep(30000) }
    usleep(150000); print("panel closed by click:", panel(pid_t(a[2])!) == nil)
    CGWarpMouseCursorPosition(was)
  }
  if a[5] == "esc" { key(53, true, mf); key(53, false, mf); usleep(50000) }
  let b = front(), t0 = ms(); hold(false); let took = wait(1200) { front() != b }.map { _ in ms() - t0 }; usleep(200000)
  print("switched after", took ?? -1, "ms  front:", NSWorkspace.shared.frontmostApplication.map { _ in NSRunningApplication(processIdentifier: front())?.localizedName ?? "?" } ?? "?")
}
