# Espresso Privacy Policy

**Effective date:** 18 December 2026
**Applies to:** Espresso for macOS, version 1.0.0 and later (update checks from version 1.2.0)
**Published by:** Studio SinX (developer: Sindujan De Silva)

## The short version

Espresso runs entirely on your Mac. It does not collect, store, sell or send any personal data, to Studio SinX or to anyone else. It has no accounts, no analytics, no advertising and no crash reporting. It never reads what you type. Its only connection to the internet is checking GitHub for updates, which you can switch off.

## What Espresso does on your Mac

- **Keeps the Mac awake.** While it's on, Espresso asks macOS not to sleep the Mac or the display, and tells macOS every 30 seconds that the Mac is in use, so the screen saver and lock screen don't start. These requests end when you turn Espresso off or quit it.
- **Checks the battery.** If the battery guard is on, Espresso reads the battery level and whether the Mac is charging, so it can turn itself off when the battery is low.

## What Espresso saves on your Mac

Espresso keeps only its settings, such as your default timer, battery guard level and update choices (including when it last checked for updates), in:

`~/Library/Preferences/com.studiosinx.Espresso.plist`

It contains no personal data. You can delete it at any time; Espresso then starts with its default settings. The **Uninstall Espresso** app in the DMG removes it for you.

## Permissions

- **Login Items** (optional): if you choose to open Espresso at login, it registers itself with macOS. You can remove it in System Settings → General → Login Items.

## Network

Espresso connects to the internet only to check for updates, using Sparkle, a widely used open-source updater:

- **When:** once a day if **Check for updates automatically** is on, and whenever you choose **Check for Updates…**. Espresso asks before it starts checking automatically, and you can switch it off in **Settings → Updates**.
- **What:** it downloads the update feed (`appcast.xml`) from the project's GitHub Releases page and, if there's a new version, the update itself. Every update must carry the developer's digital signature, or Espresso refuses to install it.
- **What's sent:** only what any web download sends: your Mac's IP address and a standard header naming the app, its version and the updater's version. Espresso doesn't send an identifier, settings or anything about how you use it, and doesn't send system profile data. From version 1.2.1 it also accepts no cookies, so it doesn't save or send back the cookies GitHub sets, and it keeps no copy of what it downloads beyond the update itself. Version 1.2.0 saved GitHub's cookies and sent them with later checks. Version 1.2.1 deletes them when it starts.

Links in the panel's menu, Settings and the About panel (to the GitHub project page, releases, issues and this policy) open in your web browser only when you click them. What happens on GitHub, including the update downloads, is covered by [GitHub's privacy statement](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement).

## Children

Espresso is general-purpose utility software. It collects no data from anyone, including children.

## Your rights

Studio SinX does not receive any personal data from Espresso, so it holds nothing about you to access, correct or delete. All data stays on your Mac, under your control.

## Changes to this policy

If a future version changes how Espresso handles data, this policy will be updated before that version is released. The change will be listed in the [changelog](CHANGELOG.md), and the effective date above will change.

## Contact

Questions about privacy can be sent to the developer at [sindujands@gmail.com](mailto:sindujands@gmail.com), or raised by opening an issue on the project's GitHub page. Please don't post personal information in a public issue. For anything sensitive, email the developer or use GitHub's private vulnerability reporting described in [SECURITY.md](SECURITY.md).
