# Build guide

The builder produces two signed-or-unsigned IPAs from the same Swift sources:

| Variant | Folder | App name | Bundle ID |
| --- | --- | --- | --- |
| Nightly | `nightly/` | `Test App Nightly` | `com.neguyspec.TestApp.nightly` |
| Stable | `stable/` | `Test App` | `com.neguyspec.TestApp` |

Both variants can be installed side by side.

## Requirementsa

- macOS with Xcode command-line tools (`xcrun`, `swiftc`, `plutil`)
- `zip`, `unzip`, and a SHA-256 tool
- Python 3 for `build-info.json`

## Commands

```bash
make check
make build
make verify
```

Direct builder usage:

```bash
bash FILES/build_ipa.sh --variant all --clean
bash FILES/build_ipa.sh --variant nightly --build-number 42
bash FILES/build_ipa.sh --variant stable --configuration debug
bash FILES/build_ipa.sh --app-version 1.2.0 --min-ios 16.0
bash FILES/build_ipa.sh --verify
bash FILES/build_ipa.sh --help
```

## What the builder does

1. Checks required tools, the iOS SDK, Swift sources, and exactly one `@main`.
2. Compiles the curriculum validator and verifies all 152 lessons parse correctly.
3. Compiles the app with `arm64-apple-ios<min-version>` and release or debug flags.
4. Patches the bundled `Info.plist` with variant bundle ID, name, version, build, minimum iOS, and app icon keys.
5. Bundles `FILES/AppIcon.png` and anything under `FILES/Resources/`.
6. Optionally codesigns the app with `CODE_SIGN_IDENTITY` and `PROVISIONING_PROFILE`.
7. Zips a valid `Payload/` IPA, computes SHA-256, verifies the archive, executable, and icon, then writes `build-info.json`.

## Artifacts

For each variant:

```text
nightly/Test App Nightly.ipa
nightly/Test App Nightly.ipa.sha256
nightly/build-info.json
stable/Test App.ipa
stable/Test App.ipa.sha256
stable/build-info.json
```

## Optional signing

```bash
export CODE_SIGN_IDENTITY="iPhone Developer: Your Name (TEAMID)"
export PROVISIONING_PROFILE="/path/to/profile.mobileprovision"
bash FILES/build_ipa.sh --variant stable --sign
```

If no signing identity is provided, the IPA stays unsigned for sideloading with AltStore or Sideloadly.

## Installing on a real device

The IPAs are unsigned by default. Add one of these sources in AltStore or Sideloadly:

```text
https://raw.githubusercontent.com/Neguy-spec/yes/main/nightly/apps.json
https://raw.githubusercontent.com/Neguy-spec/yes/main/stable/apps.json
```

The committed `apps.json` files are valid empty sources. GitHub Actions fills them with the release download URL, version, date, and size after each build.

## CI flow

- CodeMagic `nightly-build-ios` runs on pushes to `main`.
- CodeMagic `stable-build-ios` runs on `v*` tags.
- Each workflow calls `FILES/build_ipa.sh`, publishes its artifacts, and pushes the IPA to GitHub.
- GitHub Actions `release.yml` verifies checksums, creates the release, and writes `apps.json` for AltStore sources.
