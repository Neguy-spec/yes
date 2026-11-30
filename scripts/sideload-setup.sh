#!/usr/bin/env bash
# Install and repair the Apple mobile device stack used for IPA sideloading.
#
# macOS: installs libimobiledevice, ideviceinstaller, Sideloadly, and AltServer.
# Linux: installs libimobiledevice, usbmuxd, ideviceinstaller, udev rules, and
#        keeps retrying until a connected iPhone/iPad is enumerated.
#
# The script is safe to re-run. It never modifies the app repository.
set -euo pipefail

MODE="install"
ATTEMPTS=8
ASSUME_YES=0
RETRY_DELAY="${SIDELOAD_RETRY_DELAY:-5}"

usage() {
  cat <<'EOF'
Sideload setup and repair

Usage:
  bash scripts/sideload-setup.sh [options]

Options:
      --check          Report what is installed and whether a device is visible
      --dry-run        Print the install commands without running them
      --attempts N     Repair attempts before giving up (default: 8)
  -y, --yes            Do not prompt before installing packages
  -h, --help           Show this help

Environment:
  SIDELOAD_RETRY_DELAY  Seconds between USB/appearance checks (default: 5)

Exit codes:
  0  Device stack is ready (a device is visible, or --check found the tools)
  1  Setup finished but no device became visible
  2  Unsupported platform
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --check)
      MODE="check"
      shift
      ;;
    --dry-run)
      MODE="dry-run"
      shift
      ;;
    --attempts)
      ATTEMPTS="${2:-}"
      case "$ATTEMPTS" in
        ''|*[!0-9]*) echo "--attempts needs a number" >&2; exit 2 ;;
      esac
      shift 2
      ;;
    -y|--yes)
      ASSUME_YES=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

log() {
  printf '[sideload] %s\n' "$*"
}

warn() {
  printf '[sideload] warning: %s\n' "$*" >&2
}

have() {
  command -v "$1" >/dev/null 2>&1
}

run() {
  if [ "$MODE" = "dry-run" ]; then
    printf '[dry-run] %s\n' "$*"
    return 0
  fi
  "$@"
}

confirm() {
  [ "$MODE" = "dry-run" ] && return 0
  [ "$ASSUME_YES" -eq 1 ] && return 0
  if [ ! -t 0 ]; then
    return 0
  fi
  printf '%s [Y/n] ' "$1"
  read -r answer
  case "$answer" in
    n|N|no|NO) return 1 ;;
    *) return 0 ;;
  esac
}

find_idevice() {
  for candidate in \
    "$(command -v idevice_id 2>/dev/null || true)" \
    /opt/homebrew/bin/idevice_id \
    /usr/local/bin/idevice_id \
    /usr/bin/idevice_id; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

list_devices() {
  local idevice
  idevice="$(find_idevice || true)"
  if [ -n "$idevice" ]; then
    "$idevice" -l 2>/dev/null | sed '/^[[:space:]]*$/d' || true
  fi
}

device_count() {
  list_devices | wc -l | tr -d ' '
}

print_devices() {
  local devices
  devices="$(list_devices)"
  if [ -n "$devices" ]; then
    log "Visible devices:"
    printf '%s\n' "$devices" | sed 's/^/  /'
  else
    log "No iPhone or iPad is visible yet."
  fi
}

print_tool_status() {
  local missing=0
  for tool in idevice_id ideviceinfo ideviceinstaller; do
    if have "$tool"; then
      log "ok: $tool -> $(command -v "$tool")"
    else
      log "missing: $tool"
      missing=$((missing + 1))
    fi
  done
  if [ "$(uname -s)" = "Linux" ]; then
    if have usbmuxd || pgrep -x usbmuxd >/dev/null 2>&1; then
      log "ok: usbmuxd"
    else
      log "missing: usbmuxd"
      missing=$((missing + 1))
    fi
  fi
  return "$missing"
}

install_homebrew() {
  if have brew; then
    return 0
  fi
  warn "Homebrew is not installed."
  if ! confirm "Install Homebrew now?"; then
    warn "Install Homebrew from https://brew.sh and rerun this script."
    return 1
  fi
  run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  have brew
}

install_sideloadly_macos() {
  local dmg="${TMPDIR:-/tmp}/SideloadlySetup.dmg"
  if [ -d /Applications/Sideloadly.app ]; then
    log "ok: Sideloadly.app is already installed"
    return 0
  fi
  log "Downloading Sideloadly for macOS."
  run curl -fL --retry 3 --connect-timeout 20 -o "$dmg" https://sideloadly.io/SideloadlySetup.dmg
  if [ "$MODE" = "dry-run" ]; then
    return 0
  fi
  run hdiutil attach "$dmg" -nobrowse -quiet
  local volume
  volume="$(ls -d /Volumes/Sideloadly* 2>/dev/null | head -1 || true)"
  if [ -n "$volume" ] && [ -d "$volume/Sideloadly.app" ]; then
    run cp -R "$volume/Sideloadly.app" /Applications/Sideloadly.app
    run hdiutil detach "$volume" -quiet || true
    log "Installed /Applications/Sideloadly.app"
  else
    warn "Could not find Sideloadly.app in the mounted disk image."
    run hdiutil detach "$volume" -quiet 2>/dev/null || true
    return 1
  fi
}

setup_macos() {
  log "Platform: macOS"
  print_tool_status || true

  if [ "$MODE" = "check" ]; then
    print_devices
    if [ "$(device_count)" -gt 0 ]; then
      return 0
    fi
    if print_tool_status >/dev/null 2>&1; then
      return 0
    fi
    return 1
  fi

  install_homebrew || warn "Continuing without Homebrew; Apple tools may already be present."
  if have brew; then
    log "Installing libimobiledevice, ideviceinstaller, and AltServer."
    run brew install libimobiledevice ideviceinstaller || warn "brew install reported an error"
    if confirm "Install AltServer (AltStore sideloading helper)?"; then
      run brew install --cask altserver || warn "AltServer install reported an error"
    fi
  fi
  install_sideloadly_macos || warn "Sideloadly install needs a manual download from https://sideloadly.io/"

  if have brew; then
    run brew services restart usbmuxd 2>/dev/null || true
  fi
  run open -a Sideloadly 2>/dev/null || true
}

apt_install() {
  local packages=("$@")
  local available=()
  local package
  for package in "${packages[@]}"; do
    if apt-cache show "$package" >/dev/null 2>&1; then
      available+=("$package")
    fi
  done
  if [ "${#available[@]}" -eq 0 ]; then
    warn "No matching apt packages for: ${packages[*]}"
    return 1
  fi
  run sudo apt-get update -qq || true
  run sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "${available[@]}"
}

setup_linux_packages() {
  if have apt-get; then
    apt_install libimobiledevice-utils libimobiledevice6 usbmuxd ideviceinstaller libusbmuxd-tools || true
  elif have dnf; then
    run sudo dnf install -y libimobiledevice usbmuxd ideviceinstaller || \
      run sudo dnf install -y libimobiledevice-utils usbmuxd ideviceinstaller || true
  elif have pacman; then
    run sudo pacman -Sy --needed --noconfirm libimobiledevice usbmuxd ideviceinstaller || true
  elif have zypper; then
    run sudo zypper --non-interactive install libimobiledevice usbmuxd ideviceinstaller || true
  else
    warn "Unknown package manager; install libimobiledevice, usbmuxd, and ideviceinstaller manually."
    return 1
  fi
}

install_linux_udev_rules() {
  local rule=/etc/udev/rules.d/39-libimobiledevice.rules
  if [ -f "$rule" ]; then
    return 0
  fi
  log "Adding udev rule so non-root users can talk to Apple devices."
  if [ "$MODE" = "dry-run" ]; then
    printf '[dry-run] write %s\n' "$rule"
    return 0
  fi
  printf '%s\n' \
    '# Apple mobile devices (iPhone, iPad, iPod)' \
    'SUBSYSTEM=="usb", ATTR{idVendor}=="05ac", MODE="0666", GROUP="plugdev", TAG+="uaccess"' \
    | sudo tee "$rule" >/dev/null
  run sudo udevadm control --reload-rules
  run sudo udevadm trigger
}

restart_usbmuxd() {
  if have systemctl; then
    run sudo systemctl enable --now usbmuxd 2>/dev/null || true
    run sudo systemctl restart usbmuxd 2>/dev/null || true
  elif have service; then
    run sudo service usbmuxd restart 2>/dev/null || true
  fi
  if ! pgrep -x usbmuxd >/dev/null 2>&1 && have usbmuxd; then
    log "Starting usbmuxd in the background."
    run sudo usbmuxd --user "$(id -u)" --group "$(id -g)" -v >/tmp/usbmuxd.log 2>&1 &
  fi
}

setup_linux() {
  log "Platform: Linux"
  print_tool_status || true

  if [ "$MODE" = "check" ]; then
    print_devices
    if [ "$(device_count)" -gt 0 ]; then
      return 0
    fi
    if print_tool_status >/dev/null 2>&1; then
      return 0
    fi
    return 1
  fi

  setup_linux_packages || warn "Package installation was incomplete."
  install_linux_udev_rules || true
  restart_usbmuxd

  log "Sideloadly is a macOS/Windows app. On Linux use ideviceinstaller:"
  log "  ideviceinstaller -i path/to/cubething.ipa"
}

setup_windows_hint() {
  cat <<'EOF'
[sideload] Windows detected.
Run Sideload-Setup.cmd (double-click) or:
  powershell -ExecutionPolicy Bypass -File .\Sideload-Setup.ps1
It installs Apple Mobile Device Support, iTunes, and Sideloadly, then keeps
repairing drivers until the iPhone/iPad is detected.
EOF
}

repair_round() {
  local round="$1"
  case "$(uname -s)" in
    Darwin)
      case "$round" in
        2) run brew services restart usbmuxd 2>/dev/null || true ;;
        4) run killall usbmuxd 2>/dev/null || true ;;
        6) run brew reinstall libimobiledevice ideviceinstaller 2>/dev/null || true ;;
      esac
      ;;
    Linux)
      case "$round" in
        2) restart_usbmuxd ;;
        3) run sudo udevadm control --reload-rules; run sudo udevadm trigger ;;
        5) setup_linux_packages || true ;;
        6) restart_usbmuxd; run sudo modprobe usbhid 2>/dev/null || true ;;
      esac
      ;;
  esac
  if [ $((round % 3)) -eq 0 ]; then
    warn "Unlock the device, tap Trust, and reconnect the USB cable."
  fi
}

wait_for_device() {
  local attempt=1
  while [ "$attempt" -le "$ATTEMPTS" ]; do
    if [ "$(device_count)" -gt 0 ]; then
      log "Device detected on attempt $attempt."
      print_devices
      return 0
    fi
    if [ "$attempt" -lt "$ATTEMPTS" ]; then
      log "Attempt $attempt/$ATTEMPTS: no device yet; repairing the stack."
      repair_round "$attempt"
      sleep "$RETRY_DELAY"
    fi
    attempt=$((attempt + 1))
  done
  print_devices
  return 1
}

main() {
  case "$(uname -s)" in
    Darwin)
      setup_macos
      if [ "$MODE" = "check" ]; then
        return $?
      fi
      ;;
    Linux)
      setup_linux
      if [ "$MODE" = "check" ]; then
        return $?
      fi
      ;;
    MINGW*|MSYS*|CYGWIN*)
      setup_windows_hint
      return 0
      ;;
    *)
      warn "Unsupported platform: $(uname -s)"
      return 2
      ;;
  esac

  if wait_for_device; then
    log "Ready: connect the device, unlock it, tap Trust, then open Sideloadly."
    log "Install with: ideviceinstaller -i <file.ipa>  (or drag the IPA into Sideloadly)"
    return 0
  fi

  cat >&2 <<'EOF'
[sideload] The device still is not visible.

Checklist:
  1. Use a data-capable USB cable (not charge-only) and a direct port.
  2. Unlock the iPhone/iPad and tap "Trust" on the "Trust This Computer?" prompt.
  3. On Windows install Apple Mobile Device Support and iTunes from Apple, not the Microsoft Store.
  4. On Linux make sure usbmuxd is running: sudo systemctl status usbmuxd
  5. Re-run this script; it is safe to repeat.

The stack is installed, but pairing needs the device unlocked and trusted.
EOF
  return 1
}

main "$@"
