// FileCard — a file-form widget (§11 W10) on the board:
// the HexCard frame (family strip, source foot) with the
// widget's own face hosted inside through WidgetFile —
// the portable subset face (title / detail) the contract
// defines, the center superset injected by the panel.
// A broken or nonconforming file renders its error on
// its own card, never a blank (W14). Left clicks fall
// through to the hosted widget's own title click; the
// card's MouseArea takes right clicks only, for the
// card menu.
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: root
  // {id, file, path, url, owner, missing}
  property var widgetFile: null
  property var center: null
  property color family: LcarsHex.rust
  property bool tall: false
  property bool hover: false

  signal menuRequested(real x, real y)

  width: 264
  height: tall ? 232 : 132
  color: LcarsHex.panel
  border.width: 1
  border.color: hover ? family : LcarsHex.rule

  Rectangle {
    width: 6
    height: parent.height
    color: root.family
  }

  WidgetFile {
    id: host
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.bottom: foot.top
    anchors.leftMargin: 16
    anchors.rightMargin: 10
    anchors.topMargin: 9
    filePath: root.widgetFile ? String(root.widgetFile.path || "") : ""
    fileUrl: root.widgetFile ? String(root.widgetFile.url || "") : ""
    center: root.center
  }

  Text {
    id: foot
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.leftMargin: 16
    anchors.rightMargin: 10
    anchors.bottomMargin: 8
    text: root.widgetFile
      ? (String(root.widgetFile.file || "").indexOf("/") >= 0
         ? String(root.widgetFile.file || "")
         : "widgets/" + String(root.widgetFile.file || ""))
      : ""
    color: Qt.darker(LcarsHex.ink, 2.1)
    font.family: LcarsHex.family
    font.pixelSize: LcarsHex.microPx - 1
    elide: Text.ElideRight
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.RightButton
    hoverEnabled: true
    onEntered: root.hover = true
    onExited: root.hover = false
    onClicked: (mouse) => root.menuRequested(mouse.x, mouse.y)
  }
}
