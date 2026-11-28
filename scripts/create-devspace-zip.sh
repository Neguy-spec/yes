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
cp "$ROOT/.gitignore" "$STAGE/.gitignore"
cp "$ROOT/.gitattributes" "$STAGE/.gitattributes"
cp "$ROOT/autocommit.sh" "$STAGE/autocommit.sh"
cp "$ROOT/codemagic.yaml" "$STAGE/codemagic.yaml"
cp "$ROOT/watch-autocommit.sh" "$STAGE/watch-autocommit.sh"
cp "$ROOT/nightly/apps.json" "$STAGE/nightly/apps.json"
cp "$ROOT/stable/apps.json" "$STAGE/stable/apps.json"
cp "$ROOT/scripts/install-swift.sh" "$STAGE/scripts/install-swift.sh"
cp "$ROOT/scripts/setup-devspace.sh" "$STAGE/scripts/setup-devspace.sh"
cp "$ROOT/scripts/fix-build.py" "$STAGE/scripts/fix-build.py"
cp "$ROOT/scripts/safe-build.sh" "$STAGE/scripts/safe-build.sh"
cp "$ROOT/Tools/make_app_icon.py" "$STAGE/Tools/make_app_icon.py"
cp "$ROOT/Tools/ValidateAlgorithms.swift" "$STAGE/Tools/ValidateAlgorithms.swift"
cp "$ROOT/Templates/Info.plist" "$STAGE/Templates/Info.plist"
cp "$ROOT/FILES/build_ipa.sh" "$STAGE/FILES/build_ipa.sh"
cp "$ROOT/FILES/Info.plist" "$STAGE/FILES/Info.plist"
cp "$ROOT/FILES/AppIcon.png" "$STAGE/FILES/AppIcon.png"

cat > "$STAGE/FILES/rahhh.swift" <<'SWIFT'
import SwiftUI

@main
struct RahhApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cube.fill")
                .font(.system(size: 72))
                .foregroundColor(.accentColor)
            Text("CFOP Dev Space")
                .font(.largeTitle.bold())
            Text("Tapped \(count) times")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button("Tap me") { count += 1 }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
SWIFT

cat > "$STAGE/Package.swift" <<'SWIFT'
// swift-tools-version:5.9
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
    swiftLanguageVersions: [.v5]
)
SWIFT

cat > "$STAGE/Makefile" <<'MAKE'
.PHONY: help parse check build nightly stable verify clean

help:
	@echo "Dev space targets"
	@echo "  make parse    Parse-check Swift sources"
	@echo "  make check    Alias for parse"
	@echo "  make build    Build nightly + stable IPAs"
	@echo "  make nightly  Build nightly IPA"
	@echo "  make stable   Build stable IPA"
	@echo "  make verify   Verify existing IPAs"
	@echo "  make clean    Remove generated artifacts"

parse:
	swiftc -parse FILES/*.swift

check: parse

build:
	bash FILES/build_ipa.sh --variant all --clean

nightly:
	bash FILES/build_ipa.sh --variant nightly --clean

stable:
	bash FILES/build_ipa.sh --variant stable --clean

verify:
	bash FILES/build_ipa.sh --variant all --verify

clean:
	rm -rf nightly/*.ipa nightly/*.sha256 nightly/build-info.json stable/*.ipa stable/*.sha256 stable/build-info.json FILES/output
MAKE

cat > "$STAGE/README.md" <<'MD'
# Ultimate SwiftUI Dev Space

A self-contained starter for building a SwiftUI iOS app with CodeMagic, GitHub Actions, autocommit, and an automatic Swift toolchain installer.

## Included

- `FILES/rahhh.swift` — one minimal SwiftUI app; add anything under `FILES/`
- `Package.swift` — builds every Swift file in `FILES/`
- `FILES/build_ipa.sh` — nightly and stable IPA builder
- `codemagic.yaml` — two macOS workflows that build and publish IPAs
- `.github/workflows/release.yml` — releases IPAs and writes AltStore manifests
- `.devcontainer/devcontainer.json` — Codespaces dev container
- `scripts/install-swift.sh` — installs Swiftly, Swift 6.4.3, and Swift 5.9.2
- `scripts/setup-devspace.sh` — runs on container creation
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

Add these sources in AltStore or Sideloadly after the first release:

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
| Nightly | `nightly/` | `com.neguyspec.TestApp.nightly` |
| Stable | `stable/` | `com.neguyspec.TestApp` |

Each build writes `build-info.json` and a `.sha256` checksum. GitHub Actions verifies the checksum before publishing.

## CI

- CodeMagic `nightly-build-ios` runs on pushes to `main`
- CodeMagic `stable-build-ios` runs on `v*` tags
- GitHub Actions `release.yml` publishes IPAs and rewrites `apps.json`
- Set `GITHUB_TOKEN` as a CodeMagic secret to enable publishing
MD

chmod +x "$STAGE/autocommit.sh" "$STAGE/watch-autocommit.sh" "$STAGE/FILES/build_ipa.sh" "$STAGE/scripts/install-swift.sh" "$STAGE/scripts/setup-devspace.sh"

rm -f "$OUTPUT"
(cd "$TMP_ROOT" && zip -qry "$OUTPUT" ultimate-devspace)

echo "Created $OUTPUT"
unzip -l "$OUTPUT" | head -40
