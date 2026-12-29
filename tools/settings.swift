// Presses real controls in the Settings window of <pid>.
import AppKit
func get(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
func kids(_ e: AXUIElement) -> [AXUIElement] { get(e, "AXChildren") as? [AXUIElement] ?? [] }
func str(_ e: AXUIElement, _ k: String) -> String { get(e, k) as? String ?? "" }
func press(_ e: AXUIElement) { DispatchQueue.global().async { AXUIElementPerformAction(e, "AXPress" as CFString) }; usleep(450000) }
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!)
func window() -> AXUIElement? { (get(app, "AXWindows") as? [AXUIElement])?.first { str($0, "AXTitle") == "BloodTab Settings" } }
let t0 = Date(); while window() == nil && Date().timeIntervalSince(t0) < 3 { usleep(50000) }
print(String(format: "found after %.2fs, windows: %d", Date().timeIntervalSince(t0), (get(app, "AXWindows") as? [AXUIElement])?.count ?? -1))
guard let w = window() else { print("no settings window"); exit(1) }
func all(_ e: AXUIElement, _ d: Int = 0) -> [AXUIElement] { d > 5 ? [] : kids(e).flatMap { [$0] + all($0, d + 1) } }
func tap(_ e: AXUIElement) { AXUIElementPerformAction(e, "AXPress" as CFString) }
func named(_ t: String) -> AXUIElement? { all(window()!).first { ["AXRadioButton", "AXCheckBox", "AXButton"].contains(str($0, "AXRole")) && [str($0, "AXTitle"), str($0, "AXDescription")].contains(t) } }
let rounds = CommandLine.arguments.count > 2 ? Int(CommandLine.arguments[2])! : 0
// Never touch what reaches outside the app: login, the hold key, system permissions, the window's own buttons.
let off = ["Start at Login", "Command", "Option", "Control", "Allow in System Settings…", ""]
if rounds == 0 {
  for t in ["Titles", "Tight", "Large", "Outline", "Solid", "Square", "Dark"] { if let e = named(t) { tap(e); usleep(60000) } else { print("missing", t) } }
  if let s = all(w).first(where: { str($0, "AXRole") == "AXSlider" }) { for _ in 0..<5 { AXUIElementPerformAction(s, "AXIncrement" as CFString); usleep(30000) } } else { print("missing slider") }
  for t in ["Windows", "Each App", "Minimized Windows", "General", "200 ms", "Reset to Defaults", "Look"] { if let e = named(t) { tap(e); usleep(120000) } else { print("missing", t) } }
} else {
  var n = 0, seen = Set<String>()
  while n < rounds, let w = window() {
    let c = all(w).filter { e in let r = str(e, "AXRole"); return r == "AXSlider" || (["AXRadioButton", "AXCheckBox"].contains(r) || (r == "AXButton" && str(e, "AXTitle") == "Reset to Defaults")) && !off.contains(str(e, "AXTitle").isEmpty ? str(e, "AXDescription") : str(e, "AXTitle")) }
    for _ in 0..<4 { if let e = c.randomElement() { let t = str(e, "AXTitle") + str(e, "AXDescription"); seen.insert(t); AXUIElementPerformAction(e, (str(e, "AXRole") == "AXSlider" ? (Bool.random() ? "AXIncrement" : "AXDecrement") : "AXPress") as CFString); n += 1 } }
  }
  print("random presses \(n), different controls \(seen.count), window still there: \(window() != nil)")
}
