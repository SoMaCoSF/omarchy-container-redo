// HostedBody — one hosted surface in the redo frame
// (SOM-DOC-11066 §2): the surface's declared content
// component, instantiated by a QML Loader at its absolute
// path in its own tree and handed the containerContext
// (OPEN-6, true content hosting — the mechanism is the
// shipped container's, unchanged). The identity line
// names the surface, its panel id, and the session UUID
// the container minted at admission. The artifact door
// (CT29-CT32) rides below the content when the surface's
// declared capabilities include it — the container
// invents no access a surface did not declare.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
  id: root

  // The RedoPanel root: context application and the
  // artifact verbs live there; this body is the frame's
  // hosted face.
  property var panel: null
  property var instance: null
  property var surface: null
  property string contentError: ""
  property var artifacts: []
  property string artifactText: ""
  property string artifactName: ""
  property string artifactNotice: ""

  signal artifactOpen(string name)
  signal artifactExport(string name)

  readonly property string sessionShort: instance
    ? String(instance.sessionUuid || "").substring(0, 8) : ""

  function contentItem() { return contentLoader.item }

  // The body drives its own loading from its bindings:
  // the panel's displayed-change handler can fire before
  // this body exists (the fixture lands during initial
  // binding evaluation), so the load cannot ride on the
  // panel's timing alone.
  onInstanceChanged: {
    if (instance)
      loadFor(String(instance.instanceId),
              surface ? String(surface.contentPath || "") : "")
  }

  Component.onCompleted: {
    if (instance)
      loadFor(String(instance.instanceId),
              surface ? String(surface.contentPath || "") : "")
  }

  function loadFor(instanceId, contentPath) {
    // Compare as strings: source is a QUrl, and a strict
    // QUrl !== "" is true even for the empty URL — the
    // first call can land before the surface registration
    // resolves (an empty path), and the poisoned guard
    // would refuse every later, correct call.
    if (String(contentLoader.source) !== ""
        && root._loadedFor === instanceId) return
    root._loadedFor = instanceId
    contentLoader.source = ""
    if (contentPath) contentLoader.source = "file://" + contentPath
  }
  property string _loadedFor: ""

  ColumnLayout {
    anchors.fill: parent
    spacing: 8

    TextEdit {
      Layout.fillWidth: true
      visible: root.instance !== null
      text: (root.surface
             ? String(root.surface.displayName
                      || root.surface.surface || "")
             : "")
        + " · session " + root.sessionShort + "… · "
        + (root.instance ? String(root.instance.panelId || "") : "")
      readOnly: true
      selectByMouse: true
      color: Qt.darker(LcarsHex.ink, 1.6)
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.captionPx
      // The identity line is one line by construction: it
      // clips, it never wraps into the content's space.
      wrapMode: TextEdit.NoWrap
    }

    TextEdit {
      Layout.fillWidth: true
      visible: root.instance === null
      text: "Nothing is contained yet. Surfaces that declare "
        + "a container section in their registration appear "
        + "in the switcher and on the board; picking one "
        + "admits it — the container checks the registration, "
        + "enforces the declared capability ceiling, and "
        + "mints the session UUID."
      readOnly: true
      selectByMouse: true
      color: LcarsHex.ink
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.bodyPx
      wrapMode: TextEdit.Wrap
    }

    TextEdit {
      Layout.fillWidth: true
      visible: root.contentError !== ""
      text: root.contentError
      readOnly: true
      selectByMouse: true
      color: "#c0392b"
      font.family: LcarsHex.family
      font.pixelSize: LcarsHex.bodyPx
      wrapMode: TextEdit.Wrap
    }

    Loader {
      id: contentLoader
      Layout.fillWidth: true
      Layout.fillHeight: true
      visible: root.instance !== null
      onLoaded: {
        if (item && root.panel)
          root.panel.applyContentContext(item)
      }
      onStatusChanged: {
        if (status === Loader.Error && root.panel)
          root.panel.contentLoadFailed()
      }
    }

    // The artifact door (CT29-CT32).
    ColumnLayout {
      Layout.fillWidth: true
      visible: root.instance !== null
        && ((root.instance.capabilities || [])
            .indexOf("artifacts") >= 0)
      spacing: 4

      TextEdit {
        Layout.fillWidth: true
        text: "Artifacts — "
          + (root.surface
             ? String(root.surface.displayName
                      || root.surface.surface || "")
             : "")
          + " (declared by the surface; the container "
          + "invents no access)"
        readOnly: true
        selectByMouse: true
        color: LcarsHex.ink
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }

      ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: 96
        clip: true
        model: root.artifacts
        delegate: RowLayout {
          width: ListView.view.width
          spacing: 8
          TextEdit {
            Layout.fillWidth: true
            text: String(modelData.label || "") + " · "
              + String(modelData.name || "") + " · "
              + String(modelData.size || 0) + " B"
            readOnly: true
            selectByMouse: true
            color: LcarsHex.ink
            font.family: LcarsHex.family
            font.pixelSize: LcarsHex.captionPx
            wrapMode: TextEdit.Wrap
          }
          Button {
            text: "Open"
            onClicked: root.artifactOpen(String(modelData.name))
          }
          Button {
            text: "Export"
            onClicked: root.artifactExport(String(modelData.name))
          }
        }
      }

      TextEdit {
        Layout.fillWidth: true
        visible: root.artifactNotice !== ""
        text: root.artifactNotice
        readOnly: true
        selectByMouse: true
        color: LcarsHex.peach
        font.family: LcarsHex.family
        font.pixelSize: LcarsHex.captionPx
        wrapMode: TextEdit.Wrap
      }

      Flickable {
        Layout.fillWidth: true
        Layout.preferredHeight: 130
        visible: root.artifactText !== ""
        contentWidth: width
        contentHeight: artifactView.implicitHeight
        clip: true
        ScrollBar.vertical: ScrollBar {
          policy: ScrollBar.AsNeeded
        }
        TextEdit {
          id: artifactView
          width: parent.width
          text: root.artifactText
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
}
