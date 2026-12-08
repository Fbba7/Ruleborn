# AC1 actors track: progress

- Status: Green. Ready at `579a6e1f` (D34): main 698f0edb merged in, pictures rendered on it, full checks PASS (07:57Z), owners diff clean. Waiting for the verifier.
- Progress: 0 of 1 task merged.
- Done:
  - each crew member wears a scarf that spreads into a collar, in its role's colour with an ink rim;
  - a guard wears a deep red sash under a gold trim and carries a lantern;
  - figures take their own paint in the scene;
  - figures sharing a tile are drawn apart;
  - each of the slice's cast has a sneak clip, played for the crouch gait;
  - Q3 is lower than main's on every figure, in every picture.
- Next: the lead's verifier (blind comparison on heist_play); AC1 answers a send-back if one comes.
- Blocked by: nothing. AC1-R7 (LEAD-OV11, Q3 under 5%) is with the overseer, and the default applies.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-AC1-actors: characters in the scene (L5), the sneak (L6) | | rounds 1 to 5 done, on main 698f0edb | docs/art/3d-quality/audit/actors/README.md |

## Handoff

### Where it stands
Branch `claude/3d-actors`, started on main fb5721bd, with main 698f0edb
merged in (no rebase). D34: AC1 merges on today's main's light while
3D1-LL1-light is parked, rated by its own blind comparison.

The pictures, tables and scores of every round are in
`docs/art/3d-quality/audit/actors/README.md`:
- `before/`: main 698f0edb, the four heist audit pictures, `audit.json` and
  `lost_before.jpg`;
- `round5/`: the after pictures, same settings, `audit.json`, `lost.jpg` and
  `compare_play.jpg` (before left, after right);
- `round1/` to `round4/`, `round3/gaits.jpg`, `round4/collar.jpg` and
  `outline-d16.jpg`: the earlier rounds, on main fb5721bd.

The main picture for the blind comparison is `heist_play`
(`before/heist_play.jpg` against `round5/heist_play.jpg`).

### Scores (lines 1, 3 and 6 of the scoring sheet)
| | Line 1 outline | Line 3 grounding | Line 6 accent | Total |
|---|---:|---:|---:|---|
| before (main) | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 1 | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 2 | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 3 | 1 | 1 | 1-2 | 3-4 of 6, 10-11 of 20 |
| round 4 | 1 | 1 | 2 | 4 of 6, 12 of 20 |
| round 5 | 1 | 1 | 2 | 4 of 6, 12 of 20 |

**What is missing for a higher score:**
- line 1: Q3 under 5% on every figure. Only c0 is under 5% (close 0.049,
  dusk 0.046) and c2 in the play shot (0.033). c1 and the guards stay
  over 10%;
- line 3: the guards' pale glass still reads light against the lit grass.

### Q3 per figure (main 698f0edb -> round 5; the card's goal is under 5%)
| figure | play | world | close | dusk |
|---|---|---|---|---|
| c0 | 0.138 -> 0.055 | 0.123 -> 0.055 | 0.142 -> 0.049 | 0.048 -> 0.046 |
| c1 | 0.153 -> 0.140 | 0.182 -> 0.136 | 0.186 -> 0.112 | 0.142 -> 0.112 |
| c2 | 0.148 -> 0.033 | 0.157 -> 0.091 | 0.136 -> 0.092 | 0.158 -> 0.083 |
| g0 | 0.245 -> 0.117 | 0.243 -> 0.117 | (not in shot) | 0.302 -> 0.157 |
| g1 | 0.197 -> 0.106 | 0.135 -> 0.133 | 0.150 -> 0.136 | 0.142 -> 0.136 |

- Most of what is left lies inside the figure, where the body paint's
  value is near the lit grass's. The outline's edge ring holds about 20 to
  25% of it. Bringing every figure under 5% needs the value decision of
  AC1-R7 (LEAD-OV11, D29). The default applies: best effort, the numbers
  per figure here, and the verifier judges it with the pictures.
- Heights (Q2) and the Q11 words are the same as main's in all four
  pictures.

### The card's done-when, item by item
- **Own shadow:** each figure keeps its own shadow and ground ring.
  Shadow triangles are the same as main's in every shot.
- **Q3 under 5%:** met for c0 in the close and dusk shots, and for c2 in
  the play shot. Every other figure is under main's, but over 5% (above).
- **Crew told from guards at a glance:**
  - each crew member has a collar of its role's colour, edged in ink, round
    its neck, and a guard has none;
  - a guard carries a deep red sash (#761222) under a gold trim, and a
    lantern, as one mesh (`guard_gear`).
- **The sneak:**
  - each of the slice's cast has a sneak clip, made from its walk: slower,
    low on its legs and leaning in (`round3/gaits.jpg`, rows walk, sneak,
    run);
  - `FxMotion.model_clip` returns "sneak" for the crouch gait (M97), and
    `heist_fx_tests.gd` expects it (M98);
  - a model without a sneak walks.
- **Outline on and off (D16):** see `outline-d16.jpg` (round-3 figures; the
  outline has not changed since). **Recommendation:** keep the thin outline
  on the figures, at 1.5 px, dark in the figure's own tone; drop it from
  the world, as D16 says.
- **Shared tiles (Q4):** `ActorBuilder.spread` draws the figures on one tile
  apart, sideways on the screen, capped and deterministic; the actors'
  rule positions are unchanged.
- **A simpler figure at distance:** not needed (triangles under main's in
  play, world and dusk).
- **art/design/:** not edited.

### Budget (M93: stated, not hidden)
| shot | main 698f0edb (triangles / calls) | round 5 |
|---|---|---|
| heist_play | 84934 / 90 | 84838 / 91 |
| heist_world | 84624 / 89 | 84528 / 90 |
| heist_close | 76438 / 81 | 76654 / 83 |
| heist_dusk | 84672 / 89 | 84576 / 90 |

- Each crew member's scarf is one draw call (three). The guard's sash and
  lantern are one mesh, one call fewer per guard seen (AC1-R5 way (a),
  M93). The net is +1 call where both guards are seen, and +2 calls and
  +216 triangles in the close shot, where only g1 is seen. Round 4 was the
  same.
- Triangles are under main's in play, world and dusk. Shadow triangles are
  equal everywhere. The frame stays far inside the heist's 150 calls.
- The guards' glass ink (AC1-R10) was dropped: it cost +4 calls and +1440
  triangles on heist_play.

### Files outside the owned list (granted)
- `client/tests/creature_tests.gd`: the chain to ActorTests (M89) and
  lines 113-116 (M93).
- `client/world/fx_motion.gd`: model_clip's crouch line and its doc comment
  (M97).
- `client/tests/heist_fx_tests.gd`: the crouch case expects "sneak", and
  "sneak" joins the clips a figure may be played (M98). The check stays
  exact.
- `client/tests/run.gd` equals main's.

### Withdrawn requests
- AC1-R9 (the outline's shader): withdrawn. The edge ring holds only about
  20 to 25% of the lost pixels, so it would not bring the figures under 5%.
- AC1-R10 (the guards' glass ink): withdrawn; its default applied (code and
  test removed, budget back under main's triangles).
