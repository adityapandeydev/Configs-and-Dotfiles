import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.widgets
import qs.services

// Wallpaper picker: a slanted strip that rises from the bottom edge to the middle of the screen.
Item {
    id: root
    property bool open: false
    property string group: ""                       // "" shows every picture
    readonly property var list: group === "" ? Wallpapers.files : Wallpapers.files.filter(f => Wallpapers.previews[f]?.group === group)
    property int current: 0
    readonly property string path: list[current] ?? ""
    property real spot: current                     // follows "current" smoothly
    Behavior on spot { enabled: root.settled; Slide { easing.bezierCurve: Motion.plain } }
    property bool settled: false

    readonly property real tall: Math.min(380, height * 0.46)
    readonly property real wide: Math.min(480, width * 0.4)
    readonly property real thin: 112
    readonly property real gap: 10
    readonly property real slant: -0.28
    readonly property int reach: Math.ceil((width - wide) / 2 / (thin + gap)) + 2

    property real rise: open ? 1 : 0
    Behavior on rise { Slide { duration: root.open ? Motion.enter : Motion.leave; easing.bezierCurve: root.open ? Motion.curve : Motion.plain } }
    visible: rise > 0.001
    onOpenChanged: if (open) { group = ""; find(); forceActiveFocus() }
    onGroupChanged: find()
    onListChanged: if (current >= list.length) current = Math.max(0, list.length - 1)
    function find() { settled = false; current = Math.max(0, list.indexOf(Settings.wallpaper)); settled = true }
    function go(n) { current = Math.max(0, Math.min(list.length - 1, current + n)) }
    function use() { if (path !== "") Settings.wallpaper = path }
    function nextGroup(n) { const all = [""].concat(Wallpapers.groups); group = all[(all.indexOf(group) + n + all.length) % all.length] }
    Keys.onPressed: e => {
        const act = { [Qt.Key_Right]: () => go(1), [Qt.Key_Left]: () => go(-1), [Qt.Key_PageDown]: () => go(6), [Qt.Key_PageUp]: () => go(-6), [Qt.Key_Home]: () => go(-1e6), [Qt.Key_End]: () => go(1e6),
            [Qt.Key_Down]: () => nextGroup(1), [Qt.Key_Up]: () => nextGroup(-1), [Qt.Key_Return]: use, [Qt.Key_Enter]: use, [Qt.Key_Escape]: Ui.close }[e.key]
        if (act) { act(); e.accepted = true }
    }
    WheelHandler {
        property real sum: 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => { sum -= e.angleDelta.y + e.angleDelta.x; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; root.go(s); sum -= s * 120 } }
    }

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.4 * Math.min(1, root.rise) }

    Item {
        id: strip
        width: parent.width; height: root.tall
        y: parent.height + 60 - (parent.height + 60 - (parent.height - height) / 2) * root.rise
        Repeater {
            // Only the pictures near the middle exist.
            model: ScriptModel {
                values: { const out = [], c = Math.round(root.spot); if (root.visible) for (let i = Math.max(0, c - root.reach); i <= Math.min(root.list.length - 1, c + root.reach); i++) out.push(i); return out }
            }
            Item {
                id: card
                required property int modelData
                readonly property string path: root.list[modelData] ?? ""
                readonly property real away: modelData - root.spot
                readonly property real near: Math.max(0, 1 - Math.abs(away))
                readonly property bool chosen: path !== "" && path === Settings.wallpaper
                width: root.thin + (root.wide - root.thin) * near
                height: root.tall * (0.88 + 0.12 * near)
                x: root.width / 2 + away * (root.thin + root.gap) + Math.max(-1, Math.min(1, away)) * (root.wide - root.thin) / 2 - width / 2
                anchors.verticalCenter: parent.verticalCenter
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, root.slant, 0, -root.slant * card.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                ClippingRectangle {
                    anchors.fill: parent; radius: 14; color: Theme.raised
                    Image {
                        id: pic
                        anchors.centerIn: parent
                        height: root.tall; width: root.wide - root.slant * height + 4
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -root.slant, 0, root.slant * pic.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                        source: { const p = Wallpapers.previews[card.path]; return p ? "file://" + p.small : card.path !== "" ? "file://" + card.path : "" }
                        sourceSize: Qt.size(900, 0); asynchronous: true; fillMode: Image.PreserveAspectCrop
                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Motion.quick } }
                    }
                }
                Rectangle {
                    anchors.fill: parent; radius: 14; color: "transparent"; antialiasing: true
                    border.width: card.chosen ? 3 : 1; border.color: card.chosen ? Theme.accent : card.near > 0.5 ? "#80ffffff" : "#24ffffff"
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.current = card.modelData; root.use() } }
            }
        }
    }

    // Colours above, name below. Both travel with the strip.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: strip.y - 62
        width: dots.width + 20; height: 44; radius: 22; color: Theme.shell; border.width: 1; border.color: Theme.line
        MouseArea { anchors.fill: parent }
        Row {
            id: dots
            anchors.centerIn: parent; spacing: 4
            Press { width: 44; height: 32; radius: 16; on: root.group === ""; onClicked: root.group = ""; Label { anchors.centerIn: parent; text: "All"; font.pixelSize: 13; font.weight: Font.DemiBold; color: parent.content } }
            Repeater {
                model: Wallpapers.groups
                Item {
                    id: dot
                    required property string modelData
                    readonly property bool on: root.group === modelData
                    width: 32; height: 32
                    Rectangle { anchors.centerIn: parent; width: 30; height: 30; radius: 15; color: "transparent"; border.width: 2; border.color: Theme.ink; opacity: dot.on ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
                    Rectangle { anchors.centerIn: parent; width: 20; height: 20; radius: 10; color: Wallpapers.swatch[dot.modelData]; scale: over.containsMouse || dot.on ? 1 : 0.85; Behavior on scale { Slide { duration: Motion.quick } } }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.group = dot.on ? "" : dot.modelData }
                }
            }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: strip.y + strip.height + 20
        width: name.width + 32; height: 34; radius: 17; color: Theme.shell; border.width: 1; border.color: Theme.line; visible: root.path !== ""
        Label { id: name; anchors.centerIn: parent; font.pixelSize: 13; text: root.path.split("/").pop() + "   " + (root.current + 1) + " of " + root.list.length + (root.path === Settings.wallpaper ? "   In use" : "   Enter to use") }
    }
}
