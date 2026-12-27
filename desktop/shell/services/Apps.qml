pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.common

Singleton {
    id: root
    readonly property var all: DesktopEntries.applications.values.filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))

    function find(id) { return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id) }
    function launch(entry) {
        if (!entry) return
        if (!entry.execute) return
        if (entry.runInTerminal) Quickshell.execDetached(["ghostty", "-e", ...entry.command])
        else entry.execute()
    }
    function search(text) {
        const q = text.trim().toLowerCase()
        if (!q) return all
        const score = e => {
            const n = e.name.toLowerCase()
            if (n.startsWith(q)) return 0
            if (n.split(/\s+/).some(w => w.startsWith(q))) return 1
            if (n.includes(q)) return 2
            if ((e.genericName + " " + e.keywords.join(" ")).toLowerCase().includes(q)) return 3
            return 9
        }
        return all.map(e => ({ e, s: score(e) })).filter(x => x.s < 9).sort((a, b) => a.s - b.s || a.e.name.localeCompare(b.e.name)).map(x => x.e)
    }
    // Small calculator for the launcher. Parses the sum itself, never evaluates text as code.
    function calculate(text) {
        if (!/^[\d\s+\-*\/().]+$/.test(text) || !/\d\s*[+\-*\/]/.test(text)) return ""
        const t = text.match(/\d*\.?\d+|[+\-*\/()]/g) || []
        let i = 0, sum
        const factor = () => {
            if (t[i] === "-") { i++; return -factor() }
            if (t[i] === "(") { i++; const v = sum(); if (t[i++] !== ")") return NaN; return v }
            return i < t.length ? parseFloat(t[i++]) : NaN
        }
        const term = () => { let v = factor(); while (t[i] === "*" || t[i] === "/") v = t[i++] === "*" ? v * factor() : v / factor(); return v }
        sum = () => { let v = term(); while (t[i] === "+" || t[i] === "-") v = t[i++] === "+" ? v + term() : v - term(); return v }
        const r = sum()
        return i === t.length && isFinite(r) ? String(+r.toFixed(8)) : ""
    }

    // Dock: pinned apps first, then anything else that is running.
    readonly property var dock: {
        const wins = ToplevelManager.toplevels.values, out = [], seen = {}
        if (!DesktopEntries.applications.values.length) return out   // also re-runs this once the app list is ready
        for (const id of Settings.pinnedApps) {
            const e = find(id); if (!e || seen[e.id]) continue
            seen[e.id] = { entry: e, windows: [] }; out.push(seen[e.id])
        }
        for (const w of wins) {
            const e = DesktopEntries.byId(w.appId) || DesktopEntries.heuristicLookup(w.appId), key = e ? e.id : w.appId
            if (!key) continue
            if (!seen[key]) { seen[key] = { entry: e ?? (w.appId === "desktop.files" ? { name: "Files", icon: "system-file-manager" } : null), windows: [], id: w.appId }; out.push(seen[key]) }
            seen[key].windows.push(w)
        }
        return out
    }

    readonly property string shelf: "special:minimised"
    function dispatch(lua) { Hyprland.dispatch(lua) }
    // Click: open, focus, or put away when it is already in front.
    function press(item) {
        if (!item.windows.length) return launch(item.entry)
        const front = item.windows.find(w => w.activated)
        if (front && item.windows.length === 1) return minimise(front)
        const next = front ? item.windows[(item.windows.indexOf(front) + 1) % item.windows.length] : item.windows[0]
        restore(next)
    }
    function handle(w) { return Hyprland.toplevels.values.find(t => t.wayland === w) }
    function minimise(w) {
        const t = handle(w); if (!t) return
        dispatch(`hl.dsp.window.move({ workspace = "${shelf}", follow = false, window = "address:0x${t.address}" })`)
    }
    function restore(w) {
        const t = handle(w)
        if (t && t.workspace && t.workspace.name === shelf && Hyprland.focusedWorkspace)
            dispatch(`hl.dsp.window.move({ workspace = "${Hyprland.focusedWorkspace.id}", window = "address:0x${t.address}" })`)
        else if (t && t.workspace && t.workspace.id > 0 && t.workspace.id !== Hyprland.focusedWorkspace?.id)
            return Ui.spin(t.workspace.id, `hl.dsp.focus({ window = "address:0x${t.address}" })`)
        w.activate()
    }
}
