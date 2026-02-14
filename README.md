# Raspberry Pi HDMI Kiosk Idle (Atomic KMS)

Turns off HDMI output after a period of inactivity on modern Raspberry Pi systems using:

- libinput for input activity detection
- kmsblank for atomic DRM-safe screen blanking

Compatible with:
- Raspberry Pi 3 / 4 / 5
- vc4 full KMS
- Chromium kiosk (DRM/Ozone backend)
- No X11 required

---

## Requirements

sudo apt install libinput-tools kms++-utils

---

## Installation

Copy the script:

sudo cp kiosk-hdmi-idle.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/kiosk-hdmi-idle.sh

Copy the service file:

sudo cp kiosk-hdmi-idle.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now kiosk-hdmi-idle.service

---

## Configuration

Edit the service file to change:

- IDLE_SECONDS (default: 600 seconds)
- CONNECTOR (default: HDMI-A-1)

Check connector name with:

kmsprint

---

## How It Works

- libinput monitors input events
- After timeout, kmsblank detaches the active DRM connector
- On activity, connector is restored
- Works with atomic KMS (no DPMS, no X, no vcgencmd)

---

## License

MIT License (see LICENSE file)

Generated on 2026-02-14 01:07:27 UTC
