# 3D1-LL1-light: three tones and the key light (audit)

Branch `claude/3d-light`, last against main `d37a8067` (section "Restart, cycle 294"); against main `e56abaf1` in the D28 round (earlier rounds against `92601443`). The card is in
`docs/art/3d-quality/phase1-tasks.md` (3D1-LL1-light). The pictures in each
round's folder are the audit set (`tools/render/audit.py`) and the realm
sheets: one column, rows top to bottom heart, skyfield, crystalline,
tidehold, emberreach, verdant, lanternvale, at 7, 12, 19 and 23 o'clock.

## What changed

| Change | Where | Test |
|---|---|---|
| The colour fix. On this renderer, vertex colours are not read as linear: under a white sun at energy 1, the kit shows the design hex within 6. The real error was dim light. In each realm's noon light, a fully lit top showed 0.32 (lanternvale) to 0.77 (verdant) of its design brightness. Each realm's light is now lifted toward the design's brightness and hue, by hour (`LIFT_BY_HOUR`). Dawn is set apart from dusk. | `world_look.gd`, `toon_light.gdshaderinc` | `look_light_colour_tests.gd`, a real render run by hand with `tools/render/shoot.sh` (not in CI; the headless suite cannot render). |
| Shade lifted to D26's floor, with a bounce. Grass and bush patches are cut (1c77616a). | `toon_light.gdshaderinc`, `look_shadow_patches.gd` | colour test (worst shade 0.63), `look_light_shadows_tests.gd` |
| Three soft tones on the kit and the ground; the figures keep their four steps. | `kit_toon.gdshader`, `toon_light.gdshaderinc`, `creature_look.gdshaderinc` | `look_light_shadows_tests.gd` |
| The kit keeps its ink (plan D28, M94): the assembled buildings and town houses keep their outline until each piece is replaced by its sculpted model. `realm_kit.gd:425`, `stage_town.gd:41` and `world_view.gd:324` (the heist's pylons and wards) are as on main; the no-ink trial (LL1-R5) is undone. | D28 | `world_tests.gd` is main's again (it counts kit ink). `_ink` in `look_light_cards_tests.gd` holds D28: the kit's buildings and the figures keep their ink. |
| A soft painted silhouette on the kit by day: a rim darkening, which stays at or under `DAY_EDGE` 0.85 by day and drops at least 0.15 at night. | `kit_toon.gdshader` | colour test (day edge 0.74, drop 0.20) |
| Light cards: windows and lamps glow at dusk and night in one draw call, hidden by day, only on parts that glow. | `look_light_cards.gd`, `look_light_card.gdshader` | `look_light_cards_tests.gd` (called from the shadow suite) |
| Undersides in soft shade, and a taller wall-foot shade. | `kit_toon.gdshader` | shadow suite |
| The ground ease. The meadow and the kit's ground washed out to a pale flat sheet under the lift. They now take `light_gain = lift^-1.4` (`WorldLook.GROUND_EASE`), set by `WorldLook.ease_ground` from `world_view.gd` at every hour change. It scales directional light only, and takes the same share of the sky's fill back from upward faces. | `toon_light.gdshaderinc`, `world_look.gd`, `world_view.gd` | `_ground_ease` in `look_light_cards_tests.gd`, run from the shadow suite (red first: GROUND_EASE missing) |

## The D28 round (ink kept), against main `e56abaf1`

Rendered at `4b1c457a`, with every piece of the kit inked: the buildings, the town houses, and the heist's pylons and wards (`world_view.gd:324`). An earlier render of this round, at `4e1861f1`, still drew the pylons and wards without ink; its numbers are replaced here. Pictures in `d28/`: `realms-H-pre-main-branch.jpg` (main before the shadow pass `d90d1a2` | main now | branch, at each hour) and `NAME-main-branch.jpg` for the slice (half size).

- **Budget, branch against main:** the same as main within a few triangles, except at dusk. Every picture is inside §21.3's budgets (D13), the heist far under 150 draw calls.
  - heist_play and heist_world: 84,690 triangles and 89 calls (main 84,694 and 89); heist_play's frame 155,852 and 139 (main 155,856 and 139).
  - heist_close: 76,504 and 81 (main 76,508 and 81). realm_home: 27,563 and 93 (main 27,567 and 93).
  - heist_dusk: 84,808 and 90 (main 84,742 and 89): 66 triangles and one draw call more than main, which is likely the dusk light cards (not measured apart).
  - The earlier saving against main came from the trial's uninked pieces, and D28 undid it.
- **Q1 and Q2:** the same as main on every picture (`audit.py compare` reports only the budget line and Q3).
- **Q3, worst per picture, main → branch:** heist_play 0.244 → 0.164; heist_world 0.243 → 0.166; heist_close 0.180 → 0.179; heist_dusk 0.303 → 0.254. No figure rises.
- **D24 blind picks, ink kept** (the same 28 realm-hour pairs, a fresh shuffle and fresh sides, one judge per set, told nothing of the task):

| Against | Base | Branch | Tie | Base's wins |
|---|---:|---:|---:|---|
| main before the shadow pass (`d90d1a2`, the card's baseline) | 0 | 28 | 0 | none |
| main now (`e56abaf1`) | 11 | 17 | 0 | emberreach, skyfield and tidehold at 7; heart, tidehold and verdant at 12; heart, skyfield, tidehold and verdant at 19; verdant at 23 |

  - Against the baseline, the judge's reasons were mostly the branch's shadows giving depth and its lamps and cards giving focal points. The key was checked: the branch sat on the left in 12 pairs, the judge picked left 12 times, and every pair's side matches its source.
  - Against main now, the base's wins were mostly "brighter" or "more saturated", in close calls. D24 compares against the baseline, where no realm-hour loses in this round. One judge per set: a single round, not a panel.

## Budgets and measures (round 4 against main, the audit set)

- **heist_play budget:**
  - Main: 84,694 triangles and 89 draw calls in the heist, a frame of 155,856 triangles and 139 calls.
  - Branch: 81,557 triangles and 85 calls, a frame of 149,586 and 135. The kit's outline passes are gone.
- **Q1 (band, panels) and Q2 (figure sizes):** the same as main on heist_play, heist_close, heist_dusk and heist_world.
- **Q3 (figure darkness share), worst per picture, main → branch:**
  - heist_play: 0.244 → 0.169
  - heist_close: 0.179 → 0.179
  - heist_dusk: 0.304 → 0.260
  - heist_world: 0.243 → 0.165
  - No figure rises more than 0.03.

## D24: the blind pick against main

Every round below used the same 28 pairs (7 realms × 4 hours, crops of the realm sheets) and the same judge prompt. Each round had a fresh shuffle and a fresh random left or right, so the judge was told nothing of the task.

| Scratch round | What it was | Main | Branch | Tie |
|---|---|---:|---:|---:|
| r3 | colour fix, three tones, no ink | 22 | 6 | 0 |
| r4 | light cards, undersides | 23 | 5 | 0 |
| r5 | soft silhouette, Skyfield lift | 19 | 9 | 0 |
| r6 (`round4/`, the handed-off look) | the ground ease | 22 | 6 | 0 |
| r7 (trial, reverted) | a stronger soft edge, dawn specks at a half | 23 | 5 | 0 |
| r8 (trial, reverted; `ink-trial/`) | r7 with only the kit ink restored | 9 | 18 | 1 |

- **What the judge rewarded:**
  - In r3 to r7, main's reason in nearly every pair was its outlines on buildings and props. The branch's losses were called "washed" or "hazy" next to the inked frames.
  - Without ink, the branch won Lantern Vale at every hour (it leaves the dim band). It also won Emberreach at 12, and sometimes at 19.
- **What r8 shows:**
  - Putting the ink back, two arguments and nothing else, turns 23–5 into 18–9.
  - Main's 9 remaining wins are all slight: heart at 7, 12 and 19; tidehold at 12 and 19; crystalline at 7; emberreach at 7; skyfield at 19; verdant at 19.
- **The conflict (settled by D28):** the card's no-ink rule and D24 cannot both hold. Request LL1-R7, in `docs/progress/status/LL1.json`, takes it to the lead, and through the lead to the overseer, since the choice changes the card's done-when.
  - **The answer, D28:** the ink is kept. c770d21d's two arguments are restored, and `world_tests` counts kit ink again (the D28 round above).
- `ink-trial/realms-H-main-card-ink.jpg` shows main, the handed-off look and the ink trial side by side, at each hour.

## The M101 send-back (rounds 18 to 23), against main `c7aa80a9`

Main's pictures were rendered at `c7aa80a9`; round 22's at `653a3ff9`. The pictures are in `m101/`, main on the left.

| Round | Commit | What changed | Result |
|---|---|---|---|
| 18 | `85d5e772` | The far-side take-back in `toon_light` removed (it cost the walls' saturation); Heart's lift back to 1.72 | work in progress, pushed at the stop |
| 19 | `728c9e52` | A kit top keeps the whole sky; only walls give part of it back | the kit's dark side is back (item 1) |
| 20 | `2d8edb08` | The kit's floor under a thrown shadow comes in the shade's own violet, not the sky's blue | heist_play's sunward wall no longer reads pale lavender |
| 21 | `0abd4c4f` | The see-through marks (zones, rings, the sight, blobs) take the ground's share of the lift (`WorldLook.ease_mark`) | Heart's vault zone no longer glows pink |
| 22 | `653a3ff9` | `KIT_EASE` 0.3: the kit's pieces take a little of the lift back; the realm view's town (StageTown) is eased too | kept |
| 23 | not kept | `KIT_EASE` 0.15 | lost heist_play to main; reverted |

**Boxes, main against round 22** (mean lightness, 0 to 255):

| Scene | Box | main | round 22 |
|---|---|---:|---:|
| realm_home | lit wall | 170 | 202 |
| realm_home | shade wall | 99 | 109 |
| realm_home | roof | 74 | 100 |
| realm_home | grass | 119 | 118 |
| heist_play | roof | 83 | 105 |
| heist_play | wall | 32 | 54 |
| heist_play | grass | 128 | 128 |
| heist_play | shadow | 86 | 102 |

The meadows keep main's brightness (grass 119 against 118, 128 against 128). The kit's walls and roofs keep a lit, a shade and a dark tone.

**Blind pick, round 22 against main** (two judges, fresh shuffle; key in the scratch run, not kept):

| Scene | Judge A | Judge B |
|---|---|---|
| heist_play | round 22, slight | round 22, slight |
| heist_dusk | round 22, clear | round 22, slight |
| realm_home | round 22, clear | round 22, clear |

Both judges said main's contact shadows on heist_play are firmer. Round 23 (`KIT_EASE` 0.15): heist_play went to main (slight, both judges), heist_dusk to round 23 (clear, both), and realm_home split.

**Budget (D31):** heist_dusk is 66 triangles and 1 draw call above main, inside D31's 100 and 1.

**New tests, each failing first:**
- `_tinted_floor` (`look_light_cards_tests.gd`): the kit's floor under a thrown shadow keeps the shade's hue.
- `_marks_eased`: the marks take the ground's ease, and follow the hour.
- `_ground_ease` now checks `kit_toon`'s ease as well as the ground's.
- `town_eased`, run from the shadow suite: the home's houses and trim take the kit's share at build, at 12 and at 19.

**The colour test** (`look_light_colour_tests.gd`) needs a real GPU context and SKIPs when headless. Run under `xvfb-run` at round 22, it passes all 8 lines, exit 0. Among them are the shade, the patch, the night edge, the dark side and the thrown wall. `tools/check_all.sh` does not run it (LL1-R8).

**Pictures in `m101/`:**
- `main-vs-r22-heist_play.jpg`, `main-vs-r22-heist_dusk.jpg`, `main-vs-r22-realm_home.jpg`: half size.
- `main-vs-r22-heist_play-crop.jpg`, `main-vs-r22-realm_home-crop.jpg`: the walls at full size.
- `realms-r22.jpg`: every realm at round 22.

## The M107 send-back (rounds 24 to 27), against main `eb335d09`

Main's pictures were rendered at `eb335d09` (cycle 273; its client is the client of main `e5208678`). The branch's at `6e1fd9ae`. The pictures are in `m107/`, main on the left.

| Round | Commit | What changed | For M107 |
|---|---|---|---|
| 24 | `43a9c838` | Crew and guards take back the lift with `lift^-FIGURE_EASE` (1.0) through the shader global `look_figure_gain` | (2) no white bloom on the crew and the guard in heist_close |
| 25 | `d8548dbe` | A building's ground patch keeps a contact ring at its walls: darkest at the wall, lighter 0.35 m out | (2) contact under the buildings |
| 26 | `917bb50c` | The toon rim takes back the lift with `lift^-RIM_EASE` (1.0) through `look_rim_gain`; the kit_toon comment follows D28; the cards' mesh cache checks its mesh (`_by_mesh` forget) | (2) no pink sheen on the roofs' rims; the review notes |
| 27 | `6e1fd9ae` | `KIT_EASE` 0.3 to 0.85; a wall turned from the sun keeps 0.45 of the sky (`side_sky`, was 0.6) | (2) the roofs back to main's brightness; (1) a stronger lit-against-shade split |
| — | not kept | `side_sky` 0.4 | no measurable change from 0.45; reverted |
| — | not kept | A tint ease on the sculpted models in `ease_ground` | little effect, and it reached into WM1's `world_model.gdshader`; removed |

**heist_close (M107 point 2): met.** In the blind pick both judges preferred the branch, each with "slight". They praised the vault's dome, the cleaner green ground and the warm windows, and said main's cast shadows are a little deeper. The crew and the guard have no white bloom. The roofs are main's brightness, with no pink sheen. The colour test's new `contact` line passes: a building's patch at its wall is 0.60 to 0.80 of the lit ground's gray (0.62 to 0.73), and 0.13 lighter 0.35 m beyond it.

**heist_play (M107 point 1): not met.** Both judges preferred the branch, but each said "slight", not "clear". The house-and-vault crop, in lightness (0 to 255):

| Render | Mean | p10 | p90 |
|---|---:|---:|---:|
| main | 104 | 57 | 142 |
| round 27 | 106 | 73 | 146 |

The house's shade wall reads [82, 45, 68] against main's [70, 41, 59], about 10 levels lighter. Two things hold the gain back, and neither is in this task's files:
- **D26's floor.** Every thrown shadow must stay at least 60% of the lit ground's gray. The worst is 0.62, already at the floor, and those shadows set the crop's darks (p10 73 against 57).
- **The vault's own shader.** The vault is a sculpted model (`world_model.gdshader`, WM1's file). It has no AO, so it takes the whole lifted sky, and no change here gives it a shade side. WM1's branch adds a form shade (`form_shade` 0.95), a lit floor and a metal glint to that shader. Those give the vault its split once 3D1-WM1-buildings merges.

`side_sky` below 0.45 made no measurable change: the shade wall's light is mostly the sun's bounce and the violet `lack` term, not the sky. A stronger `KIT_EASE` (0.15, round 23) had already lost heist_play to main.

**Blind pick, round 27 against main** (two judges, fresh shuffle, the pair's sides shuffled; the key is in the scratch run, not kept):

| Scene | Judge 1 | Judge 2 |
|---|---|---|
| heist_close | round 27, slight | round 27, slight |
| heist_play | round 27, slight | round 27, slight |
| heist_dusk | round 27, slight | round 27, clear |
| heist_world | round 27, slight | round 27, clear |
| realm_home | round 27, slight | round 27, slight |

**Budgets** (triangles / draw calls):

| Scene | main | round 27 |
|---|---:|---:|
| heist_close | | 76434 / 81 |
| heist_play | | 84620 / 89 |
| heist_dusk | 84672 / 89 | 84738 / 90 |
| realm_home | | 27583 / 93 |

heist_dusk is 66 triangles and 1 draw call above main, inside D31's 100 and 1.

**What M107 kept:** `wall_floor` 0.25 and `shade_floor` 0.5; the meadow's saturation; D26 (every thrown shadow at least 0.60, worst 0.62); D31.

**The colour test under `xvfb-run`, at round 27** (exit 0, 9 lines):

```
PASS colour: every patch within 16 of its design colour (worst 6)
PASS noon: every realm's lit top within 0.12 of its design brightness (worst 0.05)
PASS noon hue: every lit top's channels within 16 of the design's (worst 13)
PASS shade: every thrown shadow at least 0.60 of the lit ground's gray (worst 0.62)
PASS patch: every grounding patch at least 0.60 of the lit ground's gray (worst 0.72)
PASS contact: a building's patch at its wall 0.60 to 0.80 of the lit ground's gray (0.62 to 0.73), and 0.13 lighter 0.35 m beyond it (at least 0.08)
PASS night edge: the kit's props darken their silhouette, by day to at most 0.85 of the middle and at night by at least 0.15 more (day 0.74, drop 0.20)
PASS dark side: every realm's wall turned from the sun at most 0.70 of its lit top (worst 0.53)
PASS thrown wall: every realm's sunward wall in a thrown shadow 0.25 to 0.50 of its gray in sun (0.29 to 0.48)
```

The headless suites (`LookLightShadowsTests`, which runs `LookLightCardsTests`): 55 checks, 0 failed.

**New or changed tests, each failing first:**
- `contact` (colour test): the contact ring at a building's walls.
- `_figure_ease` and `_rim_ease` (`look_light_cards_tests.gd`): the two globals are declared, the shaders use them, and the look publishes `lift^-FIGURE_EASE` and `lift^-RIM_EASE` at 12 and 19.
- `_sky_up`: the rim regex now pins `rim_strength * min(light_gain, look_rim_gain)`, and holds `RIM_EASE` at or below `GROUND_EASE`.
- No test: the cards' `_by_mesh` cache now holds each mesh weakly and counts an entry only while its own mesh stands (a freed mesh's RID can be handed to a new one). A reused RID cannot be forced from a headless test; the change is three lines in `look_light_cards.gd`.

**Pictures in `m107/`:**
- `main-vs-m107-heist_close.jpg`, `-heist_play.jpg`, `-heist_dusk.jpg`, `-heist_world.jpg`, `-realm_home.jpg`: half size.
- `main-vs-m107-heist_play-crop.jpg`: the house and the vault at full size.
- `main-vs-m107-house-crop.jpg`: the house's foot, for the contact ring.

## Restart, cycle 294: re-rendered on main `d37a8067` (8 December 2026)

3D1-WM1-buildings is merged. The branch holds main `d37a8067` (merge `f59c1a04`), with WM1's follow-up (`patches/wm1-followup.patch`: the ease reads `world_model.gdshaderinc` and covers `world_model_batch.gdshader`). Both sides were rendered with `tools/render/audit.py` on the same main: main at `d37a8067`, the branch at `f59c1a04`. The pictures are in `restart/` (main on the left). No look was tuned in this round.

**Blind pick against main** (one judge, a fresh shuffle, sides shuffled per pair, 2x zooms; decoded afterwards):

| Shot | Pick | Size |
|---|---|---|
| heist_play | main | slight |
| heist_world | main | slight |
| heist_close | branch | slight |
| heist_dusk | main | slight |
| realm_home | branch | close to clear |

What the judge saw:
- Main has more contrast, deeper tree and rock shadows, and the pond's ripples stand out more.
- The branch is brighter and flatter. Its figures in heist_close read more cleanly, with a tighter lantern glow and no white bloom on the guard. realm_home is brighter on the branch, and its buildings stand off the ground.
- The judge called the branch's pond "pale cyan". Sampled, it is darker than main's: mean RGB 30/134/160 against 36/139/176 in heist_play. Its ripples have a little less contrast.
- Stray grounding marks show on both sides: a dark blob under the grass tufts south of the house on main, and a fine stipple on the branch.

**heist_play scores** (the judge's own, blind; the owner's calibration of 5/20 in mind):
- Both sides scored 8/20, on lines 1–10 of `reference/README.md`.
- On this task's lines (2 three tones, 3 grounding, 6 accent), each side scored 1, 1, 1: 3 of 6, which is 10/20 when scaled.

**Measures** (`audit.json`, `work/<shot>/measure.json`):

| Shot | Q12 foot ratio, main | Q12, branch | Q3 worst figure, main | Q3, branch | Draw calls, main / branch | Mesh triangles, main / branch |
|---|---|---|---:|---:|---|---|
| heist_play | 0.882 | 0.911 | 0.245 | 0.239 | 90 / 90 | 58718 / 58712 |
| heist_world | 0.885 | 0.920 | 0.243 | 0.239 | 89 / 89 | 58408 / 58402 |
| heist_close | 0.933 | 0.942 | 0.182 | 0.173 | 81 / 81 | 53606 / 53600 |
| heist_dusk | 0.899 | 0.908 | 0.302 | 0.283 | 89 / 90 | 58504 / 58504 |
| realm_home | 0.862, 1.021, 0.975, 1.116 | 0.767, 1.015, 0.757, 1.049 | no figures | no figures | 95 / 95 | 23885 / 23877 |

- **heist_dusk's extra draw call is the light cards.** They are this task's dusk and night windows and lamps: one MultiMesh, hidden by day, inside D31.
- **The mask pass counts the cards as ground** (`tools/render/mask_pass.gd` classes anything under `statics` as ground). That is why figure c0 shows 750 pixels at dusk on the branch against 2291 on main: its solo mask is the same 2830 pixels on both sides, and in the beauty pass c0 looks the same on both sides. It is a measuring artifact in a file outside this task. LL1-R14 asks for it; its default is to leave it.
- **R17, realm_home's feet:**
  - On main, none of realm_home's four buildings is shadowed (Q12 under 0.85).
  - On the branch, two are (0.767 and 0.757), because the models' tint ease darkens their feet. `MODEL_UNDER` is left at 1.05: widening it would be a look change, so any more is left for 3D1-LL1-life.

## M118: M109's three defects, against main `2ca4e6d3`

Main's pictures were rendered at `2ca4e6d3` (cycle 281). The branch's final pictures were rendered at `4e1e6d68`. The pictures are in `m118/`, with main on the left, or on top. No look was tuned: each change makes a piece that took no share of the lift take the share that its kind already takes.

| Commit | What changed | For M109 |
|---|---|---|
| `bb1cf4a0` | `ease_ground` gives the grounding patches (`look_shadow_patches.gd`, a shader built in code) the ground's `light_gain` and `sky_up`. The colour test's `_shade_at` eases its ground too | (1) no halo at the house walls |
| `e2e521a4` | The figures take back the clipped sky through `AO = figure_sky_gain()` (global `look_figure_sky_gain`), only in the lifted world | (2) no white bloom on the figures in heist_close |
| `d664ad54` | `ease_ground` treats `water.gdshader` as ground (material parameters only; the shader is not edited) | (3) no pale diamond on the pond |
| `4e1e6d68` | `ease_ground` scales `world_model.gdshader`'s three sun tints by `lift^-MODEL_EASE` (1.0), in linear light, from the shader's own defaults | the sculpted props and the vault, a fourth piece that took no ease |

**Blind pick against main** (one judge per round, fresh shuffle, the pair's sides shuffled):

| Shot | Before `4e1e6d68` | After it |
|---|---|---|
| heist_play | main, clear | main, slight |
| heist_close | main, clear | branch, slight |
| heist_world | main, clear | main, slight |

Before `4e1e6d68`, the Heart's canopies blew to white and its rocks glowed pale. After it, the judge still preferred main's rocks and its deeper cast shadows, and preferred the branch's water. Two things are left, and neither is in this task's files:
- **The models' sky share.** The renderer's ambient still reaches `world_model.gdshader` at the whole lift, because the shader writes no `AO`. LL1-R12 asks for two lines in WM1's file.
- **D26's floor.** It holds the cast shadows at 0.60 or more of the lit ground's gray (LL1-R11).

**Budgets** (triangles / draw calls):

| Scene | main `2ca4e6d3` | branch `4e1e6d68` |
|---|---:|---:|
| heist_close | 78076 / 82 | 78072 / 82 |
| heist_play | 86572 / 91 | 86568 / 91 |
| heist_world | 86262 / 90 | 86258 / 90 |
| heist_dusk | 86310 / 90 | 86376 / 91 |
| realm_home | 25409 / 95 | 25405 / 95 |

heist_dusk is 66 triangles and 1 draw call above main. That is inside D31's limit of 100 triangles and 1 draw call.

**The colour test under `xvfb-run`, at `4e1e6d68`** (exit 0, 11 lines):

```
PASS colour: every patch within 16 of its design colour (worst 6)
PASS noon: every realm's lit top within 0.12 of its design brightness (worst 0.05)
PASS noon hue: every lit top's channels within 16 of the design's (worst 13)
PASS shade: every thrown shadow at least 0.60 of the lit ground's gray (worst 0.62)
PASS patch: every grounding patch at least 0.60 of the lit ground's gray (worst 0.72)
PASS contact: a building's patch at its wall 0.60 to 0.80 of the lit ground's gray (0.62 to 0.73), and 0.13 lighter 0.35 m beyond it (at least 0.08)
PASS halo: with the ground eased, every building's patch at its wall at most 1.00 of the lit ground's gray (worst 0.96)
PASS night edge: the kit's props darken their silhouette, by day to at most 0.85 of the middle and at night by at least 0.15 more (day 0.74, drop 0.20)
PASS dark side: every realm's wall turned from the sun at most 0.70 of its lit top (worst 0.53)
PASS thrown wall: every realm's sunward wall in a thrown shadow 0.25 to 0.50 of its gray in sun (0.29 to 0.48)
PASS figures: only a flagged figure takes the gain, on its sun before the dusk boost (worst off 0.019, at most 0.03)
```

`halo` failed before `bb1cf4a0`: the worst wall was 2.00. The `figures` shade case (sun 0, sky 0.40) was off by 0.141 before `e2e521a4`, and is off by 0.019 now.

**New tests, each failing first:**
- In the colour test: `halo`, and the shade case of `figures`.
- In `look_light_cards_tests.gd`:
  - the patches check;
  - `look_figure_sky_gain`'s checks;
  - `_water_eased`;
  - `_models_eased`.

**Pictures in `m118/`:**
- `main-vs-m118-heist_play.jpg`, `-heist_close.jpg`, `-heist_world.jpg`, `-heist_dusk.jpg` and `-realm_home.jpg`: half size.
- `main-vs-m118-house-vault-crop.jpg`: the house and the vault in heist_play, at full size (M109 point 1).
- `main-over-m118-rocks-heist_play.jpg`: the Heart's rocks and canopies, with main on top.
- `figures-main-before-after-heist_close.jpg`: the crew and the guard, shown as main, the branch before `e2e521a4` and the branch after it (M109 point 2).
- `pond-main-before-after-heist_world.jpg`: the pond, shown as main, the branch before `d664ad54` and the branch after it (M109 point 3).
  - After the fix, a faint square still shows round the pond's bank, as it does on main. That square is the ground under the bank, not the water.

## M118 after the rebase, against main `552905b2f` (3D1-WM1-buildings merged)

3D1-WM1-buildings merged at `fb8e52d6b`. That merge is the candidate `e8893989` plus docs only. I merged main `552905b2f` into the light (`bc4836179`). The merge kept these:
- `wm1-followup.patch` (`e16e1626d`);
- the stage_town.gd resolution, which eases the town's ground and then rebatches;
- a one-line wrap of the colour test's `halo` print (`2e33c1102`), for gdlint.

LL1-R12's patch stays out (LL1-R13). The code tree of the final branch equals `2e33c1102`'s.

The pictures were rendered with `tools/render/audit.py`, main at `e8893989` (the same code as `552905b2f`) and the branch at `e16e1626d` (the same code, without that print wrap). They are in `m118-rebased/`, with main on the left:
- `main-vs-branch-heist_play.jpg`, `-heist_close.jpg`, `-heist_world.jpg`, `-heist_dusk.jpg` and `-realm_home.jpg`, at half size.
- `pond-dusk-oldmain-main-trial-branch.jpg`: the pond in heist_dusk at 2×, in four builds, from left to right:
  - old main `2ca4e6d3`;
  - main;
  - the trial merge without R12 (`5de777c0`);
  - the branch.

**Blind picks against main.** Two judges ran, each on a fresh shuffle with the sides shuffled:

| Shot | First pick (5 shots) | Second pick (3 heist shots) |
|---|---|---|
| heist_play | main, slight | branch, slight |
| heist_close | main, slight | main, slight |
| heist_world | even | — |
| heist_dusk | main, slight | branch, slight |
| realm_home | branch, slight | — |

- **heist_play and heist_dusk** split one pick each way, at "slight". I read that as a tie within the judges' noise.
- **heist_close** went to main twice, at "slight". The judge read the branch's ponds as paler cyan and the top tree's crown as paler.
- **Neither judge saw a defect of M109's kinds on the branch:** no pale ring at a building's foot, no white bloom on a figure, no pale diamond on a pond.
- **The pale yellow disc at the house's front corner in heist_close** is the door lamp's light pool. It is in both builds.

**The pond (M109, 3).** In the 2× crop there is no diamond on the branch's water.
- The pale diagonal band at its top left is the water shader's own sky streak. It is also on main.
- The branch's water is teal where main's is blue. That is the light task's colour fix and ease, which main does not have yet: the trial merge `5de777c0` shows the same teal. It is not a change of this round.

**Mean gray, heist_play:** main 89.2, branch 89.4.

**Budgets** (triangles / draw calls):

| Scene | main `552905b2f` | branch |
|---|---:|---:|
| heist_play | 83993 / 90 | 83987 / 90 |
| heist_world | 83683 / 89 | 83677 / 89 |
| heist_close | 75497 / 81 | 75491 / 81 |
| heist_dusk | 83779 / 89 | 83779 / 90 |
| realm_home | 25639 / 95 | 25631 / 95 |

heist_dusk is 1 draw call above main, inside D31's limit of 100 triangles and 1 draw call.

## Code review of the M118 answer (before the handoff)

A review of `git diff 585d8657..1ce5e9b3 -- client/` (requesting-code-review) returned "with fixes": two blocking points and three minor ones. Both blocking points are fixed in the commit after `1ce5e9b3`, each with a test that failed first.

- **Fixed: the vault took no ease when the heist built its realm (I1).** `_build_statics` eased its pieces before it added the vault, the ground's pieces and the skiff. `show_replay` does not change the hour, so the live heist's vault kept the whole lift until the next change of hour. The renders and the earlier tests called `set_sky_hour` after the build, which hid it. Two changes:
  - `_build_statics` now eases once every piece is in.
  - WorldLook eases a sculpted model that joins its world later (`node_added`, as `_mark_figure` does for figures). This also covers the town's placed buildings and the ground's pieces, without editing WM1's files.
  - **Test:** `_models_eased_at_build` moves the look's hour without the easing pass, rebuilds the realm from the same replay, and reads the vault's tints with no `set_sky_hour`. On `1ce5e9b3` they were unset.
- **Fixed: the test read its expected colours through the code it tests (I2), and that hid a fault.** `shader_colour` asked the rendering server for the shader's defaults. The headless tests' renderer gives none, so it read white, and the ease wrote grey tints there. The old test computed white × gain on both sides and passed. Now:
  - `shader_colour` reads the default from the shader's code, once per shader and uniform. It takes `vec3` or `vec4` and warns when the uniform is missing (minor point M1).
  - The cards tests hard-code `world_model.gdshader`'s three tints, and check that WorldLook reads the same three.
  - **Test:** on `1ce5e9b3`, headless, the reader returned white and the tints came back 0.787 grey. FAIL.
- **Not done: base tints stored on each material (M2).** No code sets these tints on a world model's material, so the shader's own colours are the base. A later task that sets them per material should store its base first.
- **Left as LL1-R12: the models' sky share (M3).** It needs two lines in WM1's shader.

## Notes for the verifier and later tasks

- The `toon_light` changes also reach the universe map and the water, which include it.
- Heart's dawn warm weight is 0.76.
- The light cards cache their parts and re-hash when the statics follow the hour.
- The card shader divides by a fade width. A zero width would give NaN; none is set to zero today.
- D26's shade floor is in 1c77616a.
- heist_play guard g1's Q3 was 0.186 against main's 0.138 in an early round; in round 4 it is 0.130.
- The ground ease applies only to directional lights. Lamps and cards light the ground in full.
- The kit's ease (`KIT_EASE` 0.85 since M107; 0.3 at round 22) also applies only to directional lights. `set_sky_hour` eases the whole world, StageTown eases itself when built, and the look's hour loop eases its islands. A new layer of kit pieces built outside these takes the whole lift until the next hour.
- The "no black under the moon" test pins the line `DIFFUSE_LIGHT += max(given - taken, least)`. The ease is a separate subtraction after it, so the test is unchanged.
- Rounds 1 to 3 in this folder are the earlier pictures of this task (light cards; undersides).

## Code review before the handoff

A review of `git diff 92601443..HEAD -- client/` found these. What was fixed has a test that failed first.

- **Fixed: every island on a look follows the hour.** StagePlan's outer isles share the view's look, and each `island()` call used to replace the look's light cards, so only the last island's cards followed the hour, and the outer meadows kept the whole lift. The look now keeps every island it built: at each hour it sets each one's cards and eases each one's ground. The ease runs only while the look's world is drawn, so the universe's close-ups, which only borrow a look to build, are left alone. Test: `_second_isle` in `look_light_cards_tests.gd`, run from the shadow suite.
- **Fixed: the soft-tone test holds the shader to its tones,** and checks that the kit ground and the look ground include the toon light. The cards test no longer crashes when nothing glows at 23.
- **Fixed: the look's list of see-through marks stays small within an hour.** `ease_mark` keeps a weak reference to each clear mark (a shock's ring, a blob) so the hour can reach it, and dropped marks were only cleared at a change of hour, so a long heist grew the list by one entry per event. `ease_mark` now drops the dead entries once the list holds `MARKS_SLACK` (64). Test: `_marks_bounded` in `look_light_cards_tests.gd` (it made 500 marks and held 510 entries before the fix).
- **Left as is, for the verifier:**
  - The ground ease takes back `(1 - light_gain) × look_fill` from upward faces. `look_fill` is the declared fill (`light[3] × lift`), and the hemisphere sky lights at `0.4 × lift`, so the take-back is about 60% of the sky by day (75% at night). The rounds were judged with it as it is. Matching it exactly would change every picture, so it waits for a later light task.
  - The take-back sits in `light()`, so it would run once per directional light. Only the realm views call `ease_ground`, and they have one sun. A scene with two suns (`stage_hero`) would need it moved before it is eased.
  - The light cards poll every 0.25 s while it is night, to catch new buildings. A bare island at night polls with nothing to draw. The static mesh cache is cleared at each island.
  - `kit_toon`'s underside uses `MODEL_MATRIX * NORMAL`, which is right under the kit's uniform scale. Its rim darkening reads the up-normal that grass and reeds are given, so tufts darken a little toward the far edge at night. Neither showed in the rounds' pictures.
  - `world_tests` is main's again (D28): the kit carries ink, and the LL1-R6 carve-out is gone.

## Code review of the M107 answer (before the handoff)

A review of `git diff 52ea9929..6e1fd9ae -- client/` (requesting-code-review) found two blocking points and five minor ones. Both blocking points are fixed in `585d8657`, and the colour test's new `figures` line failed on `1a8d7da7` before the fix.

- **Fixed: the figures' gain reached studio portraits and busts.** `look_figure_gain` is a global, so it also dimmed creatures drawn in their own SubViewport with their own lights (Portrait, StageHero, CreatureBust), and `Portrait._cache` kept a dim portrait for the rest of the session. The creature include now has `instance uniform float look_lifted = 0.0`, and `figure_gain()` returns `mix(1.0, look_figure_gain, look_lifted)`. WorldLook sets `look_lifted` to 1 on each drawn piece of a `CreatureModel` that stands in its own world's viewport, and on pieces added later (`node_added`), and stops listening when it takes its fill back. A figure inside a SubViewport under the world, or outside the world, keeps 0.
- **Fixed: the dusk eye boost read the lifted sun.** The boost `clamp(pow(day_sun / sun_l, 0.5), 1, 1.7)` was worked out before the gain, so a lifted figure at dusk landed at `lift^-0.5` of main. The sun is now scaled by `figure_gain()` before `sun_l` is read, and the later gain factors on the diffuse and the two speculars are gone.
- **Rejected: "the live crew and guards are toon actors".** In the game the heist's figures come from `Cast.figure`, which builds `CreatureModel`s (`app.gd`), as the screenshot scripts do. The gain reaches the figures players see.
- **Left for the verifier (minor):**
  - The kit ease subtracts `(1 - g) × max(given - taken, least)`; under a thrown shadow only the `least` share is taken back, so a lit face loses more than a shaded one. At `KIT_EASE` 0.85 the colour test's `dark side` (worst 0.53) and `thrown wall` (0.29 to 0.48) lines still hold the split.
  - `min(light_gain, look_rim_gain)` reaches every `toon_light` includer (water, toon props, law effects, the universe map), not only the kit. The gain is 1 whenever no lifted look is in the tree.
  - The contact ring takes the building tile's ground colour out to about 1.1 m, so where the next tile's ground differs a faint halo of the building tile's colour can show; the ring is round, so tile corners get a little less contact.
  - `OCCLUSION` went from 0.06 to 0.03, which halves the contact under the sculpted models' footprints (the ring under the assembled buildings is the new contact).
  - The `_figure_ease` and `_rim_ease` cards tests read source text and published values. The colour test's new `figures` line renders the figure and checks the light it takes; `_figure_flag` checks which figures are flagged.

**The figures check, colour test under `xvfb-run` at `585d8657`** (all 10 lines PASS, exit 0):

```
  sun 1.00: main 0.390, a studio figure under the gain off by 0.012, a lifted figure off by 0.011
  sun 0.15: main 0.229, a studio figure under the gain off by 0.001, a lifted figure off by 0.002
PASS figures: only a flagged figure takes the gain, on its sun before the dusk boost (worst off 0.012, at most 0.03)
```

Before the fix (`1a8d7da7`): at sun 1.00 the studio figure was off by 0.240 and the lifted one by 0.012; at sun 0.15, 0.187 and 0.080. FAIL.

The pictures of round 27 stand: a lifted figure at noon moves by about 1% (the check above), and the studio figures are not in the audit set.
