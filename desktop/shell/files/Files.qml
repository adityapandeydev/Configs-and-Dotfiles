import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.common
import qs.widgets

// File browser: parent folder, current folder, preview. It only looks and opens;
// it has no code that moves, renames or deletes anything.
FloatingWindow {
    id: win
    signal done()
    readonly property string home: Quickshell.env("HOME")
    property string path: home
    property string query: ""
    property var back: []
    property var remembered: ({})
    readonly property string parentPath: up(path)
    readonly property var picked: list.currentItem?.file ?? null
    title: "Files"
    color: Theme.dark ? "#1e2024" : "#ffffff"
    implicitWidth: 1100; implicitHeight: 660
    onVisibleChanged: if (!visible) done()

    function up(p) { return p === "/" ? "/" : p.replace(/\/[^\/]+$/, "") || "/" }
    function name(p) { return p === home ? "Home" : p === "/" ? "Computer" : p.split("/").pop() }
    function url(p) { return "file://" + p.split("/").map(encodeURIComponent).join("/") }
    function go(p, from) {
        if (p === path) return
        remembered[path] = picked?.path ?? ""
        back = [...back, path]; slide.from = p.length > path.length ? 60 : -60
        if (from) remembered[p] = from
        query = ""; path = p; slide.restart(); list.forceActiveFocus()
    }
    function goBack() { if (!back.length) return; const p = back[back.length - 1], rest = back.slice(0, -1); go(p); back = rest }
    function openItem(f) { if (!f) return; if (f.dir) go(f.path); else Quickshell.execDetached(["xdg-open", f.path]) }
    function size(n) { const u = ["B", "KB", "MB", "GB", "TB"]; let i = 0; while (n >= 1000 && i < 4) { n /= 1000; i++ } return (i && n < 10 ? n.toFixed(1) : Math.round(n)) + " " + u[i] }
    function kind(ext) {
        const e = ext.toLowerCase()
        if (/^(png|jpe?g|webp|gif|bmp|svg)$/.test(e)) return "image"
        if (/^(mp4|mkv|webm|mov|avi)$/.test(e)) return "video-x-generic"
        if (/^(mp3|flac|ogg|wav|m4a|opus)$/.test(e)) return "audio-x-generic"
        if (e === "pdf") return "application-pdf"
        if (/^(zip|gz|xz|zst|rar|7z|tar|bz2)$/.test(e)) return "package-x-generic"
        return "text-x-generic"
    }

    component Folder: FolderListModel { showDirsFirst: true; showHidden: false; sortCaseSensitive: false; showOnlyReadable: false }
    component FileIcon: Item {
        id: fi
        property bool dir
        property string ext
        property string file
        readonly property string k: dir ? "folder" : win.kind(ext)
        ClippingRectangle {
            anchors.fill: parent; radius: width * 0.18; color: "transparent"; visible: fi.k === "image"
            Image { anchors.fill: parent; source: fi.k === "image" ? win.url(fi.file) : ""; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        Image { anchors.fill: parent; visible: fi.k !== "image"; source: fi.k === "image" ? "" : Quickshell.iconPath(fi.k, true) || Quickshell.iconPath("text-x-generic", true); sourceSize: Qt.size(64, 64); asynchronous: true }
    }
    component Entry: Rectangle {
        id: row
        required property int index
        required property string fileName
        required property string filePath
        required property bool fileIsDir
        required property string fileSuffix
        required property real fileSize
        required property date fileModified
        readonly property var file: ({ name: fileName, path: filePath, dir: fileIsDir, ext: fileSuffix, size: fileSize, date: fileModified })
        property bool chosen: ListView.isCurrentItem
        signal clicked()
        signal opened()
        width: ListView.view.width; height: 36; radius: 10
        color: chosen ? Theme.accent : area.containsMouse ? Theme.raised : "transparent"
        Behavior on color { ColorAnimation { duration: Motion.quick * 0.6 } }
        FileIcon { x: 10; width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter; dir: row.fileIsDir; ext: row.fileSuffix; file: row.filePath }
        Label { x: 42; width: parent.width - 52; anchors.verticalCenter: parent.verticalCenter; text: row.fileName; elide: Text.ElideMiddle; color: row.chosen ? Theme.accentInk : Theme.ink }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: row.clicked(); onDoubleClicked: row.opened() }
    }

    Folder { id: here; folder: win.url(win.path); nameFilters: win.query ? ["*" + win.query.replace(/[\[\]*?]/g, "") + "*"] : []
        onStatusChanged: if (status === FolderListModel.Ready) { const i = here.indexOf(win.url(win.remembered[win.path] ?? "")); list.currentIndex = i >= 0 ? i : 0 } }
    Folder { id: above; folder: win.url(win.parentPath); showFiles: false }

    RowLayout {
        anchors.fill: parent; spacing: 0
        Rectangle {   // places
            Layout.preferredWidth: 180; Layout.fillHeight: true; color: Theme.shell
            Column {
                anchors { fill: parent; margins: 12 } spacing: 2
                Label { text: "Files"; font.weight: Font.DemiBold; font.pixelSize: 18; leftPadding: 10; bottomPadding: 10; topPadding: 6 }
                Repeater {
                    model: [["Home", ""], ["Desktop", "/Desktop"], ["Documents", "/Documents"], ["Downloads", "/Downloads"], ["Pictures", "/Pictures"], ["Wallpapers", "/Pictures/Wallpapers"], ["Videos", "/Videos"], ["Music", "/Music"], ["Projects", "/Aditya"], ["Computer", "/"]]
                    Press {
                        id: place
                        required property var modelData
                        readonly property string target: modelData[1] === "/" ? "/" : win.home + modelData[1]
                        width: parent.width; height: 36; radius: 10; on: win.path === target; onClicked: win.go(target)
                        Label { x: 12; anchors.verticalCenter: parent.verticalCenter; text: place.modelData[0]; color: place.content }
                    }
                }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            RowLayout {
                Layout.fillWidth: true; Layout.margins: 12; spacing: 6
                IconButton { icon: "left"; iconSize: 16; enabled: win.back.length > 0; opacity: enabled ? 1 : 0.35; onClicked: win.goBack() }
                Label { Layout.fillWidth: true; text: win.name(win.path); font.weight: Font.DemiBold; font.pixelSize: 18 }
                Rectangle {
                    Layout.preferredWidth: 240; Layout.preferredHeight: 36; radius: 12; color: Theme.raised
                    Icon { x: 12; name: "search"; size: 16; color: Theme.muted; anchors.verticalCenter: parent.verticalCenter }
                    Label { x: 38; width: parent.width - 48; anchors.verticalCenter: parent.verticalCenter; text: win.query || "Type to filter"; color: win.query ? Theme.ink : Theme.muted }
                }
            }
            RowLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.margins: 12; Layout.topMargin: 0; spacing: 12
                ListView {
                    id: aboveList
                    Layout.preferredWidth: 200; Layout.fillHeight: true; clip: true; visible: win.path !== "/" && win.width > 900; opacity: 0.75
                    model: above; boundsBehavior: Flickable.StopAtBounds
                    delegate: Entry { chosen: filePath === win.path; onClicked: win.go(filePath) }
                }
                Item {
                    Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                    ListView {
                        id: list
                        width: parent.width; height: parent.height
                        NumberAnimation { id: slide; target: list; property: "x"; to: 0; duration: Motion.enter * 0.7; easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.curve }
                        model: here; focus: true; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: 0
                        delegate: Entry { onClicked: { list.currentIndex = index; list.forceActiveFocus() } onOpened: win.openItem(file) }
                        Component.onCompleted: forceActiveFocus()
                        Keys.onPressed: e => {
                            e.accepted = true
                            if (e.key === Qt.Key_Right || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (e.key !== Qt.Key_Right || win.picked?.dir) win.openItem(win.picked) }
                            else if (e.key === Qt.Key_Left) win.go(win.parentPath, win.path)
                            else if (e.key === Qt.Key_Backspace) win.query ? win.query = win.query.slice(0, -1) : win.go(win.parentPath, win.path)
                            else if (e.key === Qt.Key_Escape) win.query ? win.query = "" : win.done()
                            else if (e.key === Qt.Key_H && e.modifiers & Qt.ControlModifier) { here.showHidden = !here.showHidden; above.showHidden = here.showHidden }
                            else if (e.text && e.text >= " " && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) win.query += e.text
                            else e.accepted = false
                        }
                    }
                    Label { anchors.centerIn: parent; visible: here.status === FolderListModel.Ready && here.count === 0; text: win.query ? "No match" : "Empty folder"; color: Theme.muted }
                }
                Rectangle {   // preview
                    Layout.preferredWidth: 270; Layout.fillHeight: true; radius: 14; color: Theme.shell; visible: win.width > 760
                    Column {
                        visible: win.picked !== null
                        anchors { fill: parent; margins: 16 } spacing: 8
                        Item {
                            width: parent.width; height: 190
                            readonly property bool pic: !win.picked?.dir && win.kind(win.picked?.ext ?? "") === "image"
                            ClippingRectangle { anchors.fill: parent; visible: parent.pic; radius: 12; color: Theme.raised; Image { anchors.fill: parent; source: parent.parent.parent.pic ? win.url(win.picked.path) : ""; sourceSize: Qt.size(540, 0); asynchronous: true; fillMode: Image.PreserveAspectFit } }
                            FileIcon { visible: !parent.pic; anchors.centerIn: parent; width: 96; height: 96; dir: win.picked?.dir ?? false; ext: win.picked?.ext ?? ""; file: win.picked?.path ?? "" }
                        }
                        Label { width: parent.width; text: win.picked?.name ?? ""; wrapMode: Text.WrapAnywhere; maximumLineCount: 3; font.weight: Font.DemiBold }
                        Label { text: win.picked?.dir ? "Folder" : win.size(win.picked?.size ?? 0); color: Theme.muted; font.pixelSize: 14 }
                        Label { text: win.picked ? Qt.formatDateTime(win.picked.date, "d MMM yyyy, HH:mm") : ""; color: Theme.muted; font.pixelSize: 14 }
                        Press { width: parent.width; height: 40; rest: Theme.raised; onClicked: win.openItem(win.picked); Label { anchors.centerIn: parent; text: "Open"; font.weight: Font.Medium } }
                    }
                }
            }
        }
    }
}
