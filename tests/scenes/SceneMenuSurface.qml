import QtQuick
import QtQuick.Window
import "../../ui" as Ui
import "fixture.js" as Fixture

Window {
  id: win
  title: "Container"
  width: 1280
  height: 960
  visible: true
  color: "#0b0e0d"

  readonly property string treeRoot: {
    var url = String(Qt.resolvedUrl("."))
    return url.replace(/^file:\/\//, "")
      .replace(/tests\/scenes\/$/, "")
  }

  property string driveView: "board"
  property string driveOverlay: "surface-menu"
  property bool useHosted: false

  function open(payload) {
    if (driveView !== "") panel.showView(driveView)
    if (driveOverlay === "switcher")
      overlayTimer.mode = "switcher"
    else if (driveOverlay === "frame-menu")
      overlayTimer.mode = "frame-menu"
    else if (driveOverlay === "card-menu")
      overlayTimer.mode = "card-menu"
    else if (driveOverlay === "surface-menu")
      overlayTimer.mode = "surface-menu"
    if (overlayTimer.mode !== "") overlayTimer.start()
  }

  function showSeat(name) { panel.showView(name) }

  Timer {
    id: overlayTimer
    interval: 120
    property string mode: ""
    onTriggered: {
      if (mode === "switcher") panel.openSwitcher()
      else if (mode === "frame-menu") panel.sceneFrameMenu()
      else if (mode === "card-menu") panel.sceneCardMenu()
      else if (mode === "surface-menu")
        panel.sceneSurfaceMenu()
    }
  }

  Ui.RedoPanel {
    id: panel
    anchors.fill: parent
    fixtureStatus: win.useHosted
      ? Fixture.statusHosted(win.treeRoot)
      : Fixture.statusBoard(win.treeRoot)
  }
}
