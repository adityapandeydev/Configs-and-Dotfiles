#!/usr/bin/env bash
# Keeps the shell running. If it crashes it comes back; if it keeps crashing,
# the old bar is started so there is always something on screen.
here="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
# Only one guard per screen session.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/desktop-shell-${WAYLAND_DISPLAY:-none}.lock"
flock -n 9 || exit 0
fails=0
while :; do
    started=$SECONDS
    qs -n -p "$here/shell" 9>&-
    code=$?
    [ $code -eq 0 ] && exit 0          # closed on purpose
    [ $code -eq 143 ] && exit 0        # asked to stop
    (( SECONDS - started > 60 )) && fails=0
    (( ++fails >= 5 )) && break
    sleep 1
done
command -v wayle >/dev/null && setsid -f wayle panel start >/dev/null 2>&1 9>&-
sleep 2
notify-send -u critical "The desktop shell keeps crashing" "The old bar was started instead. Undo everything with: $here/scripts/switch.sh old"
