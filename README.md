# BloodTab

A fast Cmd+Tab for macOS, written only in [Blood](https://blood-lang.org). One icon per window, most recent first. Apps with no open window (Finder) stay out.

## Use

Hold Cmd, press Tab. While holding: Tab or arrows move, Shift+Tab or `` ` `` goes back, click picks, Esc cancels, Q quits, W closes, M minimises, H hides. Settings are under the drop in the menu bar. If you hide it, open the app again to bring it back.

It needs no permissions to switch. Accessibility is optional and adds window titles, W and M.

## Build

On an Apple Silicon Mac with Blood 0.0.26: `./package.sh`, then copy `build/BloodTab.app` to `/Applications`. Run it in a normal Terminal so it can use your signing key; over SSH it falls back to ad-hoc signing, and macOS then forgets the Accessibility permission on each update.

`./dev <mac> '<command>'` copies the source to a Mac over SSH and runs a command there.

## How it stays fast

- One WindowServer query returns every window on every space (`windows.blood`), asked again on each press, so nothing is cached and nothing goes stale. A frozen app cannot slow it down because apps are never asked.
- The shortcut is a system hotkey, not a keystroke tap, so normal typing never passes through it.
- Icons are drawn to pixels at launch. Showing the panel only moves layers that already exist.

## Things macOS does that cost us time to find

- A closed window stays in memory looking almost like a minimised one. Only the minimised and app-hidden flags tell them apart (`classify` in `model.blood`).
- Hotkeys arrive in batches, once per screen refresh, but the Cmd key state is live. In a fast burst Cmd looks released before the last Tabs arrive. The hardware press counter settles it (`press_pending` in `app.blood`).
- `kCFRunLoopCommonModes` is compared by address. An equal string silently adds nothing.
- Turning off Apple's Cmd+Tab outlives the process. A small second process (`--guard`) waits for the app to end, however it ends, and turns it back on.

## Tests

- `blood test model_tests.blood`: the rules.
- `tools/live.sh`, `tools/features.sh`: real key presses on a Mac, on Option+Tab, only while it is idle. The test drivers are Swift so they measure from outside.
- `BloodTab --list`, `--bench`, `--picture`, `--trace` for looking inside. Add `--hold-option` to run next to another switcher.
