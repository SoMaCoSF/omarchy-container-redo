// WedgeButton — the verb/seat block of the grammar:
// an LCARS color block translated to the panel — square
// leading edge, pill sweep at the trailing edge (a Shape
// path: two lines + one arc; no stock control, no theme
// can restyle it). The label is an uppercase micro-label
// in dark mono on the block.
//
// States (the interaction grammar, spec §5):
//   normal    the family block, matte
//   hover     the block lightened one step
//   pressed   the block darkened one step
//   active    GOLD block — selected/live only, ever
//   disabled  the block desaturated to grey — visible,
//             greyed, never hidden (VP4 carried over)
// forceState pins a state for proposal renders; live use
// leaves it "" and the MouseArea drives hover/pressed.
import QtQuick
import QtQuick.Shapes

Item {
  id: root
  property string label: ""
  property color block: LcarsHex.rust
  property bool active: false
  property string forceState: ""
  signal clicked()

  readonly property string state: forceState !== ""
    ? forceState
    : !enabled ? "disabled"
    : active ? "active"
    : area.pressed ? "pressed"
    : area.containsMouse ? "hover"
    : "normal"
  readonly property color fill: state === "disabled"
      ? LcarsHex.disabledFill
    : state === "active" ? LcarsHex.gold
    : state === "hover" ? Qt.lighter(block, 1.18)
    : state === "pressed" ? Qt.darker(block, 0.85)
    : block

  implicitWidth: labelText.implicitWidth + 30
  implicitHeight: LcarsHex.blockH
  width: implicitWidth
  height: implicitHeight

  Shape {
    anchors.fill: parent
    ShapePath {
      fillColor: root.fill
      strokeColor: "transparent"
      startX: 0; startY: 0
      PathLine { x: root.width - root.height / 2; y: 0 }
      PathArc {
        x: root.width - root.height / 2; y: root.height
        radiusX: root.height / 2; radiusY: root.height / 2
        useLargeArc: false
        direction: PathArc.Clockwise
      }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }
    }
  }
  Text {
    id: labelText
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: -root.height / 4
    text: root.label
    color: root.state === "disabled" ? LcarsHex.disabledText
      : LcarsHex.blockText
    font.family: LcarsHex.family
    font.pixelSize: LcarsHex.captionPx
    font.bold: true
    font.capitalization: Font.AllUppercase
    font.letterSpacing: 1.1
  }
  MouseArea {
    id: area
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    onClicked: root.clicked()
  }
}
