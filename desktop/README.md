# Desktop

Hyprland plus our own Quickshell shell. `~/.config/hypr` points to `hypr/` here.

**Go back to the old desktop:** `desktop/scripts/switch.sh old` (also works from a text console, CTRL+ALT+F3). It restores the old files from the git tag `old-desktop`.

- `mockup/index.html`: the locked design. Follow it when changing anything.
- `shell/`: bar, dock, launcher, dashboard, controls, notifications, volume/brightness pop-up, workspace rail, overview, wallpaper, files.
- `hypr/`: Hyprland, idle and lock screen settings.
- `lock/`: the lock screen. `Face.qml` is everything you see, and the login screen uses the same file. `scripts/lock.sh` starts it, and starts hyprlock if it ever fails.
- `login/`: the login screen after boot, for SDDM. `sudo desktop/scripts/login-screen.sh on` installs it (run it again after changing `login/` or `lock/Face.qml`), `off` goes back to the theme used before. Picture and colours follow the wallpaper by themselves.
- `scripts/try.sh`: opens it in a window over the current desktop. Use ALT instead of SUPER there.
- `scripts/switch.sh new | old | status`: moves between this and the old desktop without logging out.
- `scripts/shell.sh`: starts the shell, restarts it after a crash, and falls back to the old bar if it keeps crashing.
- `packages/noctalia-qs/`: recipe for the program that runs the shell. If its log says it was "built against" an older Qt after a system update, raise `pkgrel` and run `makepkg -si` there.

## Design rules

1. Plain controls, no visual theme. What ties it together is motion.
2. Everything grows out of the edge it belongs to and goes back the same way: top for time and controls, bottom for apps and wallpapers, right for notifications and volume, left for workspaces.
3. One curve and one pace for all of it, in `shell/common/Motion.qml`. Leaving is quicker than arriving.
4. Colours only from `shell/common/Theme.qml`. The accent comes from the wallpaper.

## Keys (SUPER +)

| Key | Action | Key | Action |
|---|---|---|---|
| R | Launcher and calculator | D | Hide or show the dock and workspaces |
| O | Overview | N | Notifications |
| A | All controls | W | Wallpapers (arrows, Enter, up/down for colours) |
| SHIFT+D | Clock, month and weather | X | Minimise (click the dock icon to restore) |
| SHIFT+E | Files (look-only) | E | Dolphin |
| C | Clipboard history | ESC | System panel (CachyOS icon) |

Window, workspace and app keys are the same as before. The old theme menu (SHIFT+T) and bar toggle (SHIFT+B) are gone.
Any key or script can run the same actions, for example:
`qs -p ~/Aditya/Configs-and-Dotfiles/desktop/shell ipc call -- dock toggle`

A window made fullscreen (F or SHIFT+F) hides everything, the bar too. Each screen edge brings back only its own panel: top the bar, left the workspaces, bottom the dock.

Changing workspace turns a globe (`shell/panels/Globe.qml`): by key, three-finger swipe, the dots on the left or a dock icon. The shader lives in `shell/shaders/`; after editing it run `/usr/lib/qt6/bin/qsb --qt6 -o globe.frag.qsb globe.frag`. Without the shell, Hyprland switches directly.

All colours come from the wallpaper (`shell/common/Palette.js`): its main colour tints the bars and panels, a second one marks what is active, and text is adjusted until it is readable on both.

The terminal prompt and fastfetch follow too (`shell/services/Terminal.qml`): the shell fills the colours into copies of `../shell/Starship/starship.toml` and `../fastfetch/`, saved in `~/.local/state/desktop`. Edit the originals; the copies are made again by themselves.

Each bar item opens only its own control, right under it: Wi-Fi, Bluetooth, brightness, volume, microphone. The CachyOS icon and the battery open the system panel.
In the Wi-Fi and Bluetooth panel, hold a card to connect and hold the disc to disconnect. Right-click a saved one to forget it.

`scripts/thumbs.sh` makes the small wallpaper previews once and keeps them in `~/.cache/desktop/wallpapers`.

Weather comes from open-meteo.com. Change the place with `ipc call -- weather place <name>`.

The live shell reloads whenever a file in `shell/` changes, so try bigger changes in a copy first (`<copy>/scripts/try.sh`).

Settings are kept in `~/.local/state/desktop/settings.json` (pinned apps, speed, minutes between wallpapers).
