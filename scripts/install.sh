#!/bin/zsh
# Builds Espresso and installs it in /Applications (or ~/Applications), replacing a running copy.
set -euo pipefail
cd "$(dirname "$0")/.."

[[ "${SKIP_APP_BUILD:-0}" == 1 ]] || ./scripts/build-app.sh

DEST=/Applications
[[ -w "$DEST" ]] || { DEST=~/Applications; mkdir -p "$DEST"; }
osascript -e 'quit app id "com.studiosinx.Espresso"' 2>/dev/null || true
sleep 1
rm -rf "$DEST/Espresso.app"
ditto build/Espresso.app "$DEST/Espresso.app"
# Forget the build copy, so macOS's login items and privacy lists use the installed app, not this one.
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$LSREGISTER" -u "$PWD/build/Espresso.app" 2>/dev/null || true
"$LSREGISTER" -f "$DEST/Espresso.app"
open "$DEST/Espresso.app"
echo "✓ Installed $DEST/Espresso.app"
