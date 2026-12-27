import QtQuick
import QtQuick.Shapes
import "../common/Icons.js" as Icons
import qs.common

Item {
    id: root
    property string name
    property color color: Theme.ink
    property real stroke: 2
    property real size: 20
    implicitWidth: size; implicitHeight: size
    Shape {
        width: 24; height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.color; strokeWidth: root.stroke; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: Icons.paths[root.name] ?? "" }
        }
    }
}
