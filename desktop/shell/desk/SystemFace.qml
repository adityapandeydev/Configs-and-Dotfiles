import QtQuick
import qs.widgets
import qs.services

Card {
    id: root
    width: 350; height: 124
    Component.onCompleted: Stats.watchers++
    Component.onDestruction: Stats.watchers--
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: 17; spacing: 4
        Ring { value: Stats.cpu; text: Math.round(Stats.cpu * 100) + "%"; label: "CPU" }
        Ring { value: Stats.ram; text: Math.round(Stats.ram * 100) + "%"; label: "Memory" }
        Ring { value: Stats.disk; text: Math.round(Stats.disk * 100) + "%"; label: "Disk" }
        Ring { value: Stats.temp / 100; text: Math.round(Stats.temp) + "°"; label: "CPU temp" }
    }
}
