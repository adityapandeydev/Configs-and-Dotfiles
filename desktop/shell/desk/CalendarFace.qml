import QtQuick
import qs.common
import qs.widgets
import qs.services

Card {
    id: root
    width: 310; height: 230
    readonly property date today: Time.now
    readonly property int weekNumber: { const d = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 3 - (today.getDay() + 6) % 7), j = new Date(d.getFullYear(), 0, 4); return 1 + Math.round(((d - j) / 86400000 - 3 + (j.getDay() + 6) % 7) / 7) }
    Item {
        x: 18; y: 16; width: 126; height: 126
        Cookie { anchors.fill: parent; waves: 9; depth: 0.05; color: Qt.alpha(Theme.accent, 0.2) }
        Label { anchors.centerIn: parent; text: root.today.getDate(); font.pixelSize: 68; font.weight: Font.Black; font.letterSpacing: -2; color: Theme.accent }
    }
    Column {
        x: 162; y: 40; spacing: 3; width: parent.width - x - 14
        Label { width: parent.width; text: Qt.formatDate(root.today, "dddd").toUpperCase(); font.pixelSize: 13; font.weight: Font.Black; font.letterSpacing: 0.6; color: Theme.accent }
        Label { width: parent.width; text: Qt.formatDate(root.today, "MMMM"); font.pixelSize: 23; font.weight: Font.Black }
        Label { text: root.today.getFullYear() + "  ·  Week " + root.weekNumber; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.muted }
    }
    Row {
        x: 15; y: 156
        Repeater {
            model: 7
            Rectangle {
                id: day
                required property int index
                readonly property int back: (root.today.getDay() + 6) % 7
                readonly property bool now: index === back
                width: 40; height: 58; radius: 14; color: now ? Theme.accent : "transparent"
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 10; text: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"][day.index]; font.pixelSize: 11; font.weight: Font.Bold; color: day.now ? Theme.accentInk : Theme.muted }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 28; text: new Date(root.today.getFullYear(), root.today.getMonth(), root.today.getDate() - day.back + day.index).getDate(); font.weight: Font.Black; color: day.now ? Theme.accentInk : Theme.ink }
            }
        }
    }
}
