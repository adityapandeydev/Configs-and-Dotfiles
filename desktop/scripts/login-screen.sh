#!/usr/bin/env bash
# Installs the login screen for SDDM.   sudo login-screen.sh on     (again after changing login/ or lock/Face.qml)
#                                       sudo login-screen.sh off    back to the theme used before
set -euo pipefail
desktop="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
theme=/usr/share/sddm/themes/desktop; shared=/var/lib/desktop-login; main=/etc/sddm.conf; ours=/etc/sddm.conf.d/zz-desktop.conf   # read last, so it wins over the other files there
[ "$(id -u)" = 0 ] && [ -n "${SUDO_USER:-}" ] || { echo "Run it as: sudo $0 on"; exit 1; }
case "${1:-}" in
    on)
        ! grep -qs '^ *Current *=' "$main" || { echo "$main sets a theme itself and would win. Remove its Current= line first."; exit 1; }
        state="$(getent passwd "$SUDO_USER" | cut -d: -f6)/.local/state/desktop/login"
        [ -s "$state/background.jpg" ] && [ -s "$state/theme.conf" ] || { echo "The desktop has not made its picture yet: $state"; exit 1; }
        install -d -m 755 "$theme"
        install -m 644 "$desktop"/login/{Main.qml,metadata.desktop,theme.conf} "$desktop/lock/Face.qml" "$theme/"
        install -d -m 755 -o "$SUDO_USER" "$shared"
        install -m 644 -o "$SUDO_USER" "$state"/{background.jpg,theme.conf} "$shared/"
        ln -sfn "$shared/background.jpg" "$theme/background.jpg"; ln -sfn "$shared/theme.conf" "$theme/theme.conf.user"
        install -d -m 755 "$(dirname "$ours")"
        printf '[Theme]\nCurrent=desktop\n' > "$ours"; chmod 644 "$ours"
        echo "Done. The new login screen shows at the next start. Undo: sudo $0 off" ;;
    off)
        rm -f "$ours"; echo "Back to the login screen used before." ;;
    *) echo "Usage: sudo $0 on | off"; exit 1 ;;
esac
