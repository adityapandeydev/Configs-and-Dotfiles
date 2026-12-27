import QtQuick
import qs.common
import qs.widgets
import qs.services

// The dock, the launcher and the wallpaper picker are one panel that changes size.
Panel {
    id: root
    required property string panel
    required property bool pinned
    required property bool peek
    property alias hovered: hover.hovered
    required property real maxWidth
    edge: "b"
    readonly property string mode: ["launcher", "clipboard", "wallpaper"].indexOf(panel) >= 0 ? panel : "dock"
    readonly property bool dockOut: pinned || peek
    readonly property real dockLen: Math.min(maxWidth, row.width + 32)
    open: mode !== "dock" || dockOut
    openLen: mode === "launcher" || mode === "clipboard" ? 760 : mode === "wallpaper" ? Math.min(1000, maxWidth) : dockLen
    openDep: mode === "launcher" || mode === "clipboard" ? 440 : mode === "wallpaper" ? 232 : Theme.dockDepth
    restLen: dockLen
    contentW: openLen; contentH: openDep

    HoverHandler { id: hover }

    MouseArea { anchors.fill: parent; enabled: root.mode !== "dock" }   // clicks inside do not close
    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        y: 10; spacing: 10
        opacity: root.mode === "dock" ? 1 : 0; visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Motion.quick } }
        Press {
            width: 46; height: 46; rest: Theme.raised; onClicked: Ui.toggle("launcher")
            Icon { anchors.centerIn: parent; name: "apps"; size: 22; stroke: 3.2 }
        }
        Repeater {
            model: Apps.dock
            Item {
                id: app
                required property var modelData
                readonly property bool front: modelData.windows.some(w => w.activated)
                width: 46; height: 58
                AppIcon {
                    width: 46; height: 46
                    entry: app.modelData.entry; fallbackId: app.modelData.id ?? ""
                    scale: tap.pressed ? 0.86 : tap.containsMouse ? 1.12 : 1; transformOrigin: Item.Bottom
                    Behavior on scale { Slide { duration: Motion.quick } }
                }
                Rectangle {
                    visible: app.modelData.windows.length > 0
                    anchors.horizontalCenter: parent.horizontalCenter; y: 50
                    width: app.front ? 16 : 5; height: 4; radius: 2; color: app.front ? Theme.accent : Theme.muted
                    Behavior on width { Slide {} }
                }
                MouseArea {
                    id: tap
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: e => { e.button === Qt.MiddleButton ? Apps.launch(app.modelData.entry) : Apps.press(app.modelData) }
                }
            }
        }
    }
    Loader { active: root.mode === "launcher" || opacity > 0; opacity: root.mode === "launcher" ? 1 : 0; anchors.fill: parent; sourceComponent: Launcher {} Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
    Loader { active: root.mode === "clipboard" || opacity > 0; opacity: root.mode === "clipboard" ? 1 : 0; anchors.fill: parent; sourceComponent: Clipboard {} Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
    Loader { active: root.mode === "wallpaper" || opacity > 0; opacity: root.mode === "wallpaper" ? 1 : 0; anchors.fill: parent; sourceComponent: WallpaperPicker {} Behavior on opacity { NumberAnimation { duration: Motion.quick } } }
}
