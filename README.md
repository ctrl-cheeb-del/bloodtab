# BloodTab

A fast Cmd+Tab for macOS, written only in [Blood](https://blood-lang.org). One icon per window, most recent first. Apps with no open window (Finder) stay out.

## Use

Hold Cmd, press Tab. While holding: Tab or arrows move, Shift+Tab or `` ` `` goes back, click picks, Esc cancels, Q quits, W closes, M minimises, H hides. Settings open from the drop in the menu bar, or by opening the app again: icons or titles, size, spacing, text, selection, background, corners, theme, screen, which windows are listed, apps to never show, hold key and delay.

It needs Accessibility. Without it macOS often makes the new app active and leaves the old window on top (28 of 60 real switches). It also gives window titles, W and M.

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

- After weeks without a restart, macOS's app serial number can pass 32 bits, and every newly opened app then starts frozen (`ps` shows `T`). `lsappinfo list` shows serials starting `0x1-`. Seen on 26.6 after 32 days. Not us: restart the Mac.

- The Accessibility switch belongs to one exact signature. After a build signed differently it still looks on but does nothing: `tccutil reset Accessibility dev.cheeb.bloodtab`, then turn it on again. Always install a build signed with the Developer ID.
- A test started from a terminal, SSH or T3 Code borrows that program's permission. Only the installed app opened with `open`, driven with real key presses, shows what a person gets.

## Tests

- `blood test model_tests.blood`: the rules.
- `tools/live.sh`, `tools/features.sh`: real key presses on a Mac, on Option+Tab, only while it is idle. The test drivers are Swift so they measure from outside.
- `tools/looks.sh`: draws every style with worst-case windows into `build/looks`. The screen must be unlocked or the pictures are blank.
- `build/settings <pid> 400`: 400 random clicks in Settings. Run the app with `--scratch -holdKey 1` so nothing is saved.
- `BloodTab --list`, `--bench`, `--picture`, `--trace` for looking inside. Add `--hold-option` to run next to another switcher, or `--scratch -style 1` to try a setting without saving it.
