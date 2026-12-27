pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history, read from cliphist.
Singleton {
    id: root
    property var items: []
    readonly property string thumbs: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/desktop-clips"
    function refresh() { list.running = true }
    function search(text) { const q = text.trim().toLowerCase(); return q ? items.filter(i => i.text.toLowerCase().includes(q)) : items }
    // The id is passed as an argument, so clipboard text is never run as a command.
    function copy(item) { Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", item.id]) }
    Process {
        id: list
        command: ["sh", "-c", 'umask 077; mkdir -p "$1"; cliphist list | head -n 200 | tee "$1/list" | grep -a "\\[\\[ binary data .* \\(png\\|jpeg\\|jpg\\|bmp\\)" | cut -f1 | head -n 20 | while read -r id; do [ -s "$1/$id" ] || cliphist decode "$id" > "$1/$id"; done; cat "$1/list"', "sh", root.thumbs]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(Boolean).map(l => {
                const cut = l.indexOf("\t"), id = l.slice(0, cut), t = l.slice(cut + 1)
                return { id: id, text: t, image: /^\[\[ binary data .* (png|jpeg|jpg|bmp)/.test(t) ? "file://" + root.thumbs + "/" + id : "" }
            })
        }
    }
}
