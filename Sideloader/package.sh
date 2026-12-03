#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
OUTPUT_DIR="${1:-${SIDELOADER_OUTPUT_DIR:-$HERE/dist}}"
NAME="cubething-sideloader"

command -v python3 >/dev/null 2>&1 || {
  printf 'ERROR: python3 is required to package the sideloader\n' >&2
  exit 1
}

mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
ZIP_PATH="$OUTPUT_DIR/$NAME.zip"

python3 - "$HERE" "$ROOT" "$ZIP_PATH" "$NAME" <<'PY'
import os
import re
import stat
import sys
import zipfile
from pathlib import Path

here = Path(sys.argv[1])
root = Path(sys.argv[2])
zip_path = Path(sys.argv[3])
folder = sys.argv[4]

version = "0.0.0"
core = here / "sideloader" / "core.py"
if core.is_file():
    match = re.search(r'^VERSION\s*=\s*"([^"]+)"', core.read_text(encoding="utf-8"), re.M)
    if match:
        version = match.group(1)

exclude_dirs = {"__pycache__", "dist", ".git", ".pytest_cache", ".mypy_cache"}
exclude_suffixes = {".pyc", ".pyo", ".log"}
text_crlf = {".cmd", ".ps1", ".bat"}
executable = {".sh", ".command"}

entries = []
for path in sorted(here.rglob("*")):
    if any(part in exclude_dirs for part in path.relative_to(here).parts):
        continue
    if path.is_dir():
        continue
    if path.resolve() == zip_path.resolve():
        continue
    if path.suffix.lower() in exclude_suffixes:
        continue
    entries.append(path)

extra_docs = [root / "SIDELOAD.md"]
for doc in extra_docs:
    if doc.is_file():
        entries.append(doc)

with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
    seen = set()

    def add(arcname: str, data: bytes, mode: int) -> None:
        if arcname in seen:
            return
        seen.add(arcname)
        info = zipfile.ZipInfo(arcname.replace(os.sep, "/"))
        info.date_time = (2026, 1, 1, 0, 0, 0)
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = (stat.S_IFREG | mode) << 16
        archive.writestr(info, data)

    for path in entries:
        if path.is_relative_to(root) and path.parent == root:
            relative = path.name
        else:
            relative = str(path.relative_to(here))
        if relative == "SIDELOAD.md":
            arcname = f"{folder}/SIDELOAD.md"
        else:
            arcname = f"{folder}/{relative}"
        raw = path.read_bytes()
        suffix = path.suffix.lower()
        if suffix in text_crlf:
            text = raw.decode("utf-8", errors="replace").replace("\r\n", "\n").replace("\n", "\r\n")
            raw = text.encode("utf-8")
        mode = 0o755 if suffix in executable else 0o644
        if relative.endswith("app.py"):
            mode = 0o755
        add(arcname, raw, mode)

    manifest = (
        "cubething Sideloader {}\n"
        "Start on Windows: Sideloader.cmd\n"
        "Start on macOS:   ./Sideloader.command\n"
        "Start on Linux:   ./sideloader.sh\n"
        "Docs:             README.md and SIDELOAD.md\n"
    ).format(version)
    add(f"{folder}/PACKAGE.txt", manifest.encode("utf-8"), 0o644)

print(zip_path)
print("version " + version)
PY

OUTPUT_BYTES="$(wc -c < "$ZIP_PATH" | tr -d ' ')"
printf 'Packaged %s (%s bytes)\n' "$ZIP_PATH" "$OUTPUT_BYTES"
