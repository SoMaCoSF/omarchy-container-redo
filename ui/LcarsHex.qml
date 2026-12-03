// LcarsHex — the LCARS-HEX theme singleton (SOM-DOC-11065).
// One object carries the whole grammar: palette, block
// hues, grades, type. Every chrome element binds it; a
// text or block that names its own color fails review
// (the FS5 discipline of SOM-DOC-11062, carried over).
//
// Palette law: dark matte always (estate base #0b0e0d).
// The LCARS block hues are the Okuda blocks SUBDUED —
// matte mid-tones carrying near-black text, never the
// broadcast brights. Gold #C9A227 is not a block hue: it
// is live / active / selected ONLY, and appears nowhere
// else in this object.
pragma Singleton
import QtQuick

QtObject {
  // ---- base (estate matte) ----
  readonly property color bg: "#0b0e0d"
  readonly property color panel: "#121417"
  readonly property color panelHi: "#181a1e"
  readonly property color ink: "#E8E6E1"
  readonly property color bodyText: "#d8d2c0"
  readonly property color muted: "#9A978E"
  readonly property color soft: "#565A60"
  readonly property color rule: "#2A2D31"

  // ---- the one signal ----
  readonly property color gold: "#C9A227"

  // ---- matte LCARS blocks (fill / dark text) ----
  readonly property color rust: "#BC7A45"     // surface verbs, Fleet section, rail
  readonly property color peach: "#C99A68"    // Docs seat, stale grade
  readonly property color steel: "#7E93A8"    // State seat, Surfaces section
  readonly property color lavender: "#8F86A8" // Fleet seat, Ambient section, identity tile
  readonly property color sage: "#8FA382"     // Settings seat
  readonly property color slate: "#66727F"    // container verbs (window furniture)
  readonly property color blockText: "#17130C"

  // ---- button states ----
  readonly property color disabledFill: "#3C3B37"
  readonly property color disabledText: "#6E6A5E"

  // ---- grades (never gold — CB5 carried over) ----
  readonly property color gradeOk: "#E8E6E1"
  readonly property color gradeStale: "#C99A68"
  readonly property color gradeAbsent: "#565A60"
  readonly property color gradeUnknown: "#B4552F"

  function gradeColor(grade) {
    return grade === "ok" ? gradeOk
      : grade === "loaded" ? gradeOk
      : grade === "stale" ? gradeStale
      : grade === "absent" ? gradeAbsent
      : gradeUnknown
  }

  // ---- type (the FS font object) ----
  // The scale is the frame's one type variable: the frame
  // menu's Font row cycles it (0.9 / 1.0 / 1.1 / 1.25),
  // persisted by the panel as its fontScale setting. Every
  // size below derives from it, so the whole grammar scales
  // as one object.
  property real fontScale: 1.0
  readonly property string family: "DejaVu Sans Mono"
  readonly property int bodyPx: Math.round(13 * fontScale)
  readonly property int captionPx: Math.round(11 * fontScale)
  readonly property int microPx: Math.round(10 * fontScale)
  // CB1 carried over: a block is one caption line plus air.
  readonly property int blockH: Math.max(22, Math.round(captionPx * 2.1))
}
