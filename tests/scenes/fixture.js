// The probe status, fixture-shaped: the same object
// bin/container-probe prints, with the fleet's real
// surfaces and readings as they stand on the box.
function readings() {
  return [
    {id: "updates", type: "count", gloss: "updates pending",
     source: "fleet:updatesPending", grade: "stale", text: "3"},
    {id: "last-heal", type: "state", gloss: "last heal",
     source: "state:preflight/last-run.json:heals",
     grade: "ok", text: "04:12"},
    {id: "services", type: "tally", gloss: "services up",
     source: "verb:tessera,verb:ryd", grade: "ok",
     text: "2 of 2",
     legs: [{name: "tessera", text: "up"},
            {name: "ryd", text: "up"}]},
    {id: "activity", type: "series",
     gloss: "session acts · 24h",
     source: "records:sessionUuid@24h", grade: "ok",
     text: "41",
     points: [2, 5, 3, 8, 6, 11, 9, 14, 7, 12, 10, 16]}
  ]
}

function surfaces(root) {
  return [
    {surface: "conversation",
     displayName: "Conversation",
     panelId: "somacomarchy.conversation",
     root: root + "/fixture-plugins/conversation",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: [], artifacts: [],
     keys: [{chord: "Alt+1", action: "seat.thread",
             gloss: "the thread seat"},
            {chord: "Alt+2", action: "seat.log",
             gloss: "the serve log seat"}],
     keysProblems: [],
     widgets: [
       {id: "sessions", type: "count", gloss: "sessions",
        source: "state:conversation", grade: "ok", text: "3"},
       {id: "model", type: "state", gloss: "model",
        source: "verb:tessera-probe", grade: "ok",
        text: "qwen3-0.6b"}],
     widgetFiles: [], widgetsProblems: [],
     threadKey: "conversation"},
    {surface: "preflight", displayName: "Preflight",
     panelId: "somacomarchy.preflight",
     root: root + "/fixture-plugins/preflight",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: [], artifacts: [], keys: [],
     keysProblems: [],
     widgets: [
       {id: "verdict", type: "state", gloss: "last verdict",
        source: "state:preflight/last-run.json",
        grade: "ok", text: "PASS 74 · MISSING 2"}],
     widgetFiles: [
       {id: "pf-state", form: "file", file: "fleet-state.qml",
        path: root + "/widgets/fleet-state.qml",
        url: "file://" + root + "/widgets/fleet-state.qml",
        owner: "somacomarchy.preflight", missing: false}],
     widgetsProblems: [], threadKey: null},
    {surface: "forma", displayName: "Forma",
     panelId: "somacomarchy.forma",
     root: root + "/fixture-plugins/forma",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: ["artifacts"], artifacts: [],
     keys: [], keysProblems: [],
     widgets: [
       {id: "runs", type: "count", gloss: "eval runs",
        source: "state:forma/runs", grade: "absent",
        text: "0"}],
     widgetFiles: [], widgetsProblems: [],
     threadKey: null},
    {surface: "tessera", displayName: "Tessera",
     panelId: "somacomarchy.tessera",
     root: root + "/fixture-plugins/tessera",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: [], artifacts: [], keys: [],
     keysProblems: [],
     widgets: [
       {id: "server", type: "state", gloss: "server",
        source: "verb:tessera-probe", grade: "ok",
        text: "up · 8080"}],
     widgetFiles: [], widgetsProblems: [],
     threadKey: null},
    {surface: "removeyourdata",
     displayName: "Remove Your Data",
     panelId: "somacomarchy.removeyourdata",
     root: root + "/fixture-plugins/ryd",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: [], artifacts: [], keys: [],
     keysProblems: [], widgets: [], widgetFiles: [],
     widgetsProblems: [], threadKey: null},
    {surface: "mem", displayName: "Mem",
     panelId: "somacomarchy.mem",
     root: root + "/fixture-plugins/mem",
     contentPath: root + "/tests/scenes/StubContent.qml",
     capabilities: [], artifacts: [], keys: [],
     keysProblems: [], widgets: [], widgetFiles: [],
     widgetsProblems: [], threadKey: null}
  ]
}

function fleet() {
  return [
    {panelId: "somacomarchy.container-redo",
     name: "Container Redo", state: "host",
     installedVersion: "0.1.0", indexVersion: "0.1.0",
     reason: "", action: null, actionLabel: ""},
    {panelId: "somacomarchy.conversation",
     name: "Conversation", state: "current",
     installedVersion: "0.4.7", indexVersion: "0.4.7",
     reason: "", action: null, actionLabel: ""},
    {panelId: "somacomarchy.preflight",
     name: "Preflight", state: "current",
     installedVersion: "0.4.3", indexVersion: "0.4.3",
     reason: "", action: null, actionLabel: ""},
    {panelId: "somacomarchy.forma", name: "Forma",
     state: "update-available",
     installedVersion: "0.4.1", indexVersion: "0.4.4",
     reason: "",
     action: {kind: "update"}, actionLabel: "Update"},
    {panelId: "somacomarchy.tessera", name: "Tessera",
     state: "current", installedVersion: "0.12.1",
     indexVersion: "0.12.1", reason: "", action: null,
     actionLabel: ""},
    {panelId: "somacomarchy.removeyourdata",
     name: "Remove Your Data", state: "current",
     installedVersion: "0.5.2", indexVersion: "0.5.2",
     reason: "", action: null, actionLabel: ""},
    {panelId: "somacomarchy.mem", name: "Mem",
     state: "current", installedVersion: "0.2.1",
     indexVersion: "0.2.1", reason: "", action: null,
     actionLabel: ""},
    {panelId: "somacomarchy.widgets", name: "Widgets",
     state: "not-installed", installedVersion: "",
     indexVersion: "0.1.0",
     reason: "the index carries it; this box does not",
     action: {kind: "install"}, actionLabel: "Install"},
    {panelId: "somacomarchy.seat", name: "Seat",
     state: "package-route", installedVersion: "",
     indexVersion: "",
     reason: "package route — that panel arrives by its "
       + "own installer, never a plugin add",
     action: null, actionLabel: ""}
  ]
}

function base(root) {
  return {
    plugin: {id: "somacomarchy.container-redo",
             version: "0.1.0",
             repo: "https://github.com/SoMaCoSF/"
                   + "omarchy-container-redo"},
    updateCheck: {state: "available",
      components: [{current: {version: "0.1.0"},
                    upstream: {version: "0.1.1"}}]},
    surfaces: surfaces(root),
    notAdmitted: [],
    fleet: fleet(),
    fleetIndex: {source: "live", stale: false,
                 fetchedAt: "2026-12-03", reason: ""},
    widgets: {fleet: readings(),
      fleetFiles: [
        {id: "fleet-state", form: "file",
         file: "fleet-state.qml",
         path: root + "/widgets/fleet-state.qml",
         url: "file://" + root + "/widgets/fleet-state.qml",
         owner: "somacomarchy.container-redo",
         missing: false}],
      problems: []},
    instances: [], displayed: "",
    settings: {captureKind: "fullscreen", captureDir: "",
               exportDir: "", fontScale: "1.0",
               hiddenCards: ""},
    records: {count: 128,
      recent: [
        {seq: 128, act: "admission",
         summary: "admitted somacomarchy.conversation",
         sessionUuid: "7f3a91c2-44b1-8abc-9def-0123456789ab"},
        {seq: 127, act: "heal",
         summary: "preflight healed cargo + rustc",
         sessionUuid: ""},
        {seq: 126, act: "update-check",
         summary: "container-redo 0.1.0 -> 0.1.1 available",
         sessionUuid: ""}],
      refusals: []},
    mem: {present: false},
    conversation: {root: "", server: {up: true},
                   thread: [], settings: {}},
    keys: {global: [
      {key: "Ctrl+/", action: "container.keys",
       gloss: "the keys layer"},
      {key: "Ctrl+Alt+Right", action: "container.nextInstance",
       gloss: "next open instance"},
      {key: "Ctrl+Alt+C", action: "container.capture",
       gloss: "capture the displayed surface"},
      {key: "F6", action: "container.cycleFocus",
       gloss: "cycle focus: band, body, dock"}]}
  }
}

function statusBoard(root) { return base(root) }

function statusHosted(root) {
  var s = base(root)
  s.instances = [{
    instanceId: "i-conv-1", surface: "conversation",
    panelId: "somacomarchy.conversation",
    displayName: "Conversation",
    sessionUuid: "7f3a91c2-44b1-8abc-9def-0123456789ab",
    state: "open", capabilities: []}]
  s.displayed = "i-conv-1"
  return s
}
