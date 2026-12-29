# BloodTab

A small, fast Command-Tab for macOS, written in [Blood](https://blood-lang.org).

![BloodTab's settings, with a live preview](docs/settings.png)

- One icon per window, most recent first
- Finder stays out of the way unless it has a window open
- Icons or a list of titles, in the size, colors and shape you like
- Hide the apps you never want to see

## Install

You need an Apple Silicon Mac, Apple's command line tools and Blood 0.0.26.

```sh
SIGN_ID=- ./package.sh
cp -R build/BloodTab.app /Applications/
open /Applications/BloodTab.app
```

BloodTab walks you through the one permission it needs, Accessibility. If you have a Developer ID certificate, run `./package.sh` on its own, and macOS will remember that permission when you rebuild.

Only tested on macOS 26.6. It uses private macOS functions, so an update can break it.

## Keybinds

Hold Command and press Tab. While holding:

| Key | |
|---|---|
| Tab, arrows | Move |
| Shift-Tab | Back |
| Esc | Cancel |
| W, M | Close or minimize the window |
| Q, H | Quit or hide the app |

## License

[MIT](LICENSE)
