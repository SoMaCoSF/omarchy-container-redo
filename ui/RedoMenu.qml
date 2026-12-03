// ContextMenu — the right-click surface of the redo
// (SOM-DOC-11066 §4). NOT a popup: an in-layout panel
// the frame positions inside its overlay region (below
// the top bar, so it can never cover the close anchor),
// clamped to the region's bounds. Same item tree the
// shell would show — the rig renders the real pixels.
//
// A menu is a matte panel with a family strip, a header
// (the object's hex tile + name + kind), and one row per
// verb FOR THAT OBJECT. A verb the object's ceiling
// lacks renders disabled with its reason on the face
// (the VP4 discipline of SOM-DOC-11062, carried). A
// capability invocation whose class is gated carries
// the GATED chip: the menu marks it, the approval
// affordance decides it. The object's identity closes
// the menu (HX: identity on the face).
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

Rectangle {
  id: root
  property string objectName: ""
  property string objectKind: ""
  property string code: ""
  property color family: LcarsHex.lavender
  property string identity: ""
  // [{label, gloss, kind, reason}] — kind is "verb"
  // (default), "gated", "current", or "disabled".
  property var rows: []
  // The build's menus are data-driven: the picked signal
  // carries the whole row (label, kind, act, gloss,
  // reason), where the kit's carried the label — a label
  // cannot name the act the row fires.
  signal picked(var row)

  width: 272
  height: menuCol.implicitHeight + 16
  color: LcarsHex.panelHi
  border.width: 1
  border.color: family

  Rectangle {
    width: 6
    height: parent.height
    color: root.family
  }

  ColumnLayout {
    id: menuCol
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.leftMargin: 14
    anchors.rightMargin: 8
    anchors.topMargin: 8
    spacing: 5

    // ---- the object header ----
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
        text: root.objectName
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        font.bold: true
        elide: Text.ElideRight
      }
      Text {
        // the kind yields; the object's NAME never elides
        // for a label (the name is the identity).
        Layout.maximumWidth: 104
        text: root.objectKind
        color: Qt.darker(LcarsHex.ink, 1.7)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.microPx
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.8
        elide: Text.ElideRight
      }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: 1
      color: LcarsHex.rule
    }

    // ---- the verbs for this object ----
    Repeater {
      model: root.rows
      delegate: ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        property var row: modelData

        Item {
          Layout.fillWidth: true
          Layout.preferredHeight: 26
          // the row block: square leading edge, pill
          // trailing sweep — the wedge at menu scale.
          Shape {
            anchors.fill: parent
            ShapePath {
              fillColor: row.kind === "disabled"
                  ? LcarsHex.disabledFill
                : row.kind === "current" ? LcarsHex.gold
                : Qt.darker(root.family, 1.55)
              strokeColor: "transparent"
              startX: 0; startY: 0
              PathLine { x: parent.width - 13; y: 0 }
              PathArc {
                x: parent.width - 13; y: 26
                radiusX: 13; radiusY: 13
                useLargeArc: false
                direction: PathArc.Clockwise
              }
              PathLine { x: 0; y: 26 }
              PathLine { x: 0; y: 0 }
            }
          }
          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 16
            spacing: 6
            Text {
              text: row.label
              color: row.kind === "disabled"
                  ? LcarsHex.disabledText
                : row.kind === "current" ? LcarsHex.blockText
                : LcarsHex.ink
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.captionPx
              font.bold: true
              font.capitalization: Font.AllUppercase
              font.letterSpacing: 0.9
            }
            Item { Layout.fillWidth: true }
            // the gated chip: the class on the face,
            // the approval decided elsewhere.
            Rectangle {
              visible: row.kind === "gated"
              Layout.preferredWidth: gatedText.implicitWidth + 10
              Layout.preferredHeight: 15
              color: "transparent"
              border.width: 1
              border.color: LcarsHex.peach
              Text {
                id: gatedText
                anchors.centerIn: parent
                text: "GATED"
                color: LcarsHex.peach
                font.family: LcarsHex.family
                font.pixelSize: 8
                font.bold: true
                font.letterSpacing: 0.6
              }
            }
            Text {
              visible: !!row.gloss && row.kind !== "gated"
              text: row.gloss || ""
              color: row.kind === "current"
                  ? LcarsHex.blockText
                : Qt.darker(LcarsHex.ink, 1.6)
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.microPx
            }
          }
          MouseArea {
            anchors.fill: parent
            enabled: row.kind !== "disabled"
            onClicked: root.picked(row)
          }
        }
        // VP4: the reason rides the face, under the verb.
        Text {
          Layout.fillWidth: true
          Layout.leftMargin: 10
          visible: row.kind === "disabled" && !!row.reason
          text: row.reason || ""
          color: LcarsHex.peach
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.microPx
          wrapMode: Text.Wrap
        }
        // the gated sub-line: what the chip promises,
        // spelled out where width cannot squeeze it.
        Text {
          Layout.fillWidth: true
          Layout.leftMargin: 10
          visible: row.kind === "gated"
          text: "gated — approval asked first; the gate decides"
          color: LcarsHex.peach
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.microPx
          wrapMode: Text.Wrap
        }
      }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: 1
      color: LcarsHex.rule
      visible: root.identity !== ""
    }
    Text {
      Layout.fillWidth: true
      visible: root.identity !== ""
      text: root.identity
      color: Qt.darker(LcarsHex.ink, 2.0)
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.microPx - 1
      elide: Text.ElideRight
    }
  }
}
