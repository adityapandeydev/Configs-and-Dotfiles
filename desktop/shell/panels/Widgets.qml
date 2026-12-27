import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.widgets

// Widgets that lie on the desktop, behind the windows. In edit mode they come to the front
// and can be dragged, removed and added.
PanelWindow {
    id: win
    readonly property bool edit: Ui.open === "widgets"
    readonly property var kinds: [
        { type: "clock", name: "Clock", icon: "clock", file: "ClockFace.qml" }, { type: "calendar", name: "Calendar", icon: "calendar", file: "CalendarFace.qml" },
        { type: "weather", name: "Weather", icon: "cloud", file: "WeatherFace.qml" }, { type: "music", name: "Music", icon: "music", file: "MusicFace.qml" },
        { type: "system", name: "System", icon: "pulse", file: "SystemFace.qml" }, { type: "github", name: "GitHub", icon: "branch", file: "GithubFace.qml" }
    ]
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: edit ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.namespace: "desktop-widgets"
    readonly property bool full: Ui.full(screen)

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: win.edit ? 0.5 : 0; Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => { if (win.edit) Ui.close(); else if (e.button === Qt.RightButton) Ui.toggle("widgets") } }

    Item {
        id: area                      // where widgets may lie
        x: 34; y: Theme.barHeight + 18; width: parent.width - 52; height: parent.height - y - 20
        Repeater {
            model: win.kinds
            Item {
                id: spot
                required property var modelData
                readonly property var place: Settings.widgets[modelData.type] ?? null
                readonly property bool on: place !== null
                width: face.width; height: face.height
                x: (place?.x ?? 0.5) * (area.width - width); y: (place?.y ?? 0.5) * (area.height - height)
                z: grab.pressed ? 1 : 0
                opacity: on ? 1 : 0; visible: opacity > 0; scale: !on ? 0.8 : grab.pressed ? 1.03 : 1
                Behavior on opacity { NumberAnimation { duration: Motion.quick } }
                Behavior on scale { Slide { duration: Motion.quick } }
                Loader { id: face; active: spot.on && (!win.full || win.edit); source: "../desk/" + spot.modelData.file }
                Rectangle { anchors.fill: parent; anchors.margins: -6; radius: 28; visible: win.edit; color: "transparent"; border.width: 2; border.color: grab.pressed || grab.containsMouse ? Theme.accent : Theme.line }
                MouseArea {
                    id: grab
                    property point from
                    anchors.fill: parent; enabled: win.edit; hoverEnabled: win.edit; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    onPressed: e => from = Qt.point(e.x, e.y)
                    onPositionChanged: e => {
                        if (!pressed) return
                        const p = mapToItem(area, e.x, e.y), snap = v => Math.round(v / 10) * 10
                        const fw = area.width - spot.width, fh = area.height - spot.height
                        win.put(spot.modelData.type, { x: Math.max(0, Math.min(1, snap(p.x - from.x) / fw)), y: Math.max(0, Math.min(1, snap(p.y - from.y) / fh)) })
                    }
                }
                IconButton { visible: win.edit; anchors { horizontalCenter: parent.right; verticalCenter: parent.top } implicitWidth: 28; implicitHeight: 28; iconSize: 12; stroke: 3; rest: Theme.danger; tint: "#ffffff"; icon: "close"; onClicked: win.put(spot.modelData.type, null) }
            }
        }
    }
    function put(type, place) {
        const all = Object.assign({}, Settings.widgets)
        if (place) all[type] = place; else delete all[type]
        Settings.widgets = all
    }

    // What can be added, sliding up from the bottom edge.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - (win.edit ? height + 22 : -10); visible: y < parent.height
        Behavior on y { Slide {} }
        width: tray.width + 24; height: 64; radius: 32; color: Theme.shell; border.width: 1; border.color: Theme.line
        MouseArea { anchors.fill: parent }
        Row {
            id: tray
            anchors.centerIn: parent; spacing: 6
            Repeater {
                model: win.kinds
                Press {
                    id: chip
                    required property var modelData
                    width: inner.width + 28; height: 42; radius: 21; rest: Theme.raised; on: !!Settings.widgets[modelData.type]
                    onClicked: win.put(modelData.type, on ? null : { x: 0.5, y: 0.4 })
                    Row { id: inner; anchors.centerIn: parent; spacing: 8; Icon { name: chip.modelData.icon; size: 17; color: chip.content; anchors.verticalCenter: parent.verticalCenter } Label { text: chip.modelData.name; font.pixelSize: 14; font.weight: Font.Bold; color: chip.content } }
                }
            }
            Press { width: 76; height: 42; radius: 21; rest: Theme.ink; onClicked: Ui.close(); Label { anchors.centerIn: parent; text: "Done"; font.pixelSize: 14; font.weight: Font.Black; color: Theme.shell } }
        }
    }
}
