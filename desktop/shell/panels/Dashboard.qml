import QtQuick
import qs.common
import qs.widgets
import qs.services

Panel {
    id: root
    edge: "t"; openLen: 620; openDep: 330; restLen: 200
    property int offset: 0
    onOpenChanged: if (open) offset = 0
    readonly property date month: new Date(Time.now.getFullYear(), Time.now.getMonth() + offset, 1)
    MouseArea { anchors.fill: parent }
    Column {
        x: 28; y: 14; width: 290
        Label { text: Time.text; font.pixelSize: 86; font.weight: Font.DemiBold; font.letterSpacing: -2 }
        Label { text: Qt.formatDateTime(Time.now, "dddd, d MMMM"); color: Theme.muted }
    }
    Row {
        x: 28; y: 152; spacing: 14; visible: Weather.ready
        Icon { name: Weather.icon; size: 34; stroke: 1.7; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { text: Weather.temperature + "  " + Weather.words; font.weight: Font.DemiBold; font.pixelSize: 16 }
            Label { text: Weather.ready && Weather.days.length ? `${Weather.days[0].low}° to ${Weather.days[0].high}° in ${Weather.spot.name}, tomorrow ${Weather.days[1].high}°` : ""; font.pixelSize: 13; color: Theme.muted }
        }
    }
    Player { x: 28; width: 290; anchors.bottom: parent.bottom; anchors.bottomMargin: 26 }
    Column {
        anchors { right: parent.right; rightMargin: 26; top: parent.top; topMargin: 18 }
        width: 238; spacing: 6
        Item {
            width: parent.width; height: 32
            Label { x: 8; anchors.verticalCenter: parent.verticalCenter; text: Qt.formatDate(root.month, "MMMM yyyy"); font.weight: Font.DemiBold; font.pixelSize: 16 }
            Row { anchors.right: parent.right; IconButton { implicitWidth: 32; implicitHeight: 32; icon: "left"; iconSize: 15; onClicked: root.offset-- } IconButton { implicitWidth: 32; implicitHeight: 32; icon: "right"; iconSize: 15; onClicked: root.offset++ } }
        }
        Grid {
            columns: 7
            Repeater {
                model: 49
                Rectangle {
                    id: day
                    required property int index
                    readonly property int number: index - 7 - (root.month.getDay() + 6) % 7 + 1
                    readonly property bool real: index >= 7 && number > 0 && number <= new Date(root.month.getFullYear(), root.month.getMonth() + 1, 0).getDate()
                    readonly property bool today: real && root.offset === 0 && number === Time.now.getDate()
                    width: 34; height: 34; radius: 17; color: today ? Theme.accent : "transparent"
                    Label { anchors.centerIn: parent; font.pixelSize: 13; font.weight: day.today ? Font.Bold : Font.Normal; text: day.index < 7 ? "MTWTFSS"[day.index] : day.real ? day.number : ""; color: day.today ? Theme.accentInk : day.index < 7 ? Theme.muted : Theme.ink }
                }
            }
        }
    }
}
