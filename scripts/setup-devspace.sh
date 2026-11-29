#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "Setting up CFOP dev space in $REPO_ROOT"

bash scripts/install-swift.sh

chmod +x autocommit.sh watch-autocommit.sh FILES/build_ipa.sh scripts/*.sh scripts/*.py Tools/*.py

bash "$REPO_ROOT/scripts/start-autocommit.sh"

if command -v make >/dev/null 2>&1; then
  make check
fi

echo "Dev space ready"
echo "  parse:     make parse"
echo "  build:     make build"
echo "  verify:    make verify"
echo "  help:      bash FILES/build_ipa.sh --help"
