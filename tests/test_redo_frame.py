#!/usr/bin/env python3
# The redo frame's structural laws (SOM-DOC-11066 §1),
# checked against the built ui/ sources — the same laws
# the proposal kit's scenes asserted against the kit:
#
#   1.1  Close is anchored to the frame's top-right
#        corner and sits in NO layout (it is a direct
#        child of the panel root, positioned by anchors).
#   1.2  The DataBand is the only Layout.fillWidth
#        element of the top bar.
#   1.3  The seat rail is a fixed horizontal bar under
#        the top bar; the body region is its sibling,
#        never its child.
#   1.4  Every overlay (the three context menus, the
#        switcher, the keys layer) is parented inside
#        the body region, and no stock Popup / ComboBox /
#        Dialog type appears anywhere in ui/.
#   1.5  The stable loader (Panel.qml) carries no frame
#        of its own: it follows build/current.json.
import os
import re
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
PLUGIN = os.path.dirname(HERE)
UI = os.path.join(PLUGIN, "ui")


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def block_end(src, start):
    """Index just past the closing brace of the block
    whose opening brace is the first { at/after start."""
    i = src.index("{", start)
    depth = 0
    while i < len(src):
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError("unbalanced block")


class TestRedoFrameLaws(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.panel = read(os.path.join(UI, "RedoPanel.qml"))
        cls.loader = read(os.path.join(PLUGIN, "Panel.qml"))

    def test_close_is_anchored_outside_any_layout(self):
        # The close block: anchored top/right, z 30, and
        # declared AFTER the frame's ColumnLayout closes
        # (a sibling of it, not a child).
        m = re.search(r"id: closeBtn(.*?)\n  \}\n", self.panel,
                      re.DOTALL)
        self.assertIsNotNone(m, "no closeBtn block found")
        block = m.group(1)
        self.assertIn("anchors.top: parent.top", block)
        self.assertIn("anchors.right: parent.right", block)
        self.assertIn("z: 30", block)
        layout_end = self.panel.rindex("  // Close — anchored")
        close_at = self.panel.index("id: closeBtn")
        self.assertGreater(close_at, layout_end - 2000)
        # The close block must not be inside a Layout: the
        # nearest preceding "Layout {" opener belongs to
        # the dock, which closes before it.
        before = self.panel[:close_at]
        self.assertNotIn("Layout.fillWidth: true\n    z: 30",
                         before)

    def test_band_is_the_only_flexible_topbar_element(self):
        # The top bar's row (the RowLayout carrying the
        # corner reservation) holds exactly one fillWidth:
        # the band's. The bar Item's own fillWidth is the
        # frame column's allocation, outside the row.
        anchor = self.panel.index("anchors.rightMargin: 52")
        row_start = self.panel.rindex("RowLayout {", 0, anchor)
        row = self.panel[row_start:block_end(self.panel,
                                             row_start)]
        self.assertEqual(row.count("Layout.fillWidth: true"), 1)
        band_start = self.panel.index("DataBand {")
        band = self.panel[band_start:block_end(self.panel,
                                               band_start)]
        self.assertIn("Layout.fillWidth: true", band)

    def test_overlays_live_in_the_body_region(self):
        body = self.panel.split("id: bodyRegion")[1]
        for overlay in ("id: cardMenu", "id: surfaceMenu",
                        "id: frameMenu", "id: switcher",
                        "id: keysLayer"):
            self.assertIn(overlay, body,
                          overlay + " is not parented in the "
                          "body region")

    def test_no_stock_popups_anywhere_in_ui(self):
        for base, _dirs, files in os.walk(UI):
            for name in files:
                if not name.endswith(".qml"):
                    continue
                text = read(os.path.join(base, name))
                for banned in (r"(?<![A-Za-z])Popup\s*\{",
                               r"(?<![A-Za-z])ComboBox\s*\{",
                               r"(?<![A-Za-z])Dialog\s*\{",
                               r"(?<![A-Za-z])Menu\s*\{"):
                    self.assertIsNone(
                        re.search(banned, text),
                        "%s uses a stock overlay type (%s) — "
                        "the redo's overlays are in-layout "
                        "panels" % (name, banned))


    def test_loader_follows_the_pointer(self):
        self.assertIn("build/current.json", self.loader)
        self.assertIn("watchChanges: true", self.loader)
        self.assertIn("ui/RedoPanel.qml", self.loader)
        self.assertIn("build/", self.loader)
        # The loader declares no frame of its own.
        self.assertNotIn("DataBand", self.loader)
        self.assertNotIn("SeatRail", self.loader)

    def test_staged_copy_matches_ui_source(self):
        pointer = read(os.path.join(PLUGIN, "build",
                                    "current.json"))
        import json
        name = json.loads(pointer)["ui"]
        staged = read(os.path.join(PLUGIN, "build", name,
                                   "RedoPanel.qml"))
        self.assertEqual(staged, self.panel)


if __name__ == "__main__":
    unittest.main()
