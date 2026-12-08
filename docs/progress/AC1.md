# AC1 actors track: progress

- Status: Ready at `8f0dff6d` (full checks passed, 18:52Z). A resync on M122, at round 20 (`e1e47a07`, the sash), main 5516c5a6 merged in, the code review's comment fixes on top (`bdb8cb0c`). The sash is saturated and off the carpet, the triangles and draw calls are under main's in every column, c2's head at play reads 0.909. Q3 is under main's on every figure, by a third to two-thirds, but under 5% in only 5 of 19 readings.
- Progress: 0 of 1 task merged.
- Done:
  - each crew member wears a scarf that spreads into a collar, in its role's colour, welded into its body mesh (no draw call of its own, M113), and the chest triangles it hides are culled (no net triangles, M122 (3));
  - a guard wears a saturated magenta sash (#A6008E) under a gold trim in the heist, main's red sash in the portraits, and carries a lantern whose halo is a disc under its light, as one mesh;
  - the outline is a darker rim tinted by the figure's own paint (D29, D35's one granted line);
  - figures take their own paint in the scene, with per-kind value settings;
  - figures sharing a tile are drawn apart (wider at play since round 17);
  - each of the slice's cast has a sneak clip, played for the crouch gait;
  - Q3 is lower than main's on every figure, in every picture.
- Next: the lead's verifier at `ready_sha` 8f0dff6d.
- Blocked by: nothing.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-AC1-actors: characters in the scene (L5), the sneak (L6) | 16 | rounds 1 to 20 done; round 20 against main 30a56ff (render inputs unchanged up to f376b4d5) | docs/art/3d-quality/audit/actors/README.md |

## Handoff

### Where it stands
Branch `claude/3d-actors`, started on main fb5721bd, with main merged in
(no rebase) up to f376b4d5 (`d2a75e72`). D34: AC1 merges on today's
main's light, rated by its own blind comparison. The verifier sent round
16 back (M122): the guard's dark sash was lost on the carpet in the blind
pair, Q3 was under 5% in 5 of 19 readings, c2's head at play read under
0.80, and the scarves cost triangles over main's. Rounds 17 to 20 answer
it:
- **(1) the sash:** a saturated magenta (#A6008E), its hue moved off the
  carpet's, not desaturated. The heist draws it at about half its value
  (luma 42 to 45 on a carpet of 74 to 108 at close), so round 20 set it a
  step below the carpet's value; round 19's brighter magenta (#C8187A)
  landed on the carpet's value at dusk and close.
- **(2) Q3 under 5%:** not met everywhere (below).
- **(3) the budget:** under main's in every column of every shot, the
  outline and shadow passes included; no extra draw call.
- **(4) c2's head at play:** 0.909.

The pictures, tables and scores of every round are in
`docs/art/3d-quality/audit/actors/README.md`, section "Rounds 17 to 20":
- `before/`: main 30a56ff (no render input changed on main since, up to
  f376b4d5), the four heist audit pictures, `audit.json` and
  `lost_before.jpg`;
- `round20/`: the after pictures, same settings, `audit.json` and
  `lost.jpg`; `round17/` to `round19/` the same for those rounds;
- `round16/`, `round15/` (`compare_play.jpg`), `round1/` to `round5/`,
  `round3/gaits.jpg`, `round4/collar.jpg` and `outline-d16.jpg`: the
  earlier rounds.

The main picture for the blind comparison is `heist_play`
(`before/heist_play.jpg` against `round20/heist_play.jpg`).

### Scores (lines 1, 3 and 6 of the scoring sheet)
| | Line 1 outline | Line 3 grounding | Line 6 accent | Total |
|---|---:|---:|---:|---|
| before (main) | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 5 | 1 | 1 | 2 | 4 of 6, 12 of 20 |
| round 16 | 1 | 1 | 2 | 4 of 6, 13 of 20 |
| round 17 | 1 | 1 | 2 | 4 of 6, 13 of 20 |
| round 18 | 1 | 1 | 2 | 4 of 6, 13 of 20 |
| round 19 | 1 | 1 | 2 | 4 of 6, 13 of 20 |
| round 20 | 1 | 1 | 2 | 4 of 6, 13 of 20 |

**What is missing for a higher score:**
- line 1: Q3 under 5% on every figure (c1 and c2 off play, c0 at play,
  both guards);
- line 3: the guards' pale glass still sits close to the lit grass's
  value;
- line 6: scored 2; the sash reads as a saturated magenta in every
  picture, apart from the carpet by hue and by value.

### Q3 per figure (main 30a56ff -> round 20; the card's goal is under 5%)
| figure | play | world | close | dusk |
|---|---|---|---|---|
| c0 | 0.138 -> 0.057 | 0.124 -> 0.044 | 0.141 -> 0.028 | 0.050 -> 0.037 |
| c1 | 0.152 -> 0.041 | 0.177 -> 0.101 | 0.179 -> 0.083 | 0.141 -> 0.091 |
| c2 | 0.148 -> 0.021 | 0.140 -> 0.066 | 0.128 -> 0.059 | 0.183 -> 0.069 |
| g0 | 0.245 -> 0.097 | 0.243 -> 0.096 | (not in shot) | 0.290 -> 0.102 |
| g1 | 0.190 -> 0.068 | 0.137 -> 0.083 | 0.155 -> 0.063 | 0.141 -> 0.079 |

Every figure is under main's in every picture, by a third to two-thirds,
and under round 16's in 17 of 19 readings. Five of nineteen are under 5%.

- **Where the rest is**, measured pixel by pixel: about half of a guard's
  lost pixels (3 to 4% of the figure) are anti-aliased pixels on the
  inner ink lines and part borders. Between the bright body and the dark
  ink one pixel's blend crosses the ground's gray. They are inside the
  figure, not on its edge, on every figure with ink lines; making the
  body darker or lighter moves them and does not remove them. The rest
  are the guard's glass spikes against the ground and its shaded side at
  dusk. Round 18 took the halo's square quad out (its clear corners
  counted as the guard); round 19 ended the disc where its glow stops
  lifting the ground.

### The card's done-when, item by item
- **Own shadow:** each figure keeps its own shadow and ground ring.
- **Q3 under 5%:** met in 5 of 19 readings (c0 in world, close and dusk,
  c1 and c2 at play). Every other reading is under main's, but over 5%.
- **The darker tinted rim (D29):** the outline takes half the body's
  paint (`RIM_TINT` 0.5 in `creature_model.gd`, D35's one line in
  `creature_outline.gdshader`), so its edge is a dark line of the
  figure's own tone, not a mid gray.
- **Crew told from guards at a glance:** each crew member has a collar of
  its role's colour round its neck, and a guard has none; a guard carries
  a saturated magenta sash under a gold trim, and a lantern.
- **The sneak:** each of the slice's cast has a sneak clip, made from its
  walk: slower, low on its legs and leaning in (`round3/gaits.jpg`);
  `FxMotion.model_clip` returns "sneak" for the crouch gait (M97,
  `heist_fx_tests.gd`, M98); a model without one walks. "sneak" stays in
  the shared library.
- **Outline on and off (D16):** `outline-d16.jpg`. **Recommendation:**
  keep the thin outline on the figures, at 1.5 px, dark in the figure's
  own tone; drop it from the world, as D16 says.
- **Shared tiles (Q4):** `ActorBuilder.spread` draws the figures on one
  tile apart, sideways on the screen; the actors' rule positions are
  unchanged. Every head reads 0.909 or more in every picture.
- **A simpler figure at distance:** not needed (triangles under main's).
- **art/design/:** not edited.

### Budget (M122 (3): under main's, no exception)
| shot | heist triangles / calls, main 30a56ff | round 20 | shadow triangles, main / round 20 | frame, main / round 20 |
|---|---|---|---|---|
| heist_play | 86572 / 91 | 85332 / 89 | 66488 / 65836 | 163174 / 161282 |
| heist_world | 86262 / 90 | 85022 / 88 | 66488 / 65836 | 155720 / 153828 |
| heist_close | 78076 / 82 | 77130 / 81 | 61782 / 61130 | 142724 / 141126 |
| heist_dusk | 86310 / 90 | 85070 / 88 | 66488 / 65836 | 155768 / 153876 |

- Mesh and outline passes, shadow pass and frame are all under main's.
  Each crew scarf is welded into its body's skinned mesh, rigid on the
  chest bone, and the chest triangles it hides are culled when it is
  welded (`merge_into_body`), so it has no draw call and no net
  triangles. The guard's sash, lantern and halo are one mesh
  (`guard_gear`).
- The halo disc is 20 triangles per guard where main's quad was 2. The
  figures above are measured on the rendered heist with both guards in
  it, so they include it.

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
- **Q3 and the ink lines:** what is left of Q3 is mostly the
  anti-aliased pixels of the inner ink lines (above). Should Q3 count
  them? Leaving them out would be a change to `tools/render/` (not
  AC1's files); AC1 has not touched it.
- **Q2 heights:** the guards measure 34.4 (g0) and 35.0 (g1) px at world
  (round 17: 38.9 and 39.6, its wider halo counted in the guard's
  bounds); the bodies are unchanged. The plan sets no size target for Q2
  (section 4.2, D3), but mask.md's "Tolerances" row says "each end
  within 8% of the plan's range" (guards 38): g0 is just under 34.96.
  `audit.py compare` applies its 8% run against run, so no check flags
  it. Round 16 measured 34.4 for the same body.
- **g1's shadow at play (non-blocking, M122):** the measure counts 48 px
  of it from round 17 on, against round 16's 922 (Q12; c0, c1, c2 and g0
  steady). It fell with round 17's wider spread at play, which moved g1
  onto the red alarm tiles. In the picture the shadow is still there, a
  dark patch to g1's right on those tiles; only 48 of its pixels are
  tagged as g1's shadow in the id pass. The cause is not pinned down
  further.
- **AC1's code review of rounds 17 to 20** (requesting-code-review, on
  the diff of `client/` and `tools/` since 59eb6add): no correctness
  bug. Its findings:
  - the halo's 20 triangles per guard are not covered by a unit test
    (rule 6's check compares the crew body only); the measured budget
    above includes them, and stays under main's;
  - the scarf's culling is chosen once, at the bind pose, in the chest
    bone's frame; a strong head nod could lift culled neck triangles
    above the band's top (margin 0.08 of the band). A risk, not checked
    in an animated clip yet; worth a look there;
  - an orphaned doc comment and stale "deep / dark sash" wording: fixed
    (comments only, no picture changes);
  - the halo is cut at r = 0.82, where the glow's alpha is about 0.10:
    deliberate (round 19), so the rim no longer reads as lost. Look for
    a visible ring in the pictures.
- At close, the crouched scout shows more crown than face (the lead's
  earlier non-blocking note); not changed.
- The heist look applies only to a figure under a rig (`Rig` node); the
  portraits and the loose figures in `creature_tests.gd` keep main's
  colours, as test 324 there expects.
- Tried and reverted: a crimson sash #900C1E (its value matches the red
  carpet's), round 19's brighter magenta #C8187A (on the carpet's value
  at dusk and close), a wider ink (world rule), the halo named as a glow
  (Q2 heights).
