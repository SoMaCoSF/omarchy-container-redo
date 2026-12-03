// SeatSettings — the container's declared settings
// (the shipped Settings seat's body, carried into the
// redo frame, plus the redo's own font scale): every
// field is one of the settings the machinery reads —
// capture kind and directories for the capture verb,
// the export directory artifacts land in, and the font
// scale the frame menu cycles. Nothing here edits a
// file the panel was not handed; every field writes
// through container-state set.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
  id: root
  contentWidth: width
  contentHeight: settingsCol.implicitHeight
  clip: true
  ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

  property var panel: null

  ColumnLayout {
    id: settingsCol
    width: parent.width
    spacing: 10

    TextEdit {
      Layout.fillWidth: true
      text: "Settings the machinery actually reads. A "
        + "blank directory field means the state "
        + "directory's default — stated per field, never "
        + "assumed."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Text {
        text: "Capture kind"
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        Layout.preferredWidth: 130
      }
      WedgeButton {
        label: (root.panel ? root.panel.captureKind : "fullscreen")
          + "  (cycle)"
        block: LcarsHex.steel
        onClicked: root.panel.cycleCaptureKind()
      }
      Text {
        text: "fullscreen / region — what Ctrl+Alt+C grabs"
        color: Qt.darker(LcarsHex.ink, 1.6)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Text {
        text: "Font scale"
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        Layout.preferredWidth: 130
      }
      WedgeButton {
        label: (root.panel
                ? root.panel.fontScale.toFixed(2) : "1.00")
          + "  (cycle)"
        block: LcarsHex.steel
        onClicked: root.panel.cycleFontScale()
      }
      Text {
        text: "0.90 / 1.00 / 1.10 / 1.25 — the frame's one "
          + "type variable; every size derives from it"
        color: Qt.darker(LcarsHex.ink, 1.6)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Text {
        text: "Capture directory"
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        Layout.preferredWidth: 130
      }
      TextField {
        id: captureDirField
        Layout.fillWidth: true
        text: root.panel ? root.panel.captureDir : ""
        placeholderText: "blank = <state>/captures"
        onEditingFinished: root.panel.saveSetting(
          "captureDir", text)
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      Text {
        text: "Export directory"
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.bodyPx
        Layout.preferredWidth: 130
      }
      TextField {
        id: exportDirField
        Layout.fillWidth: true
        text: root.panel ? root.panel.exportDir : ""
        placeholderText: "blank = <state>/exports"
        onEditingFinished: root.panel.saveSetting(
          "exportDir", text)
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.panel && root.panel.settingsNotice !== ""
      text: root.panel ? root.panel.settingsNotice : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.peach
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }
  }
}
