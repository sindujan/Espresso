#!/bin/zsh
# Writes the release page text for a version to stdout: the app icon and a one-line description (so people can
# see what they're downloading), that version's section of CHANGELOG.md, then install steps and the checksum.
#   ./scripts/release-notes.sh 1.2.1 > build/notes.md
# Also writes build/changes.md (the changelog section alone), which make-appcast.sh shows in the update window.
# Needs build/Espresso-<version>.dmg.sha256 (from build-dmg.sh).
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=${1:-$(tr -d '[:space:]' < VERSION)}
REPO=${REPO:-sindujan/Espresso}
SUM=build/Espresso-$VERSION.dmg.sha256
[[ -f $SUM ]] || { echo "✗ $SUM not found: run ./scripts/build-dmg.sh first" >&2; exit 1; }

awk -v v="$VERSION" '
  $0 ~ "^## \\[" v "\\]" { on = 1; next }
  on && /^## \[/ { exit }
  on && /^\[[^]]+\]: / { exit }
  on { print }
' CHANGELOG.md > build/changes.md
[[ -s build/changes.md ]] || { echo "✗ No section for $VERSION in CHANGELOG.md" >&2; exit 1; }

# The icon comes from this version's tag, so an old release page keeps showing the icon it shipped with.
cat <<HEADER
<p align="center"><img src="https://raw.githubusercontent.com/$REPO/v$VERSION/Resources/icon_1024.png" width="128" height="128" alt="Espresso app icon: a coffee cup"></p>
<p align="center"><b>Espresso $VERSION</b> keeps your Mac awake and unlocked while it's on.<br>Free and open source, for macOS 14 or later. Made by Sindujan De Silva, Studio SinX.</p>

HEADER
cat build/changes.md
cat <<FOOTER

### Install
Already on 1.2.0 or later? Espresso updates itself: right-click the cup, open the **⋯** menu and choose **Check for Updates…**, or wait for the daily check.

New install, or on 1.1.0 or earlier: download **Espresso-$VERSION.dmg**, open it and drag Espresso to Applications. Espresso isn't notarized yet, so the first time you open it macOS will block it. See [Installing Espresso](https://github.com/$REPO/blob/main/docs/INSTALL.md) for the one-time steps.

SHA-256: \`$(cut -d' ' -f1 "$SUM")\`
FOOTER
