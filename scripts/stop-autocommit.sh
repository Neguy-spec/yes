#!/usr/bin/env bash
# Stop the autocommit daemon after one final commit pass.

set -uo pipefail

LOG_DIR="${AUTOCOMMIT_LOG_DIR:-/tmp/opencode}"
mkdir -p "$LOG_DIR" 2>/dev/null || true
touch "$LOG_DIR/autocommit.stop" 2>/dev/null || true

pkill -TERM -f '[a]utocommit-daemon\.sh' 2>/dev/null || true
pkill -TERM -f '[w]atch-autocommit\.sh' 2>/dev/null || true

for _ in 1 2 3 4 5; do
  if ! pgrep -f '[a]utocommit-daemon\.sh|[w]atch-autocommit\.sh' >/dev/null 2>&1; then
    rm -f "$LOG_DIR/autocommit.stop" 2>/dev/null || true
    echo "Autocommit daemon stopped"
    exit 0
  fi
  sleep 1
done

pkill -KILL -f '[a]utocommit-daemon\.sh' 2>/dev/null || true
pkill -KILL -f '[w]atch-autocommit\.sh' 2>/dev/null || true
rm -f "$LOG_DIR/autocommit.stop" 2>/dev/null || true
echo "Autocommit daemon force-stopped"
