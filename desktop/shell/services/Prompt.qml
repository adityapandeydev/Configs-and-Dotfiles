import QtQuick
import Quickshell
import Quickshell.Io
import "../common/Palette.js" as Palette
import qs.common

// Gives the terminal prompt the wallpaper's colours: a copy of the Starship config
// with its [palettes.wallpaper] filled in. Starship reads it again for every prompt.
Scope {
    id: root
    readonly property string text: {
        const plain = file.text(), at = plain.indexOf("[palettes.wallpaper]")
        if (at < 0 || !Theme.colours.length) return ""
        const c = Palette.prompt(Theme.colours)
        return plain.slice(0, at) + plain.slice(at).replace(/^(\w+) = "#\w+"/gm, (line, name) => c[name] ? `${name} = "${c[name]}"` : line)
    }
    onTextChanged: if (text) copy.setText(text)
    FileView { id: file; path: Quickshell.shellDir + "/../../shell/Starship/starship.toml"; watchChanges: true; onFileChanged: reload() }
    FileView { id: copy; path: Settings.dir + "/prompt.toml"; atomicWrites: true; preload: false; printErrors: false }
}
