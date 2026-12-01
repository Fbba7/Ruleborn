#!/usr/bin/env python3
"""Build the owner's daily audit page (a single HTML file with embedded pictures).

Usage: python3 build_page.py OUT.html
Reads days.json beside this file; picture paths are relative to docs/art/3d-quality/.
"""
import base64, io, json, sys
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent  # docs/art/3d-quality

def data_uri(rel):
    im = Image.open(ROOT / rel).convert("RGB")
    im.thumbnail((720, 720))
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=80, optimize=True)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode()

days = json.loads((HERE / "days.json").read_text())
for d in days:
    for p in d["pairs"]:
        p["beforeSrc"] = data_uri(p["before"])
        p["afterSrc"] = data_uri(p["after"])
days.sort(key=lambda d: d["date"], reverse=True)
payload = json.dumps(days).replace("<", "\\u003c")
html = (HERE / "template.html").read_text().replace("/*DAYS*/[]", payload)
Path(sys.argv[1]).write_text(html)
print(sys.argv[1], len(html) // 1024, "KB")
