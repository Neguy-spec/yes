# Sideload setup

These helpers install the Apple mobile device stack and keep repairing it until
the phone or tablet is detected. They are copied next to every IPA and included
in the release zip.

## Windows

Double-click **`Sideload-Setup.cmd`**, or run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Sideload-Setup.ps1
```

The script:

1. Requests administrator rights.
2. Installs Apple Mobile Device Support, iTunes, and Sideloadly with `winget`.
3. Falls back to Apple's iTunes bundle if `winget` is unavailable.
4. Installs the Apple USB driver from the Mobile Device Support folder.
5. Restarts the Apple services and rescans hardware.
6. Repeats up to 8 times, waiting for the iPhone/iPad to appear.

Check without installing:

```powershell
powershell -ExecutionPolicy Bypass -File .\Sideload-Setup.ps1 -CheckOnly
```

Then open Sideloadly, drag `cubething*.ipa` in, enter your Apple ID, and start.

## macOS

```bash
bash sideload-setup.sh
```

Installs `libimobiledevice`, `ideviceinstaller`, AltServer, and Sideloadly, then
waits for the device. Check only:

```bash
bash sideload-setup.sh --check
```

## Linux

```bash
bash sideload-setup.sh
```

Installs `libimobiledevice`, `usbmuxd`, `ideviceinstaller`, adds the Apple USB
udev rule, and restarts the device daemon until a device is visible. Install the
IPA with:

```bash
ideviceinstaller -i cubething*.ipa
```

## If the device is still not visible

1. Use a data-capable cable and a direct USB port.
2. Unlock the device and tap **Trust**.
3. Use Apple's iTunes installer, not the Microsoft Store version.
4. Reboot Windows after the Apple installer asks for it, then rerun the script.
5. Re-running the installer is safe; it only adds or repairs components.
