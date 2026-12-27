pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

Singleton {
    id: root
    readonly property string folder: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    property var files: []
    property var broken: []
    // path -> { small: preview file, group: colour name }
    property var previews: ({})
    readonly property var swatch: ({ red: "#e5484d", orange: "#f08c3a", yellow: "#f0cf45", green: "#58b368", teal: "#3bb8b0", blue: "#4a90e2", purple: "#8e63d9", pink: "#e66fa8", grey: "#9a9ea6" })
    readonly property var groups: { const have = new Set(Object.values(previews).map(p => p.group)); return Object.keys(swatch).filter(g => have.has(g)) }
    function groupOf(info) {   // info: "amount:#colour amount:#colour ..."
        const sums = {}; let all = 0, strong = 0
        for (const part of info.split(" ")) {
            const n = parseInt(part), c = Qt.color(part.slice(part.indexOf("#"))), s = c.hsvSaturation * c.hsvValue, h = c.hsvHue * 360
            all += n
            if (!(s > 0.07) || h < 0) continue
            const g = h < 15 || h >= 345 ? "red" : h < 42 ? "orange" : h < 68 ? "yellow" : h < 160 ? "green" : h < 195 ? "teal" : h < 250 ? "blue" : h < 290 ? "purple" : "pink"
            sums[g] = (sums[g] ?? 0) + n * s; strong += n * s
        }
        return strong < all * 0.03 ? "grey" : Object.keys(sums).reduce((a, b) => sums[b] > sums[a] ? b : a)
    }
    Process {
        id: small
        command: ["bash", Quickshell.shellDir + "/../scripts/thumbs.sh", root.folder]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {}
                for (const line of text.split("\n")) { const p = line.split("\t"); if (p.length === 3 && p[2]) map[p[0]] = { small: p[1], group: root.groupOf(p[2]) } }
                root.previews = map
            }
        }
    }
    // New pictures in the folder show up the next time the picker opens.
    Connections { target: Ui; function onOpenChanged() { if (Ui.open === "wallpaper") scan.running = true } }
    function bad(path) {   // Qt could not read this picture
        const i = files.indexOf(path); if (i < 0) return
        const rest = files.filter(f => f !== path); files = rest; broken = broken.concat([path])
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
                const found = text.split("\n").filter(f => f && root.broken.indexOf(f) < 0).sort()
                if (found.join() === root.files.join()) return
                root.files = found; small.running = true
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
