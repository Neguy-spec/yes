#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Commit locally by default; opt into pushing with --push or AUTOCOMMIT_PUSH=1.
PUSH_ARGS=()
if [ "${1:-}" = "--push" ] || [ "${AUTOCOMMIT_PUSH:-0}" = "1" ]; then
  PUSH_ARGS=(--push)
fi

while true; do
  inotifywait -q -r -e close_write,create,delete,move \
    --exclude '(^|/)(\.git|\.build|FILES/output|nightly|stable)(/|$)' . || true
  sleep 2
  bash ./autocommit.sh "${PUSH_ARGS[@]}" || true
done
