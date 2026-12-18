# Espresso

**A free, open-source menu bar app that keeps your Mac awake.** While it's on, your Mac won't sleep, the screen won't lock, and Citrix and Teams can keep you **Available**. It works like Caffeine on Windows.

[![Latest release](https://img.shields.io/github/v/release/sindujan/Espresso?sort=semver)](https://github.com/sindujan/Espresso/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue.svg)
[![CI](https://github.com/sindujan/Espresso/actions/workflows/ci.yml/badge.svg)](https://github.com/sindujan/Espresso/actions/workflows/ci.yml)

Made by **Sindujan De Silva** · **Studio SinX** · [sindujands@gmail.com](mailto:sindujands@gmail.com)

---

## Features

| Feature | What it does |
|---|---|
| **No sleep** | The Mac stays awake, so VPN connections, downloads and background jobs keep running. |
| **No screen lock** | The display stays on, and the screen saver and lock screen don't start. |
| **Stay Available** (optional) | Sends an invisible F15 keypress at a set interval, so Citrix, Remote Desktop and the Teams inside them don't mark you Away. Needs Accessibility access (called Device Control and Data Access on macOS 27). |
| **Timers** | Keep awake indefinitely or for 15 minutes to 12 hours, with a countdown next to the menu bar cup. |
| **Battery guard** | Turns itself off when a MacBook on battery drops below a level you choose. |
| **Open at login** | Starts with your Mac, and can turn itself on straight away. |

**Using it:** click the cup in the menu bar to turn Espresso on or off. A steaming cup means it's on. Right-click (or Option-click) it for the panel with timers, Stay Available, Settings, About and Quit.

**Limit:** closing the lid still puts a MacBook to sleep, unless it's connected to power and an external display. macOS doesn't let apps change that.

## Privacy

Espresso works entirely on your Mac. It collects no personal data, has no analytics or tracking, and makes no network connections. It never reads or records what you type, and the only key it sends is F15, and only while Stay Available is on. Read the full [Privacy Policy](PRIVACY.md).

## Download and install

1. Download **Espresso-x.y.z.dmg** from the [latest release](https://github.com/sindujan/Espresso/releases/latest).
2. Open it and drag **Espresso** to **Applications**.
3. Open Espresso. The first time, macOS blocks it because it isn't notarized by Apple yet. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.

Step-by-step instructions, including checking the download's checksum and uninstalling: **[Installation guide](docs/INSTALL.md)**.

**Requirements:** macOS 14 Sonoma or later, on Apple silicon or Intel.

## Build from source

You need Swift 6: Xcode 16 or later, or the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/sindujan/Espresso.git
cd Espresso
./scripts/test.sh          # run the tests
./scripts/build-app.sh     # → build/Espresso.app (universal, ad-hoc signed)
./scripts/build-dmg.sh     # → build/Espresso-<version>.dmg and its .sha256
./scripts/install.sh       # build and install into /Applications
```

`scripts/toolchain.sh` picks the right SDK for your setup. Only with the Command Line Tools on macOS 27 does it build against the macOS 26.5 SDK, because the macOS 27 SDK's `@State` macro needs full Xcode.

The DMG window layout needs permission to control Finder the first time (**Privacy & Security → Automation**). Without it the DMG still works, with a plain window.

Every ad-hoc build is a new app to macOS, so after rebuilding you have to allow Accessibility (Device Control and Data Access on macOS 27) again for Stay Available.

### Signed and notarized builds

With a paid Apple Developer account, the same scripts can sign with a Developer ID and notarize the DMG, so it opens on any Mac without a warning:

```bash
xcrun notarytool store-credentials espresso-notary --apple-id you@example.com --team-id TEAMID   # once
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" NOTARY_PROFILE=espresso-notary ./scripts/build-dmg.sh
```

### How it works

| What | macOS API |
|---|---|
| Mac stays awake | `IOPMAssertion` `PreventUserIdleSystemSleep` |
| Display stays on | `IOPMAssertion` `PreventUserIdleDisplaySleep` |
| No screen saver or lock | `IOPMAssertionDeclareUserActivity`, refreshed every 30 seconds |
| Stay Available | `CGEvent` F15 key, posted to the app in front and to any running Citrix, Remote Desktop or Horizon client |

To see it working, run `pmset -g assertions | grep Espresso` while it's on.

| Path | What |
|---|---|
| `Sources/EspressoCore` | Power assertions, battery guard, keypress and timing, with tests in `Tests/EspressoCoreTests` |
| `Sources/Espresso` | The menu bar app, panel, Settings and Welcome windows |
| `Installer` | The Uninstall Espresso app (AppleScript) |
| `scripts` | Build, test, install, icon and DMG scripts |

## Versions and releases

Espresso follows [Semantic Versioning](https://semver.org): **MAJOR.MINOR.PATCH**.
- **Patch** (1.0.1): fixes.
- **Minor** (1.1.0): new features.
- **Major** (2.0.0): changes that drop support for something, such as an older macOS.

What changed in each version is in the [changelog](CHANGELOG.md). Every release on the [Releases page](https://github.com/sindujan/Espresso/releases) has a DMG and its SHA-256 checksum. To check for a new version, open the panel's **⋯** menu and choose **Check for New Versions**.

Maintainers: the release steps are in [CONTRIBUTING.md](CONTRIBUTING.md#releases-maintainer).

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md). If you find a security problem, such as Espresso sending keystrokes it shouldn't, please report it privately, as described in [SECURITY.md](SECURITY.md).

## Disclaimer

Espresso is provided **"as is", without warranty of any kind** (see the [license](LICENSE)). Keeping a Mac awake uses more power, and an unlocked screen can be used by anyone nearby, so turn Espresso off when you step away from a Mac in a shared place. Check that your workplace allows keep-awake tools before using Stay Available on a work computer or remote desktop.

## License and credits

Copyright © 2026 **Studio SinX**. Developed by **Sindujan De Silva**.
Contact: [sindujands@gmail.com](mailto:sindujands@gmail.com)
Espresso is free and open-source software, released under the [MIT License](LICENSE). You may use, copy, modify and share it, as long as the copyright and license notice stay with it.

Mac and macOS are trademarks of Apple Inc., registered in the U.S. and other countries and regions. Citrix, Microsoft Teams and Remote Desktop are trademarks of their owners. Espresso is an independent project. It is not affiliated with, sponsored by or endorsed by Apple Inc. or any other software maker.
