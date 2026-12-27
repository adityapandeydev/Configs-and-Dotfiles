pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open. Only one at a time.
Singleton {
    property string open: ""
    property bool awake: false
    // True while a window fills the screen, either way (SUPER+F or SUPER+SHIFT+F).
    function full(screen) { return Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ?? false }
    readonly property var names: ["launcher", "clipboard", "wallpaper", "dashboard", "controls", "wifi", "bluetooth", "brightness", "volume", "mic", "system", "notifications", "overview", "widgets"]
    function toggle(name) {
        if (names.indexOf(name) < 0) { console.warn("unknown panel", name); return }
        open = open === name ? "" : name
    }
    function close() { open = "" }
}
