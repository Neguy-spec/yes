#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "${AUTOCOMMIT_LOCKED:-}" ]; then
  exec 9>"/tmp/codespace-autocommit.lock"
  flock -x 9
  export AUTOCOMMIT_LOCKED=1
  exec "$SCRIPT_DIR/autocommit.sh" "$@"
fi

cd "$SCRIPT_DIR"

PUSH=0
if [ "${1:-}" = "--push" ]; then
  PUSH=1
fi

if [ -z "$(git status --porcelain)" ]; then
  echo "codespace autocommit: nothing changed"
  exit 0
fi

git add -A
if git diff --cached --quiet; then
  echo "codespace autocommit: nothing staged"
  exit 0
fi

git -c user.name="${GIT_AUTHOR_NAME:-Neguy-spec}" \
    -c user.email="${GIT_AUTHOR_EMAIL:-shesh7365@gmail.com}" \
    commit -m "codespace auto commit $(date -u +%Y%m%d-%H%M)"

SHA="$(git rev-parse --short HEAD)"
echo "codespace autocommit: committed $SHA"

if [ "$PUSH" -eq 1 ]; then
  if git pull --rebase origin main; then
    if git push origin HEAD:main; then
      echo "codespace autocommit: pushed $SHA"
    else
      echo "codespace autocommit: push failed for $SHA"
    fi
  else
    echo "codespace autocommit: rebase failed for $SHA"
  fi
fi
