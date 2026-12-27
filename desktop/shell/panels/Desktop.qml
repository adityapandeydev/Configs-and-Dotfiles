import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common/Frame.js" as Frame
import qs.common
import qs.services

// One transparent window per screen that holds the bar and every panel.
PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    // A real fullscreen window covers the top layer, so move above it then.
    WlrLayershell.layer: full ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "desktop-shell"
    readonly property bool full: Ui.full(screen)
    readonly property bool barOut: !full || topEdge.out || quick.open || ["dashboard", "controls", "system"].indexOf(panel) >= 0
    property real barNow: barOut ? Theme.barHeight : 0
    Behavior on barNow { Slide { duration: win.barOut ? Motion.enter : Motion.leave; easing.bezierCurve: Motion.plain } }
    property real corner: full ? 0 : Theme.radius
    Behavior on corner { Slide { easing.bezierCurve: Motion.plain } }
    readonly property bool here: Hyprland.focusedMonitor === null || Hyprland.focusedMonitor.name === screen.name
    readonly property string panel: here ? Ui.open : ""
    WlrLayershell.keyboardFocus: panel !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Closed: only the visible parts take clicks. Open: a click anywhere else closes.
    mask: panel !== "" ? null : visibleParts
    Region {
        id: visibleParts
        Region { item: bar }
        Region { item: rail }
        Region { item: dock }
        Region { item: topEdge }
        Region { item: leftEdge }
        Region { item: bottomEdge }
        Region { item: toasts }
    }
    MouseArea { anchors.fill: parent; enabled: win.panel !== ""; onClicked: Ui.close() }

    readonly property string outline: width > 0 && height > 0 ? Frame.build(width, height, barNow, Theme.radius * barNow / Theme.barHeight, corner, full ? 1 : 0,
        [dashboard.shape, controls.shape, quick.shape, system.shape, toasts.shape, osd.shape, dock.shape, rail.shape]) : "M0 0"

    Item {
        id: chrome
        anchors.fill: parent
        Overview { id: overview; anchors.fill: parent; open: win.panel === "overview"; screen: win.screen }

        Shifter { id: shifter; anchors.fill: parent; open: win.panel === "wallpaper" }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: Theme.shell; strokeColor: "transparent"; strokeWidth: -1; fillRule: ShapePath.OddEvenFill
                PathSvg { path: `M0 0H${win.width}V${win.height}H0Z` + win.outline }
            }
            ShapePath { fillColor: "transparent"; strokeColor: Theme.line; strokeWidth: 1; PathSvg { path: win.outline } }
        }
        // Each edge brings back only its own panel.
        Peek { id: topEdge; active: win.full; over: bar.hovered; width: parent.width; height: active ? 3 : 0 }
        Peek { id: leftEdge; active: !rail.pinned; over: rail.hovered; y: 40; width: active ? 3 : 0; height: parent.height - 80 }
        Peek { id: bottomEdge; active: !dock.pinned; over: dock.hovered; x: 40; width: parent.width - 80; height: active ? 3 : 0; anchors.bottom: parent.bottom }
        IdleInhibitor { window: win; enabled: Ui.awake }

        Bar { id: bar; width: parent.width; height: win.barNow }
        System { id: system; inset: win.barNow; at: Theme.radius + 28 + openLen / 2; open: win.panel === "system" }
        Rail { id: rail; pinned: Settings.dockPinned && !win.full; peek: leftEdge.out; at: win.height / 2; monitor: Hyprland.monitorFor(win.screen) }
        Dashboard { id: dashboard; inset: win.barNow; at: win.width / 2; open: win.panel === "dashboard" }
        Controls { id: controls; inset: win.barNow; at: win.width - Theme.radius - 28 - openLen / 2; open: win.panel === "controls" }
        Quick { id: quick; inset: win.barNow; panel: win.panel; at: Math.min(bar.spot(mode), win.width - Theme.radius - 28 - openLen / 2) }
        Toasts { id: toasts; history: win.panel === "notifications"; screenHeight: win.height; here: win.here }
        Osd { id: osd; at: win.height * 0.56; here: win.here }

        Dock { id: dock; at: win.width / 2; panel: win.panel; pinned: Settings.dockPinned && !win.full; peek: bottomEdge.out; maxWidth: win.width - 120 }
    }
    Globe { anchors.fill: parent; screen: win.screen; here: win.here; chrome: chrome }

    Item { focus: true; Keys.onEscapePressed: Ui.close(); id: keys }
    onPanelChanged: if (["launcher", "clipboard", "wallpaper"].indexOf(panel) < 0) keys.forceActiveFocus()
}
