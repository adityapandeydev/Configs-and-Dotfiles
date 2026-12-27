import QtQuick
import Quickshell.Hyprland
import qs.common

// Workspaces, on the left edge because they slide up and down.
Panel {
    id: root
    required property var monitor
    required property bool pinned
    required property bool peek
    property alias hovered: hover.hovered
    edge: "l"
    open: pinned || peek
    openDep: pinned ? Theme.railDepth : 28     // wider and easier to hit when it comes out on its own
    restLen: openLen
    HoverHandler { id: hover }
    readonly property int current: monitor?.activeWorkspace?.id ?? 1
    readonly property var used: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id)
    readonly property int count: Math.min(10, Math.max(4, ...used, current))
    openLen: count * 24 + 30
    Column {
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.count
            Item {
                id: dot
                required property int index
                readonly property int ws: index + 1
                readonly property bool on: ws === root.current
                width: root.openDep; height: 24
                Rectangle {
                    anchors.centerIn: parent
                    width: 7; height: dot.on ? 20 : 7; radius: 4
                    color: dot.on ? Theme.accent : Theme.muted
                    opacity: dot.on || root.used.indexOf(dot.ws) >= 0 ? 1 : 0.4
                    Behavior on height { Slide {} }
                    Behavior on color { ColorAnimation { duration: Motion.quick } }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${dot.ws} })`) }
            }
        }
    }
}
