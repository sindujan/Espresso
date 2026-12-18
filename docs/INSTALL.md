# Installing Espresso

Espresso is free and runs on **macOS 14 Sonoma or later**, on Apple silicon and Intel Macs.

## 1. Download

1. Go to the [latest release](https://github.com/sindujan/Espresso/releases/latest).
2. Under **Assets**, download **Espresso-x.y.z.dmg**, where x.y.z is the version.

Only download Espresso from this project's GitHub Releases page.

### Optional: check the download

Each release lists the DMG's SHA-256 checksum. It's on the release page, and in the `Espresso-x.y.z.dmg.sha256` file next to the DMG. To check that your download matches it, open **Terminal** and run:

```bash
cd ~/Downloads
shasum -a 256 Espresso-x.y.z.dmg
```

The long code it prints must match the one on the release page exactly. If you also downloaded the `.sha256` file, this does the comparison for you and should print `OK`:

```bash
shasum -a 256 -c Espresso-x.y.z.dmg.sha256
```

## 2. Install

1. Double-click the downloaded DMG.
2. Drag **Espresso** onto the **Applications** folder shortcut in the window that opens.
3. Eject the "Espresso for Mac" disk in Finder's sidebar.

## 3. Open Espresso for the first time

Espresso isn't **notarized** by Apple yet. Notarization is a check Apple runs for developers in its paid programme, and this free project isn't in it yet. So the first time you open it, macOS says it can't verify that Espresso is free of malware, and blocks it. You only need to allow it once.

### macOS 15 Sequoia and later

1. Open **Espresso** from Applications. When the warning appears, click **Done** (or **OK**).
2. Open **System Settings → Privacy & Security**.
3. Scroll down to **Security**. You'll see a message that Espresso was blocked. Click **Open Anyway**. The button is there for about an hour after the warning.
4. In the confirmation that follows, click **Open** (or **Open Anyway**), then enter your password or use Touch ID.

On these versions, right-clicking the app and choosing **Open** no longer gets past the warning. Use the steps above.

### macOS 14 Sonoma

Either follow the steps above, or **Control-click** (right-click) Espresso in Applications, choose **Open**, then click **Open** in the dialog.

### Advanced: Terminal alternative

If you've checked the download's checksum (step 1) and prefer Terminal, you can remove the download flag from Espresso alone:

```bash
xattr -dr com.apple.quarantine /Applications/Espresso.app
```

This skips Apple's download check for this app, so only do it for a copy you've verified. Never run it on a whole folder like Downloads. Don't change the "Allow applications from" setting in System Settings to make Espresso open.

## 4. First run

A cup appears in the menu bar and a welcome window opens. Espresso turns on as soon as it starts; you can change that in Settings.

- **Click** the cup to turn Espresso on or off. A steaming cup means it's on.
- **Right-click** (or Option-click) the cup for the panel: timers, Stay Available, Settings, About and Quit.

## 5. Permissions (optional)

- **Accessibility** (called **Device Control and Data Access** on macOS 27 and later) is needed only for **Stay Available** (the invisible keypress for Citrix and Teams). macOS only lets apps it trusts send keystrokes.
  - **To grant it:** turn on Stay Available and click **Open System Settings** when macOS asks. In **Privacy & Security → Accessibility** (or **Device Control and Data Access** on macOS 27), switch on **Espresso**. If it isn't listed, click **+**, choose **Applications → Espresso**, then switch it on.
  - **To take it back:** switch it off in the same place. Espresso then stops sending the keypress; everything else keeps working.
- **Login Items:** if you choose **Open Espresso at login**, macOS may ask you to approve it in **System Settings → General → Login Items**.

Some Citrix setups only count input while the Citrix window is in front. If Teams still shows Away, keep the Citrix window in front.

## Updating

1. Download the new DMG from the [Releases page](https://github.com/sindujan/Espresso/releases). In Espresso, the panel's **⋯** menu → **Check for New Versions** takes you there.
2. Drag it to Applications and choose **Replace**. Your settings are kept.

Until Espresso is notarized, macOS may ask you to allow it again after an update, and you may need to switch Espresso off and on again in Accessibility (Device Control and Data Access on macOS 27).

## Uninstalling

**Easiest:** open the Espresso DMG and double-click **Uninstall Espresso**. It quits Espresso and removes the app, its login item, its settings and its Accessibility permission.

**By hand:**
1. Quit Espresso: right-click the cup in the menu bar and choose **Quit**.
2. Drag **Espresso** from Applications to the Trash.
3. Optionally, remove it from **System Settings → General → Login Items** and **Privacy & Security → Accessibility** (or **Device Control and Data Access**), and delete its settings file: `~/Library/Preferences/com.studiosinx.Espresso.plist`.

## Problems?

Check the [open issues](https://github.com/sindujan/Espresso/issues), or open a new one with the bug form.
