#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$SCRIPT_DIR"

VARIANT="${APP_VARIANT:-nightly}"

case "$VARIANT" in
  nightly)
    APP_NAME="Test App Nightly"
    BUNDLE_ID="com.neguyspec.TestApp.nightly"
    DISPLAY_NAME="CFOP Nightly"
    OUT_DIR="$REPO_ROOT/nightly"
    ;;
  stable)
    APP_NAME="Test App"
    BUNDLE_ID="com.neguyspec.TestApp"
    DISPLAY_NAME="CFOP 3D Trainer"
    OUT_DIR="$REPO_ROOT/stable"
    ;;
  *)
    echo "Unknown APP_VARIANT: $VARIANT (use nightly or stable)" >&2
    exit 1
    ;;
esac

IPA_NAME="${APP_NAME}.ipa"
MIN_IOS_VERSION="${MIN_IOS_VERSION:-15.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"

echo "Building $VARIANT IPA in $(pwd)"
echo "Variant: $VARIANT · App: $APP_NAME · Bundle: $BUNDLE_ID"

BUILD_ROOT="$SCRIPT_DIR/output/$VARIANT"
rm -rf "$BUILD_ROOT"
mkdir -p "$BUILD_ROOT/Payload/${APP_NAME}.app"

SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null || true)
SDK_VERSION=$(xcrun --sdk iphoneos --show-sdk-version 2>/dev/null || true)
if [ -z "$SDK_PATH" ]; then
  echo "xcrun not available or Xcode not installed. Exiting." >&2
  exit 1
fi

FRAMEWORKS_PATH="$SDK_PATH/System/Library/Frameworks"
echo "SDK_PATH=$SDK_PATH (iOS SDK ${SDK_VERSION:-unknown})"
echo "Deployment target: iOS ${MIN_IOS_VERSION} (build ${BUILD_NUMBER})"

shopt -s nullglob
SOURCE_FILES=(*.swift)
shopt -u nullglob

if [ "${#SOURCE_FILES[@]}" -eq 0 ]; then
  echo "No .swift sources found in $SCRIPT_DIR" >&2
  exit 1
fi

MAIN_COUNT=$((grep -lE '^[[:space:]]*@main' "${SOURCE_FILES[@]}" || true) | wc -l | tr -d ' ')
if [ "$MAIN_COUNT" -ne 1 ]; then
  echo "Expected exactly one @main entry point, found $MAIN_COUNT" >&2
  exit 1
fi

echo "Compiling ${#SOURCE_FILES[@]} Swift files"

swiftc -sdk "$SDK_PATH" \
       -target "arm64-apple-ios${MIN_IOS_VERSION}" \
       -F "$FRAMEWORKS_PATH" \
       -swift-version 5 \
       -parse-as-library \
       -O \
       -o "$BUILD_ROOT/Payload/${APP_NAME}.app/${APP_NAME}" \
       "${SOURCE_FILES[@]}"

PLIST_SRC=""
if [ -f Info.plist ]; then
  PLIST_SRC="Info.plist"
elif [ -f info.plist ]; then
  PLIST_SRC="info.plist"
else
  echo "Info.plist not found in working directory" >&2
  exit 1
fi

TARGET_PLIST="$BUILD_ROOT/Payload/${APP_NAME}.app/Info.plist"
cp "$PLIST_SRC" "$TARGET_PLIST"
if command -v plutil >/dev/null 2>&1; then
  plutil -replace MinimumOSVersion -string "$MIN_IOS_VERSION" "$TARGET_PLIST"
  plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$TARGET_PLIST"
  plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$TARGET_PLIST"
  plutil -replace CFBundleName -string "$APP_NAME" "$TARGET_PLIST"
  plutil -replace CFBundleDisplayName -string "$DISPLAY_NAME" "$TARGET_PLIST"
  plutil -replace CFBundleExecutable -string "$APP_NAME" "$TARGET_PLIST"
  plutil -lint "$TARGET_PLIST"
else
  echo "plutil unavailable; Info.plist values were not synchronized" >&2
fi

cd "$BUILD_ROOT"
zip -qy1r "$IPA_NAME" Payload
cd "$SCRIPT_DIR"

mkdir -p "$OUT_DIR"
mv "$BUILD_ROOT/$IPA_NAME" "$OUT_DIR/$IPA_NAME"

cd "$OUT_DIR"
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$IPA_NAME" > "$IPA_NAME.sha256"
elif command -v shasum >/dev/null 2>&1; then
  shasum -a 256 "$IPA_NAME" > "$IPA_NAME.sha256"
elif command -v openssl >/dev/null 2>&1; then
  openssl dgst -sha256 "$IPA_NAME" | awk '{print $2 "  '"$IPA_NAME"'"}' > "$IPA_NAME.sha256"
else
  echo "No checksum tool available" >&2
  exit 1
fi
cd "$SCRIPT_DIR"

if command -v unzip >/dev/null 2>&1; then
  unzip -t "$OUT_DIR/$IPA_NAME" >/dev/null
fi

echo "Created $OUT_DIR/$IPA_NAME"
echo "Created $OUT_DIR/$IPA_NAME.sha256"
