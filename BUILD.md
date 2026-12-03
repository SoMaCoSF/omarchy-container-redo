<!-- Ghost Catalog: SOM-DOC-11066-v1.0.0 | somacomarchy.container-redo | SoMaCoSF -->

# Container Redo — build record (SOM-DOC-11066)

Founder order 2026-12-03 ~04:28 PT, restating an order he
counts as given many times: remake the panels to the new
UX. Spec: SOM-DOC-11066 (the container-redo proposal —
REDO-SPEC.md + the QML kit + fourteen renders), consuming
the SOM-DOC-11065 LCARS-HEX direction. The functional laws
of SOM-DOC-11054 / SOM-DOC-11056 carry entire: every verb,
the probe truth, admission, the capability registry, the
session receipts — the machinery is the shipped
container's, copied tree-and-bin and re-identitied, not
re-implemented. What the redo rebuilds is the frame and
the home.

The old container (somacomarchy.container 0.5.2) stays
live and untouched. The redo ships as its own identity —
somacomarchy.container-redo, its own version line from
0.1.0, its own state directory — a CANDIDATE in the fleet
index. The swap is the founder's call, on his box.

```mermaid
flowchart LR
  subgraph redo["somacomarchy.container-redo"]
    LOADER["Panel.qml — the stable loader"]
    FRAME["ui/RedoPanel.qml — the LCARS-HEX frame"]
    BOARD["BoardBody — the widget board (home)"]
    HOST["HostedBody — true content hosting"]
    PROBE["bin/container-probe — the one truth"]
  end
  LOADER -->|"follows build/current.json"| FRAME
  FRAME --> BOARD
  FRAME --> HOST
  FRAME --> PROBE
  STAGE["bin/container-stage-ui"] -->|"copies ui/ to build/ui-VERSION"| LOADER
  UPD["bin/container-update"] -->|"install, then stage"| STAGE
```

## The build, clause by clause against the spec

**§1.1 — Close anchored to the frame's top-right corner,
in NO layout.** Built as specified: the close control is
a direct child of the panel root, positioned by anchors
(top/right, 14px), z 30, after the frame's layout in
document order. Structural test:
`test_close_is_anchored_outside_any_layout`. Render
proof: floor-768.png — at the floor width the band clips,
the cards wrap, and the ✕ sits untouched at the corner.

**§1.2 — The DataBand is the only flexible element of
the top bar.** Built: the top bar is cap cell, Surfaces
wedge, DataBand (the sole Layout.fillWidth), Update
wedge, with the right margin (52px) reserving the Close
corner. The band carries the strip's readings (the
shipped §11 model: fleet readings, then the displayed
surface's, deduped against file-carried readings) and
clips at its edge — it never negotiates. Structural
test: `test_band_is_the_only_flexible_topbar_element`.

**§1.3 — The seat rail.** The kit's SeatRail is a
horizontal LCARS bar (a RowLayout: elbow cap, seat
wedges, the notice running along the bar), and the build
follows the kit: the rail rides under the top bar, full
width. Seats are mode-shaped — board mode: Board ·
State · Docs; hosted mode: Board · Content · State ·
Fleet · Settings · Docs — exactly the renders' two
rails. The seat chords (Ctrl+Alt+Shift+1..5) keep their
SOM-DOC-11058 canonical order (Content, State, Fleet,
Settings, Docs) regardless of which seats the current
rail shows.

**§1.4 — Overlays confined to the body region; no stock
popups.** Built: the three context menus, the switcher
layer, and the keys layer are all parented inside the
body region item; a structural test walks every QML
file in ui/ and fails on any stock Popup / ComboBox /
Dialog / Menu type. The shipped panel's keys Popup is
re-homed as the in-layout KeysLayer. Menus re-clamp on
frame resize.

**§2 — BOARD-FIRST home.** Built: every summon lands on
the board (handleOpen → view "board"); a persisted
displayed instance does not steal the home. The board
is the proposal's three sections over real machinery:
FLEET (this tree's resolved readings + its file-form
widget), SURFACES (a door tile per registered surface,
greyed fleet rows with their reasons, then every
surface's declared readings as cards), AMBIENT
(file-form widgets at tall card height). Acts that mean
"show me this" (a tile pick, a switcher pick, a fleet
admit/open) land on the Content view; inspection acts
(a State-seat Display) do not move the view.

**The context-menu grammar.** Built as the kit renders
it: card / surface / frame menus; rows are verb, gated
(with the GATED chip), current (gold), or
disabled-with-reason (the reason on the face, under the
verb). Every verb row fires a real act of the machinery:
Open Card, capability invocations from the registry
(gated invocations pass --human-present — the menu pick
IS the human's act, the select-to-act doctrine),
Refresh, Remove from Board (a board state in the
panel's settings, restorable in State — never a data
cut), Open / Detach / Duplicate / Capture / Update /
Close Instance on surfaces, and the frame's Board /
Switch Surface… / Update All / Keys / Font / Close
Panel. Menu glosses are capped at the row's measure —
a long gloss overflows the kit's wedge, measured in the
first menu renders and fixed at the builder.

**The switcher layer.** Built: the kit's layer hangs in
the body region (top-left, under the Surfaces wedge,
which goes gold while it is open), over a transparent
click-away catcher — no dimming, the board stays
visible around it, as rendered. The layer carries its
own Board row; the panel's rows are the surfaces:
registered doors, greyed rows with reasons, and
act-carrying greyed rows (Install / Update) that stay
pickable — the pick is the founder's tap for that act.

**Addition 1 — the stable loader + versioned QML path
(SOM-DOC-11067 capability 6).** Built: Panel.qml is a
stable loader and nothing else — a window, a FileView
(watchChanges) on build/current.json, and a Loader that
follows the pointer to build/ui-<version>/RedoPanel.qml.
bin/container-stage-ui copies ui/ → build/ui-<version>/
byte for byte and flips the pointer by rename;
bin/container-update runs the stage step against the
installed tree after its install step, and its verdict
now says the UI follows the pointer (a shell restart is
needed only if the loader itself changed). Without a
readable pointer the loader falls back to the ui/
source; a staged path that fails to load falls back
the same way, once. Panel.qml must stay byte-stable
across updates — it is the one file whose change still
needs a restart, and the update verdict names that
case.

**Addition 2 — the QML load gate from birth.** Built:
tests/qml_load_gate.py loads Panel.qml, Service.qml,
and ui/RedoPanel.qml under the fleet qml-rig and fails
on component errors and on the invalid-assignment
warning class (the Forma 0.4.3 pattern, fleet law as of
2026-12-03). tests/test_stage_ui.py proves the stage
byte-identical, the pointer flipped, the stage
idempotent. tests/test_redo_frame.py proves the §1
structural laws against the built sources.

## Divergences from the renders, named

1. **Close is an anchored ✕**, where the proposal's
   renders show a CLOSE wedge at the top bar's right
   end. The spec's §1.1 (anchored, in no layout) governs
   over the render's wedge; the position and the
   untouchability are the render's.
2. **The kit's menu type is renamed RedoMenu** in the
   build (file ui/RedoMenu.qml): Qt 6.9's
   QtQuick.Controls exports its own ContextMenu type,
   and the explicit import wins the name — the kit's
   type silently resolved to the stock control and
   could not be created. The rename also removes the
   collision on any newer shell Qt.
3. **The menu's picked signal carries the whole row**,
   not the label: the build's menus are data-driven,
   and a label cannot name the act a row fires.
4. **The DataBand carries readings, not a hex keymap.**
   An early build draft put the displayed surface's
   keymap in the band; the kit's DataBand is the strip
   band (value + gloss chips), and the build follows
   the kit. The keymap lives in the keys layer, as the
   shipped panel's did.
5. **The dock carries a thread strip** above the ask
   row, visible only while the displayed instance's
   thread is non-empty; the renders' dock is this dock
   at rest (empty thread, strip collapsed to zero
   height). The ask lane's turns must render in-frame;
   there is nowhere else honest to put them.
6. **The cap cell shows the container's own identity**
   (CT · Container) in board mode, where the render
   shows the board's (BD · Board). Hosted mode shows
   the displayed surface's code and name, as rendered.
7. **Fleet/Settings seats exist in board mode** via
   chords and the State seat's fleet text, though the
   board-mode rail shows only Board · State · Docs (as
   rendered). The hosted rail carries all six seats.
8. **Seat bodies use WedgeButton acts and Controls
   inputs** in the frame's palette; the shipped seats'
   bodies were Controls throughout. The frame chrome
   is the kit's; the seats are working surfaces, and
   their acts wear the frame's wedges.
9. **Font scale is real**: the frame menu's Font row
   opens Settings, where the scale cycles
   0.90 / 1.00 / 1.10 / 1.25 through the LcarsHex
   singleton (every size derives from it), persisted as
   the panel's fontScale setting — a settings key the
   redo's lib adds, with hiddenCards, to the shipped
   SETTING_DEFAULTS.

## Defects found by exercise, fixed in the build

- **The Loader guard poison** (HostedBody.loadFor): a
  strict QUrl !== "" comparison is true even for the
  empty URL, so a first call with a not-yet-resolved
  content path latched the guard and refused every
  later call — hosted content never loaded. Found by
  the hosted render (identity line, black body); fixed
  by comparing as strings, and by the body driving its
  own load from its bindings.
- **The containerContext cascade race**: a local
  content component loads synchronously inside the
  displayed-change cascade, before the panel's derived
  bindings (displayedSession) re-evaluate — the context
  carried an empty session UUID. Fixed by reading every
  context field from the displayed object itself.
- **Menu gloss overflow** and **menu position
  clamping** (above): both measured in renders, both
  fixed at the builder / on resize.

## Verification, at the level it was performed

- Suite: the inherited machinery suite + the stage
  suite + the frame-law suite + the QML load gate —
  tallies in the ship report; the suite runs in the
  tree and in a fresh clone.
- Renders READ, all fourteen of the proposal's shots
  re-made against the built frame (renders/): board at
  1440/1280/1024/930, floor-768 (Close untouched at the
  corner — the money shot holds), hosted at 1280/930
  (the stub content is a fixture; the hosting, identity
  line, and context are the real machinery's), the
  switcher, and the three menus at 1280 and 930.
- One LIVE render (renders/live-board-1280.png): the
  stable loader + the real probe against the rig's
  fixture box — twelve doors graded from the live fleet
  index, the preflight fixture's real NOT READY
  verdict, the fleet-state card's face computed from
  the real index. The probe landed in ~16s under this
  VM's contention (1.4s standalone, cold state).
- NOT verified: device feel on OMEN-02 (the box is the
  acceptance grade for input, persistence, and the
  shell's real Qt), the update act end-to-end on the
  box, and a real surface's content hosted at full
  size (the fixture's conversation/preflight trees
  carry stub content in the rig).

## OPEN

- The swap (retiring somacomarchy.container in favor
  of the redo) is the founder's call after the box
  grade; both panels coexist until then.
- The fleet index row for this candidate is Witness's
  act, not the build's.
