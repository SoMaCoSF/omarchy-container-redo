// KeysLayer — the keyboard reference as an IN-LAYOUT
// layer in the body region (SOM-DOC-11066 §1.4: overlays
// are panels in the layout, never stock popups — the
// shipped panel's keys Popup is the one surface the redo
// re-homes). The rows are the surface's OWN declared
// chords (its registration keymap, read by the probe)
// plus the container's global set; a chord a surface
// does not declare is not invented here. Keys are data:
// a surface with no keymap shows the empty state, and
// the layer's own chord (Ctrl+/) dismisses it.
import QtQuick
import QtQuick.Layouts

Item {
  id: root
  visible: false

  // [{chord, action, gloss}] — the displayed surface's
  // declared chords, then the container's global set.
  property var surfaceKeys: []
  property var globalKeys: []
  property string surfaceName: ""
  property string problems: ""

  signal dismissed()

  function open() { visible = true }
  function dismiss() {
    if (!visible) return false
    visible = false
    dismissed()
    return true
  }

  Rectangle {
    anchors.fill: parent
    color: "#000000"
    opacity: 0.45
    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }
  }

  Rectangle {
    id: sheet
    width: Math.min(520, root.width - 32)
    height: Math.min(col.implicitHeight + 28,
                     root.height - 32)
    x: 16
    y: 16
    color: LcarsHex.panel
    border.width: 1
    border.color: LcarsHex.rule

    ColumnLayout {
      id: col
      anchors.fill: parent
      anchors.margins: 14
      spacing: 8

      Text {
        text: "KEYS — " + (root.surfaceName !== ""
          ? root.surfaceName.toUpperCase() : "THE CONTAINER")
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        font.bold: true
        font.capitalization: Font.AllUppercase
      }

      Text {
        Layout.fillWidth: true
        visible: root.surfaceKeys.length === 0
        text: "This surface declares no chords of its own; "
          + "the container's set below still holds."
        color: Qt.darker(LcarsHex.ink, 1.6)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: Text.Wrap
      }

      Repeater {
        model: root.surfaceKeys
        delegate: RowLayout {
          Layout.fillWidth: true
          spacing: 10
          Text {
            text: String(modelData.chord || modelData.key || "")
            color: LcarsHex.peach
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            font.bold: true
            Layout.preferredWidth: 170
          }
          Text {
            Layout.fillWidth: true
            text: String(modelData.gloss || modelData.action || "")
            color: LcarsHex.ink
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: Text.Wrap
          }
        }
      }

      Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: LcarsHex.rule
        visible: root.globalKeys.length > 0
      }

      Text {
        visible: root.globalKeys.length > 0
        text: "THE CONTAINER, EVERYWHERE"
        color: Qt.darker(LcarsHex.ink, 1.6)
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.microPx
        font.capitalization: Font.AllUppercase
      }

      Repeater {
        model: root.globalKeys
        delegate: RowLayout {
          Layout.fillWidth: true
          spacing: 10
          Text {
            text: String(modelData.chord || modelData.key || "")
            color: LcarsHex.peach
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            font.bold: true
            Layout.preferredWidth: 170
          }
          Text {
            Layout.fillWidth: true
            text: String(modelData.gloss || modelData.action || "")
            color: LcarsHex.ink
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: Text.Wrap
          }
        }
      }

      Text {
        Layout.fillWidth: true
        visible: root.problems !== ""
        text: root.problems
        color: "#c0392b"
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: Text.Wrap
      }
    }
  }
}
