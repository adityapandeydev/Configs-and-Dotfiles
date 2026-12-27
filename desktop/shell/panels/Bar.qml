import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.common
import qs.widgets
import qs.services

// Top bar. "height" shrinks to 0 when it is hidden and the content slides with it.
Item {
    id: root
    property alias hovered: hover.hovered
    clip: true
    HoverHandler { id: hover }

    // These two have their own item in the bar, so their tray icons are not repeated.
    readonly property var tray: SystemTray.items.values.filter(i => i.id !== "nm-applet" && i.id !== "blueman")
    readonly property var netTray: SystemTray.items.values.find(i => i.id === "nm-applet") ?? null

    Item {
        width: parent.width; height: Theme.barHeight; anchors.bottom: parent.bottom
        Row {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8
            Press {
                width: 34; height: 26; radius: 9; rest: Ui.open === "system" ? Qt.alpha(Theme.accent, 0.4) : Theme.raised; onClicked: Ui.toggle("system")
                Image { anchors.centerIn: parent; width: 18; height: 18; source: "file:///usr/share/icons/cachyos.svg"; sourceSize: Qt.size(48, 48) }
            }
            Pill { visible: Weather.ready; icon: Weather.icon; text: Weather.temperature; onClicked: Ui.toggle("dashboard") }
            Pill { icon: "bell"; text: Notifs.history.length || ""; off: Settings.quiet; on: Ui.open === "notifications"; onClicked: Ui.toggle("notifications"); onSecondary: Settings.quiet = !Settings.quiet }
            Label { anchors.verticalCenter: parent.verticalCenter; leftPadding: 6; width: Math.min(implicitWidth, root.width * 0.2); color: Theme.muted; font.pixelSize: 13; text: Hyprland.activeToplevel?.activated ? Hyprland.activeToplevel.title : "" }
        }
        Pill {
            anchors.centerIn: parent; icon: "calendar"; maxText: 220
            text: Qt.formatDateTime(Time.now, "ddd d MMM   HH:mm"); on: Ui.open === "dashboard"; onClicked: Ui.toggle("dashboard")
        }
        Row {
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8
            Repeater {
                model: ScriptModel { values: root.tray }
                Press {
                    id: item
                    required property var modelData
                    width: 28; height: 26; radius: 9
                    Image {
                        anchors.centerIn: parent; width: 16; height: 16; source: item.modelData.icon; sourceSize: Qt.size(32, 32)
                        layer.enabled: true; layer.effect: MultiEffect { saturation: -1 }   // same grey look for every app
                    }
                    onClicked: item.modelData.onlyMenu ? menu.open() : item.modelData.activate()
                    QsMenuAnchor { id: menu; menu: item.modelData.menu; anchor.item: item; anchor.edges: Edges.Bottom; anchor.gravity: Edges.Bottom }
                    TapHandler { acceptedButtons: Qt.RightButton; onTapped: if (item.modelData.hasMenu) menu.open() }
                }
            }
            Row {
                spacing: 4
                Pill { icon: "bluetooth"; text: Links.blueText; maxText: 110; off: !Links.blueOn; onClicked: Ui.toggle("controls"); onSecondary: Quickshell.execDetached(["blueman-manager"]) }
                Pill {
                    id: net
                    icon: "wifi"; text: Links.netText; maxText: 110; off: !Links.wifi && !Links.cable; onClicked: Ui.toggle("controls")
                    onSecondary: root.netTray ? netMenu.open() : Quickshell.execDetached(["nm-connection-editor"])
                    QsMenuAnchor { id: netMenu; menu: root.netTray?.menu ?? null; anchor.item: net; anchor.edges: Edges.Bottom; anchor.gravity: Edges.Bottom }
                }
            }
            Row {
                spacing: 4
                Pill { visible: Brightness.available; icon: "sun"; text: Math.round(Brightness.value * 100) + "%"; onClicked: Ui.toggle("controls"); onScrolled: s => Brightness.nudge(s * 0.05) }
                Pill { icon: Audio.muted ? "mute" : "volume"; text: Math.round(Audio.volume * 100) + "%"; off: Audio.muted; onClicked: Ui.toggle("controls"); onSecondary: Audio.toggleMute(); onScrolled: s => Audio.nudge(s * 0.05) }
                Pill { icon: "mic"; text: Math.round(Audio.mic * 100) + "%"; off: Audio.micMuted; onClicked: Ui.toggle("controls"); onSecondary: Audio.toggleMic(); onScrolled: s => Audio.nudgeMic(s * 0.05) }
            }
            Pill {
                readonly property real level: UPower.displayDevice?.percentage ?? 0
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                icon: UPower.onBattery ? "battery" : "bolt"; text: Math.round(level * 100) + "%"
                tone: UPower.onBattery && level < 0.15 ? Theme.danger : Theme.accent
                onClicked: Ui.toggle("system")
            }
        }
    }
}
