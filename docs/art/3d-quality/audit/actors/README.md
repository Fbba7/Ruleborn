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

## Round 3

- **What changed:**
  - a light kind's shaded side is held well up at 40 px (a higher far floor);
  - a dark kind is exposed lower still, so the emberling's mid tones leave the
    ground's gray;
  - the guard's sash is a deep red under a gold trim, set lower on the body,
    and its lantern and sash are one mesh (`guard_gear`), so the guard adds no
    draw call;
  - the crew's scarf is wider (at least 9% of the figure's height) with
    longer ends;
  - each of the slice's cast has a sneak clip: slower than its walk, low on
    its legs and leaning in (`round3/gaits.jpg`: rows walk, sneak, run).
- **Q3 against before** (the play shot; every figure is better):

  | figure | before | round 3 |
  |---|---|---|
  | c0 | 0.124 | 0.067 |
  | c1 | 0.185 | 0.154 |
  | c2 | 0.149 | 0.108 |
  | g0 | 0.243 | 0.121 |
  | g1 | (not measured) | 0.135 |

  In the close shot, c0 goes from 0.142 to 0.072, and at dusk g0 goes from
  0.305 to 0.146 and c2 from 0.158 to 0.097.
- Heights and Q11 are unchanged.
- **Budget.** heist_play has 90 draw calls against main's 89: the scarves
  share one draw call (AC1-R5 (a)), and the guard's gear adds none.
  Triangles are as in round 2, at or under main's.
- **Q4.** The emberling, which stood behind the guard by the vault, now
  shows beside it, its head clear.
- **Line 1: 1.** Every figure's Q3 is about halved, but none is under 5%.
  What is left is mostly the seam where the ink meets the paint (AC1-R7).
- **Line 3: 1.** Unchanged: each figure has its own shadow and ring.
- **Line 6: 1-2.**
  - At the play camera the guard is told by its red sash and its lantern.
  - The tidewalker's green scarf reads.
  - The featherkin's scarf is weak: an orange-red on an orange body.
  - The sneak is not yet played in the scene (AC1-R6).
- **Total: 3-4 of 6, 10-11 of 20.**
- **Still missing:**
  - Q3 under 5%, which needs the outline seam answered (AC1-R7);
  - a scarf colour held apart from the body's own hue;
  - the sneak used in the scene;
  - the outline on/off picture (D16).

## The outline on and off (D16)

`outline-d16.jpg` shows the round-3 figures with the thin outline (left) and
without it (right). It is noon, at the close camera (7 tiles, top) and the
play camera (15 tiles, bottom). Everything else is the same.

- **Without the outline at the play camera:**
  - the featherkin melts into its gold ring;
  - the tidewalker and the glass golem lose their edges against the lit
    grass;
  - the guards by the vault and by the hedge read as pale smudges.
- **With it,** each figure is a closed shape at 40 px. It is also the one
  thing that sets the figures apart from the softly shaded, ink-free world
  of D16.
- **Its cost** is the mid-gray seam where the ink's soft edge meets the
  paint. It is most of the Q3 that is left (AC1-R7).
- **Recommendation: keep the thin outline on the figures,** at 1.5 px, dark
  in the figure's own tone (the guard's ink a deep red). Drop it from the
  world, as D16 says. D28 keeps the kit's ink for now, so for the time being
  figures and kit share the outline. Once the kit is replaced, the outline
  is what marks a figure.
- **Still to do:** this picture is on today's main, before 3D1-LL1-light. It
  will be rendered again on LL1's soft world before the task is marked
  ready.
