pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth

// What this computer is connected to.
Singleton {
    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property var wifi: {
        for (const d of Networking.devices.values) if (d.networks) for (const n of d.networks.values) if (n.connected) return n
        return null
    }
    readonly property bool cable: Networking.devices.values.some(d => !d.networks && d.connected)
    readonly property string netText: wifi ? wifi.name : cable ? "Cable" : wifiOn ? "Not connected" : "Off"

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool blueOn: adapter?.enabled ?? false
    readonly property var blueDevice: Bluetooth.devices.values.find(d => d.connected) ?? null
    readonly property string blueText: !blueOn ? "Off" : blueDevice ? blueDevice.name + (blueDevice.batteryAvailable ? "  " + Math.round(blueDevice.battery * 100) + "%" : "") : "On"

    readonly property bool airplane: !wifiOn && !blueOn
    function toggleWifi() { Networking.wifiEnabled = !Networking.wifiEnabled }
    function toggleBlue() { if (adapter) adapter.enabled = !adapter.enabled }
    function toggleAirplane() { const on = airplane; Networking.wifiEnabled = on; if (adapter) adapter.enabled = on }
}
