// Ghost Catalog: SOM-DOC-11066 | somacomarchy.container-redo | SoMaCoSF
//
// Panel.qml — the STABLE LOADER. This file is the panel's
// entry point and it is deliberately almost empty: a window,
// a FileView on build/current.json, and a Loader that follows
// the pointer to the versioned UI (build/ui-<version>/
// RedoPanel.qml).
//
// Why (SOM-DOC-11067, capability 6 — the versioned-QML
// loader harvested from TechLuddite/Bugs): the shell keeps
// compiled QML per file path for its whole run, so an update
// that rewrites the same paths leaves the running shell
// serving the OLD build while every file-level verdict
// truthfully reports the new one. A new version staged at a
// new path is a fresh compile. The loader's own content
// never changes across versions, so the path the shell has
// cached for THIS file only ever holds this loader.
//
// Keep this file unchanged across updates: a change here is
// the one change that still needs a shell restart, and the
// update verdict says so when it happens. Without a readable
// current.json (a source checkout, a damaged build/), the
// loader falls back to the ui/ source directory; if a staged
// path fails to load, it falls back the same way, once.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import "ui" as Ui

Item {
  id: root

  // Host-injected by the panel Loader (shell.pluginShellFor
  // facade): summon/hide/toggle scoped to this plugin.
  property var shell: null
  property bool closingFromHost: false
  readonly property bool opened: window.visible

  readonly property string pluginDir: {
    var url = String(Qt.resolvedUrl("."))
    return url.replace(/^file:\/\//, "")
  }
  readonly property string buildRoot: pluginDir + "build/"

  // The staged UI directory's name ("ui-0.1.0"), read from
  // build/current.json; "" until the pointer lands.
  property string uiDirName: ""
  property bool fellBack: false
  property string pendingPayload: ""

  readonly property string uiSource: fellBack || uiDirName === ""
    ? pluginDir + "ui/RedoPanel.qml"
    : buildRoot + uiDirName + "/RedoPanel.qml"

  FileView {
    path: root.buildRoot + "current.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        var value = JSON.parse(text())
        if (value && typeof value.ui === "string"
            && value.ui !== "")
          root.uiDirName = value.ui
      } catch (e) {}
    }
    onLoadFailed: root.uiDirName = ""
  }

  function open(payloadJson) {
    window.visible = true
    if (uiLoader.item && typeof uiLoader.item.handleOpen
        === "function")
      uiLoader.item.handleOpen(payloadJson || "")
    else
      root.pendingPayload = payloadJson || ""
  }

  function close() {
    closingFromHost = true
    window.visible = false
    closingFromHost = false
  }

  function requestClose() {
    if (shell && typeof shell.hide === "function")
      shell.hide("somacomarchy.container-redo")
    else window.visible = false
  }

  onShellChanged: {
    if (uiLoader.item && "shell" in uiLoader.item)
      uiLoader.item.shell = root.shell
  }

  FloatingWindow {
    id: window
    title: "Container Redo"
    color: Ui.LcarsHex.bg
    implicitWidth: Math.min(1200,
      Screen.width > 0 ? Screen.width - 40 : 1200)
    implicitHeight: Math.min(900,
      Screen.height > 0 ? Screen.height - 60 : 900)
    visible: false

    onVisibleChanged: {
      if (!visible && !root.closingFromHost) root.requestClose()
    }

    Loader {
      id: uiLoader
      anchors.fill: parent
      source: root.uiSource
      onLoaded: {
        if (!item) return
        if ("pluginRoot" in item) item.pluginRoot = root.pluginDir
        if ("shell" in item) item.shell = root.shell
        if ("windowVisible" in item)
          item.windowVisible = Qt.binding(function () {
            return window.visible
          })
        if (root.pendingPayload !== ""
            && typeof item.handleOpen === "function") {
          item.handleOpen(root.pendingPayload)
          root.pendingPayload = ""
        }
      }
      onStatusChanged: {
        // A staged path that fails to load falls back to the
        // ui/ source, once — a damaged build/ must not leave
        // the front door blank.
        if (status === Loader.Error && !root.fellBack
            && root.uiDirName !== "")
          root.fellBack = true
      }
    }
  }
}
