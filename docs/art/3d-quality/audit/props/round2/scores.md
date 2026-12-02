# 3D1-KT1-props, round 2

Pictures: half-size copies of the audit set, from 26fccce2. `audit.json`
is the tool's own output.

## What changed against round 1

- The bake is lit from above only (lit tops, dark undersides); the game's
  sun gives the side light, so no prop's baked light fights the sun at a
  random yaw.
- Bigger foliage clumps, the form leading the clump paint, and a firmer
  split between the lit top and the shaded sides.
- A realm of one or two buildings (the heist's house) gets three clusters
  per building instead of two.

## The route's gray check (heist_play, gray levels, crown top against underside)

| Crown | Round 2 | Round 1 | Route |
|---|---|---|---|
| Green | 151 / 52, gap 99 | gap 38 | 40 or more |
| Pink | 183 / 67, gap 116 | | 40 or more |

## Score, whole heist_play picture (scoring sheet)

| Line | Score | Note |
|---|---|---|
| Outline | 1 | the props carry no ink line (D16); the buildings do |
| Three tones | 2 | the crowns now read lit top, mid side, dark underside and cast shadow |
| Grounding | 2 | a shadow under each prop, a dark foot |
| Materials | 1 | bark, leaf, stone told apart; the stones are still plain |
| Three sizes of detail | 1 | crown, clump, and little below the clump at the play camera |
| Accent | 1 | blossom pink only |
| Chunky form | 2 | round crowns and squat rocks |
| Ground | 1 | the edge is dressed; the ground is not this task's |
| Density | 1 | the house's garden is fuller; the open field is still thin |
| Life and effects | 1 | petals and motes are the scene's, not the props' |
| **Total** | **13 / 20** | below the bar; the gain over round 1 is the crowns' tones |

## Numbers against main

| Picture | Mesh triangles | Main | Draws | Main |
|---|---|---|---|---|
| heist_play | 59,082 | 56,842 | 90 | 89 |
| heist_close | 54,280 | 52,040 | | |
| realm_home | 22,485 | 23,662 | 95 | 93 |

Q3 on heist_play against main: c0 0.1229 to 0.1236, c1 0.1736 to 0.1736,
c2 0.1438 to 0.1306, g0 0.2438 to 0.2436, g1 0.1468 to 0.1488; every
move is inside D24's 0.03.

## Next round

- An accent: flowering bushes with a warm second colour, a few
  lanterns or mushrooms at the clusters' feet.
- Stones with a lit top face and a moss cap, so they read as a material.
- Small clusters out in the open field (off the lanes) to lift density.
