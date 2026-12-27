import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

// The password screen. The lock (shell.qml here) and the login after boot (../login/Main.qml)
// both show this one file, so they always look the same. Only plain QtQuick is used, because
// the login screen has nothing else. Sizes are for a screen 864 high and grow with it.
Item {
    id: root
    property var look: ({})                 // colours, written by the desktop shell
    property url picture
    property string user
    property string session
    property bool choice: false             // more than one session to choose from
    property bool busy: false
    property bool wrong: false
    property bool caps: false
    property string note                    // a message from the system, such as too many attempts
    property string typed
    property bool shown: false              // slides down when true, up when false
    property bool still: false              // no animation, the screen is simply there
    property bool active: true
    signal edited(string text)
    signal submit()
    signal leave(string way)                // sleep, restart, off
    signal nextSession()
    signal arrived()
    signal gone()

    readonly property real u: height / 864
    readonly property color shell: look.shell ?? "#141517"
    readonly property color raised: look.raised ?? "#24262a"
    readonly property color ink: look.ink ?? "#f2f3f5"
    readonly property color muted: look.muted ?? "#a1a5ad"
    readonly property color accent: look.accent ?? "#e6ad5c"
    readonly property color accentInk: look.accentInk ?? "#141517"
    readonly property color danger: "#e5484d"
    readonly property real dim: Number(look.dim ?? 0.5)
    readonly property bool writing: typed !== "" || busy
    readonly property string font: "Adwaita Sans"
    clip: true

    function shake() { shaking.restart() }
    onWrongChanged: if (wrong) shake()
    onTypedChanged: if (input.text !== typed) input.text = typed
    onActiveChanged: if (active) input.forceActiveFocus()
    property bool sized: false              // the window has its size, so there is a place to slide from
    Component.onCompleted: { begin(); input.forceActiveFocus() }
    onHeightChanged: { if (!sized) begin(); else if (!slide.running && !shown) sheet.y = -height }
    onShownChanged: if (sized) move()
    function begin() { if (height > 0 && !sized) { sized = true; sheet.y = -height; move() } }
    function move() {
        slide.stop()
        if (still) { sheet.y = shown ? 0 : -height; shown ? arrived() : gone(); return }
        slide.to = shown ? 0 : -height; slide.start()
    }
    NumberAnimation {
        id: slide
        target: sheet; property: "y"; duration: root.shown ? 700 : 520
        easing.type: Easing.BezierSpline; easing.bezierCurve: root.shown ? [0.2, 0.9, 0.2, 1, 1, 1] : [0.5, 0, 0.6, 1, 1, 1]
        onFinished: root.shown ? root.arrived() : root.gone()
    }
    Timer { id: clock; property date now: new Date(); interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: now = new Date() }

    component Say: Text { font.family: root.font; color: "#ffffff"; textFormat: Text.PlainText; renderType: Text.QtRendering }
    component Glyph: Shape {
        id: glyph
        property string path
        property color tone
        property real size: 18 * root.u
        width: size; height: size; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: glyph.tone; strokeWidth: 2.1; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            scale: Qt.size(glyph.size / 24, glyph.size / 24)
            PathSvg { path: glyph.path }
        }
    }
    readonly property var paths: ({ lock: "M5 11h14v9H5zM8 11V7a4 4 0 0 1 8 0v4", moon: "M20 14A8 8 0 1 1 10 4a7 7 0 0 0 10 10z", restart: "M20 12a8 8 0 1 1-3-6.200M20 3v5h-5", power: "M12 3v8M6 6a8.500 8.500 0 1 0 12 0", close: "M5 5l14 14M19 5L5 19" })

    Item {
        id: sheet
        width: parent.width; height: parent.height; y: -10000
        Rectangle { anchors.fill: parent; color: root.shell }
        Image { id: paper; anchors.fill: parent; source: root.picture; fillMode: Image.PreserveAspectCrop; asynchronous: false; cache: true }
        // Frosted while a password is being typed, clear otherwise.
        MultiEffect {
            anchors.fill: parent; source: paper; visible: opacity > 0 && paper.status === Image.Ready
            blurEnabled: true; blur: 1; blurMax: 48; autoPaddingEnabled: false
            opacity: root.writing ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 260 } }
        }
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: root.dim }
        MouseArea { anchors.fill: parent; onPressed: input.forceActiveFocus() }

        Column {
            anchors.centerIn: parent; anchors.verticalCenterOffset: -26 * root.u
            Say {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(clock.now, "HH:mm"); font.pixelSize: 170 * root.u; font.weight: Font.DemiBold; font.letterSpacing: -5 * root.u
            }
            Say { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(clock.now, "dddd, d MMMM"); font.pixelSize: 22 * root.u; font.weight: Font.DemiBold }
            Item { width: 1; height: 36 * root.u }
            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                width: 330 * root.u; height: 54 * root.u; radius: height / 2
                color: root.shell; border.width: Math.max(1, root.u); border.color: "#2effffff"
                transform: Translate { id: nudge }
                SequentialAnimation {
                    id: shaking
                    loops: 1
                    NumberAnimation { target: nudge; property: "x"; to: -12 * root.u; duration: 50 }
                    NumberAnimation { target: nudge; property: "x"; to: 11 * root.u; duration: 80 }
                    NumberAnimation { target: nudge; property: "x"; to: -8 * root.u; duration: 75 }
                    NumberAnimation { target: nudge; property: "x"; to: 5 * root.u; duration: 70 }
                    NumberAnimation { target: nudge; property: "x"; to: 0; duration: 80 }
                }
                Rectangle {
                    id: cap
                    x: 4 * root.u; y: x; height: parent.height - 2 * y; width: height + 8 * root.u; radius: height / 2
                    color: root.wrong ? root.danger : root.accent
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Glyph { anchors.centerIn: parent; path: root.wrong ? root.paths.close : root.paths.lock; tone: root.wrong ? "#ffffff" : root.accentInk; size: 19 * root.u }
                    SequentialAnimation on opacity { running: root.busy; loops: Animation.Infinite; alwaysRunToEnd: true; NumberAnimation { to: 0.45; duration: 380 } NumberAnimation { to: 1; duration: 380 } }
                }
                TextInput {
                    id: input
                    anchors.fill: parent; opacity: 0; echoMode: TextInput.Password; maximumLength: 256
                    readOnly: root.busy; focus: true; activeFocusOnPress: true; inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    onTextEdited: root.edited(text)
                    onAccepted: if (text !== "" && !root.busy) root.submit()
                    Keys.onEscapePressed: if (!root.busy) root.edited("")
                }
                Item {
                    anchors { left: cap.right; right: parent.right; top: parent.top; bottom: parent.bottom; leftMargin: 14 * root.u; rightMargin: 20 * root.u }
                    clip: true
                    Text { anchors.verticalCenter: parent.verticalCenter; visible: root.typed === ""; text: "Password"; color: root.muted; font.family: root.font; font.pixelSize: 17 * root.u; font.weight: Font.Medium }
                    Row {
                        id: dots
                        anchors.verticalCenter: parent.verticalCenter; spacing: 8 * root.u
                        x: Math.min(0, parent.width - width)
                        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Repeater {
                            model: root.typed.length
                            Rectangle { width: 9 * root.u; height: width; radius: width / 2; color: root.ink; NumberAnimation on scale { from: 0; to: 1; duration: 160; easing.type: Easing.OutBack } }
                        }
                    }
                }
            }
            Item {
                anchors.horizontalCenter: parent.horizontalCenter; width: 1; height: 44 * root.u
                Rectangle {
                    readonly property string says: root.note !== "" ? root.note : root.wrong ? "Wrong password" : root.caps ? "Caps Lock is on" : ""
                    onSaysChanged: if (says) message.text = says
                    anchors.horizontalCenter: parent.horizontalCenter; y: 12 * root.u
                    width: message.width + 32 * root.u; height: 34 * root.u; radius: height / 2; color: root.shell
                    opacity: says ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 160 } }
                    Text { id: message; anchors.centerIn: parent; textFormat: Text.PlainText; color: root.ink; font.family: root.font; font.pixelSize: 14 * root.u; font.weight: Font.DemiBold }
                }
            }
        }

        // The clock with a waved edge, bottom left
        Item {
            id: dial
            readonly property real hour: (clock.now.getHours() % 12) * 30 + clock.now.getMinutes() * 0.5
            width: 180; height: 180; scale: root.u; transformOrigin: Item.BottomLeft
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 40 * root.u; bottomMargin: 34 * root.u }
            component Hand: Item {
                id: hand
                property real thick
                property real reach
                property color tone
                x: 90; y: 90
                Rectangle { x: -hand.thick / 2; y: -hand.reach; width: hand.thick; height: hand.reach + hand.thick / 2; radius: hand.thick / 2; color: hand.tone; antialiasing: true }
                Behavior on rotation { RotationAnimation { direction: RotationAnimation.Shortest; duration: 350; easing.type: Easing.OutCubic } }
            }
            Shape {
                anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#2effffff"; strokeWidth: 1; fillColor: root.shell
                    PathSvg {
                        path: {
                            const out = []
                            for (let i = 0; i < 360; i += 2) { const a = i * Math.PI / 180, r = 86.5 + 2.6 * Math.cos(12 * a); out.push((90 + r * Math.sin(a)).toFixed(2) + " " + (90 - r * Math.cos(a)).toFixed(2)) }
                            return "M" + out.join("L") + "Z"
                        }
                    }
                }
            }
            Hand { rotation: clock.now.getMinutes() * 6; thick: 11; reach: 64; tone: root.muted }
            Hand { rotation: dial.hour; thick: 17; reach: 42; tone: root.accent }
            Rectangle { x: 87; y: 87; width: 6; height: 6; radius: 3; color: root.shell }
            Hand { rotation: clock.now.getSeconds() * 6; Rectangle { x: -5; y: -81; width: 10; height: 10; radius: 5; color: root.ink } }
        }

        // GitHub activity, bottom right. "name|total|week,week,..." with one digit from 0 to 9 a day.
        Rectangle {
            id: git
            readonly property var parts: String(root.look.git ?? "").split("|")
            readonly property var weeks: parts.length === 3 ? parts[2].split(",") : []
            visible: weeks.length > 0
            width: cells.width + 40; height: 156; radius: 24; scale: root.u; transformOrigin: Item.BottomRight
            color: root.shell; border.width: 1; border.color: "#2effffff"
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 40 * root.u; bottomMargin: 34 * root.u }
            Text { x: 20; y: 14; text: git.parts[0]; textFormat: Text.PlainText; color: root.ink; font.family: root.font; font.pixelSize: 14; font.weight: Font.Bold }
            Text { anchors { right: parent.right; rightMargin: 20 } y: 14; text: (git.parts[1] ?? "") + " this year"; textFormat: Text.PlainText; color: root.accent; font.family: root.font; font.pixelSize: 14; font.weight: Font.Bold }
            Row {
                id: cells
                x: 20; y: 43; spacing: 3
                Repeater {
                    model: git.weeks
                    Column {
                        id: week
                        required property string modelData
                        spacing: 3
                        Repeater {
                            model: week.modelData.length
                            Rectangle { required property int index; readonly property int n: Number(week.modelData[index]); width: 11; height: 11; radius: 3; color: n ? Qt.alpha(root.accent, 0.25 + n / 12) : root.raised }
                        }
                    }
                }
            }
        }

        // Session and power, one group like in the top bar. Restart and shut down need a short hold.
        Rectangle {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 34 * root.u }
            width: group.width + 8 * root.u; height: 44 * root.u; radius: height / 2; color: root.shell; border.width: Math.max(1, root.u); border.color: "#2effffff"
            Row {
                id: group
                x: 4 * root.u; y: 4 * root.u; spacing: 2 * root.u
                Item { width: who.width + 22 * root.u; height: 36 * root.u; Text { id: who; x: 16 * root.u; anchors.verticalCenter: parent.verticalCenter; text: root.user; textFormat: Text.PlainText; color: root.ink; font.family: root.font; font.pixelSize: 14 * root.u; font.weight: Font.DemiBold } }
                Rectangle {
                    width: name.width + 24 * root.u; height: 36 * root.u; radius: height / 2; color: root.choice && over.containsMouse ? root.raised : "transparent"
                    Text { id: name; anchors.centerIn: parent; text: root.session; color: root.muted; font.family: root.font; font.pixelSize: 14 * root.u; font.weight: Font.DemiBold }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; enabled: root.choice; cursorShape: Qt.PointingHandCursor; onClicked: { root.nextSession(); input.forceActiveFocus() } }
                }
                Repeater {
                    model: [{ way: "sleep", path: root.paths.moon, hold: false, label: "Sleep" }, { way: "restart", path: root.paths.restart, hold: true, label: "Hold to restart" }, { way: "off", path: root.paths.power, hold: true, label: "Hold to shut down" }]
                    Rectangle {
                        id: button
                        required property var modelData
                        property real charge: 0
                        width: 44 * root.u; height: 36 * root.u; radius: height / 2; color: press.containsMouse ? root.raised : "transparent"
                        Rectangle { anchors { left: parent.left; bottom: parent.bottom; top: parent.top } width: Math.max(height, parent.width * button.charge); radius: height / 2; color: root.danger; visible: button.charge > 0.02 }
                        Glyph { anchors.centerIn: parent; path: button.modelData.path; tone: button.charge > 0.4 ? "#ffffff" : root.ink; size: 17 * root.u }
                        Say { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.top; bottomMargin: 14 * root.u } text: button.modelData.label; font.pixelSize: 13 * root.u; opacity: press.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 140 } } }
                        NumberAnimation { id: fill; target: button; property: "charge"; to: 1; duration: 900; onFinished: { button.charge = 0; root.leave(button.modelData.way) } }
                        MouseArea {
                            id: press
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onPressed: if (button.modelData.hold) fill.start()
                            onReleased: { fill.stop(); button.charge = 0; input.forceActiveFocus() }
                            onCanceled: { fill.stop(); button.charge = 0 }
                            onClicked: if (!button.modelData.hold) root.leave(button.modelData.way)
                        }
                    }
                }
            }
        }
    }
}
