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
                "q3": {"g0": 0.5}, "q11": {"chosen": "clear", "guard g0": "clear", "target": "clear"}},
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
        b["measure"]["q11"]["chosen"] = "cut"
        why = audit.compare(run_of(PIC), run_of(b)).get("heist_play", [])
        self.assertTrue(any(w.startswith("Q11 chosen") for w in why), why)

    def test_summarise_records_every_q11_word(self):
        heist = {"Q11": {"chosen": {"name": "c0", "rating": "clear"},
                         "nearest_guard": {"name": "g1", "rating": "cut"},
                         "guards": {"g0": "clear", "g1": "cut"},
                         "target": {"name": "vault", "rating": "under panel"},
                         "island_at_edges": {"left": True}, "largest_figure_share": 0.06}}
        self.assertEqual(audit.summarise(heist)["q11"],
                         {"chosen": "clear", "nearest_guard": "cut", "guard g0": "clear",
                          "guard g1": "cut", "target": "under panel"})
        realm = {"Q11": {"island": {"rating": "cut"}, "island_at_edges": {}, "pass": False}}
        self.assertEqual(audit.summarise(realm)["q11"], {"island": "cut"})
        character = {"Q11": {"character": {"name": "c5", "rating": "clear", "third": False}}}
        self.assertEqual(audit.summarise(character)["q11"], {"character": "clear"})
        group = {"Q11": {"characters": {"h0": "clear", "h1": "off"},
                         "character": {"name": "h1", "rating": "off", "third": True}}}
        self.assertEqual(audit.summarise(group)["q11"],
                         {"character": "off", "character h0": "clear", "character h1": "off"})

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
