<p align="center"><img src="Resources/icon_1024.png" width="128" height="128" alt="Espresso app icon: a coffee cup"></p>

# Espresso

**A free, open-source menu bar app that keeps your Mac awake.** While it's on, your Mac won't sleep and the screen won't lock, so VPN connections, downloads and long-running jobs keep going. It works like Caffeine on Windows.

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
| **Timers** | Keep awake indefinitely or for 15 minutes to 12 hours, with a countdown next to the menu bar cup. |
| **Battery guard** | Turns itself off when a MacBook on battery drops below a level you choose. |
| **Automatic updates** | Checks GitHub for new versions once a day, and can install them for you. Every update is signed by the developer and checked before it installs. |
| **Open at login** | Starts with your Mac, and can turn itself on straight away. |

**Using it:** click the cup in the menu bar to turn Espresso on or off. A steaming cup means it's on. Right-click (or Option-click) it for the panel with timers, Settings, About and Quit.

**Limit:** closing the lid still puts a MacBook to sleep, unless it's connected to power and an external display. macOS doesn't let apps change that.

## Privacy

Espresso works entirely on your Mac. It collects no personal data and has no analytics or tracking. Its only network connection is a daily check on GitHub for updates, which you can switch off. It needs no special permissions and never reads what you type. Read the full [Privacy Policy](PRIVACY.md).

## Download and install

1. Download **Espresso-x.y.z.dmg** from the [latest release](https://github.com/sindujan/Espresso/releases/latest). The release page shows the Espresso cup icon at the top, and the installer shows it on its disk and window once opened. Your browser may show the downloaded file with a plain disk icon until you open it, because a file's custom icon doesn't survive a download.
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
./scripts/make-appcast.sh  # → build/appcast.xml, the signed update feed (needs the update key)
./scripts/release-notes.sh > build/notes.md  # → the release page text, with the app icon at the top
```

`scripts/toolchain.sh` picks the right SDK for your setup. Only with the Command Line Tools on macOS 27 does it build against the macOS 26.5 SDK, because the macOS 27 SDK's `@State` macro needs full Xcode.

The DMG window layout needs permission to control Finder the first time (**Privacy & Security → Automation**). Without it the DMG still works, with a plain window.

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

To see it working, run `pmset -g assertions | grep Espresso` while it's on.

| Path | What |
|---|---|
| `Sources/EspressoCore` | Power assertions, battery guard and timing, with tests in `Tests/EspressoCoreTests` |
| `Sources/Espresso` | The menu bar app, panel, Settings and Welcome windows |
| `Installer` | The Uninstall Espresso app (AppleScript) |
| `scripts` | Build, test, install, icon and DMG scripts |

## Versions and releases

Espresso follows [Semantic Versioning](https://semver.org): **MAJOR.MINOR.PATCH**.
- **Patch** (1.0.1): fixes.
- **Minor** (1.1.0): new features.
- **Major** (2.0.0): changes that drop support for something, such as an older macOS.

What changed in each version is in the [changelog](CHANGELOG.md). Every release on the [Releases page](https://github.com/sindujan/Espresso/releases) has a DMG and its SHA-256 checksum. From version 1.2.0, Espresso updates itself: it checks once a day, or choose **Check for Updates…** in the panel's **⋯** menu.

Maintainers: the release steps are in [CONTRIBUTING.md](CONTRIBUTING.md#releases-maintainer).

## Contributing

Bug reports, ideas and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md). If you find a security problem, such as Espresso keeping the screen unlocked after you turn it off, please report it privately, as described in [SECURITY.md](SECURITY.md).

## Disclaimer

Espresso is provided **"as is", without warranty of any kind** (see the [license](LICENSE)). Keeping a Mac awake uses more power, and an unlocked screen can be used by anyone nearby, so turn Espresso off when you step away from a Mac in a shared place. Check that your workplace allows keep-awake tools on a work computer.

## License and credits

Copyright © 2026 **Studio SinX**. Developed by **Sindujan De Silva**.
Contact: [sindujands@gmail.com](mailto:sindujands@gmail.com)
Espresso is free and open-source software, released under the [MIT License](LICENSE).
Automatic updates use [Sparkle](https://sparkle-project.org), also under the MIT License; its license ships inside the app as `Sparkle-LICENSE.txt`. You may use, copy, modify and share it, as long as the copyright and license notice stay with it.

Mac and macOS are trademarks of Apple Inc., registered in the U.S. and other countries and regions. Espresso is an independent project. It is not affiliated with, sponsored by or endorsed by Apple Inc. or any other software maker.
