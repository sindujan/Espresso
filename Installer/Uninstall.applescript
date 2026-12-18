-- Uninstall Espresso: quits the app, removes its login item, the app itself,
-- its settings and its Accessibility permission.

property bundleID : "com.studiosinx.Espresso"

on run
	set candidates to {"/Applications/Espresso.app", (POSIX path of (path to home folder)) & "Applications/Espresso.app"}
	set installed to {}
	repeat with p in candidates
		if my pathExists(p as text) then set end of installed to (p as text)
	end repeat

	set iconFile to path to resource "applet.icns"
	if installed is {} then
		display dialog "Espresso isn't installed in Applications, so there's nothing to remove." & return & return & "Do you want to clear its saved settings and permissions anyway?" buttons {"Cancel", "Clear Settings"} default button "Clear Settings" cancel button "Cancel" with title "Uninstall Espresso" with icon iconFile
	else
		display dialog "Uninstall Espresso?" & return & return & "This quits Espresso and removes the app, its login item, its settings and its permission to send keystrokes. Your Mac will go back to sleeping and locking normally." buttons {"Cancel", "Uninstall"} default button "Uninstall" cancel button "Cancel" with title "Uninstall Espresso" with icon iconFile
	end if

	-- 1. Quit Espresso (this also releases its keep-awake assertions).
	try
		tell application id bundleID to quit
	end try
	delay 1
	try
		do shell script "pkill -x Espresso || true"
	end try

	-- 2. Remove the login item, using the app's own cleanup mode.
	repeat with p in installed
		try
			do shell script quoted form of ((p as text) & "/Contents/MacOS/Espresso") & " --uninstall-cleanup"
		end try
	end repeat

	-- 3. Delete the app (asks for an administrator password only if needed).
	set failed to {}
	repeat with p in installed
		try
			do shell script "rm -rf " & quoted form of (p as text)
		on error
			try
				do shell script "rm -rf " & quoted form of (p as text) with administrator privileges
			on error
				set end of failed to (p as text)
			end try
		end try
	end repeat

	-- 4. Settings and Accessibility permission.
	try
		do shell script "defaults delete " & bundleID & " 2>/dev/null || true"
		do shell script "rm -f ~/Library/Preferences/" & bundleID & ".plist"
		do shell script "rm -rf ~/Library/Caches/" & bundleID & " ~/Library/HTTPStorages/" & bundleID
	end try
	try
		do shell script "tccutil reset Accessibility " & bundleID
	end try

	if failed is {} then
		display dialog "Espresso has been uninstalled." & return & return & "You can eject the Espresso disk image and move it to the Bin." buttons {"Done"} default button "Done" with title "Uninstall Espresso" with icon iconFile
	else
		display dialog "Espresso couldn't be removed from:" & return & (my joinList(failed)) & return & return & "Drag it to the Bin yourself to finish." buttons {"OK"} default button "OK" with title "Uninstall Espresso" with icon caution
	end if
end run

on pathExists(p)
	try
		do shell script "test -e " & quoted form of p
		return true
	on error
		return false
	end try
end pathExists

on joinList(l)
	set AppleScript's text item delimiters to return
	set s to l as text
	set AppleScript's text item delimiters to ""
	return s
end joinList
