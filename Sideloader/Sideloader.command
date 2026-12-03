#!/usr/bin/env bash
# Double-click me on macOS.
set -euo pipefail
cd "$(dirname "$0")"
exec ./sideloader.sh "$@"
