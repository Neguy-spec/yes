#!/usr/bin/env bash
# Make the autocommit daemon survive reboots and new shells.
#
# Uses systemd --user when it is actually available, falls back to @reboot
# cron, then to guarded shell startup hooks. Safe to run repeatedly.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
START="$REPO_ROOT/scripts/start-autocommit.sh"
MARK_BEGIN="# >>> codespace autocommit >>>"
MARK_END="# <<< codespace autocommit <<<"

if [ "${1:-}" = "--uninstall" ]; then
  if [ -f "$HOME/.config/systemd/user/codespace-autocommit.service" ]; then
    systemctl --user disable --now codespace-autocommit.service >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/codespace-autocommit.service"
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    echo "Removed systemd user service"
  fi
  for rc in "$HOME/.bashrc" "$HOME/.profile" "$HOME/.zshrc"; do
    [ -f "$rc" ] || continue
    if grep -qF "$MARK_BEGIN" "$rc"; then
      tmp="$(mktemp)"
      awk -v b="$MARK_BEGIN" -v e="$MARK_END" '
        $0 == b { skip = 1; next }
        $0 == e { skip = 0; next }
        !skip { print }
      ' "$rc" >"$tmp" && mv "$tmp" "$rc"
      echo "Cleaned $rc"
    fi
  done
  bash "$REPO_ROOT/scripts/stop-autocommit.sh" || true
  exit 0
fi

installed=""

# 1. systemd user service (best: Restart=always + reboot survival).
if [ -d /run/systemd/system ] && command -v systemctl >/dev/null 2>&1 \
   && systemctl --user show-environment >/dev/null 2>&1; then
  mkdir -p "$HOME/.config/systemd/user"
  cat >"$HOME/.config/systemd/user/codespace-autocommit.service" <<EOF
[Unit]
Description=codespace autocommit daemon
After=default.target

[Service]
Type=simple
WorkingDirectory=$REPO_ROOT
Environment=AUTOCOMMIT_PUSH=1
ExecStart=/usr/bin/env bash $REPO_ROOT/scripts/autocommit-daemon.sh
Restart=always
RestartSec=2
StartLimitIntervalSec=0

[Install]
WantedBy=default.target
EOF
  systemctl --user daemon-reload >/dev/null 2>&1 || true
  systemctl --user enable --now codespace-autocommit.service >/dev/null 2>&1 || true
  loginctl enable-linger "$(id -un)" >/dev/null 2>&1 || true
  installed="systemd user service"
fi

# 2. @reboot cron entry.
if [ -z "$installed" ] && command -v crontab >/dev/null 2>&1; then
  current="$(crontab -l 2>/dev/null || true)"
  if ! printf '%s\n' "$current" | grep -qF "$START"; then
    { printf '%s\n' "$current"; echo "@reboot /bin/bash $START >/dev/null 2>&1"; } | crontab - 2>/dev/null \
      && installed="cron @reboot"
  else
    installed="cron @reboot (already present)"
  fi
fi

# 3. Shell startup hook, so the daemon is back after a login shell.
if [ -z "$installed" ]; then
  hook="$MARK_BEGIN
# Starts the never-stop autocommit daemon if it is not running.
[ -x \"$START\" ] && ! pgrep -f '[a]utocommit-daemon\\.sh' >/dev/null 2>&1 && bash \"$START\" >/dev/null 2>&1
$MARK_END"
  for rc in "$HOME/.bashrc" "$HOME/.profile"; do
    [ -f "$rc" ] || continue
    grep -qF "$MARK_BEGIN" "$rc" && continue
    printf '\n%s\n' "$hook" >>"$rc" 2>/dev/null || true
  done
  installed="shell startup hook (~/.bashrc, ~/.profile)"
fi

bash "$START" || exit 1
echo "Autocommit persistence installed via $installed"
