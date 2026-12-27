pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root
    readonly property string folder: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    property var files: []
    function bad(path) {   // Qt could not read this picture
        const i = files.indexOf(path); if (i < 0) return
        const rest = files.filter(f => f !== path); files = rest
        if (Settings.wallpaper === path && rest.length) Settings.wallpaper = rest[i % rest.length]
    }

    function step(n) {
        if (!files.length) return
        const i = files.indexOf(Settings.wallpaper)
        Settings.wallpaper = files[(Math.max(0, i) + n + files.length) % files.length]
    }
    Process {
        id: scan
        running: true
        command: ["find", "-L", root.folder, "-maxdepth", "2", "-type", "f", "-iregex", ".*\\.\\(jpg\\|jpeg\\|png\\|webp\\)"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.files = text.split("\n").filter(Boolean).sort()
                if (root.files.length && root.files.indexOf(Settings.wallpaper) < 0) Settings.wallpaper = root.files[0]
            }
        }
    }
    Timer { interval: Math.max(1, Settings.wallpaperMinutes) * 60000; running: Settings.wallpaperMinutes > 0; repeat: true; onTriggered: if (Ui.open !== "wallpaper") root.step(1) }

    // Accent: the most colourful of the picture's main colours.
    // ImageMagick reads it, because Qt refuses very large pictures.
    Connections { target: Settings; function onWallpaperChanged() { root.readColours() } }
    function readColours() {
        if (!Settings.wallpaper || colours.running) return
        colours.done = Settings.wallpaper
        colours.command = ["magick", "-define", "jpeg:size=128x128", Settings.wallpaper + "[0]", "-resize", "48x48!", "-alpha", "off", "+dither", "-colors", "16", "-depth", "8", "-unique-colors", "txt:-"]
        colours.running = true
    }
    Process {
        id: colours
        property string done: ""
        stdout: StdioCollector { onStreamFinished: root.pick(text.match(/#[0-9A-Fa-f]{6}/g) ?? []) }
        onExited: if (done !== Settings.wallpaper) root.readColours()
    }
    function pick(list) {
        let best = null, top = 0
        for (const hex of list) {
            const c = Qt.color(hex), s = c.hsvSaturation * c.hsvValue * (c.hsvValue > 0.15 ? 1 : 0)
            if (s > top) { top = s; best = c }
        }
        if (best && top > 0.12) { Theme.hue = Math.max(0, best.hslHue); Theme.saturation = Math.max(0.45, Math.min(0.85, best.hslSaturation + 0.2)) }
        else if (list.length) { Theme.hue = 0.6; Theme.saturation = 0.15 }
    }
}
