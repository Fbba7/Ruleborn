# 3D1-LL1-shadows: render, look, revise

The heist's sun shadows (finish target F1: every building, tree and figure
casts a visible shadow at the play camera). Every picture here comes from
`client/tests/shots/screen_heist.gd` through `tools/render/shoot.sh`, at
1080 × 2340, the heist realm and island replay, the default play camera:
3D1-M1-audit-set had not merged, so its audit set was not available. The
home and the seven realms, at noon, dusk and night, are in "Home and the
realms" below (the verifier's send-back, point 1).

| Picture | Settings |
|---|---|
| `sneak.jpg` | `MOMENT=sneak`, the shot's own hour |
| `start_12.jpg` | `MOMENT=start HOUR=12` |
| `vault_12.jpg` | `MOMENT=vault HOUR=12` |
| `sneak_18.jpg` | `MOMENT=sneak HOUR=18` (dusk) |
| `sneak_22.jpg` | `MOMENT=sneak HOUR=22` (night, moon) |

## Rounds

| Folder | Code | What it showed |
|---|---|---|
| `r0-main/` | main at 3e2efd70 (before) | No cast shadow anywhere: the sun's 48 m shadow reach stops short of the camera, which stands about 74 m from the ground it looks at, so every shadow lay past the reach; the sun also stood near the camera's back, and figures cast nothing. Only the contact discs ground the figures. |
| `r1-no-depth/` | four splits, reach 120 m, the sun moved off the camera's back, figures cast | Shadows exist but read as a faint tint: the sun is a small share of the light beside the sky's fill. |
| `r2-fix/` | r1 plus `shadow_depth` 1.4 in `toon_light.gdshaderinc` | Shadows clear at every moment and hour, moon shadows at night, no acne. At dusk the long shadows were very dark and covered much of the frame. |
| `r3-eased/` | r2 with the cast term eased to two thirds as the sun nears the horizon | Dusk keeps its long shadows but lighter, so the ground and figures in them stay readable; noon and night barely change. |
| `r4-patches/` | r3 plus a soft dark patch under every standing tile (one MultiMesh), and the cast term eased further at a low or dim light | The patches ground the house, fence, hedges and markers; but the extra easing nearly wiped the dusk shadows. |
| `r5-tuned/` | r4 with the easing set back near r3's (two thirds at the horizon, three quarters for a dim light) | Dusk's long shadows are back beside the patches; noon and night as in r3. |
| `r6-soft/` | r5 after the blind review: smoke, sparks and drops fold away in the shadow pass (`kit_anim.gdshaderinc`); `shadow_depth` 1.0, the fill's blue taken back least (tint weight 0.9); the sun's shadow blur 2.4 | The loose blob under the chimney smoke at the vault is gone. Shadows are lighter, cooler (toward violet) and softer at the edge, and still read at every hour. |
| `home/`, `realms/` (r7) | r6, merged with main, plus the patches following what stands (a9c13bef) | The home and the seven realms, before and after, at 12, 19 and 23: trees, hedges, rocks and buildings grounded, shadows falling to the right. Two faults: grass, reeds and flower heads threw a speckled grit of shadow over the meadows; a tile's patch, 3.5 cm up, covered a figure's own blob (2 cm) in the mask's id pass. |
| `home/`, `realms/` (r8) | r7 with the shiver (kind 8) folded away in the shadow pass, and the tile patches lowered to 1.2 cm, under the blobs | The meadow's grit is gone; the figures' contact shadows read again (Q12 at start-12 back to 5/5, as main). The pictures in `home/` and `realms/` are this round. The final state. |

`crop-dusk-r0-r2-r3.jpg` and `crop-noon-r0-r2-r3.jpg` show the same crop
(the house, tree, hedges and the crew) from r0, r2 and r3, left to right;
`crop-{dusk,noon,night}-r0-r3-r5.jpg` show it from r0, r3 and r5;
`crop-{sneak,dusk}-r5-r6.jpg` show it from r5 and r6.

Other views that use the toon light were rendered before and after
(`universe_home`, `universe_zoom`, `screen_stage`): the stage's figure now
throws a shadow on its plinth, darker beneath but not black; the universe
views do not change (their sun casts only at the close zoom).

The signpost lantern swings, so it differs between any two runs, main
included.

## Budget

| | heist draw calls | frame draw calls | triangles in shadows | mesh triangles |
|---|---:|---:|---:|---:|
| main (r0) | 70 | 120 | 0 | 56,480 (sneak) |
| r3 | 91 | 141 | 65,688 | 56,480 (sneak), 56,900 (start), 56,680 (vault) |
| r5 | 91 | 141 (140 at vault) | 65,256 | 56,532 (sneak), 56,580 (night), 56,952 (start), 56,732 (vault) |
| r6 | 91 | 141 (140 at vault) | 65,256 | 56,532 (sneak), 56,580 (night), 56,952 (start), 56,732 (vault) |
| r8 | 91 | 141 (140 at vault) | 65,256 | 56,532 (sneak), 56,580 (night), 56,952 (start), 56,732 (vault) |

All under the limits of 150 draw calls and 60,000 mesh triangles. Measured at the default play zoom; the patches add one draw call.

The home (`screen_realm.gd`, `HOUR=12`) is a realm screen, which the plan
gives no draw-call limit: its world goes from 76 draw calls on main to 97 at
r8 (the four shadow splits drawing the town's casters, and the patches' one
call), 3,459 to 7,310 triangles in shadows, mesh 25,015 to 25,117; the frame,
with the screen's 71 calls of panels, from 147 to 168. Noted for the phone
trial and 3D1-LL1-light.

## Mask figures (sneak), main against r3 and r5

| | main | r3 | r5 |
|---|---|---|---|
| Q1 | band 39.1%, strict 32.4%, panels 37.2% | the same | the same |
| Q3 (worst figure near the ground's gray) | 0.320 (least 0.128) | 0.282 (least 0.155) | 0.279 (least 0.126) |
| Q4 | least seen 0.082 (fail) | 0.080 (fail; the heist's markers, not light) | 0.083 (fail; the same) |
| Q5 | 4.1%, 1 of 1 buildings on one path | the same | 3.7%, 1 of 1 |
| Q6 | 13 markers on one object, covering 0.697 | the same | the same |
| Q11 | all clear, largest figure 6.2% | the same | the same |
| Q12 | figure shadows 4/5; house foot 0.971 of the ground's mean; cliffs 108.5 vs 114.1 | figure shadows 4/5; house foot 0.911; cliffs 98.1 vs 112.6 | figure shadows 4/5; buildings shadowed 0/1; cliffs 99.4 vs 112.0 |

Q12's figure count reads the contact discs of the id pass, so it does not
move. The house's cast shadow falls to its right (the sun from the
camera's left), not below its foot, so the foot ratio falls only to 0.911,
above the 0.85 the measure counts as shadowed. At r5 the measure reads 0 of
1 buildings shadowed: the thrown shadow still falls beside the house,
not where the measure looks.

## Q12 after the send-back (point 2)

The verifier read Q12 "buildings shadowed 0/1" at r5 against "0.971" on
main and took it for a loss. The two are not the same figure: 0.971 is
main's foot ratio (the 16-pixel band under the house over the ground's
mean), and a building counts as shadowed only below 0.85. Main reads 0 of 1
too. The same measure, run on main and on r8 (`mask.py`, the heist shot):

| | main ratio | main count | r8 ratio | r8 count |
|---|---:|---:|---:|---:|
| sneak, its own hour | 0.967 | 0/1 | 0.921 | 0/1 |
| start, 12:00 | 0.957 | 0/1 | 0.731 | 1/1 |
| sneak, 18:00 | 0.963 | 0/1 | 0.842 | 1/1 |

![The band Q12 reads, main and r8](q12-probe.jpg)

`q12-probe.jpg` draws the house's box (yellow) and the band Q12 reads
(magenta) on each. The branch is darker under the house at every hour, and
counts it shadowed at noon and dusk, where main never does. At sneak's own
hour the sun stands low to the camera's left, so the house's shadow falls to
its right, outside the band: the measure misses a shadow the picture shows.
Accepted as a note, not a loss: Q12's building count does not fall below
main's anywhere.

Q12's figure count is the same on both at every probe: 5 of 5 at start-12,
4 of 5 at sneak (crew member c1 stands hidden, 8 shadow pixels on both).
At r7 it read 4 of 5 at start-12: a tile's patch, drawn as ground in the id
pass, lay over c0's blob and hid it. r8 lays the patches 1.2 cm up, under
the blob's 2 cm, and a test holds it there (`_patches`: "the patches lie
under a figure's own contact shadow, not over it").

## Home and the realms (point 1)

Shots: `client/tests/shots/screen_realm.gd` (the home, the heart's
island and town, panels on) with `HOUR=12`, `19` and `23` at 540 × 1170;
`client/tests/shots/look_realms.gd` with `FEATURES=1 HOURS=12,19,23
CELL=270x480` at 810 × 3360 (the seven realms on the dressed island: trees,
hedges, a pillar, a pond, a boulder, a flower meadow, a lantern post); and
the heart alone large (`REALMS=heart HOURS=12 FEATURES=1 CELL=810x1440`, at
810 × 1440). Each picture pairs main (before, left) with r8 (after, right),
the same hour.

| Picture | What it shows |
|---|---|
| `home/home-12.jpg`, `home-19.jpg`, `home-23.jpg` | The home at noon, dusk and night |
| `realms/realms-0.jpg` | The heart, skyfield and crystalline, at 12, 19 and 23 |
| `realms/realms-1.jpg` | Tidehold, emberreach and verdant |
| `realms/realms-2.jpg` | Lanternvale |
| `realms/heart-12-big.jpg` | The heart's dressed island at noon, large |

Before, the home's buildings and the realms' trees, hedges and rocks float:
no thrown shadow, and nothing dark where they meet the ground. After, each
stands on a soft patch and throws a soft violet shadow to its right (the
sun held to the camera's left), in every realm and at every hour, the
moon's at night. Where the forced sun and the patches meet the home's
buildings: each house, the well, the vault and the fences sit on their
patch; their shadows fall right, over the paths and the grass, never
through a wall; the lamp pools keep their glow over the shadow. Nothing
reads worse but one thing to watch: at dusk the well's shadow falls across
the front of the house beside it, so that front, lit warm on main, reads
duller (its windows still glow); a fill on shaded fronts is 3D1-LL1-light's.

The flower meadow is where r7 went wrong and r8 put it right: grass, reeds
and flower heads cast a speckled dark grit on the meadow; they now fold
away in the shadow pass, as the smoke and sparks do (`kit_anim.gdshaderinc`,
a test in `_drift`).

Scored on the sheet's lines 2, 3 and 6 (`reference/README.md`), by this
builder: the home after 1, 2, 1 (about 13 of 20, "below"); before 1, 0, 1
(about 7, "far below"). Line 3 (shadow and contact) gains most; lines 2 and
6 wait for 3D1-LL1-light.

## The patches follow what stands (point 3)

The patches were laid once, after the island. They now look over what
stands four times a second (one signature of every standing piece's node,
mesh, place and kind) and redraw when anything is placed, moved, swapped or
taken away: the view's own statics and the meshes of its "Layers", where
the home's town (`StageTown`) is redrawn without the island. A piece's
tiles are kept between redraws, so a redraw reads only what changed. Still
one MultiMesh, one draw call. The test (`_follow` in
`client/tests/look_light_shadows_tests.gd`) builds a home, then places,
moves and removes a building and adds a piece to the statics, and checks the
patches each time; it failed before the change (a9c13bef). What casts no
shadow (the home's selection ring, which pulses while a building is chosen,
and the chimney smoke) is left out, so it gets no patch and its moving never
redraws them; the same test holds it (it failed before 3D1-LL1-shadows'
review fix).

## The blind review (after r5)

A reviewer, shown five before-and-after pairs in a random order, picked the
after picture in 5 of 5: a large gain in four, a clear one at night. It
scored the after picture 1, 1 and 1 on sheet lines 2, 3 and 6 (10 of 20,
"below"; the before about 7, "far below"). Its flaws: shadows too dark, warm
and crisp beside the bar's soft violet ones; a loose dark blob in the vault
shot (the chimney smoke's shadow); no contact patch on every side of an
object; no lamp glow lifting the shadow; trees, bushes, rocks and figures
short of three clear tones; and little accent and value apart from the
ground. r6 answers the first two; the rest is in the hand-off.

## Resync (send-back of 1 December 2026, 12:35Z)

The verifier sent the task back at efd9e4e4 on four points. Every picture
in `resync/` comes from `tools/render/audit.py` (its audit set, rendered at
1080 × 2340 and stored at half size) or the realm shots below, main on the
left. The four audit pictures are main at 35d62220 (with 3D1-SC1-screen,
which moved the heist and home cameras) against this branch with that main
merged in (round 8); the realm shots are main at a622ec09 against round 5.

| Picture | What it shows |
|---|---|
| `resync/heist_play.jpg`, `heist_close.jpg`, `heist_dusk.jpg` | The audit's heist shots, main and after |
| `resync/realm_home.jpg` | The audit's home shot, main and after |
| `resync/realms.jpg` | The seven realms at 12, 19 and 23 (`look_realms.gd`, `FEATURES=1`), main and after |
| `resync/ember-19.jpg` | Emberreach at 19, large (`REALMS=emberreach HOURS=19 CELL=540x960`): main, the sent-back efd9e4e4, after |

### Point 1: the checks on today's main (the Vault)

On today's main the Vault is WM1's sculpted model (`WorldModel.vault`, D4),
which casts no shadow map: it carries its own painted contact patch, its
"Ground" piece. F1's casters test read `vault false`. The look now lays the
Vault, like every sculpted model, a soft patch under its footprint and a
long one thrown away from the sun (`look_shadow_patches.gd`, `_model`),
and the test accepts a Vault that casts or one that lies on its painted
contact with both patches (`_vault_grounded` in
`client/tests/look_light_shadows_tests.gd`: it checks the painted ground,
a patch under the Vault and one within 3 m in the direction away from the
sun). WM1's `world_model.gd` is left alone. The full checks ran on a branch
that contains main (below).

### Point 2: Emberreach at 19

Emberreach's dusk sun is the lowest of the realms (about 0.42 high against
0.6 and more elsewhere), so its shadows are the longest. At efd9e4e4 they
lay as near-black holes. Measured on the island (crop 60,230 to 520,520 of
the 540 × 960 render, a 5-pixel median, R = red channel of 255):

| | R < 55 | R < 40 | R < 30 | mean of the pixels under 55 |
|---|---:|---:|---:|---|
| main | 0.031 | 0.011 | 0.005 | (42, 14, 6) |
| efd9e4e4 (sent back) | 0.064 | 0.046 | 0.041 | (25, 7, 5) |
| after | 0.058 | 0.019 | 0.007 | (41, 8, 5) |

The shadows now read as main's do, a soft red-brown, not black: the
darkest share (R < 30) is main's, and their mean is main's in red. More of
the island lies in shadow (R < 55) because the sun now stands round to the
camera's left, so the shadows fall beside the pieces across open ground,
where main's fell behind them. Four changes, each only under
a low sun, so noon does not move and the other realms' dusk moves by a few
percent (`toon_light.gdshaderinc`, `look_shadow_patches.gd`):

- the shadowed step of the ramp is lifted partway back toward the lit one
  (45% at the horizon);
- the cast shadow's take-back eases to a quarter at the horizon (it was
  0.38) and leans to the light's grey and less to violet, so the shadow
  keeps the ground's warmth;
- the "low sun" range is read from a height of 0.7 down to 0.2 (it was 0.6
  to 0.15), so Emberreach's dusk counts as low and the others barely;
- a sculpted model's thrown patch thins from 1.25 to 0.7 as the sun nears
  the horizon, since it lies on the long shadow-map shadow there.

### Point 3: the home

Mean luma (0 to 255) of the walls Q3's home crop looks at, `realm_home.png`:

| | house 2 (wall) | the well | house 7 (wall) |
|---|---:|---:|---:|
| main | 101.2 | 157.5 | 108.2 |
| round 1 of this resync (57edbaad) | 99.2 | 144.4 | 99.8 |
| round 5 (0a4e0765) | 103.2 | 154.6 | 109.9 |
| after (round 7) | 103.1 | 152.9 | 109.3 |

(Boxes on the 1080 × 2340 still: house 2 at 630,900 to 720,970; the well at
380,870 to 510,930; house 7 at 620,1150 to 770,1250.)

3D1-SC1-screen, merged to main at 35d62220, set the home camera farther
back, so the same walls sit smaller and higher in the frame. On that main,
against this branch with it merged in (round 8):

| | house 2 (wall) | the well | house 7 (wall) |
|---|---:|---:|---:|
| main (35d62220) | 111.6 | 150.7 | 111.2 |
| after (round 8) | 115.2 | 149.7 | 112.9 |

(Boxes: house 2 at 590,810 to 645,850; the well at 410,795 to 500,840;
house 7 at 585,995 to 700,1060.) The well's box takes in
part of the well's own thrown shadow, which is where it now falls; its stone
in the sun reads as main's. Between rounds 5 and 7 the well's box moves by
falling petals only (a pixel diff of the two stills shows petals and the
Vault's turned contact, nothing on the well).

The patches read as shadows beside each building, and the walls are not
dimmer than main's. Two changes made that hold: seen from above, the sun
stands 70° round to the left from the camera's back (`WorldLook.SUN_ROUND`;
each realm keeps its own height), so the shadows fall to the right of each
building and a little away from the camera, beside it where they show; and
a wall facing the camera but turned from the sun is lit partway toward the
view (`front_fill`, 0.35 on walls, 0.6 on figures in
`creature_look.gdshaderinc`), never below the sun's own light, so that wall
is the middle tone, not dark. The fill comes only from a light on the
camera's side: a studio's rim light, behind the subject, gets none (code
review, below).
A watch point: the porch floor in the house's own shadow reads dark violet.

### Point 4: Q3

Q3 (each figure's distance from the ground's gray; lower is better), main
at 35d62220 against round 8 (this branch with that main merged in), the
audit's own measure:

| Shot | Figure | Main | Resync | Change |
|---|---|---|---|---|
| heist_play | c0 | 0.127 | 0.128 | +0.001 |
| heist_play | c1 | 0.184 | 0.193 | +0.009 |
| heist_play | c2 | 0.159 | 0.124 | -0.034 |
| heist_play | g0 | 0.320 | 0.286 | -0.034 |
| heist_play | g1 | 0.188 | 0.162 | -0.026 |
| heist_world | c0 | 0.128 | 0.123 | -0.005 |
| heist_world | c1 | 0.182 | 0.193 | +0.011 |
| heist_world | c2 | 0.155 | 0.120 | -0.035 |
| heist_world | g0 | 0.321 | 0.285 | -0.036 |
| heist_world | g1 | 0.183 | 0.163 | -0.020 |
| heist_close | c0 | 0.138 | 0.142 | +0.004 |
| heist_close | c1 | 0.218 | 0.215 | -0.003 |
| heist_close | c2 | 0.162 | 0.110 | -0.052 |
| heist_close | g1 | 0.180 | 0.178 | -0.002 |
| heist_dusk | c0 | 0.049 | 0.051 | +0.002 |
| heist_dusk | c1 | 0.154 | 0.146 | -0.007 |
| heist_dusk | c2 | 0.171 | 0.133 | -0.038 |
| heist_dusk | g0 | 0.287 | 0.309 | +0.022 |
| heist_dusk | g1 | 0.160 | 0.159 | -0.000 |
| character | h0 | 0.045 | 0.052 | +0.007 |
| builder | g0 | 0.311 | 0.209 | -0.101 |
| builder | g1 | 0.280 | 0.225 | -0.055 |

No figure rises by more than the 0.03 tolerance; the worst rise is
+0.022 (heist_dusk's guard g0); the crew's worst is +0.011 (heist_world's
c1), and several figures drop well below main's (the builder's guards by
0.06 and 0.10, the carrier c2 by 0.03 to 0.05). Run against run, the same
code moves a figure by up to 0.004 (heist_dusk and heist_close rendered
twice in round 6). Against main at a622ec09, round 7 (before the merge)
stood at a worst of +0.018, the same guard.

### Rounds of the resync

Each round rendered the full audit set and (rounds 1 to 5) the realms; scored by this
builder on the sheet's lines 2 (three tones), 3 (grounding) and 6 (accent),
0 to 2 each, on the home, heist dusk and Emberreach shots. "Walls" is the
luma of house 2, the well and house 7 above; "Q3" is the worst rise
against main.

| Round | Code | Walls | Q3 | What it showed | 2 | 3 | 6 |
|---|---|---|---:|---|---:|---:|---:|
| 1 | 57edbaad: the Vault's patches, a warmer dusk take-back, the meadow's blades lit as their ground | 99 / 144 / 100 | +0.063 | Checks pass on main; walls dimmed by the shadows over them; the crew's Q3 over tolerance | 1 | 2 | 1 |
| 2 | front fill on walls (0.7) and figures (0.6), never below the sun's own; thrown patch 1.25; a dim light eases its shadow less | 104 / 155 / 109 | +0.023 | Walls back to main's luma; crew within tolerance; Emberreach's dusk still dark | 1 | 2 | 1 |
| 3 | the face turned from the sun keeps the fill (its shadow-map dark is its own shade); the sun 70° round to the left from the camera's back (`SUN_ROUND`) | 106 / 158 / 110 | +0.026 | Shadows fall right of each building and a little away, beside it where they show | 1 | 2 | 1 |
| 4 | a1a7f2fc: the wall fill eased to 0.35, so the side away from both sun and view keeps the dark step | 103 / 155 / 110 | +0.023 | Three tones on the buildings again, walls still at or above main; Emberreach at 19 still darker than main | 2 | 2 | 1 |
| 5 | 0a4e0765: the four low-sun changes of point 2 | 103 / 155 / 110 | +0.026 | Emberreach's shadows soft red-brown, like main's; noon and the other realms unchanged | 2 | 2 | 1 |
| 6 | the code review's fixes (below), with the figures' sheen read from the sun alone | 104 / 153 / 109 | +0.036 | The dusk guard g0 at 0.315 and 0.318 in two re-renders: over tolerance, not noise | 2 | 2 | 1 |
| 7 | c5008c65: the review's fixes, the sheen back on the lit tone (fill included) | 103 / 153 / 109 | +0.018 | Q3 within tolerance; the Vault's painted contact turned to the sun at home and in the heist | 2 | 2 | 1 |
| 8 | 5c50db58: main at 35d62220 (3D1-SC1-screen) merged in; no change of look | 115 / 150 / 113 (new framing; main 112 / 151 / 111) | +0.022 | Against the new main: the shadows still read beside each building and under each figure at the farther camera | 2 | 2 | 1 |

Line 6 does not move: the accent is the pieces' own colour, which this task
does not touch.

`realms.jpg` and `ember-19.jpg` are round 5's: rounds 6 and 7 change
nothing the realm shots show (the world's sun stands on the camera's side,
so the fill's new gate is 1 there, and no world material sets
`front_fill` to 0).

### Code review (before hand-off)

A review of the resync's diff against the send-back found four points, all
fixed in round 7:

1. The Vault's painted contact (`WorldModel`'s "Ground") leaned toward the
   realm's table sun, while its thrown patch followed the world's sun, so
   the two pointed different ways. `look_shadow_patches.gd` now turns the
   painted contact to the same sun whenever it redraws the patches;
   `look_light_shadows_tests.gd`'s Vault test checks it (it failed before
   the fix).
2. The front fill also lit faces under a light from behind the subject (the
   studios' rim lights), flattening their edge. The fill now fades out as
   the light turns away from the camera (`facing`, from dot(LIGHT, VIEW));
   the world's sun and the studios' keys keep it.
3. The face turned from the sun kept its fill only on materials with a
   front fill; it now does on every material, since the shadow map's dark
   there is the face's own shade either way. No world material sets the
   fill to 0, so the pictures do not move.
4. The comments said the sun stood "to the front left of the camera"; it
   stands behind the camera, 70° round to its left. Comments and this
   README are corrected.

A fifth change, reading the figures' sheen from the sun alone, cost Q3
(round 6) and was dropped.

### Checks

- Client tests: 517 of 517 (`python3 client/status.py`) on round 8 (510
  of 510 on round 7, before main's new tests came in), with the Vault test
  failing before fix 1 and passing after.
- `gdlint` from `client/` (as `tools/check_all.sh` runs it): no problems.
- No "SHADER ERROR" in any audit log of rounds 7 and 8, nor in the client tests' log.
- The full checks (`tools/run_checks.sh`) on the hand-off commit: in
  `docs/progress/LL1.md` and `docs/progress/status/LL1.json`.

## Resync 3 (send-back of 1 December 2026, 17:36Z)

The verifier sent the task back at ae7debc5 on three points (its pictures
are in `verifier-237/`). Every picture in `resync3/` is main at 3661f17a
on the left against round 4 of this resync (35b4016b) on the right, from
`tools/render/audit.py` (rendered at 1080 × 2340, stored at half size) or
the realm shot `REALMS=emberreach HOURS=19 CELL=540x960`.

| Picture | What it shows |
|---|---|
| `resync3/heist_play.jpg`, `heist_close.jpg`, `heist_dusk.jpg` | The audit's heist shots, main and after |
| `resync3/realm_home.jpg` | The audit's home shot, main and after |
| `resync3/home-crop.jpg` | The home's middle at full size (crop 150,600 to 950,1150): the patches at play size |
| `resync3/ember-19.jpg` | Emberreach at 19, main and after |

One change answers all three points: a patch is no longer a fixed navy
disc (`TINT`, 0.09, 0.07, 0.18 at 0.55) but **the ground under it, lit in
full shade by the one toon light** (`look_shadow_patches.gd`, its shader
with `TOON_FULL_SHADE` in `toon_light.gdshaderinc`). Each patch takes its
tile's top ground colour (vertex colour times the ground's tint) and the
meadow's paint, brush, `shadow_tint` and `shadow_depth`, so it lays the
shade a cast shadow would leave there: Emberreach's maroon, a meadow's
green-violet, dusk's warm shade, never one navy for every realm. Over a
real cast shadow it keeps that shade's tone, but as a flat disc of the
tile's mean colour it smooths the ground's own detail (cobbles, flecks) at
its middle. A footprint's patch also takes back a
little of the fill at its middle (`OCCLUSION`, 0.22), as the ground under
a building does. The patches draw before the lamp's pool and the figures'
blobs (`render_priority` -1), so those keep their light over a patch.

### Point 1: Emberreach at 19

Measured as in the first resync (crop 60,230 to 520,520 of the 540 × 960
render, a 5-pixel median, R = red channel of 255):

| | R < 55 | R < 40 | R < 30 | mean of the pixels under 55 |
|---|---:|---:|---:|---|
| main | 0.015 | 0.004 | 0.000 | (44, 11, 5) |
| after | 0.016 | 0.007 | 0.001 | (41, 9, 3) |

The darkest shares stay within a few thousandths of main's. Where the
shadows fall, the pixels that darken (by more than 12 of luma) go from
(104, 42, 25) to (63, 18, 10): the same red-brown hue, a step deeper. They
are the realm's shade, not a navy or black one. In the blind review below,
the after side was picked (slight), where at ae7debc5 main was preferred.

### Point 2: heist_dusk's shadows

Two changes ease dusk, both only under a low or warm sun, so noon does not
move:

- **The shadows soften and lift.** The shadowed step is lifted 65% of the
  way back to the lit one under a low sun (it was 45%). The cast shadow's
  take-back eases to an eighth at the horizon (it was a quarter). "Low" now
  also counts a warm sun (`1 − b/r` of the linear `LIGHT_COLOR`, from 0.43
  to 0.52, as much as 0.7), so a dusk that keeps the sun high still lies as
  tinted shade. Every realm's sun at 19 but three (crystalline, tidehold,
  lanternvale, which are not amber) is at 0.54 or more; every realm's sun
  at noon and at night stays at 0.40 or less, Emberreach's warm noon the
  highest.
- **The figures take their own shadow softly.** A figure now casts a
  shadow (F1), and at dusk its spikes, ears and lantern speckled its own
  head down to the ground's gray (`creature_look.gdshaderinc`). Under a low
  or warm sun the shadow it takes is eased (0.62 to 0.85 at the floor) and
  its edge widened, as the world's is. A house's shade still darkens it.

Measured on the play area of `heist_dusk.png` (rows 300 to 900, columns 40
to 500 of a 540 × 1170 copy, a 5-pixel median, L = luma):

| | L < 40 | L < 30 | L < 20 | mean of the pixels under 45 | 5th percentile |
|---|---:|---:|---:|---|---:|
| main | 0.003 | 0.001 | 0.000 | (53, 25, 26) | 62 |
| ae7debc5 (sent back) | 0.034 | 0.025 | 0.015 | (37, 20, 31) | 52 |
| after | 0.010 | 0.002 | 0.001 | (58, 26, 31) | 57 |

The near-black share falls tenfold, and the darkest pixels are warm again,
as on main, not navy-black. The shadows still read darker than main's,
because main had no shadows at dusk.

### Point 3: the home

The patches lay the meadow's own shade at 0.95 at their middle (it was a
navy at 0.55), so they read at play size as darker green under each house,
tree and the well, not as a gray veil. They darken only the ground: the
walls keep main's luma (luma of 255 at the spots `rounds.py` samples on
`realm_home.png`, each a 9 × 9 mean):

| | lamp pool | well base | house 7 (wall) | open grass | statue |
|---|---:|---:|---:|---:|---:|
| main | 97 | 177 | 52 | 112 | 158 |
| after | 77 | 180 | 55 | 112 | 157 |

The lamp's warm pool is partly restored: at round 1 it stood at 60, under
the house's thrown shadow. It now draws over the patch (`render_priority`).
What is left is the house's real cast shadow over the pool. Making the
lamp's own light show through a cast shadow is lighting, for
3D1-LL1-life. A width gate that would have kept lamp posts from patching
was tried and dropped as fragile (tree trunks are 0.18 m, lamp bases 0.08
to 0.14 m).

### Rounds of resync 3

Scored by this builder on the sheet's lines 2 (three tones), 3 (grounding)
and 6 (accent), 0 to 2 each, on the home, heist dusk and Emberreach shots.
"Q3" is the worst rise against main 3661f17a.

| Round | Code | Lamp / well / house 7 | Q3 | What it showed | 2 | 3 | 6 |
|---|---|---|---:|---|---:|---:|---:|
| 1 | 139c1f56: patches as the ground in full shade, `OCCLUSION`, denser footprints, a warm sun read as low | 60 / 180 / 55 | +0.039 (heist_dusk g0) | Emberreach's shade maroon, home patches legible; the dusk guard's head speckled by his own shadow; the lamp pool lost | 1 | 2 | 1 |
| 2 | 95dedff1: the figures take their shadow softly under a low or warm sun | 60 / 180 / 55 | +0.043 | The guard's own speckle gone, yet his Q3 still over: the shade counted is the world's, under his lantern's halo | 1 | 2 | 1 |
| 3 | lift 0.65, patches before the lamp's pool, the cast at a quarter | 77 / 180 / 55 | +0.038 | The lamp pool back to 77; dusk softer, the guard still over tolerance | 1 | 2 | 1 |
| 4 | 35b4016b: the cast eased to an eighth at the horizon | 77 / 180 / 55 | +0.023 | Q3 within tolerance; dusk's shadows warm and soft; only improvements flagged | 2 | 2 | 1 |
| 5 | 08a0771d: the code review's fixes (below) | 77 / 180 / 55 | +0.030 | The same pictures as round 4 but for the drifting fireflies and petals; the guard and his ground unchanged | 2 | 2 | 1 |

Line 6 does not move: the accent is the pieces' own colour, which this task
does not touch. Lift values of 0.45 and 0.6 were also tried and were not
enough (Q3 +0.043 and +0.038).

**Q3 against main, round 4:** the worst rise is +0.023 (heist_dusk's guard
g0), within the 0.03 tolerance. `audit.py` flags two figures because it
flags any change over 0.03 either way, and both are improvements:
heist_play's carrier c2 (−0.055) and guard g0 (−0.058).

**Budget, round 4** (shadow triangles, draw calls; main in brackets):
heist_play and heist_dusk 62,932 and 89 (0 and 70), heist_close 58,226 and
81 (14,082 and 71), realm_home 7,222 and 93 (3,415 and 74), builder 21,140
and 88. These are unchanged from the first send-back. The verifier noted
them as not blocking.

### The blind review (round 4)

A reviewer on Opus 5.5 at effort high saw only the six pairs, with sides
shuffled (`blind_key`: after on the left in pairs 1 to 3, on the right in
4 to 6), and was told nothing of the task. It picked the after side in
all six:

| Pair | Shot | Pick | Gain |
|---|---|---|---|
| 1 | heist_play | after | slight |
| 2 | heist_dusk | after | slight |
| 3 | heist_close | after | slight |
| 4 | Emberreach at 19 | after | slight |
| 5 | realm_home, full frame | after | slight |
| 6 | realm_home, the crop | after | clear |

Its scores on lines 2, 3 and 6 were 1 / 1 / 1 for the after side (0 / 1 / 1
on Emberreach) and 1 / 0 / 1 for main (0 / 1 / 1 on Emberreach). Its note:
the shadow side wins on grounding, but the shadows still read dark and
smudgy, and the house's shadow in heist_close is hard-edged with streaks.
Softer, coloured shadows would be needed for the bar.

**Not reached:** the verifier asked for a clear pick on both the full home
picture and the crop. The crop is clear; the full frame is slight. At full
frame the patches are small beside the HUD and the other islands. A diff
map shows the change is local to the ground under each piece (the
island's mean luma 105.4 against main's 103.0). A fifth round to push the
full frame further would have darkened the patches against point 3's "without
dimming", so it was not tried. The verifier decides whether the full frame's
slight pick is enough.

**Round 5.** Against round 4, between 1% and 5% of each audit picture's
pixels differ by more than 8, and a side-by-side shows the same shadows
and patches: the changes are the fireflies and petals, which drift between
runs, and a few patch edges. Emberreach at 19 changes in under 1% of its
pixels. The budgets and the home's sampled luma are unchanged. Q3's worst
rise is +0.030 (heist_dusk's guard g0, 0.319 against main's 0.288 and
round 4's 0.311): at the tolerance's edge, with the guard and the ground
round him unchanged in a crop of rounds 4 and 5, so the rise is the
particles over him. The other flags are improvements: heist_play's c2
(−0.079) and g0 (−0.058), heist_close's c2 (−0.034).

### Code review (before hand-off)

A review of resync 3's diff found eight points. Seven are fixed in round
5 (08a0771d), each with a test that failed first where it can be tested:

1. The warm term's edge (0.20 to 0.34 of `1 − b/r`) was set as if
   `LIGHT_COLOR` were sRGB. It is linear, where Emberreach's day sun has
   blue at 0.60 of red, so its noon and its night (0.40) lay past the edge
   and were eased as dusk. The edge is now 0.43 to 0.52, in
   `toon_light.gdshaderinc` and `creature_look.gdshaderinc`;
   `look_light_shadows_tests.gd`'s `_warm_hours` reads every realm's sun
   at 12, 19 and 23 in linear through the shader's own edges (it failed on
   the old edge; no realm on the wrong side now).
2. `_read` crashed on a ground mesh with a plain surface beside a coloured
   one (a key read in the height pass but not the colour pass). Heights
   and colours are now read in one pass per vertex, with the colour band
   kept apart (`band`).
3. A patch stood at the height of the first ground vertex read, not the
   highest, so it could sink under a slope's top. It now stands at the
   tile's highest ground.
4. A tile with no ground read took a fixed green. It now takes its nearest
   ground's colour, ring by ring up to 3 tiles (`colour_at`), then the
   mean of all ground read.
5. The tests checked that patches exist, not what they read. The new
   `_ground_reading` builds a two-surface ground and checks points 2 to 4;
   it failed before the fixes and passes after. `_patch_colours` already
   compares each patch with its ground (20 patches, worst 0.000).
6. Comments said a patch "adds nothing" over a cast shadow. They now say
   it keeps that shade's tone but smooths the ground's detail.
7. `diffuse_toon` in the patch shader's `render_mode` was unused (the
   shader has its own `light()`); removed.
8. The patches read the ground's tint as sRGB. Not changed: every ground's
   tint is white, so the reading makes no difference today; noted for
   3D1-LL1-light.

### Checks

- Client tests: 528 of 528 (`python3 client/status.py`) on round 5, with
  `_ground_reading` failing before fixes 2 to 4 and passing after.
- `gdlint` from `client/` (as `tools/check_all.sh` runs it): no problems.
- No "SHADER ERROR" in round 5's audit, per-shot and Emberreach logs.
- The full checks (`tools/run_checks.sh`) on the hand-off commit: in
  `docs/progress/LL1.md` and `docs/progress/status/LL1.json`.

## Resync 4 (send-back of 1 December 2026, 21:05Z)

The verifier sent the task back at resync 3's hand-off on three points:
Emberreach at 19 (the vault's patches loose and not shaped to their
casters), Verdant at 23 (black pools under the moon) and heist_dusk (the
guard's g0 Q3 more than 0.03 over main). The overseer's decision D24
(OV-R7, the lead's M76, main 48ab995f) then held the merge to point 3
alone: points 1 and 2 move to 3D1-LL1-light and are recorded here, not
sent back. The pass merges when a blind comparison favours it on
heist_play, heist_world, heist_close, heist_dusk and realm_home, no slice
picture is worse, and the tolerances hold.

The slice's pictures in `resync4/` are main (48ab995f's client) on the
left against round 10 of this resync (b1e0a86b) on the right, from
`tools/render/audit.py` (rendered at 1080 × 2340, stored at half size).
The realm cells are main on the left against round 7 (124ac1ed) on the
right, from the realm shot (`CELL=540x960`); rounds 8 to 10 change only
the figures' blobs and halo and which look hands out the sky's fill, none
of which these cells show.

| Picture | What it shows |
|---|---|
| `resync4/heist_play.jpg`, `heist_world.jpg`, `heist_close.jpg`, `heist_dusk.jpg` | The audit's heist shots, main and round 10 |
| `resync4/realm_home.jpg` | The audit's home shot, main and round 10 |
| `resync4/ember-19.jpg`, `vault-19.jpg` | Emberreach at 19, and the vault crop (main left, round 7 right) |
| `resync4/ember-23.jpg`, `verdant-23.jpg` | Emberreach and Verdant at night |
| `resync4/heart-19.jpg`, `lanternvale-19.jpg` | Two more low-light cells, for 3D1-LL1-light |

### Point 3: heist_dusk's guard (blocking)

Q3 is the shade's upper quartile of luma over each figure, as `audit.py`
measures it (`pictures[].measure.q3`); the tolerance is 0.03 above main.

| Figure | main | round 7 | round 9 | round 10 |
|---|---:|---:|---:|---:|
| heist_dusk g0 (the guard) | 0.2944 | 0.3269 | 0.3042 | **0.2972** (+0.003) |
| heist_dusk c2 | 0.1567 | — | 0.176 | 0.1715 (+0.015) |
| heist_close c1 | 0.217 | — | — | 0.1841 (−0.033, lighter shade read) |
| heist_close c2 | 0.1814 | — | 0.1356 | 0.0987 |
| heist_play g0 | 0.3206 | — | — | 0.2434 |
| heist_world g0 | 0.3207 | — | — | 0.2431 |

Every rise is within the tolerance; the flags `audit.py` raises on the
other figures are falls (the guard and carriers read cleaner against
their shade). Two changes brought the guard down. Round 9 found that main's
lantern halo is light added over its bearer, while the candidate drew the
halo as a plain blend after the guard's shadow and so dimmed him: the halo
is now drawn premultiplied, with part of its light added
(`creature_blob.gdshader`, `halo_adds`). Round 10's code review then drew
the ground blob premultiplied in display space, as the renderer blends.

### Points 1 and 2: moved to 3D1-LL1-light (D24)

Rounds 1 to 7 worked on both before D24 (below and in `LL1.md`'s "Tried
and failed"). Where they stand at hand-off, for 3D1-LL1-light:

- **Emberreach at 19, the vault (point 1).** The patches are now cut to
  their casters' shapes and the thrown strip is a band behind the dome
  that fades toward the pillars (round 7). The blind review still picked
  main's vault crop (`vault-19.jpg`, clear): the candidate's pillar
  shadows are stair-stepped (the shadow map's texels stretched by the low
  sun) and its strip reads as a loose patch above the dome. Scores on
  lines 2 / 3 / 6: main 2 / 2 / 1, candidate 1 / 1 / 1. The whole
  Emberreach cell at 19 and at 23 went to main, slight.
- **Verdant at 23 (point 2).** A dim light (the moon, at most 0.15 of
  energy) is now eased as a low sun is: its edge softened, its shadowed
  step lifted 0.45, its take-back of the fill cut to half, and a floor of
  0.22 of what the light and sky give keeps the shade from black. The
  blind review picked the candidate, slight (`verdant-23.jpg`).

### Rounds of resync 4

Scored by this builder on the sheet's lines 2 (three tones), 3 (grounding)
and 6 (accent), 0 to 2 each, on heist_dusk, heist_play and the vault crop.
"g0" is heist_dusk's guard Q3; main measured between 0.2944 and 0.2958
across runs, so the limit is about 0.324 to 0.326.

| Round | Code | g0 | What it showed | 2 | 3 | 6 |
|---|---|---:|---|---:|---:|---:|
| 1 | a0a8d95c: caster-shaped vault patches, the moon eased as a dim light, the fill-aware shadow floor (`look_fill`) | — | Verdant's night pools softer, the vault's shadows fitting their casters | 1 | 2 | 1 |
| 2 | (renders and the audit against main) | over | The vault's core alone left a dark ring round the dome | 1 | 1 | 1 |
| 3 | 5e961146: the vault's patches dense to 0.74 in one soft band, the thrown strip as wide as the dome | over | No ring; the strip a broad smudge | 1 | 2 | 1 |
| 4 | 73d0896f: the discs draw down under a low sun, whole from 0.6 up | 0.325 | SPOT_LOW 0.72 kept g0 over; 0.65 brought it to +0.0275 | 1 | 2 | 1 |
| 5 | (blind review of 30 pairs) | 0.3219 | 22 of 30 to the candidate; lost the Heart and Verdant at 23 (the night eased too far) and the vault (the strip a blob) | 1 | 2 | 1 |
| 6 | 8555b5a1: the moon's shade lifted less (0.45) and its take-back cut to half; the strip thinner | 0.3235 | Every realm cell to the candidate or the same; d01 to the candidate; the vault to main | 1 | 2 | 1 |
| 7 | 124ac1ed: the strip a band with a firm core fading along its length | 0.3269 | A defined band behind the dome; g0 over the limit | 1 | 2 | 1 |
| 8 | the figure's self-shadow eased 0.85 to 0.95 (reverted) | 0.3295 | No change to the guard's luma | 1 | 2 | 1 |
| 9 | 4ed61d4a: the lantern's halo premultiplied, part of its light added | 0.3042 | The halo glows over the guard's shadow, as on main | 1 | 2 | 2 |
| 10 | b1e0a86b: the code review's fixes (below) | 0.2972 | The ground blobs no lighter than main's plain blend; the slice otherwise as round 9 | 1 | 2 | 2 |

**Budget, round 10** (draw calls, mesh triangles; limits 150 and 60,000):
heist_play, heist_world and heist_dusk 89 and 56,890, with 62,932
triangles drawn into the shadow map; heist_close 81 and 52,040;
realm_home 93 and 23,662. The frame's triangles go from about 87,000 to
92,000 on main to about 137,000 to 155,000 with the shadow pass: noted
for the phone trial, within every limit the audit sets.

### The blind review of the slice (D24)

A reviewer on Opus 5.5 at effort high saw the five slice pictures as
shuffled pairs (main against round 9; round 10 differs from it only in
the ground blobs' blend), was told nothing of the task, and scored with
the reference's sheet. It picked the candidate in all five, none worse:

| Shot | Pick | Gain | Candidate 2 / 3 / 6 | main 2 / 3 / 6 |
|---|---|---|---|---|
| heist_play | candidate | large | 1 / 2 / 2 | 1 / 0 / 1 |
| heist_world | candidate | large | 1 / 2 / 2 | 1 / 0 / 1 |
| heist_close | candidate | large | 1 / 1 / 2 | 1 / 0 / 1 |
| heist_dusk | candidate | large | 1 / 2 / 2 | 1 / 0 / 1 |
| realm_home | candidate | clear | 1 / 1 / 1 | 1 / 0 / 1 |

Defects it named in the candidate, for 3D1-LL1-light: smudges under grass
tufts that have no caster; a near-black core in a house's shadow at close
zoom; a dark indigo on a house's shaded wall; a stray dash under the
floating gem; and a thin streak from the statue to house 2.

The full blind set of round 7 (every realm at 12, 16, 19 and 23, the
vault crop and heist_dusk; sides shuffled, 25 distinct scenes since 12
and 16 render alike in some realms) gave the candidate 22 of the 28 realm
cells (17 clear, 5 slight), 3 the same (Crystalline, Tidehold and Lantern
Vale at 23), and main 2, slight (Emberreach at 19 and 23); the vault crop
went to main and heist_dusk to the candidate, clear to large.

### Code review (before hand-off)

A review of resync 4's diff raised two important points and some minor
ones. Both important points are fixed in round 10 (b1e0a86b), each with a
test that failed first:

1. The global `look_fill` was set by any `WorldLook`, so a stand-in look
   or a closed screen could leave a realm's fill behind and floor the
   universe map's shadows. Only a drawn world's look now hands out its
   fill, and it hands the declared one back when it leaves the tree
   (`_hand_fill`, `_take_back_fill`); `look_light_shadows_tests.gd`'s
   `_fill_owner` checks both.
2. The ground blob was premultiplied in linear space, so it read lighter
   than main's plain blend. It is now premultiplied in display space, as
   the Compatibility renderer blends: `to_linear(to_srgb(c) · a)` gives
   exactly main's `to_srgb(c) · a` on screen. The lantern's halo is
   unchanged (it is light, tuned as written). `_halo` checks the blend.

Minor points, fixed or noted:

- The thrown patch's low-sun density (`THROWN_LOW_ALPHA`) was never read;
  removed.
- `fog_disabled` was not added to the blob's `render_mode`: the heist and
  realm scenes have no fog, and the blob should take it if a scene adds
  some.
- The dim light's edge (0.17 to 0.23 of energy) and the warm term's leave
  thin margins: Lantern Vale's twilight sun (about 0.12) is read as dim
  at every hour, by intent. 3D1-LL1-light should re-check them if it
  changes any realm's light.
- The shadow floor reads one light's share and assumes the fill is the
  sky's alone; a second shadowing light would floor each separately.

### Checks

- `look_light_shadows_tests.gd`: 33 of 33, with `_fill_owner` and the
  display-space `_halo` check failing before round 10's fixes.
- Client tests (`python3 client/status.py`) and `gdlint` from `client/`:
  green on round 10.
- No "SHADER ERROR" in round 10's audit logs.
- The full checks (`tools/run_checks.sh`) on the hand-off commit: in
  `docs/progress/LL1.md` and `docs/progress/status/LL1.json`.
