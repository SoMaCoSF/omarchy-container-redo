// HexTile — the identity-bearing tile of the grammar:
// a pointy-top hexagon filled with a family block hue,
// carrying a two-letter micro-code in dark mono. The
// tile IS the identity chip (the founder's LCARS-HEX
// law: the hex tile is the identity-bearing panel) —
// switchers, capability faces and widget cards wear one.
import QtQuick
import QtQuick.Shapes

Item {
  id: root
  property color fill: LcarsHex.lavender
  property string code: ""
  property int size: 26
  width: size
  height: size

  Shape {
    anchors.fill: parent
    ShapePath {
      fillColor: root.fill
      strokeColor: "transparent"
      startX: root.width / 2; startY: 1
      PathLine { x: root.width - 1; y: root.height * 0.25 + 0.5 }
      PathLine { x: root.width - 1; y: root.height * 0.75 - 0.5 }
      PathLine { x: root.width / 2; y: root.height - 1 }
      PathLine { x: 1; y: root.height * 0.75 - 0.5 }
      PathLine { x: 1; y: root.height * 0.25 + 0.5 }
      PathLine { x: root.width / 2; y: 1 }
    }
  }
  Text {
    anchors.centerIn: parent
    visible: root.code !== ""
    text: root.code
    color: LcarsHex.blockText
    font.family: LcarsHex.family
    font.pixelSize: 9
    font.bold: true
    font.letterSpacing: 0.5
  }
}
