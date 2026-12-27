pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import qs.common

// What this computer is connected to, and what is in reach.
Singleton {
    id: root
    // Wi-Fi
    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property var wifiCard: Networking.devices.values.find(d => d.networks) ?? null
    readonly property var wifi: wifiCard?.networks.values.find(n => n.connected) ?? null
    readonly property bool cable: Networking.devices.values.some(d => !d.networks && d.connected)
    readonly property string netText: wifi ? wifi.name : cable ? "Cable" : wifiOn ? "Not connected" : "Off"
    readonly property var networks: !wifiOn || !wifiCard ? [] : wifiCard.networks.values.filter(n => n.name && !n.connected)
        .sort((a, b) => b.known - a.known || Math.round(b.signalStrength * 4) - Math.round(a.signalStrength * 4) || a.name.localeCompare(b.name))
    property var joining: null
    property string failed: ""       // name of the network that refused

    function open(n) { return n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe }
    function company(n) { return [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192, WifiSecurityType.DynamicWep, WifiSecurityType.Leap].indexOf(n.security) >= 0 }
    function join(n, password) {
        failed = ""; joining = n; giveUp.restart()
        password ? n.connectWithPsk(password) : n.connect()
    }
    function leave() { wifi?.disconnect() }
    function lockName(n) { return n ? WifiSecurityType.toString(n.security) : "" }
    property string address: ""
    property string band: ""
    readonly property string asked: Ui.open === "wifi" && wifi ? wifi.name : ""
    onAskedChanged: { address = ""; band = ""; if (asked !== "") facts.running = true }
    Process {
        id: facts
        command: ["sh", "-c", 'ip -4 -o addr show dev "$1" scope global | awk \'{sub("/.*","",$4); print $4; exit}\'; nmcli -t -f ACTIVE,FREQ device wifi list --rescan no | sed -n "s/^yes://p" | head -1', "_", root.wifiCard?.name ?? ""]
        stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"); root.address = l[0] ?? ""; const f = parseInt(l[1]); root.band = f ? (f / 1000).toFixed(1) + " GHz" : "" } }
    }
    Connections {
        target: root.joining
        function onConnectionFailed(reason) { root.failed = root.joining.name; root.joining = null }
        function onConnectedChanged() { if (root.joining?.connected) root.joining = null }
    }
    Timer { id: giveUp; interval: 40000; onTriggered: root.joining = null }
    // Look for networks and devices only while their panel is open.
    Binding { when: root.wifiCard !== null; target: root.wifiCard; property: "scannerEnabled"; value: Ui.open === "wifi" && root.wifiOn }

    // Bluetooth
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool blueOn: adapter?.enabled ?? false
    readonly property var blueDevice: Bluetooth.devices.values.find(d => d.connected) ?? null
    readonly property string blueText: !blueOn ? "Off" : blueDevice ? blueDevice.name + charge(blueDevice) : "On"
    readonly property var devices: !blueOn ? [] : Bluetooth.devices.values.filter(d => d !== blueDevice && d.name && (d.paired || !/^([0-9A-F]{2}[-:]){5}/i.test(d.name)))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    property var pairing: null
    function charge(d) { return d.batteryAvailable ? "  " + Math.round(d.battery * 100) + "%" : "" }
    function use(d) {
        if (d.connected) return d.disconnect()
        if (d.paired) return d.connect()
        pairing = d; d.trusted = true; d.pair()
    }
    Connections { target: root.pairing; function onPairedChanged() { if (root.pairing?.paired) { root.pairing.connect(); root.pairing = null } } }
    readonly property bool looking: Ui.open === "bluetooth" && blueOn
    onLookingChanged: if (adapter?.enabled) adapter.discovering = looking

    readonly property bool airplane: !wifiOn && !blueOn
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled }
    function toggleBlue() { if (adapter) adapter.enabled = !adapter.enabled }
    function toggleAirplane() { const on = airplane; Networking.wifiEnabled = on; if (adapter) adapter.enabled = on }
}
