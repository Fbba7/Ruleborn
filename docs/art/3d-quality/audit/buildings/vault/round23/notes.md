# Vault, round 23: a sky rim on the side turned from the sun (0.6)

- **What changed:**
  - `client/world/world_model.gdshaderinc` gains `sky_rim`. On a face turned from the sun, the grazing edge takes a cool line of the sky's own light (`look_fill`), so the outline parts from its shadow on the grass.
  - The middle of the shade side stays as dark as `form_shade` makes it.
- **Test first:** `_sky_rim()` in `client/tests/world_model_tests.gd` failed before the change (`sky_rim -1.00`) and passed after.
- **Pictures:** `compare_play.jpg` and `compare_close.jpg`.
- **Result:** at 0.6 the rim was too faint to see. A pixel diff showed about 13 levels on the dome's right edge only.
