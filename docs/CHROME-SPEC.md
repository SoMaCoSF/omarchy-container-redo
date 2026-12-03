<!-- SOM-DOC-11062-v1.0.0 -->
<!-- Ghost Catalog: SOM-DOC-11062 | Container Chrome Spec — the container's own button grammar, verb placement law, and font system | SoMaCoSF -->

# CONTAINER CHROME SPEC

**Premise.** The container is the fleet's one window, and its
frame is currently borrowed: every button the operator
touches is a stock shell control, the type is whatever the
shell theme says it is, and the operator cannot change the
font anywhere. This spec gives the container its own chrome
— one button grammar, a law for where verbs live, and a
font system the operator controls — specified and rendered
before any build. **Spec + rendered proposal only. No code
in the shipped panel changes under this document; the build
is a separate dispatch on the founder's word.**

**Reading path.** §1 is the audit (what the shipped chrome
actually is, from source). §2–§5 are the laws (button
grammar, verb placement, the font system, seat tabs). §6
is how this reaches the fleet's panels later. §7 is the
rendered proposal — the pictures are the deliverable the
founder reacts to. §8 is what stays his call.

```mermaid
flowchart LR
  subgraph HEADER["header row — one row, four groups, fixed order"]
    direction LR
    MARK["hex mark<br/>(gold = live)"] --> SW["switcher<br/>chrome field"]
    SW --> SV["SURFACE VERBS<br/>Capture · Detach · Duplicate"]
    SV --> MID["widget strip readings<br/>+ identity line (elides)"]
    MID --> CV["CONTAINER VERBS<br/>Keys · Close"]
  end
  subgraph SEATS["seat row"]
    direction LR
    T1["Content"] --- T2["State"] --- T3["Fleet"] --- T4["Settings"] --- T5["Docs"]
    T5 --- NOTE["notice line"]
  end
  HEADER --> SEATS
  SEATS --> BODY["hosted surface / seat body<br/>+ docked conversation box"]
  SET["Settings seat: FONT controls"] -. "fontFamily + fontScale<br/>persisted, applied live" .-> HEADER
  SET -. "containerContext.fonts / center.fonts" .-> BODY
```

**Supersession (2026-12-03).** The VISUAL direction of
this spec — the ChromeButton's radius-3 grey face and
its button-carried hex tick (§2 CB2/CB3) — is superseded
by **SOM-DOC-11065** (the LCARS-HEX chrome grammar:
color blocks, the wedge rail, hex tiles for identity),
on the founder's word of 2026-12-03 ~01:27 PT. This
spec's functional laws stand unchanged and are carried
by 11065 entire: VP (placement), FS (the font system),
STG (seats and chords), CB1 (height), CB4's disabled
rule, CB7 (no stock controls), and the v0.5.1 header
budget. Read 11065 for how the container looks; read
this document for where things go and how type works.

## 1. THE AUDIT — the shipped chrome, from source

Read against the v0.3.2 bytes (container repo `dfee97a`;
Panel.qml, 2,254 lines). Counts are grep-provable on those
bytes.

| element | what it is today | evidence | violation |
|---|---|---|---|
| hex mark | ours — Canvas hexagon, 22 px, gold stroke when an instance is live | Panel.qml `hexMark` | none — the one compliant element; the grammar below is built around it |
| switcher | stock `ComboBox` (QtQuick.Controls), 340 px, shell-themed popup | `switcher` in the header row | stock chrome; its popup is a separate shell surface (the v0.3.3 defect class) |
| header verbs — Capture, Detach, Duplicate | stock `Button` ×3, bare `text:` + `onClicked:`, no background, no contentItem, no height | header row, after the identity line | **stock, oversized, and misplaced**: surface verbs sitting in the window-controls row at the far right (founder, 2026-12-03 ~00:41 PT) |
| header verbs — Close, Keys | stock `Button` ×2, same bare form | header row, far right | stock chrome (placement is correct — they are the container's own verbs) |
| seat tabs — Content, State, Fleet, Settings, Docs | stock `Button` ×5; selection shown by the stock `highlighted` property | `seatRow` | stock chrome; `highlighted` paints the shell's accent treatment across the whole button — accent as upholstery, not as the live tick |
| every other button (Fleet row acts, heal offers, Ask, State/Docs acts) | stock `Button` — **21 `Button {` in the file, zero styled** | the file's only `background: Rectangle` belongs to the Keys *popup's backdrop*, not to any button | the container owns no button at all |
| Settings controls | stock `ComboBox` (capture kind), stock `TextField` | Settings seat | stock chrome inside our own seat |
| widget strip | ours — read-only TextEdit chips, grade on the face | §11 strip | grammar-compliant; but its type comes from the shell (below) |
| identity line | ours — TextEdit, caption size | header row | compliant in kind; sized by the shell's font (below) |
| **fonts** | **the shell's, entirely.** Sizes are `Style.font.body` = 13 / `Style.font.caption` = 11 from the `qs.Commons` Style singleton; `font.family` is set **nowhere** in the tree (grep count 0), so the family is whatever the shell theme renders | Panel.qml throughout; rig stub Style.qml mirrors the two sizes | **no operator control exists**: no family choice, no size control, no setting, no persistence — the founder's "you never included the font changing" is literally true |
| fonts → hosted content | `containerContext` carries `{surface, panelId, instanceId, sessionUuid, pluginRoot, capabilities}` — **no fonts field** | `onContentLoaded()` | hosted surfaces cannot inherit the operator's type even in principle |
| fonts → widgets | the one-file widget contract (SOM-DOC-11059/11060) carries `center.fonts` from its origin hosts; the container does not pass it | the contract vs the tree | the contract field exists and we do not honor it |

Sizes, stated at their grades. In the rig's default Qt
style (render: `chrome-proposal/renders/before-current-chrome.png`),
the stock seat buttons stand ~27–30 px tall against the
13 px body text around them, and the header row
over-subscribes so completely that the five header verbs
fall off the right edge of a 1440 px window. On the
founder's box the shell theme renders the same stock
controls dark (his 2026-12-03 ~00:37 PT screenshot): chunky
rounded rectangles, roughly twice the height of the mono
text they sit beside, with the shell's corner radius
(Style.cornerRadius = 12) — a different product's chrome
bolted onto a dense mono instrument. The founder's verdict
covers both renderings: "the buttons at the top are big
buttons and not a function of the container… everything
with the ux of these panels is not modern and not working
yet."

## 2. THE BUTTON GRAMMAR (CB)

One component — **ChromeButton** — hand-rolled
(Rectangle + Text + MouseArea, **no QtQuick.Controls**), so
no shell theme can restyle it. Every verb, seat, row act,
chip-select and the Ask button use it. Nothing else in the
chrome is a button.

- **CB1 — size.** Height = caption size × 2.1, floored at
  22 px (24 px at the 1.0 scale's 11 px caption → rendered
  23–24 px): one text line plus air, never the stock
  control's double-height. Horizontal padding 8 px a side.
- **CB2 — type.** The chrome font (§4), caption size,
  foreground `#d8d2c0` on the matte surface `#14171b`,
  border `#2b3033`, corner radius **3** (the fleet's flat
  matte, not the shell's 12 px pill).
- **CB3 — the hex tick.** A 9–10 px hexagon outline at the
  label's left, the hex mark's small sibling. Idle =
  outline in muted grey. **Active = filled gold `#C9A227`** —
  the tick is the only gold a button may carry, and gold
  still means live/active only. A button that is a pure
  value (a size step, a kind) may suppress the tick; a
  button that is a state (a seat, a selected family) never
  does.
- **CB4 — states.** Normal (above); hover (fill lightens
  one step, border brightens); active/selected (tick filled
  gold, label brightens to `#efe9d6`, border `#4a5058`);
  disabled (opacity 0.55, label `#5c574c`, tick outline
  dimmed — **visible and greyed, never hidden**, per VP4);
  keyboard focus (border brightens + tick outline brightens
  — focus is visible without a stock focus rectangle).
- **CB5 — gold discipline.** Per header row: the live hex
  mark + at most one filled tick per button group (the
  current seat in the seat row; the staged family in
  Settings). Widget values and verdict words keep their
  grade colors; none of them is gold.
- **CB6 — the switcher is a chrome field**, not a stock
  ComboBox: a CB-surfaced field (same fill/border/radius,
  caption type, chevron glyph) whose list opens **in
  layout** (the v0.3.3 hand-rolled direction — no popup
  surface, so the popup-geometry defect class stays dead).
- **CB7 — no stock controls in chrome.** A future element
  that reaches for `Button`, `ComboBox`, `TextField` or
  `Switch` from QtQuick.Controls in the header, seat row,
  or Settings seat fails review under this spec; the
  structural tests gain a grep guard for it (the v0.3.2
  header-structure precedent).
- **CB8 — text stays selectable where it is text.** Buttons
  are buttons; readings, identity and notices keep the CT7
  selectable-TextEdit discipline unchanged.

## 3. VERB PLACEMENT LAW (VP)

The header is one row of four groups in fixed order (the
mermaid above): **mark + switcher → surface verbs → strip
+ identity → container verbs.**

- **VP1 — surface verbs live with the surface.** Capture,
  Detach, Duplicate — and any future verb whose object is
  the displayed surface — sit immediately right of the
  switcher. They are read as part of the instance's name,
  not as window furniture.
- **VP2 — container verbs live at the far edge.** Keys,
  then Close, Close last. Their object is the container
  itself; the far edge is the window's edge, and that is
  where window business belongs.
- **VP3 — nothing crosses.** No surface verb may sit in
  the far-edge group; no container verb may sit in the
  surface group. Capture in the window row — the founder's
  "the capture is still in a weird spot" — is the canonical
  violation this law exists to prevent.
- **VP4 — a verb without its capability stays, greyed,
  with its reason.** A surface that declares no `capture`
  shows Capture disabled (CB4), and the seat row's notice
  line states why ("the displayed surface declares no
  capture capability"). A vanished verb teaches nothing; a
  greyed one teaches the registration.

## 4. THE FONT SYSTEM (FS)

Operator font changing as a first-class feature: the
operator picks the family and the size scale; the
container persists the pair, renders all of its chrome in
it, and hands it to everything it hosts.

- **FS1 — families are probed, never assumed.** The
  container probe gains a `fonts` block: the box's
  installed monospace families (`fc-list :spacing=100
  family`, deduplicated, sorted). Probe failure degrades
  to a stated fallback list (the shell's own mono + the
  generic `monospace`), with the failure named in the
  Settings seat — never a silent assumption. The mock's
  families (DejaVu Sans Mono, Liberation Mono, Noto Mono)
  are this VM's probe result; the founder's box will list
  its own.
- **FS2 — size is a scale, not a size.** Steps
  **0.85 · 0.9 · 1.0 · 1.1 · 1.25 · 1.4** applied to the
  base pair (body 13, caption 11 at 1.0, each derived size
  rounded). One knob, every chrome size derived — no
  per-element sizes anywhere.
- **FS3 — the controls live in the Settings seat.** A FONT
  section: the family as ChromeButton chips (the staged
  family carries the gold tick), the scale as chips, a
  **preview block** rendering two live lines (a body line
  and the identity line at caption) in the staged pair,
  and an **Apply** button. Staging is not applying: the
  chrome keeps the applied pair until Apply.
- **FS4 — persistence.** `fontFamily` + `fontScale` ride
  the container's existing settings path (the probe's
  settings + the Settings seat's save verb) into the
  container state dir. Reopen = the operator's type, the
  positional-state discipline applied to type.
- **FS5 — one font object.** The panel holds a single
  font object — `{family, scale, bodyPx, captionPx}` —
  and **every** chrome text element binds it: header,
  strip, seats, notices, Fleet rows, State, Docs, the
  docked conversation box's chrome. A text element that
  names its own family or a raw pixel size fails review
  (the CB7 grep guard extends to `font.family` /
  `font.pixelSize:` literals outside the font object).
- **FS6 — passage to hosted content and widgets.** At
  `onContentLoaded`, `containerContext.fonts` = the font
  object. File widgets receive the same object as
  `center.fonts` — the field the one-file contract
  (SOM-DOC-11059/11060) already carries, honored here for
  the first time. Apply re-injects the context; a surface
  that binds `containerContext.fonts` reactively re-renders
  live, a surface that reads it once picks it up on next
  display — the surface's choice, stated in its
  registration notes, never a silent half-state.
- **FS7 — the header budget.** Bigger type must not push
  verbs off the row (the audit's overflow, and the
  founder's 0.3.0–0.3.2 geometry defects, are this law's
  receipts). As the applied scale grows, the header sheds
  in a named order: **(1)** widget-strip glosses (a reading
  keeps its value, loses its caption); **(2)** the identity
  line's width floor (the switcher already carries the
  short identity); **never** the verbs, the seats, or the
  mark. The 1.25 render in §7 is this law operating.
- **FS8 — inheritance out of the container.** A surface
  detached or summoned standalone *through the container*
  receives the font pair in its door payload; a panel that
  reads it applies it to its own chrome. Panels summoned
  any other way keep their own habits until §6's adoption
  is ruled.

## 5. SEAT TAB GRAMMAR (STG)

- **STG1.** Seats are ChromeButtons (CB), in the declared
  order Content · State · Fleet · Settings · Docs.
- **STG2.** The current seat = filled gold tick + bright
  label (CB4 active). Exactly one seat is active; the
  stock `highlighted` rendering is retired with the stock
  button.
- **STG3.** Chords do not move: Ctrl+Alt+Shift+1–5 in
  declared order (SOM-DOC-11058 as amended by the Fleet
  seat), Ctrl+/ for Keys. The grammar changes faces, not
  hands.

## 6. FLEET ADOPTION NOTE — propagation, not redesign

This pass designs the **container's** chrome only. The
fleet's panels keep their current tab/button habits; no
panel is redesigned here. The propagation path, in order:

1. **Inheritance (FS8)** — any panel summoned through the
   container can receive the operator's font pair with no
   panel-side redesign: the payload carries it, the panel
   applies it if it reads it.
2. **The component is portable.** ChromeButton is a single
   QML file with no container dependencies (family + size
   in, click out); a panel adopting it takes the file, not
   the container.
3. **The ruling is a later standard pass.** Whether the
   fleet's panels adopt ChromeButton and the font object
   natively — and what that does to SOM-DOC-11033's tab
   grammar clauses — is a Panel Standard amendment,
   decided on its own evidence (this spec + the box's
   verdict on the container build), not smuggled into this
   document.

## 7. THE RENDERED PROPOSAL

Mock scenes (standalone QML, hand-rolled components only)
under `container-panel/chrome-proposal/`, rendered through
the fleet's qml-rig (`omarchy-plugin/qml-rig/render.py`,
PySide6 offscreen + stub shell modules) at 1440×900 and
**read by the author**; two layout iterations were needed
and are recorded in the proposal README. Rig state, stated
plainly: the rig renders in-window layout faithfully; it
cannot model the box's shell theme, which is why the
audit's component facts are taken from source and its
sizes from both renderings. (Rig note: on this VM the rig
needed `LD_LIBRARY_PATH` pointed at GLVND/Mesa libraries
extracted under `qml-rig/syslibs/` — recorded in the
proposal README so the next crew does not rediscover it.
The rig's current Panel.qml no longer loads — a `FileView`
type from the in-flight file-widget work is unstubbed;
the audit's before-render was therefore made from the
v0.3.2 worktree bytes, which is also the honest baseline:
those are the bytes the founder's critique describes.)

| render | what it shows |
|---|---|
| `renders/before-current-chrome.png` | the shipped v0.3.2 chrome in the rig: stock seat buttons, stock switcher, header verbs off the right edge — the audit's evidence |
| `renders/HeaderScene.png` | the proposal at the applied defaults (DejaVu Sans Mono, 1.0): verbs per VP, ChromeButtons throughout, Capture greyed with its notice (VP4) |
| `renders/SettingsScene.png` | the Settings seat: probed family chips (Liberation Mono staged), scale steps (1.25 staged), the staged-pair preview block, Apply; the existing Capture settings re-skinned in the same grammar |
| `renders/HeaderLargeScene.png` | the font system **applied** — Liberation Mono at 1.25 across all chrome, with FS7 operating: strip glosses shed, every verb still on the row |

## 8. OPEN — the founder's calls

1. **Build dispatch.** This spec ships nothing; the
   container build that implements CB/VP/FS/STG is a
   separate order.
2. **The scale step set** (FS2: 0.85–1.4 in six steps) —
   wider, narrower, or these.
3. **Close's face** — a labelled ChromeButton (as
   rendered) or the far-edge exception: a textless hex-×
   tick. The render takes the labelled form; the exception
   is his to grant.
4. **The fallback family list** (FS1) for a box where the
   probe fails — the shell's mono + generic `monospace`,
   or a named pair he prefers.
