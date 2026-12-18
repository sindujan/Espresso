# Espresso Privacy Policy

**Effective date:** 18 December 2026
**Applies to:** Espresso for macOS, version 1.0.0 and later
**Published by:** Studio SinX (developer: Sindujan De Silva)

## The short version

Espresso runs entirely on your Mac. It does not collect, store, sell or send any personal data, to Studio SinX or to anyone else. It has no accounts, no analytics, no advertising, no crash reporting and no network code. It never reads or records what you type.

## What Espresso does on your Mac

- **Keeps the Mac awake.** While it's on, Espresso asks macOS not to sleep the Mac or the display, and tells macOS every 30 seconds that the Mac is in use, so the screen saver and lock screen don't start. These requests end when you turn Espresso off or quit it.
- **Stay Available (optional, off by default).** If you turn it on, Espresso sends an invisible **F15** key press at the interval you choose, to the app in front and to any running Citrix, Remote Desktop or Horizon client. That is the only key it ever sends. Espresso does not listen to, read, log or store any keyboard input.
- **Checks the battery.** If the battery guard is on, Espresso reads the battery level and whether the Mac is charging, so it can turn itself off when the battery is low.
- **Looks at running apps.** To send the keypress to remote-desktop clients, Espresso checks which apps are running by their app identifier. It doesn't record or keep this list.

## What Espresso saves on your Mac

Espresso keeps only its settings, such as your default timer and whether Stay Available is on, in:

`~/Library/Preferences/com.studiosinx.Espresso.plist`

It contains no personal data. You can delete it at any time; Espresso then starts with its default settings. The **Uninstall Espresso** app in the DMG removes it for you.

## Permissions

- **Accessibility**, called **Device Control and Data Access** on macOS 27 and later (optional, granted by you in System Settings → Privacy & Security) is needed only for Stay Available, because macOS lets only trusted apps send keystrokes. You can turn it off at any time.
- **Login Items** (optional): if you choose to open Espresso at login, it registers itself with macOS. You can remove it in System Settings → General → Login Items.

## Network

Espresso makes no network connections. Links in the panel's menu, Settings and the About panel (to the GitHub project page, releases, issues and this policy) open in your web browser only when you click them. What happens on GitHub is covered by [GitHub's privacy statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).

## Children

Espresso is general-purpose utility software. It collects no data from anyone, including children.

## Your rights

Studio SinX does not receive any personal data from Espresso, so it holds nothing about you to access, correct or delete. All data stays on your Mac, under your control.

## Changes to this policy

If a future version changes how Espresso handles data, this policy will be updated before that version is released. The change will be listed in the [changelog](CHANGELOG.md), and the effective date above will change.

## Contact

Questions about privacy can be sent to the developer at [sindujands@gmail.com](mailto:sindujands@gmail.com), or raised by opening an issue on the project's GitHub page. Please don't post personal information in a public issue. For anything sensitive, email the developer or use GitHub's private vulnerability reporting described in [SECURITY.md](SECURITY.md).
