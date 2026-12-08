# Vault, round 15

No new pictures of the vault alone: its model, size and bake are round 14's (D29). This round changes how the crew's rings draw beside it. The pictures are the final audit set, `../../final/after/` (main `f5741a17` merged in), against `../../final/before/` (main).

## What changed (the rings' show-through, WM1-R14)

- At D29's size the vault stands in front of the selected crew member in every heist picture, and the ring under that figure was about half hidden. The card asks for markers by a building to stay at least 80% visible.
- `client/world/world_model.gd`: `WorldModel.show_through(m)` gives a marker's material a second pass. That pass:
  - is unshaded, with alpha and vertex colour;
  - draws only where the depth test fails (inverted), and writes no depth;
  - reads the stencil and draws only where it equals `WorldModel.STENCIL_REF`.
- `client/world/world_model.gdshader`: every sculpted body writes that stencil value (`stencil_mode write, compare_always, 1;`). So a ring shows through a sculpted building and never through a figure. Without the stencil (the first try, `after4`), the ring showed through the figures' own bodies: a rainbow ring on the caught Carrier and Q3 regressions.
- `client/world/world_view.gd`, line 216: the rings' material is `WorldModel.show_through(clear_material(0.85))`. This is the one line WM1-R14 asks for.
- Test: `_rings_show_through()` in `client/tests/world_model_tests.gd` checks the second pass and the stencil on both sides. It failed before the fix ("stencil [0, 0, 0, 1]") and passes after.

## Measures

- c0's ring, just behind the vault (heist_play), goes from 0.55 to 0.97 seen.
- `tools/render/audit.py compare` of the final set against main lists only budget lines and one improvement: heist_dusk's Q3 c2 is 0.143 on the branch against 0.179 on main (lower is better). There is no Q3 regression. Q4 and Q11 are as in round 14.
- Budgets: the second pass costs 1 draw on every picture and 152 (home, builder) to 456 (heist) mesh triangles over round 14's final set. See the budgets table in `docs/progress/WM1.md`; the stated exception is WM1-R12.

## Still missing

- The vault hides about half of the selected Scout's body in every heist picture (the head and the ring stay visible). D29 sets the size, so it is reported, not changed.
