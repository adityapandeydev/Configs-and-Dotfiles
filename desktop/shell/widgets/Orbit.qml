import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs.common

// What you are connected to sits in the middle, everything in reach circles around it.
// Click something to connect, hold the middle to disconnect.
Item {
    id: root
    property var items: []
    property var describe: o => ({})          // object -> { label, note, icon, ghost (faint icon behind), on, busy }
    property string icon
    property string title
    property string note
    property bool live: false                 // something is connected
    property bool canHold: false
    property string ask: ""                   // set: ask the password for this name
    property string problem: ""
    signal picked(var item)
    signal secondary(var item)
    signal centreClicked()
    signal held()
    signal submitted(string text)
    signal cancelled()

    readonly property int slots: 8
    property int page: 0
    readonly property int pages: items.length <= slots ? 1 : Math.ceil(items.length / (slots - 1))
    onPagesChanged: if (page >= pages) page = 0
    QtObject { id: more }
    readonly property var shown: pages === 1 ? items : items.slice(page * (slots - 1), (page + 1) * (slots - 1)).concat([more])

    property real grow: 0
    Component.onCompleted: grow = 1
    Behavior on grow { Slide { duration: Motion.springTime; easing.bezierCurve: Motion.spring } }
    property int touching: 0
    property real turn: 0
    NumberAnimation on turn { from: 0; to: Math.PI * 2; duration: 120000; loops: Animation.Infinite; paused: running && (root.touching > 0 || root.ask !== "") }

    readonly property real rx: width / 2 - 86
    readonly property real ry: height / 2 - 48
    Shape {
        anchors.fill: parent; opacity: root.grow; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"; strokeColor: Theme.line; strokeWidth: 1
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.rx * root.grow; radiusY: root.ry * root.grow; startAngle: 0; sweepAngle: 360 }
        }
    }

    Repeater {
        id: ring
        model: ScriptModel { values: root.shown }
        Press {
            id: card
            required property var modelData
            required property int index
            readonly property bool isMore: modelData === more
            readonly property var info: isMore ? { label: "More", note: `${root.page + 1} of ${root.pages}`, icon: "right" } : modelData ? root.describe(modelData) : ({})
            property real base: index / Math.max(1, ring.count) * Math.PI * 2 - Math.PI / 2
            Behavior on base { Slide { easing.bezierCurve: Motion.plain } }
            property real born: 0
            Component.onCompleted: born = 1
            Behavior on born { Slide {} }
            width: 140; height: 44; radius: 22
            rest: Theme.raised; on: info.on ?? false
            x: root.width / 2 + Math.cos(root.turn + base) * root.rx * root.grow - width / 2
            y: root.height / 2 + Math.sin(root.turn + base) * root.ry * root.grow - height / 2
            opacity: born * (root.ask !== "" ? 0.25 : 1); enabled: root.ask === ""
            Behavior on opacity { NumberAnimation { duration: Motion.quick } }
            onHoveredChanged: root.touching += hovered ? 1 : -1
            Component.onDestruction: if (hovered) root.touching--
            onClicked: isMore ? root.page = (root.page + 1) % root.pages : root.picked(modelData)
            TapHandler { acceptedButtons: Qt.RightButton; onTapped: if (!card.isMore) root.secondary(card.modelData) }
            Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; name: card.info.ghost ?? ""; size: 18; color: Theme.muted; opacity: 0.35 }
            Icon {
                id: mark
                x: 14; anchors.verticalCenter: parent.verticalCenter; name: card.info.icon ?? ""; size: 18; color: card.on ? card.content : Theme.accent
                SequentialAnimation on opacity { running: card.info.busy ?? false; loops: Animation.Infinite; onStopped: mark.opacity = 1; NumberAnimation { to: 0.25; duration: 450 } NumberAnimation { to: 1; duration: 450 } }
            }
            Column {
                x: 40; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 52
                Label { width: parent.width; text: card.info.label ?? ""; font.pixelSize: 13; font.weight: Font.Medium; color: card.content }
                Label { width: parent.width; visible: text !== ""; text: card.info.note ?? ""; font.pixelSize: 11; color: card.on ? card.content : Theme.muted }
            }
        }
    }

    // The middle. It stretches into a password field when one is needed.
    ClippingRectangle {
        id: core
        anchors.centerIn: parent
        readonly property color text: root.live && root.ask === "" ? Theme.accentInk : Theme.ink
        width: root.ask !== "" ? 300 : 148; height: 148; radius: 74
        color: root.live && root.ask === "" ? Theme.accent : Theme.raised
        scale: (0.8 + 0.2 * root.grow) * (press.pressed ? 0.97 : 1)
        Behavior on width { Slide {} }
        Behavior on scale { Slide { duration: Motion.quick } }
        Behavior on color { ColorAnimation { duration: Motion.quick } }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.height * press.hold; color: Theme.danger }
        MouseArea {
            id: press
            property real hold: 0
            anchors.fill: parent; hoverEnabled: true; enabled: root.ask === ""; cursorShape: Qt.PointingHandCursor
            onPressed: if (root.canHold) fill.restart()
            onReleased: { if (fill.running) { fill.stop(); empty.restart() } }
            onCanceled: { fill.stop(); empty.restart() }
            onClicked: if (!root.canHold) root.centreClicked()
            NumberAnimation { id: fill; target: press; property: "hold"; from: 0; to: 1; duration: 700; onFinished: { root.held(); empty.restart() } }
            NumberAnimation { id: empty; target: press; property: "hold"; to: 0; duration: Motion.quick }
        }
        Column {
            anchors.centerIn: parent; spacing: 4; width: 124
            opacity: root.ask === "" ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Motion.quick } }
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: root.icon; size: 34; stroke: 1.8; color: core.text }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.title; font.weight: Font.DemiBold; color: core.text }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 12; color: core.text; opacity: 0.8; text: press.hold > 0 ? "Keep holding" : root.canHold && press.containsMouse ? "Hold to disconnect" : root.note }
        }
        Loader {
            anchors.fill: parent; active: root.ask !== ""
            sourceComponent: Item {
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 24; width: 220; horizontalAlignment: Text.AlignHCenter; text: root.ask; font.weight: Font.DemiBold }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter; y: 54; width: 236; height: 38; radius: 19; color: Theme.shell
                    border.width: root.problem !== "" ? 1 : 0; border.color: Theme.danger
                    TextInput {
                        id: field
                        x: 16; width: parent.width - 58; anchors.verticalCenter: parent.verticalCenter; clip: true
                        color: Theme.ink; font.family: Theme.font; font.pixelSize: 15; selectionColor: Theme.accent
                        echoMode: peek.on ? TextInput.Normal : TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                        Component.onCompleted: forceActiveFocus()
                        onAccepted: if (text !== "") root.submitted(text)
                        Keys.onEscapePressed: root.cancelled()
                        Label { visible: field.text === ""; text: "Password"; color: Theme.muted }
                    }
                    IconButton { id: peek; anchors { right: parent.right; rightMargin: 3; verticalCenter: parent.verticalCenter } implicitWidth: 32; implicitHeight: 32; iconSize: 16; icon: "eye"; onClicked: { on = !on; field.forceActiveFocus() } }
                }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 102; font.pixelSize: 12; text: root.problem || "Enter to connect, Esc to go back"; color: root.problem !== "" ? Theme.danger : Theme.muted }
            }
        }
    }
}
