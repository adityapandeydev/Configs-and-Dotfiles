pragma Singleton
import QtQuick
import Quickshell
import "Palette.js" as Palette

// All colours and sizes. The colours come from the wallpaper, see Palette.js.
Singleton {
    id: root
    readonly property bool dark: Settings.dark
    property var colours: []                 // the wallpaper's main colours: [{ n: amount, hex }]
    readonly property var made: Palette.make(colours, dark)

    property color shell: made.shell         // bar, dock, workspaces, panels
    property color raised: made.raised       // groups and buttons on them
    property color page: made.page           // large areas, like the file list
    property color plate: made.icon          // behind app icons
    property color ink: made.ink
    property color muted: made.muted
    property color accent: made.accent
    property color accentInk: made.accentInk
    property color danger: made.danger
    readonly property color line: dark ? "#2effffff" : "#1f000000"

    readonly property string font: "Adwaita Sans"
    readonly property int barHeight: 40
    readonly property int dockDepth: 68
    readonly property int railDepth: 16
    readonly property int radius: 16

    component Fade: ColorAnimation { duration: 600; easing.type: Easing.InOutQuad }
    Behavior on shell { Fade {} }
    Behavior on raised { Fade {} }
    Behavior on page { Fade {} }
    Behavior on plate { Fade {} }
    Behavior on ink { Fade {} }
    Behavior on muted { Fade {} }
    Behavior on accent { Fade {} }
    Behavior on accentInk { Fade {} }
    Behavior on danger { Fade {} }
}
