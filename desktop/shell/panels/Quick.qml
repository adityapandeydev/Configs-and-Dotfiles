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
    openLen: round ? 740 : 330; openDep: round ? 500 : 68; restLen: 70
    Behavior on at { enabled: root.showing; Slide {} }
    MouseArea { anchors.fill: parent }

    component Page: Loader {
        property string name
        readonly property bool here: root.mode === name
        active: root.showing && (here || opacity > 0)
        opacity: here ? 1 : 0
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: name === "wifi" || name === "bluetooth" ? 66 : 0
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
    Page { name: "brightness"; sourceComponent: Level { icon: "sun"; value: Brightness.value; onMoved: v => Brightness.set(v) } }
    Page { name: "volume"; sourceComponent: Level { icon: Audio.muted ? "mute" : "volume"; value: Audio.volume; dim: Audio.muted; onMoved: v => Audio.setVolume(v); onTapped: Audio.toggleMute() } }
    Page { name: "mic"; sourceComponent: Level { icon: "mic"; value: Audio.mic; dim: Audio.micMuted; onMoved: v => Audio.setMic(v); onTapped: Audio.toggleMic() } }

    // Wi-Fi and Bluetooth share one look and a row of tabs.
    Page {
        name: "wifi"
        sourceComponent: Hub {
            id: wifi
            property var asking: null
            property var forget: null
            property bool copied: false
            width: 740; height: 430
            function strength(s) { return s > 0.66 ? "wifi" : s > 0.33 ? "wifi2" : "wifi1" }
            Timer { interval: 3000; running: wifi.forget !== null; onTriggered: wifi.forget = null }
            Timer { interval: 1500; running: wifi.copied; onTriggered: wifi.copied = false }
            Connections {
                target: Links
                function onFailedChanged() {
                    if (Links.failed === "") return
                    const n = Links.networks.find(x => x.name === Links.failed)
                    if (n && !Links.open(n)) { wifi.problem = "That did not work. Check the password."; wifi.asking = n }
                }
                function onWifiChanged() { if (Links.wifi) wifi.looking = false }
            }
            items: Links.networks
            describe: n => ({
                label: wifi.forget === n ? "Forget it?" : n.name, icon: wifi.strength(n.signalStrength), ghost: "wifi", busy: Links.joining === n, tap: wifi.forget === n,
                note: wifi.forget === n ? "Click to confirm" : Links.joining === n ? "Connecting" : Links.failed === n.name ? "Failed" : n.known ? "Saved" : Links.open(n) ? "Open" : "Locked"
            })
            details: [
                { key: "signal", icon: "wifi", label: Math.round((Links.wifi?.signalStrength ?? 0) * 100) + "%", note: "Signal", tap: true },
                { key: "lock", icon: "shield", label: Links.lockName(Links.wifi), note: "Security", tap: true },
                { key: "address", icon: "globe", label: copied ? "Copied" : Links.address || "No address", note: "Address", tap: true },
                { key: "band", icon: "wave", label: Links.band || "Unknown", note: "Band", tap: true },
                { key: "scan", icon: "search", label: "Scan", note: "Other networks", tap: true }
            ]
            onDetail: k => { if (k === "scan") looking = true; else if (k === "address" && Links.address) { Quickshell.clipboardText = Links.address; copied = true } }
            power: Links.wifiOn; live: Links.wifi !== null
            icon: Links.wifiOn ? "wifi" : "plane"
            title: Links.wifi?.name ?? (Links.wifiOn ? Links.cable ? "Cable" : "Looking around" : "Wi-Fi is off")
            note: Links.wifi ? "Connected" : !Links.wifiOn ? "Click to turn on" : Links.networks.length + " in reach"
            ask: asking?.name ?? ""
            onCentreClicked: if (!Links.wifiOn) Links.toggleWifi()
            onHeld: Links.leave()
            onSecondary: n => { if (n.known) forget = n }
            onPicked: n => {
                if (forget === n) { forget = null; n.forget(); return }
                if (n.known || Links.open(n)) return Links.join(n, "")
                if (Links.company(n)) { Ui.close(); Quickshell.execDetached(["nm-connection-editor"]); return }
                problem = ""; asking = n
            }
            onSubmitted: t => { const n = asking; asking = null; Links.join(n, t) }
            onCancelled: asking = null
        }
    }
    Page {
        name: "bluetooth"
        sourceComponent: Hub {
            id: blue
            property var forget: null
            readonly property var mine: Links.blueDevice
            width: 740; height: 430
            function kind(d) { const i = d?.icon ?? ""; return i.startsWith("audio") ? "headphones" : i.startsWith("phone") ? "phone" : i === "input-keyboard" ? "keyboard" : i === "input-mouse" ? "mouse" : "bluetooth" }
            onMineChanged: if (mine) looking = false
            Timer { interval: 3000; running: blue.forget !== null; onTriggered: blue.forget = null }
            items: Links.devices
            describe: d => ({
                label: blue.forget === d ? "Forget it?" : d.name, icon: blue.kind(d), lit: d.connected, busy: d.pairing || d.state === 3, tap: blue.forget === d,
                note: blue.forget === d ? "Click to confirm" : d.pairing ? "Pairing" : d.state === 3 ? "Connecting" : d.connected ? "Connected" + Links.charge(d) : d.paired ? "Saved" : "New"
            })
            details: (mine?.batteryAvailable ? [{ key: "battery", icon: "battery", label: Math.round(mine.battery * 100) + "%", note: "Battery", tap: true }] : []).concat([
                { key: "address", icon: "globe", label: mine?.address ?? "", note: "Address", tap: true },
                { key: "forget", icon: "trash", label: "Unpair", note: "Hold to remove" },
                { key: "scan", icon: "search", label: "Scan", note: "Other devices", tap: true }
            ])
            onDetail: k => { if (k === "scan") looking = true; else if (k === "forget") mine?.forget() }
            power: Links.blueOn; live: mine !== null
            icon: mine ? kind(mine) : "bluetooth"
            title: mine?.name ?? (Links.blueOn ? "Looking around" : "Bluetooth is off")
            note: mine ? "Connected" : !Links.blueOn ? "Click to turn on" : Links.devices.length + " in reach"
            onCentreClicked: if (!Links.blueOn) Links.toggleBlue()
            onHeld: mine?.disconnect()
            onSecondary: d => { if (d.paired) forget = d }
            onPicked: d => { if (forget === d) { forget = null; d.forget() } else Links.use(d) }
        }
    }
    Item {
        id: tabs
        readonly property bool blue: root.mode === "bluetooth"
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: 16 }
        height: 46; opacity: root.round ? 1 : 0; visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Motion.quick } }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter; width: 300; height: 46; radius: 23; color: Theme.raised
            Rectangle { x: tabs.blue ? 150 : 4; y: 4; width: 146; height: 38; radius: 19; color: Theme.accent; Behavior on x { Slide {} } }
            Repeater {
                model: [{ mode: "wifi", icon: "wifi", text: "Wi-Fi" }, { mode: "bluetooth", icon: "bluetooth", text: "Bluetooth" }]
                Item {
                    id: tab
                    required property var modelData
                    required property int index
                    readonly property color ink: root.mode === modelData.mode ? Theme.accentInk : Theme.ink
                    x: index * 150; width: 150; height: 46
                    Row { anchors.centerIn: parent; spacing: 8; Icon { name: tab.modelData.icon; size: 17; color: tab.ink; anchors.verticalCenter: parent.verticalCenter } Label { text: tab.modelData.text; font.weight: Font.Bold; font.pixelSize: 14; color: tab.ink } }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.open = tab.modelData.mode }
                }
            }
        }
        IconButton { x: 20; rest: Theme.raised; implicitWidth: 46; implicitHeight: 46; icon: "tune"; onClicked: { Ui.close(); Quickshell.execDetached([tabs.blue ? "blueman-manager" : "nm-connection-editor"]) } }
        IconButton { x: parent.width - 66; rest: Theme.raised; implicitWidth: 46; implicitHeight: 46; icon: "power"; on: tabs.blue ? Links.blueOn : Links.wifiOn; onClicked: tabs.blue ? Links.toggleBlue() : Links.toggleWifi() }
    }
}
