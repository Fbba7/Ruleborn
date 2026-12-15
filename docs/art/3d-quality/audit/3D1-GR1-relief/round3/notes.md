# 3D1-GR1-relief, round 3

Rendered from d0c73ca9 with `python3 tools/render/audit.py`, using the same
settings as `before/`. As in round 2, the working tree also held the lead's
one-line hook in `client/world/realm_kit.gd` (request GR1-R7).

## What changed

- **The gravel paths' cobbles are geometry.** Wherever a tile is a gravel
  path (`KitGround.GRAVEL` or the path code), its ribbon now carries raised
  cobbles. Each cobble is a low slab, 3 cm high, with a bevelled top and a
  darker foot. The cobbles keep one level per tile, stay on the ribbon, and
  keep at least 0.2 m from any lane stone. A test holds each of these.
- **Round 2's note was wrong about the heist.** The pink strip from the
  house to the vault is a *lane*, not a gravel path, and its stones have
  been raised geometry since round 2. The heist has no gravel path tiles, so
  its pictures are unchanged in this round. The cobbles show in the town
  (`realm_home`) and on the builder's island (`builder`).

## Budget (mesh triangles and draw calls, before → round 3)

| Picture | Triangles | Draw calls |
|---|---|---|
| heist_play | 57,492 → 59,332 | 90 → 90 |
| heist_world | 57,182 → 59,022 | 89 → 89 |
| heist_close | 52,380 → 54,220 | 81 → 81 |
| heist_dusk | 57,278 → 59,118 | 89 → 89 |
| realm_home | 23,871 → 25,018 | 95 → 95 |
| builder | 32,548 → 34,323 | 90 → 90 |

The draw calls equal main's, and every picture stays under rule 6's 60,000
mesh triangles. The compare against `before/` reports only the budget lines;
the mask, Q1, Q3 and Q11 do not drift.

## Score (scoring sheet, this task's lines)

- **Line 3, grounding: 1 of 2.** Unchanged since round 2: the vault stands
  in rock, and the house's foot is only darkened.
- **Line 7, chunky bevelled form: 1 of 2.** The cobbles are chunky and
  bevelled when seen up close. At the play camera the terraces past the
  grid are still faint.
- **Line 8, ground: 1 of 2, nearly 2.** Every path and lane stone is now
  geometry. The meadow's slopes still read too flat at the play camera.

## What is wrong

- **The terraces barely read at play distance.** Round 4 deepens them and
  marks each step in the mesh, with a lighter lip and a darker riser foot.
- **The cobbles are sparse on the builder's path.** They sit where a whole
  stone fits the ribbon, so the path's edges keep the painted stones.
