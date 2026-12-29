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
func choose(_ now: String, _ then: String) {
  guard let p = kids(w).first(where: { ["AXPopUpButton", "AXMenuButton"].contains(str($0, "AXRole")) && (str($0, "AXValue") == now || str($0, "AXTitle") == now) }) else { print("missing", now); return }
  press(p)
  let items = kids(p).flatMap(kids)
  if let i = items.first(where: { str($0, "AXTitle") == then }) { press(i) } else { print("no item", then, items.map { str($0, "AXTitle") }) }
}
choose("App Icons", "Titles"); choose("Medium", "Large"); choose("Window Title", "App Name and Title"); choose("Same as macOS", "Dark"); choose("Each Window", "Each App"); choose("Choose Apps", "Finder")
if let c = kids(w).first(where: { str($0, "AXTitle") == "Minimized Windows" }) { press(c) }
if let b = get(w, "AXCloseButton") { press(b as! AXUIElement) }
print("closed:", window() == nil)
