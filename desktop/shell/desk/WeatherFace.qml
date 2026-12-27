import QtQuick
import qs.common
import qs.widgets
import qs.services

Card {
    width: 310; height: 176
    Icon { x: 22; y: 22; name: Weather.icon; size: 54; stroke: 1.6; color: Theme.accent }
    Label { x: 94; y: 14; text: Weather.temperature || "--"; font.pixelSize: 48; font.weight: Font.Black; font.letterSpacing: -1 }
    Column {
        anchors { right: parent.right; rightMargin: 20 } y: 26; spacing: 2
        Label { anchors.right: parent.right; text: Weather.spot?.name ?? "No place set"; font.pixelSize: 14; font.weight: Font.Bold }
        Label { anchors.right: parent.right; text: Weather.words; font.pixelSize: 13; font.weight: Font.Bold; color: Theme.accent }
    }
    Row {
        x: 15; y: 92
        Repeater {
            model: Weather.days.slice(1, 6)
            Item {
                id: day
                required property var modelData
                width: 56; height: 72
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(new Date(day.modelData.date + "T12:00"), "ddd"); font.pixelSize: 11; font.weight: Font.Bold; color: Theme.muted }
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 19; size: 20; name: Weather.iconFor(day.modelData.code, 1); color: Theme.accent }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 45; text: day.modelData.high + "° " + day.modelData.low + "°"; font.pixelSize: 12; font.weight: Font.Bold }
            }
        }
    }
}
