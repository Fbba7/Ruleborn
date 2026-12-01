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
