import QtQuick
import qs.common
import qs.widgets
import qs.services

// Shows for a moment when volume or brightness changes from a key.
Panel {
    id: root
    property bool here: true
    property string kind: "volume"
    property bool up: false
    property bool armed: false
    edge: "r"; openDep: 62; openLen: 250; restLen: 150
    open: up && here && ["controls", "volume", "brightness", "mic"].indexOf(Ui.open) < 0
    readonly property real level: kind === "volume" ? Audio.volume : Brightness.value
    function show(k) { if (!armed) return; kind = k; up = true; hide.restart() }
    Timer { interval: 1500; running: true; onTriggered: root.armed = true }   // ignore values arriving at start
    Timer { id: hide; interval: 1500; onTriggered: root.up = false }
    Connections { target: Audio; function onVolumeChanged() { root.show("volume") } function onMutedChanged() { root.show("volume") } }
    Connections { target: Brightness; function onNudged() { root.show("brightness") } }
    Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 18; name: root.kind === "brightness" ? "sun" : Audio.muted ? "mute" : "volume" }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: 50; width: 10; height: 150; radius: 5; color: Theme.raised
        Rectangle { anchors.bottom: parent.bottom; width: 10; radius: 5; height: Math.max(10, parent.height * Math.min(1, root.level)); color: root.kind === "volume" && Audio.muted ? Theme.muted : Theme.accent; Behavior on height { Slide { duration: Motion.quick; easing.bezierCurve: Motion.plain } } }
    }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 212; text: Math.round(root.level * 100); font.weight: Font.DemiBold }
}
