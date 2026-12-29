// Opens the menu bar menu of <pid>, prints it, and presses the item named in argv[2] if given.
import AppKit
func get(_ e: AXUIElement, _ k: String) -> CFTypeRef? { var v: CFTypeRef?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
let app = AXUIElementCreateApplication(pid_t(CommandLine.arguments[1])!)
guard let bar = get(app, "AXExtrasMenuBar"), let item = (get(bar as! AXUIElement, "AXChildren") as? [AXUIElement])?.first else { print("no menu bar icon"); exit(1) }
DispatchQueue.global().async { AXUIElementPerformAction(item, "AXPress" as CFString) }
usleep(500000)
let menu = (get(item, "AXChildren") as! [AXUIElement])[0]
let want = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : ""
var hit: AXUIElement?
for i in get(menu, "AXChildren") as! [AXUIElement] {
  let t = get(i, "AXTitle") as? String ?? "", m = get(i, "AXMenuItemMarkChar") as? String ?? " "
  if want.isEmpty || t == want { print("[\(m)] \(t.isEmpty ? "----" : t)") }
  if t == want { hit = i }
}
if let hit { AXUIElementPerformAction(hit, "AXPress" as CFString) } else { AXUIElementPerformAction(menu, "AXCancel" as CFString) }
usleep(300000)
