// Ghost Catalog: SOM-DOC-11066 | somacomarchy.container-redo | SoMaCoSF
//
// RedoPanel — the container rebuilt to the LCARS-HEX
// frame (SOM-DOC-11066, consuming the SOM-DOC-11065
// direction). The FUNCTIONAL machinery is the shipped
// container's, carried entire: admission, true content
// hosting with the containerContext, the artifact door,
// the conversation box, the update contract, the session
// timeline, the fleet acts, the capability registry —
// every verb below is the same bin/ verb the shipped
// panel runs, over the same probe truth. What the redo
// changes is the FRAME and the home:
//
//   - BOARD-FIRST: the home view is the widget board
//     (the shipped panel opened on its Fleet seat; the
//     redo's founder order is board-first, and the fleet
//     rows live on the board as doors and cards).
//   - The frame is the kit's, verbatim in structure:
//     Close anchored to the frame's top-right corner in
//     NO layout; the DataBand the only flexible element
//     of the top bar; the seat rail a fixed left column;
//     every overlay (menus, the switcher, the keys
//     layer) a panel inside the BODY region — no stock
//     Popup or ComboBox anywhere in the frame.
//   - The versioned loader: this file is served by the
//     stable Panel.qml from build/ui-<version>/ (the
//     SOM-DOC-11067 capability-6 shape), so an update is
//     a new QML path and the running shell never serves
//     a stale build of this frame.
//
// Hosted content renders in ITS tree's own theme — the
// frame never reaches inside it (the shipped law,
// unchanged).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Rectangle {
  id: root
  color: LcarsHex.bg
  focus: true

  // Set by the stable loader (Panel.qml). pluginRoot is
  // the tree root (where bin/ lives); shell is the host
  // facade; windowVisible feeds the center's `opened`.
  property string pluginRoot: ""
  property var shell: null
  property bool windowVisible: true
  // Fixture seam (renders, the load gate): a probe status
  // served without any process.
  property var fixtureStatus: null

  readonly property string pluginDir: {
    if (pluginRoot !== "") return pluginRoot
    var url = String(Qt.resolvedUrl("."))
    return url.replace(/^file:\/\//, "").replace(/ui\/$/, "")
  }
  readonly property string binDir: pluginDir + "bin/"
  readonly property string admitPath: binDir + "container-admit"
  readonly property string statePath: binDir + "container-state"
  readonly property string receiptPath: binDir + "container-receipt"
  readonly property string fleetPath: binDir + "container-fleet"
  readonly property string capturePath: binDir + "container-capture"
  readonly property string artifactsPath: binDir + "container-artifacts"
  readonly property string updateCheckPath: binDir + "container-update-check"
  readonly property string updatePath: binDir + "container-update"
  readonly property string docsPath: binDir + "container-docs"
  readonly property string capabilityPath: binDir + "container-capability"

  property string notice: ""

  Probe {
    id: probe
    rootDir: root.pluginDir
    statusOverride: root.fixtureStatus
    intervalSec: 15
  }

  // ---- views ----
  // "board" (the home: the widget board), "content" (the
  // displayed instance's component plus its artifact
  // door), "state", "fleet", "settings", "docs" — the
  // shipped seats, with the board added as the home the
  // redo is ordered around.
  property string view: "board"

  function showView(name) {
    view = name
    if (name === "state" && !updateCheck) runUpdateCheck()
    else if (name === "fleet") probe.refresh()
    else if (name === "docs" && docsList.length === 0)
      loadDocs()
  }

  // The seat chords' canonical order (container.selectSeat,
  // SOM-DOC-11058): Content, State, Fleet, Settings, Docs.
  function showSeat(name) { showView(name) }

  function handleOpen(payloadJson) {
    // Board-first: every summon lands on the board (the
    // redo's founding order). Instance display is an
    // in-panel act, as it was in the shipped panel.
    view = "board"
    probe.refresh()
  }

  function requestClose() {
    if (shell && typeof shell.hide === "function")
      shell.hide("somacomarchy.container-redo")
    else closeRequested()
  }
  signal closeRequested()

  // ---- the displayed instance and its surface ----
  readonly property var displayed: probe.displayed
  readonly property var displayedSurface: probe.surfaceOf(displayed)
  readonly property string displayedPanelId: displayed
    ? String(displayed.panelId || "") : ""
  readonly property string displayedSession: displayed
    ? String(displayed.sessionUuid || "") : ""
  readonly property string sessionShort: displayedSession
    ? displayedSession.substring(0, 8) + "…" : "—"
  readonly property bool hosted: displayed !== null
    && displayed !== undefined

  // ---- family hues and codes (the kit's grammar) ----
  function familyFor(surfaceId) {
    var table = {
      "container": LcarsHex.slate,
      "container-redo": LcarsHex.slate,
      "conversation": LcarsHex.steel,
      "tessera": LcarsHex.steel,
      "forma": LcarsHex.sage,
      "manager": LcarsHex.lavender,
      "mem": LcarsHex.lavender,
      "preflight": LcarsHex.peach,
      "removeyourdata": LcarsHex.rust,
      "widgets": LcarsHex.rust
    }
    if (table[surfaceId]) return table[surfaceId]
    var hues = [LcarsHex.steel, LcarsHex.sage,
                LcarsHex.lavender, LcarsHex.peach,
                LcarsHex.rust]
    var h = 0
    var s = String(surfaceId || "")
    for (var i = 0; i < s.length; i++)
      h = (h * 31 + s.charCodeAt(i)) % 997
    return hues[h % hues.length]
  }

  function codeFor(name) {
    var words = String(name || "?").split(/[\s\-]+/)
    if (words.length > 1 && words[1].length > 0)
      return (words[0].charAt(0) + words[1].charAt(0)).toUpperCase()
    return String(name || "?").substring(0, 2).toUpperCase()
  }

  readonly property var globalKeyRows: probe.status
    && probe.status.keys && Array.isArray(probe.status.keys.global)
    ? probe.status.keys.global : []
  readonly property string fleetIndexStaleText: {
    var fi = probe.fleetIndex
    if (!fi || !fi.stale) return ""
    return "Index — STALE: these rows grade against "
      + (fi.source === "cache"
         ? "the cached index from "
           + String(fi.fetchedAt || "an earlier fetch")
         : "the shipped snapshot in this tree")
      + (fi.reason ? " (" + String(fi.reason) + ")" : "")
      + ". Versions may understate what the index repo "
      + "now serves."
  }

  // ---- the board's models ----
  // Tiles: every registered surface (admitted or not),
  // then fleet rows with no registration (greyed, reason
  // on the face).
  readonly property var tiles: {
    var out = []
    var covered = {}
    var i, s
    for (i = 0; i < probe.surfaces.length; i++) {
      s = probe.surfaces[i]
      covered[String(s.surface)] = true
      var inst = null
      for (var j = 0; j < probe.instances.length; j++)
        if (probe.instances[j].surface === s.surface
            && probe.instances[j].state === "open") {
          inst = probe.instances[j]; break
        }
      out.push({
        surface: String(s.surface),
        panelId: String(s.panelId || ""),
        name: String(s.displayName || s.surface),
        code: codeFor(s.displayName || s.surface),
        version: fleetVersionFor(String(s.panelId || "")),
        state: inst ? "admitted" : "registered",
        family: familyFor(String(s.surface)),
        displayed: !!displayed
          && String(displayed.surface) === String(s.surface),
        grey: false, reason: "",
        hasInstance: !!inst,
        instanceId: inst ? String(inst.instanceId) : "",
        widgets: s.widgets || [],
        widgetFiles: s.widgetFiles || []
      })
    }
    for (i = 0; i < probe.fleet.length; i++) {
      var row = probe.fleet[i]
      var pid = String(row.panelId || "")
      var sid = pid.replace(/^somacomarchy\./, "")
      if (covered[sid] || row.state === "host") continue
      out.push({
        surface: sid, panelId: pid,
        name: String(row.name || pid),
        code: codeFor(row.name || pid),
        version: String(row.indexVersion
                        || row.installedVersion || ""),
        state: String(row.state || ""),
        family: familyFor(sid),
        displayed: false, grey: true,
        reason: String(row.reason || ""),
        hasInstance: false, instanceId: "",
        widgets: [], widgetFiles: [],
        action: row.action || null,
        actionLabel: String(row.actionLabel || "")
      })
    }
    return out
  }

  function fleetVersionFor(panelId) {
    for (var i = 0; i < probe.fleet.length; i++)
      if (String(probe.fleet[i].panelId || "") === panelId)
        return String(probe.fleet[i].indexVersion
                      || probe.fleet[i].installedVersion || "")
    return ""
  }

  function instanceOfSurface(surfaceId) {
    for (var i = 0; i < probe.instances.length; i++)
      if (probe.instances[i].surface === surfaceId
          && probe.instances[i].state === "open")
        return probe.instances[i]
    return null
  }

  function tileOfSurface(surfaceId) {
    for (var i = 0; i < tiles.length; i++)
      if (tiles[i].surface === surfaceId) return tiles[i]
    return null
  }

  // ---- the switcher's rows (kit-shaped) ----
  // Board first (the home row), then surfaces — open,
  // registered, greyed-with-reason in fleet order. A
  // greyed row carrying a fleet act (Install / Update)
  // stays pickable: the pick is the founder's tap for
  // that act (the select-to-act law).
  // The layer carries its own Board row (HOME — the
  // board is a row like any other); these are the
  // surface rows only.
  readonly property var switcherRows: {
    var out = []
    var i
    for (i = 0; i < tiles.length; i++) {
      var t = tiles[i]
      out.push({id: t.surface, code: t.code, name: t.name,
                state: t.state, version: t.version,
                family: t.family, reason: t.reason,
                act: t.grey && t.action
                  ? String(t.actionLabel || "Act") : ""})
    }
    return out
  }
  readonly property string switcherDisplayedId: displayed
    ? String(displayed.surface) : "board"

  // The legacy target list the chords ride (positions
  // are the switcher's open-instance order, unchanged).
  readonly property var switcherTargets: {
    var out = []
    var i, s
    for (i = 0; i < probe.openInstances.length; i++)
      out.push({kind: "instance",
                id: probe.openInstances[i].instanceId,
                label: String(probe.openInstances[i].displayName
                              || probe.openInstances[i].surface)})
    for (s = 0; s < probe.surfaces.length; s++) {
      var has = false
      for (i = 0; i < probe.openInstances.length; i++)
        if (probe.openInstances[i].surface
            === probe.surfaces[s].surface) has = true
      if (!has)
        out.push({kind: "admit", surface: probe.surfaces[s].surface,
                  label: "+ " + String(probe.surfaces[s].displayName
                                       || probe.surfaces[s].surface)})
    }
    for (i = 0; i < probe.fleet.length; i++) {
      var row = probe.fleet[i]
      if (row.state === "installed-unregistered"
          || row.state === "not-installed")
        out.push({kind: "fleet-act", grey: true,
                  panelId: String(row.panelId),
                  label: String(row.name || row.panelId || "")})
      else if (row.state === "package-route")
        out.push({kind: "package", grey: true,
                  panelId: String(row.panelId),
                  label: String(row.name || row.panelId || "")})
    }
    return out
  }

  // ---- the band ----
  // The DataBand carries the strip's readings (the
  // shipped §11 model, unchanged): the fleet readings
  // first, then the displayed surface's, minus the
  // readings a file widget carries (the dedupe law — a
  // carried reading renders on the file's face only).
  // The band is the top bar's only flexible element:
  // readings that exceed its bound clip at its edge.
  readonly property var bandChips: {
    var out = []
    var i, rows
    rows = probe.fleetWidgets || []
    for (i = 0; i < rows.length; i++)
      if (!rows[i].replacedBy)
        out.push({value: String(rows[i].text || ""),
                  gloss: String(rows[i].gloss || ""),
                  grade: String(rows[i].grade || "unknown"),
                  points: rows[i].type === "series"
                    ? (rows[i].points || null) : null})
    if (displayedSurface) {
      rows = displayedSurface.widgets || []
      for (i = 0; i < rows.length; i++)
        if (!rows[i].replacedBy)
          out.push({value: String(rows[i].text || ""),
                    gloss: String(rows[i].gloss || ""),
                    grade: String(rows[i].grade || "unknown"),
                    points: rows[i].type === "series"
                      ? (rows[i].points || null) : null})
    }
    return out
  }

  // ---- the center (W11/W12), colors in the frame's
  // palette: a hosted widget file reads the bare
  // identifier `center`; the portable subset is exact,
  // the additive fields are ours and named so in the
  // shipped record.
  readonly property var allReadings: {
    var out = []
    var fleet = probe.fleetWidgets || []
    var i
    for (i = 0; i < fleet.length; i++) out.push(fleet[i])
    for (i = 0; i < probe.surfaces.length; i++) {
      var ws = probe.surfaces[i].widgets || []
      for (var j = 0; j < ws.length; j++) out.push(ws[j])
    }
    return out
  }
  readonly property var widgetReadings: {
    var map = {}
    for (var i = 0; i < allReadings.length; i++)
      map[allReadings[i].id] = allReadings[i]
    return map
  }

  property QtObject widgetCenter: QtObject {
    readonly property color foreground: LcarsHex.ink
    readonly property color accent: LcarsHex.gold
    readonly property string fontFamily: LcarsHex.family
    readonly property string textFamily: LcarsHex.family
    readonly property bool opened: root.windowVisible
    function openUrl(url) {
      if (/^https?:\/\//i.test(String(url)))
        Qt.openUrlExternally(url)
    }
    property bool carrying: false
    function close() {}
    readonly property var surface: root.displayedSurface
      ? {"panelId": root.displayedPanelId,
         "surface": String(root.displayedSurface.surface || ""),
         "displayName": String(
           root.displayedSurface.displayName || "")}
      : null
    readonly property string sessionUuid: root.displayedSession
    readonly property var readings: root.widgetReadings
  }

  // ---- content hosting ----
  property string contentError: ""
  property var artifacts: []
  property string artifactText: ""
  property string artifactName: ""
  property string artifactNotice: ""

  property string lastDisplayedId: ""
  // Set by the acts that mean "show me this" (a board
  // tile, a switcher pick): the next displayed change
  // lands on the Content view. A persisted displayed
  // instance at panel open does NOT set it — board-first
  // means the home is the board even with a session
  // already docked.
  property bool pendingShowContent: false
  onDisplayedChanged: {
    var id = displayed ? String(displayed.instanceId) : ""
    if (id === lastDisplayedId) return
    lastDisplayedId = id
    artifacts = []
    artifactText = ""
    artifactName = ""
    artifactNotice = ""
    contentError = ""
    if (displayed) {
      hostedBody.loadFor(id,
        String(displayedSurface ? displayedSurface.contentPath : ""))
      refreshArtifacts()
      if (pendingShowContent) {
        pendingShowContent = false
        view = "content"
      }
    }
  }

  function applyContentContext(item) {
    if (!item || !displayed || !displayedSurface) return
    contentError = ""
    if ("containerContext" in item) {
      // Every field reads from the displayed object
      // itself: this runs inside the displayed-change
      // cascade (a local component loads synchronously),
      // where the panel's derived bindings
      // (displayedSession, displayedPanelId) may not
      // have re-evaluated yet — same-object reads are
      // always consistent.
      item.containerContext = {
        surface: String(displayed.surface),
        panelId: String(displayed.panelId || ""),
        instanceId: String(displayed.instanceId),
        sessionUuid: String(displayed.sessionUuid || ""),
        pluginRoot: String(displayedSurface.root),
        capabilities: displayed.capabilities || []
      }
    }
  }

  function contentLoadFailed() {
    contentError = "the surface's content component failed "
      + "to load — its own tree carries the defect; the "
      + "container hosts, it does not repair"
  }

  // ---- conversation box state ----
  property var pendingAsk: null
  property string liveReply: ""
  property int askElapsed: 0
  readonly property string askPath: probe.conversation
    && probe.conversation.root
    ? String(probe.conversation.root) + "/bin/conversation-ask" : ""
  readonly property var boxThread: {
    var m = probe.thread.slice()
    if (pendingAsk) m.push(pendingAsk)
    return m
  }
  readonly property string dockLabel: displayed
    ? "CONVERSATION — "
      + String(displayedSurface
               ? (displayedSurface.displayName || displayed.surface)
               : displayed.surface).toUpperCase()
    : "CONVERSATION — BOARD"

  Timer {
    interval: 1000
    repeat: true
    running: root.pendingAsk !== null
    onTriggered: root.askElapsed = root.askElapsed + 1
  }

  // ---- state / settings / docs ----
  property var updateCheck: null
  property bool updateBusy: false
  property string updateVerdict: ""
  property var docsList: []
  property string docsName: ""
  property string docsText: ""
  property string docsNotice: ""
  property string sessionLookup: ""
  property var sessionResult: null
  property string captureKind: "fullscreen"
  property string captureDir: ""
  property string exportDir: ""
  property string settingsNotice: ""
  property real fontScale: 1.0
  property var hiddenCardList: []
  property bool settingsLoaded: false

  function applySettings() {
    if (settingsLoaded || !probe.settings) return
    settingsLoaded = true
    captureKind = String(probe.settings.captureKind || "fullscreen")
    captureDir = String(probe.settings.captureDir || "")
    exportDir = String(probe.settings.exportDir || "")
    var fs = parseFloat(String(probe.settings.fontScale || "1.0"))
    if (!isNaN(fs) && fs > 0) {
      fontScale = fs
      LcarsHex.fontScale = fs
    }
    var hc = String(probe.settings.hiddenCards || "")
    hiddenCardList = hc === "" ? [] : hc.split(",")
  }

  Connections {
    target: probe
    function onStatusChanged() { root.applySettings() }
  }

  function saveSetting(key, value) {
    settingProcess.command = [statePath, "set", key, String(value)]
    settingProcess.running = true
    settingsNotice = "saved " + key + " — the machinery "
      + "reads it on its next act"
  }

  function cycleCaptureKind() {
    var next = captureKind === "fullscreen" ? "region" : "fullscreen"
    captureKind = next
    saveSetting("captureKind", next)
  }

  function cycleFontScale() {
    var steps = [0.9, 1.0, 1.1, 1.25]
    var idx = 0
    for (var i = 0; i < steps.length; i++)
      if (Math.abs(steps[i] - fontScale) < 0.01) idx = i
    var next = steps[(idx + 1) % steps.length]
    fontScale = next
    LcarsHex.fontScale = next
    saveSetting("fontScale", String(next))
  }

  function hideCard(id) {
    if (hiddenCardList.indexOf(id) >= 0) return
    var next = hiddenCardList.slice()
    next.push(id)
    hiddenCardList = next
    saveSetting("hiddenCards", next.join(","))
  }

  function restoreAllCards() {
    hiddenCardList = []
    saveSetting("hiddenCards", "")
    notice = "all cards restored to the board"
  }

  // ---- capabilities (the registry the menus read) ----
  property var capabilities: []
  function refreshCapabilities() {
    capabilityListProcess.command = [capabilityPath, "list"]
    capabilityListProcess.running = true
  }
  function capabilitiesForWidget(widgetId) {
    var out = []
    for (var i = 0; i < capabilities.length; i++) {
      var acts = capabilities[i].actions || []
      for (var j = 0; j < acts.length; j++)
        if (String(acts[j].id) === widgetId) {
          out.push(capabilities[i]); break
        }
    }
    return out
  }
  function capabilitiesForSurface(surfaceId) {
    var out = []
    for (var i = 0; i < capabilities.length; i++)
      if (String(capabilities[i].surface || "") === surfaceId)
        out.push(capabilities[i])
    return out
  }
  function invokeCapability(cap) {
    var cmd = [capabilityPath, "invoke",
               String(cap.capabilityId), "--agent",
               "container-redo"]
    if (String(cap.effectiveClass || cap.approvalClass)
        === "gated")
      cmd.push("--human-present")
    invokeProcess.command = cmd
    invokeProcess.running = true
    notice = "invoking " + String(cap.title || cap.name || "")
      + " — the receipt lands in the log"
  }

  Component.onCompleted: {
    probe.refresh()
    refreshCapabilities()
  }

  // ---- scene drivers (renders + the rig): named acts
  // the render scenes call after the fixture lands; each
  // is the same act the pointer performs. ----
  function openSwitcher() { switcher.visible = true }
  function sceneFrameMenu() { openFrameMenu(566, 96) }
  function sceneCardMenu() {
    var rows = probe.fleetWidgets || []
    for (var i = 0; i < rows.length; i++)
      if (!rows[i].replacedBy) {
        openCardMenu({kind: "decl", id: String(rows[i].id),
                      gloss: String(rows[i].gloss || ""),
                      surface: "", widget: rows[i]}, 622, 208)
        return
      }
  }
  function sceneSurfaceMenu() {
    if (tiles.length > 0) openSurfaceMenu(tiles[0], 706, 300)
  }

  // ---- container verbs (each Process below is one verb;
  // the set is the shipped panel's, carried entire) ----

  function switcherPicked(id) {
    switcher.visible = false
    if (id === "board") { showView("board"); return }
    var inst = instanceOfSurface(id)
    if (inst) {
      if (!displayed || String(displayed.surface) !== id) {
        pendingShowContent = true
        displayInstance(String(inst.instanceId))
      }
      showView("content")
      return
    }
    var tile = tileOfSurface(id)
    if (tile && tile.grey) {
      if (tile.action) fleetRowAct(tile)
      else notice = tile.reason
      return
    }
    pendingShowContent = true
    admitProcess.command = [admitPath, "admit", "--surface", id,
                            "--via", "switcher"]
    admitProcess.running = true
  }

  function fleetRowAct(row) {
    if (!row || !row.action || !row.action.kind) return
    fleetActProcess.command = [fleetPath, "act",
                               String(row.panelId)]
    fleetActProcess.running = true
  }

  function duplicateDisplayed() {
    if (!displayed) return
    admitProcess.command = [admitPath, "admit", "--surface",
      String(displayed.surface), "--via", "duplicate",
      "--of-instance", String(displayed.instanceId)]
    admitProcess.running = true
  }

  function duplicateInstance(instanceId, surfaceId) {
    admitProcess.command = [admitPath, "admit", "--surface",
      surfaceId, "--via", "duplicate",
      "--of-instance", instanceId]
    admitProcess.running = true
  }

  function closeInstance(instanceId) {
    closeProcess.command = [admitPath, "close", "--instance",
                            instanceId]
    closeProcess.running = true
  }

  function closeDisplayed() {
    if (!displayed) return
    closeInstance(String(displayed.instanceId))
  }

  function detachDisplayed() {
    if (!displayed) return
    Quickshell.execDetached(["omarchy-shell", displayedPanelId,
                             "open"])
    receiptProcess.command = [receiptPath, "--session",
      displayedSession, "--act", "detach", "--surface",
      String(displayed.surface), "--summary",
      "detached " + displayedPanelId
      + " to its own panel (door summon); the instance stays "
      + "admitted"]
    receiptProcess.running = true
    notice = "detached — " + displayedPanelId
      + " summoned as its own panel"
  }

  function captureNow() {
    if (!displayed) return
    captureProcess.command = [capturePath,
      String(probe.settings && probe.settings.captureKind
             || "fullscreen"),
      "--session", displayedSession, "--surface",
      String(displayed.surface)]
    captureProcess.running = true
  }

  function refreshArtifacts() {
    if (!displayed) return
    artifactsProcess.command = [artifactsPath, "--surface",
                                String(displayed.surface)]
    artifactsProcess.running = true
  }

  function openArtifact(name) {
    artifactReadProcess.command = [artifactsPath, "--surface",
      String(displayed.surface), "read", name]
    artifactReadProcess.running = true
  }

  function exportArtifact(name) {
    artifactExportProcess.command = [artifactsPath, "--surface",
      String(displayed.surface), "export", name,
      "--session", displayedSession]
    artifactExportProcess.running = true
  }

  function receipt(act, summary) {
    if (!displayed) return
    receiptProcess.command = [receiptPath, "--session",
      displayedSession, "--act", act, "--surface",
      String(displayed.surface), "--summary", summary]
    receiptProcess.running = true
  }

  // ---- the conversation box ----

  function askNow() {
    var text = askField.text.trim()
    if (text === "" || pendingAsk) return
    if (!displayed) {
      notice = "no instance is displayed — admit a surface first"
      return
    }
    if (askPath === "") {
      notice = "the conversation surface is not installed — "
        + "the box has no ask path"
      return
    }
    var wire = text
    if (String(displayed.surface) !== "conversation")
      wire = String(displayed.surface) + ": " + text
    pendingAsk = {prompt: text, reply: "", pending: true,
                  failed: false, ts: ""}
    liveReply = ""
    askElapsed = 0
    askField.text = ""
    receipt("ask", "ask from the container box, bound to "
      + displayedPanelId + ": " + text.substring(0, 80))
    askProcess.command = [askPath, wire]
    askProcess.running = true
  }

  function onAskEvent(line) {
    var ev = null
    try { ev = JSON.parse(String(line || "")) } catch (e) { ev = null }
    if (!ev || !ev.event) return
    if (ev.event === "delta") {
      liveReply += String(ev.text || "")
      if (pendingAsk) pendingAsk.reply = liveReply
      threadView.positionViewAtEnd()
    } else if (ev.event === "done") {
      if (pendingAsk) {
        pendingAsk.reply = String(ev.reply || liveReply)
        pendingAsk.pending = false
      }
      pendingAsk = null
      probe.refresh()
    } else if (ev.event === "error") {
      if (pendingAsk) {
        pendingAsk.reply = String(ev.message || "the ask failed")
        pendingAsk.failed = true
        pendingAsk.pending = false
      }
      pendingAsk = null
    }
  }

  // ---- update contract ----

  function updateState() {
    return updateCheck ? String(updateCheck.state || "unknown") : ""
  }

  function updateComponent() {
    if (updateCheck && Array.isArray(updateCheck.components)
        && updateCheck.components.length > 0)
      return updateCheck.components[0]
    return null
  }

  function updateGloss() {
    var comp = updateComponent()
    if (!comp) return "Not checked yet — Check grades this "
      + "build against the published repo."
    var cur = comp.current && comp.current.version
      ? String(comp.current.version) : "?"
    var up = comp.upstream && comp.upstream.version
      ? String(comp.upstream.version) : null
    switch (updateState()) {
      case "current": return "Up to date (" + cur + ")"
      case "available": return "Update available: " + cur
        + " → " + (up || "?")
      case "ahead": return "This build (" + cur + ") is ahead "
        + "of the published " + (up || "?")
        + " — nothing to install"
      default: return "Could not check — "
        + String(comp.reason || "no reason was given")
    }
  }

  function runUpdateCheck() {
    updateCheckProcess.command = [updateCheckPath]
    updateCheckProcess.running = true
  }

  function runUpdate() {
    updateBusy = true
    updateVerdict = ""
    updateProcess.command = [updatePath]
    updateProcess.running = true
  }

  function runUpdateAll() {
    // The frame menu's Update All: every fleet row whose
    // machinery derives an update act gets it, in fleet
    // order, through the same fleet verb the rows use.
    var acted = []
    for (var i = 0; i < probe.fleet.length; i++) {
      var row = probe.fleet[i]
      if (row.action && row.action.kind === "update")
        acted.push(String(row.panelId))
    }
    if (acted.length === 0) {
      notice = "update all — no fleet row carries an update "
        + "act right now; the State seat names each row's "
        + "standing"
      return
    }
    for (var j = 0; j < acted.length; j++) {
      fleetActProcess.command = [fleetPath, "act", acted[j]]
      fleetActProcess.running = true
    }
    notice = "update all — " + acted.length
      + " panel update(s) launched through the fleet verb"
  }

  // ---- docs seat ----

  function loadDocs() {
    docsProcess.command = [docsPath]
    docsProcess.running = true
  }

  function readDoc(name) {
    docsName = name
    docsNotice = ""
    docReadProcess.command = [docsPath, name]
    docReadProcess.running = true
  }

  // ---- session lookup ----

  function lookupSession() {
    var uuid = sessionLookup.trim()
    if (uuid === "") return
    sessionProcess.command = [statePath, "session", uuid]
    sessionProcess.running = true
  }

  function displayInstance(id) {
    displayProcess.command = [statePath, "display", id]
    displayProcess.running = true
  }

  function cycleInstance(dir) {
    var open = probe.openInstances
    if (open.length < 2) return
    var idx = -1
    for (var i = 0; i < open.length; i++)
      if (open[i].instanceId === probe.displayedId) idx = i
    var next = open[(idx + dir + open.length) % open.length]
    displayInstance(String(next.instanceId))
  }

  function displayInstanceAt(pos) {
    var open = probe.openInstances
    if (pos < 0 || pos >= open.length) return
    displayInstance(String(open[pos].instanceId))
  }

  // Ctrl+Tab cycles tabs INSIDE the displayed surface
  // (KB7), forwarded to the content's cycleTab hook.
  function cycleContentTab(dir) {
    var item = hostedBody.contentItem()
    if (item && typeof item.cycleTab === "function")
      item.cycleTab(dir)
  }

  // F6: cycle focus across the frame's regions — band,
  // body, dock.
  property int focusRegion: 0
  function cycleFocus() {
    focusRegion = (focusRegion + 1) % 3
    if (focusRegion === 0) root.forceActiveFocus()
    else if (focusRegion === 1) {
      var item = hostedBody.contentItem()
      if (item && typeof item.forceActiveFocus === "function")
        item.forceActiveFocus()
      else root.forceActiveFocus()
    } else askField.forceActiveFocus()
  }

  // ---- verb processes ----

  Process {
    id: admitProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: { root.notice = ""; probe.refresh() }
    }
  }

  Process {
    id: closeProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: probe.refresh()
    }
  }

  Process {
    id: displayProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: probe.refresh()
    }
  }

  Process {
    id: receiptProcess
    running: false
    stdout: StdioCollector { waitForEnd: true }
  }

  Process {
    id: fleetActProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        if (out && out.ran && out.act === "install")
          root.notice = "install launched in a terminal — "
            + "the panel joins the fleet when it lands; "
            + "the switcher re-scans on the next probe"
        else if (out && out.ran && out.act === "update")
          root.notice = "update launched in a terminal — "
            + "that panel's own update verb is running"
        else if (out && out.ran && out.act === "admit") {
          root.notice = "admitted — the surface is displayed "
            + "in the Content seat"
          root.view = "content"
        } else if (out && out.ran && out.act === "open") {
          root.notice = "opened — the panel is displayed in "
            + "the Content seat"
          root.view = "content"
        }
        else if (out && out.offered === false)
          root.notice = String(out.reason || "no act offered")
        else if (out && out.error)
          root.notice = String(out.error)
        probe.refresh()
      }
    }
  }

  Process {
    id: captureProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.notice = out && out.file
          ? "capture landed: " + String(out.file)
          : (out && out.error ? "capture refused: "
             + String(out.error) : "capture done")
        probe.refresh()
      }
    }
  }

  Process {
    id: artifactsProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.artifacts = out && Array.isArray(out.artifacts)
          ? out.artifacts : []
      }
    }
  }

  Process {
    id: artifactReadProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        if (out && out.text !== undefined) {
          root.artifactName = String(out.name || "")
          root.artifactText = String(out.text)
          root.artifactNotice = out.truncated
            ? "shown truncated at 64 KB — export for the whole file"
            : ""
        } else {
          root.artifactNotice = out && out.error
            ? String(out.error) : "the artifact did not open"
        }
      }
    }
  }

  Process {
    id: artifactExportProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.artifactNotice = out && out.exportedTo
          ? "exported to " + String(out.exportedTo)
          : (out && out.error ? String(out.error)
             : "export finished")
        probe.refresh()
      }
    }
  }

  Process {
    id: askProcess
    running: false
    stdout: SplitParser {
      onRead: function (line) { root.onAskEvent(line) }
    }
    onRunningChanged: {
      if (!running && root.pendingAsk && !root.pendingAsk.failed
          && root.liveReply === "") {
        root.pendingAsk.reply = "the ask ended without an "
          + "answer — see the Tessera panel's serve log"
        root.pendingAsk.failed = true
        root.pendingAsk.pending = false
        root.pendingAsk = null
      }
    }
  }

  Process {
    id: updateCheckProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        if (out) root.updateCheck = out
      }
    }
  }

  Process {
    id: updateProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        root.updateBusy = false
        var lines = String(text || "").trim().split("\n")
        for (var i = lines.length - 1; i >= 0; i--)
          if (lines[i].indexOf("verdict:") === 0) {
            root.updateVerdict = lines[i]; break
          }
        if (root.updateVerdict === "")
          root.updateVerdict = "the update verb printed no verdict"
        probe.refresh()
      }
    }
  }

  Process {
    id: docsProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.docsList = out && Array.isArray(out.docs)
          ? out.docs : []
      }
    }
  }

  Process {
    id: docReadProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        if (out && out.text !== undefined) {
          root.docsText = String(out.text)
          root.docsNotice = out.truncated
            ? "shown truncated at 64 KB — the file itself "
              + "carries the whole text" : ""
        } else if (out && out.error) {
          root.docsNotice = String(out.error)
        }
      }
    }
  }

  Process {
    id: sessionProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.sessionResult = out
      }
    }
  }

  Process {
    id: settingProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: probe.refresh()
    }
  }

  Process {
    id: capabilityListProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        root.capabilities = out
          && Array.isArray(out.capabilities)
          ? out.capabilities : []
      }
    }
  }

  Process {
    id: invokeProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: function (text) {
        var out = null
        try { out = JSON.parse(String(text || "")) }
        catch (e) { out = null }
        if (out && out.error)
          root.notice = "invocation refused: "
            + String(out.error)
        else if (out && out.refused)
          root.notice = "invocation refused: "
            + String(out.refused)
        else if (out)
          root.notice = "invocation receipted — the State "
            + "seat's records carry it"
        probe.refresh()
        root.refreshCapabilities()
      }
    }
  }

  // ---- the context menus (the kit's grammar: verb /
  // gated / current / disabled-with-reason rows; every
  // row's act is a real verb of the machinery) ----

  // The kit's menu rows carry a short right-side gloss;
  // a long one overflows the row's wedge onto the board.
  // Builders cap every gloss at the row's measure.
  function glossCap(s, label) {
    s = String(s || "")
    var room = label && String(label).length > 18 ? 17 : 30
    return s.length > room ? s.substring(0, room - 1) + "…" : s
  }

  property var menuCard: null

  // The kit's menu is a bare panel: the frame sets its
  // object header and identity, positions it inside the
  // body region (clamped at both edges), and owns its
  // visibility — a pick or an Escape dismisses it.
  function clampMenu(menu) {
    menu.x = Math.max(4, Math.min(menu.x,
      bodyRegion.width - menu.width - 4))
    menu.y = Math.max(4, Math.min(menu.y,
      bodyRegion.height - menu.height - 4))
  }

  function showMenu(menu, x, y) {
    cardMenu.visible = false
    surfaceMenu.visible = false
    frameMenu.visible = false
    menu.x = x
    menu.y = y
    menu.visible = true
    clampMenu(menu)
    Qt.callLater(function () { clampMenu(menu) })
  }

  function hideMenus() {
    cardMenu.visible = false
    surfaceMenu.visible = false
    frameMenu.visible = false
  }

  function openCardMenu(card, x, y) {
    menuCard = card
    var rows = []
    var caps = capabilitiesForWidget(String(card.id))
    var i
    if (card.kind === "file" && card.surface === "") {
      rows.push({label: "Open Card", kind: "disabled",
                 reason: "its face is the whole surface "
                         + "it offers"})
    } else {
      rows.push({label: "Open Card", kind: "verb",
                 act: "open-card",
                 gloss: card.surface !== ""
                   ? glossCap("display " + card.surface)
                   : "records in State"})
    }
    for (i = 0; i < caps.length; i++)
      rows.push({label: "Invoke " + String(caps[i].title
                        || caps[i].name || ""),
                 kind: String(caps[i].effectiveClass
                        || caps[i].approvalClass) === "gated"
                   ? "gated" : "verb",
                 act: "invoke:" + String(caps[i].capabilityId),
                 gloss: glossCap(caps[i].detail || "",
                        "Invoke " + String(caps[i].title
                        || caps[i].name || ""))})
    rows.push({label: "Refresh Reading", kind: "verb",
               act: "refresh",
               gloss: "re-run the probe"})
    rows.push({label: "Capture", kind: "disabled",
               reason: "capture acts on a displayed "
                       + "surface, not a card"})
    rows.push({label: "Remove from Board", kind: "verb",
               act: "remove-card",
               gloss: "restore in State"})
    cardMenu.rows = rows
    cardMenu.objectKind = "WIDGET"
    cardMenu.objectName = String(card.gloss || card.id)
    cardMenu.code = codeFor(card.gloss || card.id)
    cardMenu.family = card.surface !== ""
      ? familyFor(card.surface) : LcarsHex.rust
    cardMenu.identity = "WIDGET · "
      + String(card.id).toUpperCase()
      + (card.surface !== ""
         ? " · " + card.surface.toUpperCase() : " · FLEET")
    showMenu(cardMenu, x, y)
  }

  function onCardMenuPicked(row) {
    hideMenus()
    var card = menuCard
    if (!card) return
    if (row.act === "open-card") {
      if (card.surface !== "") switcherPicked(card.surface)
      else showView("state")
    } else if (row.act === "refresh") {
      probe.refresh()
    } else if (row.act === "remove-card") {
      hideCard(String(card.id))
      notice = "card removed from the board — restore it "
        + "in the State seat"
    } else if (String(row.act).indexOf("invoke:") === 0) {
      var cid = String(row.act).substring(7)
      for (var i = 0; i < capabilities.length; i++)
        if (String(capabilities[i].capabilityId) === cid)
          invokeCapability(capabilities[i])
    }
  }

  property var menuTile: null

  function openSurfaceMenu(tile, x, y) {
    menuTile = tile
    var rows = []
    var inst = instanceOfSurface(String(tile.surface))
    var isDisplayed = !!displayed
      && String(displayed.surface) === String(tile.surface)
    var caps = capabilitiesForSurface(String(tile.surface))
    var i
    if (tile.grey) {
      rows.push({label: "Open", kind: "disabled",
                 reason: tile.reason !== ""
                   ? tile.reason
                   : "not registered — the container "
                     + "cannot host what it cannot read"})
    } else if (isDisplayed) {
      rows.push({label: "Open", kind: "current",
                 gloss: "displayed"})
    } else {
      rows.push({label: "Open", kind: "verb", act: "open",
                 gloss: inst ? "display the open instance"
                             : "admit — checks, ceiling, UUID"})
    }
    if (isDisplayed)
      rows.push({label: "Detach", kind: "verb", act: "detach",
                 gloss: "summon as its own panel"})
    else
      rows.push({label: "Detach", kind: "disabled",
                 reason: inst
                   ? "detach acts on the displayed "
                     + "instance — display it first"
                   : "not admitted — nothing to detach"})
    if (inst)
      rows.push({label: "Duplicate", kind: "verb",
                 act: "duplicate",
                 gloss: "second instance, own UUID"})
    else
      rows.push({label: "Duplicate", kind: "disabled",
                 reason: "not admitted — nothing to "
                         + "duplicate"})
    if (isDisplayed)
      rows.push({label: "Capture", kind: "verb", act: "capture",
                 gloss: "the displayed surface"})
    else
      rows.push({label: "Capture", kind: "disabled",
                 reason: "capture acts on the displayed "
                         + "surface"})
    for (i = 0; i < caps.length; i++)
      rows.push({label: "Invoke " + String(caps[i].title
                        || caps[i].name || ""),
                 kind: String(caps[i].effectiveClass
                        || caps[i].approvalClass) === "gated"
                   ? "gated" : "verb",
                 act: "invoke:" + String(caps[i].capabilityId),
                 gloss: glossCap(caps[i].detail || "",
                        "Invoke " + String(caps[i].title
                        || caps[i].name || ""))})
    if (tile.action)
      rows.push({label: String(tile.actionLabel || "Update"),
                 kind: "verb", act: "fleet-act",
                 gloss: "via the fleet verb"})
    else
      rows.push({label: "Update", kind: "disabled",
                 reason: tile.grey && tile.reason !== ""
                   ? tile.reason
                   : "no update act is derived for this row"})
    if (isDisplayed)
      rows.push({label: "Close Instance", kind: "disabled",
                 reason: "the displayed instance is docked "
                         + "in this frame"})
    else if (inst)
      rows.push({label: "Close Instance", kind: "verb",
                 act: "close-instance",
                 gloss: "receipted close"})
    else
      rows.push({label: "Close Instance", kind: "disabled",
                 reason: "no open instance"})
    surfaceMenu.rows = rows
    surfaceMenu.objectKind = "SURFACE"
    surfaceMenu.objectName = String(tile.name || "")
    surfaceMenu.code = String(tile.code || "")
    surfaceMenu.family = tile.family
    surfaceMenu.identity = "SURFACE · "
      + String(tile.panelId || "").toUpperCase()
    showMenu(surfaceMenu, x, y)
  }

  function onSurfaceMenuPicked(row) {
    hideMenus()
    var tile = menuTile
    if (!tile) return
    var inst = instanceOfSurface(String(tile.surface))
    if (row.act === "open") switcherPicked(String(tile.surface))
    else if (row.act === "detach") detachDisplayed()
    else if (row.act === "duplicate") {
      if (displayed
          && String(displayed.surface) === String(tile.surface))
        duplicateDisplayed()
      else if (inst)
        duplicateInstance(String(inst.instanceId),
                          String(tile.surface))
    } else if (row.act === "capture") captureNow()
    else if (row.act === "fleet-act") fleetRowAct(tile)
    else if (row.act === "close-instance" && inst)
      closeInstance(String(inst.instanceId))
    else if (String(row.act).indexOf("invoke:") === 0) {
      var cid = String(row.act).substring(7)
      for (var i = 0; i < capabilities.length; i++)
        if (String(capabilities[i].capabilityId) === cid)
          invokeCapability(capabilities[i])
    }
  }

  function openFrameMenu(x, y) {
    frameMenu.rows = [
      {label: "Board", act: "board",
       kind: view === "board" ? "current" : "verb",
       gloss: view === "board" ? "the home view" : ""},
      {label: "Switch Surface…", kind: "verb", act: "switcher",
       gloss: "every door, reasons on grey"},
      {label: "Update All", kind: "verb", act: "update-all",
       gloss: "every panel's own verb"},
      {label: "Keys", kind: "verb", act: "keys",
       gloss: "the displayed surface's chords"},
      {label: "Font", kind: "verb", act: "font",
       gloss: "scale " + fontScale.toFixed(2) + " · mono"},
      {label: "Close Panel", kind: "verb", act: "close",
       gloss: "the session state persists"}
    ]
    frameMenu.objectKind = "FRAME"
    frameMenu.objectName = "Container Redo"
    frameMenu.code = "CT"
    frameMenu.family = LcarsHex.slate
    frameMenu.identity = "SOMACOMARCHY.CONTAINER-REDO · "
      + (probe.status && probe.status.plugin
         ? String(probe.status.plugin.version || "") : "")
    showMenu(frameMenu, x, y)
  }

  function onFrameMenuPicked(row) {
    hideMenus()
    if (row.act === "board") showView("board")
    else if (row.act === "switcher") switcher.visible = true
    else if (row.act === "update-all") runUpdateAll()
    else if (row.act === "keys") keysLayer.open()
    else if (row.act === "font") showView("settings")
    else if (row.act === "close") requestClose()
  }

  // ---- the frame (the kit's RedoFrame structure: Close
  // anchored outside every layout; the band the only
  // flexible element; overlays inside the body region) ----

  ColumnLayout {
    anchors.fill: parent
    spacing: 0

    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: LcarsHex.blockH + 28

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 52
        anchors.topMargin: 14
        anchors.bottomMargin: 14
        spacing: 10

        // The cap cell: the RailCap elbow in the
        // displayed surface's family hue, with the
        // identity the renders put at the frame's
        // top-left — code over name.
        RowLayout {
          spacing: 8
          RailCap {
            fill: root.hosted
              ? root.familyFor(String(root.displayed.surface))
              : LcarsHex.slate
          }
          ColumnLayout {
            spacing: 0
            Text {
              text: root.hosted
                ? root.codeFor(root.displayedSurface
                               ? (root.displayedSurface.displayName
                                  || root.displayed.surface)
                               : root.displayed.surface)
                : "CT"
              color: LcarsHex.ink
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.bodyPx
              font.bold: true
            }
            Text {
              text: root.hosted
                ? String(root.displayedSurface
                         ? (root.displayedSurface.displayName
                            || root.displayed.surface)
                         : root.displayed.surface)
                : "Container"
              color: Qt.darker(LcarsHex.ink, 1.6)
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.microPx
              font.capitalization: Font.AllUppercase
            }
          }
        }

        WedgeButton {
          label: "Surfaces"
          block: LcarsHex.steel
          active: switcher.visible
          onClicked: switcher.visible = !switcher.visible
        }

        DataBand {
          id: band
          Layout.fillWidth: true
          chips: root.bandChips

          // The kit's band carries no pointer handling —
          // the frame menu is the frame's act, so the
          // frame wraps the band for right clicks.
          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: (mouse) => {
              var p = band.mapToItem(bodyRegion,
                                     mouse.x, mouse.y)
              root.openFrameMenu(p.x, p.y)
            }
          }
        }

        WedgeButton {
          label: "Update"
          block: LcarsHex.rust
          onClicked: {
            if (root.updateState() === "available")
              root.runUpdate()
            else {
              root.runUpdateCheck()
              root.notice = "checking for updates — the "
                + "State seat carries the verdict"
            }
          }
        }
      }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: 1
      color: LcarsHex.rule
    }

    // The seat rail: a horizontal LCARS bar under the
    // top bar (the kit's SeatRail is a RowLayout — the
    // elbow turns down from the band, the seats ride the
    // bar, the notice runs along it).
    SeatRail {
      Layout.fillWidth: true
      Layout.leftMargin: 12
      Layout.rightMargin: 12
      Layout.topMargin: 2
      seats: root.hosted
        ? [{id: "board", label: "Board", block: LcarsHex.slate},
           {id: "content", label: "Content", block: LcarsHex.steel},
           {id: "state", label: "State", block: LcarsHex.steel},
           {id: "fleet", label: "Fleet", block: LcarsHex.rust},
           {id: "settings", label: "Settings",
            block: LcarsHex.lavender},
           {id: "docs", label: "Docs", block: LcarsHex.peach}]
        : [{id: "board", label: "Board", block: LcarsHex.slate},
           {id: "state", label: "State", block: LcarsHex.steel},
           {id: "docs", label: "Docs", block: LcarsHex.peach}]
      activeId: root.view
      notice: root.notice
      onSeatPicked: (id) => root.showView(id)
    }

    Item {
      id: bodyRegion
      Layout.fillWidth: true
      Layout.fillHeight: true
      // A resize with a menu open re-clamps it: the menu
      // never hangs off the frame's edge.
      onWidthChanged: {
        if (cardMenu.visible) clampMenu(cardMenu)
        if (surfaceMenu.visible) clampMenu(surfaceMenu)
        if (frameMenu.visible) clampMenu(frameMenu)
      }
      onHeightChanged: {
        if (cardMenu.visible) clampMenu(cardMenu)
        if (surfaceMenu.visible) clampMenu(surfaceMenu)
        if (frameMenu.visible) clampMenu(frameMenu)
      }

        BoardBody {
          id: boardBody
          anchors.fill: parent
          visible: root.view === "board"
          fleetWidgets: probe.fleetWidgets
          fleetWidgetFiles: probe.fleetWidgetFiles
          tiles: root.tiles
          hiddenCards: root.hiddenCardList
          widgetCenter: root.widgetCenter
          onFrameMenuRequested: (x, y) => root.openFrameMenu(x, y)
          onCardMenuRequested: (card, x, y) =>
            root.openCardMenu(card, x, y)
          onTileMenuRequested: (tile, x, y) =>
            root.openSurfaceMenu(tile, x, y)
          onTileOpened: (surface) => {
            var inst = root.instanceOfSurface(surface)
            if (inst) {
              root.displayInstance(String(inst.instanceId))
              root.showView("content")
            } else {
              root.pendingShowContent = true
              admitProcess.command = [root.admitPath, "admit",
                "--surface", surface, "--via", "board"]
              admitProcess.running = true
            }
          }
        }

        HostedBody {
          id: hostedBody
          anchors.fill: parent
          visible: root.view === "content"
          panel: root
          instance: root.displayed
          surface: root.displayedSurface
          contentError: root.contentError
          artifacts: root.artifacts
          artifactText: root.artifactText
          artifactName: root.artifactName
          artifactNotice: root.artifactNotice
          onArtifactOpen: (name) => root.openArtifact(name)
          onArtifactExport: (name) => root.exportArtifact(name)
        }

        SeatState {
          anchors.fill: parent
          visible: root.view === "state"
          panel: root
        }

        SeatFleet {
          anchors.fill: parent
          visible: root.view === "fleet"
          panel: root
        }

        SeatSettings {
          anchors.fill: parent
          visible: root.view === "settings"
          panel: root
        }

        SeatDocs {
          anchors.fill: parent
          visible: root.view === "docs"
          panel: root
        }

        RedoMenu {
          id: cardMenu
          visible: false
          z: 25
          onPicked: (row) => root.onCardMenuPicked(row)
        }

        RedoMenu {
          id: surfaceMenu
          visible: false
          z: 25
          onPicked: (row) => root.onSurfaceMenuPicked(row)
        }

        RedoMenu {
          id: frameMenu
          visible: false
          z: 25
          onPicked: (row) => root.onFrameMenuPicked(row)
        }

        Rectangle {
          id: switcherCatcher
          anchors.fill: parent
          color: "transparent"
          visible: switcher.visible
          z: 18
          MouseArea {
            anchors.fill: parent
            onClicked: switcher.visible = false
          }
        }

        SwitcherLayer {
          id: switcher
          visible: false
          z: 20
          anchors.top: parent.top
          anchors.left: parent.left
          anchors.leftMargin: 24
          anchors.topMargin: 6
          surfaces: root.switcherRows
          displayedId: root.switcherDisplayedId
          onPicked: (id) => root.switcherPicked(id)
          onActPicked: (id) => {
            var tile = root.tileOfSurface(id)
            if (tile) root.fleetRowAct(tile)
            switcher.visible = false
          }
        }

        KeysLayer {
          id: keysLayer
          anchors.fill: parent
          surfaceKeys: root.displayedSurface
            ? (root.displayedSurface.keys || []) : []
          globalKeys: root.globalKeyRows
          surfaceName: root.displayedSurface
            ? String(root.displayedSurface.displayName
                     || root.displayedSurface.surface) : ""
          problems: root.displayedSurface
            && root.displayedSurface.keysProblems
            ? root.displayedSurface.keysProblems.join("; ") : ""
        }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: 1
      color: LcarsHex.rule
    }

    // The dock: the conversation box (CT25), bound to the
    // displayed instance. The thread strip rides above
    // the ask row and collapses to nothing while the
    // thread is empty — the proposal's dock is this
    // dock at rest.
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0

      ListView {
        id: threadView
        Layout.fillWidth: true
        Layout.preferredHeight: root.boxThread.length > 0
          ? Math.min(contentHeight, 132) : 0
        visible: root.boxThread.length > 0
        clip: true
        model: root.boxThread
        delegate: ColumnLayout {
          width: ListView.view.width
          spacing: 2
          TextEdit {
            Layout.fillWidth: true
            Layout.leftMargin: 14
            Layout.rightMargin: 14
            text: "you — " + String(modelData.prompt || "")
            readOnly: true
            selectByMouse: true
            color: LcarsHex.peach
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: TextEdit.Wrap
          }
          TextEdit {
            Layout.fillWidth: true
            Layout.leftMargin: 14
            Layout.rightMargin: 14
            text: String(modelData.reply || "")
              + (modelData.pending
                 ? " …(" + root.askElapsed + "s)" : "")
            readOnly: true
            selectByMouse: true
            color: modelData.failed
              ? "#c0392b" : LcarsHex.ink
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: TextEdit.Wrap
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 14
        Layout.rightMargin: 14
        Layout.topMargin: 10
        Layout.bottomMargin: 6
        spacing: 10

        Text {
          text: root.dockLabel
          color: root.pendingAsk
            ? LcarsHex.peach : Qt.darker(LcarsHex.ink, 1.6)
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.microPx
          font.capitalization: Font.AllUppercase
        }

        TextField {
          id: askField
          Layout.fillWidth: true
          placeholderText: "ask the contained surface…"
          color: LcarsHex.ink
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.bodyPx
          background: Rectangle {
            color: LcarsHex.panel
            border.width: 1
            border.color: LcarsHex.rule
          }
          onAccepted: root.askNow()
        }

        WedgeButton {
          label: "Ask"
          block: LcarsHex.peach
          enabled: !root.pendingAsk
          onClicked: root.askNow()
        }
      }

      TextEdit {
        Layout.fillWidth: true
        Layout.leftMargin: 14
        Layout.rightMargin: 14
        Layout.bottomMargin: 8
        visible: root.notice !== ""
        text: root.notice
        readOnly: true
        selectByMouse: true
        color: LcarsHex.peach
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }
  }

  // Close — anchored to the frame's top-right corner,
  // in NO layout (SOM-DOC-11066 §1.1): nothing the band
  // or the rail does can move it, at any width.
  Rectangle {
    id: closeBtn
    width: 34
    height: 26
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.topMargin: 14
    anchors.rightMargin: 14
    z: 30
    color: closeMa.containsMouse ? "#c0392b" : LcarsHex.panel
    border.width: 1
    border.color: closeMa.containsMouse
      ? "#c0392b" : LcarsHex.rule

    Text {
      anchors.centerIn: parent
      text: "✕"
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.bodyPx
    }
    MouseArea {
      id: closeMa
      anchors.fill: parent
      hoverEnabled: true
      onClicked: root.requestClose()
    }
  }

  // Escape dismisses the topmost overlay first (menu,
  // switcher, keys layer), then releases the dock's
  // focus to the frame.
  Keys.onEscapePressed: {
    if (cardMenu.visible || surfaceMenu.visible
        || frameMenu.visible) hideMenus()
    else if (switcher.visible) switcher.visible = false
    else if (keysLayer.visible) keysLayer.dismiss()
    else if (askField.activeFocus) root.forceActiveFocus()
  }

  // ---- the global keymap (SOM-DOC-11058, carried
  // entire): window-scoped chords; keys.json declares
  // the same map as data for the keys layer. ----
  Shortcut {
    sequence: "Ctrl+/"
    onActivated: keysLayer.visible
      ? keysLayer.dismiss() : keysLayer.open()
  }
  Shortcut {
    sequence: "Ctrl+Alt+Right"
    onActivated: root.cycleInstance(1)
  }
  Shortcut {
    sequence: "Ctrl+Alt+Left"
    onActivated: root.cycleInstance(-1)
  }
  Shortcut {
    sequence: "Ctrl+Tab"
    onActivated: root.cycleContentTab(1)
  }
  Shortcut {
    sequence: "Ctrl+Shift+Tab"
    onActivated: root.cycleContentTab(-1)
  }
  Shortcut {
    sequence: "Ctrl+Alt+C"
    onActivated: root.captureNow()
  }
  Shortcut {
    sequence: "Ctrl+Alt+D"
    onActivated: root.detachDisplayed()
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+D"
    onActivated: root.duplicateDisplayed()
  }
  Shortcut {
    sequence: "Ctrl+Alt+W"
    onActivated: root.closeDisplayed()
  }
  Shortcut {
    sequence: "F6"
    onActivated: root.cycleFocus()
  }
  Shortcut {
    sequence: "Ctrl+Alt+Return"
    onActivated: askField.forceActiveFocus()
  }
  Shortcut {
    sequence: "Ctrl+Alt+1"
    onActivated: root.displayInstanceAt(0)
  }
  Shortcut {
    sequence: "Ctrl+Alt+2"
    onActivated: root.displayInstanceAt(1)
  }
  Shortcut {
    sequence: "Ctrl+Alt+3"
    onActivated: root.displayInstanceAt(2)
  }
  Shortcut {
    sequence: "Ctrl+Alt+4"
    onActivated: root.displayInstanceAt(3)
  }
  Shortcut {
    sequence: "Ctrl+Alt+5"
    onActivated: root.displayInstanceAt(4)
  }
  Shortcut {
    sequence: "Ctrl+Alt+6"
    onActivated: root.displayInstanceAt(5)
  }
  Shortcut {
    sequence: "Ctrl+Alt+7"
    onActivated: root.displayInstanceAt(6)
  }
  Shortcut {
    sequence: "Ctrl+Alt+8"
    onActivated: root.displayInstanceAt(7)
  }
  Shortcut {
    sequence: "Ctrl+Alt+9"
    onActivated: root.displayInstanceAt(8)
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+1"
    onActivated: root.showSeat("content")
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+2"
    onActivated: root.showSeat("state")
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+3"
    onActivated: root.showSeat("fleet")
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+4"
    onActivated: root.showSeat("settings")
  }
  Shortcut {
    sequence: "Ctrl+Alt+Shift+5"
    onActivated: root.showSeat("docs")
  }
}
