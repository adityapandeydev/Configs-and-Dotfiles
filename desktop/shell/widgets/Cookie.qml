import QtQuick
import QtQuick.Shapes
import qs.common

// A round shape with a softly waved edge.
Shape {
    id: root
    property color color: Theme.raised
    property int waves: 12
    property real depth: 0.026
    layer.enabled: true; layer.samples: 4; layer.smooth: true; layer.mipmap: true; layer.textureSize: Qt.size(width * 2, height * 2)
    ShapePath {
        strokeColor: "transparent"; fillColor: root.color
        PathSvg {
            path: {
                const c = root.width / 2, mid = c * (1 - root.depth) - 1, out = []
                for (let i = 0; i < 360; i++) { const a = i * Math.PI / 180, r = mid + c * root.depth * Math.cos(root.waves * a); out.push((c + r * Math.sin(a)).toFixed(2) + " " + (c - r * Math.cos(a)).toFixed(2)) }
                return "M" + out.join("L") + "Z"
            }
        }
    }
}
