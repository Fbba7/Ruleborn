# Star well, round 2

Preview: the kit on the left, the sculpted well on the right, at the play
camera's pitch, noon sun, heart's colours (`play.png`), and closer
(`close.png`). The heist slice has no star well, so the well is judged here.

Changes from round 1:
- The base sits on a flagstone pad (an eight-sided plinth) so its foot no
  longer sinks below the ground (test `_sculpted_kinds` had failed on a foot
  at -0.06).
- The crystal is taller, cut amber and white, on a gold collar.
- The crate is lifted onto the pad.
- The ground shadow no longer turns with the building's yaw
  (world_model_ground.gdshader, test `_shadow_turns_not`).

Measured (gray, `play.png`, each column's 75th percentile so the dark joints
drop out): the ring's wall is about 135 where it faces the sun and about 98
at its shaded right edge, a split of about 37 levels, just short of the
route's 40. The roof's top is 83 against its front 77. The pad reads 103 lit
against 82 shaded. The hearth measured in this same preview gives only 10
levels between its roof planes, against 41 in the game's own heist view, so
this preview reads lower than the game: the final check is made in the game.

Score (sheet lines 1-7): silhouette 2, read at play size 2, materials 1,
light and form 1, ground contact 2, colour 1, finish 1: 10 of 14, about 14/20.

Still missing: the ring's lit-to-shade turn (round 3), a darker thrown
shadow, the MID check.
