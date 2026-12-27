import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.common
import qs.widgets

// All workspaces at once, with previews placed like the real windows.
Item {
    id: root
    required property var screen
    property bool open: false
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int count: Math.max(4, ...Hyprland.workspaces.values.map(w => w.id))
    readonly property int cols: count > 6 ? 4 : count > 4 ? 3 : 2
    readonly property int rows: Math.ceil(count / cols)
    readonly property real ratio: Math.min((width - 160) / cols / width, (height - Theme.barHeight - 130) / rows / height) * 0.96
    visible: opacity > 0
    opacity: open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Motion.quick } }
    onOpenChanged: if (open) Hyprland.refreshToplevels()
    Rectangle { anchors.fill: parent; color: "#d9000000" }
    Grid {
        anchors.centerIn: parent; anchors.verticalCenterOffset: -10
        columns: root.cols; spacing: 16
        scale: root.open ? 1 : 1.18
        Behavior on scale { Slide {} }
        Repeater {
            model: root.count
            Rectangle {
                id: cell
                required property int index
                readonly property int ws: index + 1
                readonly property bool current: root.monitor?.activeWorkspace?.id === ws
                width: root.width * root.ratio; height: root.height * root.ratio
                radius: 18; color: Qt.alpha(Theme.shell, 0.8); clip: true
                border.width: current ? 2 : 1; border.color: current ? Theme.accent : Theme.line
                Label { anchors.centerIn: parent; text: cell.ws; font.pixelSize: 40; color: Theme.muted; opacity: 0.6 }
                Loader {
                    anchors.fill: parent; active: root.visible
                    sourceComponent: Item {
                        Repeater {
                            model: ScriptModel { values: Hyprland.toplevels.values.filter(t => t.workspace?.id === cell.ws) }
                            ScreencopyView {
                                required property var modelData
                                readonly property var info: modelData.lastIpcObject
                                x: ((info?.at?.[0] ?? 0) - (root.monitor?.x ?? 0)) * root.ratio
                                y: ((info?.at?.[1] ?? 0) - (root.monitor?.y ?? 0)) * root.ratio
                                width: (info?.size?.[0] ?? 0) * root.ratio; height: (info?.size?.[1] ?? 0) * root.ratio
                                captureSource: modelData.wayland
                            }
                        }
                    }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { Ui.close(); Hyprland.dispatch(`hl.dsp.focus({ workspace = ${cell.ws} })`) } }
            }
        }
    }
}
