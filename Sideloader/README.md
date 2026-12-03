# cubething Sideloader

A full desktop UI for installing IPAs on iPhone and iPad, with one-click Apple
driver setup and restart prompts on Windows.

It runs locally on your computer, talks to the device over USB through
`pymobiledevice3`, and never uploads an IPA or a device identifier anywhere.

## Start

### Windows

1. Unzip the release asset `cubething-sideloader.zip`.
2. Double-click **Sideloader.cmd**.
3. Approve the administrator prompt. The app elevates itself so it can install
   the Apple USB driver stack.
4. Open **Drivers → Install / repair everything**.
5. Restart the computer when Windows asks.

The launcher installs Python 3.12 automatically with winget if Python is
missing. If winget is unavailable, install Python 3.9+ from python.org and run
`Sideloader.cmd` again.

### macOS

```bash
unzip cubething-sideloader.zip
cd cubething-sideloader
./Sideloader.command
```

macOS already ships the device service. The setup installs
`libimobiledevice` and `ideviceinstaller` through Homebrew when available.

### Linux

```bash
unzip cubething-sideloader.zip
cd cubething-sideloader
./sideloader.sh
```

Setup uses apt, dnf, pacman, or zypper to install `libimobiledevice`, `usbmuxd`,
`ideviceinstaller`, and the Apple USB udev rule. A graphical privilege prompt
opens when the desktop supports `pkexec`.

## Install an IPA

1. Connect the iPhone or iPad with a data cable.
2. Unlock it and tap **Trust**.
3. Drop a `.ipa` on the Install page, or pick a file next to the app.
4. Choose the device and press **Install IPA**.

The app checks the IPA bundle identifier and signature. Signed IPAs install
directly. Unsigned IPAs need an Apple ID signature first; the app hands those to
Sideloadly (installed automatically on Windows during driver setup) or can force
an install on a jailbroken device.

After a successful install the app asks whether to restart the device, because
iOS sometimes needs a reboot before the new home-screen icon appears.

## Signed vs unsigned IPAs

iOS only installs apps signed by Apple, an Apple ID, or a development
certificate. This app does not forge signatures. For unsigned IPAs:

- Use the **Open Sideloadly** hand-off, sign in with your Apple ID, and install.
- Or enable **Force install** for a jailbroken device.

## Command line

```bash
python3 app.py                 # open the UI
python3 app.py --self-test     # run the built-in checks
python3 app.py --health-check  # start, query the local API, exit
python3 app.py --port 8765     # choose the local port
```

The UI is served on `127.0.0.1` only. Logs are written to:

- Windows: `%LOCALAPPDATA%\cubething-sideloader\sideloader.log`
- macOS/Linux: `~/.cubething-sideloader/sideloader.log`

## Troubleshooting

- **No device found:** unlock the device, tap Trust, try another cable and a
  direct USB port, then run driver setup again.
- **Restart pending:** finish the Windows restart that setup scheduled. Driver
  changes do not apply until then.
- **Install rejected:** the IPA is unsigned or its provisioning profile does not
  include the connected device. Sign it with Sideloadly.
- **Port already in use:** run `python3 app.py --port 9000`.
