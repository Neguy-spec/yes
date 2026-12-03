#!/usr/bin/env bash
# codespace autocommit daemon: a supervisor that never leaves the repo
# uncommitted. It restarts the watcher on any crash, hang or kill, ignores
# terminal hangups, and does one last commit when asked to stop.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

LOG_DIR="${AUTOCOMMIT_LOG_DIR:-/tmp/opencode}"
mkdir -p "$LOG_DIR" 2>/dev/null || true
LOG_FILE="$LOG_DIR/autocommit.log"
STOP_FILE="$LOG_DIR/autocommit.stop"
LOCK_FILE="$LOG_DIR/autocommit-daemon.lock"
WATCHDOG_TIMEOUT="${AUTOCOMMIT_WATCHDOG_TIMEOUT:-900}"
export AUTOCOMMIT_PUSH="${AUTOCOMMIT_PUSH:-1}"
export AUTOCOMMIT_LOG_DIR="$LOG_DIR"

log() {
  printf '%s codespace daemon: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >>"$LOG_FILE" 2>/dev/null || true
}

# Keep the log from growing without bound.
if [ -f "$LOG_FILE" ] && [ "$(wc -c <"$LOG_FILE" 2>/dev/null || echo 0)" -gt 5242880 ]; then
  mv -f "$LOG_FILE" "$LOG_FILE.1" 2>/dev/null || true
fi

# Only one daemon may own this repo.
if command -v flock >/dev/null 2>&1; then
  exec 9>"$LOCK_FILE" 2>/dev/null || exit 0
  if ! flock -n 9; then
    log "another daemon is already running; exiting"
    exit 0
  fi
fi

rm -f "$STOP_FILE" 2>/dev/null || true

child=""
stopping=0
on_stop() {
  stopping=1
  if [ -n "$child" ] && kill -0 "$child" 2>/dev/null; then
    kill -TERM "$child" 2>/dev/null || true
  fi
}
trap on_stop TERM INT
trap '' HUP QUIT PIPE

cd "$REPO_ROOT" || exit 0

log "daemon started (repo=$REPO_ROOT watchdog=${WATCHDOG_TIMEOUT}s)"
backoff=2

while [ "$stopping" -eq 0 ]; do
  if [ -f "$STOP_FILE" ]; then
    log "stop file found"
    break
  fi

  started="$(date +%s)"

  # The watchdog recycles a hung watcher. A healthy watcher should never run
  # this long, but if it does the restart is cheap and a full sweep follows.
  timeout "$WATCHDOG_TIMEOUT" bash "$REPO_ROOT/watch-autocommit.sh" >>"$LOG_FILE" 2>&1 &
  child=$!
  wait "$child" 2>/dev/null
  rc=$?
  child=""

  if [ "$stopping" -eq 1 ] || [ -f "$STOP_FILE" ]; then
    break
  fi

  ran=$(( $(date +%s) - started ))
  if [ "$ran" -ge 60 ]; then
    backoff=2
  fi
  log "watcher exited rc=$rc after ${ran}s; restarting in ${backoff}s"

  i=0
  while [ "$i" -lt "$backoff" ]; do
    [ "$stopping" -eq 1 ] && break
    [ -f "$STOP_FILE" ] && break
    sleep 1
    i=$((i + 1))
  done
  [ "$backoff" -lt 60 ] && backoff=$((backoff * 2))
done

# Final best-effort sweep so a deliberate stop still commits what is there.
log "stopping; running final commit pass"
AUTOCOMMIT_PUSH="${AUTOCOMMIT_PUSH:-1}" timeout 300 bash "$REPO_ROOT/autocommit.sh" >>"$LOG_FILE" 2>&1 || true
log "daemon stopped"
exit 0
