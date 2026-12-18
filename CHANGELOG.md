# Changelog

All notable changes to Espresso are listed here.

The format follows [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), and Espresso uses [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- On macOS 27, Espresso calls the keystroke permission by its new name, **Device Control and Data Access**, and the docs explain how to add Espresso with **+** if it isn't listed.
- `scripts/install.sh` now unregisters the build copy, so Login Items and the privacy list point at the installed app.

## [1.0.1] - 2026-12-18

### Added
- The developer's contact email in the About panel, Settings, the panel's **⋯** menu (**Contact the Developer**) and the README.

## [1.0.0] - 2026-12-18

First public release.

### Added
- **Keep awake:** one click on the menu bar cup stops idle sleep, display sleep, the screen saver and the lock screen. Everything is released when you turn it off or quit.
- **Stay Available:** an optional invisible F15 keypress, so Citrix, Remote Desktop and the Teams inside them don't mark you Away. Needs Accessibility access.
- **Timers** from 15 minutes to 12 hours, with a countdown in the menu bar.
- **Battery guard:** turns off when a MacBook on battery gets low.
- **Panel** (right-click the cup): on/off, timers, Stay Available, Settings, About, help links and Quit.
- **Settings**, a **Welcome** window, open at login, and the About panel.
- **Installer DMG** with a drag-to-Applications window and an **Uninstall Espresso** app.
- Privacy policy and install guide.
- Universal app (Apple silicon and Intel) for macOS 14 and later.

[unreleased]: https://github.com/sindujan/Espresso/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/sindujan/Espresso/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/sindujan/Espresso/releases/tag/v1.0.0
