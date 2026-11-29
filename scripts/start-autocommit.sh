#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

LOG_DIR=/tmp/opencode
mkdir -p "$LOG_DIR"

if command -v pgrep >/dev/null 2>&1 && pgrep -f '[w]atch-autocommit.sh' >/dev/null 2>&1; then
  echo "Autocommit watcher already running"
  exit 0
fi

setsid bash "$REPO_ROOT/watch-autocommit.sh" >>"$LOG_DIR/watch-autocommit.log" 2>&1 < /dev/null &
echo "Started autocommit watcher (PID $!)"
