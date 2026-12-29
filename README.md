# BloodTab

A small, fast Command-Tab for macOS, written in [Blood](https://blood-lang.org).

![The Settings window, with a live preview of the switcher](docs/settings.png)

Apple's switcher always shows Finder, even with no window open, and shows one icon per app however many windows it has. BloodTab shows one icon per window, most recent first, and leaves out apps with nothing open.

## What it does

- App icons, or a list of window titles
- Size, spacing, text, selection, background, corners and theme, with a live preview
- Choose what is listed: minimized windows, hidden apps, other desktops, apps with no windows, one icon per app, apps to never show
- Hold Command, Option or Control, and choose how soon the icons appear

| While holding the key | |
|---|---|
| Tab, arrows | Move |
| Shift-Tab, `` ` `` | Back |
| Click, Space, Return | Switch |
| Esc | Cancel |
| W, M | Close or minimize the window |
| Q, H | Quit or hide the app |

There are no window thumbnails. If you want those, use another switcher, which does far more than this.

## Install

There is no download yet, so build it. You need an Apple Silicon Mac, Apple's command line tools and Blood 0.0.26.

```sh
./package.sh              # or: SIGN_ID=- ./package.sh   if you have no Developer ID certificate
cp -R build/BloodTab.app /Applications/
open /Applications/BloodTab.app
```

BloodTab asks for Accessibility on first launch and walks you through it. With ad hoc signing, macOS forgets that permission every time you rebuild.

Tested on macOS 26.6 only. It relies on private macOS functions, so a macOS update can break it. If one is missing, BloodTab says so and leaves your normal Command-Tab alone.

## Privacy and security

- **It cannot see your typing.** The shortcut is a registered hotkey, not a keyboard tap. While you hold the key, it checks whether that key and Tab or the arrows are down, and how many keys were pressed, never which.
- **Accessibility** is used to bring a window to the front, read window titles, and close or minimize a window when you ask. Titles stay in memory.
- **It never connects to the internet** and has no updater, analytics or crash reporting.
- It runs one other program: Apple's `tccutil`, to clear its own Accessibility entry when that entry has stopped working.
- `package.sh` signs with the hardened runtime, which keeps other programs from loading code into BloodTab and borrowing its permission.

Found a security problem? Please report it privately through GitHub's Security tab.

## How fast

Measured on an M5 Max with macOS 26.6, using real key presses, against the Another switcher 7.21.1 I was using. That is an old version, so do not read this as a comparison with today's Another switcher.

| Median | BloodTab | Another switcher 7.21.1 |
|---|---|---|
| Tab pressed to icons on screen | 60 ms | 123 ms |
| Key released to app switched | 3 ms | 7 ms |
| Memory | 17 MB | 183 MB |

Most of the first row is a choice: BloodTab waits 50 ms before showing icons and Another switcher waits 100, so that a quick tap switches without a flash. Memory for Another switcher was after a day of use, BloodTab's after seconds.

How:

- One WindowServer query returns every window on every desktop, asked fresh on each press. Other apps are never asked for the list, so a frozen one cannot slow it down.
- Icons are drawn to pixels at launch. Showing the panel only moves layers that already exist.
- Accessibility calls run on their own queue.

## The code

| File | |
|---|---|
| `model.blood` | The rules: which windows count, their order, the layout. No system calls, and the only part with unit tests |
| `app.blood` | One switch from key press to release, and the state between switches |
| `windows.blood`, `ax.blood` | Reading and raising windows |
| `panel.blood` | Drawing the switcher |
| `settings.blood`, `welcome.blood`, `menu.blood`, `prefs.blood` | Settings, first launch, menu bar |
| `guard.blood` | Turns Apple's Command-Tab back on if BloodTab dies |
| `sys.blood` | Every macOS function used |
| `diagnose.blood`, `tools/` | Ways to test it from outside |

### Things macOS does that took a while to find

- **The wrong window can stay on top.** macOS sometimes makes the new app active and leaves the old window in front. After each switch BloodTab looks, and raises the window again if needed.
- **An Accessibility switch can be on and do nothing.** It belongs to one exact signature, so a build signed differently is ignored while the switch still looks on.
- **Closed windows look almost like minimized ones.** They stay in memory, and only two flags tell them apart. See `classify`.
- **Hotkeys arrive in batches**, once per screen refresh, while the Command key's state is live. In a fast burst Command looks released before the last Tabs arrive. See `press_pending`.
- **Turning off Apple's Command-Tab outlives the app that did it.** Hence the guard.
- **`kCFRunLoopCommonModes` is compared by address.** An equal string is silently ignored.

## Testing

```sh
blood test model_tests.blood   # the rules, some with random input
tools/build.sh                 # builds the tools below
tools/looks.sh                 # draws every style with awkward windows into build/looks
tools/live.sh                  # real key presses, only while nobody is using the Mac
tools/features.sh              # quit, close, minimize and click, on throwaway apps
```

`live.sh` and `features.sh` take over the keyboard for about a minute. Anything started from a terminal borrows the terminal's permissions, so the last word is always the installed app and your own hands.

To look inside, run `build/bloodtab --hold-option` with `--list`, `--bench` or `--trace`. It uses Option-Tab, saves nothing, and can run beside another switcher.

`./dev <mac> '<command>'` copies the source to a Mac over SSH and runs a command there.

## Thanks

To another switcher, whose notes on how macOS handles windows saved days of guessing, and to the [Hammerspoon](https://github.com/Hammerspoon/hammerspoon/issues/370) and [yabai](https://github.com/koekeishiya/yabai) communities, who worked out how to focus a window. No code was copied from Another switcher.

## License

[MIT](LICENSE)
