-- Uninstall Espresso: quits Espresso, removes its login item, and moves the app and its settings to the Bin.
-- It only touches an app whose bundle ID is Espresso's: another developer's app that's also called
-- "Espresso" is left alone. Nothing is deleted outright, so everything can be put back from the Bin.

use AppleScript version "2.7"
use framework "Foundation"
use framework "AppKit"
use scripting additions

property bundleID : "com.studiosinx.Espresso"
property appName : "Espresso"

on run
	set iconFile to path to resource "applet.icns"
	set scan to my findApps()
	set installed to item 1 of scan
	set others to item 2 of scan

	if installed is {} then
		set msg to appName & " isn't installed in Applications, so there's no app to remove."
		if others is not {} then set msg to msg & return & return & my otherAppsNote(others)
		display dialog msg & return & return & "Do you want to move its saved settings to the Bin anyway?" buttons {"Cancel", "Remove Settings"} default button "Remove Settings" cancel button "Cancel" with title "Uninstall " & appName with icon iconFile
	else
		set msg to "Uninstall " & appName & "?" & return & return & "This quits " & appName & ", removes its login item, and moves the app and its settings to the Bin. Your Mac will go back to sleeping and locking normally."
		if others is not {} then set msg to msg & return & return & my otherAppsNote(others)
		display dialog msg buttons {"Cancel", "Uninstall"} default button "Uninstall" cancel button "Cancel" with title "Uninstall " & appName with icon iconFile
	end if

	-- 1. Quit Espresso, which also ends its keep-awake. Stop here if it won't quit.
	if not my quitApp() then
		display dialog appName & " didn't quit, so nothing was removed." & return & return & "Quit " & appName & " from its menu bar cup (right-click it, then Quit Espresso), and open Uninstall " & appName & " again." buttons {"OK"} default button "OK" with title "Uninstall " & appName with icon caution
		return
	end if

	-- 2. Look again now that it has quit: the app may have been moved or replaced since the first look.
	set installed to item 1 of my findApps()

	-- 3. Remove the login item, using the app's own cleanup mode.
	repeat with p in installed
		try
			do shell script quoted form of ((p as text) & "/Contents/MacOS/Espresso") & " --uninstall-cleanup"
		end try
	end repeat

	-- 4. Move the app to the Bin. If this account isn't allowed to, Finder does it and asks for a password.
	set failed to {}
	repeat with p in installed
		if not my moveToBin(p as text, true) then set end of failed to (p as text)
	end repeat

	-- 5. Settings, the update check's caches and saved web data: to the Bin too.
	set homeDir to POSIX path of (path to home folder)
	set prefs to homeDir & "Library/Preferences/" & bundleID & ".plist"
	set plistGone to my moveToBin(prefs, false)
	repeat with f in {homeDir & "Library/Caches/" & bundleID, homeDir & "Library/HTTPStorages/" & bundleID, homeDir & "Library/HTTPStorages/" & bundleID & ".binarycookies"}
		my moveToBin(f as text, false)
	end repeat
	-- Clear macOS's cached copy of the settings, but only once the settings file itself is safely in the Bin.
	if plistGone then
		try
			do shell script "defaults delete " & bundleID & " 2>/dev/null || true"
		end try
	end if

	if failed is {} then
		display dialog appName & " has been uninstalled and moved to the Bin." & return & return & "You can eject the " & appName & " disk image and move it to the Bin." buttons {"Done"} default button "Done" with title "Uninstall " & appName with icon iconFile
	else
		display dialog appName & " couldn't be moved to the Bin from:" & return & (my joinList(failed)) & return & return & "Drag it to the Bin yourself to finish." buttons {"OK"} default button "OK" with title "Uninstall " & appName with icon caution
	end if
end run

-- Returns {apps with Espresso's bundle ID, other apps at the same paths}.
on findApps()
	set candidates to {"/Applications/Espresso.app", (POSIX path of (path to home folder)) & "Applications/Espresso.app"}
	set ours to {}
	set others to {}
	repeat with p in candidates
		set p to p as text
		if my pathExists(p) then
			if my bundleIDOf(p) is bundleID then
				set end of ours to p
			else
				set end of others to p
			end if
		end if
	end repeat
	return {ours, others}
end findApps

on bundleIDOf(p)
	set b to current application's NSBundle's bundleWithPath:p
	if b is missing value then return ""
	set i to b's bundleIdentifier()
	if i is missing value then return ""
	return i as text
end bundleIDOf

on otherAppsNote(others)
	return "An app called " & appName & " from another developer is at:" & return & (my joinList(others)) & return & "It isn't this " & appName & ", so it will be left alone."
end otherAppsNote

-- Asks Espresso to quit, then makes it quit if it hasn't after a few seconds. True once it's no longer running.
on quitApp()
	if not my isRunning() then return true
	try
		tell application id bundleID to quit
	end try
	repeat 20 times
		if not my isRunning() then return true
		delay 0.25
	end repeat
	set apps to current application's NSRunningApplication's runningApplicationsWithBundleIdentifier:bundleID
	repeat with a in (apps as list)
		a's forceTerminate()
	end repeat
	repeat 20 times
		if not my isRunning() then return true
		delay 0.25
	end repeat
	return false
end quitApp

on isRunning()
	set apps to current application's NSRunningApplication's runningApplicationsWithBundleIdentifier:bundleID
	return (apps's |count|()) > 0
end isRunning

-- Moves a file or folder to the Bin. True if it's in the Bin or wasn't there. With askFinder, falls back to
-- Finder, which can ask for an administrator password when this account can't move it.
on moveToBin(p, askFinder)
	if not my pathExists(p) then return true
	set fm to current application's NSFileManager's defaultManager()
	set {ok, err} to fm's trashItemAtURL:(current application's NSURL's fileURLWithPath:p) resultingItemURL:(missing value) |error|:(reference)
	if ok as boolean then return true
	if askFinder then
		try
			tell application "Finder" to delete (POSIX file p as alias)
		end try
	end if
	return not my pathExists(p)
end moveToBin

on pathExists(p)
	return (current application's NSFileManager's defaultManager()'s fileExistsAtPath:p) as boolean
end pathExists

on joinList(l)
	set AppleScript's text item delimiters to return
	set s to l as text
	set AppleScript's text item delimiters to ""
	return s
end joinList
