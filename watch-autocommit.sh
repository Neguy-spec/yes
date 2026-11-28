#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

while true; do
  inotifywait -q -r -e close_write,create,delete,move \
    --exclude '(^|/)(\.git|\.build|FILES/output|nightly|stable)(/|$)' . || true
  sleep 2
  bash ./autocommit.sh --push || true
done
