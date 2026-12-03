// StubContent — a fixture surface's content component
// for the render scenes: stands in for a hosted
// surface's own Content so the hosted shots grade the
// FRAME (identity line, hosting region, artifact door),
// not a fixture surface's internals. The live-probe
// shots carry a real surface's content.
import QtQuick

Rectangle {
  color: "#10141a"
  property var containerContext: null

  Column {
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.margins: 18
    spacing: 8
    Text {
      text: "CONVERSATION — the thread seat"
      color: "#c8cdd4"
      font.family: "DejaVu Sans Mono"
      font.pixelSize: 15
      font.bold: true
    }
    Text {
      text: "the hosted surface's own component, in its "
        + "own tree and its own theme — the frame hosts, "
        + "it does not restyle"
      color: "#7d8590"
      font.family: "DejaVu Sans Mono"
      font.pixelSize: 12
    }
    Text {
      text: "session "
        + (containerContext
           ? String(containerContext.sessionUuid || "")
           : "—")
      color: "#7d8590"
      font.family: "DejaVu Sans Mono"
      font.pixelSize: 12
    }
  }
}
