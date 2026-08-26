import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Window
import qs.Commons
import qs.Ui

Item {
  id: root

  property string omarchyPath: Quickshell.env("HOME") + "/Aditya/Configs-and-Dotfiles/quickshell"
  property var shell: null
  property var manifest: null

  function open(payloadJson) {
    opened = true
    filterText = ""
    selectedIndex = 0
    if (appLibrary) appLibrary.refreshIcons()
    rebuildModel()
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function close() {
    opened = false
    filterText = ""
  }

  function refresh() { return "ok" }
  function ping() { return "ok" }

  property bool opened: false
  property string filterText: ""
  property int selectedIndex: 0

  readonly property var appLibrary: root.shell ? root.shell.appLibrary : null

  property color background: Color.menu.background
  property color foreground: Color.menu.text
  property color border: Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: Color.menu.scrim
  property color selectedBackground: Color.menu.selectedBackground
  property color selectedText: Color.menu.selectedText
  property color selectedBorder: Color.menu.selectedBorder
  property var selectedBorderSpec: Border.surfaceSpec("menu", "selected-border", selectedBorder, 0)
  property int cornerRadius: Style.cornerRadius

  ListModel { id: displayModel }

  function rebuildModel() {
    if (!appLibrary) return
    var entries = appLibrary.sortedEntries(filterText)
    displayModel.clear()
    for (var i = 0; i < entries.length; i++) {
      var e = entries[i]
      displayModel.append({
        appId: e.entry.id || "",
        label: e.entry.name || "",
        appIcon: e.entry.icon || "",
        detail: appLibrary.entrySubtext(e.entry) || ""
      })
    }
    if (selectedIndex >= displayModel.count) selectedIndex = Math.max(0, displayModel.count - 1)
  }

  onFilterTextChanged: rebuildModel()

  Connections {
    target: root.appLibrary
    function onAppsChanged() { rebuildModel() }
  }

  function activateIndex(index) {
    if (index >= 0 && index < displayModel.count) {
      var item = displayModel.get(index)
      if (appLibrary) appLibrary.launch(item.appId, item.label)
      close()
    }
  }

  PanelWindow {
    id: panel
    visible: root.opened
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "omarchy-appcenter"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.close()
    }

    BorderSurface {
      id: card
      width: Style.space(800)
      height: Math.min(Style.space(640), panel.height - Style.space(120))
      radius: root.cornerRadius
      anchors.centerIn: parent
      color: root.background
      borderSpec: root.borderSpec
      padding: Style.space(24)

      MouseArea { anchors.fill: parent; onClicked: {} } // swallow clicks

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            root.close()
            event.accepted = true
          } else if (event.key === Qt.Key_Backspace) {
            if (root.filterText.length > 0) {
              root.filterText = root.filterText.slice(0, -1)
            }
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (displayModel.count > 0) root.activateIndex(root.selectedIndex)
            event.accepted = true
          } else if (event.key === Qt.Key_Right) {
            if (root.selectedIndex < displayModel.count - 1) root.selectedIndex++
            event.accepted = true
          } else if (event.key === Qt.Key_Left) {
            if (root.selectedIndex > 0) root.selectedIndex--
            event.accepted = true
          } else if (event.key === Qt.Key_Down) {
            var cols = Math.floor(grid.width / grid.cellWidth)
            if (root.selectedIndex + cols < displayModel.count) root.selectedIndex += cols
            else root.selectedIndex = displayModel.count - 1
            event.accepted = true
          } else if (event.key === Qt.Key_Up) {
            var cols = Math.floor(grid.width / grid.cellWidth)
            if (root.selectedIndex - cols >= 0) root.selectedIndex -= cols
            else root.selectedIndex = 0
            event.accepted = true
          } else if (event.text && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
            root.filterText += event.text
            event.accepted = true
          }
        }
      }

      Column {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        spacing: Style.space(16)

        // Search bar
        Rectangle {
          width: parent.width
          height: Style.space(48)
          radius: Style.space(8)
          color: Util.alpha(root.foreground, 0.05)

          Text {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Style.space(16)
            anchors.rightMargin: Style.space(16)
            anchors.verticalCenter: parent.verticalCenter
            text: root.filterText ? root.filterText : "Search applications..."
            color: root.foreground
            opacity: root.filterText ? 1.0 : 0.5
            font.family: Style.font.headingFamily || Style.font.menuFamily || ""
            font.pixelSize: Style.font.heading || 20
            elide: Text.ElideRight
          }
        }

        // App Grid
        GridView {
          id: grid
          width: parent.width
          height: parent.height - Style.space(48 + 16)
          model: displayModel
          cellWidth: Math.floor(width / 5)
          cellHeight: Style.space(140)
          clip: true
          currentIndex: root.selectedIndex
          boundsBehavior: Flickable.StopAtBounds

          onCurrentIndexChanged: {
            positionViewAtIndex(currentIndex, GridView.Contain)
          }

          delegate: BorderSurface {
            id: delegateRoot
            width: grid.cellWidth - Style.space(12)
            height: grid.cellHeight - Style.space(12)
            color: root.selectedIndex === index ? root.selectedBackground : "transparent"
            radius: root.cornerRadius
            borderSpec: root.selectedIndex === index ? root.selectedBorderSpec : Border.none()

            Image {
              id: iconImg
              anchors.horizontalCenter: parent.horizontalCenter
              y: Style.space(16)
              width: Style.space(64)
              height: Style.space(64)
              source: root.appLibrary ? root.appLibrary.iconSource(model.appIcon) : ""
              asynchronous: true
              sourceSize.width: width * Screen.devicePixelRatio
              sourceSize.height: height * Screen.devicePixelRatio
              fillMode: Image.PreserveAspectFit
            }

            Text {
              anchors.top: iconImg.bottom
              anchors.topMargin: Style.space(12)
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: Style.space(8)
              anchors.rightMargin: Style.space(8)
              text: model.label
              color: root.selectedIndex === index ? root.selectedText : root.foreground
              font.family: Style.font.menuFamily || ""
              font.pixelSize: Style.font.body || 14
              horizontalAlignment: Text.AlignHCenter
              elide: Text.ElideRight
              wrapMode: Text.Wrap
              maximumLineCount: 2
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: root.selectedIndex = index
              onClicked: root.activateIndex(index)
            }
          }
        }
      }
    }
  }
}
