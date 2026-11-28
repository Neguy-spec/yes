#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$ROOT/.build-fix/logs"
REPORT="$ROOT/.build-fix/report.json"
VARIANT="${APP_VARIANT:-nightly}"
NO_FIX=0
ARGS=()

INDEX=0
while [ "$#" -gt 0 ]; do
  if [ "$1" = "--no-fix" ]; then
    NO_FIX=1
    shift
    continue
  fi
  if [ "$1" = "--variant" ] || [ "$1" = "-v" ]; then
    VARIANT="${2:-$VARIANT}"
  fi
  ARGS+=("$1")
  INDEX=$((INDEX + 1))
  if [ "$1" = "--variant" ] || [ "$1" = "-v" ]; then
    if [ "$#" -gt 1 ]; then
      ARGS+=("$2")
      shift
      INDEX=$((INDEX + 1))
    fi
  fi
  shift
done

mkdir -p "$LOG_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOG="$LOG_DIR/${VARIANT}-${STAMP}.log"

printf '[safe-build] building %s\n' "$VARIANT"
set +e
bash "$ROOT/FILES/build_ipa.sh" "${ARGS[@]}" 2>&1 | tee "$LOG"
STATUS=${PIPESTATUS[0]}
set -e

if [ "$STATUS" -eq 0 ]; then
  printf '[safe-build] build succeeded\n' | tee -a "$LOG"
  exit 0
fi

printf '[safe-build] build failed with status %s\n' "$STATUS" | tee -a "$LOG"
if [ "$NO_FIX" -eq 1 ]; then
  printf '[safe-build] auto-fix disabled by --no-fix\n'
  exit "$STATUS"
fi

python3 "$ROOT/scripts/fix-build.py" --apply --log "$LOG" --report "$REPORT" || true
APPLIED="$(python3 - "$REPORT" <<'PY'
import json
import sys
try:
    with open(sys.argv[1]) as handle:
        report = json.load(handle)
except (OSError, ValueError):
    print(0)
else:
    print(len(report.get("applied", [])))
PY
)"

if [ "$APPLIED" -eq 0 ]; then
  printf '[safe-build] no automatic repair available; see %s\n' "$REPORT"
  exit "$STATUS"
fi

RETRY_LOG="$LOG_DIR/${VARIANT}-${STAMP}-retry.log"
printf '[safe-build] retrying after %s repair(s)\n' "$APPLIED"
set +e
bash "$ROOT/FILES/build_ipa.sh" "${ARGS[@]}" 2>&1 | tee "$RETRY_LOG"
STATUS=${PIPESTATUS[0]}
set -e

if [ "$STATUS" -eq 0 ]; then
  printf '[safe-build] build succeeded after repair\n' | tee -a "$RETRY_LOG"
else
  printf '[safe-build] build still failing; see %s\n' "$RETRY_LOG"
fi
exit "$STATUS"
