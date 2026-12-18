#!/bin/zsh
# Builds build/Espresso-<version>.dmg (drag-to-Applications window, Uninstall Espresso, volume icon,
# file icon) and build/Espresso-<version>.dmg.sha256 for the release page, plus build/Espresso-<version>.zip,
# the app alone, which the built-in updater downloads (see scripts/make-appcast.sh).
#
# Environment:
#   SKIP_APP_BUILD=1        reuse build/Espresso.app
#   SIGN_IDENTITY="-"       codesign identity, as in build-app.sh ("-" is ad-hoc)
#   NOTARY_PROFILE=<name>   notarize and staple the DMG with this `xcrun notarytool store-credentials` profile
#                           (needs a Developer ID SIGN_IDENTITY)
set -euo pipefail
cd "$(dirname "$0")/.."

# hdiutil sometimes fails with "Resource busy" (e.g. while the disk image is being scanned): retry it.
retry() {
  local n=1
  until "$@" 2> >(grep -v "is deprecated" >&2); do
    (( n >= 5 )) && return 1
    echo "  retrying ($n): $*"; sleep $(( n * 5 )); (( n++ ))
  done
}

# Runs a command silently; prints its output only if it fails.
quiet() {
  local out
  if ! out=$("$@" 2>&1); then print -r -- "$out" >&2; return 1; fi
}

SIGN_IDENTITY=${SIGN_IDENTITY:--}
NOTARY_PROFILE=${NOTARY_PROFILE:-}
if [[ -n "$NOTARY_PROFILE" && "$SIGN_IDENTITY" == "-" ]]; then
  echo "✗ NOTARY_PROFILE needs SIGN_IDENTITY (a Developer ID Application certificate) too."; exit 1
fi
export SIGN_IDENTITY

[[ "${SKIP_APP_BUILD:-0}" == 1 ]] || ./scripts/build-app.sh

APP=build/Espresso.app
VERSION=$(tr -d '[:space:]' < VERSION)
VOLNAME="Espresso for Mac"
DMG=build/Espresso-$VERSION.dmg
WORK=build/dmg-work
STAGE=$WORK/stage
SETFILE=$(xcrun -f SetFile 2>/dev/null || echo /Library/Developer/CommandLineTools/usr/bin/SetFile)

echo "→ Staging"
rm -rf "$WORK" "$DMG" "$DMG.sha256" "build/Espresso-$VERSION.zip"
mkdir -p "$STAGE/.background"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

echo "→ Building Uninstall Espresso"
UNINSTALLER="$STAGE/Uninstall Espresso.app"
quiet osacompile -o "$UNINSTALLER" Installer/Uninstall.applescript
quiet swift scripts/make-icon.swift "$WORK/uninstall.png" uninstall
ICONSET="$WORK/Uninstall.iconset" && mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s "$WORK/uninstall.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$WORK/uninstall.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$UNINSTALLER/Contents/Resources/applet.icns"
rm -f "$UNINSTALLER/Contents/Resources/Assets.car"   # let applet.icns win over the default script icon
plutil -replace CFBundleIdentifier -string "com.studiosinx.Espresso.Uninstaller" "$UNINSTALLER/Contents/Info.plist"
plutil -replace CFBundleName -string "Uninstall Espresso" "$UNINSTALLER/Contents/Info.plist"
plutil -replace NSHumanReadableCopyright -string "Copyright © 2026 Studio SinX. MIT License." "$UNINSTALLER/Contents/Info.plist"
if [[ "$SIGN_IDENTITY" == "-" ]]; then
  quiet codesign --force --deep --sign - "$UNINSTALLER"
else
  # The uninstaller asks Espresso to quit, which needs the Apple Events entitlement.
  quiet codesign --force --deep --options runtime --timestamp \
    --entitlements Installer/Uninstall.entitlements --sign "$SIGN_IDENTITY" "$UNINSTALLER"
fi

echo "→ Drawing the window background"
quiet swift scripts/make-dmg-background.swift "$WORK/bg.png" 1
quiet swift scripts/make-dmg-background.swift "$WORK/bg@2x.png" 2
quiet tiffutil -cathidpicheck "$WORK/bg.png" "$WORK/bg@2x.png" -out "$STAGE/.background/background.tiff"

echo "→ Creating disk image"
# Eject an earlier copy that's still open, so Finder lays out the new one.
for v in "/Volumes/$VOLNAME"*(N); do hdiutil detach -quiet "$v" 2>/dev/null || hdiutil detach -force "$v" 2>/dev/null || true; done
retry hdiutil create -quiet -volname "$VOLNAME" -srcfolder "$STAGE" -fs HFS+ -format UDRW -ov "$WORK/rw.dmg"
MOUNT=$(retry hdiutil attach -noverify -noautoopen "$WORK/rw.dmg" | awk -F'\t' '/\/Volumes\// {print $NF}')

echo "→ Laying out the Finder window"
if ! osascript >/dev/null 2>&1 <<EOF
tell application "Finder"
  tell disk "$(basename "$MOUNT")"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 120, 860, 632}   # 480 pt of content plus a 32 pt title bar (macOS 26 and later)
    set opts to the icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 100
    set text size of opts to 13
    set background picture of opts to file ".background:background.tiff"
    set position of item "Espresso.app" of container window to {170, 190}
    set position of item "Applications" of container window to {490, 190}
    set position of item "Uninstall Espresso.app" of container window to {330, 356}
    close
    open
    update without registering applications
    delay 2
    close
  end tell
end tell
EOF
then
  echo "  ⚠︎ skipped: allow this app to control Finder (Privacy & Security → Automation) for the custom window"
fi

echo "→ Setting volume icon"
# Added after the Finder step, which deletes it while saving the layout.
cp build/AppIcon.icns "$MOUNT/.VolumeIcon.icns"
"$SETFILE" -c icnC "$MOUNT/.VolumeIcon.icns"
"$SETFILE" -a V "$MOUNT/.VolumeIcon.icns"
"$SETFILE" -a C "$MOUNT"

echo "→ Checking signatures"
xattr -cr "$MOUNT/Espresso.app" "$MOUNT/Uninstall Espresso.app"
codesign --verify --deep --strict "$MOUNT/Espresso.app"
codesign --verify --deep --strict "$MOUNT/Uninstall Espresso.app"
sync
# Give Finder up to 15 s to let go of the disk before forcing it.
for i in {1..15}; do hdiutil detach -quiet "$MOUNT" 2>/dev/null && break; sleep 1; done
[[ -d "$MOUNT" ]] && hdiutil detach -force "$MOUNT" 2>/dev/null

echo "→ Compressing"
retry hdiutil convert -quiet "$WORK/rw.dmg" -format UDZO -imagekey zlib-level=9 -o "$DMG"
rm -rf "$WORK"

if [[ "$SIGN_IDENTITY" != "-" ]]; then
  echo "→ Signing the disk image"
  codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
fi
if [[ -n "$NOTARY_PROFILE" ]]; then
  echo "→ Notarizing (usually a few minutes)"
  xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DMG"
fi

echo "→ Setting the .dmg file icon (cosmetic; skipped if no window server)"
osascript -l JavaScript -e "
  ObjC.import('AppKit');
  const img = \$.NSImage.alloc.initWithContentsOfFile('$PWD/build/AppIcon.icns');
  \$.NSWorkspace.sharedWorkspace.setIconForFileOptions(img, '$PWD/$DMG', 0);
" >/dev/null 2>&1 || true

echo "→ Zipping the app for the updater"
ditto -c -k --sequesterRsrc --keepParent "$APP" "build/Espresso-$VERSION.zip"

echo "→ Checksum"
(cd build && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256" && cat "$(basename "$DMG").sha256")

echo "✓ $DMG ($(du -h "$DMG" | cut -f1 | tr -d ' '))"
