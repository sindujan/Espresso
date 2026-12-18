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
- **Right-click** (or Option-click) the cup for the panel: timers, Settings, About and Quit.

## 5. Permissions

Espresso doesn't need any special permissions.

- **Login Items (optional):** if you choose **Open Espresso at login**, macOS may ask you to approve it in **System Settings → General → Login Items**.

## Updating

From version 1.2.0, Espresso updates itself.

- The second time you open Espresso, it asks whether to check for updates automatically. If you agree, it checks once a day.
- To check now, right-click the cup, open the **⋯** menu and choose **Check for Updates…**. If there's a new version, click **Install Update**. Espresso restarts with the new version.
- In **Settings → Updates** you can switch automatic checks off, or let Espresso download and install updates by itself. Those install the next time Espresso quits or restarts.

Every update is signed by the developer, and Espresso refuses any update that isn't. Your settings are kept.

**Updating from 1.0.0 or 1.1.0:** these versions can't update themselves. Download the new DMG from the [Releases page](https://github.com/sindujan/Espresso/releases), drag Espresso to Applications and choose **Replace**. Until Espresso is notarized, macOS may ask you to allow it again after that update.

## Uninstalling

**Easiest:** open the Espresso DMG and double-click **Uninstall Espresso**. It quits Espresso, removes its login item, and moves the app and its settings to the Bin, so you can put them back if you change your mind. It only removes this Espresso: an app from another developer that's also called Espresso is left alone.

Like Espresso itself, the uninstaller isn't notarized yet, so the first time you open it macOS blocks it. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to "Uninstall Espresso", then open it again.

**By hand:**
1. Quit Espresso: right-click the cup in the menu bar and choose **Quit**.
2. Drag **Espresso** from Applications to the Trash.
3. Optionally, remove it from **System Settings → General → Login Items**, and move its settings file to the Bin: `~/Library/Preferences/com.studiosinx.Espresso.plist`.

## Problems?

Check the [open issues](https://github.com/sindujan/Espresso/issues), or open a new one with the bug form.
