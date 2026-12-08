# 3D1-KT1-props, round 5

Pictures: half-size copies of the audit set (`tools/render/audit.py`,
heist_play, heist_world, heist_close, realm_home), rendered on the branch
merged with today's main (0d9d61a7, D34: the task merges on main's light).
`audit.json` is the tool's own output; its `head` (4c69ac97) is the merge
commit before round 5's edits. The full-size pair is `../before/` (main
0d9d61a7) and `../after/` (this round).

## What changed against round 4

- **Larger props.** Round 4's props read as small clumps at 15 tiles.
  - Trees on the grid: scale 0.92–1.14 → 1.18–1.40.
  - Trees by the buildings: 0.70–0.95 → 0.95–1.20.
  - Trees round the edge: 0.85–1.15 → 1.10–1.40.
  - Bushes: up by about 0.2.
  - Boulders: 1.05–1.25 → 1.25–1.45.

  Placement scale costs no triangles. A larger reach leaves room for a
  few fewer group props, so the heist's mesh count went down by about 200.
- **Boulders read as stone.** They were flat, moss-topped slabs that
  merged with the grass. The main stone is taller (half-height 0.17 →
  0.24, and the side stone with it), and the moss keeps to the crown (its
  threshold went from 0.62 to 0.78). Grey rock now shows on every side.
- KitPropsTests runs in the client suite (`world_model_tests.gd`, one
  line, M83). All seven checks pass at the larger scale; the lanes stay
  open.

## Score, whole heist_play picture (scoring sheet, the owner's scale)

| Line | Score | Note |
|---|---|---|
| Outline | 1 | each prop is named from its gray shape at play size: tree crowns on a trunk, the blossom trees by colour, grey boulders, low bushes (the sheet's line 1; no ink line, by D16) |
| Three tones | 1 | crowns read lit, shade and shadow; the tree crowns' lit side is about 60–80 gray levels above their shade side (box samples) |
| Grounding | 1 | each prop has its shadow and a dark foot |
| Materials | 1 | bark, leaf, blossom and stone are told apart, and the stone now reads grey |
| Three sizes of detail | 0 | below the clump size nothing reads at the play camera |
| Accent | 1 | gold flowers in each garden; still small |
| Chunky form | 1 | crowns are about half a house high now, and read as trees at a glance; still not hero-sized |
| Ground | 0 | the ground is GR1's |
| Density | 1 | clusters by the buildings and round the rim; the open field stays thin |
| Life and effects | 0 | nothing moves on the props (sway needs `world_model.gdshader`, not this task's file) |
| **Total** | **7 / 20** | round 4's lines, each read more clearly, plus Outline re-read against the sheet's line 1 (gray shape, not ink); far below the bar (16) |

## Numbers against main (0d9d61a7)

| Picture | Mesh triangles | Main | Draws | Main |
|---|---|---|---|---|
| heist_play | 58,848 | 56,820 | 90 | 89 |
| heist_close | 54,046 | 52,018 | 82 | 81 |
| heist_dusk | 58,896 | 56,868 | 90 | 89 |
| realm_home | 22,716 | 23,902 | 95 | 93 |

- **Heist triangles (M86).** The props add 2,028 mesh triangles to the
  heist. That leaves 1,152 under 60,000 for 3D1-WM1-buildings, if it
  merges second.
- **Q3 on heist_play:**

  | | c0 | c1 | c2 | g0 | g1 |
  |---|---|---|---|---|---|
  | This round | 0.1263 | 0.1739 | 0.1400 | 0.2432 | 0.1377 |
  | Main | 0.1251 | 0.1755 | 0.1439 | 0.2432 | 0.1374 |

  Every share is within 0.03 of main's (D24).
- **Q11** stays "clear" on every rating. `compare` reports only the
  budget lines, which differ as expected.

## Still missing for the bar

- Forms held apart by tone alone: a dark crease where crown meets trunk and where stones meet (the reference's soft shading, D16; no ink line).
- Detail at three sizes: a finer bake (1024), or painted strokes larger
  than today's cells.
- Motion: crowns that sway, and petals that fall from the blossom trees
  (a vertex sway in `world_model.gdshader`).
- The open field between the gardens stays bare. Props there would cost
  triangles the heist does not have.
