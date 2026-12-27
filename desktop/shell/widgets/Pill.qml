import QtQuick
import qs.common

// Bar item: an icon with its value next to it. Several share one Island.
// "shy" items show only the icon until the pointer is on them or their panel is open.
Press {
    id: root
    property string icon
    property string image
    property string text
    property real maxText: 130
    property bool off: false
    property bool shy: false
    property color tone: off ? Theme.muted : Theme.accent
    readonly property bool wide: text !== "" && (!shy || hovered || on)
    signal scrolled(int step)
    signal secondary()
    height: 26
    width: 30 + (wide ? label.width + 9 : 0)
    radius: 13
    clip: true
    Behavior on width { Slide { duration: Motion.quick; easing.bezierCurve: Motion.plain } }
    Icon { visible: root.image === ""; x: 7; anchors.verticalCenter: parent.verticalCenter; name: root.icon; size: 16; stroke: 2.1; color: root.on ? root.content : root.tone }
    Image { visible: root.image !== ""; x: 6; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: root.image; sourceSize: Qt.size(48, 48) }
    Label {
        id: label
        x: 29; anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.maxText)
        text: root.text; font.pixelSize: 13; font.weight: Font.Medium; font.features: { "tnum": 1 }
        color: root.on ? root.content : root.off ? Theme.muted : Theme.ink
        opacity: root.wide ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.quick } }
    }
    TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.secondary() }
    WheelHandler {
        property real sum: 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; root.scrolled(s); sum -= s * 120 } }
    }
}
