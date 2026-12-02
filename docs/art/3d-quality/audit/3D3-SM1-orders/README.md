# 3D3-SM1-orders — proof pictures

The order preview on the heist screen (Q8). While a player holds the ground
with a crew member chosen, the screen draws where the order would take them:
the path from `route()`, safe or seen (and by which guard) from `foresee()`'s
dry run,
the noise the gait makes from `noise()`, and which guards would hear it.
The screen reads these and never works a state out.

- The preview first shows the member's own gait.
- A finger pressed on Crouch, Walk or Run, before it lets go and gives the
  order, shows that gait. A gait other than the member's own draws the path in
  an unsure tone and never marks it safe (SM1-R5).
- `foresee()` runs only when the aimed crew member, the tile it stands on, the
  target tile or the realm changes (the card's Cost line); a change of gait
  reads `noise()` alone. While the menu stays open the heist runs on: a crew
  member walking on under its last order takes one new reading a tile it
  crosses (15 tiles and 14 readings in two seconds in the check, one on the
  target tile having no path; never one a tick), one standing takes
  none, and between readings the marks are drawn again each tick from where
  the guards stand. The line starts at the crew member's feet.
- Holding a crew member opens its own menu (Stop, Drop) and aims nothing.

Every picture comes from WorldTests' island after a real landing and 30 ticks; nothing is staged.

The pictures are 540 px wide JPEGs, scaled down from the 1080×2340 renders.
`*_menu.jpg` keep the gait menu as the player sees it; the plain stills hide it
(`MENU=0`) so the marks under it show.

## The three orders

`bash tools/render/shoot.sh client/tests/stealth_orders_shots_tests.gd OUT/x.png`
with `OUT` a directory and the variables below. Each still printed what the
preview read:

| Picture | Command | Reading |
|---|---|---|
| `order_safe.jpg` | `AIM=9,11 MENU=0` | walk, path safe and sure, nobody hears |
| `order_seen.jpg` | `AIM=6,7 MENU=0` | walk, seen at (2, 8) by guard 1 |
| `order_loud.jpg` | `AIM=5,6 GAIT=2 MENU=0` | run, heard by guards 0 and 1, 34 noise tiles |

The safe path is a calm pale line; the seen path turns red from the tile the
guard first sees it, with a ring there; the loud order lays a warm yellow
noise stain strongest at its source and still strong out to its reach
(0.95 at its source, falling to 0.70 at its reach), with yellow rings on the guards that would
hear it. A stretch of path over a crystal wall (a drifting echo's
`wall_pass`) is drawn in the wall's own lilac tone.

## Stealth zones before and after their new edges

| Picture | Before (main, f4c11c04) | After (this branch) |
|---|---|---|
| Flat ground, `SEE=6,6` | `before_zones_flat.jpg` | `after_zones_flat.jpg` |
| Tall grass, `SEE=3,8` | `before_zones_hide.jpg` | `after_zones_hide.jpg` |

`bash tools/render/shoot.sh client/tests/stealth_shots_tests.gd OUT/x.png`
with `SEE`. Before, each zone ends in hard tile outlines; after, its edge is a
soft painted fall-off (`stealth_paint.gd`), so the zone reads as a pool of
sight on the ground and not as a grid. Since the verifier's send-back the mid
and far zones are stronger (tone 0.8 and 0.62 under the overlay's 0.62, from
0.66 and 0.44, and lightened 0.16 and 0.32 from 0.22 and 0.45), so the far
zone is drawn at 0.38 opacity, not 0.27 (the mid zone at 0.50, not 0.41), and still shows on the
cobble path and on lit grass (look round 4).

## Clips

- `drag_target.mp4`: the held finger dragged through 14 tiles, 2 frames a
  second (`DRAG="3,9;...;5,6"`). The preview follows the finger: seen at the
  first tile, safe from frames 01 to 07, no path at 08 and 09 (no way there),
  seen again from 10 to 13.
- `clip_state_change_realtime.mp4`: one state change at the real rate, 30
  frames a second, ticks 100 to 170 (`CLIP=1 GUARD=0 FROM=100 TO=170
  EVERY=1`, stealth_shots_tests.gd). Guard 0's meter fills and it reaches
  Alerted at about tick 156.

## Text at 200% and high contrast

`text_200_high_contrast.jpg`: `AIM=5,6 GAIT=2 TEXT=200 CONTRAST=1`. The
preview's marks are drawn in the world and do not scale with text; the HUD
and gait menu do. **Finding:** at 200% the gait menu (heist_screen.gd, not
SM1's file) runs off the left edge of the screen ("rouch" for Crouch). The
menu's layout is heist_screen.gd's and this task does not change it; it is
passed to the lead as SM1-R6.

## Rule 4 pairs and rule 5

Rule 4: the "after" of each pair is on this branch; the main picture is
`order_loud.jpg` against `before_heist_play.jpg` / `after_heist_play.jpg`,
with the zones pairs above.

Rule 5: `python3 tools/render/audit.py OUT --only
heist_play,heist_world,heist_close,heist_dusk`, on main (f4c11c04) and on this
branch after merging it. Every figure is identical in all four pictures
(Q1's clear band, Q4's head and marker visibility, Q6's one marker each). The
only line that differs is the budget: heist_play draws 56820 mesh triangles
against main's 56890 (70 fewer, from the soft zone edges). `audit.py compare`
exits 1 on that budget line alone.

| Picture | Before | After |
|---|---|---|
| Play zoom | `before_heist_play.jpg` | `after_heist_play.jpg` |
| Close | `before_heist_close.jpg` | `after_heist_close.jpg` |
| World | `before_heist_world.jpg` | `after_heist_world.jpg` |
| Dusk | `before_heist_dusk.jpg` | `after_heist_dusk.jpg` |

## Look rounds (scoring sheet line 9, Density)

Line 9: "Many made things, grouped, with the open play area still clear"
(0 to 2). The preview adds no made things to the world, so the line is scored
on whether its marks group with what they mean and leave the play area clear.

| Round | Picture | What changed | Line 9 |
|---|---|---|---|
| 1 | `round1_loud_faint.jpg` | Pale #F4D58A noise at alpha up to 0.5: on lit grass the loud order's field does not show at all, so a loud order reads like a quiet one. | 1 |
| 2 | `round2_loud_amber_crop.jpg` (a crop) | Amber #F2AE3A at alpha 0.9 falling to 0.45: the field shows but reads as a muddy brown stain over the path and house. | 1 |
| 3 | `round3_loud_final.jpg` | Warm yellow #FFD447, the same alpha, heard rings in its darker tone: the stain groups round the runner and the guards who hear, and the open grass stays clear. | 2 |
| 4 | `round4_zone_tones_crop.jpg` (a crop of heist_dusk, old tones above, new below, same code and frame) | After the verifier's send-back: the mid and far zones step up (tone 0.8 and 0.62) and the noise field falls only to 0.70 at its reach (`order_loud.jpg`). The sight pool now carries past the guard's near band onto the dusk grass, and the loud order's stain shows on lit grass, still grouped round what it means. | 2 |

Round 1 also gave the failing check that led to the fix ("a loud order's
noise field is strong at its source, so it shows on lit ground (Q8)").
Round 4 has its own failing checks first: "the far zone is drawn at 0.35
opacity or more and the mid zone at 0.45 or more" (0.27 and 0.41 before) and the noise field's middle
corner at 0.5 or more (0.37 before).
