//@ pragma AppId desktop.lock
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// The lock. Runs on its own, apart from the desktop shell, started by ../scripts/lock.sh.
// It slides down as a normal window on top, then the real session lock takes over with the same picture.
// Leaves with code 42 only after a correct password; for any other ending lock.sh starts hyprlock.
ShellRoot {
    id: root
    readonly property bool now: Quickshell.env("DESKTOP_LOCK_NOW") === "1"
    readonly property string dir: (Quickshell.env("DESKTOP_STATE") || (Quickshell.env("HOME") + "/.local/state/desktop")) + "/login"
    property bool open: false         // password accepted
    property string typed: ""
    property bool wrong: false
    property bool caps: false
    property string note: ""
    readonly property var look: {
        const map = {}
        for (const m of (conf.text().match(/^\w+="[^"]*"/gm) ?? [])) { const i = m.indexOf("="); map[m.slice(0, i)] = m.slice(i + 2, -1) }
        return map
    }
    // The name of this session, as the login screen shows it
    FileView { id: entry; path: "/usr/share/wayland-sessions/" + (Quickshell.env("DESKTOP_SESSION") || "hyprland").split("/").pop() + ".desktop"; blockLoading: true; printErrors: false }
    readonly property string session: entry.text().match(/^Name=(.+)$/m)?.[1] ?? "Hyprland"
    FileView { id: conf; path: root.dir + "/theme.conf"; blockLoading: true; printErrors: false }

    PamContext {
        id: pam
        config: "hyprlock"            // the same check hyprlock uses
        onPamMessage: { if (responseRequired) respond(root.typed); else if (message !== "") root.note = message }
        onCompleted: result => {
            root.typed = ""
            if (result === PamResult.Success) { root.note = ""; root.open = true; lock.locked = false }
            else root.wrong = true
        }
        onError: { root.typed = ""; root.wrong = true }
    }
    function submit() { if (pam.active || open || !lock.locked) return; wrong = false; note = ""; if (!pam.start()) { wrong = true; typed = "" } }
    function edit(text) { if (pam.active || open) return; typed = text; if (text !== "") { wrong = false; note = "" } readCaps.running = true }
    function leave(way) { Quickshell.execDetached(["systemctl", way === "sleep" ? "suspend" : way === "restart" ? "reboot" : "poweroff"]) }
    Process {
        id: readCaps
        running: true
        command: ["sh", "-c", "hyprctl devices -j | grep -c '\"capsLock\": true'"]
        stdout: StdioCollector { onStreamFinished: root.caps = parseInt(text) > 0 }
    }
    // Never stay open because an animation did not finish.
    Timer { interval: 1500; running: !lock.locked && !root.open; onTriggered: lock.locked = true }
    Timer { interval: 1500; running: root.open; onTriggered: Qt.exit(42) }

    component Sheet: Face {
        look: root.look; picture: "file://" + root.dir + "/background.jpg"
        user: Quickshell.env("USER"); session: root.session
        busy: pam.active; wrong: root.wrong; caps: root.caps; note: root.note; typed: root.typed
        onEdited: text => root.edit(text)
        onSubmit: root.submit()
        onLeave: way => root.leave(way)
    }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData; color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.namespace: "desktop-lock"
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            Sheet { anchors.fill: parent; still: root.now && !root.open; shown: !root.open; active: !lock.locked; onArrived: if (!root.open) lock.locked = true; onGone: if (root.open) Qt.exit(42) }
        }
    }
    WlSessionLock {
        id: lock
        WlSessionLockSurface { color: root.look.shell ?? "#141517"; Sheet { anchors.fill: parent; still: true; shown: true } }
    }
}
