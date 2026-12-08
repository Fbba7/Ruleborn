# Buildings, round 16: the kit's dress kept round the sculpted buildings

There are no new models this round. Round 14's nine sculpted buildings and the vault's size (D29) stay as they were. This round restores the small things the building kit used to set round a building. The pictures are the final audit set, `../../final/after/` (branch `04663d8b`, main `f5741a17` merged in), against `../../final/before/` (main).

## What changed

- **The defect.** When `WorldModel.take` handed a building to its sculpted model, `BuildingKit.build` returned before its dress. So the hearth lost its lamp post and chimney smoke, and buildings of level 3 and up lost their roof flag. Main has all three.
- **The fix.**
  - `client/world/building_kit.gd`: `build` now calls `_dress_model(...)` for a sculpted building. It sets the lamp post (`_lamp()`, split out of `_dress`), the hearth's smoke, and from level 3 the roof flag.
  - **Smoke and flag heights.** They stand on the model's own surface, from `WorldModel.height_at(kind, x, z, reach)` in `client/world/world_model.gd`. That function returns the top of the FULL body's faces over a point (and over a ring `reach` round it), in kit units. The heights come from the model, so the smoke stays on the chimney and the flag on the ridge, with no fixed guess.
- **The test.** `_dress_kept()` in `client/tests/world_model_tests.gd` builds the hearth and the storehouse at levels 1 and 3 with their models. It checks the lamp, the smoke (on the hearth only) and the flag (from level 3), and that the smoke sits on the chimney top (2.29 units). It failed before the fix, because the dress was missing, and passes after.

## Measures (`tools/render/audit.py compare`, final set against main)

- **Q3.**
  - Only one line moves past the tolerance (0.03): heist_close c2, the Carrier, at 0.164 against main's 0.091.
  - The Carrier itself is unchanged. Its solo render differs from the round before by 9 pixels, and its height and Q11 are the same.
  - What changed is the drifting light specks (`look_spark.gdshader`, moved by `TIME` and each speck's seed). They land in a different place in each build. `c2_specks.jpg` shows the same crop on main, on the branch before this fix and after it: the speck sits left of the Carrier on main, on its face before the fix, and to its right after.
  - The cause is not proven, but nothing of the models touches the figure or the ground under it.
  - Every other Q3 line is within the tolerance, and most are lower (better) than main: heist_play c0 0.122 against 0.139, builder g0 0.160 against 0.174.
- **Heights and Q11:** identical to main in every picture.
- **Budgets** (mesh triangles, view draw calls, frame draws; branch against main):
  - heist_play: 58,580 / 57,130, 95 / 90, 148 / 143.
  - heist_world: 58,270 / 56,820, 94 / 89, 103 / 98.
  - heist_close: 52,096 / 52,018, 82 / 81, 91 / 90.
  - heist_dusk: 58,366 / 56,868, 94 / 89, 103 / 98.
  - realm_home: 25,669 / 23,902, 104 / 93, 175 / 164.
  - builder: 31,194 / 28,089, 101 / 88, 178 / 165.
  - The dress adds about 170 to 260 triangles over round 15's set and no draw calls to the heist pictures. WM1-R12 is the stated exception for the draws.

## Blind comparison

A fresh scorer saw the eight pairs in shuffled order, with no labels and no notes. It rated the branch better in all six pictures that differ:

- clear gain: heist_play, heist_world, heist_close and builder;
- slight to clear: heist_dusk;
- slight: realm_home;
- the same: universe_map and character, which are identical.

`docs/progress/WM1.md` has the table and what it found worse.

## Still missing

- The vault (D29's size) covers part of the selected crew member's body and ring in every heist picture. The ring shows through (WM1-R14). In builder the vault hides the Thorn Hedge behind it and comes near the purple guard's marker.
- The houses are darker than main's, and lose their pink roof accent at dusk and at the home screen's small size.
- The roof flag's pole reads as a thin stick at play size.
