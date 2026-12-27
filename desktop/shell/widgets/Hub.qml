import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.common

// The thing you are connected to is a glowing disc in the middle.
// Around it float either its details, joined to it by beams, or everything in reach.
Item {
    id: root
    property var items: []                    // things in reach, objects that keep their identity
    property var describe: o => ({})          // object -> what HoldCard shows
    property var details: []                  // [{ key, label, note, icon, tap }]
    property string icon
    property string title
    property string note
    property bool power: true
    property bool live: false                 // something is connected
    property bool looking: false              // showing what is in reach instead of the details
    property string ask: ""                   // set: ask the password for this name
    property string problem: ""
    signal picked(var item)
    signal secondary(var item)
    signal detail(string key)
    signal centreClicked()
    signal held()
    signal submitted(string text)
    signal cancelled()

    readonly property bool list: looking || !live
    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property int slots: 10
    property int page: 0
    readonly property int pages: items.length <= slots ? 1 : Math.ceil(items.length / (slots - 1))
    onPagesChanged: if (page >= pages) page = 0
    QtObject { id: more }
    readonly property var shown: !power ? [] : pages === 1 ? items : items.slice(page * (slots - 1), (page + 1) * (slots - 1)).concat([more])

    property real grow: 0
    Component.onCompleted: grow = 1
    Behavior on grow { Slide { duration: Motion.springTime; easing.bezierCurve: Motion.spring } }
    property real swap: list ? 1 : 0          // 0 details, 1 in reach
    Behavior on swap { Slide { duration: Motion.springTime; easing.bezierCurve: Motion.spring } }
    property int touching: 0

    // One clock for everything that floats, breathes and flows.
    property real time: 0
    property real turn: 0
    FrameAnimation { running: root.visible; onTriggered: { root.time += frameTime; if (!root.touching && root.ask === "") root.turn += frameTime * Math.PI * 2 / 300 } }

    // Beams from the disc to its details.
    readonly property real beamPower: root.live && root.power ? (1 - swap) * grow : 0
    function beams(sway) {
        let out = ""
        const n = details.length
        for (let i = 0; i < n; i++) {
            const a = turn + i / n * Math.PI * 2 - Math.PI / 2, bx = Math.cos(a) * 262, by = Math.sin(a) * 152 + Math.sin(time * 1.1 + i * 1.7) * 5
            const len = Math.hypot(bx, by), ux = bx / len, uy = by / len, from = 80, to = from + (len - from - 20) * Math.min(1, beamPower)
            for (let s = 0; s <= 26; s++) {
                const t = s / 26, d = from + (to - from) * t, fade = Math.sin(t * Math.PI)
                const off = fade * sway * (Math.sin(t * 9 - time * 5 + i * 2) * 5 + Math.sin(t * 21 + time * 8 + i) * 2)
                out += (s ? "L" : "M") + (cx + ux * d - uy * off).toFixed(1) + " " + (cy + uy * d + ux * off).toFixed(1)
            }
        }
        return out || "M0 0"
    }
    Shape {
        anchors.fill: parent; visible: root.beamPower > 0.02; opacity: Math.min(1, root.beamPower)
        layer.enabled: visible; layer.samples: 4; layer.smooth: true; layer.mipmap: true; layer.textureSize: Qt.size(width * 2, height * 2)   // drawn larger, so edges stay clean
        component Line: ShapePath { fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin }
        Line { strokeWidth: 9; strokeColor: Qt.alpha(Theme.accent, 0.1); PathSvg { path: root.beamPower > 0.02 ? root.beams(1) : "M0 0" } }
        Line { strokeWidth: 1.6; strokeColor: Qt.alpha(Theme.accent, 0.95); PathSvg { path: root.beamPower > 0.02 ? root.beams(1) : "M0 0" } }
        Line { strokeWidth: 1; strokeColor: Qt.alpha(Theme.accent, 0.5); PathSvg { path: root.beamPower > 0.02 ? root.beams(-1.5) : "M0 0" } }
    }

    component Floating: HoldCard {
        id: card
        property real base
        property real ring: 0
        property real bob: 0
        property real show: 1                  // 0 hidden inside the disc, 1 in place
        Behavior on base { Slide { duration: Motion.springTime; easing.bezierCurve: Motion.plain } }
        Behavior on ring { Slide {} }
        x: root.cx + Math.cos(root.turn + base) * (262 + ring) * show - width / 2
        y: root.cy + Math.sin(root.turn + base) * (152 + ring) * show + bob - height / 2
        opacity: Math.max(0, Math.min(1, show * 1.6 - 0.6)) * (root.ask !== "" ? 0.2 : 1)
        visible: opacity > 0.01; enabled: show > 0.8 && root.ask === ""
        onHoveredChanged: root.touching += hovered ? 1 : -1
        Component.onDestruction: if (hovered) root.touching--
    }
    Repeater {
        model: root.details.length
        Floating {
            required property int index
            info: root.details[index] ?? ({})
            base: index / Math.max(1, root.details.length) * Math.PI * 2 - Math.PI / 2
            bob: Math.sin(root.time * 1.1 + index * 1.7) * 5
            show: root.live && root.power ? (1 - root.swap) * root.grow : 0
            onFired: root.detail(info.key)
        }
    }
    Repeater {
        id: reach
        model: ScriptModel { values: root.shown }
        Floating {
            required property var modelData
            required property int index
            property real born: 0
            Component.onCompleted: born = 1
            Behavior on born { Slide {} }
            info: modelData === more ? { label: "More", note: `${root.page + 1} of ${root.pages}`, icon: "right", tap: true } : modelData ? root.describe(modelData) : ({})
            base: index / Math.max(1, reach.count) * Math.PI * 2 - Math.PI / 2
            ring: reach.count > 5 && index % 2 ? 28 : 0
            show: root.swap * root.grow * born
            onFired: modelData === more ? root.page = (root.page + 1) % root.pages : root.picked(modelData)
            onSecondary: if (modelData !== more) root.secondary(modelData)
        }
    }

    // The disc
    Item {
        id: core
        readonly property bool lit: root.live && root.power || root.ask !== ""
        readonly property bool danger: root.live && root.ask === "" && (press.containsMouse || press.hold > 0)
        readonly property color ink: lit ? Theme.accentInk : root.power ? Theme.ink : Theme.muted
        anchors.centerIn: parent
        width: root.ask !== "" ? 330 : root.power ? 170 : 150; height: root.power ? 170 : 150
        scale: (0.6 + 0.4 * root.grow) * (press.pressed ? 0.98 : 1)
        Behavior on width { Slide {} }
        Behavior on height { Slide {} }
        Behavior on scale { Slide { duration: Motion.quick } }

        Rectangle {   // breathing halo
            readonly property real breath: 1.05 - 0.05 * Math.cos(root.time * Math.PI / 2)
            anchors.centerIn: parent; width: core.width + 34; height: core.height + 34; radius: height / 2
            scale: breath; color: core.danger ? Theme.danger : Theme.accent; opacity: core.lit ? (core.danger ? 0.32 : 0.2) : 0
            Behavior on color { ColorAnimation { duration: 250 } }
            Behavior on opacity { NumberAnimation { duration: 300 } }
        }
        Repeater {    // rings while looking around with nothing connected
            model: 3
            Rectangle {
                required property int index
                readonly property real t: (root.time / 2.4 + index / 3) % 1
                anchors.centerIn: parent; width: 170 + 110 * t; height: width; radius: width / 2
                visible: root.power && !root.live && root.ask === ""
                color: "transparent"; border.width: 2; border.color: Theme.accent; opacity: 0.55 * (1 - t)
            }
        }
        Rectangle {
            anchors.fill: parent; radius: height / 2
            border.width: 2; border.color: core.lit ? Qt.lighter(Theme.accent, 1.12) : Theme.line
            gradient: Gradient {
                GradientStop { position: 0; color: core.lit ? Qt.lighter(Theme.accent, 1.16) : Qt.lighter(Theme.raised, 1.15); Behavior on color { ColorAnimation { duration: 250 } } }
                GradientStop { position: 1; color: core.lit ? Theme.accent : Theme.raised; Behavior on color { ColorAnimation { duration: 250 } } }
            }
        }
        Shape {       // liquid that rises while held
            anchors.fill: parent; visible: press.hold > 0.001
            layer.enabled: visible; layer.samples: 4; layer.smooth: true; layer.mipmap: true; layer.textureSize: Qt.size(width * 2, height * 2)   // drawn larger, so edges stay clean
            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: core.height; GradientStop { position: 0; color: Qt.lighter(Theme.danger, 1.2) } GradientStop { position: 1; color: Theme.danger } }
                PathSvg {
                    path: {
                        if (press.hold <= 0.001) return "M0 0"
                        const r = core.height / 2, n = 72, amp = 9 * Math.sin(press.hold * Math.PI), top = [], low = []
                        for (let i = 0; i <= n; i++) {
                            const x = -r + 2 * r * i / n, half = Math.sqrt(Math.max(0, r * r - x * x))
                            const wave = r - 2 * r * press.hold + Math.sin(x / r * 4 + root.time * 7) * amp
                            top.push([r + x, r + Math.max(-half, Math.min(half, wave))]); low.push([r + x, r + half])
                        }
                        return "M" + top.concat(low.reverse()).map(p => p[0].toFixed(2) + " " + p[1].toFixed(2)).join("L") + "Z"
                    }
                }
            }
        }
        MouseArea {
            id: press
            property real hold: 0
            anchors.fill: parent; hoverEnabled: true; enabled: root.ask === ""; cursorShape: Qt.PointingHandCursor
            onPressed: if (root.live) { empty.stop(); fill.restart() }
            onReleased: { if (fill.running) { fill.stop(); empty.restart() } }
            onCanceled: { fill.stop(); empty.restart() }
            onClicked: if (!root.live) root.centreClicked()
            NumberAnimation { id: fill; target: press; property: "hold"; to: 1; duration: 800 * (1 - press.hold); onFinished: { root.held(); empty.restart() } }
            NumberAnimation { id: empty; target: press; property: "hold"; to: 0; duration: 320; easing.type: Easing.OutCubic }
        }
        Column {
            anchors.centerIn: parent; spacing: 3; width: 138
            opacity: root.ask === "" ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Motion.quick } }
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: core.danger ? "close" : root.icon; size: 40; stroke: 1.9; color: core.ink }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.title; font.weight: Font.Black; color: core.ink }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 12; font.weight: Font.DemiBold; color: core.ink; opacity: 0.75; text: press.hold > 0 ? "Keep holding" : core.danger ? "Hold to disconnect" : root.note }
        }
        Loader {
            anchors.fill: parent; active: root.ask !== ""
            sourceComponent: Item {
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 16; name: "lock"; size: 24; color: core.ink }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 44; width: 230; horizontalAlignment: Text.AlignHCenter; text: root.ask; font.weight: Font.Black; color: core.ink }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter; y: 74; width: 262; height: 42; radius: 21; color: Theme.shell
                    border.width: root.problem !== "" ? 2 : 0; border.color: Theme.danger
                    TextInput {
                        id: field
                        x: 18; width: parent.width - 62; anchors.verticalCenter: parent.verticalCenter; clip: true
                        color: Theme.ink; font.family: Theme.font; font.pixelSize: 15; selectionColor: Theme.accent
                        echoMode: peek.on ? TextInput.Normal : TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                        Component.onCompleted: forceActiveFocus()
                        onAccepted: if (text !== "") root.submitted(text)
                        Keys.onEscapePressed: root.cancelled()
                        Label { visible: field.text === ""; text: "Password"; color: Theme.muted }
                    }
                    IconButton { id: peek; anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } implicitWidth: 34; implicitHeight: 34; iconSize: 17; icon: "eye"; onClicked: { on = !on; field.forceActiveFocus() } }
                }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 126; font.pixelSize: 12; font.weight: Font.DemiBold; color: core.ink; text: root.problem || "Enter to connect, Esc to go back" }
            }
        }
    }
}
