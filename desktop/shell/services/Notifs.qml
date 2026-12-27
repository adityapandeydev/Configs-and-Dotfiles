pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.common

Singleton {
    id: root
    readonly property var history: server.trackedNotifications.values
    property var popups: []

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true
            n.closed.connect(() => root.hide(n))
            if (Settings.quiet && n.urgency !== NotificationUrgency.Critical) return
            root.popups = [n, ...root.popups].slice(0, 3)
            if (n.urgency !== NotificationUrgency.Critical) clock.createObject(root, { note: n })
        }
    }
    function hide(n) { popups = popups.filter(x => x !== n) }
    function clear() { for (const n of [...history]) n.dismiss() }
    Component {
        id: clock
        Timer {
            property var note
            running: true
            interval: note && note.expireTimeout > 0 ? Math.max(2000, note.expireTimeout) : 5000
            onTriggered: { root.hide(note); destroy() }
        }
    }
}
