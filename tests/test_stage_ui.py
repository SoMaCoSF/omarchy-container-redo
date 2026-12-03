#!/usr/bin/env python3
# The versioned-UI stage (SOM-DOC-11066 / SOM-DOC-11067
# capability 6): bin/container-stage-ui copies ui/ into
# build/ui-<manifest version>/ byte for byte and flips
# build/current.json to it; --check verifies the pointer
# against the source. The stable loader (Panel.qml)
# follows the pointer, so these bytes are the contract
# the running shell compiles.
import json
import os
import subprocess
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
PLUGIN = os.path.dirname(HERE)
STAGE = os.path.join(PLUGIN, "bin", "container-stage-ui")


def run_stage(*args):
    proc = subprocess.run([sys.executable, STAGE, *args],
                          capture_output=True, text=True,
                          timeout=60)
    lines = [ln for ln in proc.stdout.splitlines()
             if ln.strip().startswith("{")]
    out = json.loads(lines[-1]) if lines else {}
    return proc.returncode, out


class TestStageUi(unittest.TestCase):

    def test_stage_flips_pointer_and_matches_source(self):
        rc, out = run_stage()
        self.assertEqual(rc, 0, out)
        version = out["version"]
        self.assertEqual(out["staged"], "ui-" + version)
        pointer = json.load(open(os.path.join(
            PLUGIN, "build", "current.json")))
        self.assertEqual(pointer["ui"], "ui-" + version)
        self.assertEqual(pointer["version"], version)
        rc, check = run_stage("--check")
        self.assertEqual(rc, 0, check)
        self.assertTrue(check["ok"])
        self.assertEqual(check["diffs"], [])

    def test_staged_tree_is_byte_identical(self):
        run_stage()
        pointer = json.load(open(os.path.join(
            PLUGIN, "build", "current.json")))
        src = os.path.join(PLUGIN, "ui")
        dst = os.path.join(PLUGIN, "build", pointer["ui"])
        names = []
        for base, _dirs, files in os.walk(src):
            for name in files:
                names.append(os.path.relpath(
                    os.path.join(base, name), src))
        self.assertTrue(names)
        for rel in names:
            with open(os.path.join(src, rel), "rb") as fh:
                a = fh.read()
            with open(os.path.join(dst, rel), "rb") as fh:
                b = fh.read()
            self.assertEqual(a, b, rel)

    def test_stage_is_idempotent(self):
        _rc1, first = run_stage()
        rc, second = run_stage()
        self.assertEqual(rc, 0)
        self.assertEqual(first["files"], second["files"])
        rc, check = run_stage("--check")
        self.assertTrue(check["ok"])


if __name__ == "__main__":
    unittest.main()
