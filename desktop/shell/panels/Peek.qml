import QtQuick

// A thin strip on a screen edge. Touch it and "out" turns on; it turns off
// shortly after the pointer has left both the strip and the panel.
Item {
    id: root
    property bool active: true      // off while the panel is showing anyway
    property bool over: false       // pointer is on the panel
    property bool out: false
    readonly property bool strip: hover.hovered && active
    HoverHandler { id: hover }
    onStripChanged: strip ? (away.stop(), out = true) : away.restart()
    onOverChanged: over ? away.stop() : away.restart()
    onActiveChanged: if (!active) out = false
    Timer { id: away; interval: 350; onTriggered: if (!root.strip && !root.over) root.out = false }
}
