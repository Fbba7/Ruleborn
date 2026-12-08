# GR1 ground: progress

- Status: send-back M120 (verifier on candidate 4175080c), Opus 5.5 at effort high. Rounds 10, 11 and 12 are done. The code is a46dfd43 (round 11); 99f71f81 adds the rounds' pictures. The code review is done (below). The full checks run on this handoff's commit, then ready.
- Progress: 13 of 13 ground tests pass, including new test 6 (each building's foot is darker than the open grass), which failed before the fix. Every mask figure is within its tolerance against main 31c08ae5. Every frame's triangle total is under main's, with the same draw calls. Q12 is lower than main's on all four heist frames. On realm_home, Q12 is still n=0; see item 2.
- Checks: earlier PASS on d3fcceab. This commit's run is recorded in the status file.
- Next: the lead's verifier and the blind comparison.
- Blocked by: nothing.
- Owner decision needed: none.

## M120, item by item

The before set is `before/`, re-rendered on main 31c08ae5 (commit 36ca1c32). Round 11 is `round11/`. Since then main has gained only the lead's docs commits (cycles 285 and 286).

1. **heist_play gains "clear".** That is the blind comparison's call. Here is what changed for it, with main on the left in `round11/compare_heist_play.png`:
   - every building stands in a dark trodden foot, with a ring that fades out most of a tile from the wall;
   - the patches have more contrast (light patches +0.05 saturation and +0.1 lightness, dark patches −0.08 lightness);
   - the law decals still show (the teal pylon ring and the vault zone).
2. **Q12 no worse than main.** Measured as the verifier does: the 16 px band below each building, over the mean of all uncovered tops.

   | Picture | Main 31c08ae5 | Round 11 |
   |---|---|---|
   | heist_play | 0.903 | **0.838** |
   | heist_world | 0.907 | **0.849** |
   | heist_close | 0.985 | **0.920** |
   | heist_dusk | 0.938 | **0.897** |
   | realm_home, by building | 0.830, 0.955, 0.991, 1.19 (n=1) | 0.876, 1.035, 0.975, 1.17 (n=0) |

   - The four heist frames meet the item. realm_home does not: its first building, the well, reads 0.876, against main's 0.830.
   - **Why the well's band stays at 0.876** (round 12 is the evidence):
     - Main's band was darker because of main's wide apron. It was interpolated, broken by noise, and dark from main's `occ` shade. On this branch, the apron is keyed to each building's footprint distance.
     - Paint changes keyed to that distance do not move the well's band at all (pixel difference 0.00). The band sits below the well's bbox, in screen space past its foot, on ground that belongs to the next tiles.
     - Round 12 holds three trials, each `realm_home_X.png` with `audit_X.json`:
       - (a) No light patches near buildings: no change.
       - (b) A wider ring round props: the well reached 0.808, but only because a lamp post's foot reaches into the band. It broke ground tests 3 and 6.
       - (c) A dark halo round every building: no change to the well. It broke tests 3, 6 and 7.
     - None was kept, and no test was loosened.
     - The well's foot still reads through the trodden earth, the contact ring and the shadow blob.
   - **For the verifier:** the four heist frames improve by 0.04 to 0.065, and realm_home's other three buildings sit within 0.08 of main, two of them lower. If n≥1 on realm_home is required, the only route I found means changing the props' feet across the grid, which breaks tests 3 and 6.
3. **Banks, terraces and shore visible in heist_world and realm_home.**
   - heist_world (`round11/compare_heist_world.png`): stepped grass banks and terraces at the rim, boulders breaking it, and the falls' pool with its foam.
   - realm_home (`round11/compare_realm_home.png`): ledges step down at the island's rim on both sides.
   - Ground test 9 checks the steps.
4. **Guard g0 within 0.03 of main.**

   | Picture | Main | Round 11 | Change |
   |---|---|---|---|
   | heist_play | 0.2445 | 0.2695 | +0.025 |
   | heist_world | 0.2436 | 0.2607 | +0.017 |
   | heist_dusk | 0.3043 | 0.3045 | +0.0002 |
   | builder | 0.1775 | 0.1787 | +0.001 |

   - Every other Q3 figure is also within 0.03. The closest is heist_dusk c2, the fox, at 0.1435 → 0.1730 (+0.0295).
5. **realm_home keeps its blind pick.**
   - Patch contrast is up, on the light side and the dark side, as in item 1.
   - The grid's grass keeps 0.9 of the palette's saturation: `KitGround.grid_grass`, granted in M112 for the skirt test. The meadow keeps the full saturation.
   - Side by side: `round11/compare_realm_home.png`.
6. **Paths between buildings: already on main.**
   - `realm_kit.gd:183` sets `kg.trails = _trails(footprints)`.
   - `kit_ground.gdshader:164` draws them.
   - This branch now darkens the contact ring after the path wear, so a building's foot reads on its path too.

## Rounds 10 to 12 (M120)

- **Round 10** (162278bf): a dark foot round every building (new test 6), stronger patches, steeper tinted risers.
  - It went over budget. realm_home's world mesh rose past main's, because the paint raised `kit_ground`'s coarse LOD error, and the meadow's risers moved the meadow's LOD.
  - The meadow's LOD change also hid the law decals in heist_play.
- **Round 11** (a46dfd43, kept):
  - the contact shade at 0.2 (was 0.22);
  - main's riser tint brought back.
  - The ground's LODs are main's again, and the decals show.
  - kit_ground's LOD error is 1.920 against a limit of 2.012.
- **Round 12** (not kept): the three well-band trials of item 2.

Mask figures, round 11 against main 31c08ae5 (`audit.py compare before round11`):
- `compare` flags only the budget lines, all lower.
- band and panels: unchanged.
- Q11: unchanged everywhere.
- Q3: as in item 4.

Budget, round 11 against main 31c08ae5. The draw calls are the same:

| Picture | Round 11: world mesh / frame | Main: world mesh / frame |
|---|---|---|
| heist_play | 58628 / 162140, 144 draw calls | 59158 / 163174 |
| heist_world | 58318 / 154686 | 58848 / 155720 |
| heist_close | 53516 / 141690 | 54046 / 142724 |
| heist_dusk | 58366 / 154734 | 58896 / 155768 |
| realm_home | 22710 / 37811 | 22716 / 37817 |
| builder | 31359 / 61826 | 31710 / 62169 |

- One line is not lower: builder's shadow triangles are 21268, against main's 21260 (+8). The world (−351) and the whole frame (−343) are both lower.

## Hazards for the lead (files I do not own)

- **kit_ground's coarse LOD reacts unevenly to the ground paint.**
  - `StageLod` builds LODs with `ImporterMesh.generate_lods`, whose simplifier counts colour error.
  - Above about 2.01 m of error, realm_home draws the finer level, which costs about 1300 triangles.
  - Anyone who changes `KitGround.paint()` must re-measure realm_home's budget.
- **The meadow's LOD can hide the law decals.**
  - In round 10, a change of the meadow's colour moved its LOD switch, and heist_play lost the teal pylon ring and the vault zone.
  - The decals (`law_fx`) and `stage_lod` are not mine.

## Score (scoring sheet, lines 3 and 8; my own reading, and the verifier scores blind)

- **Line 3, grounding: 1 of 2.**
  - What it has:
    - every building stands in a dark trodden foot with a fading contact ring (tests 5 and 6);
    - a smaller worn patch under each standing prop;
    - the shadow blobs.
  - What's missing for 2: soft thrown shadows, which are LL1's (3D1-LL1-light).
- **Line 8, ground: 1 of 2, close to 2.**
  - What it has:
    - broad patches of tone, with more contrast since round 10;
    - worn patches and trodden feet;
    - the trails between buildings and the Keeper's courtyard (from main);
    - terraces and banks past the grid, boulders breaking the rim, flowers in drifts, and foam where the falls leave their pools.
  - What's missing for 2: at play size the terraces still read softly, and the meadow is a little grayer than main's past the grid's edge.
- My honest guess at the blind comparison: "clear" on heist_play, "slight" to "clear" on realm_home.

## Earlier rounds (1 to 9) and the resync (M117)

Pictures are in `docs/art/3d-quality/audit/ground/roundN/`, at the same settings as the before set.

- Rounds 1 to 6, against old main (7e24cd6):
  - lighter grass, then a return to main's luma;
  - patches, worn patches and terraces;
  - flowers in drifts, boulders at the rim, foam below the falls.
- Round 7, on main 698f0edb:
  - grayer grass on the grid only (`grid_grass`);
  - a broad shade toward the grid's rim.
- Round 8: the meadow carries the grid's rim shade on past the edge, so the grid has no frame, and the foam is within budget.
- Round 9 (M117 resync), on main 2ca4e6d3:
  - Both lines of world_model_tests.gd are kept.
  - The budget is held by softer edge noise, wider tufts and 16-sided pools.
  - The outflow stone is moved (test 13).

## Code review (earlier, on round 9)

Minor points, still true, for the verifier to weigh:
- `near_box` costs 34 cell lookups per painted vertex, at build time only.
- `tufts_on` and the patch noise are keyed to tile position, not to the island's seed, as main's noise is.
- The foam adds 20 triangles per fall; it is paid for elsewhere.
- `look_flora.gd:82` uses integer division on purpose.

## Code review for M120 (requesting-code-review, a reviewer subagent on 36ca1c32..a46dfd43)

The verdict was "with fixes". The reviewer exported the base and the head and ran test 6 on both: it fails on the base for all 10 buildings (1.014 to 1.076) and passes at the head (0.784 to 0.875). The reviewer found no critical issue. My answers, under receiving-code-review:

- **Important: realm_home's well, item 2.** This is open, and it is the verifier's call. Item 2 above gives the figures and the three trials. Request GR1-R5 asks for a ruling, with a default.
- **Test 6's bar (0.88) sits close to the spire's 0.875.**
  - Kept. Raising the bar would loosen a test.
  - 0.88 is the darkness the foot band needs, and the base reads 1.01 or more.
  - The test is deterministic. If later paint work trips it, the foot has really lightened.
  - The reason for the bar is now in the test's comment.
- **Test 6 reads the heart palette only.** That is now said in the test's comment, as for tests 3 and 5.
  - In tidehold and verdant, the spire's foot reads 1.03 and 0.98, because of its plaza's wear. That is better than the base (tidehold 1.13 to 1.21), but not dark.
  - Left for later: changing the plaza's wear moves the paint, and with it kit_ground's LOD (above).
- **The contact shade now also darkens beds and banks near a building.**
  - Kept. A bed lies under its water surface, and darkening near a wall is the same contact shade as on the grass.
  - Moving it back before the wet override changes the paint, and kit_ground's LOD error sits at 1.920 against 2.012.
- **The contact ring has no ragged edge.** Kept, for the same LOD reason. The ring is a soft fall over 0.75 tiles at 0.2, and the trodden earth above it is ragged.
- **Test 6's band depends on SUB = 3.** That is now said in the test's comment. If SUB changes, the test fails loudly.
- **The footprint lookup is copied in three tests.** Left as is; it is one line each.
- **Two figures pass right at their limits.** heist_dusk c2 is +0.0295 against 0.03, and the LOD error is 1.920 against 2.012. Both are in the hazards above.
- **Out of my files:** the reviewer suggests a test that guards the coupling between the LOD and the decals, for the owners of `stage_lod` and `law_fx`. For the lead.

## Tried and failed

- In M120:
  - `occ` shade at 0.06 with the contact at 0.22: the band got worse (0.916).
  - The three round 12 trials (item 2).
  - Round 10's stronger riser tint, which moved the meadow's LOD (above).
- Earlier:
  - lighter grass (rounds 1 and 2), which raised the crew's Q3;
  - a darker grass (#82A068), which broke test 3;
  - a desaturated palette for the whole island;
  - deleting or relaxing the rim test (GR1-R3: kept).

## Requests

- GR1-R1 (lead): one line `GroundTests.new(check).run()` in `client/tests/world_model_tests.gd`. Its default is applied; the lead grants or refuses it at review.
- GR1-R2 (lead): `client/world/look_shore.gd` (with its `.uid`) treated as mine, split out of `island_builder.gd` for the 1000-line limit.
- GR1-R3 (lead): settled on its default (the rim test kept).
- GR1-R4 (lead): granted in M112 and applied (one line in `kit_tests.gd`).
