import QtQuick
import Quickshell.Widgets
import qs.common
import qs.services

Row {
    id: root
    readonly property var p: Media.player
    spacing: 14
    ClippingRectangle {
        width: 84; height: 84; radius: 14; color: Theme.raised
        Icon { anchors.centerIn: parent; name: "music"; size: 30; color: Theme.muted }
        Image { anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(168, 168) }
    }
    Column {
        width: root.width - 98; anchors.verticalCenter: parent.verticalCenter; spacing: 2
        Label { width: parent.width; text: root.p?.trackTitle || "Nothing playing"; font.weight: Font.DemiBold }
        Label { width: parent.width; text: root.p?.trackArtist ?? ""; color: Theme.muted; font.pixelSize: 14; visible: text !== "" }
        Row {
            visible: root.p !== null
            IconButton { icon: "prev"; enabled: root.p?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.p.previous() }
            IconButton { icon: root.p?.isPlaying ? "pause" : "play"; onClicked: root.p.togglePlaying() }
            IconButton { icon: "next"; enabled: root.p?.canGoNext ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.p.next() }
        }
    }
}
