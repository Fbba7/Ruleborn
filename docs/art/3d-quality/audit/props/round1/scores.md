# 3D1-KT1-props, round 1

Pictures: half-size copies of the audit set (`tools/render/audit.py`,
heist_play, heist_world, heist_close, realm_home), from 40be5d85.
`audit.json` is the tool's own output.

## What changed against main (f959feba)

- The trees, rocks and bushes are sculpted models (`props.glb`), one
  painted bake tinted by the realm, merged into one mesh (one draw).
- Props stand in clusters by the buildings (26 group props in the lived-in
  test realm), the island's edge is dressed in all 16 sectors (32 props),
  and the crew's lanes stay open (KitPropsTests).

## Score, whole heist_play picture (scoring sheet)

| Line | Score | Note |
|---|---|---|
| Outline | 1 | the props carry no ink line; the buildings do |
| Three tones | 1 | the crowns read as mottled clumps; the lit and shade sides are too close in gray |
| Grounding | 2 | a shadow under each prop, a dark foot |
| Materials | 1 | bark, leaf, stone told apart, but the clump paint is noisy |
| Three sizes of detail | 1 | the clump cells are too small for the play camera |
| Accent | 1 | blossom pink only |
| Chunky form | 2 | round crowns and squat rocks |
| Ground | 1 | the edge is dressed; the ground is not this task's |
| Density | 1 | only one cluster group by the heist's house |
| Life and effects | 1 | petals and motes are the scene's, not the props' |
| **Total** | **12 / 20** | below the bar |

## Numbers against main

| Picture | Mesh triangles | Main | Draws | Main |
|---|---|---|---|---|
| heist_play | 58,895 | 56,842 | 90 | 89 |
| heist_close | 54,093 | 52,040 | | |
| realm_home | 22,485 | 23,662 | 95 | 93 |

The heist's mesh rises by about 2,050 triangles, under section 21.3's
60,000 (request KT1-R3). The mask figures move within 0.006: Q3 on
heist_play c0 0.1229 to 0.1258, c2 0.1438 to 0.1494, g0 0.2438 to 0.2444
(lower is better; D24's tolerance is 0.03); Q11 stays "clear".

## Next round

- The bake's own side light turns with each prop's yaw: light the bake
  from above only and let the game's sun give the side light.
- Bigger clumps and a firmer lit/shade split, so the crowns read as one
  lit mass at the play camera.
- A fuller garden by the heist's house.
