# 3D1-AC1-actors: the rounds

Each round's four heist pictures (`heist_play`, `heist_world`, `heist_close`,
`heist_dusk`), rendered with `python3 tools/render/audit.py <dir> --only
heist_play,heist_world,heist_close,heist_dusk` at the same settings as
`before/`. Rounds 1 to 4 were rendered against main fb5721bd; for round 5,
`before/` was rendered again on main 698f0edb (D34: AC1 merges on today's
main's light). Each folder's `audit.json` holds the mask figures and the
`budget:` line.

The task is scored on lines 1 (outline), 3 (grounding) and 6 (accent) of the
scoring sheet in [`../../reference/README.md`](../../reference/README.md),
0 to 2 each, scaled to 20.

## Before (main fb5721bd; `before/` now holds main 698f0edb)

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

## Round 4

- **What I saw in round 3:** from the heist's high camera the chest band and
  its ends sit under the head, so a crew member's accent barely showed, and
  a gold scarf on the gold featherkin not at all.
- **What changed:**
  - the scarf spreads into a collar over the shoulders, wider than the chest
    (at least 2.8 chest radii), so the camera sees it from above whichever
    way the figure faces;
  - the collar is the role's colour, lightened, so it sits above the grass's
    value, edged by a broad ink rim, so it reads by its edge even where its
    colour is near the body's (the featherkin);
  - the band's lower edge is darker, and the ring has 14 sides, not 10.
- **Picture:** `round4/collar.jpg` (round 3 left, round 4 right; the close
  shot on top, the play shot below, doubled).
- **Q3 against round 3** (the play shot; every figure is at or under round 3,
  and every one is under main's):

  | figure | before | round 3 | round 4 |
  |---|---|---|---|
  | c0 | 0.124 | 0.067 | 0.053 |
  | c1 | 0.185 | 0.154 | 0.127 |
  | c2 | 0.149 | 0.108 | 0.090 |
  | g0 | 0.243 | 0.121 | 0.121 |
  | g1 | (not measured) | 0.135 | 0.134 |

  c0 is under 5% in the close shot (0.049) and at dusk (0.046).
- **Trial and error.** The collar in the plain role colour raised Q3 (c2 to
  0.148), because its mid value sits on the grass's. Lightened by 0.25 it
  came to 0.134, and by 0.4 to 0.103, but the featherkin's pale gold collar
  then vanished into its body. The broad ink rim fixed both.
- Heights and Q11 are unchanged.
- **Budget.** 84598 triangles against main's 84694, and 90 draw calls, as in
  round 3: the collar is part of the scarf's mesh.
- **Line 1: 1.** Q3 is lower again, but only c0 is near 5%.
- **Line 3: 1.** Unchanged.
- **Line 6: 2.**
  - At the play camera each crew member has a ring of colour and ink round
    the neck, and a guard has none: crew are told from guards by the figure
    itself, not only by the ground ring.
  - The tidewalker's mint collar reads best. The featherkin's reads by its
    ink edge more than by its colour.
- **Total: 4 of 6, 12 of 20.**
- **Still missing:**
  - Q3 under 5% on every figure (AC1-R7);
  - the sneak played in the scene (AC1-R8);
  - the pictures re-rendered on LL1's world before ready.

## Round 5 (on main 698f0edb, D34)

- **Why:** 3D1-LL1-light is parked (D34), so AC1 merges on today's main's
  light. Main was merged in (no rebase) and `before/` was rendered again on
  it with the same settings.
- **What changed:**
  - the guard's sash is a deeper red (#761222), so its value sits well under
    the grass's;
  - each figure's far floor is 0.72, so the shaded side of the body does not
    sink to the ground's mid gray;
  - **tried and reverted:** naming the guard's halo as a blob cut the guards'
    Q2 height from 39 to 34 points, past the 8% tolerance;
  - **tried and dropped:** an ink pass on the guard's glass body (AC1-R10).
    It took g0 and g1 down about one point more, but cost one outline pass
    per guard (+4 draw calls and +1440 triangles on heist_play), so the
    budget went past main's. Without a grant before the full checks, the
    default applied: the code and its test were removed.
- **Pictures:** `round5/` (the four heist pictures and `audit.json`, main
  698f0edb); `round5/compare_play.jpg` (the play shot's middle, before left,
  round 5 right); `round5/lost.jpg` and `before/lost_before.jpg` (the
  figure pixels Q3 counts as lost, in red).
- **Q3 against the new `before/`** (main 698f0edb; the card's goal is under
  5%):

  | figure | play before | play r5 | world before | world r5 | close before | close r5 | dusk before | dusk r5 |
  |---|---|---|---|---|---|---|---|---|
  | c0 | 0.138 | 0.055 | 0.123 | 0.055 | 0.142 | **0.049** | 0.048 | **0.046** |
  | c1 | 0.153 | 0.140 | 0.182 | 0.136 | 0.186 | 0.112 | 0.142 | 0.112 |
  | c2 | 0.148 | **0.033** | 0.157 | 0.091 | 0.136 | 0.092 | 0.158 | 0.083 |
  | g0 | 0.245 | 0.117 | 0.243 | 0.117 | | | 0.302 | 0.157 |
  | g1 | 0.197 | 0.106 | 0.135 | 0.133 | 0.150 | 0.136 | 0.142 | 0.136 |

  Every figure is at or under main's in every picture. g0 is out of the
  close shot.
- **Where the rest of Q3 is.** The lost pixels (`round5/lost.jpg`) lie
  mostly inside the figure, where the body paint's own value is near the
  lit grass's (the tidewalker's mint, the guard's pale glass). The
  outline's edge ring holds about 20 to 25% of them. A darker rim alone
  (AC1-R9, withdrawn) would not bring c1, g0 or g1 under 5%: that needs
  the value decision of AC1-R7 (LEAD-OV11, D29).
- **Heights and Q11** are the same as main's in all four pictures.
- **Budget** (triangles / draw calls, shadow passes included):

  | shot | main 698f0edb | round 5 |
  |---|---|---|
  | heist_play | 84934 / 90 | 84838 / 91 |
  | heist_world | 84624 / 89 | 84528 / 90 |
  | heist_close | 76438 / 81 | 76654 / 83 |
  | heist_dusk | 84672 / 89 | 84576 / 90 |

  - Shadow triangles are the same as main's in every shot.
  - Each crew member's scarf is its own draw call (three); the guard's sash
    and lantern are one mesh (`guard_gear`), one call fewer per guard seen.
    The net is +1 call where both guards are seen (play, world, dusk), and
    +2 calls and +216 triangles in the close shot, where only g1 is seen.
    This was so in round 4 too (M93, AC1-R5 way (a)).
  - The frame stays far inside the heist's 150 calls.
- **Line 1: 1.** Q3 is roughly halved on most figures, and c0 and c2 are
  at or near 5% in one shot or more, but c1 and the guards stay over 10%.
- **Line 3: 1.** Each figure has its shadow and ring, and the bodies no
  longer read washed pale; the guards are still pale against the lit grass.
- **Line 6: 2.** As round 4: the crew's collars, and the guards' deeper
  sash under its gold trim.
- **Total: 4 of 6, 12 of 20.**
- **Still missing:** Q3 under 5% on every figure (AC1-R7).
- **The outline picture** (`outline-d16.jpg`) shows round-3 figures on main
  fb5721bd. The outline itself has not changed since (AC1 does not own its
  shader), so its recommendation stands; it is not rendered again, because
  LL1's soft world it was to be rendered on is parked (D34).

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
