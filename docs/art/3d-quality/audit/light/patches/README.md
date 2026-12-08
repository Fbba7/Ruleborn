# LL1's patches that wait for 3D1-WM1-buildings

Both apply on top of a merge of main into `claude/3d-light`, once
3D1-WM1-buildings is on main. They were built and tested on a trial merge
of `claude/3d-light` with `claude/3d-world-models` (8 December 2026).

- `wm1-followup.patch`: **part of the light's
  candidate.** WM1 moved the models' tints into `world_model.gdshaderinc`,
  shared by `world_model.gdshader` and the new `world_model_batch.gdshader`.
  `WorldLook._colour_in` now reads a uniform's colour through `#include`s,
  `WorldLook._is_model` matches both model shaders, and the cards test
  checks the batch is eased (`_batch_eased`). Test first: on the trial merge
  without it, LookLightShadowsTests failed 5 checks; with it, 63 ok and the
  colour test passes.
- `r12-models-sky.patch`: **not in the candidate** (LL1-R13). LL1-R12's sky
  share for the models, taken through their AO as the figures take theirs
  (`model_sky_gain()`, the instance flag `look_lifted`). Test first: the new
  check `_models_sky` failed alone without it (code [false, false], 4 of 13
  models unmarked) and passes with it (FAILED 0); the colour test passes
  (11 PASS). It is look tuning, which this round of the task excludes, and
  it darkens WM1's houses beside main, which D38's "house no murkier at
  dusk and home" forbids. Mean gray, without R12 and then with it: the home
  pink house 91.1 then 83.8, the home vault 96.2 then 86.5, the dusk house
  71.5 then 67.9, the dusk vault 78.2 then 73.2, the close house 97.8 then
  86.5.
