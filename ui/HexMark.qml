// HexMark — the container's hex mark, the shipped
// element (Panel.qml hexMark) carried into the grammar
// unchanged in kind: a pointy-top hexagon outline, gold
// stroke ONLY when an instance is live.
import QtQuick

Canvas {
  id: root
  width: 22
  height: 22
  property bool live: false
  onLiveChanged: requestPaint()
  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var cx = width / 2, cy = height / 2
    var r = Math.min(width, height) / 2 - 1
    ctx.beginPath()
    for (var i = 0; i < 6; i++) {
      var a = Math.PI / 3 * i - Math.PI / 2
      var x = cx + r * Math.cos(a), y = cy + r * Math.sin(a)
      if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
    }
    ctx.closePath()
    ctx.lineWidth = 2
    ctx.strokeStyle = live ? LcarsHex.gold
      : Qt.darker(LcarsHex.ink, 1.4)
    ctx.stroke()
  }
}
