// DataBand — the widget strip as an LCARS data band:
// a matte channel with a chamfered cap at the leading
// edge and a pill cap at the trailing edge (the band's
// end-caps), readings inside as value + gloss pairs
// divided by hairline ticks. The band's WIDTH is bound
// by the header budget (the caller sets it, per the
// v0.5.1 law); content that exceeds the bound clips at
// the band's edge — the band never negotiates.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

Rectangle {
  id: root
  // [{value, gloss, grade, points?}] — the shipped
  // strip's chip shape, unchanged.
  property var chips: []
  height: 28
  color: LcarsHex.panelHi
  border.width: 1
  border.color: LcarsHex.rule
  clip: true

  // leading cap: rust block, chamfered at its right edge
  Shape {
    width: 16; height: parent.height
    ShapePath {
      fillColor: LcarsHex.rust
      strokeColor: "transparent"
      startX: 0; startY: 0
      PathLine { x: 9; y: 0 }
      PathLine { x: 16; y: root.height / 2 }
      PathLine { x: 9; y: root.height }
      PathLine { x: 0; y: root.height }
      PathLine { x: 0; y: 0 }
    }
  }
  // trailing cap: rust block, pill at its left edge
  Shape {
    x: parent.width - 16
    width: 16; height: parent.height
    ShapePath {
      fillColor: LcarsHex.rust
      strokeColor: "transparent"
      startX: 16; startY: 0
      PathLine { x: 7; y: 0 }
      PathArc {
        x: 7; y: root.height
        radiusX: 7; radiusY: root.height / 2
        useLargeArc: false
        direction: PathArc.Counterclockwise
      }
      PathLine { x: 16; y: root.height }
      PathLine { x: 16; y: 0 }
    }
  }

  // The readings live in their own clipped channel
  // between the caps, so a long reading clips at the
  // channel's edge — never under the trailing cap.
  Item {
    x: 22
    width: parent.width - 22 - 20
    height: parent.height
    clip: true

  Row {
    anchors.verticalCenter: parent.verticalCenter
    spacing: 14

    Repeater {
      model: root.chips
      delegate: Row {
        spacing: 5
        Rectangle {
          visible: index > 0
          width: 1; height: 14
          anchors.verticalCenter: parent.verticalCenter
          color: LcarsHex.rule
        }
        Canvas {
          visible: !!modelData.points
          width: 46; height: 14
          anchors.verticalCenter: parent.verticalCenter
          property var pts: modelData.points || []
          onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            if (pts.length < 2) return
            var max = 1
            for (var i = 0; i < pts.length; i++)
              if (pts[i] > max) max = pts[i]
            ctx.beginPath()
            for (var j = 0; j < pts.length; j++) {
              var x = j * (width - 2) / (pts.length - 1) + 1
              var y = height - 2 - (pts[j] / max) * (height - 4)
              if (j === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
            }
            ctx.lineWidth = 1.5
            ctx.strokeStyle = LcarsHex.gradeColor(modelData.grade)
            ctx.stroke()
          }
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: String(modelData.value)
          color: LcarsHex.gradeColor(modelData.grade)
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.bodyPx
          font.bold: true
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: String(modelData.gloss)
          color: Qt.darker(LcarsHex.ink, 1.6)
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.captionPx
        }
      }
    }
  }
  }
}
