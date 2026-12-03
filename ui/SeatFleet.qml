// SeatFleet — the fleet's rows with their acts (the
// shipped Fleet seat's body, carried into the redo
// frame). Each act is the fleet CLI's own verb for that
// row, run on the operator's click; the panel installs
// nothing on its own initiative. Greyed rows carry their
// reason, and their act when the machinery derives one
// (the select-to-act law).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
  id: root
  contentWidth: width
  contentHeight: fleetCol.implicitHeight
  clip: true
  ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

  property var panel: null
  readonly property var probe: panel ? panel.probe : null

  ColumnLayout {
    id: fleetCol
    width: parent.width
    spacing: 8

    TextEdit {
      Layout.fillWidth: true
      text: "Every row is the fleet index graded against "
        + "this box: what is installed, what is current, "
        + "what cannot be admitted and why. Acts ride the "
        + "fleet CLI — the same verbs the terminal runs; "
        + "this seat is a face on them, not a second "
        + "implementation."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.probe ? root.probe.fleet : []
      delegate: Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: fleetRow.implicitHeight + 14
        color: "transparent"
        border.width: 1
        border.color: LcarsHex.rule
        opacity: (modelData.state === "installed-unregistered"
                  || modelData.state === "not-installed"
                  || modelData.state === "package-route")
          ? 0.75 : 1.0

        ColumnLayout {
          id: fleetRow
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: 7
          spacing: 3

          RowLayout {
            Layout.fillWidth: true
            spacing: 8
            TextEdit {
              Layout.fillWidth: true
              text: String(modelData.name || modelData.panelId || "")
                + " · " + String(modelData.state || "")
                + (modelData.installedVersion
                   ? " · installed "
                     + String(modelData.installedVersion) : "")
                + (modelData.indexVersion
                   ? " · index " + String(modelData.indexVersion)
                   : "")
              readOnly: true
              selectByMouse: true
              color: LcarsHex.ink
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.bodyPx
              wrapMode: TextEdit.Wrap
            }
            WedgeButton {
              visible: !!modelData.action
              label: String(modelData.actionLabel || "Act")
              block: LcarsHex.peach
              onClicked: root.panel.fleetRowAct(modelData)
            }
          }
          TextEdit {
            Layout.fillWidth: true
            visible: !!modelData.reason
            text: String(modelData.reason || "")
            readOnly: true
            selectByMouse: true
            color: Qt.darker(LcarsHex.ink, 1.6)
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: TextEdit.Wrap
          }
        }
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.panel
        && root.panel.fleetIndexStaleText !== ""
      text: root.panel ? root.panel.fleetIndexStaleText : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.peach
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }
  }
}
