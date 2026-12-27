import QtQuick
import Quickshell
import qs.common
import qs.widgets
import qs.services

// The control that belongs to one bar item. It drops out right under that item
// and slides along the bar when another item is clicked.
Panel {
    id: root
    required property string panel
    readonly property var names: ["wifi", "bluetooth", "brightness", "volume", "mic"]
    property string mode: "volume"
    readonly property bool round: mode === "wifi" || mode === "bluetooth"
    edge: "t"
    open: names.indexOf(panel) >= 0
    onPanelChanged: { if (names.indexOf(panel) >= 0) mode = panel; if (panel === "brightness") Brightness.refresh() }
    openLen: round ? 600 : 330; openDep: round ? 400 : 68; restLen: 70
    Behavior on at { enabled: root.showing; Slide {} }
    MouseArea { anchors.fill: parent }

    component Page: Loader {
        property string name
        readonly property bool here: root.mode === name
        active: root.showing && (here || opacity > 0)
        opacity: here ? 1 : 0
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom
        Behavior on opacity { NumberAnimation { duration: here ? Motion.quick * 1.4 : Motion.quick * 0.4 } }
    }
    component Level: Row {
        id: l
        property string icon
        property real value
        property bool dim: false
        signal moved(real v)
        signal tapped()
        height: 68; spacing: 8
        IconButton { icon: l.icon; on: l.dim; anchors.verticalCenter: parent.verticalCenter; onClicked: l.tapped() }
        Slider { width: 200; value: l.value; dim: l.dim; anchors.verticalCenter: parent.verticalCenter; onMoved: v => l.moved(v) }
        Label { width: 50; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: Math.round(l.value * 100) + "%"; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }
    component Corners: Item {
        id: c
        property bool on
        signal power()
        signal more()
        anchors.fill: parent
        IconButton { anchors { left: parent.left; bottom: parent.bottom; margins: 20 } rest: Theme.raised; implicitWidth: 42; implicitHeight: 42; icon: "power"; on: c.on; onClicked: c.power() }
        IconButton { anchors { right: parent.right; bottom: parent.bottom; margins: 20 } rest: Theme.raised; implicitWidth: 42; implicitHeight: 42; icon: "tune"; onClicked: { Ui.close(); c.more() } }
    }

    Page { name: "brightness"; sourceComponent: Level { icon: "sun"; value: Brightness.value; onMoved: v => Brightness.set(v) } }
    Page { name: "volume"; sourceComponent: Level { icon: Audio.muted ? "mute" : "volume"; value: Audio.volume; dim: Audio.muted; onMoved: v => Audio.setVolume(v); onTapped: Audio.toggleMute() } }
    Page { name: "mic"; sourceComponent: Level { icon: "mic"; value: Audio.mic; dim: Audio.micMuted; onMoved: v => Audio.setMic(v); onTapped: Audio.toggleMic() } }

    Page {
        name: "wifi"
        sourceComponent: Item {
            id: wifi
            width: 600; height: 400
            property var asking: null
            property var forget: null
            property string problem: ""
            function strength(s) { return s > 0.66 ? "wifi" : s > 0.33 ? "wifi2" : "wifi1" }
            Timer { interval: 3000; running: wifi.forget !== null; onTriggered: wifi.forget = null }
            Connections {
                target: Links
                function onFailedChanged() {
                    if (Links.failed === "") return
                    const n = Links.networks.find(x => x.name === Links.failed)
                    if (n && !Links.open(n)) { wifi.problem = "Could not connect. Check the password."; wifi.asking = n }
                }
            }
            Orbit {
                anchors.fill: parent
                items: Links.networks
                describe: n => ({
                    label: wifi.forget === n ? "Forget it?" : n.name, icon: wifi.strength(n.signalStrength), ghost: "wifi", busy: Links.joining === n,
                    note: wifi.forget === n ? "Click to confirm" : Links.joining === n ? "Connecting" : Links.failed === n.name ? "Failed" : n.known ? "Saved" : Links.open(n) ? "Open" : ""
                })
                icon: Links.wifiOn ? "wifi" : "plane"; live: Links.wifi !== null; canHold: live
                title: Links.wifi?.name ?? (Links.wifiOn ? "Not connected" : "Wi-Fi is off")
                note: Links.wifi ? Math.round(Links.wifi.signalStrength * 100) + "% signal" : !Links.wifiOn ? "Click to turn on" : Links.networks.length ? "Pick a network" : "Looking around"
                ask: wifi.asking?.name ?? ""; problem: wifi.problem
                onCentreClicked: if (!Links.wifiOn) Links.toggleWifi()
                onHeld: Links.leave()
                onSecondary: n => { if (n.known) wifi.forget = n }
                onPicked: n => {
                    if (wifi.forget === n) { wifi.forget = null; n.forget(); return }
                    if (n.known || Links.open(n)) return Links.join(n, "")
                    if (Links.company(n)) { Ui.close(); Quickshell.execDetached(["nm-connection-editor"]); return }
                    wifi.problem = ""; wifi.asking = n
                }
                onSubmitted: t => { const n = wifi.asking; wifi.asking = null; Links.join(n, t) }
                onCancelled: wifi.asking = null
            }
            Corners { on: Links.wifiOn; onPower: Links.toggleWifi(); onMore: Quickshell.execDetached(["nm-connection-editor"]) }
        }
    }
    Page {
        name: "bluetooth"
        sourceComponent: Item {
            id: blue
            width: 600; height: 400
            property var forget: null
            function kind(d) { const i = d?.icon ?? ""; return i.startsWith("audio") ? "headphones" : i.startsWith("phone") ? "phone" : i === "input-keyboard" ? "keyboard" : i === "input-mouse" ? "mouse" : "bluetooth" }
            Timer { interval: 3000; running: blue.forget !== null; onTriggered: blue.forget = null }
            Orbit {
                anchors.fill: parent
                items: Links.devices
                describe: d => ({
                    label: blue.forget === d ? "Forget it?" : d.name, icon: blue.kind(d), on: d.connected, busy: d.pairing || d.state === 3,
                    note: blue.forget === d ? "Click to confirm" : d.pairing ? "Pairing" : d.state === 3 ? "Connecting" : d.connected ? "Connected" + Links.charge(d) : d.paired ? "Saved" : "New"
                })
                icon: Links.blueDevice ? blue.kind(Links.blueDevice) : "bluetooth"; live: Links.blueDevice !== null; canHold: live
                title: Links.blueDevice?.name ?? (Links.blueOn ? "Not connected" : "Bluetooth is off")
                note: Links.blueDevice ? (Links.charge(Links.blueDevice).trim() || "Connected") : !Links.blueOn ? "Click to turn on" : Links.devices.length ? "Pick a device" : "Looking around"
                onCentreClicked: if (!Links.blueOn) Links.toggleBlue()
                onHeld: Links.blueDevice?.disconnect()
                onSecondary: d => { if (d.paired) blue.forget = d }
                onPicked: d => { if (blue.forget === d) { blue.forget = null; d.forget() } else Links.use(d) }
            }
            Corners { on: Links.blueOn; onPower: Links.toggleBlue(); onMore: Quickshell.execDetached(["blueman-manager"]) }
        }
    }
}
