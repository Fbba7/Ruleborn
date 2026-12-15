# 3D1-GR1-relief, round 5 (send-back M135)

Rendered from 4bfc3f3, "GR1: vault rocks outside WM1-R24's rounded square,
on blocked tiles only (M135)", with the same settings as `before/` and
round 4. Since round 4's candidate (c852ac9e), only
`client/world/ground_relief_grid.gd` and its test file have changed in
`client/` and `tools/`. RealmKit's hook (GR1-R7) is the same single line.

## What changed (M135's four points)

1. **The rocks stay outside the vault's rounded square.** WM1-R24 gives
   the vault a rounded square whose edge is at 0.925 from the tile's
   centre. No vertex of a rock, its flare included, now comes nearer than
   a Chebyshev distance of 0.90 (`SQUARE`) from the vault tile's centre.
   Every vertex of `_rock` lies within 1.45 × radius of its centre, so a
   rock is placed only when its centre's Chebyshev distance minus
   1.45 × radius is at least 0.90.
   - The diagonal rocks are gone. Each of the four corners now holds two
     candidates, one on each side of the corner, placed along the square's
     edge and pushed out past 0.90.
2. **Rocks only on blocked tiles.** The four corners of a rock's
   bounding box (centre ± 1.45 × radius) must each fall on a tile that
   KitGround marks blocked (its `apron` field) and that is level with the
   vault and dry. A rock's box spans at most 2 × 2 tiles, so this covers
   every tile it touches. As before, a rock keeps a unit's room
   (`UNIT_ROOM`) round every tile centre within two tiles of the vault,
   and keeps off the trails, the paths and the vault's ways in.
3. **The test now fails on the old code.** `_rocks_at_corners` checks
   that each rock's tile is blocked. A new test,
   `_rocks_outside_the_square`, lays the relief on bare ground (no gravel,
   no trails) with the vault's neighbours blocked. It checks that at least
   four rocks are laid, that every rock vertex keeps a Chebyshev distance
   of at least 0.90, and that every vertex stands on a blocked tile.
   - On c852ac9e's `rocks_of`, tests 36, 38 and 39 failed. All 43 ground
     tests pass now.
4. **Q5 stays as granted.** Round 4's `q5.json` and `q5_paving.png` are on
   the candidate. The rocks never stood on the paths Q5 measures, so this
   round does not move Q5 (6.84%, accepted in GR1-R8).

## The pictures have no vault rocks now

In every audit picture (the four heist pictures, realm_home and the
builder), no tile round the vault is blocked. RealmKit's blocked set holds
the buildings' footprints and aprons, and the vault is not in it. Under
M133's and M135's rule, the vault therefore gets **no rocks** in these
maps.
- In heist_close, the vault now stands on the grass with only its own foot,
  as WM1 models it.
- Rocks still grow wherever a map blocks the ground at the vault's corners.
  The unit tests prove it.
- Rocks against the vault in these maps would need its corners to be
  blocked ground. That is RealmKit's blocked set or WM1's footprint, not
  this task's files (request GR1-R9 in the status file).

## Budget (mesh triangles and draw calls, before → round 4 → round 5)

| Picture | Triangles | Draw calls |
|---|---|---|
| heist_play | 57,492 → 59,332 → 58,932 | 90 → 90 → 90 |
| heist_world | 57,182 → 59,022 → 58,622 | 89 → 89 → 89 |
| heist_close | 52,380 → 54,220 → 53,820 | 81 → 81 → 81 |
| heist_dusk | 57,278 → 59,118 → 58,718 | 89 → 89 → 89 |
| realm_home | 23,871 → 27,904 → 25,582 | 95 → 95 → 95 |
| builder | 32,548 → 35,593 → 35,153 | 90 → 90 → 90 |

- The draw calls equal main's in every picture.
- The heist stays under rule 6's 60,000 (58,932 at most).
- The heist lost round 4's ten rocks, 40 triangles each.
- All of realm_home's drop comes from `rocks_of`. Rendering realm_home on
  this tree with c852ac9e's `ground_relief_grid.gd` gives round 4's
  27,904 exactly.
- A correction to round 4's notes: they counted "95 stones" in the home
  kit, but the home island's kit lays 0 lane stones and 43 cobbles at this
  commit, and `stones_of` has not changed since round 4.
- `audit.py compare before round5` reports only the budget lines, as in
  round 4: the mask, Q1, Q3 and Q11 do not drift.

## Score (scoring sheet, this task's lines)

- **Line 3, grounding: 1 of 2.** In these maps the vault's foot is WM1's
  own, with no rocks; the house's foot is still only darkened.
- **Line 7, chunky bevelled form: 1 of 2.** The lane stones and cobbles
  are unchanged from round 4.
- **Line 8, ground: 1 of 2, nearer 2.** The terraces and paving are
  unchanged from round 4.

## What is wrong

- **The vault has no rocks in the audit maps**, because nothing round it
  is blocked (above). The verifier's "clear" on heist_close owed something
  to them.
- Round 4's other faults stand:
  - the terraces are soft at play distance;
  - the cobbles are sparse on the builder's path;
  - the stones are a shade cleaner than the painted ground.
