#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "Setting up CFOP dev space in $REPO_ROOT"

bash scripts/install-swift.sh

chmod +x autocommit.sh watch-autocommit.sh FILES/build_ipa.sh scripts/*.sh scripts/*.py Tools/*.py

if command -v pgrep >/dev/null 2>&1; then
  if ! pgrep -f 'watch-autocommit.sh' >/dev/null 2>&1; then
    nohup bash "$REPO_ROOT/watch-autocommit.sh" > /tmp/opencode/watch-autocommit.log 2>&1 < /dev/null &
    echo "Started autocommit watcher"
  else
    echo "Autocommit watcher already running"
  fi
fi

if command -v make >/dev/null 2>&1; then
  make check
fi

echo "Dev space ready"
echo "  parse:     make parse"
echo "  build:     make build"
echo "  verify:    make verify"
echo "  help:      bash FILES/build_ipa.sh --help"
