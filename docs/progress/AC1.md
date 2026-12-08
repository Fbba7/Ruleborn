# AC1 actors track: progress

- Status: Ready at `59eb6ad` (full checks passed, 14:08Z). A resync on M113 and M116, at round 16 (`377c725`, the review fixes of 41d51f3), main 208ad51 merged in. Draw calls won back (under main's in every shot); Q3 about halved against main but not under 5% on every figure (AC1-R-q3, answered: default (a)).
- Progress: 0 of 1 task merged.
- Done:
  - each crew member wears a scarf that spreads into a collar, in its role's colour, welded into its body mesh (no draw call of its own, M113);
  - a guard wears a dark sash (#4C0A18) under a gold trim in the heist, main's red sash in the portraits, and carries a lantern, as one mesh;
  - the outline is a darker rim tinted by the figure's own paint (D29, D35's one granted line);
  - figures take their own paint in the scene, with per-kind value settings;
  - figures sharing a tile are drawn apart;
  - each of the slice's cast has a sneak clip, played for the crouch gait;
  - Q3 is lower than main's on every figure, in every picture.
- Next: the lead's verifier at `ready_sha` 59eb6ad (full checks passed at 14:08Z, main 208ad51 contained).
- Blocked by: nothing. AC1-R-q3 (Q3 under 5% everywhere) is answered by the lead (cycle 283) with its default (a): AC1 stopped tuning at round 15; the verifier judges Q3 on the per-figure tables below (every figure at or under main's in every picture).
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-AC1-actors: characters in the scene (L5), the sneak (L6) | 16 | rounds 1 to 16 done; round 16 against main 30a56ff | docs/art/3d-quality/audit/actors/README.md |

## Handoff

### Where it stands
Branch `claude/3d-actors`, started on main fb5721bd, with main merged in
(no rebase) up to 208ad51. D34: AC1 merges on today's main's light,
rated by its own blind comparison. The resync of cycle 281 answered M113
(the draw calls) and M116 (Q3 under 5%, the rim of D35). Round 16 holds
the fixes of the resync's own code review (41d51f3): the heist look stays
in the heist (the portraits keep main's red sash, guard ink, full ink and
far value), the glass floor and the scarf weld are rebuilt in a safe
order, the crew's ink is set at every change of look, and rebuilt gear
keeps its node name.

The pictures, tables and scores of every round are in
`docs/art/3d-quality/audit/actors/README.md`:
- `before/`: main 30a56ff (no render input changed on main since, up to
  208ad51), the four heist audit pictures, `audit.json` and
  `lost_before.jpg`;
- `round16/`: the after pictures, same settings, `audit.json` and
  `lost.jpg`;
- `round15/`: the round before the review fixes, with `compare_play.jpg`
  (main left, round 15 right; the heist figures look the same at round
  16);
- `round1/` to `round5/`, `round3/gaits.jpg`, `round4/collar.jpg` and
  `outline-d16.jpg`: the earlier rounds.

The main picture for the blind comparison is `heist_play`
(`before/heist_play.jpg` against `round16/heist_play.jpg`).

### Scores (lines 1, 3 and 6 of the scoring sheet)
| | Line 1 outline | Line 3 grounding | Line 6 accent | Total |
|---|---:|---:|---:|---|
| before (main) | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 4 | 1 | 1 | 2 | 4 of 6, 12 of 20 |
| round 5 | 1 | 1 | 2 | 4 of 6, 12 of 20 |
| round 15 | 1 | 1 | 2 | 4 of 6, 13 of 20 |
| round 16 | 1 | 1 | 2 | 4 of 6, 13 of 20 |

**What is missing for a higher score:**
- line 1: Q3 under 5% on every figure. c0 is under 5% in world, close
  and dusk, c2 in play; c1 and the guards stay near 10%;
- line 3: the guards' pale glass still sits close to the lit grass's
  value;
- line 6: in the heist the guard's dark sash is a quieter accent than
  main's red one (the lead's non-blocking note); the guard reads by its
  outline and paler body more than by its sash. The portraits keep main's
  red sash.

### Q3 per figure (main 30a56ff -> round 16; the card's goal is under 5%)
| figure | play | world | close | dusk |
|---|---|---|---|---|
| c0 | 0.138 -> 0.061 | 0.124 -> 0.046 | 0.141 -> 0.034 | 0.050 -> 0.039 |
| c1 | 0.153 -> 0.080 | 0.177 -> 0.143 | 0.179 -> 0.115 | 0.141 -> 0.115 |
| c2 | 0.148 -> 0.029 | 0.140 -> 0.069 | 0.128 -> 0.085 | 0.183 -> 0.068 |
| g0 | 0.245 -> 0.098 | 0.243 -> 0.096 | (not in shot) | 0.290 -> 0.136 |
| g1 | 0.190 -> 0.077 | 0.137 -> 0.114 | 0.155 -> 0.115 | 0.142 -> 0.125 |

Every figure is at or under main's in every picture. Round 16 is round 15
within half a point, except c1 and c2 at close (0.111 to 0.115 and 0.079
to 0.085; g1's lantern sits behind c2's snout there).

- Where the rest is, measured on every pixel: about half of each figure's
  lost pixels are anti-aliased blends along the 1.5-px ink (a world rule,
  `client/tests/world_tests.gd` lines 142-143); c1 loses along its flame
  crown's and glass's edges against its dark coal body; the guards lose at
  the see-through glass spikes (LL1's glass shader), along the lantern
  halo's flat strip on the ground (drawn as part of the guard by
  `tools/render/mask_pass.gd`), and where the sash crosses the red carpet.
- AC1-R-q3 lists the options outside AC1's files: (b) the fringe left out
  of Q3's mask, (c) opaque glass spikes, (d) the halo kept in the guard's
  bounds but out of Q3's seen mask. The lead answered with its default
  (a) (cycle 283): AC1 stopped tuning at round 15 and the verifier judges
  Q3 on these numbers.
- Heights (Q2) and the Q11 words are the same as main's in all four
  pictures. Round 14 had the halo out of the guard (g0 .073 to .078), but
  the guards' Q2 height fell to 34.4 against the plan's 38 within 8%, so
  round 15 reverted it.

### The card's done-when, item by item
- **Own shadow:** each figure keeps its own shadow and ground ring.
- **Q3 under 5%:** met for c0 in world, close and dusk, and for c2 in
  play. Every other figure is under main's, but over 5% (above).
- **The darker tinted rim (D29):** the outline takes half the body's
  paint (`RIM_TINT` 0.5 in `creature_model.gd`, D35's one line in
  `creature_outline.gdshader`), so its edge is a dark line of the
  figure's own tone, not a mid gray.
- **Crew told from guards at a glance:** each crew member has a collar of
  its role's colour round its neck, and a guard has none; a guard carries
  a dark sash under a gold trim, and a lantern.
- **The sneak:** each of the slice's cast has a sneak clip, made from its
  walk: slower, low on its legs and leaning in (`round3/gaits.jpg`);
  `FxMotion.model_clip` returns "sneak" for the crouch gait (M97,
  `heist_fx_tests.gd`, M98); a model without one walks. "sneak" stays in
  the shared library.
- **Outline on and off (D16):** `outline-d16.jpg` (round-3 figures, on
  main's light; LL1's soft world is not on main). **Recommendation:** keep
  the thin outline on the figures, at 1.5 px, dark in the figure's own
  tone; drop it from the world, as D16 says.
- **Shared tiles (Q4):** `ActorBuilder.spread` draws the figures on one
  tile apart, sideways on the screen; the actors' rule positions are
  unchanged.
- **A simpler figure at distance:** not needed (triangles under main's).
- **art/design/:** not edited.

### Budget (M113: won back, no exception)
| shot | heist triangles / calls, main 30a56ff | round 16 | shadow triangles, main / round 16 | frame, main / round 16 |
|---|---|---|---|---|
| heist_play | 86572 / 91 | 86164 / 89 | 66488 / 66704 | 163174 / 162982 |
| heist_world | 86262 / 90 | 85854 / 88 | 66488 / 66704 | 155720 / 155528 |
| heist_close | 78076 / 82 | 77980 / 81 | 61782 / 61998 | 142724 / 142844 |
| heist_dusk | 86310 / 90 | 85902 / 88 | 66488 / 66704 | 155768 / 155576 |

- The heist triangles (mesh and outline passes) and the draw calls are
  under main's in every shot; the mesh alone is 204 to 516 under.
- Each crew scarf is welded into its body's skinned mesh, rigid on the
  chest bone (f74d174), so it has no draw call of its own. The guard's
  sash and lantern are one mesh (`guard_gear`).
- **What rises, and why it is not an exception:** the outline passes by
  108 triangles (not counted in the budget, plan line 234) and the shadow
  triangles by 216 (cap "none set", plan line 235). Both are the welded
  scarves drawing their rim and casting their shadow with the body. In
  heist_close they put the whole frame 120 triangles over main's; it is
  192 under in the other shots. Keeping the scarves out of the shadow
  pass would need a draw call of their own, which M113 sent back. The
  round 15 tables said "fewer triangles in every shot" without these two
  counts; corrected in the README.

### Files outside the owned list (granted)
- `client/world/creature_outline.gdshader`: line 51 only (D35,
  AC1-R-rim, default "granted at merge").
- `client/tests/creature_tests.gd`: the chain to ActorTests (M89) and
  lines 113-116 (M93).
- `client/world/fx_motion.gd`: model_clip's crouch line and its doc
  comment (M97).
- `client/tests/heist_fx_tests.gd`: the crouch case expects "sneak", and
  "sneak" joins the clips a figure may be played (M98).

### Notes for the verifier
- At close, the crouched scout shows more crown than face (the lead's
  non-blocking note); not changed.
- The heist sash is a quieter accent than main's red (the lead's
  non-blocking note); kept in the heist, main's red in the portraits.
- "sneak" stays in the shared library (the lead's non-blocking note).
- The heist look applies only to a figure under a rig (`Rig` node); the
  portraits and the loose figures in `creature_tests.gd` keep main's
  colours, as test 324 there expects.
- AC1's own code review of the round 16 fixes (41d51f3, requesting-code-review): ready to merge;
  every fix is caught by a test (341 and 342 fail when any one is undone).
  Its one Important finding: 341's loose-crew ink check passed on an unset
  parameter. Fixed at 59eb6ad: the ink is set when the outline is built
  (#1A0C14 at alpha 1, the shader's own default, so no picture changes),
  the test reads an unset ink as a failure, and 343 checks a guard taken
  off the rig (main's red sash, crimson ink, no far lift).
- Its Minor findings, left as they are: the portrait guard's sash, knot
  and lantern are coarser than main's (fewer segments, one `guard_gear`
  mesh, chosen for the heist's draw calls; the portraits show it at a
  larger size), and `cast.gd` (not AC1's) builds the guard kit twice.
- Tried and reverted in the resync: a crimson sash #900C1E (its value
  matches the red carpet's), a wider ink (world rule), the halo named as
  a glow (Q2 heights).
