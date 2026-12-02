# 3D1-AC1-actors: the rounds

Each round's four heist pictures (`heist_play`, `heist_world`, `heist_close`,
`heist_dusk`), rendered with `python3 tools/render/audit.py <dir> --only
heist_play,heist_world,heist_close,heist_dusk` at the same settings as
`before/` (main fb5721bd). Each folder's `audit.json` holds the mask figures
and the `budget:` line.

The task is scored on lines 1 (outline), 3 (grounding) and 6 (accent) of the
scoring sheet in [`../../reference/README.md`](../../reference/README.md),
0 to 2 each, scaled to 20.

## Before (main fb5721bd)

- **Line 1, outline: 1.** Each figure has its ink line, but at play size a
  dark kind (the emberling) sinks into the carpet and the guard by the vault
  hides the crew member on its tile.
- **Line 3, grounding: 1.** Each figure has its own shadow and a ring, but the
  figures read washed pale, lifted toward white.
- **Line 6, accent: 1.** The role's colour is only in the ground ring; a crew
  member's body carries no accent of its own.
- **Total: 3 of 6, 10 of 20 (below).** Q3 worst: c0 0.12-0.14, g0 0.24-0.31.

## Round 1

- A crew member wears a scarf in its role's colour. Under an actor's rig a
  kind takes its own paint's colour, with no lift toward white. Figures that
  share a tile are drawn apart, sideways on the screen.
- **Line 1: 1.** The emberling now shows beside the guard, not behind it, but
  dark kinds still sink.
- **Line 3: 1.** The figures are less washed out, but they sit closer to the
  ground's gray.
- **Line 6: 1.** The scarf shows at the close camera but is small at 40 px.
- **Total: 3 of 6, 10 of 20.**
- **Still missing:** a light kind sits nearer the ground's gray at play size;
  the scarf is thin.

## Round 2

- In the scene a light kind keeps the far lifts, and a guard is lifted more
  than the crew. A dark kind is exposed lower, with no far lift. The gear is
  trimmed so the triangles are at or under main's in every shot.
- **Q3 against before.** Every figure is better or within 0.03:
  - c0 0.12-0.14 → 0.05-0.06;
  - g0 0.24-0.31 → 0.18-0.20;
  - dusk c1 +0.011.
- Heights and Q11 are unchanged.
- **Budget.** Triangles are at or under main's in every shot. Draw calls are
  +3, one per scarf; this is pending with the lead as AC1-R5.
- **Line 1: 1.** The figures stand off the grass by value, but a seam of
  mid-gray runs along each body's edge, where the ink meets the paint.
- **Line 3: 1.** Unchanged: own shadow and ring.
- **Line 6: 1.** Unchanged.
- **Total: 3 of 6, 10 of 20.**
- **Still missing (the round-3 targets):**
  - **Q3 is over 5%** for every figure but c0. The lost pixels are:
    - the seam between ink and paint;
    - the emberling's mid tones on the red carpet;
    - the glass golem's pale, see-through edges and its lantern's glow.
  - **The scarf** needs a larger, more saturated shape to read at 40 px.
