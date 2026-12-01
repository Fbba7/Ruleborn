#!/usr/bin/env python3
"""Build the owner's audit page.

  build_page.py OUT_DIR

Writes OUT_DIR/index.html (template.html with the days, the asks and the build
time filled in) and OUT_DIR/img/<date>/<n>_before.jpg and <n>_after.jpg, the
pictures of each day's pairs. Prints the map of published files as JSON: the
overseer passes it to the publish call, with OUT_DIR as its root.

days.json holds each day's report; its picture paths are relative to
docs/art/3d-quality, and a pair may carry "crop" (left, top, right, bottom)
to cut a dead band off both its pictures. The asks come from the ledger (ledger.py), as the page's
fallback when its database cannot be read.
"""
import json
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

from PIL import Image

import ledger

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent  # docs/art/3d-quality
LONGEST = 1600  # pictures longer than this are shrunk; the rest are copied as they are


def picture(src: Path, dst: Path, crop=None) -> tuple[int, int]:
    """Copies one picture for the page. `crop` (left, top, right, bottom, in
    pixels) cuts both pictures of a pair alike, for a capture with a dead band."""
    dst.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(src) as im:
        if crop is None and max(im.size) <= LONGEST and src.suffix.lower() in (".jpg", ".jpeg"):
            shutil.copyfile(src, dst)
            return im.size
        im = im.convert("RGB")
        if crop is not None:
            im = im.crop(tuple(crop))
        im.thumbnail((LONGEST, LONGEST), Image.LANCZOS)
        im.save(dst, "JPEG", quality=90, optimize=True)
        return im.size


def embed(value) -> str:
    return json.dumps(value, ensure_ascii=False).replace("<", "\\u003c")


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 1
    out = Path(sys.argv[1]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    led = ledger.load()
    problems = ledger.check(led)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    days = json.loads((HERE / "days.json").read_text(encoding="utf-8"))
    files: dict[str, str] = {}
    for day in days:
        for n, pair in enumerate(day.get("pairs", []), 1):
            for side in ("before", "after"):
                rel = f"img/{day['date']}/{n}_{side}.jpg"
                w, h = picture(ROOT / pair[side], out / rel, pair.get("crop"))
                pair[side + "Src"] = rel
                files[rel] = rel
            pair["w"], pair["h"] = w, h
    days.sort(key=lambda d: d["date"], reverse=True)
    built = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    html = (HERE / "template.html").read_text(encoding="utf-8")
    for mark, value in (("/*DAYS*/[]", days), ("/*ASKS*/[]", ledger.page_asks(led)), ('/*BUILT*/""', built)):
        if html.count(mark) != 1:
            print(f"template.html must hold {mark} exactly once", file=sys.stderr)
            return 1
        html = html.replace(mark, embed(value))
    (out / "index.html").write_text(html, encoding="utf-8")
    print(json.dumps(files, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
