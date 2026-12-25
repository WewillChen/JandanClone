#!/usr/bin/env bash
set -euo pipefail

# Build JandanClone.ipa on macOS with Xcode 27.3
# Usage:
#   ./scripts/build_ipa.sh --unsigned                 # Build unsigned ARM64 IPA (for AltStore / Sideloadly / TrollStore)
#   ./scripts/build_ipa.sh --team <APPLE_TEAM_ID>     # Build signed development IPA via xcodebuild archive + exportArchive

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
SCHEME="JandanClone"
PROJECT="$PROJECT_DIR/JandanClone.xcodeproj"

MODE="unsigned"
TEAM_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --unsigned)
      MODE="unsigned"
      shift
      ;;
    --team)
      MODE="signed"
      TEAM_ID="${2:-}"
      if [[ -z "$TEAM_ID" ]]; then
        echo "Error: --team requires your Apple Developer Team ID." >&2
        exit 1
      fi
      shift 2
      ;;
    -h|--help)
      echo "Usage:"
      echo "  $0 --unsigned               Build unsigned ARM64 IPA (no Apple signing required)"
      echo "  $0 --team <TEAM_ID>         Build signed IPA using Xcode Automatic Signing"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: Building an iOS .ipa requires macOS with Xcode 27.3 installed." >&2
  exit 1
fi

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

if [[ "$MODE" == "unsigned" ]]; then
  echo "==> Building unsigned ARM64 JandanClone.app..."
  xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration Release \
    -sdk iphoneos \
    -destination "generic/platform=iOS" \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    clean build

  APP_PATH="$BUILD_DIR/DerivedData/Build/Products/Release-iphoneos/JandanClone.app"
  if [[ ! -d "$APP_PATH" ]]; then
    echo "Error: Built .app not found at $APP_PATH" >&2
    exit 1
  fi

  mkdir -p "$BUILD_DIR/Payload"
  cp -R "$APP_PATH" "$BUILD_DIR/Payload/"
  (cd "$BUILD_DIR" && zip -qry "$BUILD_DIR/JandanClone-unsigned.ipa" Payload)
  echo "==> Done: $BUILD_DIR/JandanClone-unsigned.ipa"
else
  echo "==> Archiving signed JandanClone.xcarchive (Team: $TEAM_ID)..."
  ARCHIVE_PATH="$BUILD_DIR/JandanClone.xcarchive"
  EXPORT_PATH="$BUILD_DIR/export"
  TMP_EXPORT_PLIST="$BUILD_DIR/ExportOptions.plist"

  cp "$SCRIPT_DIR/ExportOptions.plist" "$TMP_EXPORT_PLIST"
  /usr/libexec/PlistBuddy -c "Add :teamID string $TEAM_ID" "$TMP_EXPORT_PLIST" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Set :teamID $TEAM_ID" "$TMP_EXPORT_PLIST"

  xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration Release \
    -sdk iphoneos \
    -destination "generic/platform=iOS" \
    -archivePath "$ARCHIVE_PATH" \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    -allowProvisioningUpdates \
    clean archive

  echo "==> Exporting signed .ipa..."
  xcodebuild \
    -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportPath "$EXPORT_PATH" \
    -exportOptionsPlist "$TMP_EXPORT_PLIST" \
    -allowProvisioningUpdates

  echo "==> Done: $EXPORT_PATH/JandanClone.ipa"
fi
