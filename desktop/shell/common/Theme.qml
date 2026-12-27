pragma Singleton
import QtQuick
import Quickshell

// All colours and sizes. The accent hue comes from the wallpaper.
Singleton {
    readonly property bool dark: Settings.dark
    property real hue: 0.06
    property real saturation: 0.85

    readonly property color shell: dark ? "#141517" : "#eff0f3"
    readonly property color raised: dark ? "#24262a" : "#dfe1e6"
    readonly property color ink: dark ? "#f2f3f5" : "#17181b"
    readonly property color muted: dark ? "#a1a5ad" : "#5b6069"
    readonly property color line: dark ? "#2effffff" : "#1f000000"
    readonly property color accent: Qt.hsla(hue, saturation, dark ? 0.72 : 0.38, 1)
    readonly property color accentInk: dark ? "#141517" : "#ffffff"
    readonly property color danger: "#e5484d"

    readonly property string font: "Adwaita Sans"
    readonly property int barHeight: 36
    readonly property int dockDepth: 68
    readonly property int railDepth: 16
    readonly property int radius: 16

    Behavior on hue { NumberAnimation { duration: 500 } }
}
