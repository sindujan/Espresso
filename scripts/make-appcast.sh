#!/bin/zsh
# Writes build/appcast.xml, the update feed that Espresso's built-in updater (Sparkle) reads, for
# build/Espresso-<version>.zip, and signs the update with the maintainer's private EdDSA key.
# Run after build-dmg.sh. Each GitHub release publishes appcast.xml next to the zip, and Espresso reads
# https://github.com/<repo>/releases/latest/download/appcast.xml.
#
# Environment:
#   SPARKLE_PRIVATE_KEY   the private key (the release workflow's secret). If empty, the key is read from this
#                         Mac's keychain (account com.studiosinx.Espresso), where scripts/generate_keys put it.
#   NOTES=<file.md>       release notes to show in the update window (optional)
#   GITHUB_REPOSITORY     owner/name for the download links (default sindujan/Espresso)
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(tr -d '[:space:]' < VERSION)
REPO=${GITHUB_REPOSITORY:-sindujan/Espresso}
ZIP=build/Espresso-$VERSION.zip
TOOLS=.build/artifacts/sparkle/Sparkle/bin
[[ -f "$ZIP" ]] || { echo "✗ $ZIP not found: run scripts/build-dmg.sh first"; exit 1; }
[[ -x "$TOOLS/generate_appcast" ]] || { echo "✗ Sparkle's tools not found: run scripts/build-app.sh first"; exit 1; }

echo "→ Writing the update feed"
WORK=build/appcast-work
rm -rf "$WORK" build/appcast.xml
mkdir -p "$WORK"
cp "$ZIP" "$WORK/"
[[ -n "${NOTES:-}" && -f "$NOTES" ]] && cp "$NOTES" "$WORK/Espresso-$VERSION.md"

ARGS=(
  --download-url-prefix "https://github.com/$REPO/releases/download/v$VERSION/"
  --full-release-notes-url "https://github.com/$REPO/releases/tag/v$VERSION"
  --link "https://github.com/$REPO"
  --embed-release-notes
  --maximum-versions 1
)
if [[ -n "${SPARKLE_PRIVATE_KEY:-}" ]]; then
  print -rn -- "$SPARKLE_PRIVATE_KEY" | "$TOOLS/generate_appcast" --ed-key-file - $ARGS "$WORK" >/dev/null
else
  "$TOOLS/generate_appcast" --account com.studiosinx.Espresso $ARGS "$WORK" >/dev/null
fi
mv "$WORK/appcast.xml" build/appcast.xml
rm -rf "$WORK"

grep -q 'sparkle:edSignature=' build/appcast.xml || { echo "✗ The update isn't signed"; exit 1; }
echo "✓ build/appcast.xml"
