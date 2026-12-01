#!/usr/bin/env python3
"""The owner's verdict ledger: check it, render its digest, seed the audit page.

The ledger is ../owner-verdicts.json. It holds every verdict the owner gave in
the audit, word for word, and every ask the overseer split out of them, with
the steps each ask has taken on its way to the agents.

The audit is held per review, not per day: each component the overseer
develops is shown to the owner as its own review (reviews.json, R1, R2, ...),
as soon as it is ready, and the owner gives that review its own verdict.
A day can hold any number of reviews. Each verdict names its review.

From R3 on, a review asks the owner for a score (0 to 20) on the whole screen,
and on the piece itself when it has a "pieceLabel"; R1 and R2 carry
"askScore": false. Such a review must carry the overseer's own "sceneScore"
(and "pieceScore" with a piece), which the page holds back until the owner
has saved. Each version of a verdict may carry "scene" and "piece".

Usage (from anywhere):
  ledger.py check                       exit 1 if the ledger or reviews.json is not well formed
  ledger.py render                      write ../../owner-feedback.md (the digest)
  ledger.py reviews                     list each review and whether its verdict is recorded
  ledger.py step ASK STATUS "note"      add a step to an ask, with the time now
  ledger.py seed [--status "text"]      print the audit page's database documents
  ledger.py pushable                    exit 1 while the lead holds the merge lock
"""
from __future__ import annotations

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
AUDIT = HERE.parent
ROOT = AUDIT.parent  # docs/art/3d-quality
LEDGER = AUDIT / "owner-verdicts.json"
REVIEWS = HERE / "reviews.json"
DIGEST = ROOT / "owner-feedback.md"
LEAD_STATUS = ROOT.parent.parent / "progress" / "status" / "lead.json"

VERDICTS = {
    "good": "Good, keep going",
    "notenough": "Better, but not enough",
    "worse": "Not better",
    "change": "Change direction",
}
# The steps an ask takes, in order. The page shows the same labels.
STEPS = [
    ("recorded", "Recorded"),
    ("planned", "Plan changed"),
    ("lead", "Sent to the lead"),
    ("task", "In the task"),
    ("building", "Being built"),
    ("review", "In review"),
    ("shown", "Shown to the owner"),
    ("closed", "Closed"),
]
ORDER = [s for s, _ in STEPS]
LABEL = dict(STEPS) | {"reopened": "Reopened", "withdrawn": "Withdrawn"}
AREAS = ["size", "shape", "colour", "light", "detail", "ground", "chars", "motion", "screen", "speed"]


def load() -> dict:
    return json.loads(LEDGER.read_text(encoding="utf-8"))


def load_reviews() -> list[dict]:
    return json.loads(REVIEWS.read_text(encoding="utf-8"))


def is_score(x) -> bool:
    return isinstance(x, int) and not isinstance(x, bool) and 0 <= x <= 20


def check_reviews(reviews: list[dict]) -> list[str]:
    """Each review is one component shown to the owner, with its own pictures."""
    bad: list[str] = []
    seen: set[str] = set()
    last = 0
    for r in reviews:
        rid = r.get("id", "?")
        if not isinstance(rid, str) or not rid.startswith("R") or not rid[1:].isdigit():
            bad.append(f"review {rid!r}: id must look like R1, R2, ...")
            continue
        if rid in seen:
            bad.append(f"{rid}: review id used twice")
        seen.add(rid)
        if int(rid[1:]) <= last:
            bad.append(f"{rid}: reviews must be listed in the order they were asked (R1, R2, ...)")
        last = int(rid[1:])
        for key in ("day", "askedAt", "component", "oneLine"):
            if not r.get(key):
                bad.append(f"{rid}: no {key}")
        try:
            if r["askedAt"][:10] != r.get("day"):
                bad.append(f"{rid}: 'askedAt' is not on its day")
            when(r["askedAt"])
        except (KeyError, ValueError):
            bad.append(f"{rid}: askedAt must look like 2026-12-01T13:21:12Z")
        if not r.get("pairs"):
            bad.append(f"{rid}: a review needs at least one before-and-after pair")
        if "askScore" in r and not isinstance(r["askScore"], bool):
            bad.append(f"{rid}: askScore must be true or false")
        for key in ("sceneScore", "pieceScore"):
            if key in r and not is_score(r[key]):
                bad.append(f"{rid}: {key} must be a whole number from 0 to 20")
        if r.get("askScore", True):
            if "sceneScore" not in r:
                bad.append(f"{rid}: a review that asks the owner's score needs the overseer's sceneScore (the whole screen, all ten lines)")
            if r.get("pieceLabel") and "pieceScore" not in r:
                bad.append(f"{rid}: a review with a pieceLabel needs the overseer's pieceScore")
        for n, pair in enumerate(r.get("pairs", []), 1):
            for side in ("label", "before", "after"):
                if not pair.get(side):
                    bad.append(f"{rid}: pair {n} has no {side}")
                elif side != "label" and not (ROOT / pair[side]).is_file():
                    bad.append(f"{rid}: pair {n}'s {side} picture {pair[side]} is not in docs/art/3d-quality")
    return bad


def when(at: str) -> datetime:
    return datetime.strptime(at, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def check(led: dict, reviews: list[dict] | None = None) -> list[str]:
    reviews = load_reviews() if reviews is None else reviews
    bad: list[str] = check_reviews(reviews)
    by_review = {r.get("id"): r for r in reviews}
    if led.get("schema") != 2:
        bad.append("schema must be 2 (one verdict per review)")
    seen: set[str] = set()
    last_at = None
    for v in led.get("verdicts", []):
        vid = v.get("id", "?")
        if vid in seen:
            bad.append(f"{vid}: id used twice")
        seen.add(vid)
        for key in ("review", "day", "at", "kind", "verdict", "feedback", "source", "recordedAt"):
            if key not in v:
                bad.append(f"{vid}: no {key}")
        r = by_review.get(v.get("review"))
        if v.get("review") is not None and r is None:
            bad.append(f"{vid}: names review {v.get('review')!r}, which is not in reviews.json")
        if v.get("verdict") not in VERDICTS:
            bad.append(f"{vid}: unknown verdict {v.get('verdict')!r}")
        if v.get("kind") not in ("first", "edit"):
            bad.append(f"{vid}: kind must be first or edit")
        if v.get("source") not in ("page", "chat"):
            bad.append(f"{vid}: source must be page or chat")
        for a in v.get("areas", []):
            if a not in AREAS:
                bad.append(f"{vid}: unknown area {a!r}")
        for key in ("scene", "piece"):
            if v.get(key) is not None:
                if not is_score(v[key]):
                    bad.append(f"{vid}: {key} must be a whole number from 0 to 20")
                elif r is not None and not r.get("askScore", True):
                    bad.append(f"{vid}: review {r['id']} does not ask for a score")
        try:
            at = when(v["at"])
            when(v["recordedAt"])
            if last_at and at < last_at:
                bad.append(f"{vid}: verdicts must be in the order they were given")
            last_at = at
            if v["at"][:10] != v.get("day"):
                bad.append(f"{vid}: 'at' is not on its day")
            if r and r.get("askedAt") and at < when(r["askedAt"]):
                bad.append(f"{vid}: given before its review {r['id']} was asked")
        except (KeyError, ValueError):
            bad.append(f"{vid}: times must look like 2026-12-01T13:21:12Z")
    for a in led.get("asks", []):
        aid = a.get("id", "?")
        if aid in seen:
            bad.append(f"{aid}: id used twice")
        seen.add(aid)
        for key in ("day", "title", "from", "means", "status", "steps"):
            if not a.get(key):
                bad.append(f"{aid}: no {key}")
        for ref in a.get("from", []):
            if ref not in {v.get("id") for v in led.get("verdicts", [])}:
                bad.append(f"{aid}: 'from' names {ref}, which is not a verdict")
        steps = a.get("steps", [])
        prev = None
        for s in steps:
            if s.get("status") not in LABEL:
                bad.append(f"{aid}: unknown step {s.get('status')!r}")
            if not s.get("note"):
                bad.append(f"{aid}: a step has no note")
            try:
                t = when(s["at"])
                if prev and t < prev:
                    bad.append(f"{aid}: steps must be in time order")
                prev = t
            except (KeyError, ValueError):
                bad.append(f"{aid}: a step's time is not well formed")
        if steps and steps[-1].get("status") != a.get("status"):
            bad.append(f"{aid}: status must equal its last step's")
        if a.get("status") in ORDER[1:] and not a.get("decision") and not a.get("task"):
            bad.append(f"{aid}: past 'recorded' it needs a decision or a task")
    return bad


def position(status: str, steps: list[dict]) -> int:
    """How far along the eight steps an ask is (1 to 8). A reopened ask is back in the plan."""
    if status in ORDER:
        return ORDER.index(status) + 1
    if status == "reopened":
        return 2
    done = [ORDER.index(s["status"]) + 1 for s in steps if s["status"] in ORDER]
    return max(done) if done else 1


def nice(at: str, approx: bool = False) -> str:
    t = when(at)
    months = "January February March April May June July August September October November December".split()
    return f"{t.day} {months[t.month - 1]} {t.year}, {'about ' if approx else ''}{t:%H:%M}Z"


def reviews_of(a: dict, verdicts: dict[str, dict]) -> list[str]:
    """The reviews whose verdicts an ask came from, in order."""
    return sorted({verdicts[v]["review"] for v in a["from"]}, key=lambda r: int(r[1:]))


def ask_doc(a: dict, verdicts: dict[str, dict]) -> dict:
    """An ask as the audit page stores and shows it."""
    return {
        "schema": 2,
        "id": a["id"],
        "day": a["day"],
        "reviews": reviews_of(a, verdicts),
        "title": a["title"],
        "words": [{"at": verdicts[v]["at"], "text": verdicts[v]["feedback"]} for v in a["from"]],
        "means": a["means"],
        "decision": a.get("decision", ""),
        "request": a.get("request", ""),
        "task": a.get("task", ""),
        "status": a["status"],
        "step": position(a["status"], a["steps"]),
        "steps": a["steps"],
        "updatedAt": a["steps"][-1]["at"],
    }


def page_asks(led: dict) -> list[dict]:
    verdicts = {v["id"]: v for v in led["verdicts"]}
    return [ask_doc(a, verdicts) for a in led["asks"]]


def receipts(led: dict) -> dict[str, dict]:
    """Per review: what the overseer did with the owner's verdict, for the page to show."""
    verdicts = {v["id"]: v for v in led["verdicts"]}
    out: dict[str, dict] = {}
    for rid in sorted({v["review"] for v in led["verdicts"]}, key=lambda r: int(r[1:])):
        mine = [v for v in led["verdicts"] if v["review"] == rid]
        asks = [a for a in led["asks"] if rid in reviews_of(a, verdicts)]
        text = "Recorded word for word in the repository."
        if asks:
            names = "; ".join(f"{a['id']}, {a['title']}" for a in asks)
            text += f" Split into {len(asks)} ask{'s' if len(asks) != 1 else ''}: {names}."
        else:
            text += " It asks for no change."
        out[rid] = {
            "schema": 2,
            "review": rid,
            "lastVerdictAt": mine[-1]["at"],
            "at": max(v["recordedAt"] for v in mine),
            "text": text,
            "asks": [a["id"] for a in asks],
        }
    return out


def render(led: dict, reviews: list[dict] | None = None) -> str:
    reviews = load_reviews() if reviews is None else reviews
    verdicts = {v["id"]: v for v in led["verdicts"]}
    open_asks = [a for a in led["asks"] if a["status"] not in ("closed", "withdrawn")]
    done_asks = [a for a in led["asks"] if a["status"] in ("closed", "withdrawn")]
    out = [
        "# The owner's feedback: what is open",
        "",
        "Generated by `audit/page/ledger.py render` from [`audit/owner-verdicts.json`](audit/owner-verdicts.json). Do not edit it by hand: change the ledger and render again.",
        "",
        "**Who reads this.** Every builder of an art task, before it starts. The verifier, before each review. The lead, at each cycle. It is the short list of what the owner asked for in the audit ([`owner-audit.md`](owner-audit.md)) and has not yet seen fixed. The owner judges each component as its own review (R1, R2, ...), as soon as it is ready, so a day can hold several.",
        "",
        "**What to do with it.** If an open ask names your task, it is part of your done-when, even where the seeded task does not say so yet. The verifier checks each open ask that names the task under review, and writes the result in `audit/verdicts.md`.",
        "",
        "## Open asks",
        "",
    ]
    if open_asks:
        out += ["| Ask | What the owner wants | Task | Where it stands |", "|---|---|---|---|"]
        for a in open_asks:
            n = position(a["status"], a["steps"])
            out.append(f"| {a['id']} | {a['title']} | {a.get('task') or 'none yet'} | {LABEL[a['status']]} (step {n} of 8) |")
    else:
        out.append("None. Everything the owner asked for is closed.")
    for a in open_asks:
        out += ["", f"### {a['id']}. {a['title']}", ""]
        for ref in a["from"]:
            v = verdicts[ref]
            out.append(f"- **The owner's words** ({ref}, review {v['review']}, {nice(v['at'], v.get('approx', False))}): \"{v['feedback']}\"")
        out.append(f"- **What it means:** {a['means']}")
        refs = []
        if a.get("decision"):
            refs.append(f"decision {a['decision']} (plan, section 12)")
        if a.get("request"):
            refs.append(f"request {a['request']} (`docs/progress/requests.md`)")
        if a.get("task"):
            refs.append(f"task {a['task']}")
        if refs:
            out.append(f"- **Where it lives:** {'; '.join(refs)}.")
        out.append("- **Steps so far:**")
        for s in a["steps"]:
            out.append(f"  - {LABEL[s['status']]}, {nice(s['at'])}: {s['note']}")
    out += ["", "## Closed asks", ""]
    if done_asks:
        out += ["| Ask | What the owner wanted | How it ended |", "|---|---|---|"]
        for a in done_asks:
            last = a["steps"][-1]
            out.append(f"| {a['id']} | {a['title']} | {LABEL[a['status']]}, {nice(last['at'])}: {last['note']} |")
    else:
        out.append("None yet.")
    out += [
        "",
        "## Every review",
        "",
        "Each component shown to the owner, with the verdict it holds now (its last version).",
        "",
        "| Review | Component | Task | Asked | Verdict now | Whole screen: owner / overseer | Asks |",
        "|---|---|---|---|---|---|---|",
    ]
    for r in reviews:
        mine = [v for v in led["verdicts"] if v["review"] == r["id"]]
        now = f"{VERDICTS[mine[-1]['verdict']]} ({mine[-1]['id']})" if mine else "Waiting for the owner"
        asks = ", ".join(a["id"] for a in led["asks"] if r["id"] in reviews_of(a, verdicts)) or "none"
        own = mine[-1].get("scene") if mine else None
        if r.get("askScore", True):
            scores = f"{own if own is not None else '-'} / {r.get('sceneScore', '-')}"
        else:
            scores = f"not asked / {r.get('sceneScore', '-')}"
        out.append(f"| {r['id']} | {r['component']} | {r.get('task') or '-'} | {nice(r['askedAt'])} | {now} | {scores} | {asks} |")
    gaps = [(r["id"], [v for v in led["verdicts"] if v["review"] == r["id"]][-1].get("scene"), r.get("sceneScore")) for r in reviews
            if r.get("askScore", True) and any(v["review"] == r["id"] for v in led["verdicts"])]
    gaps = [(rid, own, ov) for rid, own, ov in gaps if own is not None and ov is not None and ov - own >= 3]
    if gaps:
        out += ["", "**The owner scores lower than the overseer** (by 3 or more; plan section 12, D22): "
                + "; ".join(f"{rid}, {own} against {ov}" for rid, own, ov in gaps)
                + ". The overseer re-scores those lines more strictly and says which in the review's entry."]
    out += [
        "",
        "## Every verdict, word for word",
        "",
        "| # | Review | Given | Kind | Verdict | Score | The owner's words | Asks |",
        "|---|---|---|---|---|---|---|---|",
    ]
    for v in led["verdicts"]:
        asks = ", ".join(a["id"] for a in led["asks"] if v["id"] in a["from"]) or "none"
        words = v["feedback"].replace("|", "/").replace("\n", " ") or "(no words)"
        kind = "First verdict" if v["kind"] == "first" else "Edit"
        sc = " · ".join(x for x in (v.get("scene") is not None and f"screen {v['scene']}/20", v.get("piece") is not None and f"piece {v['piece']}/20") if x) or "-"
        out.append(f"| {v['id']} | {v['review']} | {nice(v['at'], v.get('approx', False))} | {kind} | {VERDICTS[v['verdict']]} | {sc} | \"{words}\" | {asks} |")
    notes = [v for v in led["verdicts"] if v.get("note")]
    if notes:
        out.append("")
        for v in notes:
            out.append(f"- {v['id']}: {v['note']}")
    out += [
        "",
        "## The steps an ask takes",
        "",
        "| Step | Name | Who moves it there |",
        "|---|---|---|",
        "| 1 | Recorded | The overseer, in the turn the verdict arrives |",
        "| 2 | Plan changed | The overseer: a decision in the plan's section 12, and the task's card |",
        "| 3 | Sent to the lead | The overseer: a request under \"Lead\" in `docs/progress/requests.md` |",
        "| 4 | In the task | The lead: the task's done-when carries it |",
        "| 5 | Being built | The lead: a builder is on the task |",
        "| 6 | In review | The lead: the verifier checks the ask |",
        "| 7 | Shown to the owner | The overseer: a review on the audit page shows the picture |",
        "| 8 | Closed | The owner marks it fixed on the audit page. \"Not yet\" reopens it |",
        "",
    ]
    return "\n".join(out)


def main(argv: list[str]) -> int:
    cmd = argv[1] if len(argv) > 1 else "check"
    if cmd == "pushable":
        merging = json.loads(LEAD_STATUS.read_text(encoding="utf-8")).get("merging")
        if merging is not None:
            print(f"The lead holds the merge lock until {merging.get('expires_at')}: do not push.")
            return 1
        print("No merge lock: pushing is allowed.")
        return 0
    led = load()
    if cmd == "step":
        ask, status, note = argv[2], argv[3], argv[4]
        if status not in LABEL:
            print(f"Unknown status {status!r}. One of: {', '.join(LABEL)}")
            return 1
        found = [a for a in led["asks"] if a["id"] == ask]
        if not found:
            print(f"No ask {ask}")
            return 1
        at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        found[0]["steps"].append({"status": status, "at": at, "note": note})
        found[0]["status"] = status
        problems = check(led)
        if problems:
            print("\n".join(problems))
            return 1
        LEDGER.write_text(json.dumps(led, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        DIGEST.write_text(render(led), encoding="utf-8")
        print(f"{ask} is now: {LABEL[status]}. Digest rendered.")
        return 0
    problems = check(led)
    if problems:
        print("\n".join(problems))
        return 1
    if cmd == "check":
        print(f"Ledger well formed: {len(load_reviews())} reviews, {len(led['verdicts'])} verdicts, {len(led['asks'])} asks.")
    elif cmd == "reviews":
        for r in load_reviews():
            mine = [v for v in led["verdicts"] if v["review"] == r["id"]]
            state = f"{VERDICTS[mine[-1]['verdict']]} ({', '.join(v['id'] for v in mine)})" if mine else "no verdict recorded"
            print(f"{r['id']}  {r['day']}  {r['component']}: {state}")
    elif cmd == "render":
        DIGEST.write_text(render(led), encoding="utf-8")
        print(f"Wrote {DIGEST.relative_to(ROOT.parent.parent.parent)}")
    elif cmd == "seed":
        writes = [{"op": "set", "collection": "asks", "doc_id": a["id"], "data": a} for a in page_asks(led)]
        for rid, r in receipts(led).items():
            writes.append({"op": "set", "collection": "overseer", "doc_id": f"receipt-{rid}", "data": r})
        if "--status" in argv:
            at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
            writes.append({"op": "set", "collection": "overseer", "doc_id": "status", "data": {"schema": 1, "at": at, "text": argv[argv.index("--status") + 1]}})
        print(json.dumps(writes, indent=1, ensure_ascii=False))
    else:
        print(__doc__)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
