# Star well, round 3

Preview: as in round 2, the kit on the left and the sculpted well on the
right, at the play camera's pitch with the noon sun and the heart's colours
(`play.png`), then closer (`close.png`).

Change from round 2: the light, not the model. Round 2 left the ring's
shade side about 37 gray levels below its lit side, short of the route's
first condition (40). `client/world/world_model.gdshader` now lowers the
sun's floor on the side turned away from it (0.28 to 0.16). It also takes
back more of the sky's fill there (`form_shade` 0.8 to 0.95), so the stone
ring and the pad's turned-away faces sit a clear violet step lower. The
colour stays; it does not go gray or black. The well's paint and shape are
unchanged.

Measured with the same lit/shade mask as every building (near-vertical
faces only, lit where the face looks toward the sun and shade where it
looks away, median gray):

| Model | Round 2 split | Round 3 split |
|---|---:|---:|
| star_well | 37 | 49 |

The other sculpted models with the same light: hearth 48, storehouse 50,
garden 50, guardian_post 45, vault 69, pylon_life 84, ward_static_coil 53,
ward_lantern_glare 43. All are at least 40.

Still missing: the heist slice has no star well, so the well is judged
only in this preview and on the home screen (WM1-R8, held until WM1-R9 is
answered).
