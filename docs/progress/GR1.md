# GR1 ground: progress

- Status: Working. 3D1-GR1-ground (phase 1, task 4, layer L2), Opus 5.5 at effort medium.
- Progress: ground with form in place (terraces, shore, worn patches, patches of tone, clumped grass, darker rim); 11 of 11 ground tests green; six render rounds.
- Checks: full checks pass on fb141aa8 (before main is merged in).
- Next: the far terraces' read; then wait for 3D1-LL1-shadows and 3D1-LL1-light on main, merge main, retune, re-render.
- Blocked by: merge waits on 3D1-LL1-shadows and 3D1-LL1-light (the card's rule).
- Owner decision needed: none.

| Deliverable | Status | Evidence |
|---|---|---|
| Play grid heights unchanged | done, tested | `client/tests/ground_tests.gd` tests 1 and 2 |
| Middle tone, broad patches | done, tested | tests 3 and 4; `client/world/kit_ground.gd` `paint()` |
| Worn patch under every building and prop | done, tested | test 5; `near_box("apron")`, `near_box("foot")` |
| Darker rim toward the grid's edge | done, tested | test 6 |
| Grass in clumps | done, tested | test 7; `_tufts` |
| Banks, terraces and a shore past the grid | done, tested | test 8; `client/world/island_builder.gd` `height()`, `meadow()` |
| Soft dark ring where objects meet the grass | done | `paint()` contact ring |
| Faint tile grid | already on main | `kit_ground.gdshader` seam |
| Flowers in drifts at the edges | done, tested | test 9; `LookFlora.drifts()` (same bush count) |
| Boulders breaking the rim | done, tested | test 10; `LookShore.rim_rocks()` (`client/world/look_shore.gd`) |
| Foam where the falls leave their pools | done, tested | test 11; `LookShore.churn()` |
| Paths and plaza | on main already | trails `kit_ground.gd` `trail_at`; flagstone courtyard round the Keeper's Spire (`realm_kit.gd:173`, painted at `kit_ground.gd:299`), the Heart's Spire on its clock dial |

## Rounds

Pictures in `docs/art/3d-quality/audit/ground/roundN/`, same settings as the before set (main 7e24cd6):
`audit.py <out> --only heist_play,heist_world,heist_close,heist_dusk,realm_home`.

- Round 1: lighter, softer grass (#94AE78), patches, worn patches, terraces. Read gray-olive; terraces barely visible.
- Round 2: lighter still (#96B47A) with a lighter middle. Q3 rose (see "Tried and failed").
- Round 3: grass back near main's luma (#8AA272), only the grid's outer row darkened. heist_play Q3 back within tolerance; heist_dusk better than main.
- Round 4: a little more green at the same luma (#86A46C), less gray-olive.
- Round 5 (not kept): flowering bushes in drifts at the edges; a boulder leading each rim cluster. The boulders read as flat reddish plates in the dirt colour.
- Round 6: the boulders grayer stone, a little smaller and sunk deeper; white water churning where each fall leaves its pool (blobs in the water shader's foam band: at UV.x 0 it paints the bank's wall, sandy, as a first try showed).

Mask figures against main (`audit.py compare before round6`; the first number is main's):
heist_play, heist_world, heist_dusk and realm_home have no Q3 regression. **heist_close c2 (the fox) is 0.153 on main and 0.185 to 0.197 on mine (two renders of the same code differ by 0.012, so this figure's Q3 is noisy run to run), over the 0.03 tolerance.** The cause is local: a light grass patch lands behind the fox's head where main had darker grass. It moves with patch placement and with light; the retune after LL1's light is on main must close it before ready.

Budget, all no worse than main (round 6): heist 84427 triangles at 70 draw calls (main 84602, 70); heist_close 76241 at 71 (main 76416, 71); heist_dusk 84475 (main 84650); realm_home 28171 at 74 (main 29207, 74).

## Score (scoring sheet, my own reading; the verifier scores blind)

- Line 3, grounding: 2 of 5. Worn patches and contact rings ground buildings and props; figures still rely on their rings.
- Line 8, ground: 2 of 5. Tone patches and terraces give form; boulders break the rim and foam marks the falls; trails and the Keeper's courtyard come from main; the far terraces read faintly at today's camera.

## Tried and failed

- Lighter grass to make buildings stand off in gray (rounds 1 and 2). It made the tan crew and guards blend into the ground: heist_play c0's Q3 went from 0.129 (main) to 0.173, then 0.234. Commit b591ce2c's message says "Q3 down 3 to 7 points"; that was a misread of `compare`'s order (main's figure comes first) and is wrong.
- A lighter middle instead of a darker rim: same Q3 problem.
- A darker grass (#82A068): the open grass's value fell to 0.599, under test 3's floor. The test was not loosened.
- Softer light patches to help the fox's Q3: made it worse (0.188), undone.
- `_banks` in test 8 first assumed the island's rim sits at the grid's edge; the island floats, so the test was rewritten to read the terrace steps past the grid.

## Requests

- GR1-R2 (lead): new file `client/world/look_shore.gd` (with its `.uid`), the rim boulders and the falls' foam split out of `island_builder.gd`, which had passed the linter's 1000-line limit. It is ground work in the pattern of `look_flora.gd`; default: it is mine, and the lead adds it to GR1's owned files at review.

- GR1-R1 (lead): one line `GroundTests.new(check).run()` in `client/tests/world_model_tests.gd`, since `run.gd` is at its 1000-line limit. No answer in 45 minutes, so its default is applied on this branch; the lead grants or refuses it at review.
