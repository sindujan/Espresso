#!/bin/zsh
# Builds build/Espresso.app: a universal (Apple silicon + Intel) release build, ad-hoc signed.
# Works with full Xcode or with only the Xcode Command Line Tools.
#
# Environment:
#   ARCHS="arm64 x86_64"   architectures to build (default: both)
#   BUILD_NUMBER=<n>       CFBundleVersion (default: number of commits, so it always increases)
#   SIGN_IDENTITY="-"      codesign identity; "-" is ad-hoc. Set to a "Developer ID Application: …" identity to sign for notarization.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/toolchain.sh

ARCHS=(${=ARCHS:-arm64 x86_64})
ARCH_FLAGS=()
for a in $ARCHS; do ARCH_FLAGS+=(--arch $a); done

echo "→ Building release binary (${ARCHS[*]})"
swift build -c release --product Espresso $ARCH_FLAGS 2>&1 | grep -vE "\[[0-9]+ ?/ ?[0-9]+\]|^Building for|libswiftCompatibilityPacks|search path .* not found|^\[0;36m|^ *\|" || true
BIN="$(swift build -c release $ARCH_FLAGS --show-bin-path)/Espresso"
[[ -x "$BIN" ]] || { echo "✗ Build failed"; exit 1; }
echo "  architectures: $(lipo -archs "$BIN")"

echo "→ Making icon"
ICONSET=build/AppIcon.iconset
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
[[ -f Resources/icon_1024.png ]] || swift scripts/make-icon.swift Resources/icon_1024.png
for s in 16 32 128 256 512; do
  sips -z $s $s Resources/icon_1024.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) Resources/icon_1024.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o build/AppIcon.icns

echo "→ Assembling bundle"
APP=build/Espresso.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Espresso"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp LICENSE "$APP/Contents/Resources/LICENSE.txt"

# Sparkle (automatic updates). SwiftPM downloads it and checks it against the checksum in Sparkle's Package.swift.
SPARKLE=.build/artifacts/sparkle/Sparkle/Sparkle.xcframework/macos-arm64_x86_64/Sparkle.framework
[[ -d "$SPARKLE" ]] || { echo "✗ Sparkle.framework not found at $SPARKLE"; exit 1; }
mkdir -p "$APP/Contents/Frameworks"
ditto "$SPARKLE" "$APP/Contents/Frameworks/Sparkle.framework"
cp .build/artifacts/sparkle/Sparkle/LICENSE "$APP/Contents/Resources/Sparkle-LICENSE.txt"   # MIT: its notice ships with it

# SwiftPM adds the toolchain's own library folder (for example …/CommandLineTools/usr/lib/swift-6.2/macosx) to the
# app's library search path, ahead of Contents/Frameworks. Espresso has no library validation (it's ad-hoc signed,
# without the hardened runtime), so a Sparkle.framework put in that folder would be loaded instead of the bundled one.
# Keep only /usr/lib/swift and paths inside the app (@executable_path, @loader_path), and fail if anything else is left.
EXE="$APP/Contents/MacOS/Espresso"
rpaths() { otool -arch all -l "$EXE" | awk '/cmd LC_RPATH/ { getline; getline; print $2 }' | sort -u; }
rpaths | while read -r p; do
  [[ "$p" == @* || "$p" == /usr/lib/swift ]] || install_name_tool -delete_rpath "$p" "$EXE" 2>/dev/null
done
LEFT=$(rpaths | grep -vE '^(@|/usr/lib/swift$)' || true)
[[ -z "$LEFT" ]] || { echo "✗ Library search path outside the app: $LEFT"; exit 1; }

# The version lives in one place: the VERSION file (Semantic Versioning, e.g. 1.2.0 or 1.3.0-beta.1).
# macOS allows only digits and dots in CFBundleShortVersionString, so a pre-release suffix is dropped there.
VERSION=$(tr -d '[:space:]' < VERSION)
SHORT_VERSION=${VERSION%%-*}
BUILD_NUMBER=${BUILD_NUMBER:-$(git rev-list --count HEAD 2>/dev/null || echo 1)}
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $SHORT_VERSION" -c "Set :CFBundleVersion $BUILD_NUMBER" "$APP/Contents/Info.plist"
echo "→ Version $VERSION (build $BUILD_NUMBER)"

SIGN_IDENTITY=${SIGN_IDENTITY:--}
if [[ "$SIGN_IDENTITY" == "-" ]]; then
  echo "→ Signing (ad-hoc)"
  SIGN_FLAGS=(--force --sign -)
else
  echo "→ Signing with $SIGN_IDENTITY (hardened runtime)"
  SIGN_FLAGS=(--force --options runtime --timestamp --sign "$SIGN_IDENTITY")
fi
# Inside out, as Sparkle's documentation describes: its helpers, the framework, then the app.
B="$APP/Contents/Frameworks/Sparkle.framework/Versions/B"
codesign $SIGN_FLAGS "$B/XPCServices/Installer.xpc" 2>/dev/null
codesign $SIGN_FLAGS --preserve-metadata=entitlements "$B/XPCServices/Downloader.xpc" 2>/dev/null
codesign $SIGN_FLAGS "$B/Autoupdate" 2>/dev/null
codesign $SIGN_FLAGS "$B/Updater.app" 2>/dev/null
codesign $SIGN_FLAGS "$APP/Contents/Frameworks/Sparkle.framework" 2>/dev/null
codesign $SIGN_FLAGS "$APP" 2>/dev/null
codesign --verify --deep --strict "$APP" || { echo "✗ Signature check failed"; exit 1; }
echo "✓ $APP"
