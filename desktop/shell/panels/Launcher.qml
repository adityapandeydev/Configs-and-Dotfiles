import QtQuick
import Quickshell
import qs.common
import qs.widgets
import qs.services

Item {
    id: root
    readonly property string sum: Apps.calculate(input.text)
    readonly property var hits: sum ? [] : Apps.search(input.text)
    function go(e) { Ui.close(); Apps.launch(e) }

    Rectangle {
        id: field
        x: 28; y: 24; width: parent.width - 56; height: 52; radius: 18; color: Theme.raised
        Icon { id: glass; name: "search"; x: 18; anchors.verticalCenter: parent.verticalCenter }
        TextInput {
            id: input
            anchors { left: glass.right; leftMargin: 12; right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            color: Theme.ink; font.family: Theme.font; font.pixelSize: 19; clip: true; selectByMouse: true; selectionColor: Theme.accent; focus: true
            Component.onCompleted: forceActiveFocus()
            onTextChanged: grid.currentIndex = 0
            Keys.onPressed: e => {
                const step = { [Qt.Key_Down]: 6, [Qt.Key_Up]: -6, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }[e.key]
                    ?? (e.key === Qt.Key_Right && cursorPosition === text.length ? 1 : e.key === Qt.Key_Left && (cursorPosition === 0 || grid.currentIndex > 0) ? -1 : 0)
                if (step) { grid.currentIndex = Math.max(0, Math.min(root.hits.length - 1, grid.currentIndex + step)); e.accepted = true }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    if (root.sum) { Quickshell.clipboardText = root.sum; Ui.close() } else if (root.hits[grid.currentIndex]) root.go(root.hits[grid.currentIndex])
                    e.accepted = true
                } else if (e.key === Qt.Key_Escape) { Ui.close(); e.accepted = true }
            }
            Label { visible: !input.text; text: "Find an app, or type 24*7"; color: Theme.muted; font.pixelSize: 19 }
        }
    }
    GridView {
        id: grid
        x: 28; y: 92; width: parent.width - 56; height: parent.height - y - 14; clip: true
        cellWidth: Math.floor(width / 6); cellHeight: 108
        model: ScriptModel { values: root.hits }
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Motion.quick
        highlight: Rectangle { radius: 20; color: Theme.raised }
        add: Transition { NumberAnimation { properties: "opacity,scale"; from: 0; to: 1; duration: Motion.quick } }
        displaced: Transition { Slide { properties: "x,y" } NumberAnimation { properties: "opacity,scale"; to: 1; duration: Motion.quick } }
        move: Transition { Slide { properties: "x,y" } }
        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            Column {
                anchors.centerIn: parent; spacing: 8; width: parent.width - 12
                AppIcon { anchors.horizontalCenter: parent.horizontalCenter; width: 52; height: 52; entry: cell.modelData; scale: tap.pressed ? 0.88 : 1; Behavior on scale { Slide { duration: Motion.quick } } }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: cell.modelData.name; font.pixelSize: 13; font.weight: Font.Medium }
            }
            MouseArea { id: tap; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: grid.currentIndex = cell.index; onClicked: root.go(cell.modelData) }
        }
    }
    Column {
        x: 34; y: 104; visible: root.sum !== "" || root.hits.length === 0
        Label { text: root.sum ? "= " + root.sum : "No match"; font.pixelSize: root.sum ? 54 : 26; font.weight: Font.DemiBold }
        Label { visible: root.sum !== ""; text: "Press Enter to copy"; color: Theme.muted }
    }
}
