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

    // Middle of the item a panel belongs to, so the panel can drop out right under it.
    function spot(name) {
        const p = { wifi: wifi, bluetooth: blue, brightness: sun, volume: sound, mic: mic }[name]
        if (!p) return width - 200
        return right.x + p.parent.parent.x + p.parent.x + p.x + p.width / 2
    }

    // These two have their own item in the bar, so their tray icons are not repeated.
    readonly property var tray: SystemTray.items.values.filter(i => i.id !== "nm-applet" && i.id !== "blueman")
    readonly property var netTray: SystemTray.items.values.find(i => i.id === "nm-applet") ?? null

    Item {
        width: parent.width; height: Theme.barHeight; anchors.bottom: parent.bottom
        Row {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8
            Island {
                Pill { image: "file:///usr/share/icons/cachyos.svg"; on: Ui.open === "system"; onClicked: Ui.toggle("system") }
                Pill { visible: Weather.ready; icon: Weather.icon; text: Weather.temperature; onClicked: Ui.toggle("dashboard") }
                Pill { icon: "bell"; text: Notifs.history.length || ""; off: Settings.quiet; on: Ui.open === "notifications"; onClicked: Ui.toggle("notifications"); onSecondary: Settings.quiet = !Settings.quiet }
            }
            Label { anchors.verticalCenter: parent.verticalCenter; leftPadding: 6; width: Math.min(implicitWidth, root.width * 0.2); color: Theme.muted; font.pixelSize: 13; readonly property var front: Hyprland.activeToplevel; text: front?.activated && front.workspace?.id === Hyprland.focusedWorkspace?.id ? front.title : "" }
        }
        Island {
            anchors.centerIn: parent
            Press {
                id: clock
                width: when.width + 26; height: 26; radius: 13
                on: Ui.open === "dashboard"; onClicked: Ui.toggle("dashboard")
                Row {
                    id: when
                    anchors.centerIn: parent; spacing: 9
                    Label { id: hour; text: Qt.formatDateTime(Time.now, "HH:mm"); font.pixelSize: 15; font.weight: Font.Bold; font.features: { "tnum": 1 } color: clock.content }
                    Label { anchors.baseline: hour.baseline; text: Qt.formatDateTime(Time.now, "ddd d MMM"); font.pixelSize: 13; font.weight: Font.Medium; color: clock.on ? clock.content : Theme.muted }
                }
            }
        }
        Row {
            id: right
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8
            Repeater {
                model: ScriptModel { values: root.tray }
                Press {
                    id: item
                    required property var modelData
                    width: 28; height: 26; radius: 13
                    Image {
                        anchors.centerIn: parent; width: 16; height: 16; source: item.modelData.icon; sourceSize: Qt.size(32, 32)
                        layer.enabled: true; layer.effect: MultiEffect { saturation: -1 }   // same grey look for every app
                    }
                    onClicked: item.modelData.onlyMenu ? menu.open() : item.modelData.activate()
                    QsMenuAnchor { id: menu; menu: item.modelData.menu; anchor.item: item; anchor.edges: Edges.Bottom; anchor.gravity: Edges.Bottom }
                    TapHandler { acceptedButtons: Qt.RightButton; onTapped: if (item.modelData.hasMenu) menu.open() }
                }
            }
            Island {
                Pill { id: blue; icon: "bluetooth"; text: Links.blueText; maxText: 110; shy: !Links.blueDevice; off: !Links.blueOn; on: Ui.open === "bluetooth"; onClicked: Ui.toggle("bluetooth"); onSecondary: Quickshell.execDetached(["blueman-manager"]) }
                Pill {
                    id: wifi
                    icon: "wifi"; text: Links.netText; maxText: 110; off: !Links.wifi && !Links.cable; on: Ui.open === "wifi"; onClicked: Ui.toggle("wifi")
                    onSecondary: root.netTray ? netMenu.open() : Quickshell.execDetached(["nm-connection-editor"])
                    QsMenuAnchor { id: netMenu; menu: root.netTray?.menu ?? null; anchor.item: wifi; anchor.edges: Edges.Bottom; anchor.gravity: Edges.Bottom }
                }
            }
            Island {
                Pill { id: sun; visible: Brightness.available; shy: true; icon: "sun"; text: Math.round(Brightness.value * 100) + "%"; on: Ui.open === "brightness"; onClicked: Ui.toggle("brightness"); onScrolled: s => Brightness.nudge(s * 0.05) }
                Pill { id: mic; shy: true; icon: "mic"; text: Math.round(Audio.mic * 100) + "%"; off: Audio.micMuted; on: Ui.open === "mic"; onClicked: Ui.toggle("mic"); onSecondary: Audio.toggleMic(); onScrolled: s => Audio.nudgeMic(s * 0.05) }
                Pill { id: sound; icon: Audio.muted ? "mute" : "volume"; text: Math.round(Audio.volume * 100) + "%"; off: Audio.muted; on: Ui.open === "volume"; onClicked: Ui.toggle("volume"); onSecondary: Audio.toggleMute(); onScrolled: s => Audio.nudge(s * 0.05) }
            }
            Island {
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                Pill {
                    readonly property real level: UPower.displayDevice?.percentage ?? 0
                    icon: UPower.onBattery ? "battery" : "bolt"; text: Math.round(level * 100) + "%"
                    tone: UPower.onBattery && level < 0.15 ? Theme.danger : Theme.accent
                    onClicked: Ui.toggle("system")
                }
            }
        }
    }
}
