#!/bin/bash
# EasyCrop installer — downloads the newest EasyCrop and puts it in the Applications folder.
# Test overrides: INSTALL_DIR=<folder>  NO_OPEN=1
set -u
say() { printf '%s\n' "$@"; }
fail() { say "" "  ✗ $1" "  $2" ""; exit 1; }
say "" "  Installing EasyCrop… (this takes a few seconds)"
DIR="${INSTALL_DIR:-/Applications}"
if [ ! -w "$DIR" ]; then DIR="$HOME/Applications"; mkdir -p "$DIR" || fail "Error E403: no place to install." "Please send this message to Hasan."; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsSL --retry 3 --max-time 180 "https://github.com/tyrvo/easycrop/releases/latest/download/EasyCrop.zip" -o "$TMP/EasyCrop.zip" \
  || fail "Error E401: the download didn't work." "Check that the Mac is connected to the internet, then paste the line again."
ditto -xk "$TMP/EasyCrop.zip" "$TMP/x" 2>/dev/null && [ -d "$TMP/x/EasyCrop.app" ] \
  || fail "Error E402: the download was damaged." "Please paste the line again."
# Must be signed with Hasan's own certificate (same check the app uses for its updates).
REQ='=identifier "com.tyrvo.easycrop" and certificate root = H"6d51416d5642d0860dcc3965060e84e563512b62"'
codesign --verify --deep --strict -R "$REQ" "$TMP/x/EasyCrop.app" 2>/dev/null \
  || fail "Error E402: the download is damaged or not the real EasyCrop. Nothing was installed." "Please send this message to Hasan."
[ -z "${NO_OPEN:-}" ] && pkill -x EasyCrop 2>/dev/null && sleep 1
if [ -d "$DIR/EasyCrop.app" ]; then mv "$DIR/EasyCrop.app" "$TMP/old.app" || fail "Error E403: the old EasyCrop couldn't be replaced." "Quit EasyCrop and paste the line again."; fi
if ! mv "$TMP/x/EasyCrop.app" "$DIR/EasyCrop.app"; then
  [ -d "$TMP/old.app" ] && mv "$TMP/old.app" "$DIR/EasyCrop.app"
  fail "Error E403: EasyCrop couldn't be put in $DIR." "Please send this message to Hasan."
fi
xattr -dr com.apple.quarantine "$DIR/EasyCrop.app" 2>/dev/null
[ -z "${NO_OPEN:-}" ] && open "$DIR/EasyCrop.app"
say "" "  ✓ Done! EasyCrop is installed and is opening now." "    Next time, find it in Launchpad or in the Applications folder." "    You can close this Terminal window." ""
