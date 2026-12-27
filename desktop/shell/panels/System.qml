import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.common
import qs.widgets
import qs.services

// Opens from the CachyOS icon: switches, system numbers and leaving the session.
Panel {
    id: root
    edge: "t"; openLen: 404; openDep: body.height + 40; restLen: 180
    property string armed: ""
    onOpenChanged: armed = ""
    Timer { interval: 3000; running: root.armed !== ""; onTriggered: root.armed = "" }
    MouseArea { anchors.fill: parent }

    component Card: Rectangle { radius: 16; color: Theme.raised }
    component Quick: Item {
        id: quick
        property string icon
        property string label
        property bool on
        signal clicked()
        width: 116; height: 74
        Press { id: face; anchors.horizontalCenter: parent.horizontalCenter; width: 46; height: 46; rest: Theme.shell; on: quick.on; onClicked: quick.clicked(); Icon { anchors.centerIn: parent; name: quick.icon; color: face.content } }
        Label { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: quick.label; font.pixelSize: 13; color: quick.on ? Theme.ink : Theme.muted }
    }
    component Leave: Press {
        id: leave
        property string icon
        property string label
        property bool ask: true
        property var command
        width: 64; height: 62; rest: Theme.raised
        on: root.armed === label
        onClicked: {
            if (ask && root.armed !== label) { root.armed = label; return }
            Ui.close(); Quickshell.execDetached(command)
        }
        Column {
            anchors.centerIn: parent; spacing: 5
            Icon { name: leave.icon; color: leave.content; anchors.horizontalCenter: parent.horizontalCenter }
            Label { text: leave.on ? "Sure?" : leave.label; color: leave.content; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }

    Column {
        id: body
        x: 22; y: 16; width: 360; spacing: 10
        Row {
            spacing: 14; bottomPadding: 4
            Image { width: 42; height: 42; source: "file:///usr/share/icons/cachyos.svg"; sourceSize: Qt.size(84, 84) }
            Column {
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -2
                Label { text: Quickshell.env("USER") ?? ""; font.pixelSize: 18; font.weight: Font.DemiBold }
                Label { text: "On for " + Stats.since(Stats.uptime); font.pixelSize: 13; color: Theme.muted }
            }
        }
        Card {
            width: parent.width; height: 190
            Grid {
                x: 6; y: 14; columns: 3; rowSpacing: 14
                Quick { icon: "wifi"; label: "Wi-Fi"; on: Links.wifiOn; onClicked: Links.toggleWifi() }
                Quick { icon: "bluetooth"; label: "Bluetooth"; on: Links.blueOn; onClicked: Links.toggleBlue() }
                Quick { icon: "plane"; label: "Airplane"; on: Links.airplane; onClicked: Links.toggleAirplane() }
                Quick { icon: "bell"; label: "Quiet"; on: Settings.quiet; onClicked: Settings.quiet = !Settings.quiet }
                Quick { icon: "eye"; label: "Keep awake"; on: Ui.awake; onClicked: Ui.awake = !Ui.awake }
                Quick { icon: "leaf"; label: "Power saver"; on: PowerProfiles.profile === PowerProfile.PowerSaver; onClicked: PowerProfiles.profile = on ? PowerProfile.Balanced : PowerProfile.PowerSaver }
            }
        }
        Card {
            width: parent.width; height: 118
            Row {
                x: 12; y: 14; spacing: 8
                Ring { value: Stats.cpu; text: Math.round(Stats.cpu * 100) + "%"; label: "CPU" }
                Ring { value: Stats.ram; text: Math.round(Stats.ram * 100) + "%"; label: "Memory" }
                Ring { value: Stats.disk; text: Math.round(Stats.disk * 100) + "%"; label: "Disk" }
                Ring { value: Stats.temp / 100; text: Math.round(Stats.temp) + "°"; label: "CPU temp" }
            }
        }
        Row {
            spacing: 10
            Card {
                width: 175; height: 78
                Column {
                    x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 5
                    readonly property var b: UPower.displayDevice
                    Label { text: b?.isLaptopBattery ? Math.round(b.percentage * 100) + "% battery" : "No battery"; readonly property var b: UPower.displayDevice; font.weight: Font.DemiBold }
                    Label { text: PowerProfiles.profile === PowerProfile.Performance ? "Performance" : PowerProfiles.profile === PowerProfile.PowerSaver ? "Power saver" : "Balanced"; font.pixelSize: 13; color: Theme.muted }
                }
            }
            Card {
                width: 175; height: 78
                Column {
                    x: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 5
                    Row { spacing: 8; Icon { name: "down"; size: 16; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter } Label { text: Stats.rate(Stats.down); font.weight: Font.DemiBold } }
                    Row { spacing: 8; Icon { name: "up"; size: 16; color: Theme.muted; anchors.verticalCenter: parent.verticalCenter } Label { text: Stats.rate(Stats.up); font.pixelSize: 14; color: Theme.muted } }
                }
            }
        }
        Card { width: parent.width; height: 104; Player { x: 10; y: 10; width: parent.width - 20 } }
        Row {
            spacing: 10
            Leave { icon: "lock"; label: "Lock"; ask: false; command: [Quickshell.shellDir + "/../scripts/lock.sh"] }
            Leave { icon: "moon"; label: "Sleep"; command: ["systemctl", "suspend"] }
            Leave { icon: "logout"; label: "Log out"; command: ["sh", "-c", "if uwsm check is-active >/dev/null 2>&1; then uwsm stop; else hyprctl dispatch 'hl.dsp.exit()'; fi"] }
            Leave { icon: "restart"; label: "Restart"; command: ["systemctl", "reboot"] }
            Leave { icon: "power"; label: "Shut down"; command: ["systemctl", "poweroff"] }
        }
    }
}
