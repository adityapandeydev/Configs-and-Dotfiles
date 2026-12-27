import QtQuick

// The login after boot, for SDDM. Everything visible is in Face.qml, shared with the lock.
Rectangle {
    id: root
    width: 1920; height: 1080
    color: config.shell || "#141517"
    property int session: Math.max(0, sessionModel.lastIndex)
    readonly property string user: userModel.lastUser || (first.count ? first.itemAt(0).name : "")
    Repeater { id: first; model: userModel; Item { required property string name } }
    Repeater { id: sessions; model: sessionModel; Item { required property string name } }
    Face {
        id: face
        anchors.fill: parent; shown: true
        look: ({ shell: config.shell || "#141517", raised: config.raised || "#24262a", ink: config.ink || "#f2f3f5", muted: config.muted || "#a1a5ad", accent: config.accent || "#e6ad5c", accentInk: config.accentInk || "#141517", dim: config.dim || "0.5", git: config.git || "" })
        picture: Qt.resolvedUrl("background.jpg")
        user: root.user; caps: keyboard.capsLock
        session: sessions.count > root.session ? sessions.itemAt(root.session).name : ""
        choice: sessions.count > 1
        onNextSession: root.session = (root.session + 1) % sessions.count
        onEdited: text => { typed = text; if (text !== "") wrong = false }
        onSubmit: { busy = true; wrong = false; sddm.login(root.user, typed, root.session) }
        onLeave: way => way === "sleep" ? sddm.suspend() : way === "restart" ? sddm.reboot() : sddm.powerOff()
    }
    Connections {
        target: sddm
        function onLoginFailed() { face.busy = false; face.typed = ""; face.wrong = true }
        function onLoginSucceeded() { face.shown = false }
    }
}
