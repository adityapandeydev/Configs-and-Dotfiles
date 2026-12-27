import QtQuick
import qs.common
import qs.widgets
import qs.services

// Opens from the clock: the month, the time under the sun's arc with the hours below it, and the week's weather.
Panel {
    id: root
    edge: "t"; openLen: 1000; openDep: 404; restLen: 220
    property int offset: 0                    // months away from this one
    property int day: 0                       // which day of the forecast
    onOpenChanged: if (open) { offset = 0; day = 0; hours.centre() }
    readonly property date month: new Date(Time.now.getFullYear(), Time.now.getMonth() + offset, 1)
    readonly property var today: Weather.days[0] ?? null
    readonly property var chosen: Weather.days[day] ?? null
    function minutes(iso) { return iso ? +iso.slice(11, 13) * 60 + +iso.slice(14, 16) : 0 }
    MouseArea { anchors.fill: parent }

    // Things arrive one after the other.
    property real arrive: open ? 1 : 0
    Behavior on arrive { NumberAnimation { duration: root.open ? 620 / Motion.speed : Motion.leave } }
    function stage(from) { const t = Math.max(0, Math.min(1, (arrive - from) / 0.6)); return 1 - Math.pow(1 - t, 3) }

    component Round: IconButton { implicitWidth: 30; implicitHeight: 30; iconSize: 14; rest: Theme.raised }

    // Month
    Rectangle {
        id: cal
        readonly property real t: root.stage(0.15)
        x: 28 - 40 * (1 - t); opacity: t; anchors.verticalCenter: parent.verticalCenter
        width: 280; height: 340; radius: 20; color: Qt.alpha(Theme.raised, 0.55)
        WheelHandler { property real sum: 0; onWheel: e => { sum += e.angleDelta.y; if (Math.abs(sum) >= 120) { root.offset += sum > 0 ? -1 : 1; sum = 0 } } }
        Round { x: 14; y: 14; icon: "left"; onClicked: root.offset-- }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 20; font.weight: Font.Black; font.letterSpacing: 0.6; text: Qt.formatDate(root.month, root.month.getFullYear() === Time.now.getFullYear() ? "MMMM" : "MMMM yyyy").toUpperCase(); TapHandler { onTapped: root.offset = 0 } }
        Round { x: parent.width - 44; y: 14; icon: "right"; onClicked: root.offset++ }
        Grid {
            anchors.horizontalCenter: parent.horizontalCenter; y: 56; columns: 7
            Repeater {
                model: 49
                Item {
                    id: cell
                    required property int index
                    readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), index - 7 - (root.month.getDay() + 6) % 7 + 1)
                    readonly property bool head: index < 7
                    readonly property bool mine: !head && date.getMonth() === root.month.getMonth()
                    readonly property bool now: mine && root.offset === 0 && date.getDate() === Time.now.getDate()
                    width: 36; height: head ? 30 : 39
                    Rectangle { anchors.centerIn: parent; width: 34; height: 34; radius: 11; color: cell.now ? Theme.accent : over.hovered && cell.mine ? Theme.raised : "transparent"; Behavior on color { ColorAnimation { duration: Motion.quick } } }
                    HoverHandler { id: over }
                    Label {
                        anchors.centerIn: parent; font.pixelSize: cell.head ? 12 : 14; font.weight: cell.now || cell.head ? Font.Black : Font.DemiBold
                        text: cell.head ? ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"][cell.index] : cell.date.getDate()
                        color: cell.now ? Theme.accentInk : cell.head ? Theme.accent : cell.mine ? Theme.ink : Theme.muted; opacity: cell.head || cell.mine ? 1 : 0.35
                    }
                }
            }
        }
    }

    // Time
    Item {
        id: hub
        readonly property real t: root.stage(0)
        anchors.horizontalCenter: parent.horizontalCenter; y: 20 + 25 * (1 - t); width: 380; height: parent.height
        opacity: t; scale: 0.85 + 0.15 * t
        SunArc {
            anchors.horizontalCenter: parent.horizontalCenter; width: 356; height: 206; visible: root.today !== null
            progress: { const a = root.minutes(root.today?.rise), b = root.minutes(root.today?.set); return root.open && b > a ? (Time.now.getHours() * 60 + Time.now.getMinutes() - a) / (b - a) : -1 }
            rise: root.today?.rise.slice(11) ?? ""; set: root.today?.set.slice(11) ?? ""
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 62; text: Qt.formatDateTime(Time.now, "HH:mm"); font.pixelSize: 80; font.weight: Font.Black; font.letterSpacing: -2; font.features: { "tnum": 1 } }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 156; text: Qt.formatDateTime(Time.now, "dddd, d MMMM"); font.weight: Font.Bold; color: Theme.accent }

        // Hours of the chosen day, bent like the bottom of the same circle.
        Item {
            id: hours
            readonly property var list: root.chosen?.hours ?? []
            readonly property int live: root.day === 0 ? Time.now.getHours() : 12
            property real at: live
            Behavior on at { Slide { easing.bezierCurve: Motion.plain } }
            function centre() { at = Math.max(3, Math.min(20, live)) }
            function shift(n) { at = Math.max(3, Math.min(20, Math.round(at) + n)) }
            onLiveChanged: centre()
            Component.onCompleted: centre()
            y: 232; width: parent.width; height: 110
            WheelHandler { property real sum: 0; onWheel: e => { sum -= e.angleDelta.y + e.angleDelta.x; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; hours.shift(s); sum -= s * 120 } } }
            Repeater {
                model: hours.list.length
                Rectangle {
                    id: pill
                    required property int index
                    readonly property var info: hours.list[index] ?? null
                    readonly property real off: (index - hours.at) / 3
                    readonly property bool here: root.day === 0 && index === hours.live
                    width: 48; height: 80; radius: 16
                    x: hours.width / 2 + off * 3 * 53 - width / 2; y: 24 - 16 * off * off
                    rotation: -off * 9; scale: here ? 1.1 : 1; z: here ? 1 : 0
                    opacity: Math.max(0, Math.min(1, (1.3 - Math.abs(off)) * 4)); visible: opacity > 0
                    color: here ? Theme.accent : Theme.raised; antialiasing: true
                    readonly property color ink: here ? Theme.accentInk : Theme.ink
                    Column {
                        anchors.centerIn: parent; spacing: 6
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: String(pill.index).padStart(2, "0") + ":00"; font.pixelSize: 11; font.weight: Font.Bold; color: pill.ink; opacity: 0.75 }
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; name: Weather.iconFor(pill.info?.code ?? 0, pill.info?.light ?? 1); size: 19; color: pill.here ? pill.ink : Theme.accent }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: (pill.info?.temp ?? "") + "°"; font.pixelSize: 13; font.weight: Font.Black; color: pill.ink }
                    }
                }
            }
        }
    }

    // Weather
    Item {
        id: sky
        readonly property real t: root.stage(0.15)
        x: root.openLen - 28 - width + 40 * (1 - t); opacity: t; anchors.verticalCenter: parent.verticalCenter
        width: 270; height: 340; visible: Weather.ready
        Round { x: 0; y: 6; icon: "left"; enabled: root.day > 0; opacity: enabled ? 1 : 0.35; onClicked: root.day-- }
        Label { anchors.horizontalCenter: parent.horizontalCenter; y: 12; font.weight: Font.Black; font.letterSpacing: 0.6; text: root.day === 0 ? "TODAY" : root.chosen ? Qt.formatDate(new Date(root.chosen.date + "T12:00"), "dddd").toUpperCase() : "" }
        Round { x: parent.width - 30; y: 6; icon: "right"; enabled: root.day < Weather.days.length - 1; opacity: enabled ? 1 : 0.35; onClicked: root.day++ }
        property real warm: root.day === 0 ? Weather.now?.temperature_2m ?? 0 : root.chosen?.high ?? 0
        Behavior on warm { NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
        Icon { x: 2; y: 64; size: 58; stroke: 1.5; color: Theme.accent; name: root.day === 0 ? Weather.icon : Weather.iconFor(root.chosen?.code ?? 0, 1) }
        Label { anchors.right: parent.right; y: 48; text: sky.warm.toFixed(root.day === 0 ? 1 : 0) + "°"; font.pixelSize: 58; font.weight: Font.Black; font.letterSpacing: -1; font.features: { "tnum": 1 } }
        Label { anchors.right: parent.right; y: 120; text: Weather.spot?.name ?? ""; font.weight: Font.Bold; font.pixelSize: 14 }
        Label { anchors.right: parent.right; y: 140; text: root.day === 0 ? Weather.words : Weather.wordsFor(root.chosen?.code ?? 0); font.weight: Font.Bold; font.pixelSize: 13; color: Theme.accent }

        Item {
            id: week
            y: 170; width: parent.width; height: 78
            readonly property real step: width / Math.max(1, Weather.days.length)
            readonly property real low: Math.min(...Weather.days.map(d => d.low))
            readonly property real span: Math.max(1, Math.max(...Weather.days.map(d => d.high)) - low)
            Rectangle { x: week.step * root.day; width: week.step; height: parent.height; radius: 11; color: Qt.alpha(Theme.accent, 0.22); Behavior on x { Slide {} } }
            Repeater {
                model: Weather.days
                Item {
                    id: one
                    required property var modelData
                    required property int index
                    x: week.step * index; width: week.step; height: week.height
                    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 7; text: Qt.formatDate(new Date(one.modelData.date + "T12:00"), "ddd").slice(0, 2); font.pixelSize: 11; font.weight: Font.Bold; color: one.index === root.day ? Theme.ink : Theme.muted }
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 25; size: 17; name: Weather.iconFor(one.modelData.code, 1); color: Theme.accent }
                    Rectangle {
                        x: 5; y: 49; width: parent.width - 10; height: 4; radius: 2; color: Theme.raised
                        Rectangle { height: 4; radius: 2; color: Theme.accent; width: Math.max(4, (one.modelData.high - one.modelData.low) / week.span * parent.width); x: Math.min(parent.width - width, (one.modelData.low - week.low) / week.span * parent.width) }
                    }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 57; text: one.modelData.high + "°"; font.pixelSize: 11; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.day = one.index }
                }
            }
        }
        Grid {
            y: 258; columns: 2; spacing: 8
            Repeater {
                model: [
                    { icon: "wind", text: Math.round(root.chosen?.wind ?? 0) + " km/h", name: "Wind" },
                    { icon: "rain", text: (root.chosen?.rain ?? 0) + "%", name: "Rain" },
                    { icon: "drop", text: root.day === 0 ? Math.round(Weather.now?.relative_humidity_2m ?? 0) + "%" : "UV " + Math.round(root.chosen?.uv ?? 0), name: root.day === 0 ? "Humidity" : "Sun" },
                    { icon: "thermo", text: (root.day === 0 ? Math.round(Weather.now?.apparent_temperature ?? 0) : root.chosen?.low ?? 0) + "°", name: root.day === 0 ? "Feels like" : "Lowest" }
                ]
                Rectangle {
                    required property var modelData
                    width: 131; height: 37; radius: 12; color: Qt.alpha(Theme.raised, 0.55)
                    Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: parent.modelData.icon; size: 16; color: Theme.accent }
                    Label { x: 33; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.text; font.pixelSize: 12; font.weight: Font.Black }
                    Label { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } text: parent.modelData.name; font.pixelSize: 10; color: Theme.muted }
                }
            }
        }
    }
}
