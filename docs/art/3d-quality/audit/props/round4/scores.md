# 3D1-KT1-props, round 4

Pictures: half-size copies of the audit set (`tools/render/audit.py`,
heist_play, heist_world, heist_close, realm_home), from 3cf6771b.
`audit.json` is the tool's own output.

## What changed against round 3

- The bush in flower is the realm's warm accent: dense gold and cream
  flowers in the bake (round 3's pink was lost in the blossom trees).
- Every garden by a building in the Heart holds one bush in flower,
  whatever the hash gives (round 4's first render had none in the
  gardens, only four on the edge). KitPropsTests checks it.
- Warm berries on the leafy bushes.

## Score, whole heist_play picture (scoring sheet)

This round is scored on the owner's scale (D26): the owner gave main's
heist picture of review R3 5 of 20, and plain models and flat paint earn
0 on materials, detail and ground. Rounds 1 to 3 (12 to 13) were scored
too kindly; on this scale they are about 6.

| Line | Score | Note |
|---|---|---|
| Outline | 0 | the props carry no ink line (D16); the buildings do |
| Three tones | 1 | lit, shade and shadow read on crowns and rocks, but softly |
| Grounding | 1 | each prop has its shadow and a dark foot; the shadows are LL1's |
| Materials | 1 | bark, leaf, stone and blossom are told apart; still clumpy at this size |
| Three sizes of detail | 0 | below the clump size nothing reads at the play camera (512 bake) |
| Accent | 1 | gold flowers by the house now show, but small |
| Chunky form | 1 | round crowns and squat rocks, but small against the buildings |
| Ground | 0 | the ground is GR1's; the edge is dressed |
| Density | 1 | clusters by the buildings; the open field stays thin |
| Life and effects | 0 | nothing moves on the props |
| **Total** | **6 / 20** | far below the bar (16) |

## Numbers against main (f959feba)

| Picture | Mesh triangles | Main | Draws | Main |
|---|---|---|---|---|
| heist_play | 59,082 | 56,842 | 90 | 89 |
| heist_close | 54,280 | 52,040 | 82 | |
| realm_home | 22,485 | 23,662 | 95 | 93 |

Q3 on heist_play: c0 0.1229, c1 0.1736, c2 0.1478, g0 0.2433, g1 0.1484,
within D24's 0.03 of main; Q11 stays "clear".

## Still missing for the bar

- Larger, fewer props with bolder form: the props read as small clumps
  at 15 tiles. Bigger crowns cost triangles the heist does not have
  (about 900 left under 60,000; request KT1-R3).
- Detail at three sizes: a finer bake (1024) or painted strokes larger
  than today's cells.
- An ink line on the props (D16, the outline pass's budget).
- Motion: crowns that sway, petals that fall from the blossom trees.
