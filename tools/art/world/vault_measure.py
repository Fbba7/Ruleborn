#!/usr/bin/env python3
"""The vault's screen measures at the play camera (3D1-WM1-vault).

    python3 tools/art/world/vault_measure.py AUDIT_DIR

AUDIT_DIR is an audit's output (tools/render/audit.py); this reads its
work/heist_play/id.png and shot.png and prints JSON:

- area: the vault's pixels; ratio: over the hearth's (BUILDING index 3),
  D20 and D29's bar of at least 1.5;
- rim_row: the vault's widest row from its top (the dome's rim over the
  drum; at today's play camera the rock foot's corners are narrower, so it
  is the rim), drum_rows: the rows from there to its foot;
- lower_luma: the mean luma of the vault's pixels over the lower half of
  those rows, M121's bar of at least 70.
"""
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "render"))
import measure as M  # noqa: E402

HEARTH = 3


def vault_measure(folder: Path) -> dict:
    cls, idx = M.decode(M.load(folder / "id.png"))
    lum = M.luma(M.load(folder / "shot.png")[..., :3])
    vault = cls == M.VAULT
    hearth = int(((cls == M.BUILDING) & (idx == HEARTH)).sum())
    width = vault.sum(axis=1)
    rows = np.nonzero(width)[0]
    if rows.size == 0:
        raise SystemExit(f"vault_measure: no vault pixels in {folder / 'id.png'}")
    top, bottom = int(rows[0]), int(rows[-1])
    rim = int(np.argmax(width))
    mid = rim + (bottom - rim) // 2
    lower = vault[mid:bottom + 1]
    if not lower.any():
        raise SystemExit(f"vault_measure: no vault pixels below the rim in {folder / 'id.png'}")
    return {
        "area": int(vault.sum()),
        "hearth": hearth,
        "ratio": round(int(vault.sum()) / hearth, 3) if hearth else None,
        "height": bottom - top + 1,
        "rim_row": rim - top,
        "drum_rows": bottom - rim,
        "lower_luma": round(float(lum[mid:bottom + 1][lower].mean()), 1),
    }


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    shots = Path(sys.argv[1]) / "work" / "heist_play"
    for name in ("id.png", "shot.png"):
        if not (shots / name).is_file():
            raise SystemExit(f"vault_measure: {shots / name} is missing")
    print(json.dumps(vault_measure(shots)))
