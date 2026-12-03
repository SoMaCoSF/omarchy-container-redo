// SectionRail — a board section header as a rail bar:
// a family cap block with the chamfered joint, the
// section title as an uppercase micro-label, a hairline
// running the width, the card count at the far edge.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

RowLayout {
  id: root
  property string title: ""
  property string count: ""
  property color family: LcarsHex.rust
  spacing: 10

  Shape {
    width: 26; height: 18
    Layout.alignment: Qt.AlignVCenter
    ShapePath {
      fillColor: root.family
      strokeColor: "transparent"
      startX: 0; startY: 0
      PathLine { x: 17; y: 0 }
      PathLine { x: 26; y: 9 }
      PathLine { x: 17; y: 18 }
      PathLine { x: 0; y: 18 }
      PathLine { x: 0; y: 0 }
    }
  }
  Text {
    text: root.title
    color: LcarsHex.ink
    font.family: LcarsHex.family
    font.pixelSize: LcarsHex.bodyPx
    font.bold: true
    font.capitalization: Font.AllUppercase
    font.letterSpacing: 2
  }
  Rectangle {
    Layout.fillWidth: true
    Layout.preferredHeight: 1
    color: LcarsHex.rule
  }
  Text {
    text: root.count
    color: Qt.darker(LcarsHex.ink, 1.8)
    font.family: LcarsHex.family
    font.pixelSize: LcarsHex.captionPx
  }
}
