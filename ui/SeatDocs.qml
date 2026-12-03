// SeatDocs — the panel's own documents, read inside
// the panel (the shipped Docs seat's body, carried into
// the redo frame). The list is the whitelist the docs
// verb serves — README.md and BUILD.md from this tree,
// nothing else; a document is read, never edited here.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
  id: root
  contentWidth: width
  contentHeight: docsCol.implicitHeight
  clip: true
  ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

  property var panel: null

  ColumnLayout {
    id: docsCol
    width: parent.width
    spacing: 8

    TextEdit {
      Layout.fillWidth: true
      text: "This panel's own documents — the README (what "
        + "it is) and the BUILD record (what was built, "
        + "against which spec, with the divergences "
        + "named). Served by the docs verb from a fixed "
        + "whitelist; the panel reads, it does not edit."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    RowLayout {
      spacing: 8
      Repeater {
        model: root.panel ? root.panel.docsList : []
        delegate: WedgeButton {
          label: String(modelData)
          block: root.panel
            && root.panel.docsName === String(modelData)
            ? LcarsHex.rust : LcarsHex.steel
          onClicked: root.panel.readDoc(String(modelData))
        }
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.panel && root.panel.docsNotice !== ""
      text: root.panel ? root.panel.docsNotice : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.peach
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    TextEdit {
      Layout.fillWidth: true
      text: root.panel ? root.panel.docsText : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.NoWrap
    }
  }
}
