# CFOP 3D Trainer

A SwiftUI + SceneKit Rubik's Cube trainer for learning CFOP with fingertrick
coaching, interactive 3D turn playback, and a free-play practice sandbox.

## What's inside

- **Learn** — 38 guided lessons across Fingertricks, F2L alternatives,
  Cross/F2L, 2-Look OLL, and PLL. Each lesson plays the algorithm on an
  interactive 3D cube with step scrubbing, speed control, move-by-move
  fingertrick HUD, and piece masking.
- **Practice** — scramble a WCA-style random cube, time your solve, turn faces
  with the on-screen keypad, undo moves, and see the fingertrick cue for the
  last move. The cube detects when it is solved and stops the timer.
- **Reference** — copyable CFOP cheat sheet with links into the 3D lessons.
- **Memorize** — study cards and a multiple-choice quiz over 30 CFOP algs, with known/missed tracking and a streak counter (files: `memcards.swift`, `memdrills.swift`).

## Project layout

| File | Purpose |
| --- | --- |
| `FILES/rahhh.swift` | `@main` app entry point |
| `FILES/HomeView.swift` | Tab navigation (Learn / Practice / Reference) |
| `FILES/CubeState.swift` | 3x3 cubie model, masks, scramble generator |
| `FILES/CubeMove.swift` | WCA notation parser, rotations, fingertrick advice |
| `FILES/Cube3DView.swift` | SceneKit renderer + playback controller |
| `FILES/CubeCurriculum.swift` | Lesson library |
| `FILES/LearnView.swift`, `FILES/LessonDetailView.swift` | Lesson browser and player |
| `FILES/PracticeView.swift`, `FILES/CFOPReferenceView.swift` | Sandbox and cheat sheet |
| `FILES/build_ipa.sh` | Compiles every Swift source and packages the IPA |
| `codemagic.yaml` | Nightly CodeMagic workflow |

## Building with CodeMagic

The `nightly-build-ios` workflow runs on every push to `main` with
`xcode: latest`, so it builds against the newest iOS SDK (iOS 27 SDK when
installed) and produces `Test App.ipa` plus a `.sha256` checksum.

The deployment target is controlled by `MIN_IOS_VERSION` in `codemagic.yaml`
(default `15.0`, meaning the app runs on iOS 15 through iOS 27+). Set it to
`27.0` to require iOS 27+ devices only. The value is applied both to the
compiler target and `Info.plist`. `BUILD_NUMBER` can be set to override the
bundle version.

The IPA is **unsigned** — sideload it with AltStore, Sideloadly, or add your
own signing step to the workflow before distributing it.

## Auto-release flow (CodeMagic → Actions → Release)

1. Add a CodeMagic secret called `GITHUB_TOKEN`. Use a GitHub personal access
   token with `repo` scope (a fine-grained token with Contents read/write also
   works). A PAT is required so the push from CodeMagic triggers Actions.
2. After each build, CodeMagic force-adds `Test App.ipa` and its checksum and
   pushes a `nightly ipa ...` commit to `main`.
3. That push runs `.github/workflows/release.yml`, which creates a
   `nightly-<run>-<attempt>` GitHub Release with the IPA attached and rewrites
   `apps.json` with the new download URL, size, and version date.
4. Add this URL as a source in AltStore/Sideloadly:

   `https://raw.githubusercontent.com/Neguy-spec/yes/main/apps.json`

You can also run the Actions workflow manually with **workflow_dispatch**.
The IPA is still unsigned, so AltStore/Sideloadly will sign it on install.

## Local build

```bash
swift build          # SwiftPM build of the same sources
bash FILES/build_ipa.sh   # macOS + Xcode only: device IPA in FILES/
```
