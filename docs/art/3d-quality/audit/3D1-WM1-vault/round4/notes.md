# Round 4: the relief modelled (D40) and the rock foot

Renders: this branch at `c95459b2` (the relief is `222edbf0`), main
`07757ed5` merged in. Compares: `before_m131` (left) against this round
(right).

Changes since round 3 (M131, the verifier's send-back):
- **The joints are modelled** (D40): the plinth course's block joints are
  V-cuts 0.022 deep over 0.032, the drum's course and block joints 0.016,
  the skirt's joints 0.01, and ten proud voussoirs frame the door. Test
  `_vault_relief` (cut depth at least 0.015 on the front and side faces).
- **The footing is modelled** (D40): a rock skirt of boulders inside the
  vault's footprint, battered 0.3 per metre, with crevices, rising into a
  chunky stepped plinth: one square course of big bevelled blocks
  (0.34 long, bevel 0.016), corner blocks wrapping each corner. Test
  `_vault_rock_foot`.
- **The budget**: FULL caps of 2,920 triangles by part (Footing 600, Base
  1,500, Lid 520, Hoard 300; exported about 2,610 shut and 2,910 open, main's
  1,468), under D40 (4): triangles may rise within rule 6's phone
  budget; one draw per look as before.

Measures at play: ratio 1.576, lower luma 94.6.

Budget: heist_play 58,576 mesh (+1,144 on main), 90 draws; heist_close
53,464, 81; heist_dusk 58,362, 89; realm_home 25,383 (at most 25,409).

Found here: the collar over the drum's foot overhung the side, so the side
relief read 0 in the test; the collar is clipped inside the course.
