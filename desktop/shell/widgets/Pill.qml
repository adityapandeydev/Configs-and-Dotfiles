import QtQuick
import qs.common

// Bar item: a tinted icon chip with its value next to it.
Press {
    id: root
    property string icon
    property string text
    property real maxText: 130
    property bool off: false
    property color tone: off ? Theme.muted : Theme.accent
    signal scrolled(int step)
    signal secondary()
    height: 26
    width: chip.width + (label.visible ? label.width + 17 : 0)
    radius: 9
    rest: Theme.raised
    Rectangle {
        id: chip
        width: 28; height: parent.height; radius: parent.radius
        color: root.on ? "transparent" : Qt.alpha(root.tone, Theme.dark ? 0.2 : 0.16)
        Behavior on color { ColorAnimation { duration: Motion.quick } }
        Icon { anchors.centerIn: parent; name: root.icon; size: 16; stroke: 2.1; color: root.on ? root.content : root.tone }
    }
    Label {
        id: label
        visible: root.text !== ""
        x: chip.width + 8; anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.maxText)
        text: root.text; font.pixelSize: 13; font.weight: Font.Medium; font.features: { "tnum": 1 }
        color: root.on ? root.content : root.off ? Theme.muted : Theme.ink
    }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.secondary() }
    WheelHandler {
        property real sum: 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; root.scrolled(s); sum -= s * 120 } }
    }
}
