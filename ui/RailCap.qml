// RailCap — the LCARS elbow, translated. The broadcast
// elbow is a quarter-circle sweep joining a vertical
// rail to a horizontal bar; in the hex grammar the
// sweep becomes a machined 45-degree chamfer joint: a
// riser (which reaches up across the row gap to touch
// the band above) turning into the bar through one
// diagonal. One Shape polygon, seven points.
import QtQuick
import QtQuick.Shapes

Item {
  id: root
  property color fill: LcarsHex.rust
  // riser: how far the rail reaches above the bar.
  property int riser: 12
  readonly property int barH: LcarsHex.blockH
  width: 40
  height: barH + riser

  Shape {
    anchors.fill: parent
    ShapePath {
      fillColor: root.fill
      strokeColor: "transparent"
      // riser top-left -> top-right (riser is 10 wide)
      startX: 0; startY: 0
      PathLine { x: 10; y: 0 }
      // down the riser's right edge to the chamfer
      PathLine { x: 10; y: root.riser + 18 }
      // the 45-degree joint up-right to the bar's top edge
      PathLine { x: 10 + 18; y: root.riser }
      // the bar's top edge to the stub end
      PathLine { x: root.width; y: root.riser }
      // down, along the bottom, closed
      PathLine { x: root.width; y: root.height }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }
    }
  }
}
