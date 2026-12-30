import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Ui

// Windows 11 Start menu for Omarchy.
// Layout (like Windows 11 with the taskbar aligned left):
//   search box · "Pinned" grid with an "All >" button · user + power strip.
// Typing searches every app; Enter launches the top result; Esc closes.
// Pinned apps come from ~/.config/omarchy/win11-start/pinned.txt
// (one desktop-file id per line, e.g. "chromium" or "org.gnome.Nautilus").
Item {
  id: root

  // Injected by omarchy-shell.
  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  readonly property var appLibrary: root.shell ? root.shell.appLibrary : null
  readonly property string pluginId: root.manifest && root.manifest.id ? root.manifest.id : "win11.start"

  property bool opened: false
  property bool showAllApps: false
  property string query: ""
  property var allApps: []
  property var pinnedApps: []
  property var results: []
  property var pinnedIds: []

  // Windows 11 dark palette.
  readonly property color cardColor: "#2c2c2c"
  readonly property color cardBorder: "#40ffffff"
  readonly property color footerColor: "#242424"
  readonly property color fieldColor: "#1f1f1f"
  readonly property color accent: "#60cdff"
  readonly property color textColor: "#ffffff"
  readonly property color subText: "#c5c5c5"
  readonly property string uiFont: "Segoe UI"

  readonly property int columns: 6
  readonly property int pinnedRows: 4
  readonly property int cellW: 96
  readonly property int cellH: 84
  readonly property int cardW: columns * cellW + 64
  readonly property int cardH: 640

  readonly property string userName: Quickshell.env("USER") || "User"

  function open(payloadJson) {
    root.query = ""
    root.showAllApps = false
    if (root.appLibrary) root.appLibrary.refreshIcons()
    pinnedFile.reload()
    root.rebuild()
    root.opened = true
    Qt.callLater(function() { search.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function") root.shell.hide(root.pluginId)
  }

  function entryId(entry) {
    return String((entry && entry.id) || "").replace(/\.desktop$/, "")
  }

  function entryLabel(entry) {
    if (!entry) return ""
    return root.appLibrary ? root.appLibrary.entryName(entry) : String(entry.name || "")
  }

  function iconFor(entry) {
    if (!entry || !root.appLibrary) return ""
    return root.appLibrary.iconSource(entry.icon)
  }

  function matchesPin(entry, pin) {
    var id = root.entryId(entry).toLowerCase()
    var p = String(pin).toLowerCase()
    return id === p || id.endsWith("." + p) || root.entryLabel(entry).toLowerCase() === p
  }

  function rebuild() {
    if (!root.appLibrary) { root.allApps = []; root.pinnedApps = []; root.results = []; return }
    var apps = root.appLibrary.sortedEntries("") || []
    var sorted = []
    for (var i = 0; i < apps.length; i++) sorted.push(apps[i])
    sorted.sort(function(a, b) { return root.entryLabel(a).localeCompare(root.entryLabel(b)) })
    root.allApps = sorted

    var max = root.columns * root.pinnedRows
    var pinned = []
    var used = ({})
    for (var p = 0; p < root.pinnedIds.length && pinned.length < max; p++) {
      for (var j = 0; j < sorted.length; j++) {
        var id = root.entryId(sorted[j])
        if (!used[id] && root.matchesPin(sorted[j], root.pinnedIds[p])) {
          pinned.push(sorted[j]); used[id] = true; break
        }
      }
    }
    // No pins file (or few matches): fill the grid like a fresh Windows install.
    if (pinned.length < Math.min(12, max)) {
      for (var k = 0; k < sorted.length && pinned.length < max; k++) {
        var kid = root.entryId(sorted[k])
        if (!used[kid]) { pinned.push(sorted[k]); used[kid] = true }
      }
    }
    root.pinnedApps = pinned
    root.updateResults()
  }

  function updateResults() {
    if (!root.appLibrary || root.query.length === 0) { root.results = []; return }
    var found = root.appLibrary.sortedEntries(root.query) || []
    var list = []
    for (var i = 0; i < found.length && i < 8; i++) list.push(found[i])
    root.results = list
  }

  function launch(entry) {
    if (!entry || !root.appLibrary) return
    root.appLibrary.launch(root.entryId(entry), root.entryLabel(entry))
    root.dismiss()
  }

  function run(command) {
    root.dismiss()
    Util.execDetached(command)
  }

  onQueryChanged: root.updateResults()

  FileView {
    id: pinnedFile
    path: (Quickshell.env("HOME") || "") + "/.config/omarchy/win11-start/pinned.txt"
    printErrors: false
    onLoaded: {
      var lines = String(pinnedFile.text() || "").split("\n")
      var ids = []
      for (var i = 0; i < lines.length; i++) {
        var line = lines[i].trim()
        if (line.length > 0 && line.charAt(0) !== "#") ids.push(line.replace(/\.desktop$/, ""))
      }
      root.pinnedIds = ids
      root.rebuild()
    }
    onLoadFailed: { root.pinnedIds = []; root.rebuild() }
  }

  Connections {
    target: root.appLibrary
    ignoreUnknownSignals: true
    function onAppsChanged() { if (root.opened) root.rebuild() }
  }

  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "win11-start"

    readonly property int barSize: root.shell && root.shell.bar ? Math.max(0, root.shell.bar.barSize) : 40
    readonly property string barPosition: root.shell && root.shell.bar ? String(root.shell.bar.position || "bottom") : "bottom"

    // Click anywhere outside the menu to close it, like Windows.
    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }

    Rectangle {
      id: card
      width: root.cardW
      height: Math.min(root.cardH, panel.height - panel.barSize - 24)
      x: 12 + (panel.barPosition === "left" ? panel.barSize : 0)
      y: panel.barPosition === "top"
        ? panel.barSize + 12
        : panel.height - height - (panel.barPosition === "bottom" ? panel.barSize : 0) - 12
      radius: 8
      color: root.cardColor
      opacity: 0.98
      border.width: 1
      border.color: root.cardBorder
      clip: true

      // Fluent "slide up" entrance.
      transform: Translate { id: slide; y: 0 }
      onVisibleChanged: if (visible) enter.restart()
      Connections {
        target: panel
        function onShownChanged() { if (panel.shown) enter.restart() }
      }
      ParallelAnimation {
        id: enter
        NumberAnimation { target: slide; property: "y"; from: 40; to: 0; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "opacity"; from: 0; to: 0.98; duration: 140 }
      }

      // Swallow clicks so they don't close the menu.
      MouseArea { anchors.fill: parent }

      Keys.onEscapePressed: root.dismiss()

      // ---------- Search box ----------
      Rectangle {
        id: searchBox
        anchors { top: parent.top; left: parent.left; right: parent.right; topMargin: 24; leftMargin: 32; rightMargin: 32 }
        height: 34
        radius: 17
        color: root.fieldColor
        border.width: 1
        border.color: search.activeFocus ? root.accent : "#33ffffff"

        Text {
          id: glass
          anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
          text: "\u2315"
          color: root.subText
          font.pixelSize: 16
          font.family: root.uiFont
        }

        TextInput {
          id: search
          anchors { left: glass.right; leftMargin: 10; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
          color: root.textColor
          selectionColor: "#0078d4"
          font.pixelSize: 14
          font.family: root.uiFont
          clip: true
          focus: true
          onTextChanged: root.query = text
          Keys.onEscapePressed: {
            if (text.length > 0) text = ""
            else root.dismiss()
          }
          Keys.onReturnPressed: {
            if (root.results.length > 0) root.launch(root.results[0])
          }
          Keys.onEnterPressed: {
            if (root.results.length > 0) root.launch(root.results[0])
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: search.text.length === 0
            text: "Search for apps, settings, and documents"
            color: "#9a9a9a"
            font.pixelSize: 14
            font.family: root.uiFont
          }
        }
      }

      // ---------- Body ----------
      Item {
        id: body
        anchors { top: searchBox.bottom; topMargin: 20; left: parent.left; right: parent.right; bottom: footer.top; leftMargin: 32; rightMargin: 32 }

        // Section header row ("Pinned  [All >]" / "All apps  [< Back]" / "Best match").
        Text {
          id: sectionTitle
          anchors { top: parent.top; left: parent.left; leftMargin: 4 }
          text: root.query.length > 0 ? "Best match" : (root.showAllApps ? "All apps" : "Pinned")
          color: root.textColor
          font.pixelSize: 14
          font.weight: Font.DemiBold
          font.family: root.uiFont
        }

        Rectangle {
          id: toggleAll
          visible: root.query.length === 0
          anchors { right: parent.right; verticalCenter: sectionTitle.verticalCenter }
          height: 24
          width: toggleLabel.implicitWidth + 20
          radius: 4
          color: toggleMouse.containsMouse ? "#3dffffff" : "#26ffffff"
          border.width: 1
          border.color: "#1affffff"
          Text {
            id: toggleLabel
            anchors.centerIn: parent
            text: root.showAllApps ? "\u2039  Back" : "All  \u203a"
            color: root.textColor
            font.pixelSize: 12
            font.family: root.uiFont
          }
          MouseArea {
            id: toggleMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.showAllApps = !root.showAllApps
          }
        }

        // Pinned grid.
        GridView {
          id: pinnedGrid
          visible: root.query.length === 0 && !root.showAllApps
          anchors { top: sectionTitle.bottom; topMargin: 14; left: parent.left; right: parent.right; bottom: parent.bottom }
          cellWidth: root.cellW
          cellHeight: root.cellH
          clip: true
          interactive: count > root.columns * root.pinnedRows
          model: root.pinnedApps
          delegate: Item {
            width: root.cellW
            height: root.cellH
            Rectangle {
              anchors.fill: parent
              anchors.margins: 2
              radius: 4
              color: "#ffffff"
              opacity: cellMouse.pressed ? 0.05 : (cellMouse.containsMouse ? 0.08 : 0)
            }
            Image {
              id: pinIcon
              anchors { top: parent.top; topMargin: 12; horizontalCenter: parent.horizontalCenter }
              width: 32; height: 32
              sourceSize.width: 64; sourceSize.height: 64
              source: root.iconFor(modelData)
              fillMode: Image.PreserveAspectFit
              asynchronous: true
            }
            Text {
              anchors { top: pinIcon.bottom; topMargin: 8; left: parent.left; right: parent.right; leftMargin: 4; rightMargin: 4 }
              text: root.entryLabel(modelData)
              color: root.textColor
              font.pixelSize: 12
              font.family: root.uiFont
              horizontalAlignment: Text.AlignHCenter
              elide: Text.ElideRight
            }
            MouseArea {
              id: cellMouse
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.launch(modelData)
            }
          }
        }

        // All apps (alphabetical) and search results share one list style.
        ListView {
          id: appList
          visible: root.query.length > 0 || root.showAllApps
          anchors { top: sectionTitle.bottom; topMargin: 12; left: parent.left; right: parent.right; bottom: parent.bottom }
          clip: true
          spacing: 2
          model: root.query.length > 0 ? root.results : (root.showAllApps ? root.allApps : [])
          delegate: Item {
            width: appList.width
            height: 44
            readonly property string label: root.entryLabel(modelData)
            readonly property string letter: label.length > 0 ? label.charAt(0).toUpperCase() : ""
            readonly property bool firstOfLetter: root.query.length === 0 && (index === 0 ||
              root.entryLabel(appList.model[index - 1]).charAt(0).toUpperCase() !== letter)
            Rectangle {
              anchors.fill: parent
              radius: 4
              color: "#ffffff"
              opacity: rowMouse.containsMouse ? 0.08 : ((root.query.length > 0 && index === 0) ? 0.06 : 0)
            }
            Text {
              id: letterMark
              visible: firstOfLetter
              anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
              width: 18
              text: letter
              color: root.accent
              font.pixelSize: 12
              font.weight: Font.DemiBold
              font.family: root.uiFont
            }
            Image {
              id: rowIcon
              anchors { left: parent.left; leftMargin: 30; verticalCenter: parent.verticalCenter }
              width: 24; height: 24
              sourceSize.width: 48; sourceSize.height: 48
              source: root.iconFor(modelData)
              fillMode: Image.PreserveAspectFit
              asynchronous: true
            }
            Text {
              anchors { left: rowIcon.right; leftMargin: 14; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
              text: label
              color: root.textColor
              font.pixelSize: 13
              font.family: root.uiFont
              elide: Text.ElideRight
            }
            MouseArea {
              id: rowMouse
              anchors.fill: parent
              hoverEnabled: true
              onClicked: root.launch(modelData)
            }
          }
        }

        Text {
          visible: root.query.length > 0 && root.results.length === 0
          anchors.centerIn: parent
          text: "No results for \u201c" + root.query + "\u201d"
          color: root.subText
          font.pixelSize: 13
          font.family: root.uiFont
        }
      }

      // ---------- Footer: user + power ----------
      Rectangle {
        id: footer
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 64
        color: root.footerColor
        Rectangle {
          anchors { left: parent.left; right: parent.right; top: parent.top }
          height: 1
          color: "#1affffff"
        }

        Rectangle {
          id: userChip
          anchors { left: parent.left; leftMargin: 40; verticalCenter: parent.verticalCenter }
          height: 40
          width: avatar.width + userText.implicitWidth + 30
          radius: 4
          color: "#ffffff"
          opacity: userMouse.containsMouse ? 0.08 : 0
        }
        Rectangle {
          id: avatar
          anchors { left: parent.left; leftMargin: 48; verticalCenter: parent.verticalCenter }
          width: 32; height: 32; radius: 16
          color: "#3a3a3a"
          border.width: 1
          border.color: "#26ffffff"
          Text {
            anchors.centerIn: parent
            text: root.userName.charAt(0).toUpperCase()
            color: root.textColor
            font.pixelSize: 14
            font.family: root.uiFont
          }
        }
        Text {
          id: userText
          anchors { left: avatar.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
          text: root.userName
          color: root.textColor
          font.pixelSize: 13
          font.family: root.uiFont
        }
        MouseArea {
          id: userMouse
          anchors.fill: userChip
          hoverEnabled: true
          onClicked: root.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
        }

        // Settings gear and power button, bottom right like Windows 11.
        Row {
          anchors { right: parent.right; rightMargin: 40; verticalCenter: parent.verticalCenter }
          spacing: 4

          Repeater {
            model: [
              { glyph: "\u2699", tip: "Settings", cmd: "omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'" },
              { glyph: "\u23fb", tip: "Power", cmd: "omarchy-shell shell toggle omarchy.menu '{\"menu\":\"system\"}'" }
            ]
            delegate: Rectangle {
              width: 40; height: 40; radius: 4
              color: btnMouse.containsMouse ? "#1affffff" : "transparent"
              Text {
                anchors.centerIn: parent
                text: modelData.glyph
                color: root.textColor
                font.pixelSize: 18
              }
              MouseArea {
                id: btnMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.run(modelData.cmd)
              }
            }
          }
        }
      }
    }
  }
}
