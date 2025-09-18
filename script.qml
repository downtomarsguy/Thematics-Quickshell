import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Hyprland

ShellRoot {
  id: root

  property bool showPanel: true
  property int selectedIndex: 0

  Timer {
    id: hideTimer
    interval: 5000
    running: false
    repeat: false
    onTriggered: root.showPanel = false
  }

  LazyLoader {
    active: root.showPanel

    PanelWindow {
      id: panel
      visible: true
      width: 1000
      height: 200

      color: "transparent"

      Component.onCompleted: {
        panel.x = (Screen.width - panel.width) / 2
        panel.y = (Screen.height - panel.height) / 2 - 50
      }

      Rectangle {
        anchors.fill: parent
        radius: 0
        color: "#80000000"

        Column {
          anchors.centerIn: parent
          spacing: 15

          Row {
            id: buttonRow
            spacing: 10
            property var imageIds: [1, 2, 3, 4, 5]

            Repeater {
              id: buttonRepeater
              model: buttonRow.imageIds

              Button {
                id: btn
                background: Rectangle {
                  color: root.selectedIndex === index ? "#007ACC" : "#404040"
                  radius: 5
                }

                contentItem: Column {
                  anchors.centerIn: parent
                  spacing: 4

                  Image {
                    height: 100
                    fillMode: Image.PreserveAspectFit
                    source: "/home/saturn/World/Profile/Wallpapers/" + modelData + ".jpg"
                  }
                }

                onClicked: {
                  thematicsProcess.command = [
                    "/home/saturn/World/Line/thematics/target/release/thematics",
                    "/home/saturn/World/Profile/Wallpapers/" + modelData + ".jpg"
                  ]
                  thematicsProcess.running = true

                  root.selectedIndex = index
                  root.showPanel = true
                  hideTimer.restart()
                }
              }
            }
          }
        }
      }

      Process {
        id: thematicsProcess
        running: false
      }

      GlobalShortcut {
        id: leftArrowShortcut
        description: "Select previous image button"
        name: "select_previous"
        onPressed: {
          root.selectedIndex = (root.selectedIndex - 1 + buttonRow.imageIds.length) % buttonRow.imageIds.length
          root.showPanel = true
          hideTimer.restart()
        }
      }

      GlobalShortcut {
        id: rightArrowShortcut
        description: "Select next image button"
        name: "select_next"
        onPressed: {
          root.selectedIndex = (root.selectedIndex + 1) % buttonRow.imageIds.length
          root.showPanel = true
          hideTimer.restart()
        }
      }

      GlobalShortcut {
        id: enterShortcut
        description: "Activate selected image button"
        name: "activate_selected"
        onPressed: {
          var btn = buttonRepeater.itemAt(root.selectedIndex)
          if (btn) btn.clicked()
          root.showPanel = true
          hideTimer.restart()
        }
      }

      GlobalShortcut {
        id: escapeShortcut
        description: "Quit Quickshell"
        name: "quit_shell"
        onPressed: Qt.quit()
      }
    }
  }
}
