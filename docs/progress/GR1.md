# GR1 ground: progress

- Status: resync on M117 (cycle 281), Opus 5.5 at effort high. Full checks run next on the round 9 commit; ready_sha is set once they pass.
- Progress: today's main merged twice (abc350d9, then f0675032, docs only). world_model_tests.gd keeps both lines, KitPropsTests and GroundTests. Round 9 is rendered on main 2ca4e6d3. 12 of 12 ground tests pass (new test 12). Every frame's triangle total is at or under main's, with the same draw calls. heist_play's world mesh is 58628, under 60000. Every mask figure is within its tolerance.
- Checks: earlier PASS on 2c47b411 (before the resync). This commit's run is recorded in the status file.
- Next: the lead's verifier and the blind comparison.
- Blocked by: nothing. D34 lifts D25's wait on 3D1-LL1-light. 3D1-WM1-buildings was sent back (M119): if it merges before this task, I merge main again and re-measure.
- Owner decision needed: none.

## The resync (M117)

- The conflict: one line each in `client/tests/world_model_tests.gd` (KT1's `KitPropsTests` and my `GroundTests`). Both are kept.
- The budget on today's main. KT1's props raised every heist frame. Against that main, my branch's realm_home came out 1309 mesh triangles over main's.
  - The cause was the choice of LOD, not geometry. The ground mesh has main's geometry, and only its vertex colours differ. `StageLod` builds the LODs with `ImporterMesh.generate_lods`, whose simplifier counts colour error. My ground paint raised the coarse level's error from 2.01 to 2.72 m, so at realm_home's distance the renderer drew the finer level. The clumped tufts also gained a third LOD level.
  - The fix, in my files only:
    - softer ragged edge noise (0.2/0.1, was 0.3/0.15);
    - the contact shade at 0.04 (was 0.08);
    - wider tufts (radius 0.1 to 0.35, was 0.06 to 0.26);
    - each pool's disc on 16 sides (was 20).
  - A stone sat across each pool's outflow, damming the water as it left. The stone ring now leaves a gap there; its random draws are kept, so the rest of the island keeps its seeds. New ground test 12 failed before this fix and passes after it.
  - `island_builder.gd` is at 1000 lines, the linter's limit.
- **A warning for later work:** this LOD error reacts sharply and unevenly to the ground paint. A small change to the paint can flip realm_home back over main's budget. Re-measure realm_home after any change to `KitGround.paint()`.

| Deliverable | Status | Evidence |
|---|---|---|
| Play grid heights unchanged | done, tested | `client/tests/ground_tests.gd` tests 1 and 2 |
| Middle tone, broad patches | done, tested | tests 3 and 4; `client/world/kit_ground.gd` `paint()` |
| Worn patch under every building and prop | done, tested | test 5; `near_box("apron")`, `near_box("foot")` |
| Darker rim toward the grid's edge | done, tested | test 6 |
| Pools' outflows open, no stone across them | done, tested | test 12; `IslandBuilder.waterfalls()` |
| Grass in clumps | done, tested | test 7; `_tufts` |
| Banks, terraces and a shore past the grid | done, tested | test 8; `client/world/island_builder.gd` `height()`, `meadow()` |
| Soft dark ring where objects meet the grass | done | `paint()` contact ring |
| Faint tile grid | already on main | `kit_ground.gdshader` seam |
| Flowers in drifts at the edges | done, tested | test 9; `LookFlora.drifts()` (same bush count) |
| Boulders breaking the rim | done, tested | test 10; `LookShore.rim_rocks()` (`client/world/look_shore.gd`) |
| Foam where the falls leave their pools | done, tested | test 11; `LookShore.churn()` |
| Paths and plaza | on main already | trails `kit_ground.gd` `trail_at`; flagstone courtyard round the Keeper's Spire (`realm_kit.gd:173`, painted at `kit_ground.gd:299`), the Heart's Spire on its clock dial |

## Rounds

Pictures are in `docs/art/3d-quality/audit/ground/roundN/`, at the same settings as the before set.
- Rounds 1 to 6: rendered against old main (7e24cd6). Their before set is replaced.
- Rounds 7 and 8: on main 698f0edb (its before set is replaced by round 9's).
- Round 9: on main 2ca4e6d3, after the resync.
- `before/`: rendered on main 2ca4e6d3 (the worktree at that commit), with `audit.py <out> --only heist_play,heist_world,heist_close,heist_dusk,realm_home,builder`. It holds the six pictures this task touches.

- Round 1: lighter, softer grass (#94AE78), patches of tone, worn patches, terraces. It read gray-olive, and the terraces barely showed.
- Round 2: lighter still (#96B47A), with a lighter middle. Q3 rose (see "Tried and failed").
- Round 3: the grass back near main's luma (#8AA272), with only the grid's outer row darkened. heist_play's Q3 came back within tolerance.
- Round 4: a little more green at the same luma (#86A46C).
- Round 5 (not kept): flowering bushes in drifts at the edges, and a boulder leading each rim cluster. The boulders read as flat reddish plates.
- Round 6: grayer, sunk boulders, and white water where each fall leaves its pool.
- Round 7 (today's main): main brought in and retuned.
  - Changes: the heart's grass is #7FA462; the grid's grass is 10% less saturated than the meadow's (`IslandBuilder.grid_grass`); a broad shade over the grid's outer tiles (test 6); steeper terraces.
  - Flaw: a dark diamond frame showed where the grid meets the meadow. The grid's edge was darkened, and the meadow just past it was not.
- Round 8: the diamond is gone and the foam is within budget.
  - The frame: the meadow carries the grid's edge shade on for 2 m past the edge and lifts it again (`IslandBuilder.meadow`).
  - The foam: on the builder screen it cost 288 triangles (three falls), and put that frame 218 triangles over main's. It is now two broad blobs a side, 20 triangles a fall (`LookShore.churn`).
  - Side-by-side pictures: `round8/compare_heist_play.png` and `round8/compare_realm_home.png` (main on the left).

- Round 9 (main 2ca4e6d3, the resync): round 8's look, kept under main's budget on main with KT1's props (the resync, above). Side by side, main on the left: `round9/compare_heist_play.png` and `round9/compare_realm_home.png`.

Mask figures, round 9 against main 2ca4e6d3 (`audit.py compare before round9`). It flags only the budget lines, which differ because they are lower. The Q3 tolerance is 3 points.
- Q3: every figure is within the tolerance. The largest rises are heist_play g0 (+2.4 points), builder g1 (+2.2), heist_world g0 (+1.6) and heist_world c2 (+1.3). The largest falls are heist_close c2, the fox (−1.9), and heist_play c2 (−1.4).
- Q11: unchanged everywhere.
- band and panels: unchanged.

Budget, round 9 against main 2ca4e6d3. Every frame is at or under main's, with the same draw calls:

| Picture | Round 9: world mesh / frame | Main: world mesh / frame |
|---|---|---|
| heist_play | 58628 / 162140, 144 draw calls | 59158 / 163174 |
| heist_world | 58318 / 154686 | 58848 / 155720 |
| heist_close | 53516 / 141690 | 54046 / 142724 |
| heist_dusk | 58366 / 154734 | 58896 / 155768 |
| realm_home | 22710 / 37811 | 22716 / 37817 |
| builder | 31359 / 61830 | 31710 / 62169 |
| universe_map, character | unchanged | |

- One line is not lower: builder's shadow triangles are 21272, against main's 21260 (+12). The world (−351) and the whole frame (−339) are both lower. For the verifier to weigh under rule 6.
- Round 8's mask figures and budget, against main 698f0edb, are in `round8/audit.json`.

## Score (scoring sheet, lines 3 and 8; my own reading, and the verifier scores blind)

- Line 3, grounding: 1 of 2.
  - What it has: a worn patch of earth under every building and standing prop (test 5), and a soft dark contact ring where objects meet the grass.
  - What's missing for 2: soft thrown shadows. Those are LL1's (3D1-LL1-light, paused). The figures still lean on their rings.
- Line 8, ground: 1 of 2.
  - What it has: broad patches of tone, worn patches, the trails and the Keeper's courtyard (from main), terraces and banks past the grid, boulders breaking the rim, flowers in drifts, and foam where the falls leave their pools.
  - What's missing for 2: at play size, the patches and terraces read softly, not boldly. The outer meadow reads a little hazier and grayer than main's richer green; that is a risk in the blind comparison.
  - My honest guess at the blind comparison: "slight" to "clear". The gain is in form, not in colour.

## Code review (requesting-code-review, a reviewer subagent on the diff against main)

Nothing critical or important. Minor points, left for the verifier to weigh, not changed after the checks ran:

- `kit_ground.gd` around line 285: the contact shade now comes from buildings' aprons and props' feet only. Blocked tiles, hedges and fences lose the old soft ring. The `occ` field is still filled but nothing reads it.
- `kit_ground.gd` `near_box`: 34 cell lookups per painted vertex. This costs build time only, not frame time.
- `tufts_on` and the patch noise are keyed to tile position, not the island's seed, as main's noise already is. So realms of the same size share their clump pattern.
- `look_shore.gd` around line 49: the comment says "no worse than before", but the foam adds 20 triangles per fall. Each picture's total is still at or under main's (the budget table above), because other cuts pay for it.
- `ground_tests.gd` `_clumps` tests `tufts_on`, not the tufts actually placed, which skip trail tiles. `_breakers`' "seated" check is true by construction.
- Two done_when items have no new test here:
  - Walkable tiles stay quiet (Q5): measured by the audit's figures, not by a unit test.
  - The paths between linked buildings: already on main (4cdf9052).
- `look_flora.gd:82` `n / 5` is integer division. It is meant that way and only warns.

## Tried and failed

- The resync's first budget fix: a wider worn foot (0.4) and a softer fall (0.07). It broke ground tests 3, 5 and 6, so it was dropped; the tests were not loosened.
- Capping the tuft layer at three or four LOD levels, or a 50% threshold, in my own builder: the tufts still kept three levels. The wider tufts fixed it instead.

- Lighter grass to make buildings stand off in gray (rounds 1 and 2). It made the tan crew and guards blend into the ground: heist_play c0's Q3 went from 0.129 (main) to 0.173, then 0.234. Commit b591ce2c's message says "Q3 down 3 to 7 points"; that was a misread of `compare`'s order (main's figure comes first) and is wrong.
- A lighter middle instead of a darker rim: same Q3 problem.
- A darker grass (#82A068): the open grass's value fell to 0.599, under test 3's floor. The test was not loosened.
- Softer light patches to help the fox's Q3: made it worse (0.188), undone.
- A desaturated palette for the whole island (round 7). It grayed the meadow. It was reverted in favour of grayer grass on the grid only (`grid_grass`).
- Deleting or relaxing test 6, to get rid of round 7's frame. It was refused, and GR1-R3 was settled on its default: the test is kept. The frame came from the shade stopping at the grid's edge, not from the test.
- `_banks` in test 8 first assumed the island's rim sits at the grid's edge; the island floats, so the test was rewritten to read the terrace steps past the grid.

## Requests

- GR1-R3 (lead): settled on its default (test 6 unchanged). Nothing to answer.

- GR1-R2 (lead): new file `client/world/look_shore.gd` (with its `.uid`), the rim boulders and the falls' foam split out of `island_builder.gd`, which had passed the linter's 1000-line limit. It is ground work in the pattern of `look_flora.gd`; default: it is mine, and the lead adds it to GR1's owned files at review.

- GR1-R1 (lead): one line `GroundTests.new(check).run()` in `client/tests/world_model_tests.gd`, since `run.gd` is at its 1000-line limit. No answer in 45 minutes, so its default is applied on this branch; the lead grants or refuses it at review.

- GR1-R4 (lead), granted in M112 and applied (one line, kit_tests.gd:164): kit_tests.gd:165 (21.1) expects the skirt to end in `colours["grass"]`. This branch's meadow turns to `KitGround.grid_grass(grass)` beside the grid, and the skirt ends in that colour. Ask: the expected colour becomes `KitGround.grid_grass(colours["grass"])`. Default, if there is no answer in 45 minutes: the skirt ends in the raw palette grass, as the test reads.
