# 3D1-LL1-shadows: render, look, revise

The heist's sun shadows (finish target F1: every building, tree and figure
casts a visible shadow at the play camera). Every picture here comes from
`client/tests/shots/screen_heist.gd` through `tools/render/shoot.sh`, at
1080 × 2340, the heist realm and island replay, the default play camera:
3D1-M1-audit-set had not merged, so its audit set was not available.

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
| `r6-soft/` | r5 after the blind review: smoke, sparks and drops fold away in the shadow pass (`kit_anim.gdshaderinc`); `shadow_depth` 1.0, the fill's blue taken back least (tint weight 0.9); the sun's shadow blur 2.4 | The loose blob under the chimney smoke at the vault is gone. Shadows are lighter, cooler (toward violet) and softer at the edge, and still read at every hour. The final state. |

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

All under the limits of 150 draw calls and 60,000 mesh triangles. Measured at the default play zoom; the patches add one draw call.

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
