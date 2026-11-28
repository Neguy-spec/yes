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
cp "$ROOT/Tools/alg_list.js" "$STAGE/Tools/alg_list.js"
cp "$ROOT/Tools/generate-extras.js" "$STAGE/Tools/generate-extras.js"
cp "$ROOT/Templates/Info.plist" "$STAGE/Templates/Info.plist"
cp "$ROOT/FILES/build_ipa.sh" "$STAGE/FILES/build_ipa.sh"
cp "$ROOT/FILES/Info.plist" "$STAGE/FILES/Info.plist"
cp "$ROOT/FILES/AppIcon.png" "$STAGE/FILES/AppIcon.png"

cat > "$STAGE/FILES/rahhh.swift" <<'SWIFT'
import SwiftUI

struct Solve: Identifiable {
    let id = UUID()
    let seconds: Double
}

struct ContentView: View {
    @State private var solves: [Solve] = []
    @State private var running = false
    @State private var started = Date()

    private var best: Double? {
        solves.map(\.seconds).min()
    }

    private var average: Double? {
        guard solves.count >= 3 else { return nil }
        let recent = solves.suffix(3).map(\.seconds)
        return recent.reduce(0, +) / Double(recent.count)
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack(spacing: 16) {
                        stat("Best", value: best.map(format) ?? "—")
                        stat("Ao3", value: average.map(format) ?? "—")
                        stat("Solves", value: "\(solves.count)")
                    }
                    .padding(.vertical, 4)
                }

                Section {
                    Button(running ? "Stop" : "Start solve") {
                        if running {
                            solves.insert(Solve(seconds: Date().timeIntervalSince(started)), at: 0)
                            running = false
                        } else {
                            started = Date()
                            running = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }

                Section("Recent") {
                    if solves.isEmpty {
                        Text("No solves yet").foregroundColor(.secondary)
                    } else {
                        ForEach(solves.prefix(8)) { solve in
                            HStack {
                                Text(format(solve.seconds)).monospaced()
                                Spacer()
                                Button("Remove") {
                                    solves.removeAll { $0.id == solve.id }
                                }
                                .buttonStyle(.borderless)
                                .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Session")
        }
        .navigationViewStyle(.stack)
    }

    private func stat(_ label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.monospaced())
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func format(_ seconds: Double) -> String {
        String(format: "%.2f", seconds)
    }
}

@main
struct RahhApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
SWIFT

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
.PHONY: help parse check build nightly stable verify clean safe-build fix extras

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
- `scripts/safe-build.sh` + `scripts/fix-build.py` — repair obvious build failures and retry once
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
| Nightly | `nightly/` | `com.neguyspec.cubethingapp.nightly` |
| Stable | `stable/` | `com.neguyspec.cubethingapp` |

Each build writes `build-info.json` and a `.sha256` checksum. GitHub Actions verifies the checksum before publishing.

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
- Nightly is served from `raw.githubusercontent.com`; only stable gets a GitHub release
- GitHub Actions `release.yml` publishes the stable IPA and rewrites `stable/apps.json`
- Set `GITHUB_TOKEN` as a CodeMagic secret to enable publishing
- Use a fine-grained GitHub token with **Contents: Read and write** on this repo; a classic token needs `repo`
- Nightly pushes on commits to `main`; stable pushes on `v*` tags
MD

chmod +x "$STAGE/autocommit.sh" "$STAGE/watch-autocommit.sh" "$STAGE/FILES/build_ipa.sh" "$STAGE/scripts/install-swift.sh" "$STAGE/scripts/setup-devspace.sh" "$STAGE/scripts/safe-build.sh" "$STAGE/scripts/fix-build.py" "$STAGE/Tools/make_app_icon.py"

rm -f "$OUTPUT"
(cd "$TMP_ROOT" && zip -qry "$OUTPUT" ultimate-devspace)

echo "Created $OUTPUT"
unzip -l "$OUTPUT" | head -40
