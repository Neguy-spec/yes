"""cubething Sideloader backend.

Pure-stdlib core used by the local web UI. It installs the Apple device stack
and drivers, keeps a private pymobiledevice3 install for talking to iOS, and
performs installs / device restarts. Everything is designed to degrade with a
clear message instead of crashing the server.
"""

from __future__ import annotations

import ctypes
import json
import os
import plistlib
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request
import zipfile
from pathlib import Path
from typing import Any, Callable, Dict, Iterable, List, Optional

APP_NAME = "cubething Sideloader"
VERSION = "1.0.0"
PYMOBILEDEVICE3_SPEC = "pymobiledevice3>=11,<12"
LIBIMOBILEDEVICE_API = "https://api.github.com/repos/jrjr/libimobiledevice-windows/releases/latest"
DEFAULT_TIMEOUT = 300
LONG_TIMEOUT = 1800

IS_WINDOWS = os.name == "nt"
IS_MAC = sys.platform == "darwin"
IS_LINUX = sys.platform.startswith("linux")

Log = Optional[Callable[[str], None]]


# ---------------------------------------------------------------------------
# small helpers


def platform_name() -> str:
    if IS_WINDOWS:
        return "windows"
    if IS_MAC:
        return "macos"
    if IS_LINUX:
        return "linux"
    return sys.platform


def platform_label() -> str:
    return {
        "windows": "Windows",
        "macos": "macOS",
        "linux": "Linux",
    }.get(platform_name(), sys.platform)


def data_dir() -> Path:
    if IS_WINDOWS:
        base = os.environ.get("LOCALAPPDATA") or str(Path.home() / "AppData" / "Local")
        path = Path(base) / "cubething-sideloader"
    else:
        path = Path.home() / ".cubething-sideloader"
    path.mkdir(parents=True, exist_ok=True)
    return path


def app_dir() -> Path:
    return Path(__file__).resolve().parent.parent


def uploads_dir() -> Path:
    path = data_dir() / "uploads"
    path.mkdir(parents=True, exist_ok=True)
    return path


def venv_dir() -> Path:
    return data_dir() / "venv"


def libimobiledevice_dir() -> Path:
    return data_dir() / "libimobiledevice"


def venv_python() -> Path:
    if IS_WINDOWS:
        return venv_dir() / "Scripts" / "python.exe"
    return venv_dir() / "bin" / "python"


def is_admin() -> bool:
    if IS_WINDOWS:
        try:
            return bool(ctypes.windll.shell32.IsUserAnAdmin())
        except Exception:
            return False
    try:
        return os.geteuid() == 0
    except AttributeError:
        return False


def _creation_flags() -> int:
    if IS_WINDOWS:
        return getattr(subprocess, "CREATE_NO_WINDOW", 0)
    return 0


def _log(log: Log, message: str) -> None:
    if log:
        try:
            log(message)
        except Exception:
            pass


def run(cmd: Iterable[Any], log: Log = None, timeout: int = DEFAULT_TIMEOUT,
        cwd: Optional[Path] = None, env: Optional[Dict[str, str]] = None) -> Dict[str, Any]:
    """Run a command, capture combined output, never raise for a non-zero exit."""
    argv = [str(part) for part in cmd]
    _log(log, "$ " + " ".join(argv))
    try:
        proc = subprocess.run(
            argv,
            cwd=str(cwd) if cwd else None,
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            errors="replace",
            timeout=timeout,
            creationflags=_creation_flags(),
        )
        output = proc.stdout or ""
        for line in output.splitlines():
            _log(log, line)
        return {"ok": proc.returncode == 0, "code": proc.returncode, "output": output}
    except FileNotFoundError:
        _log(log, "not found: " + argv[0])
        return {"ok": False, "code": 127, "output": "not found: " + argv[0]}
    except subprocess.TimeoutExpired:
        _log(log, "timed out after {}s: {}".format(timeout, argv[0]))
        return {"ok": False, "code": 124, "output": "timed out"}
    except Exception as exc:  # pragma: no cover - defensive
        _log(log, "error running {}: {}".format(argv[0], exc))
        return {"ok": False, "code": 1, "output": str(exc)}


def run_stream(cmd: Iterable[Any], log: Log = None, timeout: int = LONG_TIMEOUT,
               cwd: Optional[Path] = None) -> Dict[str, Any]:
    """Run a command and stream each output line to the caller."""
    argv = [str(part) for part in cmd]
    _log(log, "$ " + " ".join(argv))
    try:
        proc = subprocess.Popen(
            argv,
            cwd=str(cwd) if cwd else None,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            errors="replace",
            bufsize=1,
            creationflags=_creation_flags(),
        )
    except FileNotFoundError:
        _log(log, "not found: " + argv[0])
        return {"ok": False, "code": 127, "output": "not found: " + argv[0]}
    except Exception as exc:  # pragma: no cover - defensive
        _log(log, "error starting {}: {}".format(argv[0], exc))
        return {"ok": False, "code": 1, "output": str(exc)}

    started = time.time()
    lines: List[str] = []
    assert proc.stdout is not None
    try:
        while True:
            line = proc.stdout.readline()
            if line:
                clean = line.rstrip()
                if clean:
                    lines.append(clean)
                    _log(log, clean)
            elif proc.poll() is not None:
                break
            if time.time() - started > timeout:
                proc.kill()
                _log(log, "timed out after {}s: {}".format(timeout, argv[0]))
                return {"ok": False, "code": 124, "output": "\n".join(lines)}
        code = proc.wait(timeout=10)
    except Exception as exc:  # pragma: no cover - defensive
        try:
            proc.kill()
        except Exception:
            pass
        _log(log, "error: {}".format(exc))
        return {"ok": False, "code": 1, "output": str(exc)}
    return {"ok": code == 0, "code": code, "output": "\n".join(lines)}


def human_size(num: float) -> str:
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if abs(num) < 1024.0:
            if unit == "B":
                return "{} {}".format(int(num), unit)
            return "{:.1f} {}".format(num, unit)
        num /= 1024.0
    return "{:.1f} PB".format(num)


def _find_in_dirs(name: str, dirs: Iterable[Path]) -> Optional[Path]:
    exe = name + ".exe" if IS_WINDOWS and not name.endswith(".exe") else name
    for directory in dirs:
        candidate = Path(directory) / exe
        if candidate.is_file():
            return candidate
    found = shutil.which(name)
    return Path(found) if found else None


def find_tool(name: str) -> Optional[Path]:
    dirs: List[Path] = []
    if IS_WINDOWS:
        dirs.append(libimobiledevice_dir())
        dirs.append(venv_dir() / "Scripts")
        for env_name in ("ProgramFiles", "ProgramFiles(x86)", "ProgramW6432"):
            base = os.environ.get(env_name)
            if base:
                dirs.append(Path(base) / "libimobiledevice")
    else:
        dirs.append(venv_dir() / "bin")
    return _find_in_dirs(name, dirs)


def pmd_command() -> Optional[List[str]]:
    """Return a command that runs pymobiledevice3, preferring our private venv."""
    vpy = venv_python()
    if vpy.is_file():
        check = run([vpy, "-c", "import pymobiledevice3"], timeout=30)
        if check["ok"]:
            return [str(vpy), "-m", "pymobiledevice3"]
    found = shutil.which("pymobiledevice3")
    if found:
        return [found]
    return None


def pmd_python() -> str:
    """Return a Python interpreter that can import pymobiledevice3."""
    vpy = venv_python()
    if vpy.is_file():
        check = run([vpy, "-c", "import pymobiledevice3"], timeout=30)
        if check["ok"]:
            return str(vpy)
    found = shutil.which("pymobiledevice3")
    if found:
        try:
            first = Path(found).read_text(encoding="utf-8", errors="replace").splitlines()[0]
            if first.startswith("#!"):
                parts = shlex.split(first[2:].strip())
                if parts:
                    return parts[0]
        except Exception:
            pass
    return sys.executable


def _pymobiledevice3_version() -> Optional[str]:
    cmd = pmd_command()
    if not cmd:
        return None
    result = run(cmd + ["--help"], timeout=30)
    if not result["ok"]:
        return "installed"
    return "installed (private)" if venv_python().is_file() else "installed"


# ---------------------------------------------------------------------------
# IPA inspection


def inspect_ipa(path: Path) -> Dict[str, Any]:
    path = Path(path).expanduser()
    info: Dict[str, Any] = {
        "path": str(path),
        "name": path.name,
        "size": 0,
        "sizeLabel": "?",
        "valid": False,
        "signed": False,
        "bundleIdentifier": "",
        "version": "",
        "build": "",
        "displayName": "",
        "executable": "",
        "minimumOS": "",
        "error": "",
    }
    try:
        if not path.is_file():
            info["error"] = "File not found"
            return info
        info["size"] = path.stat().st_size
        info["sizeLabel"] = human_size(info["size"])
        if path.suffix.lower() != ".ipa":
            info["error"] = "Not an .ipa file"
            return info
        with zipfile.ZipFile(str(path)) as archive:
            names = archive.namelist()
            plist_name = ""
            app_prefix = ""
            for name in names:
                if name.startswith("Payload/") and name.count("/") >= 2 and name.endswith("/Info.plist"):
                    parts = name.split("/")
                    if len(parts) == 3:
                        plist_name = name
                        app_prefix = parts[1] + "/"
                        break
            if not plist_name:
                info["error"] = "IPA has no Payload/<App>.app/Info.plist"
                return info
            raw = archive.read(plist_name)
            if len(raw) > 2 * 1024 * 1024:
                info["error"] = "Info.plist is unexpectedly large"
                return info
            plist = plistlib.loads(raw)
            info["bundleIdentifier"] = plist.get("CFBundleIdentifier", "")
            info["version"] = plist.get("CFBundleShortVersionString", "")
            info["build"] = plist.get("CFBundleVersion", "")
            info["displayName"] = (
                plist.get("CFBundleDisplayName")
                or plist.get("CFBundleName")
                or path.stem
            )
            info["executable"] = plist.get("CFBundleExecutable", "")
            info["minimumOS"] = plist.get("MinimumOSVersion", "")
            prefix = "Payload/" + app_prefix
            info["signed"] = any(
                name.startswith(prefix + "_CodeSignature/")
                or name == prefix + "embedded.mobileprovision"
                or name.startswith(prefix + "SC_Info/")
                for name in names
            )
            info["valid"] = True
            return info
    except zipfile.BadZipFile:
        info["error"] = "File is not a valid zip / IPA"
    except Exception as exc:  # pragma: no cover - defensive
        info["error"] = str(exc)
    return info


def find_nearby_ipas(limit: int = 12) -> List[Dict[str, Any]]:
    roots = [app_dir(), app_dir().parent, uploads_dir(), Path.cwd()]
    seen = set()
    found: List[Dict[str, Any]] = []
    for root in roots:
        try:
            for candidate in sorted(root.glob("*.ipa")):
                key = str(candidate.resolve())
                if key in seen:
                    continue
                seen.add(key)
                info = inspect_ipa(candidate)
                found.append({
                    "path": info["path"],
                    "name": info["name"],
                    "size": info["size"],
                    "sizeLabel": info["sizeLabel"],
                    "bundleIdentifier": info["bundleIdentifier"],
                    "version": info["version"],
                    "signed": info["signed"],
                    "valid": info["valid"],
                })
                if len(found) >= limit:
                    return found
        except Exception:
            continue
    return found


# ---------------------------------------------------------------------------
# Windows driver installation


def windows_reboot_required() -> bool:
    if not IS_WINDOWS:
        return False
    try:
        import winreg
    except Exception:
        return False

    def key_exists(key_path: str) -> bool:
        try:
            key = winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, key_path)
        except OSError:
            return False
        except Exception:
            return False
        try:
            winreg.CloseKey(key)
        except Exception:
            pass
        return True

    if key_exists(r"SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"):
        return True
    if key_exists(r"SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired"):
        return True
    try:
        with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"SYSTEM\CurrentControlSet\Control\Session Manager") as key:
            value, _ = winreg.QueryValueEx(key, "PendingFileRenameOperations")
            if value:
                return True
    except Exception:
        pass
    return False


def apple_driver_dirs() -> List[Path]:
    dirs: List[Path] = []
    if not IS_WINDOWS:
        return dirs
    bases = []
    for env_name in ("ProgramFiles", "ProgramFiles(x86)", "ProgramW6432"):
        base = os.environ.get(env_name)
        if base:
            bases.append(Path(base))
    for base in bases:
        candidate = base / "Common Files" / "Apple" / "Mobile Device Support" / "Drivers"
        if candidate.is_dir() and candidate not in dirs:
            dirs.append(candidate)
    return dirs


def apple_driver_infs() -> List[Path]:
    infs: List[Path] = []
    seen = set()
    for directory in apple_driver_dirs():
        for inf in sorted(directory.rglob("*.inf")):
            key = str(inf).lower()
            if key not in seen:
                seen.add(key)
                infs.append(inf)
    return infs


def _winget_install(package_id: str, name: str, log: Log) -> bool:
    winget = find_tool("winget")
    if not winget:
        _log(log, "winget is not available; cannot install {}".format(name))
        return False
    result = run(
        [
            str(winget), "install", "--id", package_id, "--exact", "--silent",
            "--accept-package-agreements", "--accept-source-agreements",
            "--disable-interactivity", "--source", "winget",
        ],
        log=log,
        timeout=LONG_TIMEOUT,
    )
    # 0 = success, -1978335189 = already installed/update not applicable
    if result["ok"] or result["code"] in (-1978335189, 2316632107):
        _log(log, "{} is installed".format(name))
        return True
    _log(log, "{} installer returned {}".format(name, result["code"]))
    return False


def _download(url: str, dest: Path, log: Log, timeout: int = 120) -> bool:
    _log(log, "downloading {}".format(url))
    try:
        request = urllib.request.Request(url, headers={"User-Agent": "cubething-sideloader/" + VERSION})
        with urllib.request.urlopen(request, timeout=timeout) as response, open(dest, "wb") as handle:
            shutil.copyfileobj(response, handle, length=1024 * 256)
        return True
    except Exception as exc:
        _log(log, "download failed: {}".format(exc))
        return False


def _safe_extract(archive: zipfile.ZipFile, dest: Path) -> bool:
    dest = dest.resolve()
    prefix = str(dest) + os.sep
    for member in archive.infolist():
        target = (dest / member.filename).resolve()
        if str(target) != str(dest) and not str(target).startswith(prefix):
            return False
    archive.extractall(str(dest))
    return True


def install_libimobiledevice_windows(log: Log = None) -> bool:
    target = libimobiledevice_dir()
    if find_tool("idevice_id"):
        _log(log, "libimobiledevice tools already available")
        return True
    try:
        request = urllib.request.Request(LIBIMOBILEDEVICE_API, headers={"User-Agent": "cubething-sideloader/" + VERSION})
        with urllib.request.urlopen(request, timeout=60) as response:
            release = json.load(response)
        assets = release.get("assets") or []
        url = ""
        for asset in assets:
            name = asset.get("name", "").lower()
            if name.endswith(".zip") and ("w64" in name or "x64" in name or "win" in name):
                url = asset.get("browser_download_url", "")
                break
        if not url:
            for asset in assets:
                if asset.get("name", "").lower().endswith(".zip"):
                    url = asset.get("browser_download_url", "")
                    break
        if not url:
            _log(log, "no Windows libimobiledevice zip in the latest release")
            return False
        target.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(prefix="cubething-imb-") as temp:
            archive_path = Path(temp) / "libimobiledevice.zip"
            if not _download(url, archive_path, log):
                return False
            with zipfile.ZipFile(str(archive_path)) as archive:
                if not _safe_extract(archive, target):
                    _log(log, "refusing to extract an unsafe archive")
                    return False
        _log(log, "installed libimobiledevice tools to {}".format(target))
        return True
    except Exception as exc:
        _log(log, "could not install libimobiledevice tools: {}".format(exc))
        return False


def _restart_windows_service(name: str, log: Log) -> None:
    sc = find_tool("sc")
    if not sc:
        return
    run([str(sc), "stop", name], log=log, timeout=60)
    run([str(sc), "start", name], log=log, timeout=60)


def _windows_service_running(name: str) -> bool:
    sc = find_tool("sc")
    if not sc:
        return False
    result = run([str(sc), "query", name], timeout=30)
    output = (result["output"] or "").upper()
    return result["ok"] and "RUNNING" in output


def _itunes_bundle_fallback(log: Log) -> bool:
    """Install Apple's own iTunes bundle when winget cannot provide it."""
    if apple_driver_dirs():
        return True
    installer_url = "https://www.apple.com/itunes/download/win64"
    with tempfile.TemporaryDirectory(prefix="cubething-itunes-") as temp:
        installer = Path(temp) / "iTunes64Setup.exe"
        if not _download(installer_url, installer, log, timeout=600):
            _log(log, "iTunes fallback download failed; install iTunes manually from apple.com/itunes")
            return False
        if installer.stat().st_size < 1024 * 1024:
            _log(log, "the iTunes fallback download was not an installer")
            return False
        _log(log, "running the Apple iTunes installer quietly")
        result = run([str(installer), "/quiet", "/norestart"], log=log, timeout=LONG_TIMEOUT)
    # 3010 = success, reboot required.
    return result["ok"] or result["code"] in (0, 3010)


def setup_windows(log: Log = None) -> Dict[str, Any]:
    steps: List[str] = []
    installed_driver_count = 0
    if not is_admin():
        return {
            "ok": False,
            "needsAdmin": True,
            "message": "Administrator rights are required to install Apple drivers. Close the app and relaunch it as administrator.",
            "steps": steps,
        }

    _log(log, "Installing Apple Mobile Device Support and iTunes (this also provides the Apple USB driver).")
    amds_ok = _winget_install("Apple.AppleMobileDeviceSupport", "Apple Mobile Device Support", log)
    steps.append("Apple Mobile Device Support")
    itunes_ok = _winget_install("Apple.iTunes", "iTunes", log)
    steps.append("iTunes")
    if not amds_ok and not itunes_ok:
        _log(log, "winget could not install the Apple stack; trying Apple's iTunes bundle.")
        if _itunes_bundle_fallback(log):
            steps.append("iTunes bundle fallback")
    _winget_install("iOSGods.Sideloadly", "Sideloadly", log)
    steps.append("Sideloadly (signing helper)")

    # The driver folder can appear a moment after the installer finishes.
    for _ in range(6):
        if apple_driver_infs():
            break
        time.sleep(2)

    infs = apple_driver_infs()
    pnputil = find_tool("pnputil")
    if infs and pnputil:
        _log(log, "Installing {} Apple driver package(s).".format(len(infs)))
        for inf in infs:
            result = run([str(pnputil), "/add-driver", str(inf), "/install"], log=log, timeout=180)
            if result["ok"]:
                installed_driver_count += 1
        steps.append("Apple USB drivers ({})".format(installed_driver_count))
    elif not infs:
        _log(log, "Apple driver folder not found; check the setup log and install iTunes manually if needed.")

    if pnputil:
        run([str(pnputil), "/scan-devices"], log=log, timeout=120)
        steps.append("Hardware rescan")

    for service in ("Apple Mobile Device Service", "iPod Service"):
        _restart_windows_service(service, log)
    steps.append("Apple services restarted")

    install_libimobiledevice_windows(log)
    steps.append("libimobiledevice tools")

    service_ok = _windows_service_running("Apple Mobile Device Service")
    if not infs and not service_ok:
        return {
            "ok": False,
            "needsAdmin": False,
            "driversInstalled": installed_driver_count,
            "steps": steps,
            "message": (
                "Apple Mobile Device Support was not installed. Install iTunes from "
                "apple.com/itunes, then run setup again."
            ),
        }

    return {
        "ok": True,
        "needsAdmin": False,
        "driversInstalled": installed_driver_count,
        "needsRestart": windows_reboot_required() or installed_driver_count > 0,
        "steps": steps,
        "message": "Apple drivers are installed.",
    }


# ---------------------------------------------------------------------------
# macOS / Linux setup


def _run_privileged(cmd: List[str], log: Log, timeout: int = LONG_TIMEOUT) -> Dict[str, Any]:
    """Run a command with sudo/pkexec when not already root."""
    if not IS_WINDOWS and not is_admin():
        if shutil.which("sudo"):
            result = run(["sudo", "-n"] + cmd, log=log, timeout=timeout)
            if result["ok"] or "password is required" not in (result["output"] or "").lower():
                return result
        if shutil.which("pkexec"):
            return run(["pkexec"] + cmd, log=log, timeout=timeout)
        return {"ok": False, "code": 1, "output": "root privileges are required"}
    return run(cmd, log=log, timeout=timeout)


def _brew_install(packages: List[str], log: Log) -> None:
    brew = shutil.which("brew")
    if not brew:
        _log(log, "Homebrew is not installed; skipping: " + ", ".join(packages))
        return
    run([brew, "install"] + packages, log=log, timeout=LONG_TIMEOUT)


def setup_macos(log: Log = None) -> Dict[str, Any]:
    steps: List[str] = []
    _brew_install(["libimobiledevice", "ideviceinstaller"], log)
    steps.extend(["libimobiledevice", "ideviceinstaller"])
    _log(log, "macOS already provides the usbmuxd device service.")
    return {
        "ok": True,
        "needsAdmin": False,
        "needsRestart": False,
        "steps": steps,
        "message": "Apple mobile tools are ready.",
    }


def setup_linux(log: Log = None) -> Dict[str, Any]:
    steps: List[str] = []
    if shutil.which("apt-get"):
        _run_privileged(["apt-get", "update", "-qq"], log)
        packages = ["libimobiledevice-utils", "usbmuxd", "ideviceinstaller", "libusbmuxd-tools"]
        available = []
        for package in packages:
            check = run(["apt-cache", "show", package], timeout=30)
            if check["ok"]:
                available.append(package)
        if available:
            _run_privileged(["apt-get", "install", "-y"] + available, log)
            steps.extend(available)
    elif shutil.which("dnf"):
        _run_privileged(["dnf", "install", "-y", "libimobiledevice", "usbmuxd", "ideviceinstaller"], log)
        steps.append("libimobiledevice / usbmuxd")
    elif shutil.which("pacman"):
        _run_privileged(["pacman", "-Sy", "--needed", "--noconfirm", "libimobiledevice", "usbmuxd", "ideviceinstaller"], log)
        steps.append("libimobiledevice / usbmuxd")
    elif shutil.which("zypper"):
        _run_privileged(["zypper", "--non-interactive", "install", "libimobiledevice", "usbmuxd", "ideviceinstaller"], log)
        steps.append("libimobiledevice / usbmuxd")
    else:
        _log(log, "No supported package manager found; install libimobiledevice and usbmuxd manually.")

    rule = Path("/etc/udev/rules.d/39-libimobiledevice.rules")
    if not rule.exists():
        _log(log, "Adding the Apple USB udev rule.")
        script = (
            "printf '%s\\n' '# Apple mobile devices' "
            "'SUBSYSTEM==\"usb\", ATTR{idVendor}==\"05ac\", MODE=\"0666\", GROUP=\"plugdev\", TAG+=\"uaccess\"' "
            "> " + str(rule) + " && udevadm control --reload-rules && udevadm trigger"
        )
        _run_privileged(["sh", "-c", script], log)
        steps.append("Apple USB udev rule")

    if shutil.which("systemctl"):
        _run_privileged(["systemctl", "enable", "--now", "usbmuxd"], log)
        _run_privileged(["systemctl", "restart", "usbmuxd"], log)
        steps.append("usbmuxd")

    return {
        "ok": True,
        "needsAdmin": False,
        "needsRestart": False,
        "steps": steps,
        "message": "Apple mobile tools are ready.",
    }


# ---------------------------------------------------------------------------
# pymobiledevice3 bootstrap


def ensure_pymobiledevice3(log: Log = None) -> Dict[str, Any]:
    existing = pmd_command()
    if existing:
        _log(log, "pymobiledevice3 is already installed")
        return {"ok": True, "command": existing, "installed": False}

    vpy = venv_python()
    if not vpy.is_file():
        _log(log, "Creating a private Python environment at {}".format(venv_dir()))
        venv_dir().parent.mkdir(parents=True, exist_ok=True)
        result = run([sys.executable, "-m", "venv", str(venv_dir())], log=log, timeout=300)
        if not result["ok"] or not vpy.is_file():
            return {
                "ok": False,
                "message": "Could not create a Python virtual environment. Install Python 3.9+ with the venv module.",
            }

    _log(log, "Installing pymobiledevice3 (pure-Python iOS device communication).")
    run([vpy, "-m", "pip", "install", "--upgrade", "pip"], log=log, timeout=600)
    result = run([vpy, "-m", "pip", "install", "--upgrade", PYMOBILEDEVICE3_SPEC], log=log, timeout=LONG_TIMEOUT)
    if not result["ok"]:
        return {"ok": False, "message": "pymobiledevice3 install failed. Check the log for the pip error."}

    check = run([vpy, "-c", "import pymobiledevice3"], timeout=60)
    if not check["ok"]:
        return {"ok": False, "message": "pymobiledevice3 installed but cannot be imported."}
    return {"ok": True, "command": [str(vpy), "-m", "pymobiledevice3"], "installed": True}


# ---------------------------------------------------------------------------
# device discovery


def _probe_with_pymobiledevice3(log: Log = None) -> Optional[List[Dict[str, Any]]]:
    cmd = pmd_command()
    probe = Path(__file__).with_name("device_probe.py")
    if not cmd or not probe.is_file():
        return None
    interpreter = pmd_python()
    result = run([interpreter, str(probe)], log=None, timeout=45)
    if not result["ok"]:
        _log(log, "device probe failed: " + (result["output"] or "")[:300])
        return None
    combined = result["output"] or ""
    text = combined.strip()
    marker = "__CUBETHING_JSON__"
    if marker in text:
        text = text.split(marker, 1)[1].splitlines()[0]
    if not text:
        return []
    try:
        parsed = json.loads(text)
        if not isinstance(parsed, list):
            return None
        if not parsed and (
            "usbmuxd unavailable" in combined.lower()
            or "pymobiledevice3 unavailable" in combined.lower()
        ):
            # The private engine could not reach usbmuxd; let the
            # libimobiledevice fallback look for the device instead.
            return None
        return parsed
    except Exception:
        return None


def _probe_with_idevice(log: Log = None) -> List[Dict[str, Any]]:
    idevice_id = find_tool("idevice_id")
    if not idevice_id:
        return []
    result = run([str(idevice_id), "-l"], timeout=20)
    if not result["ok"]:
        return []
    devices = []
    for line in (result["output"] or "").splitlines():
        udid = line.strip()
        if not udid:
            continue
        item: Dict[str, Any] = {"udid": udid, "connection": "USB", "usb": True}
        for key in ("DeviceName", "ProductType", "ProductVersion", "BuildVersion", "ModelNumber"):
            tool = find_tool("ideviceinfo")
            if not tool:
                break
            value = run([str(tool), "-u", udid, "-k", key], timeout=15)
            if value["ok"]:
                item[key] = (value["output"] or "").strip().splitlines()[0] if value["output"] else ""
        item["name"] = item.pop("DeviceName", "") or "iOS Device"
        item["productType"] = item.pop("ProductType", "")
        item["productVersion"] = item.pop("ProductVersion", "")
        devices.append(item)
    return devices


def list_devices(log: Log = None) -> List[Dict[str, Any]]:
    devices = _probe_with_pymobiledevice3(log)
    if devices is None:
        devices = _probe_with_idevice(log)
    normalized = []
    for device in devices:
        if not isinstance(device, dict):
            continue
        normalized.append({
            "udid": device.get("udid") or device.get("serial") or "",
            "name": device.get("name") or device.get("DeviceName") or "iOS Device",
            "productType": device.get("productType") or device.get("ProductType") or "",
            "productVersion": device.get("productVersion") or device.get("ProductVersion") or "",
            "buildVersion": device.get("buildVersion") or device.get("BuildVersion") or "",
            "model": device.get("model") or "",
            "connection": device.get("connection") or "USB",
            "usb": bool(device.get("usb", True)),
            "error": device.get("error") or "",
        })
    return normalized


# ---------------------------------------------------------------------------
# install / restart


def install_ipa(path: str, udid: str = "", force: bool = False, log: Log = None) -> Dict[str, Any]:
    info = inspect_ipa(Path(path))
    if not info["valid"]:
        return {"ok": False, "code": "invalid", "message": info["error"] or "Invalid IPA", "ipa": info}
    if not info["signed"] and not force:
        return {
            "ok": False,
            "code": "unsigned",
            "message": (
                "This IPA is not signed. iOS only installs IPAs signed with an Apple "
                "ID or a development certificate. Open Sideloadly to sign and install it, "
                "or use Force install on a jailbroken device."
            ),
            "ipa": info,
        }

    devices = list_devices(log)
    if not devices:
        return {"ok": False, "code": "no_device", "message": "No iPhone or iPad is connected.", "ipa": info}
    if not udid:
        udid = devices[0]["udid"]
    if not any(device["udid"] == udid for device in devices):
        return {"ok": False, "code": "device_missing", "message": "That device is no longer connected.", "ipa": info}

    _log(log, "Installing {} on {}.".format(info["name"], udid))
    command = pmd_command()
    last_error = ""
    if command:
        result = run_stream(command + ["apps", "install", "--udid", udid, info["path"]], log=log, timeout=LONG_TIMEOUT)
        if result["ok"]:
            return {
                "ok": True,
                "message": "Installed {}.".format(info["displayName"] or info["name"]),
                "ipa": info,
                "udid": udid,
                "restartDeviceSuggested": True,
            }
        last_error = (result["output"] or "").strip().splitlines()[-1:] or []
        last_error = last_error[0] if last_error else ""
        if "unsigned" not in (result["output"] or "").lower() and not force:
            return {"ok": False, "code": "install_failed", "message": "The install failed. Check the log for the device response.", "ipa": info}

    installer = find_tool("ideviceinstaller")
    if installer:
        # libimobiledevice 1.2 uses subcommands; 1.1 uses -i.
        result = run_stream([str(installer), "-u", udid, "-i", info["path"]], log=log, timeout=LONG_TIMEOUT)
        if not result["ok"]:
            result = run_stream([str(installer), "install", "--udid", udid, info["path"]], log=log, timeout=LONG_TIMEOUT)
        if result["ok"]:
            return {
                "ok": True,
                "message": "Installed {}.".format(info["displayName"] or info["name"]),
                "ipa": info,
                "udid": udid,
                "restartDeviceSuggested": True,
            }
        return {"ok": False, "code": "install_failed", "message": "ideviceinstaller could not install the IPA.", "ipa": info}

    if last_error:
        return {
            "ok": False,
            "code": "install_failed",
            "message": "The iOS engine could not install the IPA: " + last_error[:240],
            "ipa": info,
        }

    return {
        "ok": False,
        "code": "no_installer",
        "message": "No iOS installer is available. Run driver setup first so pymobiledevice3 can be installed.",
        "ipa": info,
    }


def restart_device(udid: str = "", log: Log = None) -> Dict[str, Any]:
    devices = list_devices(log)
    if not devices:
        return {"ok": False, "message": "No iPhone or iPad is connected."}
    if not udid:
        udid = devices[0]["udid"]
    command = pmd_command()
    if command:
        result = run(command + ["diagnostics", "restart", "--udid", udid], log=log, timeout=90)
        if result["ok"]:
            return {"ok": True, "message": "Restart command sent. The device will reboot now."}
    tool = find_tool("idevicediagnostics")
    if tool:
        result = run([str(tool), "-u", udid, "restart"], log=log, timeout=90)
        if result["ok"]:
            return {"ok": True, "message": "Restart command sent. The device will reboot now."}
    return {"ok": False, "message": "Could not restart the device. Unlock it and make sure it is trusted."}


def restart_computer(log: Log = None) -> Dict[str, Any]:
    if IS_WINDOWS:
        result = run(["shutdown.exe", "/r", "/t", "10", "/c", "cubething Sideloader driver setup"], log=log, timeout=30)
        return {"ok": result["ok"], "message": "Windows will restart in 10 seconds." if result["ok"] else "Could not restart Windows."}
    if IS_MAC:
        result = run(["osascript", "-e", 'tell application "System Events" to restart'], log=log, timeout=30)
        return {"ok": result["ok"], "message": "macOS is restarting." if result["ok"] else "Could not restart macOS."}
    if shutil.which("systemctl"):
        result = _run_privileged(["systemctl", "reboot"], log, timeout=60)
        return {"ok": result["ok"], "message": "The computer is restarting." if result["ok"] else "Could not restart the computer."}
    result = _run_privileged(["reboot"], log, timeout=60)
    return {"ok": result["ok"], "message": "The computer is restarting." if result["ok"] else "Could not restart the computer."}


def open_sideloadly(log: Log = None) -> Dict[str, Any]:
    if IS_WINDOWS:
        candidates = []
        for env_name in ("ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA"):
            base = os.environ.get(env_name)
            if base:
                candidates.extend([
                    Path(base) / "Sideloadly" / "Sideloadly.exe",
                    Path(base) / "Programs" / "Sideloadly" / "Sideloadly.exe",
                ])
        for candidate in candidates:
            if candidate.is_file():
                try:
                    os.startfile(str(candidate))  # type: ignore[attr-defined]
                    return {"ok": True, "message": "Opened Sideloadly."}
                except Exception:
                    pass
        found = shutil.which("sideloadly")
        if found:
            try:
                os.startfile(found)  # type: ignore[attr-defined]
                return {"ok": True, "message": "Opened Sideloadly."}
            except Exception:
                pass
        return {"ok": False, "message": "Sideloadly was not found. Run driver setup or install it from sideloadly.io."}
    if IS_MAC:
        result = run(["open", "-a", "Sideloadly"], log=log, timeout=30)
        return {"ok": result["ok"], "message": "Opened Sideloadly." if result["ok"] else "Sideloadly is not installed."}
    return {"ok": False, "message": "Sideloadly is only available on Windows and macOS. On Linux use a signed IPA with pymobiledevice3."}


# ---------------------------------------------------------------------------
# status / setup


_STATUS_CACHE: Dict[str, Any] = {"at": 0.0, "value": None}
_STATUS_TTL = 3.0


def _component(component_id: str, name: str, installed: bool, required: bool = True,
               detail: str = "") -> Dict[str, Any]:
    return {
        "id": component_id,
        "name": name,
        "installed": bool(installed),
        "required": required,
        "detail": detail,
    }


def components(log: Log = None) -> List[Dict[str, Any]]:
    result = []
    if IS_WINDOWS:
        services = run([str(find_tool("sc") or "sc"), "query", "Apple Mobile Device Service"], timeout=30)
        service_ok = services["ok"] and "RUNNING" in (services["output"] or "").upper()
        drivers = apple_driver_infs()
        result.append(_component("amds", "Apple Mobile Device Support", bool(apple_driver_dirs()) or service_ok))
        itunes_paths = []
        for env_name in ("ProgramFiles", "ProgramFiles(x86)", "ProgramW6432"):
            base = os.environ.get(env_name)
            if base:
                itunes_paths.append(Path(base) / "iTunes" / "iTunes.exe")
        result.append(_component("itunes", "iTunes", any(path.is_file() for path in itunes_paths), required=False,
                                 detail="Optional" if not any(path.is_file() for path in itunes_paths) else ""))
        result.append(_component("service", "Apple Mobile Device Service", service_ok, detail="Running" if service_ok else "Stopped or missing"))
        result.append(_component("drivers", "Apple USB drivers", bool(drivers), detail="{} .inf package(s)".format(len(drivers))))
        result.append(_component("libimobile", "libimobiledevice tools", bool(find_tool("idevice_id")), required=False))
    elif IS_MAC:
        result.append(_component("libimobile", "libimobiledevice", bool(find_tool("idevice_id"))))
        result.append(_component("installer", "ideviceinstaller", bool(find_tool("ideviceinstaller")), required=False))
        result.append(_component("usbmuxd", "usbmuxd service", True, detail="Built into macOS"))
    elif IS_LINUX:
        result.append(_component("libimobile", "libimobiledevice", bool(find_tool("idevice_id"))))
        result.append(_component("usbmuxd", "usbmuxd", bool(shutil.which("usbmuxd")) or Path("/usr/sbin/usbmuxd").exists()))
        result.append(_component("installer", "ideviceinstaller", bool(find_tool("ideviceinstaller")), required=False))
        result.append(_component("udev", "Apple USB udev rule", Path("/etc/udev/rules.d/39-libimobiledevice.rules").exists()))
    pmd = pmd_command()
    result.append(_component("pymobiledevice3", "pymobiledevice3", bool(pmd), detail=_pymobiledevice3_version() or "Not installed"))
    result.append(_component("sideloadly", "Sideloadly (signing helper)", bool(
        shutil.which("Sideloadly") or (IS_WINDOWS and any(
            (Path(os.environ.get(env_name, "")) / "Sideloadly" / "Sideloadly.exe").is_file()
            for env_name in ("ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA")
        ))
    ), required=False))
    return result


def status(include_devices: bool = True) -> Dict[str, Any]:
    now = time.time()
    if include_devices and _STATUS_CACHE["value"] is not None and now - _STATUS_CACHE["at"] < _STATUS_TTL:
        return _STATUS_CACHE["value"]

    comps = components()
    required_missing = [component for component in comps if component["required"] and not component["installed"]]
    devices = list_devices() if include_devices else []
    value = {
        "app": APP_NAME,
        "version": VERSION,
        "platform": platform_name(),
        "platformLabel": platform_label(),
        "arch": os.uname().machine if hasattr(os, "uname") else os.environ.get("PROCESSOR_ARCHITECTURE", ""),
        "isAdmin": is_admin(),
        "components": comps,
        "setupReady": len(required_missing) == 0,
        "missingComponents": [component["name"] for component in required_missing],
        "tools": {
            "pymobiledevice3": bool(pmd_command()),
            "ideviceinstaller": bool(find_tool("ideviceinstaller")),
            "idevice_id": bool(find_tool("idevice_id")),
        },
        "devices": devices,
        "nearbyIpas": find_nearby_ipas() if include_devices else [],
        "restartRequired": windows_reboot_required(),
        "dataDir": str(data_dir()),
        "uploadsDir": str(uploads_dir()),
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    }
    if include_devices:
        _STATUS_CACHE["at"] = now
        _STATUS_CACHE["value"] = value
    return value


def invalidate_status() -> None:
    _STATUS_CACHE["at"] = 0.0
    _STATUS_CACHE["value"] = None


def setup(log: Log = None) -> Dict[str, Any]:
    _log(log, "{} {} on {}".format(APP_NAME, VERSION, platform_label()))
    if IS_WINDOWS:
        platform_result = setup_windows(log)
    elif IS_MAC:
        platform_result = setup_macos(log)
    elif IS_LINUX:
        platform_result = setup_linux(log)
    else:
        platform_result = {"ok": False, "message": "Unsupported platform: " + sys.platform}

    if not platform_result.get("ok"):
        invalidate_status()
        return platform_result

    _log(log, "Setting up the iOS communication engine.")
    engine = ensure_pymobiledevice3(log)
    if not engine.get("ok"):
        platform_result.setdefault("steps", []).append("pymobiledevice3 (failed)")
        platform_result["ok"] = False
        platform_result["message"] = engine.get("message", "iOS engine setup failed")
        invalidate_status()
        return platform_result

    platform_result.setdefault("steps", []).append("pymobiledevice3")
    if IS_WINDOWS:
        platform_result["needsRestart"] = bool(platform_result.get("needsRestart")) or windows_reboot_required()
    platform_result["message"] = "All drivers and the iOS engine are installed."
    invalidate_status()
    return platform_result


# ---------------------------------------------------------------------------
# self test


def self_test() -> Dict[str, Any]:
    checks: List[Dict[str, Any]] = []

    def check(name: str, condition: bool, detail: str = "") -> None:
        checks.append({"name": name, "ok": bool(condition), "detail": detail})

    check("python", sys.version_info >= (3, 9), sys.version.split()[0])
    check("platform", platform_name() in ("windows", "macos", "linux"), platform_label())
    check("data dir", data_dir().is_dir(), str(data_dir()))
    check("uploads dir", uploads_dir().is_dir(), str(uploads_dir()))

    with tempfile.TemporaryDirectory(prefix="cubething-selftest-") as temp:
        unsigned = Path(temp) / "unsigned.ipa"
        signed = Path(temp) / "signed.ipa"
        plist = plistlib.dumps({
            "CFBundleIdentifier": "com.example.test",
            "CFBundleShortVersionString": "1.2.3",
            "CFBundleVersion": "7",
            "CFBundleDisplayName": "Test App",
            "CFBundleExecutable": "TestApp",
            "MinimumOSVersion": "15.0",
        })
        with zipfile.ZipFile(str(unsigned), "w") as archive:
            archive.writestr("Payload/TestApp.app/Info.plist", plist)
            archive.writestr("Payload/TestApp.app/TestApp", b"\x00")
        with zipfile.ZipFile(str(signed), "w") as archive:
            archive.writestr("Payload/TestApp.app/Info.plist", plist)
            archive.writestr("Payload/TestApp.app/TestApp", b"\x00")
            archive.writestr("Payload/TestApp.app/_CodeSignature/CodeResources", b"x")
        unsigned_info = inspect_ipa(unsigned)
        signed_info = inspect_ipa(signed)
        check("ipa parse", unsigned_info["valid"] and unsigned_info["bundleIdentifier"] == "com.example.test")
        check("unsigned detection", unsigned_info["signed"] is False)
        check("signed detection", signed_info["signed"] is True)
        check("human size", human_size(1536) == "1.5 KB", human_size(1536))

        malicious = Path(temp) / "evil.zip"
        with zipfile.ZipFile(str(malicious), "w") as archive:
            archive.writestr("../escaped.txt", b"x")
        with zipfile.ZipFile(str(malicious)) as archive:
            check("zip traversal blocked", _safe_extract(archive, Path(temp) / "extract") is False)

    check("reboot detection", isinstance(windows_reboot_required(), bool))
    check("admin detection", isinstance(is_admin(), bool))
    status_value = status(include_devices=False)
    check("status json", isinstance(json.dumps(status_value), str))
    check("status components", isinstance(status_value.get("components"), list) and len(status_value["components"]) >= 1)
    check("status tools", isinstance(status_value.get("tools"), dict))
    ok = all(item["ok"] for item in checks)
    return {
        "ok": ok,
        "app": APP_NAME,
        "version": VERSION,
        "platform": platform_name(),
        "checks": checks,
    }


if __name__ == "__main__":
    print(json.dumps(self_test(), indent=2))
    raise SystemExit(0 if self_test()["ok"] else 1)
