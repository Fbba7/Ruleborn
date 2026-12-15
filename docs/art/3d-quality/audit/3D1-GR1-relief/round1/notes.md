# 3D1-GR1-relief, round 1

Rendered from aa7311c3 with `python3 tools/render/audit.py`, the same
settings as `before/` (main at the task's start).

## What changed

- Past the grid the meadow climbs in two terraces, each a steep riser
  between a rounded lip and a filleted foot, then banks down to the shore.
  The meadow's rings crowd onto the risers, so the form is in the mesh.
- Chunky bevelled six-sided rocks stand round the rim, in the cliffs' mesh.
- The risers' feet are darker and their lips lighter, from the form.

## Budget (mesh triangles, draw calls; before → round 1)

| Picture | Triangles | Draw calls |
|---|---|---|
| heist_play | 57,492 → 58,516 | 90 → 90 |
| heist_world | 57,182 → 58,206 | 89 → 89 |
| heist_close | 52,380 → 53,404 | 81 → 81 |
| heist_dusk | 57,278 → 58,302 | 89 → 89 |
| realm_home | 23,871 → 24,503 | 95 → 95 |
| builder | 32,548 → 33,068 | 90 → 90 |
| universe_map | 56,073 → 56,073 | 79 → 79 |

The compare shows no mask, Q1, Q3 or Q11 drift; only the budget lines differ.

## Score (scoring sheet, this task's lines)

- Line 3, grounding: 1 of 2. No change at the buildings' feet yet.
- Line 7, chunky bevelled form: 1 of 2. The rim rocks read as chunky blocks;
  the terraces read only at the top of heist_close, faintly at play distance.
- Line 8, ground: 1 of 2. The edge is dressed now; the lane to the vault is
  still painted only.

## What is wrong

- The waterfalls' pools (heist_close, top right and bottom left) are half
  buried: a terrace riser runs under each pool's flat disc. Fixed after this
  round: the falls' angles come from the seed, and the terraces part in a
  flat channel round each fall.
- The relief does not reach the grid yet: the lane's stones and the rocks
  round the vault are still paint. That is round 2.
