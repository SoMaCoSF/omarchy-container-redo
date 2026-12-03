# Container Redo — somacomarchy.container-redo

The LCARS-HEX rebuild of the Somacomarchy container
(SOM-DOC-11066; spec and renders in the build record,
BUILD.md). The machinery is the shipped container's,
carried entire — admission, the session UUID, the
capability registry, the probe truth, every verb
(SOM-DOC-11054 / SOM-DOC-11056). What changed is the
frame and the home:

- **Board-first.** Every summon lands on the widget
  board: the fleet's readings and every surface's
  declared widgets as hex cards, in Fleet / Surfaces /
  Ambient sections. Hosted content is one seat among
  six, never the home.
- **The frame.** A cap cell naming the surface in hand,
  a Surfaces wedge, the DataBand (the top bar's only
  flexible element — the strip's readings, clipping at
  its edge), an Update wedge, the seat rail, and Close
  anchored to the frame's top-right corner in no
  layout: at the 768 floor the band clips and the cards
  wrap; the corner never moves.
- **The menu grammar.** Right-click a card, a surface,
  or the frame: verb rows, gated rows, the current row
  in gold, and disabled rows carrying their reason on
  their face. Every row fires a real act.
- **The switcher layer** hangs in the body region —
  overlays never leave it, and there are no stock
  popups anywhere in the frame.

The redo is a CANDIDATE beside the live container
(somacomarchy.container), with its own identity, state
directory, and version line. Both coexist; the swap is
the founder's call after the box grade.

## The stable loader

Panel.qml is a stable loader and nothing else. The
real frame lives in ui/ and is staged, byte for byte,
to build/ui-<version>/ by bin/container-stage-ui, which
flips build/current.json by rename. The loader follows
the pointer (watchChanges), so an update lands on the
panel's next load — a shell restart is needed only if
the loader itself changed, and the update verdict says
which case it is. Without a readable pointer the loader
falls back to the ui/ source.

## Install

```
omarchy plugin add https://github.com/SoMaCoSF/omarchy-container-redo --enable
```

## Development

- Edit ui/, then `bin/container-stage-ui` (or let
  bin/container-update stage on install).
- `python3 -m unittest discover -s tests` — the
  machinery suite, the stage suite, the frame-law
  suite, and the QML load gate (every surface loads
  under the fleet qml-rig; instantiation-killing
  warnings fail the suite).
- renders/ holds the built frame's shots at
  1440/1280/1024/930/768, read before ship.
