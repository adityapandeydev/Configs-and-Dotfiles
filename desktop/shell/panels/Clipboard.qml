import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.widgets
import qs.services

Item {
    id: root
    readonly property var hits: Clips.search(input.text)
    function use(item) { if (!item) return; Clips.copy(item); Ui.close() }
    Component.onCompleted: Clips.refresh()
    Rectangle {
        x: 28; y: 24; width: parent.width - 56; height: 52; radius: 18; color: Theme.raised
        Icon { id: glass; name: "search"; x: 18; anchors.verticalCenter: parent.verticalCenter }
        TextInput {
            id: input
            anchors { left: glass.right; leftMargin: 12; right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            color: Theme.ink; font.family: Theme.font; font.pixelSize: 19; clip: true; selectionColor: Theme.accent; focus: true
            Component.onCompleted: forceActiveFocus()
            onTextChanged: list.currentIndex = 0
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onReturnPressed: root.use(root.hits[list.currentIndex])
            Keys.onEnterPressed: root.use(root.hits[list.currentIndex])
            Keys.onEscapePressed: Ui.close()
            Label { visible: !input.text; text: "Search what you copied"; color: Theme.muted; font.pixelSize: 19 }
        }
    }
    ListView {
        id: list
        x: 28; y: 92; width: parent.width - 56; height: parent.height - y - 14; clip: true; spacing: 2
        model: ScriptModel { values: root.hits; objectProp: "id" }
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Motion.quick
        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: list.width; height: modelData.image ? 84 : 44; radius: 12
            color: ListView.isCurrentItem ? Theme.raised : "transparent"
            Label { visible: !row.modelData.image; x: 16; width: parent.width - 32; anchors.verticalCenter: parent.verticalCenter; text: row.modelData.text; maximumLineCount: 1 }
            ClippingRectangle { visible: row.modelData.image !== ""; x: 16; width: 116; height: 68; radius: 8; color: Theme.shell; anchors.verticalCenter: parent.verticalCenter; Image { anchors.fill: parent; source: row.modelData.image; sourceSize: Qt.size(232, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
            Label { visible: row.modelData.image !== ""; x: 148; anchors.verticalCenter: parent.verticalCenter; text: "Picture"; color: Theme.muted }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: list.currentIndex = row.index; onClicked: root.use(row.modelData) }
        }
    }
    Label { anchors.centerIn: parent; visible: root.hits.length === 0; text: input.text ? "No match" : "Nothing copied yet"; color: Theme.muted; font.pixelSize: 20 }
}
