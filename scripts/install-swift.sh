`#!/usr/bin/env bash
set -euo pipefail

SWIFT_VERSION="${SWIFT_VERSION:-6.4.3}"
EXTRA_SWIFT_VERSIONS="${EXTRA_SWIFT_VERSIONS:-5.9.2}"
SWIFTLY_HOME="${SWIFTLY_HOME_DIR:-$HOME/.local/share/swiftly}"

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required to install Swift" >&2
  exit 1
fi

if ! command -v swiftly >/dev/null 2>&1; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|aarch64) ;;
    *)
      echo "Unsupported architecture: $ARCH" >&2
      exit 1
      ;;
  esac
  TMP_TARBALL="$(mktemp /tmp/swiftly.XXXXXX.tar.gz)"
  curl -fsSL "https://download.swift.org/swiftly/linux/swiftly-${ARCH}.tar.gz" -o "$TMP_TARBALL"
  tar -xzf "$TMP_TARBALL" -C "$(dirname "$TMP_TARBALL")" swiftly
  "$(dirname "$TMP_TARBALL")/swiftly" init --quiet-shell-followup
  rm -f "$TMP_TARBALL"
fi

if [ -f "$SWIFTLY_HOME/env.sh" ]; then
  source "$SWIFTLY_HOME/env.sh"
fi

swiftly install "$SWIFT_VERSION"
for version in $EXTRA_SWIFT_VERSIONS; do
  swiftly install "$version" || true
done
swiftly use "$SWIFT_VERSION"

swift --version
