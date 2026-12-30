import QtQuick
import qs.Ui

// Windows 11 Start button: the four-pane Windows logo.
// Left click opens the Start menu, right click opens the Omarchy menu
// (the Linux stand-in for the Win+X "Quick Link" menu).
BarWidget {
  id: root
  moduleName: "win11.start"

  readonly property int logoSize: Math.max(14, Math.round(barSize * 0.5))
  implicitWidth: logoSize + 20
  implicitHeight: barSize

  Rectangle {
    id: hover
    anchors.centerIn: parent
    width: root.logoSize + 16
    height: root.logoSize + 12
    radius: 4
    color: "#ffffff"
    opacity: mouse.pressed ? 0.06 : (mouse.containsMouse ? 0.10 : 0)
  }

  Grid {
    id: logo
    anchors.centerIn: parent
    columns: 2
    spacing: Math.max(1, Math.round(root.logoSize / 14))
    scale: mouse.pressed ? 0.88 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }

    Repeater {
      model: 4
      Rectangle {
        width: (root.logoSize - logo.spacing) / 2
        height: width
        radius: 0.5
        gradient: Gradient {
          GradientStop { position: 0.0; color: "#4cc2ff" }
          GradientStop { position: 1.0; color: "#0078d4" }
        }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: function(event) {
      if (!root.bar) return
      if (event.button === Qt.RightButton)
        root.bar.run("omarchy-shell shell toggle omarchy.menu '{\"menu\":\"root\"}'")
      else
        root.bar.run("omarchy-shell shell toggle win11.start '{}'")
    }
  }
}
