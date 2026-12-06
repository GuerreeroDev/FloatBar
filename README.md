<div align="center">

# FloatBar

**Your Mac's menu bar, attached to the window you're using.**

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-blue)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)
![Status: beta](https://img.shields.io/badge/status-beta-yellow)
![MIT License](https://img.shields.io/badge/license-MIT-green)

| Before | After |
| --- | --- |
| ![Before: the system menu bar, far from the window](docs/before.png) | ![After: FloatBar above the window](docs/after.png) |

</div>

---

## What it does

The macOS **menu bar** is always stuck at the top of the screen, and the notch can hide some menus. **FloatBar** shows the active app's menus in a **floating bar above its window**, follows it, and stays clear of the notch.

## Features

- [ ] Follows the focused window, with smooth animations
- [ ] Runs the real app menu items
- [ ] Notch-aware, with a `»` menu for overflow
- [ ] Wi‑Fi, battery, Control Center and clock built in

## Install

Requires macOS 13+ and Swift 5.9+ (`xcode-select --install`).

```bash
git clone https://github.com/YOUR_USERNAME/FloatBar.git
cd FloatBar
swift run
```

Keep the terminal open while using it. Stop with `Ctrl + C`.

### Using Visual Studio Code

You can also run it from VS Code:

1. Open the `FloatBar` folder (*File › Open Folder*).
2. Install the **Swift** extension.
3. Open the built-in terminal (``Ctrl + ` ``) and run `swift run`.
4. Grant Accessibility to **Visual Studio Code** (see below), quit it with `Cmd + Q`, reopen, and run again.

## Permission

FloatBar needs **Accessibility** to read other apps' menus.

1. Click **Open System Settings** when prompted.
2. Enable your terminal (or VS Code) in *Privacy & Security › Accessibility*.
3. Quit that app with `Cmd + Q`, reopen it, and run `swift run` again.

## Tip: hide the system menu bar

*System Settings › Control Center › Automatically hide and show the menu bar › **Always***

## Troubleshooting

- **No bar?** Check the permission and restart your terminal. The bar hides for full-screen, minimized, or top-docked windows.
- **Empty menus?** Some apps (Electron, Java) don't expose menus well.
- **Status icons do nothing?** That part is experimental.

## Privacy

**NO** internet, **NO** data collected. It only reads menu structure and window position.

## Roadmap

- [ ] Mode for windows docked at the top
- [ ] Third-party menu bar icons
- [ ] Settings and signed `.app`

## Contributing

Fork, branch, `swift build`, open a pull request. Bug reports: include your macOS version and the app that fails.

## License

[MIT](LICENSE)