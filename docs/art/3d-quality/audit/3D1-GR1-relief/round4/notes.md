# 3D1-GR1-relief, round 4

Rendered from the commit "GR1: relief in the props layer, keeping the
ground mesh's heights; taller terraces", using the same settings as
`before/`. The working tree also held the lead's one-line hook in
`client/world/realm_kit.gd` (request GR1-R7), which now passes RealmKit's
`prop` layer.

## What changed

- **The relief moved out of the ground's own mesh.** The stones, cobbles
  and rock outcrops of `GroundReliefGrid` are now written into RealmKit's
  `prop` layer, the same draw call the props already use, and no longer
  into `kg.terrain`. The ground mesh keeps exactly main's vertices, so the
  play grid's heights and the storehouse's foot are untouched. In round 3
  the relief inside the terrain had moved some grid vertices by about
  3 cm, and four ground tests failed; all 39 pass now. A new test holds
  that the relief leaves the ground's triangles as they were.
- **The relief stands still, with no contact shade.** It is laid with
  `standing(-1000)`, so the props' idle motion and the toon shader's
  contact darkening skip it; its feet are darkened in the vertex colour
  instead, and a test holds both.
- **Taller terraces.** The meadow's steps rise 0.6 m (was 0.4) with a
  second step of 0.45 m (was 0.32) and a 0.22 m riser (was 0.2), and each lip is lighter and
  each riser foot darker in the mesh. The steep earth is darker too.
- **The town now shows its relief.** At the realm camera (detail MID) the
  stepping stones by the vault and the cobbles now draw; in round 3 the
  relief in the terrain did not show there.

## Budget (mesh triangles and draw calls, before → round 4)

| Picture | Triangles | Draw calls |
|---|---|---|
| heist_play | 57,492 → 59,332 | 90 → 90 |
| heist_world | 57,182 → 59,022 | 89 → 89 |
| heist_close | 52,380 → 54,220 | 81 → 81 |
| heist_dusk | 57,278 → 59,118 | 89 → 89 |
| realm_home | 23,871 → 27,904 | 95 → 95 |
| builder | 32,548 → 35,593 | 90 → 90 |

The draw calls equal main's. Every picture stays under rule 6's 60,000 mesh
triangles. realm_home and builder rose against round 3 (25,018 and 34,323)
because their relief now draws: about 2,500 triangles per kit at MID
(95 stones, 43 cobbles, 11 rocks in the home kit). The compare against
`before/` reports only the budget lines: the mask, Q1, Q3 and Q11 do not
drift.

## Score (scoring sheet, this task's lines)

- **Line 3, grounding: 1 of 2.** The vault stands in rock with a dark foot;
  the house's foot is still only darkened.
- **Line 7, chunky bevelled form: 1 of 2, nearer 2.** The stones and
  cobbles are chunky and bevelled, and now show in the town too.
- **Line 8, ground: 1 of 2, nearer 2.** The terraces read as steps at the
  play camera, faintly; no relief is only painted where geometry was asked.

## What is wrong

- **The terraces are still soft at play distance**: taller steps would
  change the island's silhouette past the grid, which is not this task's.
- **The outcrops' dips and crevices are modest**; they read as rock, not as
  deeply cut rock.
- **The relief's stones use toon shading with vertex colours**, not the
  ground shader's brush, so up close they are a shade cleaner than the
  painted ground around them.
- **The cobbles are sparse on the builder's path** (unchanged).
