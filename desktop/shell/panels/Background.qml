import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

// Wallpaper. A new picture slides up over the old one.
PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "desktop-wallpaper"
    color: "#141517"
    property bool flip: false
    property string want: Settings.wallpaper
    onWantChanged: load()
    Component.onCompleted: load()
    function load() {
        if (!want) return
        const next = flip ? a : b
        next.source = "file://" + want
        if (next.status === Image.Ready) reveal(next)
    }
    function reveal(img) {
        if (img !== (flip ? a : b)) return
        flip = !flip
        img.parent.z = 1; (img === a ? b : a).parent.z = 0
        up.stop(); up.target = img.parent; up.start()
    }
    component Pic: Image {
        width: win.width; height: win.height; anchors.bottom: parent.bottom
        fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
        sourceSize: Qt.size(win.width * win.devicePixelRatio, 0)
        onStatusChanged: if (status === Image.Ready) win.reveal(this); else if (status === Image.Error) Wallpapers.bad(win.want)
    }
    Item { anchors.bottom: parent.bottom; width: parent.width; height: parent.height; clip: true; Pic { id: a } }
    Item { anchors.bottom: parent.bottom; width: parent.width; height: parent.height; clip: true; Pic { id: b } }
    NumberAnimation { id: up; property: "height"; from: 0; to: win.height; duration: Motion.enter * 1.8; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.plain }
}
