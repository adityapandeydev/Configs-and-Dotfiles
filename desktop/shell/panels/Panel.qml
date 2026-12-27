import QtQuick
import qs.common

// Something that grows out of a screen edge. Frame.js draws its outline,
// this item clips the content to the part that is already out.
Item {
    id: root
    required property string edge          // t r b l
    required property real at              // centre along the edge
    property bool open: false
    property real openLen: 300
    property real openDep: 200
    property real restLen: openLen * 0.45  // length while closed
    property real restDep: 0
    property real inset: edge === "t" ? Theme.barHeight : 0
    property real contentW: vertical ? openDep : openLen
    property real contentH: vertical ? openLen : openDep
    property int enterTime: Motion.enter
    property list<real> enterCurve: Motion.curve
    property bool fromTop: false          // side panels: keep content at the top instead of centred
    property bool fade: true               // off: content is solid and simply slides with the panel
    readonly property bool vertical: edge === "l" || edge === "r"
    readonly property bool showing: dep > 0.8
    readonly property var shape: ({ edge: edge, at: at, len: len, dep: dep })
    default property alias content: holder.data

    property real len: open ? openLen : restLen
    property real dep: open ? openDep : restDep
    Behavior on len { Slide { duration: root.open ? root.enterTime : Motion.leave; easing.bezierCurve: root.open ? root.enterCurve : Motion.plain } }
    Behavior on dep { Slide { duration: root.open ? root.enterTime : Motion.leave; easing.bezierCurve: root.open ? root.enterCurve : Motion.plain } }

    visible: showing
    clip: true
    width: vertical ? dep : len
    height: vertical ? len : dep
    x: edge === "l" ? inset : edge === "r" ? parent.width - dep - inset : at - len / 2
    y: edge === "t" ? inset : edge === "b" ? parent.height - dep - inset : at - len / 2

    Item {
        id: holder
        width: root.contentW; height: root.contentH
        // Stay glued to the moving side, so content travels with the panel.
        x: root.edge === "r" ? 0 : root.edge === "l" ? root.width - width : (root.width - width) / 2
        y: root.edge === "b" ? 0 : root.edge === "t" ? root.height - height : root.fromTop ? 0 : (root.height - height) / 2
        opacity: root.open || !root.fade ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.open ? Motion.quick : Motion.quick * 0.7 } }
    }
}
