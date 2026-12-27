import QtQuick
import qs.common

// A plain button surface with hover and press feedback.
Rectangle {
    id: root
    signal clicked()
    property bool on: false
    property color rest: "transparent"
    readonly property color content: on ? Theme.accentInk : Theme.ink
    readonly property bool hovered: area.containsMouse
    radius: 14
    color: on ? Theme.accent : (area.containsMouse ? Qt.tint(rest, Theme.dark ? "#1cffffff" : "#14000000") : rest)
    scale: area.pressed ? 0.94 : 1
    Behavior on color { ColorAnimation { duration: Motion.quick } }
    Behavior on scale { Slide { duration: Motion.quick } }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
