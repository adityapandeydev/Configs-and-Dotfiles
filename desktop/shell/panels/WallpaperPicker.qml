import QtQuick
import Quickshell.Widgets
import qs.common
import qs.widgets
import qs.services

ListView {
    id: list
    anchors.fill: parent; anchors.margins: 24
    orientation: ListView.Horizontal; spacing: 14; clip: true
    model: Wallpapers.files
    cacheBuffer: 400
    focus: true
    highlightMoveDuration: Motion.enter
    Component.onCompleted: { forceActiveFocus(); currentIndex = Math.max(0, Wallpapers.files.indexOf(Settings.wallpaper)); positionViewAtIndex(currentIndex, ListView.Center) }
    Keys.onRightPressed: incrementCurrentIndex()
    Keys.onLeftPressed: decrementCurrentIndex()
    Keys.onReturnPressed: Settings.wallpaper = Wallpapers.files[currentIndex]
    Keys.onEscapePressed: Ui.close()
    WheelHandler { onWheel: e => list.contentX = Math.max(0, Math.min(list.contentWidth - list.width, list.contentX - e.angleDelta.y - e.angleDelta.x)) }
    delegate: Item {
        id: tile
        required property string modelData
        required property int index
        property bool unreadable: false
        readonly property bool chosen: modelData === Settings.wallpaper
        width: 224; height: list.height
        ClippingRectangle {
            width: parent.width; height: 146; radius: 14; color: Theme.raised
            y: tap.containsMouse ? 0 : 4
            Behavior on y { Slide { duration: Motion.quick } }
            Label { anchors.centerIn: parent; visible: tile.unreadable; text: "Cannot read"; color: Theme.muted }
            Image { anchors.fill: parent; source: "file://" + tile.modelData; sourceSize: Qt.size(448, 0); asynchronous: true; fillMode: Image.PreserveAspectCrop; opacity: status === Image.Ready ? 1 : 0; onStatusChanged: if (status === Image.Error) tile.unreadable = true; Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
            Rectangle { anchors.fill: parent; radius: 14; color: "transparent"; border.width: tile.chosen ? 3 : tile.ListView.isCurrentItem ? 2 : 0; border.color: tile.chosen ? Theme.accent : Theme.muted }
        }
        Label { y: 158; width: parent.width; text: tile.modelData.split("/").pop(); font.pixelSize: 13; color: tile.chosen ? Theme.ink : Theme.muted }
        MouseArea { id: tap; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { list.currentIndex = tile.index; Settings.wallpaper = tile.modelData } }
    }
}
