import QtQuick
import qs.common

// A card that charges up while it is held, then acts. "tap" cards act on a plain click.
Item {
    id: root
    property var info: ({})                  // { label, note, icon, ghost, lit, busy, tap }
    property real charge: 0
    property bool hinting: false
    readonly property real filled: info.lit ? 1 : charge
    readonly property bool hovered: area.containsMouse
    signal fired()
    signal secondary()
    width: 150; height: 52
    scale: area.pressed ? 0.97 : hovered ? 1.04 : 1
    Behavior on scale { Slide { duration: Motion.quick } }

    component Face: Item {
        id: face
        property color ink: Theme.ink
        property color tone: Theme.accent
        width: root.width; height: root.height
        Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: root.info.ghost ?? ""; size: 20; color: face.ink; opacity: 0.25 }
        Icon {
            id: mark
            x: 13; anchors.verticalCenter: parent.verticalCenter; name: root.info.icon ?? ""; size: 20; color: face.tone
            SequentialAnimation on opacity { running: root.info.busy ?? false; loops: Animation.Infinite; onStopped: mark.opacity = 1; NumberAnimation { to: 0.2; duration: 420 } NumberAnimation { to: 1; duration: 420 } }
        }
        Column {
            x: 43; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter; spacing: 1
            Label { width: parent.width; text: root.info.label ?? ""; font.pixelSize: 13; font.weight: Font.Bold; color: face.ink }
            Label { width: parent.width; visible: text !== ""; text: root.hinting ? "Hold to choose" : root.info.note ?? ""; font.pixelSize: 11; color: face.ink; opacity: 0.7 }
        }
    }
    Rectangle { anchors.fill: parent; radius: 15; color: root.hovered ? Qt.tint(Theme.raised, Theme.dark ? "#14ffffff" : "#0d000000") : Theme.raised; border.width: 1; border.color: Theme.line; Behavior on color { ColorAnimation { duration: Motion.quick } } }
    Face {}
    Item {
        width: parent.width * root.filled; height: parent.height; clip: true
        Rectangle { width: root.width; height: root.height; radius: 15; color: Theme.accent }
        Face { ink: Theme.accentInk; tone: Theme.accentInk }
    }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor
        onPressed: e => { if (e.button === Qt.LeftButton && !root.info.tap && !root.info.busy) { drain.stop(); fill.restart() } }
        onReleased: { if (fill.running) { fill.stop(); drain.restart(); root.hinting = true; hint.restart() } }
        onCanceled: { fill.stop(); drain.restart() }
        onClicked: e => { if (e.button === Qt.RightButton) root.secondary(); else if (root.info.tap) root.fired() }
    }
    Timer { id: hint; interval: 1400; onTriggered: root.hinting = false }
    NumberAnimation { id: fill; target: root; property: "charge"; to: 1; duration: 600 * (1 - root.charge); onFinished: { root.fired(); drain.restart() } }
    NumberAnimation { id: drain; target: root; property: "charge"; to: 0; duration: 260; easing.type: Easing.OutCubic }
}
