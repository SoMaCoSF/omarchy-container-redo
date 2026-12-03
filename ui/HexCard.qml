// HexCard — a widget card in the grammar: a matte
// square-cornered body (the geometry lives in the tile
// and the strip, not in rounded corners), a family
// block strip down the leading edge, the identity hex
// tile carrying the card's micro-code, gloss as an
// uppercase micro-label, the grade word on the face,
// the value large, the evidence under it, the source
// as a micro-label at the foot. Same 264x132 footprint
// and the same reading shape as the shipped board card
// (SOM-DOC-11063) — the skin changes, the card's data
// and size do not.
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root
  property string code: ""
  property string gloss: ""
  property string value: ""
  property string grade: "ok"
  property string source: ""
  property color family: LcarsHex.rust
  property bool hover: false
  property int cardHeight: 132
  // A series reading's points, when the declaration is a
  // series: drawn in the evidence column by the card
  // itself, so a data-driven board needs no per-card
  // canvas of its own.
  property var points: null
  default property alias evidence: evidenceCol.data

  signal opened()
  signal menuRequested(real x, real y)

  width: 264
  height: cardHeight
  color: LcarsHex.panel
  border.width: 1
  border.color: hover ? family : LcarsHex.rule

  Rectangle {
    width: 6
    height: parent.height
    color: root.family
  }

  ColumnLayout {
    anchors.fill: parent
    anchors.leftMargin: 16
    anchors.rightMargin: 10
    anchors.topMargin: 9
    anchors.bottomMargin: 8
    spacing: 4

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      HexTile {
        size: 22
        fill: root.family
        code: root.code
        Layout.alignment: Qt.AlignVCenter
      }
      Text {
        Layout.fillWidth: true
        text: root.gloss
        color: Qt.darker(LcarsHex.ink, 1.6)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.microPx
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.6
        elide: Text.ElideRight
      }
      Text {
        text: root.grade
        color: LcarsHex.gradeColor(root.grade)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        font.bold: true
        font.capitalization: Font.AllUppercase
      }
    }

    Text {
      Layout.fillWidth: true
      visible: root.value !== ""
      text: root.value
      color: LcarsHex.gradeColor(root.grade)
      font.family: LcarsHex.family
      font.pixelSize: 20
      font.bold: true
      elide: Text.ElideRight
    }

    ColumnLayout {
      id: evidenceCol
      Layout.fillWidth: true
      spacing: 1
    }

    Canvas {
      Layout.fillWidth: true
      Layout.preferredHeight: 38
      visible: root.points !== null && root.points !== undefined
        && root.points.length > 1
      onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var pts = root.points || []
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
        ctx.strokeStyle = LcarsHex.gradeColor(root.grade)
        ctx.stroke()
      }
    }

    Item { Layout.fillHeight: true }

    Text {
      Layout.fillWidth: true
      text: root.source
      color: Qt.darker(LcarsHex.ink, 2.1)
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.microPx - 1
      elide: Text.ElideRight
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    hoverEnabled: true
    onEntered: root.hover = true
    onExited: root.hover = false
    onClicked: (mouse) => {
      if (mouse.button === Qt.RightButton)
        root.menuRequested(mouse.x, mouse.y)
      else root.opened()
    }
  }
}
