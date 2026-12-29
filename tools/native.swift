// Is Apple's own Cmd+Tab on? `native on` and `native off` change it.
import Foundation
typealias F = @convention(c) (Int32) -> Bool
let h = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", 1)
if CommandLine.arguments.count > 1 { typealias S = @convention(c) (Int32, Bool) -> Int32; for k in [1, 2] as [Int32] { _ = unsafeBitCast(dlsym(h, "SLSSetSymbolicHotKeyEnabled"), to: S.self)(k, CommandLine.arguments[1] == "on") } }
print("apple cmd+tab on:", unsafeBitCast(dlsym(h, "SLSIsSymbolicHotKeyEnabled"), to: F.self)(1))
