#!/bin/bash
# rpi-hdmi-kiosk-idle-kms
# Turns off HDMI output after inactivity using libinput + kmsblank (atomic KMS safe)
# Compatible with modern Raspberry Pi vc4 DRM stacks (no X11 required)

set -euo pipefail

IDLE_SECONDS=${IDLE_SECONDS:-600}   # Default 10 minutes (override via env var)
POLL=2
CONNECTOR=${CONNECTOR:-HDMI-A-1}

state="on"
last_activity=$(date +%s)

LOG=/run/kiosk-libinput.log
: > "$LOG"
chmod 600 "$LOG"

libinput debug-events --quiet >> "$LOG" 2>/dev/null &
LIBINPUT_PID=$!
trap 'kill "$LIBINPUT_PID" 2>/dev/null || true' EXIT

last_mtime="$(stat -c %Y "$LOG" 2>/dev/null || echo 0)"

while true; do
  mtime="$(stat -c %Y "$LOG" 2>/dev/null || echo 0)"
  if [[ "$mtime" != "$last_mtime" ]]; then
    last_mtime="$mtime"
    last_activity=$(date +%s)
    if [[ "$state" == "off" ]]; then
      kmsblank --connector "$CONNECTOR"
      state="on"
    fi
  fi

  now=$(date +%s)
  idle=$((now - last_activity))

  if [[ "$idle" -ge "$IDLE_SECONDS" && "$state" == "on" ]]; then
    kmsblank --connector "$CONNECTOR"
    state="off"
  fi

  sleep "$POLL"
done
