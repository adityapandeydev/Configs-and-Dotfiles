import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.common

// Switching workspaces turns a globe: this screen goes around, the next one comes from behind.
// The old side is a picture of the screen, the new side is put together from its windows.
Item {
    id: root
    required property var screen
    required property bool here
    required property Item chrome          // bar, dock and frame, shown on the new side as well
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int current: monitor?.activeWorkspace?.id ?? 1
    property int seen: 0
    property int previous: 0
    onCurrentChanged: { if (seen > 0 && seen !== current) previous = seen; seen = current }
    Component.onCompleted: seen = current

    property bool busy: false
    property int target: 0
    property int way: 1
    property string how: ""
    property var next: null
    property real t: 0
    visible: false

    Connections {
        target: Ui
        function onSpin(ws, how) { if (root.here) root.go(ws, how) }
    }

    function go(ws, command) {
        if (busy) { next = [ws, command]; if (turning.running) { turning.stop(); rush.start() } return }
        let to = ws === "previous" ? previous : ws === "next" ? Math.min(10, current + 1) : ws === "back" ? Math.max(1, current - 1) : Number(ws)
        if (to === current && !command && !isNaN(Number(ws))) to = previous       // same key again: go back
        if (!(to > 0)) return
        const act = command || `hl.dsp.focus({ workspace = ${to} })`
        const place = Hyprland.workspaces.values.find(w => w.id === to)
        if (to === current || (place?.monitor && place.monitor !== monitor)) { if (to !== current || command) Hyprland.dispatch(act); return }
        target = to; how = act; way = to > current ? 1 : -1; t = 0; busy = true
        Hyprland.refreshToplevels()
        shot.captureSource = screen
        late.restart()
    }
    function begin() {
        if (!busy || visible) return
        late.stop(); visible = true; opacity = 1
        covered.start()
    }
    function done() {
        visible = false; busy = false; shot.captureSource = null; target = 0
        if (next) again.start()
    }
    // No picture in time: switch without the globe rather than wait.
    Timer { id: late; interval: 160; onTriggered: { Hyprland.dispatch(root.how); root.done() } }
    // The real switch happens once the globe covers the screen.
    Timer { id: covered; interval: 24; onTriggered: { Ui.close(); Hyprland.dispatch(root.how); turning.start(); settle.count = 0; settle.start() } }
    Timer { id: settle; property int count; interval: 70; repeat: true; onTriggered: { Hyprland.refreshToplevels(); if (++count >= 3) stop() } }
    Timer { id: again; interval: 40; onTriggered: { const n = root.next; root.next = null; if (n) root.go(n[0], n[1]) } }
    SequentialAnimation {
        id: turning
        NumberAnimation { target: root; property: "t"; from: 0; to: 1; duration: 860 / Motion.speed }
        NumberAnimation { target: root; property: "opacity"; to: 0; duration: 90 }
        onFinished: root.done()
    }
    SequentialAnimation {
        id: rush
        NumberAnimation { target: root; property: "t"; to: 1; duration: 200 }
        ScriptAction { script: root.done() }
    }

    function ease(v) { v = Math.max(0, Math.min(1, v)); return v * v * v * (v * (v * 6 - 15) + 10) }
    readonly property real bend: Math.min(ease(t / 0.42), ease((1 - t) / 0.42))
    readonly property real turn: way * Math.PI * ease((t - 0.06) / 0.88)

    readonly property size pixels: Qt.size(Math.round(width * (monitor?.scale ?? 1)), Math.round(height * (monitor?.scale ?? 1)))
    Item {
        id: old
        width: root.width; height: root.height; visible: false
        ScreencopyView { id: shot; anchors.fill: parent; onHasContentChanged: if (hasContent) root.begin() }
    }
    Item {
        id: fresh
        width: root.width; height: root.height; visible: false
        Image { id: paper; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; sourceSize: Qt.size(root.pixels.width, 0); source: Settings.wallpaper ? "file://" + Settings.wallpaper : "" }
        // Hyprland blurs what is behind see-through windows, so the globe does too.
        MultiEffect { id: haze; width: 384; height: 216; visible: false; source: root.busy ? paper : null; blurEnabled: true; blur: 1; blurMax: 24; autoPaddingEnabled: false }
        ShaderEffectSource { id: soft; width: 1; height: 1; visible: false; sourceItem: root.busy ? haze : null; smooth: true }
        Repeater {
            model: ScriptModel { values: root.busy ? Hyprland.toplevels.values.filter(t => t.workspace?.id === root.target) : [] }
            ShaderEffect {
                id: pane
                required property var modelData
                readonly property var info: modelData.lastIpcObject
                readonly property bool whole: info?.fullscreen === 2
                readonly property real edge: whole ? 0 : 2
                readonly property real radius: whole ? 0 : 14
                readonly property size size: Qt.size(width, height)
                readonly property color line: info?.focusHistoryID === 0 ? "#66f2f3f5" : "#14ffffff"
                readonly property point origin: Qt.point(x, y)
                readonly property size screen: Qt.size(root.width, root.height)
                readonly property var behind: soft
                readonly property var source: ShaderEffectSource { sourceItem: picture; hideSource: true }
                x: (info?.at?.[0] ?? 0) - (root.monitor?.x ?? 0) - edge; y: (info?.at?.[1] ?? 0) - (root.monitor?.y ?? 0) - edge
                width: (info?.size?.[0] ?? 0) + edge * 2; height: (info?.size?.[1] ?? 0) + edge * 2
                z: (info?.fullscreen ? 2000 : info?.floating ? 1000 : 0) - (info?.focusHistoryID ?? 0)
                visible: width > 8 && !(info?.hidden ?? false)
                fragmentShader: Qt.resolvedUrl("../shaders/window.frag.qsb")
                ScreencopyView { id: picture; width: pane.width - pane.edge * 2; height: pane.height - pane.edge * 2; captureSource: pane.modelData.wayland }
            }
        }
        ShaderEffectSource { z: 5000; anchors.fill: parent; sourceItem: root.busy ? root.chrome : null; textureSize: root.pixels }
    }
    ShaderEffect {
        anchors.fill: parent
        readonly property var front: ShaderEffectSource { sourceItem: root.busy ? old : null; textureSize: root.pixels; mipmap: true; smooth: true }
        readonly property var back: ShaderEffectSource { sourceItem: root.busy ? fresh : null; textureSize: root.pixels; mipmap: true; smooth: true }
        readonly property real bend: root.bend
        readonly property real turn: root.turn
        readonly property real aspect: height / width
        readonly property color body: Theme.shell
        readonly property color glow: Theme.accent
        fragmentShader: Qt.resolvedUrl("../shaders/globe.frag.qsb")
    }
}
