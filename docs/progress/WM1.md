# WM1 world models: progress

- Status: 3D1-WM1-vault, resync per M137 (D41): the vault's own FULL cap is in the export test, main with GR1's relief merged in, rounds 9 and 10 rendered; ready at 85151862, full checks PASS (15 December, 12:33Z).
- Earlier: 3D1-WM1-hero-piece merged at cec2fbe6; 3D1-WM1-buildings merged at fb8e52d6.
- Progress: 2 of 3 tasks merged; the third (3D1-WM1-vault) is ready at 85151862, full checks PASS.
- Done: D41's cap (4ff413f6); the rock foot toned as GR1's relief (WM1-R26, f60e4091); WM1-R28's rim-stone cut as a skip chance (85151862); rounds 9 and 10 (`docs/art/3d-quality/audit/3D1-WM1-vault/round9`, `round10`).
- Next: the lead's verifier and merge; WM1-R28 is granted by its default unless the lead says otherwise.
- Blocked by: none.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-WM1-hero-piece | 16 | merged at cec2fbe6 | `docs/art/3d-quality/audit/hero/round1` to `round4`; handoff below |
| 3D1-WM1-buildings | | merged at fb8e52d6 | `docs/art/3d-quality/audit/buildings/` (the vault in `vault/round34`); handoff below |
| 3D1-WM1-vault | | ready at 85151862, checks PASS (M137 resync) | `docs/art/3d-quality/audit/3D1-WM1-vault/round1` to `round10`; handoff below |

## Handoff

### M138 resync (15 December 2026): round 11

- **Candidate:** `b5629888` (full checks: see `precheck` in `status/WM1.json`). Main 773d8f13 merged in at 3842ce26. Round 11 at f87994e2; the review's fix at b5629888. Evidence and measures: `docs/art/3d-quality/audit/3D1-WM1-vault/round11/notes.md`. The before for every compare is `before_m138/`, rendered on main 8a5a2085 with GR1's relief in (item 5).
- **M138, item by item:**
  1. **Drum courses.** The drum is an explicit mesh of three regular block courses (about 0.40 each, ledge 0.505 to lid 1.70), level joints, verticals staggered by half a block. The paint's joints come from the same course table, so they sit in the cuts. The blind crop M138 names (heist_play x 540-780, y 1250-1500) is `round11/play_crop.jpg`, before on the left.
  2. **Line 7.** `bluntFins` (`mesh.mjs`) rounds knife-edged shards on the base, lid and hoard; the star keeps its points (`bluntKeepAbove`). Bevelled block edges. New `gray_close.jpg` and `gray_low.jpg` (main left, round 11 right). Fin share 0.014 shut, 0.016 open.
  3. **Rock foot.** Broken outline (no straight run over 4 recess steps), GR1's darker rock tones, the grass tucked; the pale up-facing ledge is painted weathered-dark. `seam_close.jpg` is the seam at heist_close, 2×.
  4. **Headroom, paid inside the vault.** FULL budgets rebalanced (Footing 440, Course 240, Base 740, Lid 500, Hoard 285, Drum 800). FULL 2,651 shut, 2,935 open (cap 2,950), 379,994 bytes (cap 419,430). heist_play 59,943 (cap 60,000); `_budgets` and GR1's rim test pass in the full suite. Nothing outside the vault was cut beyond WM1-R28.
  5. **Before** on main 8a5a2085 (61797e4f or later): `before_m138/`.
- **Already met, still met:** area ratio 1.583 (bar 1.5), drum lower-half luma 78.7 (bar 70, main 69.5), D39, D41. WM1-R18: realm_home 25,254, −328 against main. No test loosened.
- **The code review (requesting-code-review) found one Important defect, fixed at b5629888:** at MID (the level realm_home draws), the decimated core folded the cut drum away, so the drum caved in (reach 0 on the far side at y 1.5). New failing test first, `_vault_mid_drum_whole` (every 30° bin's reach at y 1.1 and 1.5 at least 1.0, the door's 45° left out). Fix: below FULL the core stays uncut (`Base.sdfLow`, `baseLow`) and the drum is a plain 30-triangle band (`Drum.meshLow`); the bake projects and occludes against the low shapes (`bake.mjs`, `export_world.mjs`: a part's `sdfLow` / `meshLow` are used only below FULL, and no other model has them). MID budgets: Base 118, Lid 120, Drum 30; MID 331 shut, 431 open (test cap 340 unchanged). FULL files are byte-identical. Every bin now reaches 1.23. Varying MID's Base budget alone (136, 150, 170) only moved the fold. realm_home's compare was re-rendered.
- **The review's minors:** the notes' slips are fixed. Left as they are, with the reason: `_vault_rock_broken` cuts at y 0.04, where a few course triangles mix in (it passes either way; a tighter cut is a test change, not needed for the bar); the open FULL budget holds because the drum is a fixed 744-triangle mesh (the open target sum is 3,005, the export cap test measures the real 2,935); `bluntFins` ignores its return value and its ring centroid can pull an open rim's vertex slightly (the fin and rim tests pass, and the gray views show no harm).
- **WM1-R28** (granted in M138): `ground_relief.gd` line 132 only; `owners.py diff` names nothing else outside the task's files.
- **For the verifier:** judge `play_crop.jpg` blind against main's; the left flank by the door stays softer than the right in the gray views (the door recess's drape) and does not show through the paint at play.

### Cycle 302 restart (15 December 2026): D41 applied, rounds 9 and 10

- **Ready:** `85151862`, full checks PASS (finished 12:33Z, recorded in `status/WM1.json`). Main 61797e4f (GR1's relief, 1882a3d3) merged in at b1b9b5cd and still main's head. M137 acked at d312d104.
- **Full checks on f60e4091 FAILED** (11:15Z), two client tests: `_budgets` (world 60,006 triangles, bar 60,000) and GR1's `_rim_rocks` (26 of 72 arcs rocky, bar 28). The cause was WM1-R28's first default, rim density 2.5 to 2.4. The density sets the stone count, and the count re-draws the whole rim from the same seed, so the rim test's island lost its rocky arcs. Also, `_budgets` builds its own island (`WorldTests.island()`), which reads 50 more triangles than the audit's heist_play, so one stone was not enough. Measured in the full suite: no cut 60,034 / 31 arcs; 2.45 60,006 / 26; 2.4 60,006 / 26; 2.3 under 60,000 / 23. No density cut passes both tests.
- **D41, the vault's own cap** (4ff413f6): `export_world.test.mjs` has `FULL_CAP_OF = {vault: {tris: 2950, mib: 0.40}}` beside D13's `FULL_CAP` (1,800, 0.35 MiB), and a test that the vault is the only model with its own cap. The vault reads FULL shut 2,608, open 2,908 triangles, MID 331 and 431; nothing in the vault was cut.
- **WM1-R26, the rock foot matched to the relief** (f60e4091, `vault.mjs`): the skirt's palette is toned as GR1's `_rock` (`#AC9D8F`, `#968475`, `#463E37`; the alternate boulder `#857466`; the final blend toward `#9C8A7A` at 0.25). Before, the foot read warmer and lighter than the relief's stone. The bottom tenth of the vault: luma 99.6 to 94.4 at heist_close, 106.6 to 103.6 at heist_play. Re-export: the paint jpgs and the manifest moved; the geometry did not.
- **WM1-R28, the 60,000, rewritten** (85151862; one line in GR1's `client/world/ground_relief.gd`, the request's new default in `status/WM1.json`): the density is back to main's 2.5 (line 129). Instead, each rim stone's skip chance goes from 0.22 to 0.28 (line 132). The count and the random sequence stay the same, so no stone moves; only stones whose draw falls between the two are left out. World island: 4 of 16 stones out, 112 triangles, `_budgets` 59,922. Rim test's island: none out, 31 of 72 arcs rocky, 0 falls blocked. Both tests pass in the full client suite. 0.24 and 0.26 took no stone off the world's island; 0.35 dropped the rim test to 25. `owners.py diff` names only this file outside the task's files; it is the WM1-R28 line and nothing else.
- **WM1-R18:** realm_home 25,254 against main's 25,582 with the relief, so my delta is −328 (at most about 1,150).
- **Round 9** (`round9/`, renders on f60e4091): the retone. `compare_<pic>.jpg` (round 8 left, round 9 right), `foot_close_r8_r9.jpg` and `foot_play_r8_r9.jpg` (the foot, old paint against new). Its notes describe the density cut that failed.
- **Round 10** (`round10/`, renders with the skip-chance cut): the four stills and `compare_<pic>.jpg` (round 9 left, round 10 right); nothing moved but four far rim stones and the scene's own animation. Measures (`vault_measure.json`, unchanged): ratio to the hearth 1.576 (bar 1.5), the drum's lower luma 87.2 (bar 70).
- **Budget** (`round10/audit.json`, all `ok`, draws equal main's):

  | Picture | Mesh triangles | Main with relief | Draws |
  |---|---:|---:|---:|
  | heist_play | 59,900 (cap 60,000) | 58,932 | 90 |
  | heist_close | 54,788 | 53,820 | 81 |
  | heist_dusk | 59,686 | 58,718 | 89 |
  | realm_home | 25,254 | 25,582 | 95 |

- **Score:** the vault 14 of 14 on the scoring sheet's lines 1 to 7, unchanged from rounds 7 and 8; the retone is subtle at the heist camera and removes the foot's warm seam against the relief.
- **Q3 at heist_dusk:** c1 0.1288, c2 0.1653 (round 9: 0.1252, 0.1445); still the dusk's own level (item 6 of the M131 section below), which the vault moves by under 0.02.
- **Code review:** a separate reviewer read 61797e4f..f60e4091 and 4ff413f6 and found no correctness issues. Only the vault has its own cap, and the MID, size and total checks are unchanged. The retone's colours are `_rock`'s own: realm rock `#9C8A7A` lightened 0.16, darkened 0.04 and darkened 0.55 (`ground_relief_grid.gd`). The manifest's sizes and hashes match the files. The export test ran 6 of 6. One nit, which predates this task, is left as it is: the per-model cap loop walks `SLICE`, which leaves out pylon_life and the two ward models. The round-10 change is the one line above, checked by GR1's own rim test and `_budgets` in the full suite.


### Cycle 300 restart (15 December 2026, 06:45Z): waiting on LEAD-OV23

- **Last verified commit:** a7a63d0a (full checks fail only `export_world.test.mjs`'s D13 cap, as below). Main e32f29d (lead bookkeeping, docs only) merged in at cf41587; no code changed since a7a63d0a.
- **M134 acked.** WM1-R27 is with the overseer as LEAD-OV23 and was unanswered on main at 06:45Z. As M134 says, both bars stay as they are: the export test's cap, the vault and the D40 tests are unchanged.
- **M131's items that do not depend on it are already done** at a7a63d0a, so this session changed nothing in the art:
  - Contact at close (item 4): the rock's lowest band is painted in shade, test `_vault_contact` 0.68 (bar at most 0.7); the ground patch covers the footprint. `round6/foot_zoom.jpg` (main, round 5, round 6) shows the foot darkening.
  - The drum's lower-half luma (item 5): 88.0 (bar 70; 69.8 when M131 was written).
  - Q3 at heist_dusk (item 6): explained in item 6 below. The vault moves it by under 0.02; the level is the dusk's own.
- **Also open for the same answer:** realm_home's triangles. LEAD-OV23 also asks the overseer whether WM1-R18's 25,409 is a home budget or WM1's own delta. GR1's relief, if it merges first, takes realm_home past 25,409 by itself. WM1's branch reads 25,381 on today's main.
- **Next step:** when LEAD-OV23 is answered on main:
  - If the vault's budget is raised: add the vault's own FULL bar to `export_world.test.mjs` (2,950 triangles, 0.40 MiB, the vault only), merge main, run the full checks, record them and mark ready.
  - If a relief bar gives way: cut the vault to 1,800 triangles at the split the answer names, re-render a round, then run the checks as above.

### 3D1-WM1-vault: M131 resync (D40), ready again

- **Ready:** ready_sha `a7a63d0a`. Main is merged in twice: 07757ed5 at 2e6e4a37 (kept `GroundTests` and `WorldModelVaultTests` beside each other), and 884bdb67 (docs only) at 403cfb9b. Full checks on a7a63d0a: **FAIL**, one test. Every stage before it passes, the client suite included (the MID drum test now passes). `tools/art/world/test/export_world.test.mjs`, "the manifest names the sources... within the budgets": vault FULL {shut 2,608, open 2,908} triangles, over D13's 1,800, and 407,339 bytes, over 0.35 MiB. The earlier runs stopped at the client stage, so this test first ran on a7a63d0a. At 1,800 the vault fails its D40 tests: at Footing 370, Base 920, Lid 320, Hoard 185 (open 1,786) the drum joint is 0.012 deep (bar 0.015) with 3 crevices (bar 4); at 460/1010/220/120 (open 1,808) the drum joint is 0.010, with 2 crevices and the contact ratio 0.79 (bar 0.7). So the cap and D40's relief conflict: WM1-R27 asks the lead for the vault's own bar (2,950 triangles, 0.40 MiB), under D13's "starting budget, adjusted" and D40 (4). WM1 leaves the test as it is until the lead answers. **The MID drum test, fixed at a7a63d0a:** the full checks on 403cfb9b and 7372932f failed one client test, `_vault_drum` at level 1 (MID): dome 1.22, drum 0.52, ratio 2.35 (at most 1.15, M121). The drum was full width, but at MID's budget the decimator kept only the two course-joint rings M131 modelled (world y about 0.72 and 1.30), so no vertex fell in the test's band (y 0.85 to 1.15). A brass clasp is now modelled on each strap at the middle course; it holds the girth there at MID too (level 1 ratio 1.05, level 0 1.07). The test is unchanged. Round 8 holds its pictures and measures. `owners.py diff`: every changed path is inside the task's files. Code review (a separate reviewer, 61fad4b5..403cfb9b): ready with fixes, no Critical. Fixed at 7372932f: the rock foot's "rise" alone was vacuous (the old flat pad scores 0.050), so `_vault_rock_foot` now also measures the batter on the mesh's cut, the faces at least 0.02 further in at y 0.09 than at the ground (new 0.039, old -0.003: the old foot fails); stale comments on the pad and the plinth's courses (vault.mjs, buildings.mjs, whose header now names the vault's FULL budget); `vault_measure.py` stops with a message on a missing file, no vault pixels or none below the rim, instead of an IndexError or NaN. The comment edits leave vault.glb, its paint and mask byte-identical (only the manifest's source hash moves). Left as they are, said here: `buttresses()` mixes `onCourse` in world units with `inCourse / SCL` (harmless at today's shapes; changing it would move the mesh after the rounds were judged); the relief test's front and side runs sit at their bar of 3, and the contact ratio 0.02 under its bar, so a re-decimation could tip them (a fail would be real news, not noise to loosen); the contact patch, at radius 1.0 for the rock foot, darkens about 0.06 of the next tile's edge.
- **Rounds** (each with its stills, compares against `before_m131` and notes): `round4` (`c95459b2`), `round5` (`46a969db`), `round6` (`2a4a1ed2`, with the untextured mesh views), `round7` (`77bead02`), `round8` (`a7a63d0a`, the clasp; its pictures read as round 7's). `before_m131` is main's vault (3db83f74) on main 07757ed5, at the same settings.
- **M131's items.**
  1. **D40, relief as geometry** (`tools/art/world/vault.mjs`). The plinth course's block joints are V-cuts 0.022 deep, the drum's course and block joints 0.016, the rock's 0.01. Ten proud voussoirs frame the door. The drum's faces are flat, with chipped arrises between them. The paint draws each joint from the game mesh's own point, so a painted line sits in its groove (paint as well, not paint alone). Test `_vault_relief`. The untextured mesh is in `round6/gray_close.jpg`, `gray_play.jpg` and `gray_low.jpg`, main on the left.
  2. **D40, the footing.** A rock skirt of boulders with crevices, battered inward 0.3 per metre, grows into a chunky stepped plinth: one course of big bevelled blocks, corner blocks wrapping each corner. All of it is inside the vault's footprint. Test `_vault_rock_foot` (reach 0.929, rise 0.069, 5 crevices).
     - **The apron edge, for 3D1-GR1-relief** (WM1-R24, vault metres from the tile centre). At ground the rock foot is a rounded square, half-width 0.88 to 0.93 (nominal 0.925), corner radius 0.09, battered inward up to y 0.10. The plinth course runs from y 0.06 to 0.20, half-width 0.86, bevel 0.016. GR1's ground and outcrops meet the rock at y 0 to 0.02 and may overlap it by up to 0.03 inward. The ground's dark contact patch has radius 1.0 (`VAULT_RADIUS`, `client/world/world_model.gd`).
  3. **Line 7.** The chunky stepped plinth with modelled blocks (item 2), and relief on the drum's facets (item 1).
  4. **Line 3 at close.** The rock's lowest band is painted in shade (the warm bounce spares it): it is 0.68 of the course's light (test `_vault_contact`, at most 0.7; 1.30 before). The ground's contact patch now covers the footprint (radius 1.0, dark to 0.96 and past the corner at 0.97). `round6/foot_zoom.jpg` shows main, round 5 and round 6 at close. The thrown shadow is the patch's; D4 (no shadow map) stands.
  5. **Kept.**

     | Measure | Bar | Main (`before_m131`) | Branch (`round8`) |
     |---|---|---:|---:|
     | Vault's area over the hearth's | at least 1.5 | 1.587 | 1.576 |
     | Drum's lower-half luma (M121) | at least 70 | 88.1 | 88.0 |
     | realm_home triangles (R18) | at most 25,409 | 25,384 | 25,381 |

     The house (`hearth.mjs`) and the lamp posts (`pylon_life.mjs`, `ward_lantern_glare.mjs`) are unchanged since 61fad4b5.
  6. **Q3 at heist_dusk (not blocking).** Round 7 reads c1 0.124 and c2 0.1591, round 8 (only the clasp changed) 0.1484 and 0.1657, so the measure moves by about 0.025 between near-identical renders; main's vault at the same settings reads 0.1332 and 0.1673, and round 6 read 0.1399 and 0.1652. The vault's paint moves the dusk Q3 by under 0.02 either way, within the audit's tolerance (0.03). The 0.124 to 0.164 range is the measure's own level at dusk, which main shares: the crew stand in the dusk's low, cool light against dark ground. What would raise it is the crew's own rim or the dusk's key light (LL1's and AC1's files), not the vault.
- **(C)** WM1-R21 and WM1-R22 stand as the verifier read them: `ward_static_coil` stays unremade; the other pylons and the broken or dead pieces stay PieceKit's.
- **Budget** (rule 6; `round8/audit.json`, all four pictures `ok`):

  | Picture | Mesh triangles (main) | Outline | Draws (main) | Frame draws |
  |---|---:|---:|---:|---:|
  | heist_play | 58,572 (57,432) | 25,229 | 90 (90) | 143 |
  | heist_close | 53,460 (52,320) | 21,845 | 81 (81) | 90 |
  | heist_dusk | 58,358 (57,218) | 25,229 | 89 (89) | 98 |
  | realm_home | 23,627 (23,630) | 1,754 | 95 (95) | 166 |

  - The heist draws the vault at FULL: 2,608 triangles shut, 2,908 open (main 1,468); MID 331 (main 334). That is over D13's "about 1,800" per building, under D40 (4): the relief is in the vault's one mesh, so draw calls do not rise, and the heist stays under 60,000 (WM1-R25).
- **My scores** (lines 1 to 7; the verifier scores blind): the vault 14 of 14, as round 7's notes give them.
  - What I see still short of the bar:
    - The drum's block joints inside each facet are shallow in the mesh at FULL's budget. They read in the paint and as a soft line in the mesh, not a deep cut. The course's joints and the door's frame stones are deep. A deeper cut there needs more triangles on the drum.
    - At close, the drum's facets are a little mottled by the bake's chip and wear shading. Round 7's wider joints bring them back to main's crispness, or near it (`round7/drum_close_main_r6_r7.jpg`).
- **Requests to the lead, each with a default** (also in `status/WM1.json`):
  - **WM1-R24 (for GR1):** the apron edge above. **Default:** GR1 builds to it. If GR1 needs another height, WM1 moves the rock's bottom ring, not the course.
  - **WM1-R25:** the vault's FULL triangles under D40 (4), as stated. **Default:** accepted as stated.
  - **WM1-R26:** the rock skirt is the vault's own stone, darkened at its foot, and GR1's outcrops may differ. **Default:** whichever task merges second matches its rock to the other's. WM1 does it if it merges second.
  - **WM1-R27:** the vault's own FULL bar in the export test, above. **Default:** none; WM1 does not change a test's bar without the lead's word. If the lead declines, WM1 cuts the vault to 1,800 and asks the verifier which relief bar gives way.
  - Still open from the first ready: WM1-R20 (for LL1), WM1-R21, WM1-R22 and WM1-R23 (below).

### 3D1-WM1-vault (D38, D39): first ready at 61fad4b5 (sent back, M131)


- **Ready:** ready_sha `61fad4b59e33651071d30878c42f77cd90e01386`. Main (the integration branch) is merged in at 3b35bf94 (main f099c0fa), with no conflicts. Full checks: all passed on 61fad4b5 (sim 370/370, server 677/677, client 641/641, gdlint clean); `owners.py diff`: every changed path is inside the task's files. The first run, on 3b35bf94, failed on gdlint (`world_model_tests.gd` over 1,000 lines and one line over 120 characters).
- **Review fixes** (requesting-code-review, on 3b35bf94): the kit lamp's post is widened (0.052 to 0.068 of a unit) and its test finds the post by its colour, since the old height band counted nothing; the D39 tests (`_vault_footing`, `_vault_lamp_clear`, `_kit_lamp`, `_lamp_posts`) moved to `client/tests/world_model_vault_tests.gd` for gdlint's 1,000 lines; notes on the dome measure, the ward's MID (419) and the pylon's base are in `round3/notes.md` and `buildings/pylon_life/round4/notes.md`.
- **Rounds:** `docs/art/3d-quality/audit/3D1-WM1-vault/round1` to `round3`. Each has its pictures, its compare pictures against main and its notes, scored on sheet lines 1 to 7.
- **What changed.**
  - **The vault** (`tools/art/world/vault.mjs`, `client/art/world/vault*`):
    - It stands on a lit stone footing (line 3). D20's corner holds: every vertex below 0.25 m is within 0.96.
    - The drum is wider at its foot and top. The dome is narrowed (`KX_LID` 1.88) so it sits on the drum.
    - Brass straps with rivets cross the drum, a third size of detail (line 5).
    - It drops the kit's corner lamp, which the footing buried (test `_vault_lamp_clear`).
  - **The lamp posts** (D39, asks A9 and A11, "the lamp posts are weird"):
    - `pylon_life` (law pylon) and `ward_lantern_glare` (ward lantern) are sculpted, painted pieces. Each has a chunky octagonal stone base, a clear lamp head and one accent. The pylon has a gold cap, a crystal crest and green life runes. The ward has a hanging lantern on an arm and its glow.
    - Test `_lamp_posts`. Close-ups are in `docs/art/3d-quality/audit/buildings/pylon_life/round4/` and `.../ward_lantern_glare/round4/`.
    - The kit's lamp (`building_kit.gd` `_lamp`) is a lamp post too, with a base and a head (tests `_kit_lamp` and `_well_lamp_on_pad`).
  - **The house** (D39, lines 4 and 5 at play size), in `tools/art/world/hearth.mjs` `boldStone`:
    - Bold per-block tones and dark, deep joints on the walls and the plinth.
    - Deeper carving between the blocks, and a darker shadow under each thatch tier.
    - `round3/compare_house_play.jpg` and `compare_house_close.jpg` show round 2 against round 3. The close-up is in `buildings/hearth/round4/`.
- **The card's measures, at the play camera** (`round3/vault_measure.json`):

  | Measure | Bar | Branch |
  |---|---|---:|
  | Vault's area over the hearth's (D20, D29) | at least 1.5 | 1.589 |
  | Dome over drum, model at mid height (M121's test `_vault_drum`) | at most about 1.15 | 1.01 |
  | Dome over drum's low stone, model (test `_vault_footing`) | at most 1.15 | 1.05 |
  | Dome over drum's top rows, on screen | | 1.018 |
  | Dome over the median of the drum's waist, on screen | | 1.206 |
  | Drum's lower-half luma | at least 70 | 75.1 |

  - **Which reading is the bar:** M121's bar is the model measure at mid height, the test `_vault_drum` (the buildings rounds 32 to 34 read 1.10 to 1.14 there). The screen readings are a second look. Against the drum's top rows the dome is 1.018. Against the median of its waist it is 1.206: the drum narrows under its skirt of sconces, and the camera's 50 degree pitch shows the dome's near rim low. The comment in `vault.mjs` ("seen at play") means the model measure. It is left unchanged so the manifest's `source_sha1` still matches the export. See WM1-R23.
- **Budget** (rule 6; `round3/audit.json`, all four pictures `ok`):

  | Picture | Triangles (mesh + outline) | Draws |
  |---|---:|---:|
  | heist_play | 83,887 (58,658 + 25,229) | 90 |
  | heist_close | 75,391 | |
  | heist_dusk | 83,673 | |
  | realm_home | 25,398 | |

  - The heist's mesh stays under 60,000, and its draws are equal to the buildings task's 90.
  - realm_home is 25,398 against R18's 25,409.
  - Per model:

    | Model | FULL | MID | Budget (FULL / MID) |
    |---|---:|---:|---|
    | Vault (shut) | 1,468 | 334 | about 1,800 / 700 |
    | House | 1,774 | 688 | about 1,800 / 700 |
    | Lamp post: pylon | 1,756 | 384 | a prop, about 400 at play (the heist draws MID) |
    | Lamp post: ward | 1,780 | 419 (416 before this task) | a prop, about 400 at play (the heist draws MID) |

    These are as exported (`client/art/world/manifest.json`). The ward's MID is 19 over "about 400". The heist's mesh budget above holds.

- **My scores** (lines 1 to 7; the verifier scores blind): the vault 14 of 14, the house 14 of 14.
  - The card's "20 of 20" is the verifier's sheet, of which I can only score lines 1 to 7.
  - What I see still short of the bar:
    - The thatch's own texture is soft at play size.
    - On screen, the dome reads about 1.2 times the median of the drum's waist (above).
- **Requests to the lead, each with a default:**
  - **WM1-R20 (for LL1):** a shader-side rim on the roofs, and a little more separation between the thatch tiers. Both are in LL1's files, which I may not edit. **Default:** a follow-up for LL1's polish task; nothing in this task.
  - **WM1-R21:** the static-coil ward (`ward_static_coil`) is not remade. It carries no light, so it is not one of D39's lamp posts. **Default:** it stays as it is; a polish task takes it if the verifier wants it.
  - **WM1-R22:** the law pylons of the other schools, and every broken or dead pylon or ward, are drawn by PieceKit (`client/world/piece_kit.gd`, not my file). Only the slice's kinds (`pylon_life`, `ward_lantern_glare`) are sculpted, and those are the lamp posts the slice shows. **Default:** the other schools follow in a later task, once their sculpts exist.
  - **WM1-R23 (for the verifier):** which dome measure is the bar. M121's model measure at mid height (`_vault_drum`) reads 1.01, and the screen reading against the drum's top reads 1.018. On screen, against the median of the drum's waist, it reads 1.206. **Default:** the model measure is the bar, as M121 set it. If the verifier wants the screen reading against the waist at 1.15 or less, a round 4 slims the dome by about 5% and keeps the 1.5 area ratio.

### 3D1-WM1-buildings (task 5): send-back of 82b94e16 (M121), ready again

- **Ready (2026-12-08 18:50Z):** ready_sha `3cb43249ab96ea84a10709b981d15374bc8f96b5`. Main (the integration branch) is merged in at b949d94a.
- **D38 and OV-R21 (main bbde5a9f9): the three merge conditions, measured on 3cb43249's code.**
  - **The vault's 20 of 20** moves to the slice's exit (D38). Round 34 stands as item 1 reports it.
  - **Budget no worse than main.** "Main" is the integration branch as measured for M115. The ground batch adds one draw to each picture; the calls are still one fewer than main on every heist picture and equal at realm_home.

    | Picture | Mesh triangles (branch / main) | Draw calls (branch / main) | Frame calls (branch / main) |
    |---|---:|---:|---:|
    | heist_play | 58,718 / 59,158 | 90 / 91 | 143 / 144 |
    | heist_world | 58,408 / 58,848 | 89 / 90 | 98 / 99 |
    | heist_close | 53,606 / 54,046 | 81 / 82 | |
    | heist_dusk | 58,504 / 58,896 | 89 / 90 | 98 / 99 |
    | realm_home | 23,885 / 22,716 | 95 / 95 | 166 / 166 |

    - realm_home's mesh triangles are above main's by 1,169. With the outline passes they are 25,639 against 25,409 (+230). This is as M115 reported it, and M121 did not send it back. Filed as **WM1-R18**, with a default.
  - **The mask pass:** item 3.
  - **The house no murkier than main's at dusk and home.** The house's mean luma was taken over its own mask pixels in `shot.png`, on the same pixels of main's after-picture (`audit/props/after/`).

    | Picture | Branch | Main |
    |---|---:|---:|
    | realm_home | 99.3 | 99.3 |
    | heist_dusk | 57.6 | 62.4 |
    | heist_play | 73.3 | 78.2 |

    - **At home it equals main.**
    - **At dusk it reads 4.8 darker.**
      - The roof and the upper walls match main's. The gap is in the lower walls, about 46 to 53 against 64 to 70.
      - The branch's house has more contrast (std 37.8 against 29.1), so it is darker but not flatter.
      - The cause: main's house is the kit house, which stands on a pale pink plinth with pale walls. The branch's sculpted stone hearth turns its shaded side, in dusk light, to the camera.
    - **Three levers were tried and measured at heist_dusk. None closed the gap, so none was kept.**

      | Lever | House mean | Lower walls |
      |---|---:|---:|
      | As committed | 57.6 | about 46 to 53 |
      | Paler plinth and stone shade, re-baked | 58.8 | about 51 |
      | That, plus less form shade on the hearth (0.55) | 57.8 | about 49 to 53 |
      | A plinth as pale as main's pink, and paler stone shade | 57.4 | about 50 to 53 |

      - The lower walls' luma follows the dusk light, not the paint.
      - The ground batch's contact shade takes about 2 off the house's mean at heist_play (75.6 with it hidden). It is what makes Q12's feet better than main's, so it stays.
    - **The verifier's blind look decides whether that reads as murkier.** Filed as **WM1-R19**, with a default.
- **Item 1: the vault at 20 of 20, at play and close.** Rounds 32 to 34 (`audit/buildings/vault/round32` to `round34`) were each rendered at play and close, looked at and scored.
  - **Round 32: the form.** The drum is wider and stands on a stone skirt, with two sconces by the door. The dome now spans 1.10 to 1.14 times the drum, against the target of 1.15 or less.
  - **Round 33: the drum's stone.** It is lighter and warmer. The sconces throw warm pools on it, and less shade is painted at the drum's foot.
  - **Round 34: the skirt's face.** Its shade floor is raised and its fall-off softened.

  | Measure (shot.png, the vault's mask) | Round 34 | Target |
  |---|---|---|
  | Lower half of the drum, mean luma, play | 70.5 | ≥ 70 |
  | Lower half of the drum, mean luma, close | 74.2 | ≥ 70 |
  | Vault area ÷ hearth area, play | 1.574 | ≥ 1.5 |
  | Dome ÷ drum, mid height | 1.10 to 1.14 | ≤ 1.15 |

  - **Scores:** 20 of 20 at play and 20 of 20 at close (round 34's `notes.md`, with comparison pictures against round 33).
- **Item 2: Q12, each building's foot no lighter than on main.**
  - The models' ground pieces are drawn in one more draw, `GroundBatch` (a613dac66). The mask pass takes them as ground (db5aabf5). Their contact patch follows the square footprint (`CONTACT_BOX`, `CONTACT_ROUND` and `CONTACT_FADE`; f481fd4c).

  | Picture | Foot ratio, branch | Foot ratio, main |
  |---|---:|---:|
  | heist_play | 0.882 | 0.911 |
  | heist_world | 0.885 | 0.906 |
  | heist_close | 0.933 | 0.989 |
  | heist_dusk | 0.900 | 0.942 |

  - **Every heist picture is now darker at the foot than main.**
  - **The ground batch draws (the review's question).** heist_play was rendered twice, once as built and once with `GroundBatch` hidden. The foot ratio reads 0.882 shown and 1.03 hidden, and about 90,000 pixels of `shot.png` change by more than 6. Multiplied blending works on the heist's ground; on the home stage, what darkens a model's foot is LL1's patches (WM1-R17).
  - **realm_home is filed as WM1-R17,** because no WM1 file can reach it.
    - It has 0 of 4 buildings under 0.85, against main's 1. The star well reads 0.864; the other three read 1.024, 1.002 and 1.114.
    - In that render, the shade at a model's foot comes from LL1's `look_shadow_patches` (`_model`, a disc of `MODEL_UNDER` times the box), which WM1 may not edit.
    - Raising the well's ground radius from 1.0 to 1.2 left every figure unchanged.
    - Moving the well's lamp onto its pad (33a4ebf0, test `_well_lamp_on_pad`) is kept as a fix in its own right: the lamp stood on the grass past the pad.
    - The send-back did not offer a request for this item, so **the lead decides WM1-R17 before merging.** My default: accept the branch's figures, with a follow-up to LL1 (`MODEL_UNDER` for the well).
- **Item 3: the mask pass.** It no longer touches a freed instance: `_unhide` and `_marks_alone` check `is_instance_valid` (a613dac66). Its style-only reflows were reverted to main's layout (33a4ebf0).
- **Item 4: Q5 is filed as WM1-R16.**
  - The branch reads 0.0658 at heist_play (main 0.051), 0.0564 at heist_world, 0.0783 at heist_close, 0.0564 at heist_dusk and 0.0325 at realm_home.
  - The decoration pixels on walkable tiles are mostly the island's grass tufts and bushes, the stairs, and the sculpted house's lamp and its warm pool.
  - Main's audit could not be rendered in this container for a class-by-class comparison: its temporary mask_screen scripts fail to parse.
  - The default: Q5's baseline moves to the branch's figures.
- **Not blocking, left open:**
  - the house roof's contrast;
  - mask_pass still calls the private `WorldModel._drawn` (line 404);
  - the review's minor items 4 to 6: the lamp's light pool overhangs the pad's diagonal by about 0.09, standing 0.03 above the grass there; `_batch_grounds` does not test a sun change or a moved model's quad; `_vault_drum` reads the band's widest point, not the drum's middle.
- **The full checks failed on a220946b** on gdlint's 1000-line limit (`world_model_tests.gd` at 1122). The batch and mask-pass tests moved to `world_model_batch_tests.gd`, which `WorldModelTests.run()` runs in the same place, so `run.gd` is unchanged (3cb43249). The review's minor items 3 and 7 are fixed in the same commit.
- **The world suite** failed on `GroundBatch` in its material check. Its shader is now listed beside `world_model_ground.gdshader` (a220946b, under WM1-R7).
- **Code review (requesting-code-review):** no critical issues. The two important ones: WM1-R17 is the lead's to decide (above), and "the ground batch probably draws nothing" is answered by the hidden-and-shown render (item 2). Minor items 3 and 7 are fixed; 4 to 6 are left open (above).
- **Checks:**
  - The suites: world_model 52 of 52 (on 3cb43249, after the split), world 5 of 5 and look_light_shadows 33 of 33 (on a220946b).
  - Full checks: PASS on 3cb43249 (finished 18:43:50Z, recorded in the status file).
  - The owners diff: passes on 3cb43249 against the integration branch ("every changed path is inside its files").

### 3D1-WM1-buildings (task 5): send-back of c37dbc48 (M119), ready again

- **Ready (2026-12-08 15:02Z):** ready_sha `0daf68695605b1a4614c3d996dfa8d8d4fa6b2b3`. The integration branch (52f17197) is merged in (c0599bc0); it carries KT1-props, so this is the combined build M115 asks for.
- **Item 1, the vault's score.** Rounds 17 to 31 (`audit/buildings/vault/round17` to `round30`), each rendered at play and close, looked at and scored. The rejected rounds are kept as `_rejected` folders, with notes saying why.
  - 17: a wider foot and a flatter dome (the "top-heavy mushroom").
  - 18 and 19: a brighter drum stone; a bronze rim band, drum blocks and buttresses (the gold ribs are no longer the only strong material).
  - 20 (rejected), 21: a gold frame round the gem was dropped; a tipped star gem kept.
  - 22 to 25: the drum's baked shade lifted, and a sky rim on the faces turned from the sun, so the shade side is no longer only the last fifth of the dome.
  - 26: glazed roof tiles.
  - 28: a flagstone apron round the foot, for grounding and the outline against the grass.
  - 29: the plinth back to full size and a broader drum foot (`KX_DRUM` 1.55), for D29's area.
  - 30 and 31: a paler drum and an eave crease; both dropped, the model stays at round 29.
  - **Scores.** A fresh blind scorer on round 29 gave 14 of 20 at play and 16 of 20 at close (verifier on c37dbc48: 13 and 14). My own reading is about 17 of 20 at both. **20 of 20 is not reached** (known gaps below).
- **Item 2, triangles and draw calls no worse than main** (16af2dbe).
  - The sculpted models, the vault and the heist's pieces draw in one batch per view (`ModelBatch`, Texture2DArray layers, rebatched after a show, hide or move).
  - The heist's buildings stand at MID, as its pieces do; the pieces' MID meshes are cut to about 415 triangles. The rings' show-through is dropped on the home screens.
  - WM1-R12 (the exception) is withdrawn; it is not needed.
  - Tests first: `_heist_buildings`, the mipmap layers, and the batch shader in `_materials`.
- **Item 3, the mask pass** (fe142bc3, under the lead's grant of `tools/render/mask_pass.gd`).
  - The pass reads `world_model.gdshader` as the kit's own material, a model's ground patch as ground, the vault's and the pieces' sculpted children as VAULT and PIECE, and the home town's sculpted buildings as BUILDING.
  - Test 518 failed before the fix. Q5 (`path_links_every_building`) reads true in the audit's heist_play and heist_world.
- **Item 4, D29's area.** Re-measured after item 3, at play: the vault covers 31,184 px, against the hearth's 20,571 px, a ratio of **1.516** (c37dbc48: 1.47).
- **Heads by the vault** (Q4): at play c0 1.0, c1 0.928, g0 1.0, g1 1.0; at close c0 1.0, c2 0.994, g1 0.965. The Scout (c0) is fully seen, against 0.94 on c37dbc48.
- **M115: the combined figures** (this branch with KT1-props, against the integration branch 52f17197, which also carries KT1-props; "main" below is that branch):

  | Picture | Mesh triangles (branch / main) | Draw calls (branch / main) | Frame (branch / main) |
  |---|---:|---:|---|
  | heist_play | 58,715 / 59,158 | 89 / 91 | 155,634 triangles, 142 calls / 163,174, 144 |
  | heist_close | 53,603 / 54,046 | 80 / 82 | |
  | heist_world | 58,405 / 58,848 | 88 / 90 | 148,180 triangles, 97 calls / 155,720, 99 |
  | heist_dusk | 58,501 / 58,896 | 88 / 90 | 148,276 triangles, 97 calls / 155,768, 99 |
  | builder | 33,850 / 31,710 | 89 / 90 | 64,228 triangles, 166 calls / 62,169, 167 |
  | realm_home | 23,876 / 22,716 | 94 / 95 | 39,654 triangles, 165 calls / 37,817, 166 |

  - heist_play is 1,285 under the shared 60,000; its outline passes are 25,275 triangles (main 27,414).
  - Measured at the final code (audit of 0daf6869's tree; 9f4f7e82's review fixes change none of these figures).
  - realm_home's and builder's draw calls are one fewer than main's. Its triangles are above main's: mesh +1,160; with the outline passes 25,630 against 25,409 (+221); the frame +1,837. builder's mesh is +2,140 (with the outline passes 39,748 against 38,129). M119 item 2 named only the heist's 60,000 for triangles; the home screens have no such cap, and I state the figures for the lead to judge.
- **Code review (requesting-code-review).** A reviewer read the send-back's diff against M119 and the plan. Fixed in 9f4f7e82, each with a test that failed first:
  - The batch held only the first 32 models it found, shown or not, so a hidden model could take a place and a 33rd shown model drew nothing. Now every model is watched, the first 32 shown ones are held and the rest draw on their own (`_batch_cap`).
  - `FxGround.pieces` asked for a rebatch every frame; now only when the pieces' key, the vault's place or its open state changes (`_sync_rebatch`).
  - A home screen rebuilt at FULL after LOW lost the rings' show-through for good; the pass is now kept on the material and put back (`_rings_show_through`).
  - The mask pass classified the batch's own node; it now skips it.
  - Minors left open, stated for the lead: the batch key ignores a model's tint, motion and glow (glow and motion are set once from the model's spec when it is made); a moving model's pivot is not turned with the model when it is batched; the batch's layers keep their own mipmaps rather than the source textures'; `world_tests`' `_materials` counts shaders, not materials.
- **Checks.**
  - Client tests: 629 tests on 9f4f7e82: 604 ok; the 25 not ok are the tests against the server, which this container does not run. The new tests (520, 521, 524, 525 and the mask pass's 518) are ok.
  - Full checks of `0daf6869`: PASS, "All checks passed." (finished 15:02:12Z, exit 0); recorded in status/WM1.json. It adds only the gdlint order fix (two constants moved into their blocks) to 9f4f7e82.
  - Owners diff against the integration branch: `python3 tools/coord/owners.py diff 3D1-WM1-buildings origin/claude/videogame-project-analysis-ewkkk2 0daf68695605b1a4614c3d996dfa8d8d4fa6b2b3`: "every changed path is inside its files" (the integration branch at 58e068f6, which adds only the lead's status to 52f17197).
- **Known gaps.**
  - **The vault's 20 of 20 is not reached** (blind 14 at play, 16 at close). The weakest line is the drum's right third: under the game's own light, paint changes there barely show (rounds 27, 30, 31). A next try would change the drum's form, with deeper block joints on the right or a buttress throwing its shadow there.
  - Chunky form and density stay at 1 each: chunkier bevels on the plinth and drum, more small details round the foot.
  - Life stays at 1: no motion beyond the torch flame and the star's glow.
  - The Q3 drift of heist_close c2 (the light specks, round 16) and the houses' darker roofs at dusk stand as in the first ready below.

### 3D1-WM1-buildings (task 5): first ready at 7abbe141 (sent back on c37dbc48)

- **Ready (2026-12-08T09:45Z):** ready_sha `7abbe141`, main `f5741a17` merged in (6c8840a5). By D34 (OV-R17) the task merges on main's light, on its own blind comparison against main and its card; LL1-light's hold (D25) is lifted.
- **What it adds:**
  - Nine sculpted, painted, baked models: hearth, storehouse, garden, star well, guardian post, life pylon, static coil ward, lantern glare ward, and the vault (round 14, under D29).
  - Two levels for each: FULL, about 1,770 triangles; MID, about 680.
  - Where they are drawn:
    - in the heist (`world_view.gd`, WM1-R5);
    - as live wards and standing pylons (`fx_ground.gd` `pieces()`, WM1-R6);
    - at home (`stage_town.gd`, WM1-R8, with WM1-R9's `_footprint` lines).
  - Each model stands on its own `Ground` contact patch, which LL1's shadow code reads.
  - Every kind's rounds are under `docs/art/3d-quality/audit/buildings/`.
- **Blind comparison on main f5741a17.**
  - `audit/buildings/final/before` is main and `final/after` is the branch, both rendered with `tools/render/audit.py` on today's main.
  - A fresh scorer saw A and B in shuffled order, with no labels and no notes.

  | Picture | Better | Gain | What it found worse in the branch |
  |---|---|---|---|
  | heist_play | branch | clear | the vault covers part of the selected crew member's body and ring (D29's size; the ring shows through, WM1-R14); the flag pole reads as a thin stick |
  | heist_world | branch | clear | the same occlusion; the houses are darker |
  | heist_close | branch | clear | the vault is soft at this zoom |
  | heist_dusk | branch | slight to clear | the houses are darker and lose their pink roof accent |
  | realm_home | branch | slight | the houses are darker and lose their pink accent at this small size |
  | builder | branch | clear | the vault hides the Thorn Hedge, comes near the purple guard's marker and spills past its tiles |
  | universe_map | same | none (identical) | none |
  | character | same | none (identical) | none |

  - **The scoring sheet on heist_play** (blind): main 9 of 20, branch 10 of 20.
  - Line 5, three sizes of detail, goes from 0 to 1.
  - No picture is rated worse.
- **The kit's dress around the sculpted buildings (round 16, 04663d8b).**
  - The defect: a sculpted building lost the kit's lamp post, the hearth's chimney smoke and, from level 3, the roof flag. Main has all three.
  - The fix: `BuildingKit._dress_model` sets them on the model's own surface (`WorldModel.height_at`).
  - The test: `_dress_kept` failed before the fix and passes after.
  - **Q3:** one line moves past the tolerance, heist_close c2, the Carrier, at 0.164 against main's 0.091.
    - The Carrier is unchanged: 9 pixels differ in its solo render, and its height and Q11 are the same.
    - The drifting light specks (`look_spark.gdshader`, moved by `TIME`) land elsewhere in each build: `vault/round16/c2_specks.jpg` shows this.
    - The cause is not proven. `vault/round16/notes.md` has the measures.
- **The rings' show-through (WM1-R14, 6d874a99).**
  - At D29's size the vault hid half of the selected crew member's ring.
  - A second pass draws the ring where a sculpted body hides it, and only there. The bodies write the stencil (`world_model.gdshader`) and the pass reads it (`WorldModel.show_through`), so a figure's own body still hides its ring.
  - c0's ring goes from 0.55 to 0.97 seen. `vault/round15/notes.md` has the measures.
- **Code review (requesting-code-review) and its fixes (0466cbb6).**
  - **The sky hour did not relight the sculpted models.** `WorldView.set_sky_hour` now calls `WorldModel.relight(self, look.hour)`, which relights the kit and every model under the view (WM1-R13).
  - **The ground patches took their sun from the palette.** They now read the shadow patches: `WorldModel.sun_of(view)` reads `LookShadowPatches.sun`, and `by_hour` uses it, falling back to `RealmPalette.sun_from`.
  - **The home town relit its models from the build only.** `stage_town.gd` now removes the old models with `remove_child` before `queue_free`, so a rebuild in the same frame does not count them, and lights each model with the view's hour and sun.
  - **`WorldModel.is_model` uses `has_meta`,** not `get_meta(..., null)`, which errors on Godot 4.7 when the meta is missing.
  - **Tests:** `_sky_hour` (heist) and `_home_sky_hour` (home) fail before the fix and pass after.
- **Card checks.**
  - **The route's four conditions** are unchanged from round 14:
    1. gray split 45 to 84 for every model, vault 60;
    2. detail reads at play size;
    3. the base stands off the ground in gray;
    4. one neutral bake.
  - **D29:** at FULL the vault covers 1.50x the hearth, 2.00x the garden and 1.29x the storehouse, as wide as the heist test's 3.0 m allows.
  - **Heads (Q4) by the vault,** round 14: c0 0.945, c2 0.974, g0 1.00, g1 0.964. c1, at 0.08, is hidden by something else, as on main.
  - **Figures in the final set:** their heights (`audit.json`, `heights`) and Q11 are identical before and after.
  - **Triangles:** the heist's mesh is 58,270 against main's 56,820 (+1,450). That is within section 21.3's 60,000, which is shared with KT1-props. KT1-props is not on main, so it measures the budget when it merges second.
  - **Bytes on disk** (paint plus mask) are 3.28 MB in all, against about 25 MB. The largest single look is the vault's FULL, at 0.317 MB.
- **Budgets** (after against main f5741a17, from `final/*/audit.json`):

  | Picture | Mesh triangles | Draw calls (view) | Frame draws (limit 150) |
  |---|---:|---:|---:|
  | heist_play | 58,580 / 57,130 | 95 / 90 | 148 / 143 |
  | heist_world | 58,270 / 56,820 | 94 / 89 | 103 / 98 |
  | heist_close | 52,096 / 52,018 | 82 / 81 | 91 / 90 |
  | heist_dusk | 58,366 / 56,868 | 94 / 89 | 103 / 98 |
  | realm_home | 25,669 / 23,902 | 104 / 93 | 175 / 164 |
  | builder | 31,194 / 28,089 | 101 / 88 | 178 / 165 |

  - **Why the draws go up:** each sculpted model is two draws (its body and its `Ground` patch), and the rings' show-through (WM1-R14) is one more.
  - WM1-R12 asks for the stated exception (plan section 8, rule 6).
  - realm_home and builder are over 150 frame draws on main too (164 and 165). That comes from their own screens' UI, not from this task.
- **Checks.**
  - Client tests: 616 of 616 passed.
  - Full checks of `7abbe141`: PASS, "All checks passed." (09:39:17Z).
  - The owners diff against f5741a17 passes ("every changed path is inside its files") with WM1-R5, R6, R8, R9, R13 and R14. R7 is unused: `world_tests.gd` and `run.gd` are untouched.
- **Known gaps.**
  - **Occlusion (D29's size).** The vault hides about half the body of the selected Scout in every heist picture. The head stays visible, and the ring now shows through (WM1-R14). In builder the vault hides the Thorn Hedge behind it and spills over its tiles. D29 sets the size; WM1-R14 notes it for the overseer.
  - **The vault at the close zoom** is soft and its drum is hidden; facets show at the dome's edge.
  - **The houses** are darker than main's at dusk and at home's small size, and lose their pink roof accent. At dusk the window glow is weaker than main's.
  - **The roof flag's pole** reads as a thin stick at play size.
  - **Black slivers** show at the vault's rim near the star and down its right edge.
  - **Scores not reached:** D20's 20 of 20 on the vault and D21's 16 of 20 on heist_play.
- **Leftover:** an early run with an unset scratch path wrote a stray `/t.log` at the root of the container's filesystem, outside the repository.

### 3D1-WM1-hero-piece (task H)

**What is built.**

- **The vault is sculpted in code** (`tools/art/world/vault.mjs`) as
  signed distance fields, meshed and decimated to budget
  (`sdf.mjs`, `mesh.mjs`). It has three sizes of detail:
  - the large forms: dome, drum and plinth;
  - the middle: gold ribs, drum blocks, the door ring and the lanterns;
  - the small: roof scales, joints, rivets and chips.
- **It is painted** (`bake.mjs`) with its own palette per material: roof
  scales, block stone, plinth stone, the pad's flagstones, brass, gold,
  the door's dark iron, the gem, the lantern flames, and the coins of the
  hoard. The edges
  are worn, the joints darker and the gold has a highlight. The light is
  baked into the paint (form light from the game's sun, ambient
  occlusion and a cool sky lift).
- **The game adds the sun softly.** `client/world/world_model.gdshader`
  uses a wrapped light, with no outline (D16).
- **Its ground piece** (`client/world/world_model_ground.gdshader`) is one quad
  multiplied onto the ground. It carries a contact patch, a worn patch
  and a soft thrown shadow that falls away from the sun of the hour. No
  shadow map is used (D4).
- **There are two levels:** FULL for the heist and MID for home.
  `export_world.mjs` writes both into `client/art/world/` with a
  manifest.
- **The loader is `client/world/world_model.gd`** (`WorldModel.vault`,
  `by_hour`, `set_open`).

**How the game places it.** The game places the vault through
WorldView's vault piece, in the heist and in StageView's home alike, and
not through BuildingKit. So the swap is there, in `world_view.gd`'s
lines 318 to 321 (the node) and 755 to 760 (its place and the open lid):
the hunks of exception WM1-R1, granted in cycle 224. The kit's detail
level chooses FULL or MID. BuildingKit's own `vault` kind (universe
islands, the builder's town) and every other kind stay assembled. The
brief allows a better way than the kit; this is the one way that reaches
both the heist and home.

**Rounds.** There were four render-look-revise rounds, in
`docs/art/3d-quality/audit/hero/round1` to `round4`. Each holds:

- the play camera and the close zoom, panels hidden;
- both views in gray;
- the befores from main's stored day-0 shots, in the same views;
- a sheet of every audit view;
- the round's notes and score.

Round 1 holds only crops and notes. Round 4 also holds `realms.jpg`. A fifth try (a wider dome light) made no
visible change and was reverted; round 4's notes say so.

**My own score** (scoring sheet lines 1 to 7, the vault only; play
camera first, then the close zoom):

| | Before | Round 1 | Round 2 | Round 3 | Round 4 |
|---|---:|---:|---:|---:|---:|
| Total of 14 | 6 | not scored | 9 | 12 | 13 |
| Of 20 | 9 | not scored | 13 | 17 | 18.6 |

Round 1 was the first build, judged by eye in `round1/vault_crops.png`;
scoring by the sheet began in round 2.

- **Still missing:** line 2 (three tones) on the dome. The drum steps 78
  gray levels from shade to lit, but the dome's scales carry their own
  light and dark, so its shade side is only about 9 levels below its lit
  side. The fix is larger forms of light and shade on the dome than the
  scales: fewer, bigger scale rows, or a darker painted band on its
  shade side. That belongs to 3D1-WM1-buildings, if the route keeps the
  vault's dome.

**Question 1: one tinted bake or a bake per realm.** One neutral bake
with a tint mask wins.

- `round4/realms.jpg` shows, left to right:
  1. the heart's bake;
  2. the same bake tinted in the game with tidehold's colours;
  3. a bake painted for tidehold in full colour.
- 2 and 3 have the same ribs, stone and light. The tinted roof is a
  little darker and greener; the realm's roof colour in the palette can
  tune that.
- A bake per realm would cost, per building:
  - full paint: 164767 bytes;
  - mid paint: 54472 bytes;
  - together: 219239 bytes, about 0.21 MB per realm.
- The mesh and the mask would be shared. Over 7 realms that is about
  1.5 MB, about 1.3 MB more than one bake.

**Question 2: the cost.**

| Measure | Budget | Vault |
|---|---|---|
| Triangles, FULL | ≤ about 1,800 | 1478 shut, 1778 open (the lid and hoard) |
| Triangles, MID | ≤ about 700 | 575 shut, 675 open |
| Textures | one 512 paint and one mask | FULL: one 512 paint (496 × 512 atlas, JPEG) and one 512 mask (PNG); MID: one 256 of each |
| File size per look | ≤ about 0.35 MB | FULL 325367 bytes (glb 121884, paint 154162, mask 49321); MID 122632 bytes |
| Draw calls | none beyond the assembled vault's | at most 2 at either level (model and ground piece); the views' totals fall (below) |
| Hours | estimate 16 | about 5 (02:25Z to about 07:30Z, with the pre-check) |

- **Budget lines are no worse than main:**
  - heist_world: 84602 triangles and 70 draws, against 85446 and 70;
  - heist_close: 76416 and 71, against 77260 and 73;
  - realm_home: 29207 and 74, against 29790 and 76.
- **Mask figures are unchanged:** band 0.8372, panels 0.0609.
- **The visible-jump test:** the befores in each round are main's
  stored day-0 shots, beside the afters, with the same settings.

**Tests.**

- **WorldModelTests** (`client/tests/world_model_tests.gd`, in
  `run.gd`):
  - the heist and home show the vault model at FULL and MID, its foot on
    its tile, within the draw and triangle budgets;
  - the lid opens at both levels;
  - no importer LODs;
  - one bake takes every realm's colours through its mask.
- **The export is deterministic:** `node --test
  tools/art/world/test/export_world.test.mjs`, 2 of 2 pass (about
  15 s). Two exports give the same bytes, and the manifest's triangles
  are within budget.
- Request WM1-R2 (answered in cycle 228): the lead adds that line to
  `tools/check_all.sh` at the merge.
- **`run.gd` stands at gdlint's 1000-line limit** on main. So the branch
  changes one line of it, not adds one: `KitTests.new(check).run()`
  becomes `await WorldModelTests.new(self, check).run()`, and
  `WorldModelTests.run()` runs the kit's tests first (as `fix_tests.gd`
  groups several). Request WM1-R3, answered in cycle 229: the default, the swap stays.
- **`client/tests/world_tests.gd` names the world's kit of materials**,
  and its test ("every model in the world carries the toon kit's
  material") failed on the vault's own shaders (the full checks on
  1e636664). The branch adds `world_model.gdshader` and
  `world_model_ground.gdshader` to that list. Its count of at least 8
  inked figures and hero features included the assembled vault's ink
  (7 without it in the full run, on eb6256a4), so the sculpted vault's
  body counts as a hero feature only in its soft shader with no next
  pass: an inked sculpted model is a stray. The rest (a known material on
  every model, the 1.5-pixel ink, the 8, §21.2's sky) is unchanged. The file
  is outside the task's files: request WM1-R4, granted in cycle 230 as an exception.

**Asks.**

- None on `export.mjs` or `harness.js`. The world track's modules are
  new files beside them, under `tools/art/world/`.
- The merge order is the brief's: after 3D1-M1-audit-set has merged and
  day 0 is stored. Whichever of WM1 and SC1 merges second brings main in
  first.

## Tried and failed
- **A bigger MID budget for the vault's base** (3D1-WM1-vault, the MID drum test). At 170, 190 and 260 triangles the decimator still kept no vertex at the drum's mid height; at 360 it did, but realm_home would pass its cap (25,409, about 29 triangles spare). A modelled clasp on each strap fixed it instead, at one triangle more.
- **The importer's own levels of detail.** At first Godot generated LODs
  from the already budgeted mesh. At home's distance the lowest of them
  dropped the MID lid, so the dome showed as a dark hollow. The vault's glbs
  are now imported with `generate_lods=false` and no shadow meshes. A test
  fails before that change and passes after it (WorldModelTests, "keeps its
  whole mesh at every distance"; abfda618).
- **A baked key light from the upper left (−x).** Rounds 1 to 3 baked the
  light from the left, while every realm's sun in the game comes from +x
  (RealmPalette LIGHTS). The two lights flattened each other, so the dome's
  shade side stayed only about 8 to 10 gray levels below its lit side
  (round 3: top 134, left 93, right 85). In round 4 the bake's key light is
  the game's sun direction, (12, 20, 8) normalised.
- **The roof tint bleeding into the gold ribs.** In the tinted tidehold
  vault the ribs turned greenish. The mask over gold is clean (G 0.002,
  B 0.767), so the green came from texture filtering at the ribs' edges
  blending in the roof's tint. The shader now weights the roof tint by
  `m.g * (1.0 - m.b)`.
- **A per-part share of the atlas** (3D1-WM1-vault, M131). Round 6's drum
  joints read softer at close than main's, since the rock foot and the
  course now share the atlas with the drum. Giving the rock foot a smaller
  texel weight in the unwrap (`mesh.mjs`, `export_world.mjs`) left the
  drum's joints the same, so it was reverted. Round 7 widened and darkened
  the painted joints instead.
- **A collar overhanging the drum's foot** (3D1-WM1-vault, M131). The
  buttresses' collars stood proud of the plinth's side, so the side's
  relief read 0 in `_vault_relief`. The collar is now clipped inside the
  course.
- **A thin plinth bevel at MID** (3D1-WM1-vault, M131). At 0.008 the MID
  level cut the plinth's corners (under 0.84 of the half-width). The bevel
  is 0.016, and the footing is its own part, so MID keeps its corners.
