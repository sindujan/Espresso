# Changelog

All notable changes to Espresso are listed here.

The format follows [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), and Espresso uses [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.2.2] - 2026-12-18

### Fixed
- **Uninstall Espresso** now removes only this Espresso. It checks the app's bundle ID, so an app from another developer that's also called Espresso is left alone. Before, it permanently deleted any app at `/Applications/Espresso.app`.
- **Uninstall Espresso** moves the app and its settings to the Bin instead of deleting them, so they can be put back. It quits Espresso by its bundle ID, stops if Espresso won't quit, and looks for the app again after quitting it.
- The installer window is now light, so Finder's dark icon names are easy to read, and tall enough that **Uninstall Espresso** isn't cut off on macOS 26 and later.

### Changed
- The [installation guide](https://github.com/sindujan/Espresso/blob/main/docs/INSTALL.md) explains that macOS blocks the uninstaller the first time it's opened, and how to allow it.

## [1.2.1] - 2026-12-18

### Fixed
- The update check no longer saves or sends cookies. Version 1.2.0 saved the cookies GitHub sets, including a year-long tracking cookie, and sent them back with every later check. Espresso now accepts no cookies, deletes any that 1.2.0 saved, and keeps no download cache. The [privacy policy](https://github.com/sindujan/Espresso/blob/main/PRIVACY.md) says so.

### Security
- Espresso now loads its updater only from inside the app. Builds made with Apple's developer tools also looked for it in the tools' own folder on the Mac first, where a planted copy would have been loaded instead.

## [1.2.0] - 2026-12-18

### Added
- **Automatic updates** with [Sparkle](https://sparkle-project.org): **Check for Updates…** in the panel's **⋯** menu (it replaces **Check for New Versions**), and an **Updates** section in Settings to check daily and install updates automatically. Every update is signed, and Espresso refuses any update that isn't.

### Changed
- Espresso now connects to GitHub to check for updates. The [privacy policy](https://github.com/sindujan/Espresso/blob/main/PRIVACY.md) explains when and what it sends.

## [1.1.0] - 2026-12-18

### Added
- The developer's contact email in the About panel, Settings, the panel's **⋯** menu (**Contact the Developer**) and the README.

### Removed
- The optional keypress feature and the permission it needed. It also raised the display brightness each time it ran. Espresso now only keeps your Mac awake and unlocked, and asks for no permissions.

### Changed
- `scripts/install.sh` now unregisters the build copy, so Login Items point at the installed app.

## [1.0.0] - 2026-12-18

First public release.

### Added
- **Keep awake:** one click on the menu bar cup stops idle sleep, display sleep, the screen saver and the lock screen. Everything is released when you turn it off or quit.
- **Timers** from 15 minutes to 12 hours, with a countdown in the menu bar.
- **Battery guard:** turns off when a MacBook on battery gets low.
- **Panel** (right-click the cup): on/off, timers, Settings, About, help links and Quit.
- **Settings**, a **Welcome** window, open at login, and the About panel.
- **Installer DMG** with a drag-to-Applications window and an **Uninstall Espresso** app.
- Privacy policy and install guide.
- Universal app (Apple silicon and Intel) for macOS 14 and later.

[unreleased]: https://github.com/sindujan/Espresso/compare/v1.2.2...HEAD
[1.2.2]: https://github.com/sindujan/Espresso/compare/v1.2.1...v1.2.2
[1.2.1]: https://github.com/sindujan/Espresso/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/sindujan/Espresso/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/sindujan/Espresso/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/sindujan/Espresso/releases/tag/v1.0.0
