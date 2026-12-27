import QtQuick
import Quickshell
import qs.common
import qs.widgets
import qs.services

// New messages, or the whole list when opened from the bell.
Panel {
    id: root
    property bool history: false
    property bool here: true
    required property real screenHeight
    edge: "r"; enterTime: Motion.springTime; enterCurve: Motion.spring; fade: false; fromTop: true
    readonly property var items: history ? Notifs.history : Notifs.popups
    open: here && (history || items.length > 0)
    // What is on the card. Kept while it slides away, so it leaves with its text.
    property var kept: []
    property bool listing: false
    function sync() { if (open) { kept = items; listing = history } }
    onOpenChanged: Qt.callLater(sync)      // later: "open" and "items" change together
    onItemsChanged: Qt.callLater(sync)
    onHistoryChanged: Qt.callLater(sync)
    openDep: 360
    restLen: openLen
    openLen: Math.max(96, Math.min(screenHeight * 0.7, list.contentHeight + (listing ? 78 : 24)))
    // Keep the top where it is while the list grows.
    at: Theme.barHeight + 60 + len / 2
    MouseArea { anchors.fill: parent }
    Item {
        visible: root.listing; width: parent.width; height: 54
        Label { x: 22; anchors.verticalCenter: parent.verticalCenter; text: Notifs.history.length ? "Notifications" : "No notifications"; font.weight: Font.DemiBold }
        Press { visible: Notifs.history.length > 0; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } width: 64; height: 32; rest: Theme.raised; onClicked: Notifs.clear(); Label { anchors.centerIn: parent; text: "Clear"; font.pixelSize: 14 } }
    }
    ListView {
        id: list
        x: 12; y: root.listing ? 54 : 12; width: parent.width - 24; height: parent.height - y - 12
        clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: root.kept }
        add: Transition { enabled: root.dep > root.openDep * 0.9; Slide { property: "x"; from: 80; to: 0 } NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Motion.quick } }
        remove: Transition { Slide { property: "x"; to: 120; duration: Motion.leave } NumberAnimation { property: "opacity"; to: 0; duration: Motion.quick } }
        displaced: Transition { Slide { property: "y" } }
        delegate: Press {
            id: note
            required property var modelData
            width: list.width; height: Math.max(72, words.height + 24); radius: 14
            readonly property string pic: modelData?.image || (modelData?.appIcon ? Quickshell.iconPath(modelData.appIcon, true) : "")
            onClicked: { if (!modelData) return; const a = modelData.actions.find(x => x.identifier === "default"); if (a) a.invoke(); else modelData.dismiss() }
            Rectangle {
                x: 8; y: 12; width: 48; height: 48; radius: 14; color: Theme.raised; clip: true
                Icon { visible: note.pic === ""; anchors.centerIn: parent; name: "bell"; color: Theme.accent }
                Image { anchors.fill: parent; anchors.margins: 6; source: note.pic; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectFit; asynchronous: true }
            }
            Column {
                id: words
                x: 68; y: 12; width: parent.width - 102
                Label { width: parent.width; text: note.modelData?.summary ?? ""; font.weight: Font.DemiBold }
                Label { width: parent.width; visible: text !== ""; text: (note.modelData?.body ?? "").replace(/<[^>]*>/g, ""); wrapMode: Text.Wrap; maximumLineCount: 4; color: Theme.muted; font.pixelSize: 14 }
            }
            IconButton { anchors { right: parent.right; rightMargin: 2; top: parent.top; topMargin: 6 } implicitWidth: 28; implicitHeight: 28; icon: "close"; iconSize: 12; tint: Theme.muted; opacity: note.hovered || hovered ? 1 : 0; onClicked: note.modelData?.dismiss() }
        }
    }
}
