// BoardBody — the redo's HOME: the widget board
// (SOM-DOC-11066 §2, board-first). Sections of cards in
// wrapping Flows inside one Flickable: a narrower frame
// wraps cards to the next line, it never pushes a control
// off the edge. The data is the container's own machinery,
// unchanged: the probe's resolved fleet widgets (this
// tree's widgets.json), every registered surface's
// declared widgets and tiles, and the file-form widgets
// hosted through WidgetFile — the same readings the
// shipped container's strip and Fleet seat render, on the
// board's faces.
//
// A card the operator removed (the card menu's Remove
// from Board) is skipped here and named in the State
// seat; the removal is a board state in the panel's
// settings, never a data cut — the reading still
// resolves, and the fleet strip still carries it.
import QtQuick
import QtQuick.Layouts

Flickable {
  id: root
  contentWidth: width
  contentHeight: col.implicitHeight
  clip: true

  // [{...reading}] — probe-resolved declaration widgets.
  property var fleetWidgets: []
  // [{id, file, path, url, owner, missing}] — file form.
  property var fleetWidgetFiles: []
  // [{surface, name, code, version, state, family,
  //   displayed, grey, reason, widgets, widgetFiles}]
  property var tiles: []
  // Widget ids the operator removed from the board.
  property var hiddenCards: []
  // The W11/W12 center object for hosted file widgets.
  property var widgetCenter: null

  signal frameMenuRequested(real x, real y)
  signal cardMenuRequested(var card, real x, real y)
  signal tileMenuRequested(var tile, real x, real y)
  signal tileOpened(string surface)

  function isHidden(id) {
    return hiddenCards.indexOf(id) >= 0
  }

  // Declaration readings not carried by a file widget
  // (the dedupe law: a carried reading renders on the
  // file's face only) and not removed from the board.
  function declCards(rows) {
    var out = []
    var list = rows || []
    for (var i = 0; i < list.length; i++)
      if (!list[i].replacedBy && !isHidden(String(list[i].id)))
        out.push(list[i])
    return out
  }

  function fileCards(rows) {
    var out = []
    var list = rows || []
    for (var i = 0; i < list.length; i++)
      if (!isHidden(String(list[i].id))) out.push(list[i])
    return out
  }

  function code2(name) {
    var words = String(name || "?").split(/[\s\-]+/)
    if (words.length > 1)
      return (words[0].charAt(0) + words[1].charAt(0)).toUpperCase()
    return String(name || "?").substring(0, 2).toUpperCase()
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.RightButton
    onClicked: (mouse) => root.frameMenuRequested(mouse.x, mouse.y)
  }

  ColumnLayout {
    id: col
    width: root.width
    spacing: 12

    // ---------- FLEET ----------
    SectionRail {
      Layout.fillWidth: true
      title: "Fleet"
      count: root.declCards(root.fleetWidgets).length
        + root.fileCards(root.fleetWidgetFiles).length + " cards"
      family: LcarsHex.rust
    }
    Flow {
      Layout.fillWidth: true
      Layout.preferredHeight: implicitHeight
      spacing: 10
      Repeater {
        model: root.declCards(root.fleetWidgets)
        delegate: HexCard {
          code: root.code2(modelData.gloss)
          gloss: String(modelData.gloss || "")
          value: String(modelData.text || "")
          grade: String(modelData.grade || "unknown")
          source: String(modelData.source || "")
          family: LcarsHex.rust
          points: modelData.type === "series"
            ? (modelData.points || null) : null
          Repeater {
            model: modelData.type === "tally"
              ? (modelData.legs || []) : []
            delegate: Text {
              text: String(modelData.name || "") + " — "
                + String(modelData.text !== undefined
                         ? modelData.text
                         : (modelData.value !== undefined
                            ? modelData.value : ""))
              color: Qt.darker(LcarsHex.ink, 1.4)
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.captionPx
            }
          }
          onMenuRequested: (x, y) => {
            var p = mapToItem(root, x, y)
            root.cardMenuRequested(
              {kind: "decl", id: String(modelData.id),
               gloss: String(modelData.gloss || ""),
               surface: "", widget: modelData}, p.x, p.y)
          }
        }
      }
      Repeater {
        model: root.fileCards(root.fleetWidgetFiles)
        delegate: FileCard {
          widgetFile: modelData
          center: root.widgetCenter
          family: LcarsHex.rust
          onMenuRequested: (x, y) => {
            var p = mapToItem(root, x, y)
            root.cardMenuRequested(
              {kind: "file", id: String(modelData.id),
               gloss: String(modelData.id || ""),
               surface: "", widget: modelData}, p.x, p.y)
          }
        }
      }
    }

    // ---------- SURFACES ----------
    SectionRail {
      Layout.fillWidth: true
      title: "Surfaces"
      count: root.tiles.length + " doors"
      family: LcarsHex.steel
    }
    Flow {
      Layout.fillWidth: true
      Layout.preferredHeight: implicitHeight
      spacing: 8
      Repeater {
        model: root.tiles
        delegate: SurfaceTile {
          code: modelData.code
          name: modelData.name
          version: modelData.version
          state: modelData.state
          family: modelData.family
          displayed: !!modelData.displayed
          opacity: modelData.grey ? 0.75 : 1.0
          onOpened: root.tileOpened(String(modelData.surface))
          onMenuRequested: {
            var p = mapToItem(root, width / 2, height)
            root.tileMenuRequested(modelData, p.x, p.y)
          }
        }
      }
    }
    Flow {
      Layout.fillWidth: true
      Layout.preferredHeight: implicitHeight
      spacing: 10
      Repeater {
        model: {
          var out = []
          for (var i = 0; i < root.tiles.length; i++) {
            var cards = root.declCards(root.tiles[i].widgets)
            for (var j = 0; j < cards.length; j++)
              out.push({surface: root.tiles[i].surface,
                        family: root.tiles[i].family,
                        name: root.tiles[i].name,
                        reading: cards[j]})
          }
          return out
        }
        delegate: HexCard {
          code: root.code2(modelData.name)
          gloss: String(modelData.reading.gloss || "")
          value: String(modelData.reading.text || "")
          grade: String(modelData.reading.grade || "unknown")
          source: String(modelData.reading.source || "")
          family: modelData.family
          points: modelData.reading.type === "series"
            ? (modelData.reading.points || null) : null
          Repeater {
            model: modelData.reading.type === "tally"
              ? (modelData.reading.legs || []) : []
            delegate: Text {
              text: String(modelData.name || "") + " — "
                + String(modelData.text !== undefined
                         ? modelData.text
                         : (modelData.value !== undefined
                            ? modelData.value : ""))
              color: Qt.darker(LcarsHex.ink, 1.4)
              font.family: LcarsHex.family
              font.pixelSize: LcarsHex.captionPx
            }
          }
          onMenuRequested: (x, y) => {
            var p = mapToItem(root, x, y)
            root.cardMenuRequested(
              {kind: "decl", id: String(modelData.reading.id),
               gloss: String(modelData.reading.gloss || ""),
               surface: String(modelData.surface),
               widget: modelData.reading}, p.x, p.y)
          }
        }
      }
    }

    // ---------- AMBIENT ----------
    SectionRail {
      Layout.fillWidth: true
      title: "Ambient"
      count: {
        var n = 0
        for (var i = 0; i < root.tiles.length; i++)
          n += root.fileCards(root.tiles[i].widgetFiles).length
        return n + " cards"
      }
      family: LcarsHex.lavender
    }
    Flow {
      Layout.fillWidth: true
      Layout.preferredHeight: implicitHeight
      spacing: 10
      Repeater {
        model: {
          var out = []
          for (var i = 0; i < root.tiles.length; i++) {
            var files = root.fileCards(root.tiles[i].widgetFiles)
            for (var j = 0; j < files.length; j++)
              out.push({surface: root.tiles[i].surface,
                        family: root.tiles[i].family,
                        widget: files[j]})
          }
          return out
        }
        delegate: FileCard {
          widgetFile: modelData.widget
          center: root.widgetCenter
          family: modelData.family
          tall: true
          onMenuRequested: (x, y) => {
            var p = mapToItem(root, x, y)
            root.cardMenuRequested(
              {kind: "file", id: String(modelData.widget.id),
               gloss: String(modelData.widget.id || ""),
               surface: String(modelData.surface),
               widget: modelData.widget}, p.x, p.y)
          }
        }
      }
    }
  }
}
