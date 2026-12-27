import QtQuick
import Quickshell
import Quickshell.Io
import "../common/Palette.js" as Palette
import qs.common

// Gives the terminal prompt and fastfetch the wallpaper's colours. The originals in the repo stay
// as they are; the coloured copies go next to the settings, and both programs read them on every run.
Scope {
    id: root
    readonly property string repo: Quickshell.shellDir + "/../.."
    readonly property bool ready: Theme.colours.length > 0
    component Original: FileView { watchChanges: true; onFileChanged: reload() }
    component Copy: FileView {
        property string body
        atomicWrites: true; preload: false; printErrors: false
        onBodyChanged: if (body) setText(body)
    }

    // Starship: the values in [palettes.wallpaper]
    Original { id: starship; path: root.repo + "/shell/Starship/starship.toml" }
    Copy {
        path: Settings.dir + "/prompt.toml"
        body: {
            const plain = starship.text(), at = plain.indexOf("[palettes.wallpaper]")
            if (at < 0 || !root.ready) return ""
            const c = Object.assign(Palette.fetch(Theme.colours), Palette.prompt(Theme.colours))
            return plain.slice(0, at) + plain.slice(at).replace(/^(\w+) = "#\w+"/gm, (line, name) => c[name] ? `${name} = "${c[name]}"` : line)
        }
    }

    // Fastfetch: every colour named in the comment at the top of its config
    Original { id: panel; path: root.repo + "/fastfetch/config.jsonc" }
    Original { id: jet; path: root.repo + "/fastfetch/su57.txt" }
    function rgb(hex) { return [1, 3, 5].map(i => parseInt(hex.substr(i, 2), 16)).join(";") }
    readonly property var swaps: {
        const map = {}, top = panel.text().split("\n{")[0]
        if (!ready || !top) return map
        const c = Palette.fetch(Theme.colours)
        for (const pair of top.match(/\w+ +#[0-9a-f]{6}/g) ?? []) {
            const [name, old] = pair.split(/ +/)
            if (c[name]) { map[old] = c[name]; map[rgb(old)] = rgb(c[name]) }
        }
        return map
    }
    readonly property bool named: Object.keys(swaps).length > 0
    Copy { path: Settings.dir + "/su57.txt"; body: root.named ? jet.text().replace(/([34]8;2;)(\d+;\d+;\d+)/g, (all, kind, c) => kind + (root.swaps[c] ?? c)) : "" }
    Copy {
        path: Settings.dir + "/fastfetch.jsonc"
        body: root.named ? panel.text().replace(/#[0-9a-f]{6}/g, c => root.swaps[c] ?? c).replace(/"source": "[^"]*"/, `"source": "${Settings.dir}/su57.txt"`) : ""
    }
}
