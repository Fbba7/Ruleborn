# 3D1-GR1-relief, round 2

Rendered from 13736804 with `python3 tools/render/audit.py`, using the same
settings as `before/` (main at the start of the task). The working tree also
held the one-line hook in `client/world/realm_kit.gd` that calls
`GroundReliefGrid.build` after the ground is built. That file belongs to the
lead; see request GR1-R7 in `docs/progress/status/GR1.json`.

## What changed

- **The lanes' stones stand proud.** On the lanes inside the grid, each
  stone the shader paints is now a hexagonal slab, 3 to 4 cm high. Each has
  a bevelled, slightly domed top, steep shaded sides and a dark, sunk foot.
  The stones sit only where a whole one lies on a dry, level tile, so the
  tiles' tops do not move.
- **Rocks grow out of the ground round the vault.** At each of the vault's
  corners an outcrop of faceted boulders hugs WM1's foot. Each boulder has a
  light crown, a bevel ring, dark crevice flanks and an earth skirt. The
  biggest boulders stand 22.5 degrees off the grid's axes, where the tiles
  that units stand on leave the most room. Small boulders sit on the
  diagonal.
  - A test keeps every rock at least 0.22 m from every tile's centre, so no
    rock hides a unit's feet. The nearest is 0.27 m.
  - The far corners, behind the dome, keep only their big boulders.
- **Round 1's waterfall fix:** the terraces part round each fall, so the
  pools sit whole.

## Budget (mesh triangles and draw calls, before → round 2)

| Picture | Triangles | Draw calls |
|---|---|---|
| heist_play | 57,492 → 59,332 | 90 → 90 |
| heist_world | 57,182 → 59,022 | 89 → 89 |
| heist_close | 52,380 → 54,220 | 81 → 81 |
| heist_dusk | 57,278 → 59,118 | 89 → 89 |
| realm_home | 23,871 → 24,741 | 95 → 95 |
| builder | 32,548 → 34,044 | 90 → 90 |

The draw calls equal main's, and every picture stays under rule 6's 60,000
mesh triangles. The compare against `before/` shows no drift in the mask,
Q1, Q3 or Q11. Only the budget lines differ.

## Score (scoring sheet, this task's lines)

- **Line 3, grounding: 1 of 2.** The vault now stands in rock rather than on
  a painted ring, and at heist_close the outcrops read as boulders. The
  house's foot is still only darkened.
- **Line 7, chunky bevelled form: 1 of 2.** The boulders and lane stones are
  chunky and bevelled close up. At the play camera the terraces past the
  grid are still faint.
- **Line 8, ground: 1 of 2.** The lanes' stones are geometry. The gravel
  path from the house to the vault is still painted cobbles only.

## What is wrong

- **The path's cobbles are paint only.** The verifier would find this, so
  round 3 raises them.
- **The terraces barely read at play distance.** They show at heist_close
  and at the island's rim, but the play picture's meadow still looks flat.
