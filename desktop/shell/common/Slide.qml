import QtQuick

NumberAnimation {
    duration: Motion.enter
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Motion.curve
}
