#!/usr/bin/env bash
set -euo pipefail

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

REPO=""
TAG=""
TITLE=""
NOTES=""
PRERELEASE="false"
OUTPUT=""
ASSETS=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --repo)
      [ "$#" -ge 2 ] || die "--repo needs a value"
      REPO="$2"
      shift 2
      ;;
    --tag)
      [ "$#" -ge 2 ] || die "--tag needs a value"
      TAG="$2"
      shift 2
      ;;
    --title)
      [ "$#" -ge 2 ] || die "--title needs a value"
      TITLE="$2"
      shift 2
      ;;
    --notes)
      [ "$#" -ge 2 ] || die "--notes needs a value"
      NOTES="$2"
      shift 2
      ;;
    --prerelease)
      [ "$#" -ge 2 ] || die "--prerelease needs true or false"
      PRERELEASE="$2"
      shift 2
      ;;
    --asset)
      [ "$#" -ge 2 ] || die "--asset needs a path"
      ASSETS+=("$2")
      shift 2
      ;;
    --output)
      [ "$#" -ge 2 ] || die "--output needs a path"
      OUTPUT="$2"
      shift 2
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-${GH_PAT:-}}}"
[ -n "$TOKEN" ] || die "GITHUB_TOKEN, GH_TOKEN, or GH_PAT is required"
[ -n "$REPO" ] || die "--repo is required"
[ -n "$TAG" ] || die "--tag is required"
case "$REPO" in
  */*) ;;
  *) die "--repo must look like owner/name" ;;
esac
case "$PRERELEASE" in
  true|false) ;;
  *) die "--prerelease must be true or false" ;;
esac
command -v curl >/dev/null 2>&1 || die "curl is required"
command -v python3 >/dev/null 2>&1 || die "python3 is required"

API="${GITHUB_API_BASE:-https://api.github.com/repos/$REPO}"
UPLOADS="${GITHUB_UPLOADS_BASE:-https://uploads.github.com/repos/$REPO}"
AUTH_HEADER=( -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28" )
RELEASE_JSON="$(mktemp)"
trap 'rm -f "$RELEASE_JSON"' EXIT

if curl -fLsS "${AUTH_HEADER[@]}" "$API/releases/tags/$TAG" -o "$RELEASE_JSON" 2>/dev/null; then
  RELEASE_ID="$(python3 - "$RELEASE_JSON" <<'PY'
import json
import sys

with open(sys.argv[1]) as handle:
    print(json.load(handle)["id"])
PY
)"
else
  PAYLOAD="$(mktemp)"
  python3 - "$PAYLOAD" "$TAG" "$TITLE" "$NOTES" "$PRERELEASE" <<'PY'
import json
import sys

payload_path, tag, title, notes, prerelease = sys.argv[1:6]
with open(payload_path, "w") as handle:
    json.dump({
        "tag_name": tag,
        "name": title,
        "body": notes,
        "prerelease": prerelease == "true",
        "draft": False,
        "target_commitish": "main",
    }, handle)
PY
  curl -fLsS -X POST "${AUTH_HEADER[@]}" -H "Content-Type: application/json" \
    --data-binary "@$PAYLOAD" "$API/releases" -o "$RELEASE_JSON"
  rm -f "$PAYLOAD"
  RELEASE_ID="$(python3 - "$RELEASE_JSON" <<'PY'
import json
import sys

with open(sys.argv[1]) as handle:
    print(json.load(handle)["id"])
PY
)"
fi

RELEASE_URL="https://github.com/$REPO/releases/tag/$TAG"

for asset in "${ASSETS[@]}"; do
  [ -f "$asset" ] || die "asset is missing: $asset"
  NAME="$(basename "$asset")"
  ENCODED="$(python3 - "$NAME" <<'PY'
import sys
import urllib.parse

print(urllib.parse.quote(sys.argv[1], safe=""))
PY
)"
  echo "Uploading $NAME ($(wc -c < "$asset" | tr -d ' ') bytes)"
  # --upload-file streams from disk; --data-binary @file loads the whole asset
  # into memory and fails on large IPAs.
  curl -fLsS --retry 3 --retry-delay 2 -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    -H "Content-Type: application/octet-stream" \
    --upload-file "$asset" \
    "$UPLOADS/releases/$RELEASE_ID/assets?name=$ENCODED" -o /dev/null
  echo "Uploaded $NAME"
done

curl -fLsS "${AUTH_HEADER[@]}" "$API/releases/$RELEASE_ID" -o "$RELEASE_JSON"
python3 - "$RELEASE_JSON" "${ASSETS[@]}" <<'PY'
import json
import os
import sys

with open(sys.argv[1]) as handle:
    uploaded = {asset["name"] for asset in json.load(handle)["assets"]}
missing = [os.path.basename(path) for path in sys.argv[2:] if os.path.basename(path) not in uploaded]
if missing:
    raise SystemExit("release is missing uploaded assets: " + ", ".join(missing))
print("Verified {} release assets".format(len(sys.argv[2:])))
PY

if [ -n "$OUTPUT" ]; then
  printf '%s\n' "$RELEASE_URL" > "$OUTPUT"
fi
echo "Release: $RELEASE_URL"
