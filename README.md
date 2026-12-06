<div align="center">

**English** · [Español](README.md)

# FloatBar

**Your Mac's menu bar, attached to the window you're actually using.**

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20AppKit-informational)
![Status: beta](https://img.shields.io/badge/status-beta-yellow)
![MIT License](https://img.shields.io/badge/license-MIT-green)

<!-- Replace this line with your screenshot: ![FloatBar in action](docs/screenshot.png) -->

</div>

---

## What is FloatBar?

On macOS, the menu bar (File, Edit, View…) is **always pinned to the very top of the screen**, even when your window is in the middle of it. And on Macs with a **notch**, apps with lots of menus can end up with options hidden behind the camera cutout.

FloatBar fixes both: it shows the active app's menus in a **floating bar right above its window**, moves with it, and stays clear of the notch.

| Before | After |
| --- | --- |
| The menu is far from your window | The bar follows your window |
| The notch hides some options | Menus that don't fit go into a `»` overflow menu |
| Clock and battery only at the very top | Wi‑Fi, battery, Control Center and clock in the bar itself |

## Features

- **Follows the focused window**: sits on top of it and moves as you drag, with smooth animation.
- **Real app menus**: reads the active app's menus and, when you pick an item, runs it in the original app (shortcuts, checkmarks and disabled items included).
- **Notch-aware**: the bar never overlaps the notch area or the system menu bar.
- **Smart overflow**: if the menus don't fit the window width, the extras go into a `»` dropdown.
- **Status area** (windows 600 pt wide or more): Wi‑Fi, battery with percentage, Control Center, and date and time.
- **Animations**: fade and slide on appear, smooth following, cross-fade when switching apps, and hover highlighting.
- **Lightweight**: no Dock icon, a single control icon in the menu bar, no network, no accounts.

## Requirements

- macOS **13 Ventura** or later.
- **Swift 5.9+**: included with Xcode 15 or later, or with the Command Line Tools.
- **Accessibility** permission (explained below).

If you don't have Swift installed, open Terminal and run:

```bash
xcode-select --install
```

## Install and run

```bash
git clone https://github.com/YOUR_USERNAME/FloatBar.git
cd FloatBar
swift run
```

The first build takes a little while. For an optimized build:

```bash
swift build -c release
.build/release/FloatBar
```

> Keep the terminal open while you use FloatBar: closing it quits the app. To stop it, press `Ctrl + C`, or click the FloatBar icon in the menu bar and choose **Quit**.

### Granting the Accessibility permission

FloatBar needs this permission to **read other apps' menus** and press their items. It's the standard macOS prompt ("wants to control this computer"), and that's the only thing FloatBar uses it for.

1. When it launches, macOS will ask for permission. Click **Open System Settings**.
2. Go to *Privacy & Security › Accessibility*.
3. Turn on the switch for the app you're running FloatBar from: **Terminal**, **iTerm**, **Visual Studio Code**, etc. The permission is granted to that app, not to FloatBar itself.
4. **Quit that app completely (`Cmd + Q`) and reopen it**, then run `swift run` again.

When you're done testing, you can revoke it by turning the switch off on the same screen.

## Recommended setup: hide the system menu bar

FloatBar **can't remove** the macOS menu bar: it only adds its own on top of your windows. To end up with FloatBar only:

1. Open *System Settings › Control Center*.
2. Find **Automatically hide and show the menu bar**.
3. Set it to **Always**.

The top bar then only appears when you move the pointer to the top edge, and the notch stops getting in the way.

## Usage

- Open any app and FloatBar shows its menus above the active window.
- Click a menu to open it, just like the regular menu bar.
- The FloatBar icon in the system menu bar lets you **turn the floating bar on or off** and **request the Accessibility permission** again.

### When the bar does NOT appear

FloatBar hides itself on purpose when:

- The window is **flush with the top** and there's no room above it (the system menu bar remains).
- The window is **full screen** or **minimized**.
- The window isn't a standard window (dialogs, floating panels, etc.).
- The active app exposes no menus.

## How it works

1. Every 1/30 s it reads the active app's **focused window** through the Accessibility API (`AXUIElement`).
2. It reads the **top-level menus** and turns them into `NSMenu`s. Submenus load when opened, so they're always up to date.
3. It draws a floating panel (non-activating `NSPanel`, built with SwiftUI) above the window, **without stealing focus**.
4. When you pick an item, it sends `AXPress` to the matching element in the real app.
5. **Notch**: the panel's ceiling is `min(visibleFrame.maxY, screen.frame.maxY - safeAreaInsets.top)`.
6. The status area reads battery (IOKit), Wi‑Fi (CoreWLAN) and the time. On click it tries to press the real system menu bar icon; if it can't find it, it opens the matching settings pane.

## Project structure

```
FloatBar/
├── Package.swift
└── Sources/FloatBar/
    ├── FloatBarApp.swift       # Entry point and control icon
    ├── FollowController.swift  # Follows the window, positions and animates the bar
    ├── MenuReader.swift        # Reads menus via Accessibility and builds NSMenus
    ├── BarView.swift           # Bar UI (SwiftUI + AppKit buttons)
    ├── BarPanel.swift          # Floating panel that doesn't steal focus
    ├── Status.swift            # Wi‑Fi, battery, clock and system actions
    └── AX.swift                # Accessibility helpers
```

## Troubleshooting

**The bar doesn't show up.**
Check that you granted Accessibility to the right app and restarted it with `Cmd + Q`. Also make sure the window isn't flush with the top or in full screen.

**macOS asks for permission for Visual Studio Code, Discord or Claude.**
The permission is requested for the app you run FloatBar from. Other apps in that list are unrelated to this project.

**An app's menus are incomplete or empty.**
Some apps (Electron, Java, or apps with custom menus) don't expose their menus well through Accessibility. That's a limitation of those apps.

**The Wi‑Fi, battery or clock buttons don't open anything.**
This part is experimental. If it can't find the real icon, it opens the matching pane in System Settings.

**Build error.**
Update Xcode or the Command Line Tools and open an issue with the full error message.

## Privacy

- FloatBar **doesn't use the internet**, doesn't send data and doesn't store anything.
- It only reads the **menu structure** of the active app and the position of its window.
- The only thing it saves locally is whether the bar is turned on.
- It can't run under App Sandbox, because Accessibility doesn't allow it.

## Known limitations and roadmap

- [x] Floating bar that follows the window
- [x] Notch support and `»` overflow menu
- [x] Animations and status area (Wi‑Fi, battery, Control Center, clock)
- [ ] Mode for windows flush with the top (currently the bar hides)
- [ ] Third-party app icons and other system icons (Spotlight, media…)
- [ ] Use `AXObserver` instead of polling, for lower CPU use
- [ ] Settings: height, transparency, excluded apps and a keyboard shortcut
- [ ] Package as a signed and notarized `.app`, with a Homebrew Cask

## Contributing

Contributions are welcome!

1. Fork the repository.
2. Create a branch: `git checkout -b my-improvement`.
3. Make your changes and check that `swift build` succeeds.
4. Open a pull request explaining what changes and why.

If you find a bug, open an issue with your macOS version, whether your Mac has a notch, the app where it fails, and steps to reproduce.

## License

Released under the **MIT** license. See the [`LICENSE`](LICENSE) file.

---

<div align="center">
Built with Swift and SwiftUI. If you like it, give the repo a ⭐!
</div>
"# FloatBar" 
