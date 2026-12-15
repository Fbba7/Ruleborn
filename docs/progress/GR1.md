# GR1 ground: progress

- Task: **3D1-GR1-relief** (D40, "real form, not paint"), on GR1's seat after 3D1-GR1-ground merged (order 10, 14 December). Opus 5.5 at effort high.
- Status: **ready at a0ee6e8e** (2026-12-15T08:15Z), round 5, the send-back M135 answered (restart, cycle 300). Full checks: PASS, "All checks passed." (08:14:54Z, recorded). Later commits touch only this file and the status file. Owners diff: only `client/world/realm_kit.gd`, GR1-R7 (granted, M133), unchanged since c852ac9e.
- Progress:
  - Rounds 1 to 5, in `docs/art/3d-quality/audit/3D1-GR1-relief/round1/` to `round5/`; `before/` is main at the task's start, at the same settings.
  - The relief is geometry: chunky terraces past the grid, rock outcrops round the vault, raised lane stones and gravel-path cobbles, darkened feet and crevices in the vertex colour.
  - 43 of 43 ground tests pass (`client/tests/ground_only_tests.gd`), with the relief's own tests in `ground_relief_grid_tests.gd` and `ground_relief_tests.gd`.
  - Draw calls equal main's in every picture, and every picture stays under 60,000 mesh triangles.
- Next: the lead's verifier and the blind comparison.
- Blocked by: nothing.
- Owner decision needed: none.
- **Open for the lead: GR1-R9 (vault rocks in the audit maps, below)**, with a default.

## M135, point by point

1. **Rocks outside WM1-R24's rounded square: done.** No vertex of a rock or its flare comes within a Chebyshev distance of 0.90 (`SQUARE`) of the vault tile's centre. A rock is placed only if its centre's Chebyshev distance, less 1.45 × its radius (the reach of its flare, the farthest vertex), is at least 0.90. The diagonal rocks are gone. Each corner has two candidates, one along each side of the square, pushed out past 0.90.
2. **Outcrops only on blocked tiles (M133's term): done.** All four corners of a rock's box (centre ± 1.45 r) must be on tiles KitGround marks blocked (`apron`), dry and level with the vault. A box spans at most 2 × 2 tiles, so every tile a rock touches is checked.
3. **The test fails before the fix: done.**
   - `_rocks_at_corners` now checks that each rock's tile is blocked.
   - The new `_rocks_outside_the_square` lays the relief on bare ground with the vault's neighbours blocked. It checks that at least four rocks are laid, that every vertex keeps a Chebyshev distance of at least 0.90, and that every vertex stands on a blocked tile.
   - On c852ac9e's `rocks_of`, tests 36, 38 and 39 failed. All 43 pass at 4bfc3f3.
4. **Pictures: done.** Round 4's `q5.json` and `q5_paving.png` are on the candidate. All six pictures are re-rendered in `round5/`, with heist_close and heist_play among them. Draw calls are equal everywhere. The heist peaks at 58,932 triangles, under 60,000.

**What it costs in the pictures:** in every audit map, no tile round the vault is blocked. RealmKit's blocked set holds the buildings' footprints and aprons, not the vault. So the vault gets **no rocks** there, and heist_close shows it on the grass with WM1's own foot. Rocks still grow where a map blocks the vault's corners, as the tests show. Request GR1-R9 is below.

## "Is any relief only painted?" No, as far as I can find

The answer is my own; the verifier rules on it. Main's relief was a 0.24-unit terrace and painted ovals. Now:

- **Terraces and slopes** (`ground_relief.gd`, `island_builder.gd`): past the grid the meadow climbs in two steps, 0.6 m and 0.45 m, each a steep 0.22 m riser between a rounded lip and a filleted foot, then banks down to the shore. The meadow's rings crowd onto the risers, so the step is in the mesh. Each lip is lighter and each riser foot darker in the vertex colour, from the form (its slope and curvature), and the steep earth is darker.
- **Rock outcrops** (`ground_relief_grid.gd`, `_rock`): faceted boulders with a light crown, a bevel ring, dark crevice flanks and an earth skirt. They grow at the vault's corners, outside WM1-R24's rounded square (Chebyshev 0.90), only on blocked tiles; in the audit maps nothing round the vault is blocked, so none is laid there (M135). The rim's chunky bevelled rocks stand in the cliffs' mesh (round 1).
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
- **Round 5 (M135):**
  - **Change:** the rocks moved outside the vault's rounded square and onto blocked tiles only.
  - **Look:** the audit maps lose their vault rocks, since nothing round the vault is blocked there. The rest is as round 4.
  - **Checks:** the first full pre-check (369b2bb) failed gdlint's class-definitions-order in the test file (a `var` before the new constants). a0ee6e8 moves it; the full checks pass there ("All checks passed.", 08:14:54Z).
  - **Correction:** round 4's notes counted "95 stones" in the home kit. At this commit the home island's kit lays 0 lane stones and 43 cobbles, and `stones_of` has not changed. All of realm_home's drop (27,904 → 25,582) comes from `rocks_of`: with c852ac9e's `rocks_of` on this tree, it renders 27,904 exactly.

## The done-when, item by item

1. **Terraces and slopes read at the play camera: partly.** They read clearly at heist_close and at the rim, and faintly at heist_play. See "What is missing".
2. **Outcrops grow out of the ground, round the vault first, with modelled dips and crevices: met in the code and the tests, not in the audit maps.** M135 keeps them to blocked tiles outside the rounded square, and no audit map blocks the vault's corners (GR1-R9). The dips between boulders are modest.
3. **Path stones raised a few cm, bevelled; the cliff edge chunky rock: met.**
4. **Tufts as geometry, painted strokes beneath: met** (from the ground task, kept).
5. **Crevices and every foot darkened in the mesh: met for the relief.** Buildings' feet keep the ground task's worn apron and the toon contact shade. The house has no rock at its foot.
6. **Play-grid rules:**
   - **Walkable heights unchanged: met.** `ground_tests.gd` `_heights` passes, and a new test holds that the relief leaves the ground's triangles as they were.
   - **No relief hides a unit: met.** A test keeps every rock at least 0.22 m from every tile's centre, and every rock on blocked tiles outside the vault's rounded square. Q11 keeps every word, and Q3 is within 0.001 of main.
   - **Q5: 6.22% → 6.84% on heist_play, accepted (GR1-R8, granted in M135).** The 1,880 new pixels are the lane's raised stones, the card's paving (`round4/q5.json`, `round4/q5_paving.png`). The rocks never stood on the paths, so round 5 does not move Q5.
7. **Budget: met.** Draw calls equal main's; triangles stay under rule 6's 60,000.

   | Picture | Main (mesh) | Round 4 | Round 5 (mesh) | Draw calls |
   |---|---|---|---|---|
   | heist_play | 57,492 | 59,332 | 58,932 | 90 = 90 |
   | heist_world | 57,182 | 59,022 | 58,622 | 89 = 89 |
   | heist_close | 52,380 | 54,220 | 53,820 | 81 = 81 |
   | heist_dusk | 57,278 | 59,118 | 58,718 | 89 = 89 |
   | realm_home | 23,871 | 27,904 | 25,582 | 95 = 95 |
   | builder | 32,548 | 35,593 | 35,153 | 90 = 90 |

   - heist_play has 1,068 triangles left under 60,000. Whoever adds to the heist should re-measure.
8. **The other mask figures: as main, within a pixel or two** (heist_play, mask pass, main against round 4):
   - Q1, Q2 and Q11: the same as main.
   - Q3: the least-seen figure is 0.128 against 0.1276.
   - Q4: the worst head is 0.062 on both, main's own fail. Crew c1's head is 0.926 against 0.928.
   - Q6: the same as main.
   - Q12: 5 of 5 figures shadowed. The vault's foot is darker (0.656 against 0.727), and the cliffs stay darker than the tops (89.1 against 104.6; main 89.5 against 104.7).
   - `audit.py compare before round4` and `compare before round5` report only the budget lines.

## Score (scoring sheet, lines 3, 7 and 8)

This is my own reading; the verifier scores blind.

- **Line 3, grounding: 1 of 2.** In the audit maps the vault's foot is WM1's own, with no rocks (M135); the house's foot is only darkened.
- **Line 7, chunky bevelled form: 1 of 2.** The stones and cobbles are chunky and bevelled, in the heist and the town; the boulders now show only where the vault's corners are blocked.
- **Line 8, ground: 1 of 2, nearer 2.** Every stone that was painted proud is now geometry, and the terraces read as steps, faintly at play distance.
- M135's blind comparison on round 4: "clear" on all six pictures, 10 of 20. Round 5 loses only the vault's rocks; the rest is round 4's.

## What is missing

- **The vault has no rocks in the audit maps** (GR1-R9).
- **The terraces are still soft at play distance.** Taller steps would change the island's silhouette past the grid.
- **The outcrops' dips are modest.** The boulders stand close, but the ground between them is not cut down.
- **The stones use the toon shading with vertex colours,** not the ground's painted brush, so close up they read cleaner than the meadow.
- **The builder's cobbles are sparse.** A cobble is laid only where a whole one fits the ribbon, so the path's edges keep the painted stones.
- **The house's foot has no rock**; only the vault was asked first.

## GR1-R9 (vault rocks in the audit maps): request to the lead, with a default

Under M133 and M135, outcrops grow only on blocked tiles outside the vault's rounded square. No audit map blocks a tile round the vault: RealmKit's blocked set holds the buildings' footprints and aprons, not the vault. The rocks the verifier saw at the vault's foot in round 4 are therefore gone from every picture.

**Default:** the task goes to review as it is. The rocks stay in the code and the tests, ready for any map that blocks the vault's corners, and the vault's foot is WM1's.

**Alternative, if the lead wants rocks at the vault in these maps:** blocked ground at the vault's corners, outside 0.90. That is RealmKit's blocked set (the vault's own apron) or WM1's footprint, and neither file is mine. The walkable grid would change, so it would need the owner of the play grid.

## Exceptions for the lead to grant at the merge

- **`client/world/realm_kit.gd`: GR1-R7, granted by the lead in cycle 298 (M133).** It holds one line after `kg.build(...)`: `GroundReliefGrid.build(kg, prop, ...)`. No new node or draw call; walkable heights unchanged; outcrops only on blocked tiles outside the vault's footprint.
- Everything else is inside the task's files: `ground_relief*.gd`, `island_builder.gd`, the ground tests and the audit folder.

## Hazards for the lead

- **`island_builder.gd` is at the gdlint limit of 1000 lines.** Balance any line added there.
- **heist_play has 1,068 triangles under the 60,000 mesh budget.**
- **The relief must stay out of `kg.terrain`.** The ground's height test fails if a raised stone shares the ground mesh.
- **WM1 models inside the vault's footprint, GR1 outside it.** `stones_of`, `cobbles_of` and the outcrops all take the vault's centre and keep off its footprint.

## Code review before the handoff (order 8)

I reviewed the diff against main myself, and the ground suite covers the risks:
- the ground mesh is unchanged (a test);
- the relief stands still (a test);
- the rocks keep 0.22 m from every tile's centre, a Chebyshev 0.90 from the vault's, and stand only on blocked tiles (tests that failed on c852ac9e's code);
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
- GR1-R8: granted in M135 (the lane stones are the card's paving; Q5 at 6.84% accepted).
- **GR1-R9: open**, with the default above.
