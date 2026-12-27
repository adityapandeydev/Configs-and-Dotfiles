pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Choices that survive a restart. Kept outside the repo on purpose.
Singleton {
    id: root
    property alias dockPinned: data.dockPinned
    property alias dark: data.dark
    property alias quiet: data.quiet
    property alias speed: data.speed
    property alias wallpaper: data.wallpaper
    property alias wallpaperMinutes: data.wallpaperMinutes
    property alias weatherPlace: data.weatherPlace
    property alias pinnedApps: data.pinnedApps
    property alias widgets: data.widgets
    readonly property string dir: Quickshell.env("DESKTOP_STATE") || (Quickshell.env("HOME") + "/.local/state/desktop")
    property bool ready: false

    FileView {
        id: file
        path: root.dir + "/settings.json"
        printErrors: false
        blockLoading: true
        atomicWrites: true
        onLoaded: root.ready = true
        onLoadFailed: root.ready = true
        onAdapterUpdated: if (root.ready) save.restart()
        JsonAdapter {
            id: data
            property bool dockPinned: true
            property bool dark: true
            property bool quiet: false
            property real speed: 1
            property string wallpaper: ""
            property int wallpaperMinutes: 5
            property string weatherPlace: ""
            property var widgets: ({ clock: { x: 0.06, y: 0.12 }, calendar: { x: 0.06, y: 0.58 } })   // type -> place, 0 to 1
            property list<string> pinnedApps: ["org.kde.dolphin", "com.mitchellh.ghostty", "zen", "code", "discord", "steam"]
        }
    }
    Timer { id: save; interval: 400; onTriggered: mkdir.running = true }
    Process { id: mkdir; command: ["mkdir", "-p", root.dir]; onExited: file.writeAdapter() }
}
