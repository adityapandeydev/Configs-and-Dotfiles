import QtQuick
import Quickshell
import qs.common
import qs.widgets

Item {
    id: root
    width: 230; height: 230
    SystemClock { id: clock; precision: SystemClock.Seconds; enabled: root.visible }
    readonly property real hour: (clock.hours % 12) * 30 + clock.minutes * 0.5
    readonly property real minute: clock.minutes * 6
    Cookie { anchors.fill: parent; color: Qt.tint(Theme.shell, Qt.alpha(Theme.accent, 0.2)) }
    component Hand: Item {
        id: hand
        property real angle
        property real thick
        property real reach
        property color tone
        anchors.centerIn: parent; rotation: angle; width: 1; height: 1
        Rectangle { x: -hand.thick / 2; y: -hand.reach; width: hand.thick; height: hand.reach + hand.thick / 2; radius: hand.thick / 2; color: hand.tone; antialiasing: true }
        Behavior on rotation { RotationAnimation { direction: RotationAnimation.Shortest; duration: 400; easing.type: Easing.OutCubic } }
    }
    Hand { angle: root.minute; thick: 14; reach: 82; tone: Qt.alpha(Theme.accent, 0.55) }
    Hand { angle: root.hour; thick: 22; reach: 54; tone: Theme.accent }
    Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: Theme.shell }
    Item {
        anchors.centerIn: parent; rotation: clock.seconds * 6; width: 1; height: 1
        Rectangle { x: -7; y: -101; width: 14; height: 14; radius: 7; color: Theme.ink }
        Behavior on rotation { RotationAnimation { direction: RotationAnimation.Clockwise; duration: 350; easing.type: Easing.OutCubic } }
    }
}
