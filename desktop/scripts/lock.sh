#!/usr/bin/env bash
# Locks the screen.  lock.sh        slides down
#                    lock.sh now    at once, for going to sleep
# If the lock ends in any way other than a correct password, hyprlock takes over.
here="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/desktop-lock-${WAYLAND_DISPLAY:-none}.lock"
flock -n 9 || exit 0                       # already locked
pidof hyprlock >/dev/null && exit 0
[ "${1:-}" = now ] && export DESKTOP_LOCK_NOW=1
qs -n -p "$here/lock" 9>&-
[ $? -eq 42 ] && exit 0
exec hyprlock
