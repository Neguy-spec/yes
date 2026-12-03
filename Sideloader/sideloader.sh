#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

PYTHON=""
for candidate in python3 python; do
  if command -v "$candidate" >/dev/null 2>&1; then
    if "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 9) else 1)' >/dev/null 2>&1; then
      PYTHON="$candidate"
      break
    fi
  fi
done

if [ -z "$PYTHON" ]; then
  cat <<'EOF' >&2
Python 3.9 or newer is required.

Install it with your package manager, for example:
  macOS:  brew install python
  Ubuntu: sudo apt install python3 python3-venv python3-pip
  Fedora: sudo dnf install python3 python3-pip
EOF
  exit 1
fi

exec "$PYTHON" app.py "$@"
