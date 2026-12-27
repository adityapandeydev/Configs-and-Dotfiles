import QtQuick
import Quickshell
import qs.common

// App icon, or a tile with the first letter when the icon is not installed.
Item {
    id: root
    property var entry
    property string fallbackId: ""
    readonly property string icon: entry?.icon || fallbackId
    readonly property string path: !icon ? "" : icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
    Image { id: img; anchors.fill: parent; source: root.path; sourceSize: Qt.size(root.width * 2, root.height * 2); asynchronous: true; fillMode: Image.PreserveAspectFit }
    Rectangle {
        anchors.fill: parent; anchors.margins: parent.width * 0.04
        visible: root.path === "" || img.status === Image.Error
        radius: width * 0.26; color: Theme.dark ? "#3a3d43" : "#c9ccd3"
        Text { anchors.centerIn: parent; text: (root.entry?.name || root.fallbackId || "?").charAt(0).toUpperCase(); color: Theme.ink; font.family: Theme.font; font.pixelSize: parent.width * 0.5; font.weight: Font.DemiBold }
    }
}
