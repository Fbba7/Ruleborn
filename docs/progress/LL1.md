# LL1 light and look track: progress

- Status: Green. 3D1-LL1-light is ready for the verifier (cycle 294's restart): main `d37a8067` merged, before and after re-rendered on it, full checks passed.
- Progress: 1 of 3 tasks merged (3D1-LL1-shadows, at b4cdf494). 3D1-LL1-light is ready. 3D1-LL1-life is not started.
- Done:
  - the colour fix, three soft tones, D26's shade floor, light cards, undersides and the ground ease;
  - the kit's ink, kept (D28);
  - M101's five points and M107;
  - M118: grounding patches, figures' sky share, water and the world models' sun tints, all eased;
  - cycle 294: main `d37a8067` merged (`f59c1a04`), re-rendered with `tools/render/audit.py`, R17 checked.
- Next: the verifier's review.
- Blocked by: none. LL1-R9 (`client/project.godot` as an exception) must be granted at the merge. LL1-R13 and LL1-R14 are open with defaults; neither blocks.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-LL1-shadows: shadows and grounding (F1) | | merged (b4cdf494) | docs/art/3d-quality/audit/shadows/README.md |
| 3D1-LL1-light: three tones, key light | | ready (see the handoff, cycle 294) | docs/art/3d-quality/audit/light/README.md |
| 3D1-LL1-life: glow and life | | not started | |

## Handoff

### 3D1-LL1-light, restart cycle 294: ready (8 December 2026)

**State:** ready for the verifier. The code is the merge `f59c1a04` (main `d37a8067` into the branch, after 3D1-WM1-buildings merged at fb8e52d6); later commits touch only docs and this status. This section supersedes the earlier session's "M118 after the rebase" notes below (renders on main `552905b2f`, checks on `2e33c1102`): those were before main `d37a8067`.

**What was done this round:**
1. Merged main `d37a8067`. No conflict in owned code; WM1's follow-up (the ease read by `world_model.gdshaderinc` and `world_model_batch.gdshader`, LL1-R12's grant) is in.
2. Re-rendered before (main `d37a8067`) and after (branch `f59c1a04`) with `tools/render/audit.py`, same main, same shots. Pictures, main on the left: `docs/art/3d-quality/audit/light/restart/main-vs-branch-{heist_play,heist_world,heist_close,heist_dusk,realm_home}.jpg`. Full write-up: `docs/art/3d-quality/audit/light/README.md`, section "Restart, cycle 294".
3. Ran the full checks (`tools/run_checks.sh`) on `f59c1a04`: see "Checks" below.
4. No look was tuned (M118 kept the scope to its three defects).

**Blind pick against main** (one judge, fresh shuffle, sides shuffled, decoded afterwards): heist_play main, slight; heist_world main, slight; heist_close branch, slight; heist_dusk main, slight; realm_home branch, close to clear. Main keeps deeper cast shadows and more contrast; the branch is brighter and cleaner on figures (no white bloom, tighter lantern glow) and lifts realm_home's buildings off the ground. The judge's "pale pond" was sampled and is wrong: the branch's pond is darker (RGB 30/134/160 against 36/139/176).

**Score** (scoring sheet, judge blind, heist_play, D21 whole picture): main 8/20, branch 8/20, no line at 0. This task's lines 2 (three tones), 3 (grounding), 6 (accent): main 1/1/1, branch 1/1/1, 10/20 scaled each. The gain is not "clear" on heist_play; the verifier rates it under the plan's section 8.

**Measures:** Q12 foot ratio better on every heist shot (heist_play 0.882 to 0.911, heist_world 0.885 to 0.920, heist_close 0.933 to 0.942, heist_dusk 0.899 to 0.908). Q3 worst figure 0.245 to 0.239 (heist_play). Draw calls equal but heist_dusk +1 (the light cards, one MultiMesh, inside D31); triangles equal or 6 fewer.

**R17 (realm_home's `MODEL_UNDER`):** left for 3D1-LL1-life. On main none of realm_home's four buildings is shadowed (Q12 under 0.85); on the branch two are (0.767, 0.757) through the models' tint ease. `MODEL_UNDER` stays 1.05: widening it is a look change, outside M118's scope.

**Dusk c0 Q3 (750 against 2291 pixels):** a measuring artifact. `tools/render/mask_pass.gd` (not mine) classes everything under `statics` as ground, so the light cards cover c0 in id.png; c0's solo mask is 2830 pixels on both sides and it looks the same in the beauty pass. Filed as LL1-R14 (default: leave it).

**Open requests:** LL1-R9 (`client/project.godot`: three shader globals, an exception at the merge; `owners.py diff` shows only that file outside my paths), LL1-R13 (R12's sky-share patch left out, default leave it), LL1-R14 (mask pass, default leave it). LL1-R12 is granted and done.

**Kept:** D35's rim, D26's shade floor, D28's ink, D31's budget.

**Checks:** `tools/run_checks.sh` on `f59c1a04`: PASS (all checks passed, finished 2026-12-08T21:05:44Z), recorded in `status/LL1.json` as `precheck`; `ready_sha` is `f59c1a04`. `owners.py diff` on it and on the branch head: only `client/project.godot` (LL1-R9).

### 3D1-LL1-light, M118: M109's three defects (8 December 2026)

#### After the rebase on main `552905b2f`

**Handover (20:20Z):** lead cycle 294 replaced this session (`session_01SNkKxo8bHkhFJL2UH8UR6U`) with `session_01SNkKxqsM5zViyW7wKcNDR2`. This session therefore does not mark the task ready; the new session owns the seat and R17's MODEL_UNDER follow-up. Here is what this session leaves on the branch:
- **The rebase:** main `552905b2f` merged, with `wm1-followup.patch` and the gdlint wrap. The new session's merge of main `d37a8067` adds docs only.
- **The renders and the two blind picks,** below and in the README's section "M118 after the rebase".
- **The full checks on `2e33c1102`,** whose code tree equals the branch's: started at about 19:55Z in this session's container, and still running at 20:20Z. Their result follows in the next line once known. If MODEL_UNDER changes any code, run them again.
  - **Result:** FAIL, from this container's setup, not the code. The run started in a scratch worktree that had no `tools/art/node_modules`, so `run_checks.sh`'s seed copied none, and WM1's export test failed with `Cannot find package 'meshoptimizer'`. Every check before that test passed. A re-run on `5a33df521` from the main checkout was lost when the container restarted at about 20:35Z. **The new session runs the full checks itself,** from a checkout that has `tools/art/node_modules` (`npm ci` in `tools/art`).

- **Rebased.** 3D1-WM1-buildings merged at `fb8e52d6b` (the candidate `e8893989` plus docs). I merged main `552905b2f` into the light (`bc4836179`, then `9dbc27061`). The merge kept these:
  - `wm1-followup.patch` (`e16e1626d`);
  - the stage_town.gd resolution, which eases the town's ground and then rebatches;
  - a one-line gdlint wrap in the colour test (`2e33c1102`).
- **Left out:** LL1-R12's patch, under LL1-R13. The full checks ran on `2e33c1102`, whose code tree equals the ready sha's; see the precheck in `status/LL1.json`.
- **Pictures, measures and budgets:** `docs/art/3d-quality/audit/light/README.md`, section "M118 after the rebase", and `m118-rebased/`. Main was rendered at `e8893989` (the same code as `552905b2f`), the branch at `e16e1626d`.
- **Blind picks against main.** Two judges ran, each on a fresh shuffle:

  | Shot | First pick | Second pick |
  |---|---|---|
  | heist_play | main, slight | branch, slight |
  | heist_close | main, slight | main, slight |
  | heist_world | even | — |
  | heist_dusk | main, slight | branch, slight |
  | realm_home | branch, slight | — |

- **heist_play is no worse than main:** the picks split one each way at "slight", and the mean gray is 89.2 on main and 89.4 on the branch. Its budget is 83987 triangles and 90 draw calls, against main's 83993 and 90.
- **heist_close** leans to main, at "slight", on the branch's paler ponds and tree crown. That is the light task's colour fix and ease, not one of M109's defects, and M118 rules out tuning it.
- **No defect of M109's kinds** was seen on the branch: no halo at a wall, no bloom on a figure, no diamond on the pond. The pale disc at the house's front corner in heist_close is the door lamp's pool, and it is on main too.
- **Budgets:** inside D31 everywhere. heist_dusk is 1 draw call above main.
- **Score after the rebase** (LL1's lines; the verifier scores without it):

  | Line | main `552905b2f` | branch |
  |---|---:|---:|
  | 2. Three tones | 1 | 1 |
  | 3. Grounding | 1 | 1 |
  | 6. Accent | 1 | 1 |
  | Total, scaled to 20 | 10 | 10 |

The sections below record M118's work before the rebase.

Before the rebase: pictures, the blind picks and the measures are in `docs/art/3d-quality/audit/light/README.md`, section "M118". Main's pictures were rendered at `2ca4e6d3` (cycle 281), the branch's at `4e1e6d68`.

**My own code review of the M118 answer** (requesting-code-review; the full list is in the README's section "Code review of the M118 answer"). It found two blocking points, both fixed, each with a test that failed first:
- **The vault took no ease when the heist built its realm:** the pieces were eased before the vault was added. Now `_build_statics` eases once every piece is in, and WorldLook eases a sculpted model that joins its world later. Test: `_models_eased_at_build`.
- **`shader_colour` read white under the headless renderer,** so the ease wrote grey tints there and the old test passed on both sides. It now reads the shader's code, and the test hard-codes the tints.

**M109, point by point (each with a test that fails before the fix):**
1. **The halo at the house walls** (`bb1cf4a0`). `look_shadow_patches.gd` builds its shader in code, so `ease_ground` skipped it, and the full-shade ring at a wall kept the whole lift while the meadow round it was eased. `ease_ground` now gives the patches the ground's `light_gain` and `sky_up`. The full-alpha ring stays: once eased, it is darker than the meadow, as it should be.
   - Tests: the cards test's patches check (it failed with the patches uneased), and the colour test's new `halo` line on the eased frame (the worst wall was 2.00 of the lit ground before and 0.96 after, at most 1.00).
   - The colour test's `_shade_at` now eases its ground as the game does, as M109 asked.
2. **The white bloom on the figures in heist_close** (`e2e521a4`). The renderer reads the sky's colour as sRGB and clips it at 1, so the lift raised the figures' sky light about threefold, while their sun gain of 1/lift gave back only part of it. Their shade side came out about 1.8 times main's.
   - `WorldLook.figure_sky_gain()` works out the true ratio from that clip and publishes it as `look_figure_sky_gain`. The figures' shaders take it through `AO`, only on figures in the lifted world (`look_lifted`).
   - Tests: the colour test's new shade case (sun off, sky on) was off by 0.141 before and 0.011 after. The cards test checks the global, the include and the published value.
3. **The pale diamond on the pond** (`d664ad54`). The pond, the streams and the falls' pools draw with `water.gdshader`, which takes the toon light, but `ease_ground` did not count water as ground. The water kept the whole lift, and the pond's bank corners drew lighter than the eased grass round them.
   - `ease_ground` now gives the water the ground's share of the lift and its sky, as material parameters. The lead's shader is not edited.
   - Test: `_water_eased` failed before the fix (`light_gain` unset on the six water pieces).

**A fourth piece that took no ease: the sculpted world models** (`4e1e6d68`). A blind pick of the first three fixes against main went to main in all three heist shots, each rated "clear": the Heart's canopies blew to white, and its rocks and bushes glowed pale.
- **The cause:** KT1's sculpted props, merged on main after M107, and the vault draw with `world_model.gdshader`, which took no share of the lift. On main they stand under main's sun; on the branch they took the whole lift. The pre-M118 branch shows the same fault.
- **The fix:** it is M109 (3)'s class of defect, so I fixed it here and changed no look. `ease_ground` scales the shader's three sun tints (`shadow_tint`, `lit_tint`, `rim_colour`) in linear light by `lift^-MODEL_EASE` (1.0), from the shader's own defaults, as material parameters. WM1's file is not edited.
- **Not like M107's attempt:** M107 had tried a tint ease on these models and removed it ("little effect"). At that time main had no sculpted props: only the vault drew with this shader.
- **Test:** `_models_eased` failed before the fix (the tints were unset on the props and the vault) and passes after, at 12, 19 and 12.
- **What is left:** the renderer's ambient still reaches these models at the whole lift, so the rocks stay a touch pale. The exact fix is two lines in `world_model.gdshader` (`AO` from `look_figure_sky_gain`, as the figures do). That file is WM1's, so **LL1-R12** asks for it. Its default: the shader is left alone this round.
- **After WM1 merges** (both built and tested on a trial merge with `claude/3d-world-models`; `docs/art/3d-quality/audit/light/patches/README.md`):
  - `wm1-followup.patch` is **part of the candidate**. WM1 moved the models' tints into `world_model.gdshaderinc` and added `world_model_batch.gdshader`, so my ease read white and missed the batch: 5 checks failed on the trial merge without it, 63 ok with it, and the colour test passes.
  - `r12-models-sky.patch` (LL1-R12's sky share, through the models' `AO`) is **left out** (**LL1-R13**): test first it works, but it is look tuning and darkens WM1's houses 4 to 12% beside main, which D38 forbids. Default: leave it out.
- **Second blind pick, against main** (a fresh shuffle):

  | Shot | Before the model fix | After it |
  |---|---|---|
  | heist_play | main, clear | main, slight |
  | heist_close | main, clear | branch, slight |
  | heist_world | main, clear | main, slight |

  The judge still preferred main's rocks and its deeper cast shadows (D26's floor), and the branch's water ("deeper blue with ripple lines").

**heist_play against main:** "slight" to main, with low confidence; the judge called the two stills very close. The gap is the rocks' sky share (LL1-R12) and D26's 0.60 floor on the cast shadows (LL1-R11), both outside this task's files. I have no change left in my files that closes it without tuning the look, which M118 rules out.

**Kept:** AC1's rim line on the figures' outline colour (D35, M116); M107's contact ring, figure gain and rim gain; D26 (read before the ease, LL1-R11's default); D31.

**Score** (scoring sheet, LL1's lines; my own, the verifier scores without it):

| Line | main `2ca4e6d3` | branch `4e1e6d68` |
|---|---:|---:|
| 2. Three tones | 1 | 1 |
| 3. Grounding | 1 | 1 |
| 6. Accent | 1 | 1 |
| Total, scaled to 20 | 10 | 10 |

Main gained KT1's sculpted props after M107, so its 10 is a stronger 10 than M107's. The branch's house split is better, but its paler rocks cost that gain. Accent waits for WM1's shader.

**New tests, each failing first:** `halo` and the shade case of `figures` (colour test); the patches check, `look_figure_sky_gain`'s checks, `_water_eased` and `_models_eased` (cards test). The colour test passes under `xvfb-run`, exit 0, and `LookLightShadowsTests` passes with 0 failed, at `4e1e6d68`.

**Files changed since the M107 handoff:**
- `world_look.gd`, `look_shadow_patches.gd`, `creature_look.gdshaderinc`, `creature.gdshader`, `creature_fur.gdshader` and `creature_glass.gdshader`;
- `look_light_cards_tests.gd` and `look_light_colour_tests.gd`;
- `client/project.godot`: one more shader global, `look_figure_sky_gain` (LL1-R9).

### 3D1-LL1-light, the M107 send-back (8 December 2026)

Ready at the `ready_sha` in `docs/progress/status/LL1.json`, where the full checks are recorded. The branch contains main `e5208678` (cycle 275). Round 27's pictures were rendered at `6e1fd9ae`, against main `eb335d09` (the same client as `e5208678`). Rounds, tables, the blind pick, the colour test's lines and the pictures are in `docs/art/3d-quality/audit/light/README.md`, section "The M107 send-back".

**M107, point by point:**
1. **heist_play: not met.** Both judges preferred round 27, each with "slight", not "clear". Round 27 deepens a wall turned from the sun (`side_sky` 0.6 to 0.45) and brings the roofs back to main's brightness (`KIT_EASE` 0.3 to 0.85). Two limits are outside this task's files:
   - **D26's floor holds the darks.** Every thrown shadow must stay at least 0.60 of the lit ground's gray. The worst is 0.62, and those shadows set the crop's darks (p10 73 against main's 57).
   - **The vault is WM1's.** The sculpted vault uses `world_model.gdshader`, which has no AO, so it takes the whole lifted sky and shows no shade side. WM1's branch gives that shader a form shade, a lit floor and a metal glint, so the vault's split comes with 3D1-WM1-buildings.

   `side_sky` 0.4 made no measurable change, and a stronger `KIT_EASE` (0.15, round 23) had lost heist_play to main. I have no further change in my files that makes the gain "clear". LL1-R10 asks how the verifier should judge it.
2. **heist_close: met.** Both judges preferred round 27, each with "slight", so it is at least "none".
   - **Contact under the buildings** (`d8548dbe`): a building's patch is darkest at its wall and fades out. Colour test `contact`: 0.62 to 0.73 of the lit ground's gray at the wall, 0.13 lighter 0.35 m out.
   - **No white bloom on the crew and the guard** (`43a9c838`): the figures take `lift^-FIGURE_EASE` through the global `look_figure_gain`.
   - **No pink roof sheen** (`917bb50c` and `6e1fd9ae`): the rim takes `lift^-RIM_EASE` through `look_rim_gain`, and `KIT_EASE` 0.85 brings the roofs to main's brightness.

**Kept from M101:** `wall_floor` 0.25 and `shade_floor` 0.5; the meadow's saturation; D26 (worst 0.62); D31 (heist_dusk 84738 triangles and 90 calls against main's 84672 and 89: +66 and +1). The colour test passed all 9 lines under `xvfb-run`, exit 0, at round 27, and passes all 10 (with `figures`) at `585d8657`. The headless suites: 55 checks, 0 failed.

**My own code review, before this handoff** (requesting-code-review, on `52ea9929..6e1fd9ae`; full list in the README's section "Code review of the M107 answer"):
- **Fixed in `585d8657`: the figures' gain dimmed studio portraits and busts.** The global reached every creature, including those in a portrait's own SubViewport, and `Portrait._cache` kept them dim. A per-instance `look_lifted` flag, which WorldLook sets only on `CreatureModel` pieces in its own world's viewport, now gates the gain.
- **Fixed in `585d8657`: the dusk eye boost read the lifted sun.** The sun is scaled by the figure's gain before the boost reads it.
- **Rejected:** "the live crew are toon actors". `app.gd` sets `WorldView.figure_maker = Cast.figure`, which builds `CreatureModel`s.
- **Left for the verifier:** the kit ease takes less back under a thrown shadow than in sun; the rim gain reaches every `toon_light` includer; the contact ring can tint a neighbouring tile; `OCCLUSION` 0.03 halves the models' footprint contact.
- **Tests, each failing first:** the colour test's `figures` line (a rendered figure: a studio one keeps main's light, a lifted one takes back exactly the lift, at noon and at a dusk sun; it failed on `1a8d7da7` with the studio figure off by 0.240), and `_figure_flag` in the cards tests (a figure in the world and one added later are flagged; one in a SubViewport under the world, and one outside it, are not). The colour test passes all 10 lines under `xvfb-run`, exit 0.

**The non-blocking notes:**
- The kit_toon comment follows D28 (`917bb50c`).
- The cards' `_by_mesh` cache holds each mesh weakly and counts an entry only while its own mesh stands (`917bb50c`). It has no test, because a reused RID cannot be forced from a headless test.
- **Every `ease_ground` call (LEAD-OV15):**
  - `client/world/world_view.gd:229`: `look.ease_ground(world)` in `set_sky_hour`, the whole world, StageTown's houses included;
  - `client/world/world_view.gd:320`: `look.ease_ground(statics)`, when the statics are built;
  - `client/world/stage_town.gd:94`: `view.look.ease_ground(self)`, when the realm view's town is built.
  WorldLook's hour loop also eases each island it built (`world_look.gd`).
- **The `client/world/realm_kit.gd` exception is unused.** The branch does not change that file: D28 put its ink back as main has it.

**A file outside the task's list:** `client/project.godot` gains two shader globals, `look_figure_gain` and `look_rim_gain`, each `float` with default 1.0, next to main's `look_fill`. A global uniform must be declared there, or the shaders that read it do not compile. `tools/coord/owners.py diff` reports it, so LL1-R9 asks the lead to grant it at the merge.

**Score** (scoring sheet, LL1's lines; my own, the verifier scores without it):

| Line | main | round 27 |
|---|---:|---:|
| 2. Three tones | 1 | 2 |
| 3. Grounding | 1 | 1 |
| 6. Accent | 1 | 1 |
| Total, scaled to 20 | 10 | 13 |

Grounding stays at 1. The contact ring is back, but main's cast shadows still read a little deeper, because D26 holds them at 0.60. Accent stays at 1: the vault's accent needs WM1's shader.

**New or changed tests, each failing first:** `contact` and `figures` (colour test), `_figure_ease`, `_figure_flag`, `_rim_ease`, and `_sky_up`'s rim line.

**Files changed since 52ea9929:**
- `world_look.gd`, `toon_light.gdshaderinc`, `kit_toon.gdshader`, `creature_look.gdshaderinc`, `creature.gdshader`, `creature_fur.gdshader`, `creature_glass.gdshader`, `look_shadow_patches.gd` and `look_light_cards.gd`;
- the `look_light*` tests;
- `client/project.godot` (LL1-R9).

### 3D1-LL1-light, the M101 send-back (8 December 2026, M105)

Ready at **52ea9929** (`ready_sha` in `docs/progress/status/LL1.json`; full checks PASS, finished 2026-12-08T03:37:55Z). The branch contains main `80bf5e32` (cycle 271); main's later cycle 272 (`722222f1`) is not merged in. Round 22's pictures were rendered at `653a3ff9`, against main `c7aa80a9`. Rounds, tables, the blind pick and the pictures are in `docs/art/3d-quality/audit/light/README.md`, section "The M101 send-back".

**M101, point by point:**
1. **The kit's dark side is back.** Round 19 (`728c9e52`): a kit top keeps the whole sky, and only walls give part of it back. Round 20 (`2d8edb08`): the floor under a thrown shadow keeps the shade's violet. The colour test's dark side and thrown wall lines pass.
2. **The meadows keep main's colour, and realm_home is no worse than main.** Grass reads 119 against main's 118 on realm_home, and 128 against 128 on heist_play. In the blind pick realm_home goes to round 22, clear from both judges. Round 22 also eases the realm view's town, which was never eased before (StageTown sits outside the statics).
3. **heist_play wins the blind pick, but only slightly.** Both judges picked round 22, each with "slight". Both said main's contact shadows are firmer. A stronger kit ease (round 23, `KIT_EASE` 0.15) lost heist_play to main, so it was reverted. I have no change that makes the gain "clear" without losing the walls' tones. The verifier should judge whether "slight" is enough here.
4. **heist_dusk's budget is inside D31:** 66 triangles and 1 draw call above main.
5. **The colour test passes all 8 lines under `xvfb-run`**, exit 0, at round 22. Headless, it still SKIPs, and `check_all.sh` does not run it: LL1-R8 asks the lead to wire it in. Until then I run it by hand each round.

**Also in this send-back:**
- Round 21 (`0abd4c4f`): the see-through marks take the ground's share of the lift, so Heart's vault zone no longer glows pink.
- D26/A5's well patches stay removed.

**Score** (scoring sheet, LL1's lines; my own, the verifier scores without it):

| Line | main | round 22 |
|---|---:|---:|
| 2. Three tones | 1 | 2 |
| 3. Grounding | 1 | 1 |
| 6. Accent | 1 | 1 |
| Total, scaled to 20 | 10 | 13 |

Three tones goes to 2: walls and roofs now show a lit, a shade and a dark tone at play size. Grounding stays at 1, because main's contact shadows are as firm or firmer. Accent stays at 1, because this task adds no new accent light.

**New or changed tests, each failing first:** `_tinted_floor`, `_marks_eased`, `_ground_ease` (now also checks the kit's ease), and `town_eased` (run from the shadow suite).

**Files:** all are in the task's list. Against main, the task changes `world_look.gd`, `world_view.gd`, `stage_town.gd`, `kit_toon.gdshader`, `toon.gdshader`, `toon_light.gdshaderinc`, `creature_look.gdshaderinc`, `look_light_card.gdshader`, `look_light_cards.gd`, `look_shadow_patches.gd` and the `look_light*` tests.

### 3D1-LL1-light, with the ink kept (2 December 2026, M94)

Ready at `ready_sha` in `docs/progress/status/LL1.json`, where the full checks are recorded. The branch contains main `37db7608` (cycle 258; the pictures were rendered at `4b1c457a`). Pictures, tables and the blind rounds are in `docs/art/3d-quality/audit/light/README.md`, section "The D28 round (ink kept)", with the pictures in `audit/light/d28/`.

**What changed since the first handoff:**
- Commit 589f693 applies the swap c770d21d:
  - `realm_kit.gd:425` and `stage_town.gd:41` are main's again, so the assembled buildings and the town houses keep their ink.
  - `world_tests.gd` is main's again: its material check counts kit ink, and the LL1-R6 carve-out is gone.
- `_ink` in `look_light_cards_tests.gd` holds D28: the kit's buildings and the figures keep their ink.
- Commit 4b1c457a undoes the trial's third site, which the swap did not cover:
  - `world_view.gd:324` is main's again, so the heist's pylons and wards keep their ink, and world_tests' material check passes (it had counted 7 inked models, needing 8).
  - The shadows suite's town check (`_follow` in `look_light_shadows_tests.gd`, a branch-only check) asserted the trial's no-ink houses. It now asserts D28: the houses keep their ink until replaced.

**Card done-when, item by item:**
- **Colour fix:** done. The realms' noon light is at the design's brightness and hue. `look_light_colour_tests.gd` is a real render, run by hand; it is not in CI.
- **Three soft tones:** done. The kit keeps its ink until each piece is replaced (D28 replaces the card's no-ink line).
- **D26:** done.
- **Light cards:** done.
- **Undersides:** done.
- **Budget:** done. Within §21.3 on every audit picture and the same as main within a few triangles; heist_dusk is 66 triangles and one draw call above main (likely the dusk light cards). The earlier saving came from the trial's uninked pieces.
- **Q1 to Q3:** no worse than main.
- **D24:** blind picks with the ink kept, 28 realm-hour pairs each, by a judge told nothing of the task:
  - against main before the shadow pass (`d90d1a2`): **branch 28, base 0**;
  - against main now: branch 17, base 11.
  - Against main now, the base's 11 wins were mostly "brighter" in close calls. D24 compares against the baseline.
  - Rendered at `4b1c457a`, with the pylons and wards inked; this replaces the round at `4e1861f1` (21 to 7), which still drew them without ink. One judge per set.
- **heist_play at least 16 of 20:** for the verifier's scoring sheet. LL1 does not score its own work.

**Files outside the card's list:**
- None beyond main's own versions. `realm_kit.gd`, `stage_town.gd` and `world_tests.gd` no longer differ from main.

**Code review before the handoff:**
- Every island on a look now follows the hour: StagePlan's outer isles kept the whole lift and lost their light cards. Test `_second_isle`, red first.
- The soft-tone test holds the shader to its tones.
- The look's list of see-through marks drops its dead entries within an hour (1f39af92): a long heist added one entry per ring or blob until the next change of hour. Test `_marks_bounded`, red first (510 entries).
- The lint the first full check found (52ea9929, no change of behaviour): definition order in `world_look.gd`, line lengths and one load per shader in the two light tests, and `world_view.gd` back to 1000 lines.
- The remaining notes for the verifier are in the audit README, "Code review before the handoff".

### The fourth resync (send-back of 1 December 2026, 21:05Z), point by point
Ready at the commit named in `docs/progress/status/LL1.json`
(`ready_sha`; full checks below). The branch contains main
48ab995f (merge 61c23679, docs only: D23, D24, OV-R7, M76). Pictures and
tables: `docs/art/3d-quality/audit/shadows/README.md`, section "Resync 4
(send-back of 1 December 2026, 21:05Z)", and `audit/shadows/resync4/`.
The slice's pictures (`heist_play.jpg`, `heist_world.jpg`,
`heist_close.jpg`, `heist_dusk.jpg`, `realm_home.jpg`, half size) are
main on the left against round 10 (b1e0a86b) on the right; the realm
cells and the vault crop are main against round 7 (124ac1ed).

**What blocks, under D24 (M76, acked):** only point 3. Points 1 and 2
move to 3D1-LL1-light and are recorded, not sent back. The pass merges
when the blind comparison favours it on the five slice pictures, none is
worse, and the tolerances hold. Following M76, no round after D24 was
spent on other realms' low light.

3. **heist_dusk's guard, g0 Q3 within 0.03 of main (blocking).** 0.2972
   against main's 0.2944 (+0.003); it was 0.3269 at round 7. Main's
   lantern halo is light added over its bearer; the candidate drew it as
   a plain blend after the guard's shadow, which dimmed him. The halo is
   now premultiplied with part of its light added (round 9,
   `creature_blob.gdshader`), and the ground blob is premultiplied in
   display space as the renderer blends (round 10). Every other figure's
   rise is within 0.03; `audit.py`'s other flags are falls.
1. **Emberreach at 19, the vault (moved).** Patches cut to their casters'
   shapes; the thrown strip a band behind the dome fading toward the
   pillars. The blind pick still went to main's crop (clear): stair-stepped
   pillar shadows at the low sun, and the strip loose above the dome. For
   3D1-LL1-light.
2. **Verdant at 23 (moved).** The moon is eased as a dim light (edge
   softened, shadowed step lifted 0.45, take-back cut to half, a floor of
   0.22 of light plus sky). Blind pick: the candidate, slight.

**Blind review of the slice (main against round 9, shuffled, told nothing
of the task):** the candidate in all five, none worse. heist_play,
heist_world, heist_close and heist_dusk large; realm_home clear. Defects
it named, for 3D1-LL1-light: smudges under grass tufts with no caster, a
near-black core in a house's shadow at close zoom, a dark indigo on a
house's shaded wall, a stray dash under the floating gem, a thin streak
from the statue to house 2.

**Code review:** two important points, both fixed test first in round 10:
the global `look_fill` is handed out only by a drawn world's look and
handed back when it leaves (`_fill_owner`), and the ground blob is no
lighter than main's plain blend (`_halo`). Minor points are in the
README.

#### Rounds of resync 4 (sheet lines 2, 3 and 6, 0 to 2 each)

| Round | Change | g0 | 2 | 3 | 6 |
|---|---|---:|---:|---:|---:|
| 1 | a0a8d95c: caster-shaped vault patches, the moon eased, the fill-aware floor | — | 1 | 2 | 1 |
| 2 | renders against main: a dark ring round the dome | over | 1 | 1 | 1 |
| 3 | 5e961146: the vault's patches in one soft band, the strip the dome's width | over | 1 | 2 | 1 |
| 4 | 73d0896f: discs draw down under a low sun (SPOT_LOW 0.65) | 0.322 | 1 | 2 | 1 |
| 5 | blind review: lost the night at 23 and the vault | 0.3219 | 1 | 2 | 1 |
| 6 | 8555b5a1: the moon lifted less, cut to half; the strip thinner | 0.3235 | 1 | 2 | 1 |
| 7 | 124ac1ed: the strip a band fading along its length | 0.3269 | 1 | 2 | 1 |
| 8 | the figure's self-shadow eased (reverted, no effect) | 0.3295 | 1 | 2 | 1 |
| 9 | 4ed61d4a: the halo premultiplied, part of its light added | 0.3042 | 1 | 2 | 2 |
| 10 | b1e0a86b: the code review's fixes | 0.2972 | 1 | 2 | 2 |

**Score at hand-off** (the blind reviewer's, heist_play): lines 2 / 3 / 6
at 1 / 2 / 2 against main's 1 / 0 / 1.

**Budget, round 10:** heist 89 draw calls and 56,890 mesh triangles
(62,932 in the shadow map), heist_close 81 and 52,040, realm_home 93 and
23,662; limits 150 and 60,000.

**Checks:** `look_light_shadows_tests.gd` 33 of 33; client tests and
`gdlint` green on round 10. The full checks (`tools/run_checks.sh`) on
the ready commit: its `precheck` in `docs/progress/status/LL1.json`.

### The third resync (send-back of 1 December 2026, 17:36Z), point by point
Ready at **6da32dc6** (full checks below). The branch contains main c5d885f2 (merged at 6da32dc6) and, before it, main
3661f17a (merge a7dc4b4b). Pictures and tables:
`docs/art/3d-quality/audit/shadows/README.md`, section "Resync 3 (send-back
of 1 December 2026, 17:36Z)", and `audit/shadows/resync3/`. Every picture
there is main 3661f17a on the left against round 4 (35b4016b) on the right:
`heist_play.jpg`, `heist_dusk.jpg`, `heist_close.jpg`, `realm_home.jpg`
(half size), `home-crop.jpg` (full size) and `ember-19.jpg`.

One change serves all three points. A patch is no longer a fixed navy
disc. It is the ground under it (its tile's vertex colour times the
ground's tint, with the meadow's paint and brush), lit in full shade by the
one toon light (`TOON_FULL_SHADE` in `toon_light.gdshaderinc`). So it lays
the shade a cast shadow would leave there, in the realm's and the hour's
own hue. Over a real cast shadow it keeps that shade's tone, but as a
flat disc of the tile's mean colour it smooths the ground's detail.

1. **Emberreach at 19 (tint from the realm's shade).** The patches are
   maroon there, and the shadows' darkening keeps main's red-brown hue
   ((104, 42, 25) to (63, 18, 10) where they fall). The darkest shares
   stay within a few thousandths of main's (R < 30: 0.001 against 0.000).
   Blind pick: after, slight.
2. **heist_dusk (lifted toward the dusk tint, softened).** A warm sun
   counts as low, whatever its height. Under a low sun the shadowed step
   is lifted 65% of the way back (it was 45%), and the cast take-back eases
   to an eighth (it was a quarter). Figures take their own shadow softly
   under such a sun (`creature_look.gdshaderinc`). On the play area the
   near-black share (L < 20) falls from 0.015 at ae7debc5 to 0.001, and
   the mean of the darkest pixels goes from (37, 20, 31) to (58, 26, 31),
   main's warmth. Blind pick: after, slight.
3. **The home (legible at play size, buildings not dimmed).** The patches
   lay the meadow's own shade at 0.95 (it was navy at 0.55), with a little
   occlusion at a footprint's middle. The walls stay at or above main
   (well 180 against 177, house 7 55 against 52). The patches draw before
   the lamp's pool, so it keeps its light over them (77 against main's 97:
   the rest is the house's real cast shadow, for 3D1-LL1-life). Blind
   picks: the crop **clear**, the full frame **slight**. At full frame the
   patches are small beside the HUD. A darker patch would have broken
   "without dimming", so no fifth round was tried. **The verifier's call:**
   whether the full frame's slight pick is enough.

**Q3:** worst rise +0.023 against main at round 4 (heist_dusk's guard
g0), within 0.03; +0.030 at round 5, at the tolerance's edge, with the
guard and his ground unchanged in a crop of rounds 4 and 5 (the drifting
fireflies and petals over him differ between runs). The other figures
`audit.py` flags are improvements (heist_play c2 −0.079, g0 −0.058;
heist_close c2 −0.034); it flags any change over 0.03 either way.

**Tests** (`client/tests/look_light_shadows_tests.gd`, each failing before
its fix):
- `_dusk`: a warm sun is read as low before the shade is softened. The
  lift is between 0.6 and 0.8. The cast take-back near the horizon is at
  most 0.15. A figure's own shadow is eased under a low or warm sun.
- `_patches`: the patches are drawn before the clear ground pieces
  (render priority below 0). **The "dark" check changed** from "the
  instance colour's value is under 0.4" to "the patch shader is lit in
  full shade by the toon light (`TOON_FULL_SHADE`, not unshaded)". A patch's
  instance colour is now its ground's colour, so its darkness comes from
  the light, as a cast shadow's does. A fixed dark colour is what the
  verifier rejected (navy beside Emberreach's maroon). The check is not
  loosened: it now fails on the old unshaded navy disc.
- `_patch_colours`: each patch's colour is within 0.06 per channel of the
  ground under it, on at least 5 patches.
- `_warm_hours` (code review): only dusk's amber sun is read as warm, in
  linear, for every realm at 12, 19 and 23, in both shaders.
- `_ground_reading` (code review): a patch stands on its tile's highest
  ground; a ground with a plain surface beside a coloured one is read
  whole (it crashed before); a tile with no ground read takes its nearest
  ground's colour (it was a fixed green).

**Rounds and scores** (lines 2 / 3 / 6, 0 to 2 each, this builder's):

| Round | Code | Q3 | 2 | 3 | 6 |
|---|---|---:|---:|---:|---:|
| 1 | 139c1f56: patches as the ground in full shade, warm dusk read as low | +0.039 | 1 | 2 | 1 |
| 2 | 95dedff1: a figure's own shadow eased | +0.043 | 1 | 2 | 1 |
| 3 | lift 0.65, patches before the lamp's pool, cast at a quarter | +0.038 | 1 | 2 | 1 |
| 4 | 35b4016b: cast at an eighth | +0.023 | 2 | 2 | 1 |
| 5 | 08a0771d: the code review's fixes | +0.030 | 2 | 2 | 1 |

The blind reviewer (Opus 5.5 at effort high, pairs only, sides shuffled)
scored the after side 1 / 1 / 1 and main 1 / 0 / 1 (Emberreach 0 / 1 / 1
both). It noted that the shadows still read dark and smudgy for the bar,
and that heist_close's house shadow is hard-edged with streaks. That is
the shadow map's edge: 3D1-LL1-light's key light and its softer filtering
are the place for it.

**Budget** (round 4, shadow triangles and draw calls): heist_play 62,932
and 89, heist_close 58,226 and 81, realm_home 7,222 and 93. These are
unchanged since the first send-back. The verifier noted them as not
blocking.

**Not done here, as the send-back allowed:** the navy door wall in
heist_close, the shadow triangles, realm_home's draw calls, and patches
for the rim's rocks and blossoms.

**Code review (before hand-off):** eight points, seven fixed in round 5
(08a0771d): the warm edge read in linear (0.43 to 0.52; the old edge
eased Emberreach's noon and night as dusk), `_read`'s crash on mixed
surfaces, the patch's ground height, the nearest-ground colour, a
behavioural test, stale comments, and an unused `diffuse_toon`. Not
changed: the ground's tint read as sRGB (every tint is white today; noted
for 3D1-LL1-light). Details in the README's resync 3 section.

**Full checks (resync 3):** client tests 528 of 528; gdlint from
`client/` clean; no "SHADER ERROR" in round 5's logs;
`bash tools/run_checks.sh` on 6da32dc6: PASS (exit 0, 19:50:58Z, "All checks passed."; the branch contains main c5d885f2); owners diff
against origin/claude/videogame-project-analysis-ewkkk2: every changed path is inside its files.

### The second resync (send-back of 1 December 2026, 12:35Z), point by point
Ready at **4e5a3cfe** (full checks below). The branch contains main
35d62220 (merge 5c50db58, with 3D1-SC1-screen); main has since gained only
the overseer's audit-page docs (5d4fad8f, 539d656d), which touch no file of
this task and nothing the full checks run. Pictures and tables:
`docs/art/3d-quality/audit/shadows/README.md`, section "Resync (send-back
of 1 December 2026, 12:35Z)", and `audit/shadows/resync/` (main on the
left). The four audit pictures are main 35d62220 against round 8, rendered
with `tools/render/audit.py`; `realms.jpg` and `ember-19.jpg` are main
a622ec09 against round 5 (rounds 6 to 8 change nothing they show).
1. **The Vault (client 508/509 on the candidate).** The sculpted vault casts
   no shadow map (D4) and carries its own painted contact, so
   `LookShadowPatches` lays a soft disc under it and a long patch thrown
   away from the sun, and turns the vault's painted contact to the same sun
   at each redraw (it leaned toward the realm's table sun, 31° to 101° off).
   F1's casters test accepts the vault's patch and its turned painted
   contact in place of a cast shadow; the turned check failed before the
   fix. WM1's `world_model.gd` is untouched. Client tests 517 of 517 on the
   merged branch.
2. **Emberreach at 19.** Four low-sun changes in `toon_light.gdshaderinc`
   and the patches: the shadowed step lifted partway back toward the lit one
   as the sun nears the horizon; the cast take-back eased to a quarter
   there; the light taken back mostly the sun's grey, so the pools keep the
   ground's warmth (red-brown, not navy); the thrown patches at 0.7 of their
   alpha. Noon and the other realms unchanged (`resync/realms.jpg`,
   `resync/ember-19.jpg`).
3. **Home over main.** Walls of house 2, the well and house 7: on main
   35d62220's farther home camera, 115 / 150 / 113 against main's
   112 / 151 / 111 (on main a622ec09's framing, round 7: 103 / 153 / 109
   against 101 / 158 / 108; round 1 of this resync was 99 / 144 / 100). The
   sun stands 70° round to the left from the camera's back
   (`WorldLook.SUN_ROUND`), so shadows fall right of each building and a
   little away from the camera; a wall facing the camera is lit partway
   toward the view (`front_fill` 0.35), never below the sun's own, and its
   own shade is not counted as a cast shadow. The well's box takes in part
   of its own thrown shadow.
4. **Q3.** Against main 35d62220 the worst rise is +0.022 (heist_dusk's
   guard g0), under the 0.03 tolerance; the crew's worst is +0.011
   (heist_world c1); the carrier c2 drops 0.03 to 0.05 and the builder's
   guards 0.06 and 0.10. The figures get a front fill too (0.6). Run noise
   is up to 0.004.
- **Rounds:** eight, each the full audit set (rounds 1 to 5 also the
  realms), scored on lines 2, 3 and 6 (README, "Rounds of the resync").
  Last round 2 / 2 / 1 on the home, heist dusk and Emberreach shots.
- **Code review (before hand-off), with fixes (receiving-code-review):**
  (1) the vault's painted contact and its patch pointed different ways:
  turned to one sun (above). (2) The front fill reached the studios' rim
  lights, behind the subject: it now fades as the light turns from the
  camera (`smoothstep(-0.1, 0.3, dot(LIGHT, VIEW))`; the world's sun reads
  0.33 or more, so the world is unchanged; studio keys keep it). (3) The
  shadow-map override on a face turned from the sun no longer hangs on
  `front_fill`. (4) Wording: the sun stands behind the camera, round to its
  left. A fifth change, reading the figures' sheen from the sun alone, sent
  the dusk guard to +0.036 in two re-renders (round 6) and was dropped.
- **Checks:** client 517 of 517, gdlint clean, no SHADER ERROR in the audit
  or test logs; full checks PASS on 4e5a3cfe (finished 2026-12-01T16:40:42Z, precheck in
  `status/LL1.json`); owners diff clean (every changed path is inside the
  task's files).
- **M74 (D21) acked:** the slice is judged on the whole heist_play picture,
  16 of 20 with no line at 0; 3D1-LL1-light aims its rounds at the whole
  picture (lines three tones, materials, ground).
- **Watch points for 3D1-LL1-light:** world_model's `by_hour` should take
  WorldLook's sun, so both read one sun; `SUN_ROUND` makes the sun's
  azimuth the same in every realm (each keeps only its height); the porch
  floor in a house's own shadow reads dark violet. Untested headless: the
  shader's fill and low-sun terms (renders only); grass (kind 8) may be
  bent toward the up twice where `lit_from_above` also applies; the
  patches' redraw keys pieces by a string of their path.

### The resync (send-back M73), point by point
1. **Home and the realms.** Rendered before (main) and after at 12, 19 and
   23: `screen_realm.gd` (the home), `look_realms.gd` (the seven realms,
   dressed) and the heart large; pairs in `audit/shadows/home/` and
   `audit/shadows/realms/`. Two faults found and fixed on the way: the
   meadow's grass, reeds and flowers threw a speckled grit of shadow (the
   shiver, kind 8, now folds away in the shadow pass, a test in `_drift`);
   the tile patches at 3.5 cm covered the figures' 2 cm blobs in the mask's id
   pass (now 1.2 cm, `LIFT`, a test in `_patches`). One watch point: at dusk
   the well's shadow dulls the front of the house beside it (windows still
   glow); a fill on shaded fronts is 3D1-LL1-light's.
2. **Q12.** "0/1" and main's "0.971" are not the same figure: 0.971 is
   main's foot ratio, and main counts 0 of 1 shadowed too. Measured on both
   (sneak, start-12, sneak-18): the branch is darker under the house at every
   probe and counts it shadowed at noon and dusk, where main never does; at
   sneak's own hour the shadow falls right of the band the measure reads.
   Accepted as a note in the audit README, with `q12-probe.jpg`.
3. **The patches follow what stands.** `LookShadowPatches` looks over the
   statics and the view's layers four times a second (a signature of each
   piece's node, mesh, place and kind) and redraws on any change, keeping
   each piece's tiles between redraws. `_follow` places, moves and removes a
   home building and adds a piece to the statics; it failed before
   (a9c13bef). After the code review: a piece that casts no shadow (the
   home's selection ring pulses every frame while a building is chosen) is
   left out, so it no longer redraws the patches four times a second;
   `_follow` checks it and failed first.
- **The merge with main** brought `LookTests.count`, which reads
  `surface_get_array_len`; the patches' `PlaneMesh` has none, so the island
  counted 0 and the lighter level's test failed. The quad is now an
  `ArrayMesh` (160497db). The island's budget test now reads 26 draw calls,
  at its limit of 26 (the patches' one call over main's 25): any further
  island piece must fold into an existing call.
- **The home's draw calls** (a realm screen, no limit in the plan): world 76
  → 97, frame 147 → 168, shadows 3,459 → 7,310 triangles. For the phone trial
  and 3D1-LL1-light.
- **Code review** (requesting-code-review, before the hand-off): ready. Its
  Important point (the pulsing ring) is fixed at efd9e4e4. Two minor points
  left for 3D1-LL1-light: the signature does not hold the statics' own place
  (nothing moves the statics today), and the home's stand-in workers and
  plan isles, two levels under a layer, get no patch.
- **Score after the resync** (lines 2, 3, 6): the home 1, 2, 1 (about 13 of
  20, "below"); main 1, 0, 1 (about 7).

### Why the sun's shadow map did not show (the card's question)
1. **The shadow reach fell short of the camera (the main cause).** The sun's
   `directional_shadow_max_distance` was 48 m, measured from the camera; the
   perspective heist camera stands about 74 m from the ground it looks at, so
   every shadow lay past the reach and was never drawn. Now four splits, a
   reach of 120 m and `fade_start` 0.93 (a test computes the farthest ground
   the camera shows at every heist zoom and checks the reach covers it).
2. **The sun stood near the camera's back**, so each shadow hid behind its own
   caster. It now stands at least 60 degrees round from the camera's back in
   every realm at every hour (tested over 7 realms × 24 hours). The moon is
   forced to the sun's side too.
3. **The sun is a small share of the light beside the sky's fill**, so taking
   the sun away darkened a face by about a tenth and read as nothing. The toon
   light now also takes back part of the fill in a cast shadow, toward violet
   (`shadow_depth` in `toon_light.gdshaderinc`), eased at a low sun and a dim
   light so dusk and night stay readable.
4. **Figures cast nothing:** `creature_model.gd` turned the figure mesh's
   shadow off (one line changed, grant LL1-R2).

### Rounds (all in docs/art/3d-quality/audit/shadows/, same settings each round)
- r0: main at 3e2efd70 (before). r1: reach, splits, sun's side, figures cast:
  faint. r2: `shadow_depth` 1.4: clear, too dark at dusk. r3: eased at a low
  sun. r4: the ground patches (one MultiMesh), stronger easing: dusk lost.
  r5: easing set back. r6 (after the blind review): smoke, sparks and drops
  cast no shadow (`kit_anim.gdshaderinc`, in the shadow pass), `shadow_depth`
  1.0, cooler tint, shadow blur 2.4: lighter, softer, violet.

### Budget (default play zoom; limits 150 draw calls, 60,000 mesh triangles)
- Heist draw calls 70 → 91; frame 120 → 141 (140 at vault); triangles in the
  shadow passes 0 → 65,256; mesh triangles 56,480 → 56,532 (sneak), 56,952
  at most (start). The mask figures get no worse (README, "Mask figures").

### Score (sheet lines 2, 3 and 6, scaled to 20)
- My score of r6: three tones 1, grounding 1, accent 1 = 3 of 6 → **10 of 20,
  "below"** (main: about 7, "far below").
- The blind verifier on r5 (subagent, at the same settings, pairs shuffled):
  picked the after picture in 5 of 5 pairs, a large gain in four and clear at
  night; scored after 1/1/1 (10 of 20). Its two worst flaws (shadows too dark,
  warm and crisp; a loose blob under the chimney smoke) are fixed in r6.
- **What is missing for a 2:** soft violet shadows with a contact patch on
  every side of each object (the patches sit under the tile, not hugging
  each piece); lamp and window glow that lifts the shadow round it (3D1-LL1-life);
  three clear tones on trees, bushes, rocks and figures (3D1-LL1-light); an
  accent and value step between the objects and the ground (with the ground
  task).

### Notes for the review
- `client/tests/shots/` was used for every picture (3D1-M1-audit-set had not
  merged; `screen_heist.gd` through `tools/render/shoot.sh`).
- `run.gd`: one line added (grant LL1-R1), and one blank line removed to stay
  at gdlint's 1000-line limit.
- `shadow_depth` reaches every view that uses the toon light: the stage's
  figure now throws a shadow on its plinth; the universe views do not change.
- Glass and water darken in a cast shadow like any lit face.
- A guard's sash and lantern (`creature_gear.gd`, not owned) still cast no
  shadow; the figure's body does. The shadow test leaves the hung gear out
  (the lantern's glow quad must never cast). Making the sash and lantern
  cast is a one-line follow-up for that file's owner.
- The checks at 9a49a086 failed one line (the figure check read the
  stand-ins only, while the full run draws character models); the check now
  walks each figure under `Rig/Figure`, models and stand-ins alike.
- `_depth` and `_drift` read shader text (headless renders draw no shadow
  map); the other checks read the scene.
- The broken roof chimney and flagpole pieces seen in some frames come from
  `building_kit.gd`, which LL1 does not own.
- With the camera turned (`world_view` turns=3) the sun can stand behind the
  camera again: request LL1-R4, default handled in 3D1-LL1-light.
- Requests LL1-R3 and LL1-R4 were answered by the lead in cycle 226 with
  their defaults (patches stay in world_look.gd; the sun's side follows the
  camera's turn in 3D1-LL1-light).

## Tried and failed
- `blend_mul` for the ground patches: under the Compatibility renderer it drew
  nothing; the patches use `blend_mix` with a dark colour.
- Grass tufts round each patch's rim: noisy at play size, dropped.
- Easing the cast term strongly at a low or dim light (r4): dusk's shadows all
  but vanished.
- A low `fade_start`: the far ground's shadows faded before the frame's edge.
- `shadow_depth` 1.4 with a warm tint: too dark, warm and crisp (the verifier).
- Resync 3: lifting the shadowed step 0.45 and then 0.6 of the way back at a
  low sun: the dusk guard's own shade and the box's patch behind him still
  sank toward the ground's gray (Q3 +0.043, then +0.038 against main).
- Resync 3: easing only the figure's own shadow (`creature_look.gdshaderinc`)
  did not move the dusk guard's Q3: the shade that counted was the world's,
  under his lantern's clear halo (`creature_gear.gd`, not owned); the cast
  take-back eased to an eighth at a low sun did.
- Resync 3: a width gate so thin posts (lamps) get no tile patch: trunks
  (0.18 m) and lamp bases (0.08 to 0.14 m) are too close for a safe cut; the
  lamp's pool is left to 3D1-LL1-life's glow, which lifts the shade round it.
- Resync 4, round 3: the vault's patch core alone (`MODEL_CORE`) at a full
  shade left a dark ring round the dome, read as a halo; one soft band at
  0.74 replaced it.
- Resync 4, round 4: easing the round discs under a low sun to 0.72
  (`SPOT_LOW`) put the dusk guard's Q3 at 0.325 against main 0.296; the
  discs draw down without it.
- Resync 4, round 5: cutting the moon's take-back to 0.3 and lifting its
  shadowed step 0.65 of the way back: Verdant at 23's tree shadows read too
  faint and lost the blind pick; 0.5 and 0.45 kept.
- Resync 4, round 5: the thrown strip behind the vault at alpha 0.8 read as
  a blob; round 6's even alpha 0.25 read as a smudge; round 7's band with a
  fade (core 0.92, width 0.6 of the dome) kept a shape.
- Resync 4, round 7: changing the strip's core and width alone made no
  visible change at play size.
- Resync 4, round 8: easing the figure's own shadow to 0.95 at dusk did not
  move the guard's Q3 (0.3295); reverted. The halo over him drawn
  premultiplied, so part of its light is added (round 9), did (0.3055).
