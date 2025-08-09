// opt/vigilpi/ui/qml/Main.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
  id: root
  visible: true
  width: 1280; height: 720
  title: "VigilaPi"
  color: "#121212"

  header: ToolBar {
    RowLayout { spacing: 10
      Label { text: qsTr("VigilaPi"); font.pixelSize: 20; color: "white" }
      Button { text: qsTr("Configuración"); onClicked: {} }
    }
  }

  GridLayout {
    id: grid; columns: 2; anchors.fill: parent
    Repeater {
      model: 4
      delegate: Rectangle {
        color: "black"
        border.color: "gray"
        border.width: 1
        Text { anchors.centerIn: parent; text: "Camera " + (index+1); color: "white" }
        MouseArea { anchors.fill: parent; onDoubleClicked: console.log("fullscreen", index) }
      }
    }
  }
}
