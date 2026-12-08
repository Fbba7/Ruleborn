# KT1 kit props track: progress

- Status: Green. 3D1-KT1-props ready at ebe40c33 (round 5, on main 0d9d61a7, D34); full checks passed 07:45Z.
- Progress: 0 of 1 tasks merged; the task is built.
- Done: sculpted props (trees, blossom trees, bushes, boulders, flowers) placed by the kit; KitPropsTests hooked (M83); before and after on the audit set.
- Next: the lead's verifier and merge.
- Blocked by: none. Merges on main's light (D34).
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-KT1-props | 16 | ready (ebe40c33) | `docs/art/3d-quality/audit/props/` (before/, after/, round5/scores.md) |

## Handoff

**What it is.** Props are sculpted as signed distance fields in
`tools/art/world/props/props.mjs`, baked and painted by
`export_props.mjs --threads 8` into `client/art/world/props/` (props.glb,
paint, mask, manifest), and drawn as one instanced mesh by
`client/art/world/props/props.gd`. `client/art/world/props/prop_placer.gd`
(PropPlacer, called from `client/world/kit_features.gd` and
`realm_kit.gd`) places them on tree, bush and boulder tiles, in clusters by
the buildings and round the rim. `KitPropsTests` (seven checks: counts, lanes open, one
draw, determinism, budget) runs in the client suite through one line in
`client/tests/world_model_tests.gd` (M83).

**Round 5 (on main 0d9d61a7).** Props are larger (grid trees 1.18–1.40,
edge trees 1.10–1.40, boulders 1.25–1.45) and boulders read as grey
stone with moss kept to the crown.

**Score: 7 / 20** on the scoring sheet (whole heist_play picture),
line by line in `docs/art/3d-quality/audit/props/round5/scores.md`. Far
below the bar of 16: no detail below clump size, nothing
moves, and the open field stays thin.

**Heist triangles (M86).** heist_play is 58,848 mesh triangles against
main's 56,820 (+2,028). If 3D1-WM1-buildings merges second, it has 1,152
left under 60,000. Draws +1 (one instanced props mesh).

**Q3 and Q11.** Every Q3 share is within 0.03 of main's; Q11 stays
"clear".

**Still missing for the bar** (later tasks): a dark crease where parts meet
(D16 soft shading),
a finer bake or painted strokes for three sizes of detail, crown sway and
falling petals (needs `world_model.gdshader`), props in the open field
(no triangle room).

**Code review (before hand-off).** The review asked for: the handoff
(done); the unused EDGE_TRIS (removed); the ink wording against D16
(fixed: Outline is the sheet's gray-shape line). Declined: resetting the
island on a kit rebuild, since rebuild is not a supported path (the Geo
layers are not reset either). Left to the lead: KT1-R3's budget, now set by
M86, and a re-measure once 3D1-LL1-light merges. Noted: scatter folded into
the props layer casts shadows; the tests do not cover every realm; the bake
needs Pillow.

**Full checks.** The first run, on 3a2a829f, failed on gdlint:
`kit_features.gd` had grown past 1,000 lines with one line over 120. The
prop placement moved, unchanged, into `prop_placer.gd` (ebe40c33).
The second run, on ebe40c33, passed (07:45Z, recorded in the status file).

## Tried and failed

- Sway in the props: the props draw through `world_model.gdshader`, which
  is not this task's file; left for the shader's owner.
- Smaller props (round 4): read as clumps at 15 tiles; round 5 enlarged
  them at no triangle cost.
- Flat moss-topped boulders: merged with the grass; the stone was made
  taller and the moss threshold raised (0.62 → 0.78).
