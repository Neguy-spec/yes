#!/usr/bin/env bash
# Start the self-healing autocommit daemon (idempotent, detached).

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${AUTOCOMMIT_LOG_DIR:-/tmp/opencode}"
mkdir -p "$LOG_DIR" 2>/dev/null || true

if pgrep -f '[a]utocommit-daemon\.sh' >/dev/null 2>&1; then
  echo "Autocommit daemon already running"
  exit 0
fi

rm -f "$LOG_DIR/autocommit.stop" 2>/dev/null || true

setsid bash "$REPO_ROOT/scripts/autocommit-daemon.sh" \
  >>"$LOG_DIR/autocommit-daemon.out" 2>&1 </dev/null &
pid=$!
sleep 1

if kill -0 "$pid" 2>/dev/null || pgrep -f '[a]utocommit-daemon\.sh' >/dev/null 2>&1; then
  echo "Started autocommit daemon (PID $pid)"
  echo "Log: $LOG_DIR/autocommit.log"
else
  echo "Autocommit daemon failed to start; see $LOG_DIR/autocommit-daemon.out" >&2
  exit 1
fi
