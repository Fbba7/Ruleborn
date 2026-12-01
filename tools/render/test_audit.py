"""Tests for tools/render/audit.py (no render): python3 tools/render/test_audit.py"""
import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import audit  # noqa: E402

PIC = {
    "name": "heist_play", "budget": "budget: Heist: 85446 triangles (1 mesh); 86 draw calls",
    "measure": {"band": 0.39, "panels": 0.375, "heights": {"c0": 26.0, "g0": 30.0},
                "q3": {"g0": 0.5}, "q11": "clear"},
}


def run_of(pic):
    return {"main": "x", "pictures": [pic]}


class Tolerances(unittest.TestCase):
    def test_same_run_agrees(self):
        self.assertEqual(audit.compare(run_of(PIC), run_of(copy.deepcopy(PIC))), {})

    def test_within_tolerance_agrees(self):
        b = copy.deepcopy(PIC)
        b["measure"].update(band=0.399, panels=0.366)
        b["measure"]["heights"]["c0"] = 26.0 * 1.07
        b["measure"]["q3"]["g0"] = 0.52
        self.assertEqual(audit.compare(run_of(PIC), run_of(b)), {})

    def test_each_figure_beyond_tolerance_is_named(self):
        for edit, word in (
            (lambda m: m.update(band=0.41), "Q1 band"),
            (lambda m: m.update(panels=0.36), "Q1 panels"),
            (lambda m: m["heights"].update(c0=30.0), "height c0"),
            (lambda m: m["q3"].update(g0=0.6), "Q3 g0"),
        ):
            b = copy.deepcopy(PIC)
            edit(b["measure"])
            why = audit.compare(run_of(PIC), run_of(b))["heist_play"]
            self.assertTrue(any(word in w for w in why), (word, why))

    def test_q11_must_keep_the_same_word(self):
        # mask.md, "Tolerances": Q11 ratings, "the same word".
        b = copy.deepcopy(PIC)
        b["measure"]["q11"] = "cut"
        why = audit.compare(run_of(PIC), run_of(b)).get("heist_play", [])
        self.assertTrue(any(w.startswith("Q11") for w in why), why)

    def test_budget_must_match_exactly(self):
        b = copy.deepcopy(PIC)
        b["budget"] = b["budget"].replace("85446", "85447")
        self.assertIn("budget line differs", audit.compare(run_of(PIC), run_of(b))["heist_play"])

    def test_a_picture_missing_in_one_run(self):
        self.assertEqual(audit.compare(run_of(PIC), {"pictures": []}), {"heist_play": ["missing in one run"]})

    def test_the_eight_pictures(self):
        self.assertEqual(len(audit.PICTURES), 8)
        for shot, _env, _why in audit.PICTURES.values():
            self.assertTrue((audit.SHOTS / shot).exists(), shot)


def run() -> int:
    r = unittest.TextTestRunner().run(unittest.defaultTestLoader.loadTestsFromTestCase(Tolerances))
    return 0 if r.wasSuccessful() else 1


if __name__ == "__main__":
    sys.exit(run())
