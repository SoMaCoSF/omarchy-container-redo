// SeatState — the container's own truth (the shipped
// State view's body, carried into the redo frame):
// identity, the update contract's standing, instances,
// the fleet rows as text, admission refusals, recent
// records, and the session timeline lookup. Every act
// below rides the same verbs the shipped panel's did.
// The redo adds one block: the board's removed cards are
// named here, with their restore — a removal is a board
// state, and its record lives where the operator can
// undo it.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Flickable {
  id: root
  contentWidth: width
  contentHeight: stateCol.implicitHeight
  clip: true
  ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

  property var panel: null
  readonly property var probe: panel ? panel.probe : null

  ColumnLayout {
    id: stateCol
    width: parent.width
    spacing: 10

    TextEdit {
      Layout.fillWidth: true
      text: "Container Redo — somacomarchy.container-redo "
        + (root.probe && root.probe.status
           && root.probe.status.plugin
           ? String(root.probe.status.plugin.version || "") : "")
        + " · " + (root.panel ? root.panel.pluginRoot : "")
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.bodyPx
      wrapMode: TextEdit.Wrap
    }

    TextEdit {
      Layout.fillWidth: true
      text: root.panel ? root.panel.updateGloss() : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.bodyPx
      wrapMode: TextEdit.Wrap
    }

    RowLayout {
      spacing: 8
      WedgeButton {
        label: "Check"
        block: LcarsHex.steel
        onClicked: root.panel.runUpdateCheck()
      }
      WedgeButton {
        label: "Update"
        block: LcarsHex.rust
        enabled: !!root.panel && !root.panel.updateBusy
          && root.panel.updateState() === "available"
        onClicked: root.panel.runUpdate()
      }
      TextEdit {
        Layout.fillWidth: true
        text: root.panel ? root.panel.updateVerdict : ""
        visible: text !== ""
        readOnly: true
        selectByMouse: true
        color: LcarsHex.peach
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.panel && root.panel.hiddenCardList.length > 0
      text: "Removed from the board (the readings still "
        + "resolve; the board skips these cards): "
        + (root.panel ? root.panel.hiddenCardList.join(", ") : "")
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }
    WedgeButton {
      visible: !!root.panel && root.panel.hiddenCardList.length > 0
      label: "Restore all cards"
      block: LcarsHex.steel
      onClicked: root.panel.restoreAllCards()
    }

    TextEdit {
      Layout.fillWidth: true
      text: "Instances — the switcher's truth. A session "
        + "UUID is minted at admission and rides every "
        + "receipt the session produces."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.probe ? root.probe.instances : []
      delegate: RowLayout {
        Layout.fillWidth: true
        spacing: 8
        TextEdit {
          Layout.fillWidth: true
          text: String(modelData.displayName || modelData.surface)
            + " · " + String(modelData.panelId || "")
            + " · session " + String(modelData.sessionUuid || "")
            + " · " + String(modelData.state || "")
          readOnly: true
          selectByMouse: true
          color: LcarsHex.ink
          font.family: LcarsHex.family
          font.pixelSize: LcarsHex.captionPx
          wrapMode: TextEdit.Wrap
        }
        WedgeButton {
          label: "Display"
          block: LcarsHex.steel
          visible: modelData.state === "open"
            && modelData.instanceId !== root.probe.displayedId
          onClicked: root.panel.displayInstance(
            String(modelData.instanceId))
        }
      }
    }

    TextEdit {
      Layout.fillWidth: true
      text: "Fleet — every panel in the index, graded "
        + "against this box. The board renders the "
        + "admissible rows as doors; the Fleet seat (in "
        + "hosted mode) renders these same rows with "
        + "their acts."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.probe ? root.probe.fleet : []
      delegate: TextEdit {
        Layout.fillWidth: true
        text: String(modelData.name || modelData.panelId || "")
          + " · " + String(modelData.state || "")
          + (modelData.installedVersion
             ? " · installed " + String(modelData.installedVersion)
             : "")
          + (modelData.indexVersion
             ? " · index " + String(modelData.indexVersion) : "")
          + (modelData.reason
             ? " — " + String(modelData.reason) : "")
        readOnly: true
        selectByMouse: true
        color: (modelData.state === "installed-unregistered"
                || modelData.state === "not-installed"
                || modelData.state === "package-route")
          ? Qt.darker(LcarsHex.ink, 1.6) : LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.probe && root.probe.refusals.length > 0
      text: "Admission refusals (receipted, never silent):"
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.probe ? root.probe.refusals : []
      delegate: TextEdit {
        Layout.fillWidth: true
        text: String(modelData.summary || "")
        readOnly: true
        selectByMouse: true
        color: "#c0392b"
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }

    TextEdit {
      Layout.fillWidth: true
      text: "Recent records — every act below carries its "
        + "session UUID in the log; read one back with "
        + "the session lookup."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.probe ? root.probe.recent : []
      delegate: TextEdit {
        Layout.fillWidth: true
        text: "#" + String(modelData.seq || "")
          + " " + String(modelData.act || "") + " — "
          + String(modelData.summary || "")
          + (modelData.sessionUuid
             ? " · session "
               + String(modelData.sessionUuid).substring(0, 8)
             : "")
        readOnly: true
        selectByMouse: true
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 8
      TextField {
        id: sessionField
        Layout.fillWidth: true
        placeholderText: "session UUID — read its timeline"
        text: root.panel ? root.panel.sessionLookup : ""
        onTextEdited: root.panel.sessionLookup = text
        onAccepted: root.panel.lookupSession()
      }
      WedgeButton {
        label: "Read timeline"
        block: LcarsHex.steel
        onClicked: root.panel.lookupSession()
      }
    }

    TextEdit {
      Layout.fillWidth: true
      visible: !!root.panel && root.panel.sessionResult !== null
      text: root.panel && root.panel.sessionResult
        ? (root.panel.sessionResult.found
           ? "session " + root.panel.sessionLookup + " — "
             + String(root.panel.sessionResult.count)
             + " receipted acts. The timeline covers "
             + "receipted acts through verbs; it is not a "
             + "screen recording."
           : "no records under session "
             + root.panel.sessionLookup)
        : ""
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      wrapMode: TextEdit.Wrap
    }

    Repeater {
      model: root.panel && root.panel.sessionResult
        && Array.isArray(root.panel.sessionResult.events)
        ? root.panel.sessionResult.events : []
      delegate: TextEdit {
        Layout.fillWidth: true
        text: String(modelData.ts || "") + "  "
          + String(modelData.act || "") + " — "
          + String(modelData.summary || "")
        readOnly: true
        selectByMouse: true
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }
    }
  }
}
