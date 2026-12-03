#!/usr/bin/env python3
"""cubething Sideloader - local desktop web app.

Serves a full sideloading UI on 127.0.0.1, installs the Apple driver stack,
talks to iOS through pymobiledevice3, and prompts for restarts when needed.

Run:
    python3 app.py
    python3 app.py --self-test
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import threading
import time
import traceback
import urllib.parse
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

APP_FILE = Path(__file__).resolve()
APP_DIR = APP_FILE.parent
sys.path.insert(0, str(APP_DIR))

from sideloader import core  # noqa: E402

WEB_DIR = APP_DIR / "web"
LOG_FILE = core.data_dir() / "sideloader.log"
LOG_LOCK = threading.Lock()
MAX_JOB_LOGS = 6000
MAX_UPLOAD_BYTES = 4 * 1024 * 1024 * 1024


def file_log(message: str) -> None:
    try:
        with LOG_LOCK:
            with open(LOG_FILE, "a", encoding="utf-8") as handle:
                handle.write("{} {}\n".format(time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), message))
    except Exception:
        pass


class Job:
    def __init__(self, job_id: str, kind: str) -> None:
        self.id = job_id
        self.kind = kind
        self.status = "queued"
        self.logs: List[str] = []
        self.result: Dict[str, Any] = {}
        self.error = ""
        self.created = time.time()
        self.finished: Optional[float] = None
        self.lock = threading.Lock()
        file_log("[job {}] queued {}".format(self.id, self.kind))

    def log(self, message: str) -> None:
        text = str(message)
        with self.lock:
            self.logs.append(text)
            if len(self.logs) > MAX_JOB_LOGS:
                self.logs = self.logs[-MAX_JOB_LOGS:]
        file_log("[job {}] {}".format(self.id, text))

    def start(self) -> None:
        with self.lock:
            self.status = "running"
        file_log("[job {}] running".format(self.id))

    def succeed(self, result: Dict[str, Any]) -> None:
        with self.lock:
            self.status = "succeeded"
            self.result = result or {}
            self.finished = time.time()
        file_log("[job {}] succeeded".format(self.id))

    def fail(self, error: str) -> None:
        with self.lock:
            self.status = "failed"
            self.error = error or "Unknown error"
            self.finished = time.time()
        file_log("[job {}] failed: {}".format(self.id, error))

    def snapshot(self, since: int = 0) -> Dict[str, Any]:
        with self.lock:
            since = max(0, min(since, len(self.logs)))
            return {
                "id": self.id,
                "kind": self.kind,
                "status": self.status,
                "logs": self.logs[since:],
                "next": len(self.logs),
                "result": self.result,
                "error": self.error,
                "elapsed": round((self.finished or time.time()) - self.created, 1),
            }


class JobManager:
    def __init__(self) -> None:
        self.lock = threading.Lock()
        self.jobs: Dict[str, Job] = {}
        self.counter = 0

    def start(self, kind: str, fn: Callable[[Callable[[str], None]], Dict[str, Any]]) -> str:
        with self.lock:
            self.counter += 1
            job_id = "{}{:04d}".format(int(time.time()), self.counter)
            job = Job(job_id, kind)
            self.jobs[job_id] = job
            # Trim old finished jobs.
            if len(self.jobs) > 40:
                finished = sorted(
                    (item for item in self.jobs.values() if item.status in ("succeeded", "failed")),
                    key=lambda item: item.created,
                )
                for stale in finished[:-20]:
                    self.jobs.pop(stale.id, None)

        def runner() -> None:
            job.start()
            try:
                result = fn(job.log) or {}
                if not isinstance(result, dict):
                    result = {"ok": True, "value": result}
                job.succeed(result)
            except Exception as exc:  # pragma: no cover - defensive
                job.log(traceback.format_exc())
                job.fail(str(exc))

        threading.Thread(target=runner, name="job-" + job_id, daemon=True).start()
        return job_id

    def get(self, job_id: str, since: int = 0) -> Optional[Job]:
        with self.lock:
            return self.jobs.get(job_id)


JOBS = JobManager()


class Handler(BaseHTTPRequestHandler):
    server_version = "cubething-sideloader/" + core.VERSION

    # -- helpers ---------------------------------------------------------

    def log_message(self, fmt: str, *args: Any) -> None:
        return

    def _local_request(self) -> bool:
        """Reject requests that did not come from this computer's local UI.

        The server only listens on loopback, but a random website can still
        POST to 127.0.0.1. Checking Host and Origin stops that and also blocks
        DNS-rebinding tricks.
        """
        host = (self.headers.get("Host") or "").strip()
        try:
            hostname = urllib.parse.urlsplit("//" + host).hostname
        except Exception:
            hostname = None
        if hostname not in ("127.0.0.1", "localhost", "::1"):
            self._error("forbidden", 403)
            return False
        origin = self.headers.get("Origin")
        if origin:
            try:
                parsed = urllib.parse.urlsplit(origin)
            except Exception:
                parsed = None
            if not parsed or parsed.hostname not in ("127.0.0.1", "localhost", "::1"):
                self._error("forbidden", 403)
                return False
        return True

    def _json(self, payload: Dict[str, Any], status: int = 200) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _error(self, message: str, status: int = 400, **extra: Any) -> None:
        payload = {"ok": False, "message": message}
        payload.update(extra)
        self._json(payload, status)

    def _body(self) -> Dict[str, Any]:
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0:
            return {}
        raw = self.rfile.read(length)
        try:
            return json.loads(raw.decode("utf-8"))
        except Exception:
            return {}

    def _query(self) -> Dict[str, str]:
        parsed = urllib.parse.urlparse(self.path)
        return {key: values[-1] for key, values in urllib.parse.parse_qs(parsed.query).items()}

    def _path(self) -> str:
        return urllib.parse.urlparse(self.path).path

    # -- routes ----------------------------------------------------------

    def do_GET(self) -> None:  # noqa: N802
        path = self._path()
        if not self._local_request():
            return
        try:
            if path == "/api/status":
                query = self._query()
                if query.get("refresh") in ("1", "true", "yes"):
                    core.invalidate_status()
                self._json({"ok": True, "status": core.status()})
                return
            if path == "/api/ipa":
                query = self._query()
                candidate = query.get("path", "")
                if not candidate:
                    self._error("path is required")
                    return
                self._json({"ok": True, "ipa": core.inspect_ipa(Path(candidate))})
                return
            if path.startswith("/api/jobs/"):
                job_id = path.rsplit("/", 1)[-1]
                query = self._query()
                try:
                    since = int(query.get("since", "0"))
                except ValueError:
                    since = 0
                job = JOBS.get(job_id)
                if not job:
                    self._error("job not found", 404)
                    return
                self._json({"ok": True, "job": job.snapshot(since)})
                return
            self._serve_static(path)
        except BrokenPipeError:
            return
        except Exception as exc:  # pragma: no cover - defensive
            file_log("GET {} failed: {}\n{}".format(path, exc, traceback.format_exc()))
            self._error("internal error: {}".format(exc), 500)

    def do_POST(self) -> None:  # noqa: N802
        path = self._path()
        if not self._local_request():
            return
        try:
            if path == "/api/setup":
                job_id = JOBS.start("setup", core.setup)
                self._json({"ok": True, "jobId": job_id})
                return

            if path == "/api/install":
                body = self._body()
                ipa_path = str(body.get("path") or "")
                udid = str(body.get("udid") or "")
                force = bool(body.get("force"))
                if not ipa_path:
                    self._error("An IPA path is required")
                    return
                if not Path(ipa_path).is_file():
                    self._error("That IPA file does not exist")
                    return

                def install(log: Callable[[str], None]) -> Dict[str, Any]:
                    return core.install_ipa(ipa_path, udid=udid, force=force, log=log)

                job_id = JOBS.start("install", install)
                self._json({"ok": True, "jobId": job_id})
                return

            if path == "/api/upload":
                self._upload()
                return

            if path == "/api/restart-device":
                body = self._body()
                result = core.restart_device(str(body.get("udid") or ""))
                self._json({"ok": bool(result.get("ok")), **result})
                return

            if path == "/api/restart-computer":
                result = core.restart_computer()
                self._json({"ok": bool(result.get("ok")), **result})
                return

            if path == "/api/open-sideloadly":
                result = core.open_sideloadly()
                self._json({"ok": bool(result.get("ok")), **result})
                return

            if path == "/api/elevate":
                result = relaunch_as_admin()
                self._json(result)
                return

            if path == "/api/quit":
                self._json({"ok": True, "message": "Shutting down"})
                threading.Thread(target=self.server.shutdown, daemon=True).start()
                return

            self._error("unknown endpoint", 404)
        except BrokenPipeError:
            return
        except Exception as exc:  # pragma: no cover - defensive
            file_log("POST {} failed: {}\n{}".format(path, exc, traceback.format_exc()))
            self._error("internal error: {}".format(exc), 500)

    # -- upload ----------------------------------------------------------

    def _upload(self) -> None:
        query = self._query()
        raw_name = query.get("name") or "upload.ipa"
        safe_name = Path(raw_name).name
        if not safe_name.lower().endswith(".ipa"):
            self._error("Only .ipa files can be uploaded")
            return
        safe_name = re_safe(safe_name)
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0:
            self._error("Upload has no content")
            return
        if length > MAX_UPLOAD_BYTES:
            self._error("That IPA is larger than the 4 GB upload limit")
            return
        destination = core.uploads_dir() / safe_name
        if destination.exists():
            destination = core.uploads_dir() / "{}-{}".format(
                time.strftime("%Y%m%d-%H%M%S"), safe_name
            )
        received = 0
        try:
            with open(destination, "wb") as handle:
                while received < length:
                    chunk = self.rfile.read(min(1024 * 1024, length - received))
                    if not chunk:
                        break
                    handle.write(chunk)
                    received += len(chunk)
        except Exception as exc:
            try:
                destination.unlink()
            except Exception:
                pass
            self._error("Upload failed: {}".format(exc), 500)
            return
        if received != length:
            try:
                destination.unlink()
            except Exception:
                pass
            self._error("Upload was incomplete")
            return
        info = core.inspect_ipa(destination)
        self._json({
            "ok": True,
            "path": str(destination),
            "size": received,
            "sizeLabel": core.human_size(received),
            "ipa": info,
        })

    # -- static ----------------------------------------------------------

    def _serve_static(self, path: str) -> None:
        if path in ("", "/"):
            path = "/index.html"
        relative = path.lstrip("/")
        candidate = (WEB_DIR / relative).resolve()
        try:
            if not str(candidate).startswith(str(WEB_DIR.resolve()) + os.sep) and candidate != WEB_DIR.resolve():
                self._error("not found", 404)
                return
        except Exception:
            self._error("not found", 404)
            return
        if not candidate.is_file():
            self._error("not found", 404)
            return
        content_type = {
            ".html": "text/html; charset=utf-8",
            ".css": "text/css; charset=utf-8",
            ".js": "application/javascript; charset=utf-8",
            ".svg": "image/svg+xml",
            ".png": "image/png",
            ".ico": "image/x-icon",
            ".json": "application/json; charset=utf-8",
        }.get(candidate.suffix.lower(), "application/octet-stream")
        data = candidate.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-cache")
        self.end_headers()
        self.wfile.write(data)


def re_safe(name: str) -> str:
    cleaned = "".join(ch for ch in name if ch.isalnum() or ch in "._- ()")
    cleaned = cleaned.strip(" .")
    return cleaned or "upload.ipa"


# ---------------------------------------------------------------------------
# launcher


def find_port(host: str, preferred: int, attempts: int = 20) -> Optional[int]:
    for offset in range(attempts):
        port = preferred + offset
        import socket

        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            try:
                sock.bind((host, port))
                return port
            except OSError:
                continue
    return None


def elevate_windows() -> bool:
    """Start an elevated copy of the app. Returns True when a copy was launched."""
    if not core.IS_WINDOWS:
        return False
    try:
        import ctypes

        params = subprocess.list2cmdline([str(APP_FILE)] + sys.argv[1:])
        result = ctypes.windll.shell32.ShellExecuteW(None, "runas", sys.executable, params, str(APP_DIR), 1)
        return result > 32
    except Exception:
        return False


def relaunch_as_admin() -> Dict[str, Any]:
    if not core.IS_WINDOWS:
        return {"ok": False, "message": "Relaunching as administrator is only needed on Windows."}
    if core.is_admin():
        return {"ok": False, "message": "The sideloader is already running as administrator."}
    if not elevate_windows():
        return {"ok": False, "message": "The administrator prompt was cancelled."}
    threading.Timer(0.6, lambda: os._exit(0)).start()
    return {"ok": True, "message": "An elevated sideloader window is opening."}


def find_browser_for_app_mode() -> Optional[List[str]]:
    if core.IS_WINDOWS:
        candidates = []
        for env_name in ("ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA"):
            base = os.environ.get(env_name)
            if not base:
                continue
            candidates.extend([
                Path(base) / "Microsoft" / "Edge" / "Application" / "msedge.exe",
                Path(base) / "Google" / "Chrome" / "Application" / "chrome.exe",
            ])
        for name in ("msedge", "chrome", "google-chrome"):
            found = shutil.which(name)
            if found:
                candidates.append(Path(found))
        for candidate in candidates:
            if candidate.is_file():
                return [str(candidate)]
        return None
    if core.IS_MAC:
        for app in ("Google Chrome", "Microsoft Edge", "Brave Browser"):
            if Path("/Applications/{}.app".format(app)).exists():
                return ["open", "-na", app, "--args"]
        return None
    for name in ("google-chrome", "google-chrome-stable", "chromium", "chromium-browser", "microsoft-edge"):
        found = shutil.which(name)
        if found:
            return [found]
    return None


def open_window(url: str) -> None:
    """Open the local UI in a chromeless app window when a Chromium browser exists."""
    browser = find_browser_for_app_mode()
    if browser:
        try:
            command = browser + [
                "--app=" + url,
                "--window-size=1280,900",
                "--window-position=80,60",
                "--no-first-run",
                "--no-default-browser-check",
            ]
            subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return
        except Exception:
            pass
    try:
        webbrowser.open(url)
    except Exception:
        pass


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=core.APP_NAME)
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--no-browser", action="store_true")
    parser.add_argument("--no-elevate", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--health-check", action="store_true", help="Start, verify the API, then exit")
    args = parser.parse_args(argv)

    if args.self_test:
        result = core.self_test()
        print(json.dumps(result, indent=2))
        return 0 if result["ok"] else 1

    if core.IS_WINDOWS and not args.no_elevate and not args.health_check:
        if not core.is_admin() and elevate_windows():
            return 0

    if not WEB_DIR.is_dir():
        print("Missing web assets: {}".format(WEB_DIR), file=sys.stderr)
        return 1

    port = find_port(args.host, args.port)
    if port is None:
        print("Could not find a free local port near {}".format(args.port), file=sys.stderr)
        return 1

    server = ThreadingHTTPServer((args.host, port), Handler)
    server.daemon_threads = True
    url = "http://{}:{}/".format(args.host, port)
    file_log("{} {} listening on {}".format(core.APP_NAME, core.VERSION, url))
    print("{} {}".format(core.APP_NAME, core.VERSION))
    print("Open: " + url)
    print("Log:  " + str(LOG_FILE))
    print("Close this window to stop the sideloader.")

    if args.health_check:
        def probe() -> None:
            import urllib.request

            time.sleep(0.5)
            try:
                with urllib.request.urlopen(url + "api/status", timeout=30) as response:
                    payload = json.load(response)
                print(json.dumps({"ok": bool(payload.get("ok")), "status": payload.get("status", {})}, indent=2))
            finally:
                server.shutdown()

        threading.Thread(target=probe, daemon=True).start()

    if not args.no_browser and not args.health_check:
        threading.Thread(target=lambda: (time.sleep(0.7), open_window(url)), daemon=True).start()

    try:
        server.serve_forever(poll_interval=0.4)
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
        file_log("server stopped")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
