#!/usr/bin/env python3
"""The audit set (3D1-M1-audit-set; docs/art/3d-quality/plan.md, section 8).

    python3 tools/render/audit.py OUTDIR [--jobs 2] [--only a,b] [--no-render]
    python3 tools/render/audit.py compare A_DIR B_DIR      # exit 1 if figures differ
    python3 tools/render/audit.py --self-test

Renders the eight audit pictures, each at a fixed realm, moment, hour, camera
and seed (the shot scripts build their worlds from fixed fixtures, and the
heist and the realm view play on the constant seed "1"), through
tools/render/mask.py. Writes
OUTDIR/<name>.png (the still) and OUTDIR/audit.json (the settings, the main
hash, each picture's figures). The mask tool's folders stay in
OUTDIR/work/<name>/. `compare` checks two runs' figures against the
tolerances of docs/art/3d-quality/mask.md ("Tolerances": Q1, Q2 heights, the
Q11 words) and, for Q3, the spread docs/art/3d-quality/baseline.md measured
between two runs. README.md beside the stored day 0 says how a builder
renders before and after.
"""
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SHOTS = ROOT / "client/tests/shots"
PANELS = "pause_button,hud,actions_band,hand,crew_node"

# name -> (shot script, environment, what it is for). The heist is the
# screen_heist moment "sneak" at 15 tiles (ZOOM=1); the close zoom is 7 tiles
# (ZOOM=2); dusk is 19:00 (RealmPalette.hour_key). Every other hour is noon.
PICTURES = {
    "heist_play": ("screen_heist.gd", {"MOMENT": "sneak", "ZOOM": "1", "HOUR": "12",
                                     "STEP": "1", "ORDER": "8,10"},
                   "the picture the player sees"),
    "heist_world": ("screen_heist.gd", {"MOMENT": "sneak", "ZOOM": "1", "HOUR": "12", "HIDE": PANELS},
                    "the world alone"),
    "heist_close": ("screen_heist.gd", {"MOMENT": "sneak", "ZOOM": "2", "HOUR": "12", "HIDE": PANELS},
                    "finish up close"),
    "heist_dusk": ("screen_heist.gd", {"MOMENT": "sneak", "ZOOM": "1", "HOUR": "19", "HIDE": PANELS},
                   "light, windows, lamps"),
    "realm_home": ("screen_realm.gd", {}, "composition and density"),
    "universe_map": ("universe_screens.gd", {"SCREEN": "map"}, "F12"),
    "character": ("screen_character.gd", {"ID": "5", "TAB": "0"}, "F8"),
    "builder": ("screen_builder.gd", {}, "framing on a realm screen"),
}

# Q1 and heights: mask.md, "Tolerances". Q3 has no row there: baseline.md
# measured two runs moving screen_laws' Q3 by 2 points, so one point of slack.
Q1_TOL = 0.01      # band and panels: one point of percentage
HEIGHT_TOL = 0.08  # a figure's height, run against run: 8%
Q3_TOL = 0.03      # a figure's share of the picture: 3 points
SHADER_RACE = "at: initialize (drivers/gles3/shader_gles3.cpp:"
BUDGET = re.compile(r"^budget: (.*)$", re.M)
DRAWS = re.compile(r"^(draw calls \d+, primitives \d+)$", re.M)
NUMS = re.compile(r"(\d+) triangles(?: \(| ;|;)|(\d+) draw calls")


MAIN = "origin/claude/videogame-project-analysis-ewkkk2"


def git_hash(ref: str) -> str:
    r = subprocess.run(["git", "-C", str(ROOT), "rev-parse", "--verify", "-q", ref], capture_output=True, text=True)
    return r.stdout.strip()


def main_hash() -> str:
    """The main commit the pictures were rendered from: main's tip when this
    tree has it as an ancestor, otherwise the checked-out commit."""
    tip = git_hash(MAIN)
    if tip and subprocess.run(["git", "-C", str(ROOT), "merge-base", "--is-ancestor", tip, "HEAD"]).returncode == 0:
        return tip
    return git_hash("HEAD") or "unknown"


def render_one(out: Path, name: str) -> dict:
    shot, env, _why = PICTURES[name]
    d = out / "work" / name
    if d.exists():
        shutil.rmtree(d)
    cmd = [sys.executable, str(ROOT / "tools/render/mask.py"), str(SHOTS / shot), str(d)]
    for attempt in (1, 2):
        e = dict(os.environ, SHOT_TIMEOUT=os.environ.get("SHOT_TIMEOUT", "1200"), MASK_NO_IMPORT="1", **env)
        subprocess.run(cmd, env=e, capture_output=True, text=True, cwd=ROOT)
        log = d / "godot.log"
        # A shot that lost the shader-cache race draws wrong: render it again alone.
        if log.exists() and SHADER_RACE in log.read_text(errors="replace") and attempt == 1:
            shutil.rmtree(d)
            continue
        break
    return figures(out, name)


def figures(out: Path, name: str) -> dict:
    d = out / "work" / name
    rec = {"name": name, "shot": PICTURES[name][0], "env": PICTURES[name][1], "for": PICTURES[name][2]}
    beauty = d / "beauty.png"
    if beauty.exists():
        shutil.copy(beauty, out / f"{name}.png")
        rec["still"] = f"{name}.png"
    log = d / "godot.log"
    text = log.read_text(errors="replace") if log.exists() else ""
    m, d2 = BUDGET.search(text), DRAWS.search(text)
    # The heist, realm and builder shots print a `budget:` line; the character
    # and map shots print the frame's own draw calls and primitives.
    rec["budget"] = "budget: " + m.group(1) if m else (d2.group(1) if d2 else None)
    mp = d / "measure.json"
    rec["measure"] = summarise(json.loads(mp.read_text())) if mp.exists() else None
    return rec


def summarise(m: dict) -> dict:
    """The figures `compare` checks, from a measure.json."""
    q1, q2, q3 = m.get("Q1", {}), m.get("Q2", {}), m.get("Q3", {})
    return {
        "band": q1.get("band"), "panels": q1.get("panels_share"),
        "heights": {f["name"]: f["points"] for k in ("crew", "guards", "characters") for f in q2.get(k, [])},
        "q3": {f["name"]: f["share"] for f in q3.get("figures", [])},
        "q11": q11_words(m.get("Q11", {})),
    }


def q11_words(q: dict) -> dict:
    """Every Q11 rating a picture records, as {what: word}: the island on a
    realm or universe screen, the character on a character screen (and each
    character of a group with none chosen), and on the heist the chosen crew
    member, the nearest guard, each guard and the vault (`target`). Not the
    island-at-edges flags or the shares."""
    words = {k: q[k]["rating"] for k in ("island", "character", "chosen", "nearest_guard", "target")
             if isinstance(q.get(k), dict) and q[k].get("rating")}
    words.update({f"guard {n}": w for n, w in (q.get("guards") or {}).items()})
    words.update({f"character {n}": w for n, w in (q.get("characters") or {}).items()})
    return words


def budget_numbers(line):
    return re.findall(r"\d+", line) if line else None


def compare_one(a: dict, b: dict) -> list:
    """What differs between two runs of one picture, beyond the tolerances."""
    why = []
    if budget_numbers(a.get("budget")) != budget_numbers(b.get("budget")):
        why.append("budget line differs")
    ma, mb = a.get("measure"), b.get("measure")
    if (ma is None) != (mb is None):
        return why + ["measured in one run only"]
    if ma is None:
        return why
    for k in ("band", "panels"):
        if None not in (ma[k], mb[k]) and abs(ma[k] - mb[k]) > Q1_TOL:
            why.append(f"Q1 {k} {ma[k]} vs {mb[k]}")
    if set(ma["heights"]) != set(mb["heights"]):
        why.append("different figures")
    for n, h in ma["heights"].items():
        o = mb["heights"].get(n)
        if o is not None and abs(h - o) > HEIGHT_TOL * max(h, o):
            why.append(f"height {n} {h} vs {o}")
    for n, s in ma["q3"].items():
        o = mb["q3"].get(n)
        if o is not None and abs(s - o) > Q3_TOL:
            why.append(f"Q3 {n} {s} vs {o}")
    # mask.md, "Tolerances": Q11 ratings keep "the same word".
    qa, qb = ma.get("q11") or {}, mb.get("q11") or {}
    for k in sorted(set(qa) | set(qb)):
        if qa.get(k) != qb.get(k):
            why.append(f"Q11 {k} {qa.get(k)} vs {qb.get(k)}")
    return why


def compare(a: dict, b: dict) -> dict:
    """Pictures of two audit.json files -> {name: [reasons]} for each that differs."""
    pa = {p["name"]: p for p in a["pictures"]}
    pb = {p["name"]: p for p in b["pictures"]}
    out = {}
    for n in sorted(set(pa) | set(pb)):
        out[n] = ["missing in one run"] if n not in pa or n not in pb else compare_one(pa[n], pb[n])
    return {n: w for n, w in out.items() if w}


def arg(name: str, default: str) -> str:
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def main() -> int:
    if "--self-test" in sys.argv:
        from test_audit import run  # noqa: F401  (tools/render/test_audit.py)
        return run()
    if sys.argv[1:2] == ["compare"] and len(sys.argv) == 4:
        a, b = (json.loads((Path(p) / "audit.json").read_text()) for p in sys.argv[2:4])
        diff = compare(a, b)
        print(json.dumps(diff, indent=1) if diff else "the two runs agree within the tolerances")
        return 1 if diff else 0
    pos = [a for i, a in enumerate(sys.argv[1:], 1)
           if not a.startswith("--") and sys.argv[i - 1] not in ("--jobs", "--only")]
    if len(pos) != 1:
        print(__doc__)
        return 2
    out = Path(pos[0]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    names = arg("--only", ",".join(PICTURES)).split(",")
    if "--no-render" in sys.argv:
        recs = [figures(out, n) for n in names]
    else:
        godot = os.environ.get("RULEBORN_GODOT", str(Path.home() / ".cache/ruleborn/Godot_v4.7.2-stable_linux.x86_64"))
        if not os.access(godot, os.X_OK):
            subprocess.run(["bash", str(ROOT / "client/build.sh")], check=True, stdout=subprocess.DEVNULL)
        subprocess.run([godot, "--headless", "--path", str(ROOT / "client"), "--import"],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        with ThreadPoolExecutor(max_workers=int(arg("--jobs", "2"))) as pool:
            recs = list(pool.map(lambda n: render_one(out, n), names))
    audit = {"main": main_hash(), "head": git_hash("HEAD"), "size": [1080, 2340], "pictures": recs}
    (out / "audit.json").write_text(json.dumps(audit, indent=1) + "\n")
    bad = [r["name"] for r in recs if not r.get("still") or not r.get("budget")]
    for r in recs:
        print(f"{r['name']}: {'ok' if r['name'] not in bad else 'FAILED'}  {r.get('budget')}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
