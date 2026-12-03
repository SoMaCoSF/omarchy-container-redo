// SwitcherLayer — the surface switcher as an in-layout
// panel, not a popup (the giant-rectangle class stays
// dead): a matte panel that hangs in the frame's
// overlay region under the top bar, listing the BOARD
// (home) and every surface the registry knows — the
// admitted ones as doors, the rest greyed with their
// reason on the row (the admission record, on the
// face). Height is capped; the list scrolls inside its
// own Flickable. The layer never enters the top bar's
// band, so the close anchor is unreachable by it.
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root
  // [{id, code, name, state, version, family, reason, act}]
  // A row with a reason is greyed; a row whose reason still
  // carries an act (Install / Update, derived by the fleet
  // machinery) stays pickable — the pick IS the founder's
  // tap for that act (the select-to-act law, carried from
  // the shipped container) — and fires actPicked. A row
  // with a reason and no act (a carrier, a package route)
  // is inert, its reason on its face.
  property var surfaces: []
  property string displayedId: "board"
  signal actPicked(string id)
  // the frame clamps the layer to the body region;
  // inside the cap the list scrolls in its Flickable.
  property int maxHeight: 560
  signal picked(string id)

  width: 348
  height: Math.min(52 + rowsCol.implicitHeight + 14, maxHeight)
  color: LcarsHex.panelHi
  border.width: 1
  border.color: LcarsHex.rule

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 8
    spacing: 6

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Text {
        text: "SURFACES"
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        font.bold: true
        font.letterSpacing: 1.6
      }
      Item { Layout.fillWidth: true }
      Text {
        text: "admission: registry-resolved"
        color: Qt.darker(LcarsHex.ink, 1.8)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.microPx
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: rowsCol.implicitHeight
      clip: true
      ColumnLayout {
        id: rowsCol
        width: parent.width
        spacing: 4

        // HOME — the board is a row like any other.
        Rectangle {
          Layout.fillWidth: true
          Layout.preferredHeight: 40
          color: "transparent"
          border.width: 1
          border.color: root.displayedId === "board"
            ? LcarsHex.gold : LcarsHex.rule
          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8
            HexTile { size: 22; fill: LcarsHex.rust; code: "BD"
                      Layout.alignment: Qt.AlignVCenter }
            Text {
              Layout.fillWidth: true
              text: "Board"
              color: LcarsHex.ink
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.bodyPx
              font.bold: true
            }
            Text {
              text: "HOME"
              color: Qt.darker(LcarsHex.ink, 1.7)
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.microPx
              font.letterSpacing: 0.8
            }
          }
          MouseArea {
            anchors.fill: parent
            onClicked: root.picked("board")
          }
        }

        Repeater {
          model: root.surfaces
          delegate: Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: modelData.reason ? 62 : 40
            color: "transparent"
            border.width: 1
            border.color: modelData.id === root.displayedId
              ? LcarsHex.gold : LcarsHex.rule
            opacity: modelData.reason ? 0.75 : 1.0
            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 8
              anchors.rightMargin: 8
              spacing: 8
              HexTile {
                size: 22
                fill: modelData.reason
                  ? LcarsHex.disabledFill : modelData.family
                code: modelData.code
                Layout.alignment: Qt.AlignVCenter
              }
              ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                RowLayout {
                  spacing: 6
                  Text {
                    text: modelData.name
                    color: modelData.reason
                      ? LcarsHex.disabledText : LcarsHex.ink
                    font.family: LcarsHex.family
                    font.pixelSize: LcarsHex.bodyPx
                    font.bold: true
                  }
                  Text {
                    text: modelData.version || ""
                    color: Qt.darker(LcarsHex.ink, 1.8)
                    font.family: LcarsHex.family
                    font.pixelSize: LcarsHex.microPx
                  }
                }
                Text {
                  visible: !!modelData.reason
                  text: modelData.reason || ""
                  color: LcarsHex.peach
                  font.family: LcarsHex.family
                  font.pixelSize: LcarsHex.microPx
                  wrapMode: Text.Wrap
                  Layout.fillWidth: true
                }
              }
              Text {
                text: modelData.state
                color: modelData.reason
                  ? LcarsHex.gradeAbsent : LcarsHex.gradeOk
                font.family: LcarsHex.family
                font.pixelSize: LcarsHex.microPx
                font.capitalization: Font.AllUppercase
              }
              Text {
                visible: !!modelData.act
                text: modelData.act || ""
                color: LcarsHex.peach
                font.family: LcarsHex.family
                font.pixelSize: LcarsHex.microPx
                font.bold: true
                font.capitalization: Font.AllUppercase
              }
            }
            MouseArea {
              anchors.fill: parent
              enabled: !modelData.reason || !!modelData.act
              onClicked: {
                if (modelData.reason && modelData.act)
                  root.actPicked(modelData.id)
                else root.picked(modelData.id)
              }
            }
          }
        }
      }
    }
  }
}
