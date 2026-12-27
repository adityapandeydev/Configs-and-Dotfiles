import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common

// Invisible strips that tell Hyprland how much room windows must leave.
Scope {
    id: root
    required property var screen
    readonly property bool full: Ui.full(screen)
    component Strip: PanelWindow {
        screen: root.screen
        // Remove the strip when it needs no room: a zone changed to 0 during start-up can be missed.
        visible: exclusiveZone > 0
        color: "transparent"
        implicitWidth: 1; implicitHeight: 1
        mask: Region {}
        WlrLayershell.namespace: "desktop-space"
    }
    Strip { anchors { top: true; left: true; right: true } exclusiveZone: root.full ? 0 : Theme.barHeight }
    Strip { anchors { left: true; top: true; bottom: true } exclusiveZone: Settings.dockPinned && !root.full ? Theme.railDepth - 6 : 0 }
    Strip { anchors { bottom: true; left: true; right: true } exclusiveZone: Settings.dockPinned && !root.full ? Theme.dockDepth : 0 }
}
