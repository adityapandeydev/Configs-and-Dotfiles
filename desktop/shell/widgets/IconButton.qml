import QtQuick
import qs.common

Press {
    id: root
    property string icon
    property real iconSize: 18
    property real stroke: 2
    property color tint: content
    implicitWidth: 36; implicitHeight: 36
    radius: height / 2
    Icon { anchors.centerIn: parent; name: root.icon; size: root.iconSize; color: root.tint; stroke: root.stroke }
}
