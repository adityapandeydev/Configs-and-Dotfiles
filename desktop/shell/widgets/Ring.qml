import QtQuick
import QtQuick.Shapes
import qs.common

// A round gauge.
Item {
    id: root
    property real value: 0
    property string text
    property string label
    property bool hot: value > 0.88
    width: 78; height: 92
    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown { Slide { easing.bezierCurve: Motion.plain } }
    component Arc: ShapePath {
        id: arc
        property real sweep
        fillColor: "transparent"; strokeWidth: 6; capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: 32; centerY: 32; radiusX: 28; radiusY: 28; startAngle: -90; sweepAngle: arc.sweep }
    }
    Shape {
        width: 64; height: 64; anchors.horizontalCenter: parent.horizontalCenter
        preferredRendererType: Shape.CurveRenderer
        Arc { sweep: 360; strokeColor: Theme.shell }
        Arc { sweep: 360 * root.shown; strokeColor: root.hot ? Theme.danger : Theme.accent }
        Label { anchors.centerIn: parent; text: root.text; font.pixelSize: 14; font.weight: Font.DemiBold }
    }
    Label { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: root.label; font.pixelSize: 13; color: Theme.muted }
}
