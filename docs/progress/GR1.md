# GR1 ground: progress

- Task: **3D1-GR1-relief** (D40, "real form, not paint"), on GR1's seat after 3D1-GR1-ground merged (order 10, 14 December). Opus 5.5 at effort high.
- Status: **ready at c852ac9e** (2026-12-15T01:43Z), the merge of main 884bdb67 into `claude/3d-ground`. Full checks: PASS, "All checks passed." (01:40:59Z, recorded). Owners diff: only `client/world/realm_kit.gd`, GR1-R7 (granted, M133). Later commits touch only this file, the status file and `round4/q5*`.
- Progress:
  - Rounds 1 to 4, in `docs/art/3d-quality/audit/3D1-GR1-relief/round1/` to `round4/`; `before/` is main at the task's start, at the same settings.
  - The relief is geometry: chunky terraces past the grid, rock outcrops round the vault, raised lane stones and gravel-path cobbles, darkened feet and crevices in the vertex colour.
  - 39 of 39 ground tests pass (`client/tests/ground_only_tests.gd`), with the relief's own tests in `ground_relief_grid_tests.gd` and `ground_relief_tests.gd`.
  - Draw calls equal main's in every picture, and every picture stays under 60,000 mesh triangles.
- Next: the lead's verifier and the blind comparison.
- Blocked by: nothing.
- Owner decision needed: none.
- **Open for the lead: GR1-R8 (Q5, below)**, with a default.

## "Is any relief only painted?" No, as far as I can find

The answer is my own; the verifier rules on it. Main's relief was a 0.24-unit terrace and painted ovals. Now:

- **Terraces and slopes** (`ground_relief.gd`, `island_builder.gd`): past the grid the meadow climbs in two steps, 0.6 m and 0.45 m, each a steep 0.22 m riser between a rounded lip and a filleted foot, then banks down to the shore. The meadow's rings crowd onto the risers, so the step is in the mesh. Each lip is lighter and each riser foot darker in the vertex colour, from the form (its slope and curvature), and the steep earth is darker.
- **Rock outcrops** (`ground_relief_grid.gd`, `_rock`): faceted boulders with a light crown, a bevel ring, dark crevice flanks and an earth skirt. They grow at each corner of the vault, outside its footprint, and only on blocked tiles. The rim's chunky bevelled rocks stand in the cliffs' mesh (round 1).
- **Path stones**: on the lanes inside the grid each painted stone is a hexagonal slab 3 to 4 cm high, with a bevelled, slightly domed top, steep sides and a dark, sunk foot. On gravel paths (the town, the builder) the ribbon carries raised cobbles, 3 cm high, bevelled, with a darker foot.
- **The cliff edge**: chunky bevelled rocks round the rim.
- **Tufts**: the grass tufts are geometry already (`kit_ground.gd` `_tufts`, from 3D1-GR1-ground), with the painted strokes kept beneath.
- **Crevices and feet**: darkened in the mesh, through the vertex colour, for every boulder, stone, cobble and terrace foot. The relief is laid with `standing(-1000)`, so the toon shader's contact shade and the props' idle motion skip it (a test).

**What is still painted:** the worn earth and cracks on the grid's walkable tiles. That is on purpose, because walkable tiles keep their heights and stay quiet (D40 (3)).

## Rounds 1 to 4: render, look, revise

Each round renders heist_play, heist_world, heist_close, heist_dusk, realm_home and builder at `before/`'s settings. Each round's `notes.md` has its look, its score and its budget.

- **Round 1:**
  - **Change:** the two terraces and the rim rocks.
  - **Look:** the falls' pools were half buried by a riser.
  - **Revise:** the terraces part round each fall.
- **Round 2:**
  - **Change:** the lanes' stones and the outcrops round the vault, through the lead's one-line hook (GR1-R7).
  - **Look:** the terraces were faint at play distance.
- **Round 3:**
  - **Change:** cobbles on gravel paths.
  - **Correction:** round 2's note was wrong; the heist's pink strip is a lane, already raised since round 2.
- **Round 4:**
  - **Change:** the relief moved out of `kg.terrain` into RealmKit's `prop` layer, the same draw call as the props (below, "Tried and failed"). The terraces are taller and marked in the mesh.
  - **Look:** the town now shows its relief at MID.

## The done-when, item by item

1. **Terraces and slopes read at the play camera: partly.** They read clearly at heist_close and at the rim, and faintly at heist_play. See "What is missing".
2. **Outcrops grow out of the ground, round the vault first, with modelled dips and crevices: met.** The dips between boulders are modest.
3. **Path stones raised a few cm, bevelled; the cliff edge chunky rock: met.**
4. **Tufts as geometry, painted strokes beneath: met** (from the ground task, kept).
5. **Crevices and every foot darkened in the mesh: met for the relief.** Buildings' feet keep the ground task's worn apron and the toon contact shade. The house has no rock at its foot.
6. **Play-grid rules:**
   - **Walkable heights unchanged: met.** `ground_tests.gd` `_heights` passes, and a new test holds that the relief leaves the ground's triangles as they were.
   - **No relief hides a unit: met.** A test keeps every rock at least 0.22 m from every tile's centre (the nearest is 0.27 m). Q11 keeps every word, and Q3 is within 0.001 of main.
   - **Q5: not quiet on the number.** On heist_play, decoration on walkable rose from **6.22% to 6.84%** (`round4/q5.json`, `round4/q5_paving.png`). The 1,880 new pixels are the lane's raised stones from the house to the vault and at the vault's foot, which the card asks for. `mask_pass.gd` classes every mesh drawn with `kit_toon.gdshader` as decoration, so a raised path stone counts as clutter, not path. Request GR1-R8 is below.
7. **Budget: met.** Draw calls equal main's; triangles stay under rule 6's 60,000.

   | Picture | Main (mesh) | Round 4 (mesh) | Draw calls |
   |---|---|---|---|
   | heist_play | 57,492 | 59,332 | 90 = 90 |
   | heist_world | 57,182 | 59,022 | 89 = 89 |
   | heist_close | 52,380 | 54,220 | 81 = 81 |
   | heist_dusk | 57,278 | 59,118 | 89 = 89 |
   | realm_home | 23,871 | 27,904 | 95 = 95 |
   | builder | 32,548 | 35,593 | 90 = 90 |

   - realm_home and builder rise about 2,500 triangles each, because their stones, cobbles and rocks now draw at MID.
   - heist_play has 668 triangles left under 60,000. Whoever adds to the heist should re-measure.
8. **The other mask figures: as main, within a pixel or two** (heist_play, mask pass, main against round 4):
   - Q1, Q2 and Q11: the same as main.
   - Q3: the least-seen figure is 0.128 against 0.1276.
   - Q4: the worst head is 0.062 on both, main's own fail. Crew c1's head is 0.926 against 0.928.
   - Q6: the same as main.
   - Q12: 5 of 5 figures shadowed. The vault's foot is darker (0.656 against 0.727), and the cliffs stay darker than the tops (89.1 against 104.6; main 89.5 against 104.7).
   - `audit.py compare before round4` reports only the budget lines.

## Score (scoring sheet, lines 3, 7 and 8)

This is my own reading; the verifier scores blind.

- **Line 3, grounding: 1 of 2.** The vault stands in rock with a dark foot; the house's foot is only darkened.
- **Line 7, chunky bevelled form: 1 of 2, nearer 2.** The boulders, stones and cobbles are chunky and bevelled, in the heist and the town.
- **Line 8, ground: 1 of 2, nearer 2.** Every stone that was painted proud is now geometry, and the terraces read as steps, faintly at play distance.
- **My guess at the blind comparison:** "clear" at heist_close and realm_home, "small to clear" at heist_play.

## What is missing

- **The terraces are still soft at play distance.** Taller steps would change the island's silhouette past the grid.
- **The outcrops' dips are modest.** The boulders stand close, but the ground between them is not cut down.
- **The stones use the toon shading with vertex colours,** not the ground's painted brush, so close up they read cleaner than the meadow.
- **The builder's cobbles are sparse.** A cobble is laid only where a whole one fits the ribbon, so the path's edges keep the painted stones.
- **The house's foot has no rock**; only the vault was asked first.

## GR1-R8 (Q5): request to the lead, with a default

The card says "Q5 stays quiet" and asks for raised path stones. The mask cannot tell the two apart:
- `tools/render/mask_pass.gd` classes a mesh by its shader, and the relief draws in the `prop` layer (`kit_toon`).
- The relief cannot draw in the ground layer, because the ground's height test checks every upward vertex inside a tile against the tile's level. That test is the play grid's guard, and I will not loosen it.
- A layer of its own would add a draw call.

**Default:** the task goes to review with the 0.6-point rise written down here and in `round4/q5.json`, as the path's own paving and not clutter. The verifier judges it from `round4/q5_paving.png`.

**Alternative, if the lead prefers:**
- Either `mask_pass.gd`'s owner classes the relief as path. For example, the relief could be tagged with a mesh meta the mask pass reads, which would need the relief in its own surface of the prop mesh.
- Or I drop the lane stones inside the grid, keeping them on gravel paths and outside the play grid. That keeps Q5 at main's number and loses the card's "path stones raised" in the heist.

## Exceptions for the lead to grant at the merge

- **`client/world/realm_kit.gd`: GR1-R7, granted by the lead in cycle 298 (M133).** It holds one line after `kg.build(...)`: `GroundReliefGrid.build(kg, prop, ...)`. No new node or draw call; walkable heights unchanged; outcrops only on blocked tiles outside the vault's footprint.
- Everything else is inside the task's files: `ground_relief*.gd`, `island_builder.gd`, the ground tests and the audit folder.

## Hazards for the lead

- **`island_builder.gd` is at the gdlint limit of 1000 lines.** Balance any line added there.
- **heist_play has 668 triangles under the 60,000 mesh budget.**
- **The relief must stay out of `kg.terrain`.** The ground's height test fails if a raised stone shares the ground mesh.
- **WM1 models inside the vault's footprint, GR1 outside it.** `stones_of`, `cobbles_of` and the outcrops all take the vault's centre and keep off its footprint.

## Code review before the handoff (order 8)

I reviewed the diff against main myself, and the ground suite covers the risks:
- the ground mesh is unchanged (a test);
- the relief stands still (a test);
- the rocks keep 0.22 m from every tile's centre (a test);
- cobbles and stones keep off the vault's footprint and off wet or uneven tiles (tests);
- the hook passes the vault's centre only when the vault is inside the grid.

The `standing(-1000)` call is restored to the layer's previous rest and anim after the build, so the props laid after it keep their motion. A test holds that too.

## Tried and failed

- **The relief inside `kg.terrain` (rounds 2 and 3):** the stones and cobbles moved some grid vertices by about 3 cm. Four ground tests failed: the play grid's heights, the storehouse's foot and the MID vertex count. Moving the relief to the `prop` layer fixed all four.
- **Steps of 0.4 m (rounds 1 to 3):** they did not read at play distance.

## History

- **3D1-GR1-ground merged** (D39, the painted meadow). Its handoff is in git history, in this file at aef1abc3. Its pictures are in `docs/art/3d-quality/audit/ground/`.

## Requests

- GR1-R1 to GR1-R6: settled.
- GR1-R7: granted in M133.
- **GR1-R8: open**, with the default above.
