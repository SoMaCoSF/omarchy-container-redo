// SeatRail — the seat row as an LCARS rail: the elbow
// cap turns down from the header band, the seats ride
// the bar as family blocks (the active seat is the gold
// block), and the notice runs along the bar as its text
// extension. Chords do not move (STG3 carried over).
import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root
  // [{id, label, block}] in declared order.
  property var seats: []
  property string activeId: ""
  property string notice: ""
  signal seatPicked(string id)
  spacing: 8

  RailCap {
    Layout.alignment: Qt.AlignBottom
    fill: LcarsHex.rust
  }
  Repeater {
    model: root.seats
    delegate: WedgeButton {
      Layout.alignment: Qt.AlignBottom
      label: modelData.label
      block: modelData.block
      active: modelData.id === root.activeId
      onClicked: root.seatPicked(modelData.id)
    }
  }
  Text {
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignBottom
    Layout.maximumHeight: 40
    visible: root.notice !== ""
    text: root.notice
    color: LcarsHex.peach
    font.family: LcarsHex.family
    font.pixelSize: LcarsHex.captionPx
    wrapMode: Text.Wrap
    elide: Text.ElideRight
    verticalAlignment: Text.AlignBottom
    padding: 0
    bottomPadding: 5
  }
}
