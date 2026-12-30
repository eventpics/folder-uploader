#!/bin/bash
# Builds the macOS app for the Mac App Store and uploads it to App Store Connect.
# It appears there under TestFlight; submitting it for review stays a manual step.
#
#   ASC_KEY=/path/AuthKey_XXX.p8 ASC_KEY_ID=... ASC_ISSUER=... TEAM_ID=... tool/release_mac_app_store.sh
#
# Signing for the store needs an API key with the Admin role ("Cloud signing permission error"
# otherwise). Without one: open build/release/mac-app-store.xcarchive and use "Distribute App"
# in Xcode, signed in with the Apple account.
# EXPORT_ONLY=1 leaves the signed .pkg in build/release/mac-app-store instead of uploading it.
# ARCHIVE_ONLY=1 with SIGN_IDENTITY=<certificate hash> only tests the archive, without the account.
set -euo pipefail
cd "$(dirname "$0")/.."

ARCHIVE=build/release/mac-app-store.xcarchive
rm -rf "$ARCHIVE"
mkdir -p build/release

flutter build macos --release --config-only
ARGS=(-workspace macos/Runner.xcworkspace -scheme Runner -configuration Release
  -destination 'generic/platform=macOS' -archivePath "$ARCHIVE" -quiet)

if [ "${ARCHIVE_ONLY:-0}" = 1 ]; then
  xcodebuild archive "${ARGS[@]}" CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="$SIGN_IDENTITY"
else
  AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$ASC_KEY"
    -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER")
  xcodebuild archive "${ARGS[@]}" "${AUTH[@]}" CODE_SIGN_STYLE=Automatic \
    CODE_SIGN_IDENTITY="Apple Development" DEVELOPMENT_TEAM="$TEAM_ID"
fi

# Xcode signs the app again for the store, but not the resource bundles of the plugins. Apple rejects
# their development signature (error 90284). They contain no code, so they need none at all.
APP="$ARCHIVE/Products/Applications/EventPics Folder Uploader.app"
IDENTITY=$(plutil -extract ApplicationProperties.SigningIdentity raw "$ARCHIVE/Info.plist")
for bundle in "$APP"/Contents/Resources/*.bundle; do
  if plutil -extract CFBundleExecutable raw "$bundle/Contents/Info.plist" >/dev/null 2>&1; then
    echo "Contains code and has to be signed: $bundle" >&2
    exit 1
  fi
  rm -rf "$bundle/Contents/_CodeSignature"
done
codesign --force --preserve-metadata=identifier,entitlements,flags --timestamp=none \
  --sign "$IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"
echo "OK: $ARCHIVE"
[ "${ARCHIVE_ONLY:-0}" = 1 ] && exit 0

OPTIONS=$(mktemp)
trap 'rm -f "$OPTIONS"' EXIT
plutil -create xml1 "$OPTIONS"
plutil -insert method -string app-store-connect "$OPTIONS"
DESTINATION=upload
[ "${EXPORT_ONLY:-0}" = 1 ] && DESTINATION=export
plutil -insert destination -string "$DESTINATION" "$OPTIONS"
plutil -insert teamID -string "$TEAM_ID" "$OPTIONS"
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OPTIONS" \
  -exportPath build/release/mac-app-store "${AUTH[@]}"
