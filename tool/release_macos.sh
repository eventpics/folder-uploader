#!/bin/bash
# Builds, signs, notarizes and packs the macOS app, then checks the packed ZIP the way a
# downloading Mac would. The ZIP is only left in build/release when every check passes.
#
# Needs a "Developer ID Application" certificate in the keychain and an App Store Connect API key:
#   NOTARY_KEY=/path/AuthKey_XXX.p8 NOTARY_KEY_ID=... NOTARY_ISSUER=... tool/release_macos.sh
#
# SIGN_IDENTITY overrides the certificate. SKIP_NOTARIZATION=1 only tests signing (ZIP is not for release).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(sed -nE 's/^version: ([0-9.]+).*/\1/p' pubspec.yaml)
APP_NAME="EventPics Folder Uploader.app"
OUT=build/release
ZIP="$OUT/EventPics-Folder-Uploader-macOS-v$VERSION.zip"
IDENTITY="${SIGN_IDENTITY:-Developer ID Application}"
SKIP="${SKIP_NOTARIZATION:-0}"

if ! security find-identity -v -p codesigning | grep -qF "$IDENTITY"; then
  echo "No certificate matching '$IDENTITY' in the keychain." >&2
  exit 1
fi

[ "${SKIP_BUILD:-0}" = 1 ] || flutter build macos --release

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/$APP_NAME"
ditto "build/macos/Build/Products/Release/$APP_NAME" "$APP"

TIMESTAMP=--timestamp
[ "$SKIP" = 1 ] && TIMESTAMP=--timestamp=none
# Inside out: a framework that is signed after the app breaks the app's seal.
find "$APP/Contents/Frameworks" -mindepth 1 -maxdepth 1 \( -name '*.framework' -o -name '*.dylib' \) -print0 |
  while IFS= read -r -d '' item; do
    codesign --force --options runtime $TIMESTAMP --sign "$IDENTITY" "$item"
  done
codesign --force --options runtime $TIMESTAMP \
  --entitlements macos/Runner/Release.entitlements --sign "$IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"

mkdir -p "$OUT"
rm -f "$ZIP"
if [ "$SKIP" != 1 ]; then
  ditto -c -k --keepParent "$APP" "$WORK/notarize.zip"
  xcrun notarytool submit "$WORK/notarize.zip" --wait --timeout 30m \
    --key "$NOTARY_KEY" --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER" | tee "$WORK/notary.log"
  grep -q "status: Accepted" "$WORK/notary.log"
  xcrun stapler staple "$APP"
fi

# ditto keeps the symlinks inside the frameworks. Other ZIP tools can break the signature.
ditto -c -k --keepParent "$APP" "$WORK/release.zip"
ditto -x -k "$WORK/release.zip" "$WORK/check"
codesign --verify --deep --strict "$WORK/check/$APP_NAME"
if [ "$SKIP" != 1 ]; then
  xcrun stapler validate "$WORK/check/$APP_NAME"
  spctl --assess --type execute --verbose=2 "$WORK/check/$APP_NAME"
fi
mv "$WORK/release.zip" "$ZIP"
echo "OK: $ZIP"
