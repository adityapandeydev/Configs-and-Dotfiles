#!/usr/bin/env bash
# Moves this login between the new and the old desktop, without logging out.
#   switch.sh new | old | status      (new again = restart the shell)
# Only the ~/.config/hypr link changes. Open windows stay open.
# Also works from a text console (CTRL+ALT+F3): it then takes effect at the next login.
set -uo pipefail
desktop="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
repo="$(dirname "$desktop")"
link="$HOME/.config/hypr"
want="${1:-status}"

[ -L "$link" ] || { echo "$link is not a link, stopping"; exit 1; }
case "$want" in
    status) echo "$(readlink "$link")"; exit ;;
    new) target="$desktop/hypr" ;;
    old)
        target="$repo/Hyprland"
        # The old files live in git under the tag "old-desktop". Existing files are never overwritten.
        if [ ! -d "$target" ]; then
            git -C "$repo" archive old-desktop Hyprland quickshell Scripts themes | tar -x --skip-old-files -C "$repo" || { echo "Could not restore the old files, nothing changed"; exit 1; }
            echo "Restored the old files from git."
        fi ;;
    *) echo "Usage: switch.sh new | old | status"; exit 1 ;;
esac

Hyprland --verify-config -c "$target/hyprland.lua" 2>&1 | grep -q 'config ok' || { echo "That config has errors, nothing changed"; exit 1; }
before="$(readlink "$link")"
ln -sfn "$target" "$link"

hyprctl version >/dev/null 2>&1 || { echo "Switched. Log in to use it."; exit 0; }
hyprctl reload >/dev/null; sleep 0.5
errors="$(hyprctl configerrors | sed '/^\s*$/d;/^no errors$/d')"
if [ -n "$errors" ]; then
    echo "Hyprland reported: $errors"; echo "Going back."
    ln -sfn "$before" "$link"; hyprctl reload >/dev/null; exit 1
fi

start() { hyprctl dispatch "hl.dsp.exec_cmd([[$1]])" >/dev/null; }
stop()  { pkill -u "$USER" -f "$1" 2>/dev/null; }
stop '^hypridle'
stop "$desktop/scripts/shell.sh"; stop "^qs -n -p $desktop/shell"
if [ "$want" = new ]; then
    stop "^quickshell -p $repo/quickshell"; stop "^/bin/bash .*/wallpaper-init.sh"; stop '^awww-daemon'; stop '^(/usr/bin/)?wayle shell'
    sleep 0.5
    start "$desktop/scripts/shell.sh"
else
    sleep 0.5
    start "awww-daemon"; start "$HOME/.config/Scripts/wallpaper-init.sh"
    start "quickshell -p $repo/quickshell"; start "wayle panel start"
fi
start hypridle
echo "Now using: $want"
