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
    readonly property var names: ["launcher", "clipboard", "wallpaper", "dashboard", "controls", "wifi", "bluetooth", "brightness", "volume", "mic", "system", "notifications", "overview"]
    function toggle(name) {
        if (names.indexOf(name) < 0) { console.warn("unknown panel", name); return }
        open = open === name ? "" : name
    }
    function close() { open = "" }

    // Go to a workspace by turning the globe. "how" is the Hyprland command, when it is not a plain switch.
    signal spin(var ws, string how)
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            const m = e.name === "custom" ? e.data.match(/^globe (go|take) (\w+)$/) : null
            if (m) spin(m[2], m[1] === "take" ? `hl.dsp.window.move({ workspace = ${Number(m[2])} })` : "")
        }
    }
}
