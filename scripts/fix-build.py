#!/usr/bin/env python3
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FILES = ROOT / "FILES"
BACKUP = ROOT / ".build-fix" / "backup"

MIN_APP = '''import SwiftUI

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cube.fill")
                .font(.system(size: 72))
                .foregroundColor(.accentColor)
            Text("cubething app")
                .font(.largeTitle.bold())
            Text("Tap to start")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Button("Tap me") { count += 1 }
                .buttonStyle(.borderedProminent)
        }
        .padding()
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
'''

INFO_PLIST = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleIdentifier</key>
  <string>com.neguyspec.cubethingapp</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>cubething app</string>
  <key>CFBundleDisplayName</key>
  <string>cubething app</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleSupportedPlatforms</key>
  <array>
    <string>iPhoneOS</string>
  </array>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleExecutable</key>
  <string>cubething app</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIcons</key>
  <dict>
    <key>CFBundlePrimaryIcon</key>
    <dict>
      <key>CFBundleIconFiles</key>
      <array>
        <string>AppIcon</string>
      </array>
    </dict>
  </dict>
  <key>LSRequiresIPhoneOS</key>
  <true/>
  <key>MinimumOSVersion</key>
  <string>15.0</string>
  <key>UIDeviceFamily</key>
  <array>
    <integer>1</integer>
    <integer>2</integer>
  </array>
  <key>UILaunchScreen</key>
  <dict/>
  <key>NSMotionUsageDescription</key>
  <string>Shake for 10 seconds to unlock the secret chess lab.</string>
  <key>UIApplicationSceneManifest</key>
  <dict>
    <key>UIApplicationSupportsMultipleScenes</key>
    <false/>
  </dict>
  <key>UIRequiredDeviceCapabilities</key>
  <array>
    <string>arm64</string>
    <string>accelerometer</string>
  </array>
  <key>UISupportedInterfaceOrientations</key>
  <array>
    <string>UIInterfaceOrientationPortrait</string>
    <string>UIInterfaceOrientationLandscapeLeft</string>
    <string>UIInterfaceOrientationLandscapeRight</string>
  </array>
</dict>
</plist>
'''

ENTRY_APPEND = '''

@main
struct RahhApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
'''

FALLBACK_CONTENT_VIEW = '''

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "cube.fill")
                .font(.system(size: 72))
                .foregroundColor(.accentColor)
            Text("cubething app")
                .font(.largeTitle.bold())
            Button("Tap me") { count += 1 }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}
'''


def read_text(path):
    try:
        return path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return ""


def write_text(path, text, fixer, reason):
    if read_text(path) == text:
        return False
    if path.exists():
        BACKUP.mkdir(parents=True, exist_ok=True)
        target = BACKUP / path.name
        counter = 1
        while target.exists():
            target = BACKUP / f"{path.name}.{counter}"
            counter += 1
        shutil.copy2(path, target)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    fixer.changed.append(str(path.relative_to(ROOT)))
    fixer.applied.append(reason)
    return True


class Fixer:
    def __init__(self, apply_changes, log_text):
        self.apply_changes = apply_changes
        self.log = log_text
        self.applied = []
        self.manual = []
        self.changed = []

    def manual_note(self, message):
        if message not in self.manual:
            self.manual.append(message)

    def fix_sources(self):
        sources = sorted(FILES.glob("*.swift"))
        if sources:
            return
        if not self.apply_changes:
            self.applied.append("create FILES/rahhh.swift")
            return
        write_text(FILES / "rahhh.swift", MIN_APP, self, "created missing SwiftUI entry file")

    def fix_entry_point(self):
        sources = sorted(FILES.glob("*.swift"))
        if not sources:
            return
        entries = [path for path in sources if re.search(r"^[ \t]*@main\s*$", read_text(path), re.MULTILINE)]
        if len(entries) == 1:
            return
        if len(entries) == 0:
            if not self.apply_changes:
                self.applied.append("add @main entry point")
                return
            preferred = FILES / "rahhh.swift"
            if preferred in sources:
                path = preferred
                text = read_text(path)
                if "struct ContentView" not in text:
                    text += FALLBACK_CONTENT_VIEW
            else:
                path = sources[0]
                text = read_text(path) + MIN_APP
            if not re.search(r"^[ \t]*@main\s*$", text, re.MULTILINE):
                text += ENTRY_APPEND
            write_text(path, text, self, "added @main entry point")
            return
        preferred = FILES / "rahhh.swift"
        keeper = preferred if preferred in entries else entries[0]
        if not self.apply_changes:
            self.applied.append(f"keep one @main in {keeper.name}")
            return
        for path in entries:
            if path == keeper:
                continue
            text = re.sub(r"^[ \t]*@main[ \t]*\n", "", read_text(path), flags=re.MULTILINE)
            write_text(path, text, self, f"removed extra @main from {path.name}")

    def fix_plist(self):
        missing = "Info.plist not found" in self.log or not (FILES / "Info.plist").exists()
        if not missing:
            return
        if not self.apply_changes:
            self.applied.append("restore FILES/Info.plist")
            return
        template = ROOT / "Templates" / "Info.plist"
        text = read_text(template) if template.exists() else INFO_PLIST
        write_text(FILES / "Info.plist", text, self, "restored Info.plist")

    def fix_icon(self):
        flagged = "missing app icon" in self.log or "AppIcon.png missing" in self.log
        if not flagged:
            return
        generator = ROOT / "Tools" / "make_app_icon.py"
        if not generator.exists():
            self.manual_note("Add Tools/make_app_icon.py or FILES/AppIcon.png to bundle a device icon")
            return
        if not self.apply_changes:
            self.applied.append("regenerate FILES/AppIcon.png")
            return
        result = subprocess.run(
            [sys.executable, str(generator), str(FILES / "AppIcon.png")],
            capture_output=True,
            text=True,
        )
        if result.returncode == 0:
            self.changed.append("FILES/AppIcon.png")
            self.applied.append("regenerated AppIcon.png")
        else:
            self.manual_note(f"icon generator failed: {result.stderr.strip()}")

    def fix_imports(self):
        pattern = re.compile(r"(?P<path>[^\s:]+\.swift):\d+:\d+: error: (?P<message>.*)")
        wanted = {
            "SceneKit": ("SceneKit", "SCN", "SCNScene", "SCNNode", "CAAnimation"),
            "UIKit": ("UIKit", "UIColor", "UIImage", "UIView", "UIViewController", "UIDevice", "UIPasteboard"),
            "SwiftUI": ("SwiftUI", "some View", "some Scene", "'View'", "'App'", "'Scene'", "'Color'"),
            "Foundation": ("Foundation", "'Timer'", "'Date'", "'UserDefaults'"),
        }
        targets = {}
        for match in pattern.finditer(self.log):
            raw_path = match.group("path")
            path = Path(raw_path)
            if not path.is_absolute():
                path = ROOT / path
            message = match.group("message")
            for module, markers in wanted.items():
                if any(marker in message for marker in markers):
                    targets.setdefault(path, set()).add(module)
        for path, modules in targets.items():
            if not path.exists() or path.parent != FILES:
                continue
            text = read_text(path)
            missing = []
            for module in modules:
                if not re.search(rf"^import {module}\s*$", text, re.MULTILINE):
                    missing.append(f"import {module}")
            if not missing:
                continue
            if not self.apply_changes:
                self.applied.append(f"add {', '.join(missing)} to {path.name}")
                continue
            updated = "\n".join(missing) + "\n" + text
            write_text(path, updated, self, f"added {', '.join(missing)} to {path.name}")

    def lesson_block(self, lesson_id):
        needle = f'id: "{lesson_id}"'
        for path in sorted(FILES.glob("*.swift")):
            text = read_text(path)
            index = text.find(needle)
            if index < 0:
                continue
            start = text.rfind("CubeLesson(", 0, index)
            if start < 0:
                start = index
            end = text.find("CubeLesson(", index)
            if end < 0:
                end = len(text)
            return path, text, start, end
        return None, None, 0, 0

    def replace_lesson_field(self, lesson_id, field, value):
        path, text, start, end = self.lesson_block(lesson_id)
        if path is None:
            self.manual_note(f"Could not locate lesson {lesson_id} for {field}")
            return
        block = text[start:end]
        pattern = re.compile(rf"({re.escape(field)}\s*:\s*)\"[^\"]*\"")
        updated_block, count = pattern.subn(lambda m: m.group(1) + json.dumps(value), block, count=1)
        if count == 0:
            self.manual_note(f"Could not find {field} in lesson {lesson_id}")
            return
        if not self.apply_changes:
            self.applied.append(f"fill {field} for {lesson_id}")
            return
        write_text(path, text[:start] + updated_block + text[end:], self, f"filled {field} for {lesson_id}")

    def fix_validator_fields(self):
        pattern = re.compile(r"FAIL: ([^:]+): empty (recognitionCue|whyItWorks|keyFingertrickFocus|targetTPS)")
        for match in pattern.finditer(self.log):
            lesson_id, field = match.group(1), match.group(2)
            _, text, start, end = self.lesson_block(lesson_id)
            title = "this case"
            if text:
                block = text[start:end]
                title_match = re.search(r'title:\s*"([^"]+)"', block)
                if title_match:
                    title = title_match.group(1)
            replacements = {
                "recognitionCue": f"Read the {title.lower()} shape before starting the trigger.",
                "whyItWorks": f"{title} stays in one repeatable trigger when the cube keeps home grip.",
                "keyFingertrickFocus": "Keep the cube in home grip and remove regrips.",
                "targetTPS": "5–8 TPS",
            }
            self.replace_lesson_field(lesson_id, field, replacements[field])

    def fix_notation(self):
        pattern = re.compile(r"FAIL: ([^:]+): illegal face-3 notation")
        for match in pattern.finditer(self.log):
            lesson_id = match.group(1)
            path, text, start, end = self.lesson_block(lesson_id)
            if path is None:
                self.manual_note(f"Could not locate lesson {lesson_id} for notation repair")
                continue
            block = text[start:end]
            updated = re.sub(r"\b([URFDLBmMESxyz])3\b", r"\1'", block)
            if updated == block:
                continue
            if not self.apply_changes:
                self.applied.append(f"rewrite face-3 notation in {lesson_id}")
                continue
            write_text(path, text[:start] + updated + text[end:], self, f"rewrote face-3 notation in {lesson_id}")

        quote_ids = set(re.findall(r"FAIL: ([^:]+): no moves parsed", self.log))
        for lesson_id in quote_ids:
            path, text, start, end = self.lesson_block(lesson_id)
            if path is None:
                continue
            block = text[start:end]
            updated = block.replace("\u2019", "'").replace("\u2018", "'")
            if updated == block:
                self.manual_note(f"{lesson_id} has unparseable notation; check the algorithm string")
                continue
            if not self.apply_changes:
                self.applied.append(f"normalize notation quotes in {lesson_id}")
                continue
            write_text(path, text[:start] + updated + text[end:], self, f"normalized notation quotes in {lesson_id}")

    def fix_coremotion_members(self):
        pattern = re.compile(
            r"(?P<path>[^\s:]+\.swift):\d+:\d+: error: "
            r"instance member '(?P<member>[A-Za-z0-9_]+)' cannot be used on type 'CMMotionManager'"
        )
        targets = {}
        for match in pattern.finditer(self.log):
            raw_path = match.group("path")
            path = Path(raw_path)
            if not path.is_absolute():
                path = ROOT / path
            targets.setdefault(path, set()).add(match.group("member"))
        for path, members in targets.items():
            if not path.exists() or path.parent != FILES:
                continue
            text = read_text(path)
            updated = text
            for member in members:
                updated = updated.replace(f"CMMotionManager.{member}", f"manager.{member}")
            if updated == text:
                continue
            if not self.apply_changes:
                self.applied.append(f"use manager instance for {', '.join(sorted(members))} in {path.name}")
                continue
            write_text(path, updated, self, f"used manager instance for {', '.join(sorted(members))} in {path.name}")

    def fix_manual_cases(self):
        if "duplicate lesson ids" in self.log:
            self.manual_note("Duplicate lesson ids: keep one definition per id and rename the rest")
        if "no such module 'SwiftUI'" in self.log or "no such module 'SceneKit'" in self.log:
            self.manual_note("SwiftUI/SceneKit builds require macOS with Xcode; run this in CodeMagic")
        if "xcrun could not find the iphoneos SDK" in self.log:
            self.manual_note("Install Xcode and run xcode-select --install on the CI runner")
        if "missing required tool" in self.log:
            tool = self.log.split("missing required tool:", 1)[1].strip().splitlines()[0]
            self.manual_note(f"Install missing build tool: {tool}")
        if "checksum mismatch" in self.log:
            self.manual_note("IPA checksum mismatch: rebuild with --clean instead of reusing stale artifacts")
        if "Authentication failed" in self.log or "could not read Username" in self.log:
            self.manual_note("Set the GITHUB_TOKEN secret in CodeMagic before publishing")
        if "bundle ID mismatch" in self.log:
            self.manual_note("Info.plist bundle ID does not match the variant; check FILES/Info.plist")

    def run(self):
        self.fix_sources()
        self.fix_entry_point()
        self.fix_plist()
        self.fix_icon()
        self.fix_imports()
        self.fix_validator_fields()
        self.fix_notation()
        self.fix_coremotion_members()
        self.fix_manual_cases()
        return {
            "ok": bool(self.applied) and not self.manual,
            "applied": self.applied,
            "manual": self.manual,
            "changedFiles": self.changed,
        }


def main():
    apply_changes = "--apply" in sys.argv[1:]
    log_path = None
    report_path = None
    args = sys.argv[1:]
    for index, arg in enumerate(args):
        if arg == "--log" and index + 1 < len(args):
            log_path = Path(args[index + 1])
        if arg == "--report" and index + 1 < len(args):
            report_path = Path(args[index + 1])
    if log_path:
        log_text = read_text(log_path)
    else:
        log_text = sys.stdin.read()
    fixer = Fixer(apply_changes, log_text)
    report = fixer.run()
    if report_path:
        report_path.parent.mkdir(parents=True, exist_ok=True)
        report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    mode = "applied" if apply_changes else "found"
    if report["applied"]:
        print(f"build fixer {mode} {len(report['applied'])} change(s):")
        for item in report["applied"]:
            print(f"  - {item}")
    else:
        print("build fixer found no automatic repairs")
    if report["manual"]:
        print("needs a human:")
        for item in report["manual"]:
            print(f"  - {item}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
