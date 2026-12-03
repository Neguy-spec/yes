#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT="$ROOT/ultimate-devspace.zip"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/cfop-devspace.XXXXXX")"
STAGE="$TMP_ROOT/ultimate-devspace"
trap 'rm -rf "$TMP_ROOT"' EXIT

mkdir -p \
  "$STAGE/.devcontainer" \
  "$STAGE/.github/workflows" \
  "$STAGE/FILES" \
  "$STAGE/nightly" \
  "$STAGE/stable" \
  "$STAGE/scripts" \
  "$STAGE/Tools" \
  "$STAGE/Templates"

cp "$ROOT/.devcontainer/devcontainer.json" "$STAGE/.devcontainer/devcontainer.json"
cp "$ROOT/.github/workflows/release.yml" "$STAGE/.github/workflows/release.yml"
cp "$ROOT/.github/workflows/artifact-mirror.yml" "$STAGE/.github/workflows/artifact-mirror.yml"
cp "$ROOT/.github/workflows/validate-sideload.yml" "$STAGE/.github/workflows/validate-sideload.yml"
cp "$ROOT/.gitignore" "$STAGE/.gitignore"
cp "$ROOT/.gitattributes" "$STAGE/.gitattributes"
cp "$ROOT/autocommit.sh" "$STAGE/autocommit.sh"
cp "$ROOT/codemagic.yaml" "$STAGE/codemagic.yaml"
cp "$ROOT/watch-autocommit.sh" "$STAGE/watch-autocommit.sh"
cp "$ROOT/nightly/apps.json" "$STAGE/nightly/apps.json"
cp "$ROOT/stable/apps.json" "$STAGE/stable/apps.json"
cp "$ROOT/scripts/github-release.sh" "$STAGE/scripts/github-release.sh"
cp "$ROOT/scripts/install-swift.sh" "$STAGE/scripts/install-swift.sh"
cp "$ROOT/scripts/setup-devspace.sh" "$STAGE/scripts/setup-devspace.sh"
cp "$ROOT/scripts/fix-build.py" "$STAGE/scripts/fix-build.py"
cp "$ROOT/scripts/safe-build.sh" "$STAGE/scripts/safe-build.sh"
cp "$ROOT/scripts/sideload-setup.sh" "$STAGE/scripts/sideload-setup.sh"
cp "$ROOT/Sideload-Setup.cmd" "$STAGE/Sideload-Setup.cmd"
cp "$ROOT/Sideload-Setup.ps1" "$STAGE/Sideload-Setup.ps1"
cp "$ROOT/SIDELOAD.md" "$STAGE/SIDELOAD.md"
cp -R "$ROOT/Sideloader" "$STAGE/Sideloader"
find "$STAGE/Sideloader" -name __pycache__ -type d -prune -exec rm -rf {} +
rm -rf "$STAGE/Sideloader/dist"
bash "$STAGE/Sideloader/package.sh" "$STAGE" >/dev/null
cp "$ROOT/Tools/make_app_icon.py" "$STAGE/Tools/make_app_icon.py"
cp "$ROOT/Tools/ValidateAlgorithms.swift" "$STAGE/Tools/ValidateAlgorithms.swift"
cp "$ROOT/Tools/alg_list.js" "$STAGE/Tools/alg_list.js"
cp "$ROOT/Tools/generate-extras.js" "$STAGE/Tools/generate-extras.js"
cp "$ROOT/Templates/Info.plist" "$STAGE/Templates/Info.plist"
cp "$ROOT/FILES/build_ipa.sh" "$STAGE/FILES/build_ipa.sh"
cp "$ROOT/FILES/Info.plist" "$STAGE/FILES/Info.plist"
cp "$ROOT/FILES/AppIcon.png" "$STAGE/FILES/AppIcon.png"
# AnalysisVault holds local user saves and is intentionally not packaged.
if [ -d "$ROOT/FILES/Resources/Reference" ]; then
  mkdir -p "$STAGE/FILES/Resources"
  cp -R "$ROOT/FILES/Resources/Reference" "$STAGE/FILES/Resources/Reference"
fi

cp "$ROOT/FILES/rahh.swift" "$STAGE/FILES/rahh.swift"

cat > "$STAGE/Package.swift" <<'SWIFT'
// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "Ultimate Dev Space",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .executable(name: "Ultimate Dev Space", targets: ["App"])
    ],
    targets: [
        .executableTarget(
            name: "App",
            path: "FILES",
            exclude: ["build_ipa.sh", "Info.plist", "AppIcon.png"]
        )
    ],
    swiftLanguageModes: [.v5]
)
SWIFT

cat > "$STAGE/Makefile" <<'MAKE'
.PHONY: help parse check build nightly stable verify clean safe-build fix extras sideload-check sideload sideloader sideloader-check

help:
	@echo "Dev space targets"
	@echo "  make parse    Parse-check Swift sources"
	@echo "  make check    Alias for parse"
	@echo "  make build    Build nightly + stable IPAs"
	@echo "  make nightly  Build nightly IPA"
	@echo "  make stable   Build stable IPA"
	@echo "  make verify   Verify existing IPAs"
	@echo "  make clean    Remove generated artifacts"
	@echo "  make safe-build Build with auto repair and retry"
	@echo "  make fix      Repair from the last failed build log"
	@echo "  make extras   Regenerate algorithm data from Tools/alg_list.js"
	@echo "  make sideload-check Check the Apple mobile device stack"
	@echo "  make sideload Install and repair the sideload stack"
	@echo "  make sideloader Build cubething-sideloader.zip"
	@echo "  make sideloader-check Run the sideloader self-test"

extras:
	node Tools/generate-extras.js

parse:
	swiftc -parse FILES/*.swift

check: parse

build:
	bash scripts/safe-build.sh --variant all --clean

nightly:
	bash scripts/safe-build.sh --variant nightly --clean

stable:
	bash scripts/safe-build.sh --variant stable --clean

verify:
	bash FILES/build_ipa.sh --variant all --verify

clean:
	rm -rf nightly/*.ipa nightly/*.sha256 nightly/build-info.json stable/*.ipa stable/*.sha256 stable/build-info.json FILES/output

safe-build:
	bash scripts/safe-build.sh --variant all --clean

fix:
	@LOG=$$(ls -t .build-fix/logs/*.log 2>/dev/null | head -1); \
	if [ -z "$$LOG" ]; then echo "no build log found"; exit 1; fi; \
	python3 scripts/fix-build.py --apply --log "$$LOG" --report .build-fix/report.json

sideload-check:
	bash scripts/sideload-setup.sh --check

sideload:
	bash scripts/sideload-setup.sh

sideloader:
	bash Sideloader/package.sh

sideloader-check:
	cd Sideloader && python3 app.py --self-test
MAKE

cat > "$STAGE/README.md" <<'MD'
# Ultimate SwiftUI Dev Space

A self-contained starter for building a SwiftUI iOS app with CodeMagic, GitHub Actions, autocommit, and an automatic Swift toolchain installer.

## Included

- `FILES/rahh.swift` — all SwiftUI sources in one file; add anything under `FILES/`
- `Package.swift` — builds `FILES/rahh.swift` (deployment target iOS 15+, builds with the newest installed iOS SDK, including iOS 27 beta)
- `FILES/build_ipa.sh` — nightly and stable IPA builder
- `codemagic.yaml` — two macOS workflows that build IPAs and upload them to GitHub Releases
- `.github/workflows/release.yml` — verifies the AltStore manifests
- `.github/workflows/artifact-mirror.yml` — mirrors published release IPAs and `ultimate-devspace.zip` into GitHub Actions artifacts
- `.github/workflows/validate-sideload.yml` — parses the Windows installer and byte-checks the shell installer on every change
- `.devcontainer/devcontainer.json` — Codespaces dev container
- `scripts/install-swift.sh` — installs Swiftly, Swift 6.4.3, and Swift 5.9.2
- `scripts/setup-devspace.sh` — runs on container creation
- `scripts/safe-build.sh` + `scripts/fix-build.py` — repair obvious build failures and retry once
- `scripts/sideload-setup.sh` — installs Apple mobile support and keeps repairing drivers until a device appears
- `Sideload-Setup.cmd` + `Sideload-Setup.ps1` — double-click Windows installer for Apple Mobile Device Support, iTunes, Sideloadly, and USB drivers
- `Sideloader/` — full desktop sideloading UI (`Sideloader.cmd` on Windows, `Sideloader.command` on macOS) with driver setup, device detection, IPA installs, and restart prompts
- `cubething-sideloader.zip` — ready-to-run sideloader package built from `Sideloader/`
- `SIDELOAD.md` — sideload setup and troubleshooting steps
- `autocommit.sh` and `watch-autocommit.sh` — auto add/commit/push all changes

## Start

```bash
bash scripts/setup-devspace.sh
make check
make build
```

macOS + Xcode is required to produce IPAs. Linux/Codespaces can parse Swift and run the dev container setup, but SwiftUI and SceneKit frameworks are only available on Apple platforms.

## Add code

Put any number of `.swift` files in `FILES/`. Keep exactly one `@main`. `Package.swift` and `FILES/build_ipa.sh` compile them all automatically.

## Install on a device

On Windows, double-click `Sideload-Setup.cmd` once. It installs Apple Mobile
Device Support, iTunes, and Sideloadly, then repairs drivers until the device is
detected. On macOS/Linux run `bash scripts/sideload-setup.sh`.

Then add these sources in AltStore or Sideloadly after the first release:

```text
https://raw.githubusercontent.com/Neguy-spec/yes/main/nightly/apps.json
https://raw.githubusercontent.com/Neguy-spec/yes/main/stable/apps.json
```
MD

cat > "$STAGE/BUILD.md" <<'MD'
# Build guide

## Local

```bash
bash scripts/setup-devspace.sh
make check
make build
make verify
```

## Builder options

```bash
bash FILES/build_ipa.sh --variant all --clean
bash FILES/build_ipa.sh --variant nightly --build-number 42
bash FILES/build_ipa.sh --variant stable --configuration debug
bash FILES/build_ipa.sh --verify
bash FILES/build_ipa.sh --help
```

The builder produces two IPAs with separate bundle IDs so both install side by side:

| Variant | Folder | Bundle ID |
| --- | --- | --- |
| Nightly | `nightly/` | `com.neguyspec.cubethingapp.nightly` |
| Stable | `stable/` | `com.neguyspec.cubethingapp` |

Each build writes `build-info.json` and a `.sha256` checksum. It also copies
`Sideload-Setup.cmd`, `Sideload-Setup.ps1`, `sideload-setup.sh`,
`cubething-sideloader.zip`, and `SIDELOAD.md` next to the IPA. CodeMagic uploads
the IPA and those helpers to a GitHub Release, then GitHub Actions verifies the
checksum and mirrors the release assets into an Actions artifact.

## Sideload setup

```bash
make sideload-check   # report installed tools and visible devices
make sideload         # install/repair until a device is visible
```

Windows users can double-click `Sideload-Setup.cmd` instead.

## When a build fails

`scripts/safe-build.sh` saves the full log under `.build-fix/logs/`, runs `scripts/fix-build.py`, and retries once if a safe repair was found. Repairs cover a missing entry point, missing plist or icon, missing imports, empty lesson text, and bad face-3 notation. Anything semantic is reported instead of guessed. Original files are copied to `.build-fix/backup/` before changes.

```bash
make safe-build
python3 scripts/fix-build.py --log .build-fix/logs/nightly-<timestamp>.log
make fix
```

## CI

- CodeMagic `nightly-build-ios` runs on pushes to `main`
- CodeMagic `stable-build-ios` runs on `v*` tags
- IPAs are named `cubething<short-sha>.ipa`, with matching `.ipa.sha256`
- CodeMagic uploads every IPA directly to a GitHub Release via `scripts/github-release.sh`
- Only the small `apps.json` and `build-info.json` manifests are committed to `main`
- Release assets can be up to 2 GiB each; regular repo files must stay under 100 MiB
- Both nightly and stable manifests point at their release asset URLs
- GitHub Actions `release.yml` only verifies those manifests; it no longer creates releases
- GitHub Actions `artifact-mirror.yml` mirrors every published release IPA and `ultimate-devspace.zip` into Actions artifacts
- Set `GITHUB_TOKEN` in the CodeMagic `token` secret group to enable publishing
- Use a fine-grained GitHub token with **Contents: Read and write** on this repo; a classic token needs `repo`
- Nightly builds on commits to `main`; stable builds on `v*` tags
MD

chmod +x "$STAGE/autocommit.sh" "$STAGE/watch-autocommit.sh" "$STAGE/FILES/build_ipa.sh" "$STAGE/scripts/github-release.sh" "$STAGE/scripts/install-swift.sh" "$STAGE/scripts/setup-devspace.sh" "$STAGE/scripts/safe-build.sh" "$STAGE/scripts/fix-build.py" "$STAGE/scripts/sideload-setup.sh" "$STAGE/Sideloader/sideloader.sh" "$STAGE/Sideloader/Sideloader.command" "$STAGE/Sideloader/package.sh" "$STAGE/Tools/make_app_icon.py"

rm -f "$OUTPUT"
(cd "$TMP_ROOT" && zip -qry "$OUTPUT" ultimate-devspace)

echo "Created $OUTPUT"
unzip -l "$OUTPUT" | sed -n '1,40p'
