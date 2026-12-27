//@ pragma UseQApplication
//@ pragma IconTheme breeze
//@ pragma AppId desktop.files
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services
import qs.panels
import qs.files

ShellRoot {
    // Start the wallpaper service now; services only load when something uses them.
    readonly property int wallpapers: Wallpapers.files.length

    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Background { screen: perScreen.modelData }
            Widgets { screen: perScreen.modelData }
            Exclusions { screen: perScreen.modelData }
            Desktop { screen: perScreen.modelData }
        }
    }

    // Everything a key can trigger:  qs -p <this folder> ipc call -- <target> <function>
    IpcHandler {
        target: "ui"
        function toggle(name: string): void { Ui.toggle(name) }
        function close(): void { Ui.close() }
        function dark(on: bool): void { Settings.dark = on }
        function state(): string {
            return JSON.stringify({ open: Ui.open, dockPinned: Settings.dockPinned, dark: Settings.dark, wallpaper: Settings.wallpaper, apps: Apps.all.length })
        }
    }
    LazyLoader { id: files; Files { onDone: files.active = false } }
    IpcHandler {
        target: "files"
        function open(): void { files.active = true }
        function browse(path: string): void { files.active = true; files.item.go(path) }
    }
    IpcHandler {
        target: "dock"
        function toggle(): void { Settings.dockPinned = !Settings.dockPinned }
        function show(): void { Settings.dockPinned = true }
        function hide(): void { Settings.dockPinned = false }
    }
    IpcHandler {
        target: "wallpaper"
        function next(): void { Wallpapers.step(1) }
        function prev(): void { Wallpapers.step(-1) }
        function set(path: string): void { Settings.wallpaper = path }
    }
    IpcHandler {
        target: "weather"
        function place(name: string): void { Settings.weatherPlace = name }
    }
    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.nudge(0.05) }
        function down(): void { Brightness.nudge(-0.05) }
    }
}
