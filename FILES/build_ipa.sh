#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$SCRIPT_DIR"

echo "Starting build_ipa.sh in $(pwd)"
echo "Repo root is $REPO_ROOT"

APP_NAME="Test App"
IPA_NAME="${APP_NAME}.ipa"

# Built against the newest installed iOS SDK, so the binary runs on iOS 27+
# while still supporting older devices. Set MIN_IOS_VERSION=27.0 in CodeMagic
# (or in your shell) if you want to require iOS 27+ instead.
MIN_IOS_VERSION="${MIN_IOS_VERSION:-15.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"

rm -rf output
mkdir -p "output/Payload/${APP_NAME}.app"

SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null || true)
SDK_VERSION=$(xcrun --sdk iphoneos --show-sdk-version 2>/dev/null || true)
if [ -z "$SDK_PATH" ]; then
  echo "xcrun not available or Xcode not installed. Exiting." >&2
  exit 1
fi

FRAMEWORKS_PATH="$SDK_PATH/System/Library/Frameworks"
echo "SDK_PATH=$SDK_PATH (iOS SDK ${SDK_VERSION:-unknown})"
echo "Deployment target: iOS ${MIN_IOS_VERSION} (build ${BUILD_NUMBER})"

# Compile every Swift source in FILES, not just the @main entry point.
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

echo "Compiling ${#SOURCE_FILES[@]} Swift files:"
printf '  %s\n' "${SOURCE_FILES[@]}"

swiftc -sdk "$SDK_PATH" \
       -target "arm64-apple-ios${MIN_IOS_VERSION}" \
       -F "$FRAMEWORKS_PATH" \
       -swift-version 5 \
       -parse-as-library \
       -O \
       -o "output/Payload/${APP_NAME}.app/${APP_NAME}" \
       "${SOURCE_FILES[@]}"

# Copy Info.plist and keep its deployment version/build number in sync with the binary.
PLIST_SRC=""
if [ -f Info.plist ]; then
  PLIST_SRC="Info.plist"
elif [ -f info.plist ]; then
  PLIST_SRC="info.plist"
else
  echo "Info.plist not found in working directory" >&2
  exit 1
fi

TARGET_PLIST="output/Payload/${APP_NAME}.app/Info.plist"
cp "$PLIST_SRC" "$TARGET_PLIST"
if command -v plutil >/dev/null 2>&1; then
  plutil -replace MinimumOSVersion -string "$MIN_IOS_VERSION" "$TARGET_PLIST"
  plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$TARGET_PLIST"
  plutil -lint "$TARGET_PLIST"
else
  echo "plutil unavailable; Info.plist values were not synchronized" >&2
fi

# Package IPA
cd output
zip -qy1r "$IPA_NAME" Payload
cd ..

# Move IPA to script directory
if [ -f output/"$IPA_NAME" ]; then
  mv output/"$IPA_NAME" "$IPA_NAME"
  echo "Created $SCRIPT_DIR/$IPA_NAME"
else
  echo "IPA not found after zipping" >&2
  exit 1
fi

# Create checksum
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$IPA_NAME" > "$IPA_NAME".sha256
elif command -v shasum >/dev/null 2>&1; then
  shasum -a 256 "$IPA_NAME" > "$IPA_NAME".sha256
elif command -v openssl >/dev/null 2>&1; then
  openssl dgst -sha256 "$IPA_NAME" | awk '{print $2 "  '"$IPA_NAME"'"}' > "$IPA_NAME".sha256
else
  echo "No checksum tool available" >&2
  exit 1
fi

echo "Created checksum file: $IPA_NAME.sha256"

# Copy to repo root
cp "$IPA_NAME" "$REPO_ROOT/$IPA_NAME" || true
cp "$IPA_NAME.sha256" "$REPO_ROOT/$IPA_NAME.sha256" || true

# Validate IPA
if command -v unzip >/dev/null 2>&1; then
  unzip -t "$IPA_NAME"
else
  echo "unzip not installed; skipping IPA validation" >&2
fi

echo "Build finished. Files in script dir:"
ls -la

echo "Repo root listing:"
ls -la "$REPO_ROOT" || true

exit 0
