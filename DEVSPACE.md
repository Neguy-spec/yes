# CFOP trainer workspace

## What is here

- `FILES/` — the SwiftUI app source, IPA builder, plist, and icon
- `Tools/ValidateAlgorithms.swift` — build-time curriculum validator
- `scripts/safe-build.sh` — build wrapper that repairs common failures and retries once
- `scripts/fix-build.py` — standalone repair tool with backups
- `.devcontainer/` — Codespace setup with Swift toolchains
- `codemagic.yaml` — nightly and stable IPA workflows
- `.github/workflows/release.yml` — releases and AltStore manifests
- `ultimate-devspace.zip` — portable starter with one SwiftUI file and the same CI plumbing

## Curriculum

The app covers 41 F2L cases, 57 OLL cases, 21 PLLs, both 2-look paths, fingertricks, and a ZB section:

- **ZB Flow** — why ZBLL exists, the EO gate, AUF vs rotations, recognition order, the 493-case ladder, and a five-stage drill path
- **ZBLS** — representative cases where the last F2L pair is inserted while LL edges are oriented
- **ZBLL** — representative T, U, L, H, Pi, Sune and Anti-Sune cases from AlgDB

`ZBL` is not a standard acronym. This app uses **ZB Flow** as the local umbrella for ZBLS + ZBLL. Current databases list 493 ZBLL cases; the in-app set is a starter sample, not the full table.

## Build and repair

```bash
make check
make safe-build
make verify
make zip
```

When a build fails, `scripts/safe-build.sh` writes the log to `.build-fix/logs/` and runs `scripts/fix-build.py`. Safe repairs include:

- missing Swift entry point or missing sources
- missing `Info.plist` or app icon
- missing `SwiftUI`, `SceneKit`, `UIKit` or `Foundation` imports
- empty lesson metadata fields
- legacy face-3 notation and curly apostrophes in algorithms

Semantic problems are reported instead of guessed. Original files are copied to `.build-fix/backup/` before any edit.

## iOS support

`Package.swift` declares `.iOS(.v15)` as the **minimum** deployment target and uses Swift tools 6.4 with Swift 5 language mode. SwiftPM has no "maximum iOS" setting: one minimum version means the app runs on iOS 15 through the newest Xcode SDK, including iOS 27. `FILES/Info.plist` carries the same `MinimumOSVersion` of 15.0. CodeMagic uses `xcode: latest`, so each build picks up the current SDK without a manifest change.

## Publishing key

CodeMagic needs a GitHub token to push the built IPAs back to `main`. Artifacts are named `cubething<short-sha>.ipa` (plus `.ipa.sha256`). Nightly is served directly from `raw.githubusercontent.com`; only stable is published as a GitHub release, created by GitHub Actions with its built-in token.

1. On GitHub, open **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Name it `codemagic-ipa-publish`, set resource owner `Neguy-spec`, and select only the `yes` repository.
3. Under **Repository permissions**, set **Contents: Read and write**. Metadata stays read-only. No other permission is required.
4. Generate the token and copy it once. A classic token works too, but needs the `repo` scope.
5. In CodeMagic, open the app → **Environment variables** → add `GITHUB_TOKEN` as a **secret** variable and paste the token there. Never put it in a file, workflow, or chat.

Nightly builds push on every commit to `main`. Stable builds push when you create and push a `v*` tag, for example `git tag v1.0.0 && git push origin v1.0.0`. Pushing a stable IPA triggers `release.yml`, which creates the only GitHub release and rewrites `stable/apps.json`. In the GitHub repo, check **Settings → Actions → General → Workflow permissions** is **Read and write** if your organisation restricts the default token.

## Install on a device

Add these sources in AltStore or Sideloadly:

```text
https://raw.githubusercontent.com/Neguy-spec/yes/main/nightly/apps.json
https://raw.githubusercontent.com/Neguy-spec/yes/main/stable/apps.json
```
