#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

VARIANT="${APP_VARIANT:-nightly}"
CONFIGURATION="${APP_CONFIGURATION:-release}"
MIN_IOS_VERSION="${MIN_IOS_VERSION:-15.0}"
BUILD_NUMBER="${BUILD_NUMBER:-${CM_BUILD:-1}}"
APP_VERSION="${APP_VERSION:-}"
OUTPUT_ROOT="${IPA_OUTPUT_DIR:-$REPO_ROOT}"
CLEAN=0
VERIFY_ONLY=0
SIGN=0

usage() {
  cat <<'EOF'
cubething app IPA builder

Usage:
  bash FILES/build_ipa.sh [options]

Options:
  -v, --variant NAME      nightly, stable, or all (default: nightly)
  -c, --configuration N   release or debug (default: release)
  -b, --build-number N    CFBundleVersion (default: CM_BUILD or 1)
      --app-version V     CFBundleShortVersionString (default: tag or 1.0)
      --min-ios V         Minimum iOS version (default: 15.0)
  -o, --output-dir DIR    Artifact root (default: repository root)
      --sign              Codesign with CODE_SIGN_IDENTITY and optional profile
      --clean             Remove old artifacts before building
      --verify            Verify existing artifacts instead of building
  -h, --help              Show this help

Environment:
  APP_VARIANT, APP_CONFIGURATION, MIN_IOS_VERSION, BUILD_NUMBER,
  APP_VERSION, IPA_OUTPUT_DIR, CODE_SIGN_IDENTITY, PROVISIONING_PROFILE,
  EXTRA_SWIFT_FLAGS
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -v|--variant)
      VARIANT="${2:-}"
      shift 2
      ;;
    -c|--configuration)
      CONFIGURATION="${2:-}"
      shift 2
      ;;
    -b|--build-number)
      BUILD_NUMBER="${2:-}"
      shift 2
      ;;
    --app-version)
      APP_VERSION="${2:-}"
      shift 2
      ;;
    --min-ios)
      MIN_IOS_VERSION="${2:-}"
      shift 2
      ;;
    -o|--output-dir)
      OUTPUT_ROOT="${2:-}"
      shift 2
      ;;
    --sign)
      SIGN=1
      shift
      ;;
    --clean)
      CLEAN=1
      shift
      ;;
    --verify)
      VERIFY_ONLY=1
      shift
      ;;
    --nightly)
      VARIANT="nightly"
      shift
      ;;
    --stable)
      VARIANT="stable"
      shift
      ;;
    --all)
      VARIANT="all"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'ERROR: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$CONFIGURATION" in
  release|debug) ;;
  *) printf 'ERROR: configuration must be release or debug\n' >&2; exit 2 ;;
esac

case "$VARIANT" in
  nightly|stable|all) ;;
  *) printf 'ERROR: variant must be nightly, stable, or all\n' >&2; exit 2 ;;
esac

if [ "$VARIANT" = "all" ]; then
  VARIANTS=(nightly stable)
else
  VARIANTS=("$VARIANT")
fi

if [ -z "$APP_VERSION" ]; then
  APP_VERSION="1.0"
  if git -C "$REPO_ROOT" describe --tags --exact-match >/dev/null 2>&1; then
    APP_VERSION="$(git -C "$REPO_ROOT" describe --tags --exact-match | sed 's/^v//')"
  fi
fi

if [ -z "$BUILD_NUMBER" ]; then
  BUILD_NUMBER="1"
fi

GIT_SHA="$(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || printf 'unknown')"
BUILD_DATE="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

if [ -t 1 ]; then
  C_RESET="$(printf '\033[0m')"
  C_BLUE="$(printf '\033[0;34m')"
  C_GREEN="$(printf '\033[0;32m')"
  C_YELLOW="$(printf '\033[0;33m')"
  C_RED="$(printf '\033[0;31m')"
else
  C_RESET=""
  C_BLUE=""
  C_GREEN=""
  C_YELLOW=""
  C_RED=""
fi

log() { printf '%s[%s]%s %s\n' "$C_BLUE" "$(date -u +%H:%M:%S)" "$C_RESET" "$*"; }
ok() { printf '%s  OK%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%s  !!%s %s\n' "$C_YELLOW" "$C_RESET" "$*"; }
die() { printf '%sERROR%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

MIN_IOS_MAJOR="${MIN_IOS_VERSION%%.*}"
case "$MIN_IOS_MAJOR" in
  ''|*[!0-9]*) die "MIN_IOS_VERSION must be a number like 15.0" ;;
esac
if [ "$MIN_IOS_MAJOR" -lt 15 ]; then
  die "iOS ${MIN_IOS_VERSION} is not supported; minimum is 15.0"
fi

for tool in xcrun swiftc plutil zip unzip; do
  command -v "$tool" >/dev/null 2>&1 || die "missing required tool: $tool"
done

if xcrun --sdk iphoneos --find swiftc >/dev/null 2>&1; then
  SWIFTC=(xcrun --sdk iphoneos swiftc)
else
  SWIFTC=(swiftc)
fi

SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null || true)"
SDK_VERSION="$(xcrun --sdk iphoneos --show-sdk-version 2>/dev/null || printf 'unknown')"
SDK_MAJOR="${SDK_VERSION%%.*}"
case "$SDK_MAJOR" in
  ''|*[!0-9]*) warn "Could not read iOS SDK major version; using the installed SDK" ;;
  *) log "Building with iOS SDK ${SDK_VERSION} (deployment target iOS ${MIN_IOS_VERSION}+)" ;;
esac
if [ -z "$SDK_PATH" ]; then
  die "xcrun could not find the iphoneos SDK; run this on macOS with Xcode installed"
fi
FRAMEWORKS_PATH="$SDK_PATH/System/Library/Frameworks"
SWIFT_VERSION="$(swiftc --version 2>&1 | head -1)"

STOCKFISH_SOURCE="$SCRIPT_DIR/Stockfish/src"
STOCKFISH_NET_NAME="nn-5af11540bbfe.nnue"
STOCKFISH_NET_PARTS=(
  "$SCRIPT_DIR/Stockfish/net/nn-5af11540bbfe.nnue.part00"
)
STOCKFISH_OBJECTS=()
STOCKFISH_EXPECTED_NET_SHA="5af11540bbfefcb54e38c5dd000cab4b469dfa7599a1d55be5d2722c20a8929b"
MAIA_MODEL="$SCRIPT_DIR/Models/Maia2Rapid.mlmodel"
MAIA_MODEL_NAME="Maia2Rapid"
MAIA_MODEL_EXPECTED_SHA="a4631e9d0230a6a2c8d9dc5b796072fbef44155b5d5b00b17c06cbc56988cd1a"

shopt -s nullglob
SOURCE_FILES=("$SCRIPT_DIR"/*.swift)
shopt -u nullglob
if [ "${#SOURCE_FILES[@]}" -eq 0 ]; then
  die "no Swift sources found in $SCRIPT_DIR"
fi

MAIN_COUNT=0
MAIN_FILE=""
for source in "${SOURCE_FILES[@]}"; do
  if grep -qE '^[[:space:]]*@main' "$source"; then
    MAIN_COUNT=$((MAIN_COUNT + 1))
    MAIN_FILE="$source"
  fi
done
if [ "$MAIN_COUNT" -ne 1 ]; then
  die "expected exactly one @main entry point, found $MAIN_COUNT"
fi

PLIST_SRC=""
if [ -f "$SCRIPT_DIR/Info.plist" ]; then
  PLIST_SRC="$SCRIPT_DIR/Info.plist"
elif [ -f "$SCRIPT_DIR/info.plist" ]; then
  PLIST_SRC="$SCRIPT_DIR/info.plist"
else
  die "Info.plist not found in $SCRIPT_DIR"
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/cfop-build.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
STAGE_ROOT="$TMP_DIR/stage"
mkdir -p "$STAGE_ROOT"

log "SDK iOS $SDK_VERSION · Swift $SWIFT_VERSION"
log "Sources ${#SOURCE_FILES[@]} files · entry $(basename "$MAIN_FILE")"
log "Version $APP_VERSION ($BUILD_NUMBER) · $CONFIGURATION · iOS $MIN_IOS_VERSION+"

VALIDATOR_SOURCE="$REPO_ROOT/Tools/ValidateAlgorithms.swift"
if [ -f "$VALIDATOR_SOURCE" ] \
   && [ -f "$SCRIPT_DIR/rahh.swift" ]; then
  log "Parsing curriculum sources with the iOS SDK"
  "${SWIFTC[@]}" -parse \
    "$SCRIPT_DIR/rahh.swift" \
    "$VALIDATOR_SOURCE" || die "curriculum parse failed"
  ok "Curriculum sources parsed"

  if grep -q '^import UIKit' "$SCRIPT_DIR/rahh.swift"; then
    warn "Curriculum validator skipped: merged UI sources need the iOS SDK to compile"
  else
    log "Validating curriculum"
    swiftc \
      "$SCRIPT_DIR/rahh.swift" \
      "$VALIDATOR_SOURCE" \
      -o "$STAGE_ROOT/validate-algorithms"
    "$STAGE_ROOT/validate-algorithms"
    ok "Curriculum validation passed"
  fi
else
  warn "Curriculum validator unavailable; skipping"
fi

hash_for() {
  local file="$1"
  local hash=""
  if command -v sha256sum >/dev/null 2>&1; then
    hash="$(sha256sum "$file" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    hash="$(shasum -a 256 "$file" | awk '{print $1}')"
  elif command -v openssl >/dev/null 2>&1; then
    hash="$(openssl dgst -sha256 "$file" | awk '{print $NF}')"
  else
    die "no SHA-256 tool available"
  fi
  printf '%s' "$hash"
}

checksum_for() {
  local file="$1"
  local hash
  hash="$(hash_for "$file")"
  printf '%s  %s\n' "$hash" "$(basename "$file")" > "$file.sha256"
  printf '%s' "$hash"
}

build_stockfish_objects() {
  local build_dir="$TMP_DIR/stockfish-build"
  local object_dir="$TMP_DIR/stockfish-objects"
  local compiler
  local actual_sha
  local -a flags sources

  [ -d "$STOCKFISH_SOURCE" ] || die "Stockfish source is missing: $STOCKFISH_SOURCE"
  for part in "${STOCKFISH_NET_PARTS[@]}"; do
    [ -f "$part" ] || die "Stockfish network shard is missing: $part"
  done

  compiler="$(xcrun --sdk iphoneos --find clang++ 2>/dev/null || command -v clang++ || true)"
  [ -n "$compiler" ] || die "clang++ is required to build the local Stockfish engine"

  rm -rf "$build_dir" "$object_dir"
  mkdir -p "$build_dir" "$object_dir"
  cp -R "$STOCKFISH_SOURCE/." "$build_dir/"
  cat "${STOCKFISH_NET_PARTS[@]}" > "$build_dir/$STOCKFISH_NET_NAME"

  actual_sha="$(hash_for "$build_dir/$STOCKFISH_NET_NAME")"
  [ "$actual_sha" = "$STOCKFISH_EXPECTED_NET_SHA" ] \
    || die "Stockfish network checksum mismatch: $actual_sha"

  flags=(
    -arch arm64
    -isysroot "$SDK_PATH"
    -miphoneos-version-min="$MIN_IOS_VERSION"
    -stdlib=libc++
    -std=c++17
    -O2
    -DNDEBUG
    -DUSE_POPCNT
    -DUSE_NEON
    -fno-exceptions
  )

  sources=(
    benchmark.cpp
    bitbase.cpp
    bitboard.cpp
    endgame.cpp
    evaluate.cpp
    material.cpp
    misc.cpp
    movegen.cpp
    movepick.cpp
    pawns.cpp
    position.cpp
    psqt.cpp
    search.cpp
    thread.cpp
    timeman.cpp
    tt.cpp
    uci.cpp
    ucioption.cpp
    tune.cpp
    syzygy/tbprobe.cpp
    nnue/evaluate_nnue.cpp
    nnue/features/half_ka_v2_hm.cpp
    StockfishBridge.cpp
  )

  log "Compiling local Stockfish ($(printf '%s' "$compiler"))"
  for source in "${sources[@]}"; do
    local object="$object_dir/$(printf '%s' "$source" | tr '/' '_' | sed 's/\.cpp$/.o/')"
    (cd "$build_dir" && "$compiler" "${flags[@]}" -I. -I.. -c "$source" -o "$object") \
      || die "Stockfish compile failed: $source"
    STOCKFISH_OBJECTS+=("$object")
  done
  ok "Compiled local Stockfish with embedded NNUE"
}

compile_maia_model() {
  local app_dir="$1"
  local build_dir="$TMP_DIR/maia-build"
  local compiled="$build_dir/$MAIA_MODEL_NAME.mlmodelc"
  local actual_sha

  [ -f "$MAIA_MODEL" ] || die "Maia model is missing: $MAIA_MODEL"
  actual_sha="$(hash_for "$MAIA_MODEL")"
  [ "$actual_sha" = "$MAIA_MODEL_EXPECTED_SHA" ] \
    || die "Maia model checksum mismatch: $actual_sha"

  rm -rf "$build_dir"
  mkdir -p "$build_dir"
  log "Compiling bundled Maia-2 CoreML model"
  xcrun coremlc compile "$MAIA_MODEL" "$build_dir" \
    || die "CoreML compilation failed for $MAIA_MODEL"
  [ -d "$compiled" ] || die "coremlc did not produce $MAIA_MODEL_NAME.mlmodelc"

  rm -rf "$app_dir/$MAIA_MODEL_NAME.mlmodelc"
  cp -R "$compiled" "$app_dir/$MAIA_MODEL_NAME.mlmodelc"
  ok "Bundled offline Maia-2 rapid model"
}

file_size() {
  if stat -f%z "$1" >/dev/null 2>&1; then
    stat -f%z "$1"
  else
    stat -c%s "$1"
  fi
}

variant_config() {
  case "$1" in
    nightly)
      VARIANT_NAME="nightly"
      APP_NAME="cubething app"
      BUNDLE_ID="com.neguyspec.cubethingapp.nightly"
      DISPLAY_NAME="cubething app"
      OUT_SUBDIR="nightly"
      ;;
    stable)
      VARIANT_NAME="stable"
      APP_NAME="cubething app"
      BUNDLE_ID="com.neguyspec.cubethingapp"
      DISPLAY_NAME="cubething app"
      OUT_SUBDIR="stable"
      ;;
    *)
      die "unknown variant: $1"
      ;;
  esac
  IPA_NAME="cubething${GIT_SHA}.ipa"
  OUT_DIR="$OUTPUT_ROOT/$OUT_SUBDIR"
  IPA_PATH="$OUT_DIR/$IPA_NAME"
}

copy_sideload_helpers() {
  local out="$1"
  local helper
  for helper in Sideload-Setup.cmd Sideload-Setup.ps1 SIDELOAD.md; do
    if [ -f "$REPO_ROOT/$helper" ]; then
      cp "$REPO_ROOT/$helper" "$out/$helper"
    fi
  done
  if [ -f "$REPO_ROOT/scripts/sideload-setup.sh" ]; then
    cp "$REPO_ROOT/scripts/sideload-setup.sh" "$out/sideload-setup.sh"
    chmod +x "$out/sideload-setup.sh" 2>/dev/null || true
  fi
  if [ -f "$REPO_ROOT/Sideloader/package.sh" ]; then
    if bash "$REPO_ROOT/Sideloader/package.sh" "$out" >/dev/null 2>&1; then
      ok "Bundled $out/cubething-sideloader.zip"
    else
      warn "Could not package the bundled sideloader"
    fi
  fi
}

verify_ipa() {
  local ipa="$1"
  local app="$2"
  local bundle="$3"
  local scratch="$4"
  local actual
  local icon
  local listing

  [ -f "$ipa" ] || die "missing IPA: $ipa"
  unzip -t "$ipa" >/dev/null || die "corrupt IPA: $ipa"
  mkdir -p "$scratch"
  unzip -p "$ipa" "Payload/$app.app/Info.plist" > "$scratch/Info.plist" || die "missing Info.plist in $ipa"
  plutil -lint "$scratch/Info.plist" >/dev/null || die "invalid Info.plist in $ipa"
  actual="$(plutil -extract CFBundleIdentifier raw -o - "$scratch/Info.plist")"
  [ "$actual" = "$bundle" ] || die "bundle ID mismatch: $actual != $bundle"
  listing="$scratch/listing.txt"
  unzip -l "$ipa" > "$listing" || die "could not list IPA: $ipa"
  grep -Fq "Payload/$app.app/$app" "$listing" || die "missing executable in $ipa"
  grep -Fq "Payload/$app.app/Maia2Rapid.mlmodelc/" "$listing" || die "missing bundled Maia model in $ipa"
  if icon="$(plutil -extract CFBundleIconFile raw -o - "$scratch/Info.plist" 2>/dev/null)" && [ -n "$icon" ]; then
    grep -Fq "Payload/$app.app/$icon" "$listing" || die "missing app icon: $icon"
  fi
  ok "IPA verified: $bundle"
}

write_build_info() {
  env \
    VARIANT="$VARIANT_NAME" \
    APP_NAME="$APP_NAME" \
    BUNDLE_ID="$BUNDLE_ID" \
    DISPLAY_NAME="$DISPLAY_NAME" \
    APP_VERSION="$APP_VERSION" \
    BUILD_NUMBER="$BUILD_NUMBER" \
    MIN_IOS_VERSION="$MIN_IOS_VERSION" \
    SDK_VERSION="$SDK_VERSION" \
    SWIFT_VERSION="$SWIFT_VERSION" \
    CONFIGURATION="$CONFIGURATION" \
    GIT_SHA="$GIT_SHA" \
    BUILD_DATE="$BUILD_DATE" \
    SOURCE_COUNT="${#SOURCE_FILES[@]}" \
    SHA256="$SHA256" \
    SIZE_BYTES="$SIZE_BYTES" \
    IPA_NAME="$IPA_NAME" \
    python3 - "$OUT_DIR/build-info.json" <<'PY'
import json
import os
import sys

info = {
    "variant": os.environ["VARIANT"],
    "appName": os.environ["APP_NAME"],
    "displayName": os.environ["DISPLAY_NAME"],
    "bundleIdentifier": os.environ["BUNDLE_ID"],
    "version": os.environ["APP_VERSION"],
    "build": os.environ["BUILD_NUMBER"],
    "minimumIOS": os.environ["MIN_IOS_VERSION"],
    "supportedIOS": "iOS {}+ (built with iOS {} SDK)".format(
        os.environ["MIN_IOS_VERSION"], os.environ["SDK_VERSION"]
    ),
    "sdk": os.environ["SDK_VERSION"],
    "swift": os.environ["SWIFT_VERSION"],
    "configuration": os.environ["CONFIGURATION"],
    "gitSHA": os.environ["GIT_SHA"],
    "builtAt": os.environ["BUILD_DATE"],
    "sourceCount": int(os.environ["SOURCE_COUNT"]),
    "sha256": os.environ["SHA256"],
    "size": int(os.environ["SIZE_BYTES"]),
    "ipa": os.environ["IPA_NAME"],
}
with open(sys.argv[1], "w") as handle:
    json.dump(info, handle, indent=2)
    handle.write("\n")
PY
}

build_one() {
  local variant="$1"
  local stage
  local app_dir
  local target_plist
  local swift_flags=()

  variant_config "$variant"
  stage="$STAGE_ROOT/$variant"
  app_dir="$stage/Payload/$APP_NAME.app"
  target_plist="$app_dir/Info.plist"

  log "Building $variant → $IPA_PATH"
  rm -rf "$stage"
  mkdir -p "$app_dir"

  swift_flags=(
    -sdk "$SDK_PATH"
    -target "arm64-apple-ios${MIN_IOS_VERSION}"
    -F "$FRAMEWORKS_PATH"
    -framework SwiftUI
    -framework SceneKit
    -framework UIKit
    -framework CoreMotion
    -framework CoreML
    -framework AuthenticationServices
    -framework Security
    -swift-version 5
    -parse-as-library
  )
  if [ "$CONFIGURATION" = "release" ]; then
    swift_flags+=( -O )
  else
    swift_flags+=( -Onone -g -DDEBUG )
  fi
  if [ -n "${EXTRA_SWIFT_FLAGS:-}" ]; then
    read -r -a extra_flags <<< "$EXTRA_SWIFT_FLAGS"
    swift_flags+=( "${extra_flags[@]}" )
  fi
  if [ "${#STOCKFISH_OBJECTS[@]}" -gt 0 ]; then
    swift_flags+=( "${STOCKFISH_OBJECTS[@]}" -Xlinker -lc++ )
  fi

  log "Compiling with ${SWIFTC[*]}"
  if ! "${SWIFTC[@]}" "${swift_flags[@]}" -o "$app_dir/$APP_NAME" "${SOURCE_FILES[@]}"; then
    die "Swift compilation failed for $APP_NAME"
  fi
  ok "Compiled $APP_NAME"

  cp "$PLIST_SRC" "$target_plist"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$target_plist" <<'PY'
import plistlib
import sys

path = sys.argv[1]
with open(path, "rb") as handle:
    info = plistlib.load(handle)
manifest = info.get("UIApplicationSceneManifest")
if not isinstance(manifest, dict):
    manifest = {}
manifest.setdefault("UIApplicationSupportsMultipleScenes", False)
info["UIApplicationSceneManifest"] = manifest
info.setdefault("NSMotionUsageDescription", "Shake for 10 seconds to unlock the secret chess lab.")
capabilities = info.get("UIRequiredDeviceCapabilities")
if not isinstance(capabilities, list):
    capabilities = []
if "accelerometer" not in capabilities:
    capabilities.append("accelerometer")
info["UIRequiredDeviceCapabilities"] = capabilities
url_types = info.get("CFBundleURLTypes")
if not isinstance(url_types, list):
    url_types = []
if not any(
    isinstance(entry, dict) and "cubething" in entry.get("CFBundleURLSchemes", [])
    for entry in url_types
):
    url_types.append({
        "CFBundleURLName": "com.neguyspec.cubething.spotify",
        "CFBundleURLSchemes": ["cubething"],
    })
info["CFBundleURLTypes"] = url_types
with open(path, "wb") as handle:
    plistlib.dump(info, handle)
PY
  fi
  plutil -replace MinimumOSVersion -string "$MIN_IOS_VERSION" "$target_plist"
  plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$target_plist"
  plutil -replace CFBundleShortVersionString -string "$APP_VERSION" "$target_plist"
  plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$target_plist"
  plutil -replace CFBundleName -string "$APP_NAME" "$target_plist"
  plutil -replace CFBundleDisplayName -string "$DISPLAY_NAME" "$target_plist"
  plutil -replace CFBundleExecutable -string "$APP_NAME" "$target_plist"
  plutil -replace ITSAppUsesNonExemptEncryption -bool NO "$target_plist"
  plutil -convert xml1 "$target_plist"
  plutil -lint "$target_plist" >/dev/null
  ok "Info.plist synchronized"

  if [ -f "$SCRIPT_DIR/AppIcon.png" ]; then
    cp "$SCRIPT_DIR/AppIcon.png" "$app_dir/AppIcon.png"
    ok "Bundled AppIcon.png"
  else
    warn "AppIcon.png missing; device icon will be blank"
  fi
  if [ -d "$SCRIPT_DIR/Resources" ]; then
    cp -R "$SCRIPT_DIR/Resources/." "$app_dir/"
    ok "Bundled Resources/"
  fi

  compile_maia_model "$app_dir"

  if [ "$SIGN" -eq 1 ] || [ -n "${CODE_SIGN_IDENTITY:-}" ]; then
    [ -n "${CODE_SIGN_IDENTITY:-}" ] || die "CODE_SIGN_IDENTITY required when signing"
    if [ -n "${PROVISIONING_PROFILE:-}" ]; then
      cp "$PROVISIONING_PROFILE" "$app_dir/embedded.mobileprovision"
    fi
    codesign --force --sign "$CODE_SIGN_IDENTITY" --timestamp=none "$app_dir"
    ok "Codesigned with $CODE_SIGN_IDENTITY"
  fi

  (cd "$stage" && zip -qy0r "$IPA_NAME" Payload)
  mkdir -p "$OUT_DIR"
  rm -f "$IPA_PATH" "$IPA_PATH.sha256" "$OUT_DIR/build-info.json"
  cp "$stage/$IPA_NAME" "$IPA_PATH"

  SHA256="$(checksum_for "$IPA_PATH")"
  SIZE_BYTES="$(file_size "$IPA_PATH")"
  verify_ipa "$IPA_PATH" "$APP_NAME" "$BUNDLE_ID" "$stage"

  if command -v python3 >/dev/null 2>&1; then
    write_build_info
  else
    warn "python3 unavailable; build-info.json skipped"
  fi

  copy_sideload_helpers "$OUT_DIR"

  ok "Artifact: $IPA_PATH"
  ok "Checksum: $IPA_PATH.sha256"
}

artifact_name_from_info() {
  local subdir="$1"
  local info="$OUTPUT_ROOT/$subdir/build-info.json"
  [ -f "$info" ] || return 0
  command -v python3 >/dev/null 2>&1 || return 0
  python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("ipa", ""))' "$info" 2>/dev/null || true
}

verify_one() {
  local variant="$1"
  local recorded
  variant_config "$variant"
  recorded="$(artifact_name_from_info "$OUT_SUBDIR")"
  if [ -n "$recorded" ]; then
    IPA_NAME="$recorded"
    IPA_PATH="$OUT_DIR/$IPA_NAME"
  fi
  [ -f "$IPA_PATH.sha256" ] || die "missing checksum: $IPA_PATH.sha256"
  local expected actual
  expected="$(awk '{print $1}' "$IPA_PATH.sha256")"
  actual="$(hash_for "$IPA_PATH")"
  [ "$expected" = "$actual" ] || die "checksum mismatch for $IPA_PATH"
  verify_ipa "$IPA_PATH" "$APP_NAME" "$BUNDLE_ID" "$STAGE_ROOT/$variant"
  ok "Checksum: $expected"
}

if [ "$CLEAN" -eq 1 ] && [ "$VERIFY_ONLY" -eq 0 ]; then
  for subdir in nightly stable; do
    dir="$OUTPUT_ROOT/$subdir"
    [ -d "$dir" ] || continue
    find "$dir" -maxdepth 1 -type f \
      \( -name '*.ipa' -o -name '*.ipa.sha256' -o -name 'build-info.json' \) \
      -delete
  done
  ok "Cleaned generated artifacts"
fi

if [ "$VERIFY_ONLY" -eq 0 ]; then
  build_stockfish_objects
fi

for variant in "${VARIANTS[@]}"; do
  if [ "$VERIFY_ONLY" -eq 1 ]; then
    verify_one "$variant"
  else
    build_one "$variant"
  fi
done

log "Summary"
printf '  %-8s %-36s %-12s %s\n' "VARIANT" "ARTIFACT" "SIZE" "SHA256"
for variant in "${VARIANTS[@]}"; do
  variant_config "$variant"
  recorded="$(artifact_name_from_info "$OUT_SUBDIR")"
  if [ -n "$recorded" ]; then
    IPA_NAME="$recorded"
    IPA_PATH="$OUT_DIR/$IPA_NAME"
  fi
  if [ -f "$IPA_PATH" ]; then
    printf '  %-8s %-36s %-12s %s\n' \
      "$variant" "$(basename "$IPA_PATH")" "$(file_size "$IPA_PATH")" "$(hash_for "$IPA_PATH")"
  fi
done
