# AC1 actors track: progress

- Status: Yellow, blocked on 3D1-LL1-light (the card's merge order); the session waits. 3D1-AC1-actors: rounds 1 to 4 and the outline picture (D16) are on `claude/3d-actors`. The sneak is played in the scene (AC1-R6 and AC1-R8, M97 and M98).
- Progress: 0 of 1 task merged.
- Done:
  - each crew member wears a scarf that spreads into a collar, in its role's colour with an ink rim;
  - figures take their own paint in the scene;
  - figures sharing a tile are drawn apart;
  - each of the slice's cast has a sneak clip, played for the crouch gait;
  - Q3 is lower on every figure.
- Next: when 3D1-LL1-light is on main, merge main in, re-render every picture (the outline picture too) on its world, then run the full checks and the owners diff, and set `ready_sha`.
- Blocked by: 3D1-LL1-light (the card's merge order). AC1-R7 (LEAD-OV11, the outline's seam) is with the overseer, and the default applies meanwhile.
- Owner decision needed: none.

| Deliverable | Weight (h) | Status | Evidence |
|---|---:|---|---|
| 3D1-AC1-actors: characters in the scene (L5), the sneak (L6) | | claimed; rounds 1 to 4 done, waiting on 3D1-LL1-light | docs/art/3d-quality/audit/actors/README.md |

## Handoff

### Where it stands
Branch `claude/3d-actors`, started on main fb5721bd. The pictures, tables and
scores of every round are in `docs/art/3d-quality/audit/actors/README.md`:
- `before/`;
- `round1/` to `round4/` (the four heist audit pictures and `audit.json` in each);
- `round3/gaits.jpg`;
- `round4/collar.jpg`;
- `outline-d16.jpg`.

All the pictures are rendered on today's main, before 3D1-LL1-light. They are
rendered again on LL1's world before the task is marked ready.

### Scores (lines 1, 3 and 6 of the scoring sheet)
| | Line 1 outline | Line 3 grounding | Line 6 accent | Total |
|---|---:|---:|---:|---|
| before (main) | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 1 | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 2 | 1 | 1 | 1 | 3 of 6, 10 of 20 |
| round 3 | 1 | 1 | 1-2 | 3-4 of 6, 10-11 of 20 |
| round 4 | 1 | 1 | 2 | 4 of 6, 12 of 20 |

### Q3 per figure (the play shot; the card's goal is under 5%)
| figure | before | round 3 | round 4 |
|---|---|---|---|
| c0 | 0.124 | 0.067 | 0.053 |
| c1 | 0.185 | 0.154 | 0.127 |
| c2 | 0.149 | 0.108 | 0.090 |
| g0 | 0.243 | 0.121 | 0.121 |
| g1 | (not measured) | 0.135 | 0.134 |

- c0 is under 5% in the close shot (0.049) and at dusk (0.046).
- No other figure is under 5% yet. What is left is mostly the mid-gray seam
  where the outline's soft edge meets the paint (AC1-R7, sent to the
  overseer as LEAD-OV11).
- That seam belongs to `creature_outline.gdshader` and `creature_look.gdshaderinc`,
  which are not AC1's files. The default applies: best effort, numbers per
  figure here, and the verifier judges the result with the outline picture.

### The card's done-when, item by item
- **Own shadow:** each figure keeps its own shadow and ground ring. This is
  unchanged from main, and LL1-shadows' blob is kept.
- **Q3 under 5%:** met for c0 only (above). The rest waits on AC1-R7.
- **Crew told from guards at a glance:**
  - each crew member has a collar of its role's colour, edged in ink, round
    its neck, and a guard has none;
  - a guard carries a deep red sash under a gold trim, and a lantern;
  - in round 3, the guard's gear became one mesh (`guard_gear`).
- **The sneak:**
  - each of the slice's cast has a sneak clip, made from its walk: slower,
    low on its legs and leaning in (`round3/gaits.jpg`, rows walk, sneak,
    run);
  - `FxMotion.model_clip` returns "sneak" for the crouch gait (M97), and
    `heist_fx_tests.gd` expects it (M98);
  - a model without a sneak walks;
  - the crouch speed line (0.6) is main's, so a sneak plays slower than its
    clip's own pace. It is still told apart from the walk, and the feet are
    not readable at 40 px.
- **Outline on and off (D16):** see `outline-d16.jpg`. **Recommendation:**
  - keep the thin outline on the figures, at 1.5 px, dark in the figure's
    own tone;
  - drop it from the world, as D16 says;
  - without it, at the play camera, the featherkin melts into its ring and
    the guards read as smudges.
- **Shared tiles (Q4):**
  - `ActorBuilder.spread` draws the figures on one tile apart, sideways on
    the screen;
  - the spread is capped and deterministic, and the rules' positions (the
    actors' roots) are unchanged;
  - the emberling, which stood behind the guard by the vault, now shows
    beside it, its head clear.
- **A simpler figure at distance:** not needed. The triangles are under
  main's in every shot (84598 against 84694 on heist_play).
- **art/design/:** not edited.

### Budget
- heist_play has 84598 triangles against main's 84694, and 90 draw calls
  against main's 89.
- The one extra call is the crew's scarves, sharing one material. This is
  AC1-R5 way (a), granted under M93.
- The guard's gear adds no call.

### Files outside the owned list (granted)
- `client/tests/creature_tests.gd`: the chain to ActorTests (M89) and
  lines 113-116 (M93).
- `client/world/fx_motion.gd`: model_clip's crouch line and its doc comment
  (M97).
- `client/tests/heist_fx_tests.gd`: the crouch case expects "sneak", and
  "sneak" joins the clips a figure may be played (M98). The check stays
  exact.
- `client/tests/run.gd` equals main's.

### Before ready
1. 3D1-LL1-light is on main. Merge main in (no rebase).
2. Re-render `before`-matched after pictures and `outline-d16.jpg` on that
   main. Check the Q3, Q4, Q11 and budget lines against that main.
3. Run `bash tools/run_checks.sh` (start, wait, result, record), then the
   owners diff. Set `ready_sha`.
