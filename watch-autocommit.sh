#!/usr/bin/env bash
# codespace autocommit watcher: commits on every change, and also on a timer
# so a missed event, an editor hiccup or a crash can never lose a change.
# It always exits 0-ish and is restarted by scripts/autocommit-daemon.sh.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
cd "$SCRIPT_DIR" || exit 0

INTERVAL="${AUTOCOMMIT_INTERVAL:-10}"
DEBOUNCE="${AUTOCOMMIT_DEBOUNCE:-2}"
COMMIT_TIMEOUT="${AUTOCOMMIT_COMMIT_TIMEOUT:-300}"
export AUTOCOMMIT_PUSH="${AUTOCOMMIT_PUSH:-1}"

log() {
  printf '%s codespace watcher: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

run_pass() {
  # The timeout is a hard safety net: a hung git command can never wedge us.
  timeout "$COMMIT_TIMEOUT" bash "$SCRIPT_DIR/autocommit.sh" || true
}

log "started (interval=${INTERVAL}s debounce=${DEBOUNCE}s push=${AUTOCOMMIT_PUSH})"

# Always do a full sweep first, so anything left from before is committed.
run_pass

while :; do
  if command -v inotifywait >/dev/null 2>&1; then
    # -t turns this into "wait for an event OR the interval", whichever is
    # first. That gives instant commits plus a periodic catch-all sweep.
    inotifywait -q -t "$INTERVAL" -r \
      -e close_write,create,delete,move,attrib \
      --exclude '(^|/)(\.git|\.build|\.build-fix|FILES/output)(/|$)' \
      "$SCRIPT_DIR" >/dev/null 2>&1 || true
  else
    # No inotify: plain polling still catches everything.
    sleep "$INTERVAL"
  fi

  # Coalesce bursts of editor writes into a single commit.
  sleep "$DEBOUNCE"
  run_pass
done
