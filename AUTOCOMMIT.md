# Automatic commits

This repo ships a self-healing auto-committer. It commits **everything** in the
working tree (respecting `.gitignore`), pushes when it can, and keeps working
through errors instead of exiting.

## Use it

```bash
make autocommit          # start the never-stop daemon (also runs on folder open)
make autocommit-status   # show processes + recent log lines
make autocommit-stop     # stop it after one final commit pass
make install-autocommit  # survive reboots: systemd --user, @reboot cron, or shell hook
```

Raw scripts:

```bash
scripts/start-autocommit.sh
scripts/stop-autocommit.sh
scripts/install-autocommit.sh [--uninstall]
```

Logs live in `/tmp/opencode/autocommit.log`.

## What "never stops" means

- `scripts/autocommit-daemon.sh` is a supervisor. If the watcher crashes, hangs,
  or is killed, it restarts with backoff. It ignores `SIGHUP`, so closing the
  terminal does not stop it. A watchdog recycles the watcher every 15 minutes.
- `watch-autocommit.sh` commits on file events **and** on a timer, so a missed
  event or an editor that writes without triggering inotify still gets committed.
  It falls back to plain polling if `inotifywait` is unavailable.
- `autocommit.sh` is the one-shot pass. It removes stale `.git/index.lock`
  files, skips (and later retries) in-progress git operations, retries commits
  with `--no-verify` when a hook is broken, and never prompts for credentials.
- Pushing is best effort: failed pushes are retried with backoff. If a rebase or
  merge conflicts, it aborts cleanly and **keeps the local commit** rather than
  losing work.
- A final commit pass runs when the daemon is stopped on purpose.

## Configuration

| Variable | Default | Meaning |
| --- | --- | --- |
| `AUTOCOMMIT_PUSH` | `1` (daemon) | Push after committing |
| `AUTOCOMMIT_INTERVAL` | `10` | Max seconds between sweeps |
| `AUTOCOMMIT_DEBOUNCE` | `2` | Wait after an event before committing |
| `AUTOCOMMIT_PUSH_BACKOFF` | `60` | Seconds between retries of a failed push |
| `AUTOCOMMIT_WATCHDOG_TIMEOUT` | `900` | Recycle a watcher that runs this long |
| `AUTOCOMMIT_LOG_DIR` | `/tmp/opencode` | Log and lock directory |
| `AUTOCOMMIT_BRANCH` | current branch | Branch to push (`main` if detached) |
| `GIT_AUTHOR_NAME` / `GIT_AUTHOR_EMAIL` | repo defaults | Commit identity |
