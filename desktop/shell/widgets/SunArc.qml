import QtQuick
import QtQuick.Shapes
import qs.common

// The sun's way across the day, from sunrise on the left to sunset on the right.
Item {
    id: root
    property real progress: -1                // 0 sunrise, 1 sunset, outside of that it is night
    property string rise
    property string set
    readonly property bool up: progress >= 0 && progress <= 1
    property real shown: Math.max(0, Math.min(1, progress))
    Behavior on shown { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
    readonly property real rx: width / 2 - 8
    readonly property real ry: height - 30
    readonly property real base: height - 22
    component Arc: ShapePath {
        id: arc
        property real from
        property real sweep
        fillColor: "transparent"; strokeWidth: 5; capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: root.width / 2; centerY: root.base; radiusX: root.rx; radiusY: root.ry; startAngle: arc.from; sweepAngle: arc.sweep }
    }
    Shape {
        anchors.fill: parent; layer.enabled: true; layer.samples: 4; layer.smooth: true; layer.mipmap: true; layer.textureSize: Qt.size(width * 3, height * 3)   // drawn larger, so edges stay clean
        Arc { from: 180; sweep: 180; strokeColor: Qt.alpha(Theme.accent, 0.2) }
        Arc { from: 180; sweep: 180 * root.shown; strokeColor: root.shown > 0.005 ? Theme.accent : "transparent" }
    }
    Rectangle {
        visible: root.up; width: 34; height: 34; radius: 17; color: Qt.alpha(Theme.accent, 0.22)
        x: root.width / 2 - Math.cos(Math.PI * root.shown) * root.rx - 17; y: root.base - Math.sin(Math.PI * root.shown) * root.ry - 17
        Rectangle { anchors.centerIn: parent; width: 17; height: 17; radius: 9; color: Theme.accent }
    }
    Label { x: 0; anchors.bottom: parent.bottom; text: root.rise; font.pixelSize: 11; font.weight: Font.Bold; color: Theme.muted }
    Label { anchors { right: parent.right; bottom: parent.bottom } text: root.set; font.pixelSize: 11; font.weight: Font.Bold; color: Theme.muted }
}
