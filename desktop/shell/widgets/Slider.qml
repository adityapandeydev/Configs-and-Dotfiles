import QtQuick
import qs.common

Item {
    id: root
    property real value: 0
    property bool interactive: true
    property bool dim: false
    signal moved(real v)
    implicitHeight: 36; implicitWidth: 240
    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown { enabled: !area.pressed; Slide { duration: Motion.quick; easing.bezierCurve: Motion.plain } }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: root.interactive ? (area.pressed ? 16 : 8) : 10
        radius: height / 2; color: Theme.raised
        Behavior on height { Slide { duration: Motion.quick } }
        Rectangle { width: Math.max(parent.height, parent.width * root.shown); height: parent.height; radius: parent.radius; color: root.dim ? Theme.muted : Theme.accent }
    }
    Rectangle {
        visible: root.interactive
        width: area.pressed ? 24 : 18; height: width; radius: width / 2; color: Theme.dark ? "#ffffff" : Theme.ink
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, root.width * root.shown - width / 2))
        Behavior on width { Slide { duration: Motion.quick } }
    }
    MouseArea {
        id: area
        anchors.fill: parent; enabled: root.interactive; cursorShape: Qt.PointingHandCursor
        function send(x) { root.moved(Math.max(0, Math.min(1, x / width))) }
        onPressed: e => send(e.x)
        onPositionChanged: e => { if (pressed) send(e.x) }
        onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.03 : -0.03))))
    }
}
