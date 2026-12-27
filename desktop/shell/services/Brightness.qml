pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real value: 1
    property bool available: false
    signal nudged()
    property real pending: -1

    function parse(line) {
        const p = String(line).trim().split(",")
        if (p.length < 5 || !(+p[4] > 0)) return
        available = true
        value = +p[2] / +p[4]
    }
    function refresh() { read.running = true }
    function set(v) {
        value = Math.max(0.02, Math.min(1, v)); pending = value
        if (!write.running) flush()
    }
    function nudge(d) { set(value + d); nudged() }
    function flush() {
        if (pending < 0) return
        write.command = ["brightnessctl", "-q", "-c", "backlight", "set", Math.round(pending * 100) + "%"]
        pending = -1
        write.running = true
    }
    Process { id: read; running: true; command: ["brightnessctl", "-m", "-c", "backlight"]; stdout: StdioCollector { onStreamFinished: root.parse(text.split("\n")[0]) } }
    Process { id: write; onExited: root.flush() }
}
