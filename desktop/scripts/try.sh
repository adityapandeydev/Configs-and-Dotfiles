#!/usr/bin/env bash
# Opens the new desktop in a window on top of the current one.
# Nothing is installed and no live setting is changed. Close the window to end it.
# Inside the window use ALT instead of SUPER.
set -euo pipefail
: "${WAYLAND_DISPLAY:?Run this from inside your normal desktop, not from a text console}"
here="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
export DESKTOP_TEST=1 DESKTOP_ROOT="$here" DESKTOP_STATE="${DESKTOP_STATE:-$HOME/.local/state/desktop-try}"
export HYPRLAND_NO_SD_VARS=1 HYPRLAND_NO_SD_NOTIFY=1 HYPRLAND_NO_SD_TARGET=1
unset HYPRLAND_INSTANCE_SIGNATURE
mkdir -p "$DESKTOP_STATE"
Hyprland --verify-config -c "$here/hypr/hyprland.lua" >/dev/null
# Own message bus, so its notifications do not clash with the running desktop.
exec dbus-run-session -- start-hyprland -- -c "$here/hypr/hyprland.lua"
