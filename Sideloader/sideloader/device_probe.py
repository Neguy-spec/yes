"""Print connected iOS devices as JSON.

Run with the private pymobiledevice3 virtualenv Python, e.g.:

    ~/.cubething-sideloader/venv/bin/python device_probe.py

The desktop app reads the single line after __CUBETHING_JSON__.
"""

import asyncio
import json
import sys


async def main() -> int:
    try:
        from pymobiledevice3 import usbmux
        from pymobiledevice3.lockdown import create_using_usbmux
    except Exception as exc:
        print("__CUBETHING_JSON__" + json.dumps([]))
        print("pymobiledevice3 unavailable: {}".format(exc), file=sys.stderr)
        return 0

    try:
        devices = await usbmux.list_devices()
    except Exception as exc:
        print("__CUBETHING_JSON__" + json.dumps([]))
        print("usbmuxd unavailable: {}".format(exc), file=sys.stderr)
        return 0

    output = []
    for device in devices:
        item = {
            "udid": device.serial,
            "connection": device.connection_type,
            "usb": bool(device.is_usb),
            "name": "",
            "productType": "",
            "productVersion": "",
            "buildVersion": "",
            "model": "",
            "error": "",
        }
        try:
            client = await create_using_usbmux(serial=device.serial, autopair=False)
            try:
                short = client.short_info or {}
                item["name"] = short.get("DeviceName") or ""
                item["productType"] = short.get("ProductType") or ""
                item["productVersion"] = short.get("ProductVersion") or ""
                item["buildVersion"] = short.get("BuildVersion") or ""
                item["model"] = client.display_name or client.hardware_model or short.get("ProductType") or ""
            finally:
                try:
                    await client.close()
                except Exception:
                    pass
        except Exception as exc:
            item["error"] = str(exc)
            if not item["name"]:
                item["name"] = "iOS Device"
        output.append(item)

    print("__CUBETHING_JSON__" + json.dumps(output))
    return 0


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
