// SurfaceTile — a surface's door on the board: the
// identity hex tile, the name, the state word, the
// version. Click opens the surface in the body; right
// -click opens its context menu (the frame wires it).
// A surface that cannot be hosted renders its state
// word in the absent grade — the door is shown, the
// reason is the surface menu's business (VP4).
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root
  property string code: ""
  property string name: ""
  property string state: "registered"
  property string version: ""
  property color family: LcarsHex.lavender
  property bool displayed: false
  signal opened()
  signal menuRequested()

  width: 192
  height: 54
  color: LcarsHex.panel
  border.width: 1
  border.color: displayed ? LcarsHex.gold : LcarsHex.rule

  Rectangle {
    width: 5
    height: parent.height
    color: root.family
  }
  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 13
    anchors.rightMargin: 8
    spacing: 8
    HexTile {
      size: 24
      fill: root.family
      code: root.code
      Layout.alignment: Qt.AlignVCenter
    }
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 1
      Text {
        Layout.fillWidth: true
        text: root.name
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        font.bold: true
        elide: Text.ElideRight
      }
      RowLayout {
        spacing: 6
        Text {
          text: root.state
          color: root.state === "registered"
              ? LcarsHex.gradeOk
            : LcarsHex.gradeAbsent
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.microPx
          font.capitalization: Font.AllUppercase
        }
        Text {
          text: root.version
          color: Qt.darker(LcarsHex.ink, 1.8)
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.microPx
        }
      }
    }
    // the live mark: gold hex outline on the displayed
    // surface's tile only (CBK1 — gold is live/active).
    HexMark {
      width: 16; height: 16
      live: root.displayed
      visible: root.displayed
      Layout.alignment: Qt.AlignVCenter
    }
  }
  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton) root.menuRequested()
      else root.opened()
    }
  }
}
