#!/usr/bin/env python3
"""Build the owner's audit page.

  build_page.py OUT_DIR

Writes OUT_DIR/index.html (template.html with the reviews, the asks and the
build time filled in) and OUT_DIR/img/<review>/<n>_before.jpg and
<n>_after.jpg, the pictures of each review's pairs. Prints the map of
published files as JSON: the overseer passes it to the publish call, with
OUT_DIR as its root.

reviews.json holds one review per component shown to the owner (R1, R2, ...),
several a day when several components are ready; the owner gives each its own
verdict. Its picture paths are relative to docs/art/3d-quality, and a pair may
carry "crop" (left, top, right, bottom) to cut a dead band off both its
pictures. The asks come from the ledger (ledger.py), as the page's fallback
when its database cannot be read.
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
    reviews = ledger.load_reviews()
    problems = ledger.check(led, reviews)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    files: dict[str, str] = {}
    for review in reviews:
        for n, pair in enumerate(review.get("pairs", []), 1):
            for side in ("before", "after"):
                rel = f"img/{review['id']}/{n}_{side}.jpg"
                w, h = picture(ROOT / pair[side], out / rel, pair.get("crop"))
                pair[side + "Src"] = rel
                files[rel] = rel
            pair["w"], pair["h"] = w, h
    reviews.sort(key=lambda r: int(r["id"][1:]), reverse=True)  # newest first
    built = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    html = (HERE / "template.html").read_text(encoding="utf-8")
    for mark, value in (("/*REVIEWS*/[]", reviews), ("/*ASKS*/[]", ledger.page_asks(led)), ('/*BUILT*/""', built)):
        if html.count(mark) != 1:
            print(f"template.html must hold {mark} exactly once", file=sys.stderr)
            return 1
        html = html.replace(mark, embed(value))
    (out / "index.html").write_text(html, encoding="utf-8")
    print(json.dumps(files, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
