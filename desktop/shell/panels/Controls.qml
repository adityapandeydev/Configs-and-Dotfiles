import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.common
import qs.widgets
import qs.services

Panel {
    id: root
    edge: "t"; openLen: 372; openDep: body.height + 42; restLen: 180
    onOpenChanged: if (open) Brightness.refresh()
    component Toggle: Press {
        id: t
        property string icon
        property string label
        width: 157; height: 56; radius: 16; rest: Theme.raised
        Row { anchors.verticalCenter: parent.verticalCenter; x: 18; spacing: 10; Icon { name: t.icon; color: t.content; anchors.verticalCenter: parent.verticalCenter } Label { text: t.label; color: t.content; font.weight: Font.Medium } }
    }
    component Level: Row {
        id: l
        property string icon
        property alias value: s.value
        property alias dim: s.dim
        signal moved(real v)
        signal iconClicked()
        spacing: 8; height: 52
        IconButton { icon: l.icon; anchors.verticalCenter: parent.verticalCenter; onClicked: l.iconClicked() }
        Slider { id: s; width: 236; anchors.verticalCenter: parent.verticalCenter; onMoved: v => l.moved(v) }
        Label { width: 36; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: Math.round(s.value * 100); font.weight: Font.DemiBold }
    }
    function duration(s) { const h = Math.floor(s / 3600), m = Math.round(s % 3600 / 60); return h ? `${h} h ${m} min` : `${m} min` }
    MouseArea { anchors.fill: parent }
    Column {
        id: body
        x: 24; y: 18; width: 324
        Grid {
            columns: 2; spacing: 10; bottomPadding: 10
            Toggle { icon: "wifi"; label: "Wi-Fi"; on: Networking.wifiEnabled; onClicked: Networking.wifiEnabled = !Networking.wifiEnabled }
            Toggle { icon: "bluetooth"; label: "Bluetooth"; on: Bluetooth.defaultAdapter?.enabled ?? false; enabled: Bluetooth.defaultAdapter !== null; opacity: enabled ? 1 : 0.5; onClicked: Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled }
            Toggle { icon: "bell"; label: "Quiet"; on: Settings.quiet; onClicked: Settings.quiet = !Settings.quiet }
            Toggle { icon: "moon"; label: "Dark mode"; on: Settings.dark; onClicked: Settings.dark = !Settings.dark }
        }
        Level { icon: Audio.muted ? "mute" : "volume"; value: Audio.volume; dim: Audio.muted; onMoved: v => Audio.setVolume(v); onIconClicked: Audio.toggleMute() }
        Level { visible: Brightness.available; icon: "sun"; value: Brightness.value; onMoved: v => Brightness.set(v) }
        Level { icon: "mic"; value: Audio.mic; dim: Audio.micMuted; onMoved: v => Audio.setMic(v) }
        Item {
            width: parent.width; height: 56
            Label {
                anchors.verticalCenter: parent.verticalCenter; width: 170; font.pixelSize: 14; color: Theme.muted
                readonly property var b: UPower.displayDevice
                text: !b?.isLaptopBattery ? "" : UPower.onBattery ? (b.timeToEmpty > 0 ? root.duration(b.timeToEmpty) + " left" : "On battery") : (b.timeToFull > 0 ? "Full in " + root.duration(b.timeToFull) : "Plugged in")
            }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 8
                IconButton { rest: Theme.raised; implicitWidth: 42; implicitHeight: 42; icon: "overview"; onClicked: Ui.toggle("overview") }
                IconButton { rest: Theme.raised; implicitWidth: 42; implicitHeight: 42; icon: "lock"; onClicked: { Ui.close(); Quickshell.execDetached([Quickshell.shellDir + "/../scripts/lock.sh"]) } }
                IconButton { rest: Theme.raised; implicitWidth: 42; implicitHeight: 42; icon: "power"; onClicked: Ui.toggle("system") }
            }
        }
    }
}
