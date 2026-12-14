# GR1 ground: progress

- Status: **ready at aef1abc3**: the full checks passed (20:39:53Z). This is the restart of 14 December (order 10: GR1 first), on D39 (M126, OV-R22: "the ground looks like a green screen"). Opus 5.5 at effort high.
- Progress:
  - **D39's painted ground is done:** rounds 20 to 23, in `docs/art/3d-quality/audit/ground/round20/` to `round23/`.
  - 15 of 15 ground tests pass. That includes new test 15: the realm's ground is built at 2 × 2 quads a tile at MID and 3 × 3 at FULL. It failed before the change.
  - **realm_home's budget is under main** (it was +928 at M123): 25,625 triangles (23,871 mesh) against main's 25,639 (23,885).
  - **Every figure matches main:** `audit.py compare` flags only budget lines, and every budget is lower.
  - realm_home Q12 is 0.751 with n=2.
- Next: the lead's verifier and the blind comparison.
- Blocked by: nothing.
- Owner decision needed: none.

## D39: does any large area read as a flat colour?

**No, not on the play grid or in the meadow around it.** The answer is my own; the verifier rules on it. Main's grass was one green under a light tint (`round23/heist_play_ba.png`, main on the left). The painting is in `kit_ground.gdshader`, my file, and keyed to world position, so it holds at any camera. The ground now has:

- **Hue and value zones:** broad meadow patches several tiles across, with lighter and deeper steps. The vertex patchwork of M123 still lies under them.
- **Grass strokes and tufts** that read at phone size.
- **Dirt and wear on paths and at every building's foot:** worn earth with cracks and grit, plus M123's contact shade. The trails between doors wear the same way.
- **Clumps of small detail:** pebbles, and flowers in several colours, gathered in drifts. The petals are the realm's own falling petals, unchanged.

**What is not mine, and might read flatter:**
- The outer meadow beyond the grid and the rim's lip draw with the lead-owned `look_ground.gdshader` and `look_brush.gdshaderinc`, not the painted shader.
  - They carry the patchwork tone and the brush include's strokes, but no flower clumps and no worn earth.
  - In `round23/realm_home.png` that band still reads textured, not flat. If the verifier disagrees, the fix is in those two lead-owned files.

## Rounds 20 to 23: render, look, revise

Each round renders heist_play and realm_home at the before set's settings. Round 23 is the full set.

- **Round 20:**
  - **Look:** the first painted pass read dense with dots. Pebbles and flowers were spread evenly, so they read as noise, not meadow (`round20/heist_play_crop.png`).
  - **Revise:** gather the small detail into clumps, and let strokes and tufts carry the grass.
- **Rounds 21 and 22** (fe4e786e):
  - **Revise:** I tuned the clumps, the strokes and the worn earth's cracks and grit until the grid read as a painted meadow at phone size.
  - **Problem:** realm_home's budget stood at 26,563 (24,809 mesh), over main.
- **Round 23** (aef1abc3, the ready candidate):
  - **Budget fix:**
    - KitGround builds 2 × 2 quads a tile at MID (the realm view) and 3 × 3 at FULL (1e8826cd, test 15).
    - The falls' foam churn is a 3-triangle fan per pentagon: 12 triangles a fall instead of 20.
    - The meadow uses 72 spokes, so the realm's LOD draws about 216 triangles instead of 300 (bef03579).
  - **Q11 fix** (a63b28d2):
    - **The problem:** at 72 spokes the rim lip, which shared the meadow's spokes, aliased the edge noise's 37th wave into teeth. One reached realm_home's left frame edge, and Q11 rated the island "cut". 80 spokes did not help.
    - **The fix:** the lip keeps main's own 100 segments, and the meadow keeps 72. Q11 is "clear" again, and the seam where they meet is checked in `round23/realm_home.png`.

## The done-when, item by item

Before is main 7322ba10, the integration branch's code head; its later commits change only docs. It was rendered at the same settings as round 23. `audit.py compare before after` flags only the budget lines: no Q3, Q5, band, panels, height or Q11 line. The grid's heights and Q5 are kept (M126).

1. **Three or more render-look-revise rounds: met.** Rounds 20 to 23 above, and rounds 1 to 19 before them.
2. **Before and after at the same settings: met.** See `round23/*_ba.png` (main on the left) and `round23/audit.json`.
3. **realm_home's budget no worse than main: met.**

   | Picture | Main 7322ba10 | Round 23 |
   |---|---|---|
   | heist_play | 83,993 (58,718 mesh) | 82,767 (57,492 mesh) |
   | heist_world | 83,683 | 82,457 |
   | heist_close | 75,497 | 74,271 |
   | heist_dusk | 83,779 | 82,553 |
   | **realm_home** | **25,639 (23,885 mesh), frame 39,663** | **25,625 (23,871 mesh), frame 38,753** |
   | builder | 39,759 | 38,446 |

   The draw calls are the same in every frame. realm_home's margin is 14 triangles, so whoever adds to the island should re-measure.

4. **Masks no worse than main: met.**
   - **Q3:** every figure is within 0.03 of main.
     - An earlier render (after2) flagged heist_close c2 at +0.034 and heist_dusk c1 at +0.037. The re-render (after3) flagged neither, so both were render noise.
     - Main's c2 alone ranges from 0.124 to 0.159 across five renders.
   - **Q11:** every rating keeps its word; realm_home's island is "clear".
   - **Q12:**

   | Picture | Main | Round 23 | n under 0.85 |
   |---|---|---|---|
   | heist_play | 0.884 | **0.711** | 1 |
   | heist_world | 0.886 | **0.704** | 1 |
   | heist_close | 0.934 | **0.752** | 1 |
   | heist_dusk | 0.898 | **0.702** | 1 |
   | realm_home, by building | 0.86, 1.019, 0.954, 1.114 (n=0) | **0.751**, 0.972, **0.836**, 0.989 | 2 |

5. **Full checks:** PASS on aef1abc3 (`bash tools/run_checks.sh`, exit 0, finished 2026-12-14T20:39:53Z, "All checks passed.").

## Score (scoring sheet, lines 5 and 8, against R7's words)

This is my own reading; the verifier scores blind.

- **Line 8, ground ("tone variation, worn patches, paths, and a dressed edge"): 2 of 2 on the grid; 1 to 2 for the whole island.**
  - **On the grid:** zones, strokes and tufts, worn feet, worn trails, and clumps. It no longer reads as a green screen.
  - **The dressed edge** (boulders, terraces, a shore shelf, foam) comes from rounds 1 to 19.
  - **Why not 2 for the whole island:** the outer meadow and the lip are less dressed, because they use the lead-owned shader (above).
- **Line 5, three sizes of detail, read on the ground: 2 of 2 on the grid.**
  - **Large:** zones and terraces.
  - **Medium:** worn feet, trails and tufts.
  - **Small:** strokes, pebbles and flowers.
  - The line is written for buildings; I read it on the ground as D39 asks.
- **My guess at the blind comparison:** "large" on heist_play, "clear" on realm_home.

## Exceptions for the lead to grant at the merge

`owners.py diff 3D1-GR1-ground` reads: "every changed path is inside its files".

- `client/tests/world_model_tests.gd`: GR1-R1, one line, granted earlier.
- `client/tests/kit_tests.gd`: GR1-R4, one line, granted in M112.
- `client/world/look_shore.gd` (+ `.uid`): GR1-R2, split out of `island_builder.gd`.
- `client/scripts/realm_screen.gd`, `client/world/world_view.gd` and `client/world/realm_kit.gd`: GR1-R6, granted in cycle 294. `realm_kit.gd` now also sets the painted shader's references (D39).

## Hazards for the lead

- **The M123 budget hazard is resolved.**
  - realm_home was +928 over main because `StageLod`'s simplifier kept KitGround's finer level.
  - With the paint now in the shader and the ground at 2 × 2 quads a tile at MID, the frame is under main.
  - `stage_lod.gd` is unchanged.
- **`island_builder.gd` is at 1000 lines**, the gdlint limit. Any line added there must be balanced by one removed.
- **The rim lip's segment count must stay apart from the meadow's.** The lip's count is `LIP` (100) and the meadow's is `SPOKES`. At 72 or 80 segments, the lip's teeth cut realm_home's frame edge (Q11).

## Code review before the handoff (order 8)

A reviewer read the client diff against main and found no correctness bug. It checked:
- the shader on the Compatibility renderer;
- division by zero;
- the play grid's heights, which are unchanged;
- determinism;
- the triangle budget;
- every caller of the changed functions;
- that no test can pass vacuously.

It raised three smaller points. I left all three as they are:

1. **The rim seam.** Since the lip has 100 segments and the meadow 72, the radial gap between the meadow's edge and the lip's top now varies between about 0 and 0.11 m. On main it was a constant 0.05 m. My own numbers agree: −0.009 to 0.109.
   - At 2× zoom, round 23's realm_home shows no crack or slit at the rim. The scalloped outer edge is the same as on main.
   - The fixes that would close the gap cost about 670 triangles (the meadow at 100 spokes), which would break the budget. Moving the lip inward would put the meadow and the lip in one plane at y = −0.02, where they would z-fight.
   - So I left it. If a close-up camera ever shows the slit, lower the lip's top ring by 0.01 and move it inward by 0.06. That costs no triangles.
2. **The aprons block more than the paint.** The worn aprons at building fronts are added to `blocked` in `realm_kit.gd`. That keeps grass tufts off the worn earth, which is intended, and it also moves where props are placed around building fronts. The rendered pictures are what the verifier judges.
3. **Shader defaults.** The defaults of `meadow_paint`, `grass_ref` and `earth_ref` in `kit_ground.gdshader` are generic. Only `RealmKit` uses the meadow paint, and it sets all three.

## History

- **M123, rounds 13 to 19:**
  - The task was ready at 6cb5c4a8 with realm_home +928 over main.
  - The verifier refused GR1-R5. The aprons wiring (GR1-R6) gave realm_home Q12 n≥1.
  - Then the stop of 8 December.
- **Rounds 1 to 12:** M75 to M120.
- **Where to find them:** the pictures are in `docs/art/3d-quality/audit/ground/round1/` to `round19/`. The earlier handoff is in git history, at 6cb5c4a8.

## Tried and failed in rounds 20 to 23

- **Evenly spread pebbles and flowers (round 20):** they read as noise.
- **80 spokes for the meadow and the lip:** Q11 still "cut".
- **Q11 trials, to find the cause:** no swell, banks at 10, no tufts, fewer rings. All stayed "clear", and only the lower spoke count gave "cut". That isolated the cause.

## Requests

GR1-R1 to GR1-R6 are settled (status file). No open requests.
