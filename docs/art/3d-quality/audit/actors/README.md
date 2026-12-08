# 3D1-AC1-actors: the rounds

Each round's four heist pictures (`heist_play`, `heist_world`, `heist_close`,
`heist_dusk`), rendered with `python3 tools/render/audit.py <dir> --only
heist_play,heist_world,heist_close,heist_dusk` at the same settings as
`before/`. Rounds 1 to 4 were rendered against main fb5721bd; for round 5,
`before/` was rendered again on main 698f0edb (D34: AC1 merges on today's
main's light), and for rounds 6 to 16 again on main 30a56ff (the resync of
M113 and M116; main has no render input changed since, up to 208ad51).
Each folder's `audit.json` holds the mask figures and the
`budget:` line.

The task is scored on lines 1 (outline), 3 (grounding) and 6 (accent) of the
scoring sheet in [`../../reference/README.md`](../../reference/README.md),
0 to 2 each, scaled to 20.

## Before (main fb5721bd; `before/` now holds main 30a56ff)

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

## Rounds 6 to 15 (resync on M113 and M116, main 30a56ff)

- **Why:** M113 sent the task back for its extra draw calls; M116 asked for
  Q3 under 5% on every figure in every picture. D35 granted D29's darker
  tinted rim as one line of LL1's outline shader (AC1-R-rim). `before/` was
  rendered again on main 30a56ff with the same settings.
- **What changed, by round** (rounds 6 to 8 and 12 to 13 were renders of
  settings that were tuned on and not kept on their own):
  - **round 6** (f74d174): each crew scarf is welded into its body mesh,
    rigid on the chest bone, so it costs no draw call. This wins back
    M113's calls (below);
  - **round 9** (84f751f): the tinted rim of D35. The ink takes half the
    body's paint (`RIM_TINT` 0.5), so a figure's edge is a dark line of
    its own tone, not a mid gray. Also the emberling's scarf glows, so its
    accent reads on a dark coal body; the guard's sash is darker
    (#4C0A18, under its gold trim #F2C25C); and a per-kind scene setting
    (exposure, far floor, flatten) lifts or holds each body's value off
    the lit grass;
  - **rounds 10 and 11** (7f35cc1): the guard's gear is not lifted toward
    white with the body, and the glass golem's shade is flatter and its
    glass opaque in the scene;
  - **round 14** (140491c): a lighter glass golem body in the scene, and
    the dark sash on the guard's unlifted gear;
  - **round 15** (3a2d006): reverts f07ff29. Naming the guard lantern's
    halo as a glow took it out of the guard's bounds, and the guards' Q2
    height fell from 38.9 to 34.4 points, past the plan's 38 within 8%
    (as in round 5). The guards' Q3 rises again by 2 to 4 points: the
    halo's quad, flat on the ground, counts as part of the guard.
  - **tried and reverted:** a crimson sash #900C1E (its value matches the
    red carpet's, so g1 got worse on play); a wider ink (the 1.5 px is a
    world rule, `client/tests/world_tests.gd`).
- **Pictures:** `round15/` (the four heist pictures and `audit.json`,
  rendered from the tree of 3a2d006; its `audit.json` names head 3d1684c,
  the commit the render was run from, whose render inputs are 3a2d006's); `round15/compare_play.jpg` (the play
  shot's figures, main left, round 15 right); `round15/lost.jpg` and
  `before/lost_before.jpg` (each figure of the play shot, then the same
  with the pixels Q3 counts as lost in magenta, four times enlarged).
- **Q3, main 30a56ff against round 15** (the card's goal is under 5%):

  | figure | play main | play r15 | world main | world r15 | close main | close r15 | dusk main | dusk r15 |
  |---|---|---|---|---|---|---|---|---|
  | c0 | 0.138 | 0.063 | 0.124 | **0.046** | 0.141 | **0.033** | 0.050 | **0.041** |
  | c1 | 0.153 | 0.080 | 0.177 | 0.144 | 0.179 | 0.111 | 0.141 | 0.115 |
  | c2 | 0.148 | **0.030** | 0.140 | 0.070 | 0.128 | 0.079 | 0.183 | 0.068 |
  | g0 | 0.245 | 0.098 | 0.243 | 0.096 | | | 0.290 | 0.135 |
  | g1 | 0.190 | 0.077 | 0.137 | 0.114 | 0.155 | 0.119 | 0.142 | 0.125 |

  Every figure is under main's in every picture, by about half on most.
  The 5% goal is met by c0 in world, close and dusk and by c2 in play only
  (AC1-R-q3).
- **Where the rest of Q3 is,** measured on every pixel:
  - about half of each figure's lost pixels are anti-aliased blends along
    the 1.5-px ink and at dark-bright joins, whose value crosses the
    ground's whatever the paint;
  - c1, the emberling, loses most along its flame crown's and glass's
    edges against its dark coal body;
  - the guards lose at the glass spikes (LL1's glass shader draws them
    see-through), along the halo's strip on the ground (the mask pass
    draws the flat quad as part of the guard), and where the sash crosses
    the red carpet;
  - in heist_close, g1's lantern sits behind c2's snout and moves c2's Q3.
- **Heights and Q11** are the same as main's in all four pictures.
- **Budget** (heist triangles, mesh and outline passes / draw calls,
  shadow passes included; the shadow triangles are counted apart, below):

  | shot | main 30a56ff | round 15 |
  |---|---|---|
  | heist_play | 86572 / 91 | 86164 / 89 |
  | heist_world | 86262 / 90 | 85854 / 88 |
  | heist_close | 78076 / 82 | 77980 / 81 |
  | heist_dusk | 86310 / 90 | 85902 / 88 |

  Fewer heist triangles and fewer calls than main's in every shot, with
  no budget exception (M113). Two counts rise, which this table does not
  show (corrected at round 16, measured the same there): the outline
  passes by 108 triangles (the welded scarves' rims; outline triangles are
  not counted in the budget, plan line 234), and the shadow triangles by
  216 (each welded scarf now casts with its body; the shadow cap is "none
  set", plan line 235). In heist_close the whole frame is 120 triangles
  over main's for those two; in the other three shots it is 192 under.
- **Line 1: 1.** The rim reads as a dark line of each figure's own tone,
  and Q3 is about half of main's, but c1 and the guards stay near 10%.
- **Line 3: 1.** Each figure has its shadow and ring, and the bodies hold
  their value off the lit grass; the guards' pale glass still sits close
  to it.
- **Line 6: 2.** The crew's collars and the emberling's glowing scarf. The
  guard's dark sash under its gold trim is a quieter accent than main's red
  sash (as the lead noted of #761222): in `compare_play.jpg` main's guard
  reads by its red band, round 15's by its outline and paler body.
- **Total: 4 of 6** (13 of 20 on the sheet's scale), the same lines as
  round 5.
- **Still missing:** Q3 under 5% on c1, g0 and g1 in every picture, and on
  c0 and c2 in some. The options are in AC1-R-q3: the fringe left out of
  Q3's mask, the halo drawn out of the guard's seen mask, or opaque glass
  spikes, none of them in AC1's files.

## Round 16 (review fixes, main 208ad51)

- **Why:** the resync's own code review (requesting-code-review, before
  the hand-off) found that the heist look leaked into the portraits, and
  that a welded scarf and the glass floor could be rebuilt in the wrong
  order. Fixed at 41d51f3, re-rendered at 377c725 with the same settings,
  main merged in up to 208ad51 (docs only since 2baca5e; no render input
  changed).
- **What changed:**
  - **the heist look stays in the heist.** A figure takes the scene look
    only under a rig. The portraits (`stage_scout.gd`, `stage_hero.gd`)
    keep main's look: the guard's red sash (#D63A40), main's guard ink
    (#4A0A14 in a portrait, #2A0510 in the heist), a full-strength ink and
    main's far value. The heist keeps the dark sash (#4C0A18,
    `CreatureGear.HEIST_SASH`) and the tinted rim. A figure taken off its
    rig goes back to the portrait look;
  - **the glass floor and the weld:** the glass golem's floored glass is
    built with the scarf unwelded, then the scarf is welded again, so
    neither undoes the other, in either order;
  - **the crew's ink** is set at every change of look, not only through
    the cast's form;
  - **rebuilt gear** keeps its node name (the old parts are taken out of
    the tree before they are freed).
  - **tests:** `actor_tests.gd` checks the portrait and the scene looks
    apart (341, 342), and compares gear colours as stored (linear).
- **Pictures:** `round16/` (the four heist pictures, `audit.json` and
  `lost.jpg`). The main picture for the blind comparison is now
  `round16/heist_play.jpg` against `before/heist_play.jpg`.
- **Q3, main 30a56ff against round 16** (the card's goal is under 5%):

  | figure | play main | play r16 | world main | world r16 | close main | close r16 | dusk main | dusk r16 |
  |---|---|---|---|---|---|---|---|---|
  | c0 | 0.138 | 0.061 | 0.124 | **0.046** | 0.141 | **0.034** | 0.050 | **0.039** |
  | c1 | 0.153 | 0.080 | 0.177 | 0.143 | 0.179 | 0.115 | 0.141 | 0.115 |
  | c2 | 0.148 | **0.029** | 0.140 | 0.069 | 0.128 | 0.085 | 0.183 | 0.068 |
  | g0 | 0.245 | 0.098 | 0.243 | 0.096 | | | 0.290 | 0.136 |
  | g1 | 0.190 | 0.077 | 0.137 | 0.114 | 0.155 | 0.115 | 0.142 | 0.125 |

  The same as round 15 within half a point, except c1 and c2 at close
  (0.111 to 0.115, 0.079 to 0.085: g1's lantern behind c2's snout). Every
  figure is under main's in every picture. Heights (Q2) and the Q11 words
  are the same as main's in all four pictures.
- **Budget:**

  | shot | heist triangles (mesh + outline), main | round 16 | calls, main | round 16 | shadow triangles, main | round 16 | frame, main | round 16 |
  |---|---|---|---|---|---|---|---|---|
  | heist_play | 86572 (59158 + 27414) | 86164 (58642 + 27522) | 91 | 89 | 66488 | 66704 | 163174 | 162982 |
  | heist_world | 86262 (58848 + 27414) | 85854 (58332 + 27522) | 90 | 88 | 66488 | 66704 | 155720 | 155528 |
  | heist_close | 78076 (54046 + 24030) | 77980 (53842 + 24138) | 82 | 81 | 61782 | 61998 | 142724 | 142844 |
  | heist_dusk | 86310 (58896 + 27414) | 85902 (58380 + 27522) | 90 | 88 | 66488 | 66704 | 155768 | 155576 |

  - **Under main's:** the heist triangles and the draw calls in every
    shot, and the mesh triangles by 204 to 516. No budget exception
    (M113).
  - **Over main's:** the outline passes by 108 (not counted in the
    budget, plan line 234), and the shadow triangles by 216 (cap "none
    set", plan line 235). Both come from the welded scarves (M113): a
    scarf welded into its body draws its rim and casts its shadow with the
    body. In heist_close those two put the whole frame 120 triangles over
    main's; it is 192 under in the other three. Taking the scarves out of
    the shadow pass would need a draw call of their own, which is what
    M113 sent back.
- **Line 1: 1.** As round 15: the rim reads as a dark line of each
  figure's own tone, Q3 about half of main's, c1 and the guards near 10%.
- **Line 3: 1.** As round 15.
- **Line 6: 2.** As round 15 in the heist. The portraits are main's again,
  with the guard's red sash.
- **Total: 4 of 6** (13 of 20 on the sheet's scale).
- **Still missing:** Q3 under 5% on c1, g0 and g1 in every picture, and on
  c0 and c2 in some. AC1-R-q3 is answered with its default (a) (lead,
  cycle 283): AC1 stopped tuning Q3 at round 15 and hands off with these
  per-figure tables; the verifier judges Q3 on them (every figure at or
  under main's in every picture).

## Rounds 17 to 20 (resync on M122, main f376b4d5)

- **Why:** the verifier sent round 16 back (M122). In the blind pair the
  guards' dark sash was lost on the carpet, so heist_play went to main.
  Q3 was under 5% in only 5 of 19 readings. c2's head at play read under
  0.80 (Q4). The scarves had to cost no triangles over main and no draw
  call.
- **What changed:**
  - **round 17** (8c114991): a scarf costs no net triangles. The chest
    triangles a welded scarf hides are culled in `merge_into_body`. The
    scarf is a flat band, the guard's sash a saturated magenta (#C8187A),
    and the crew spread wider at play (`SPREAD_PUSH` 0.3 to 0.42, c2's
    head clear of its neighbours).
  - **round 18** (5dd09792): the guard's lantern halo is a disc under the
    lantern, the shade is held at 0.82, and the emberling's glass is near
    solid.
  - **round 19** (7db9de72): the halo disc ends where its glow stops
    lifting the ground off the gray band (`HALO_CUT` 0.82, `HALO_SPAN`
    5.0, `HALO_SEGMENTS` 20). The emberling's glass is solid. The light
    kinds are a step brighter (exposure 1.12; the glass golem 2.2).
  - **round 20** (e1e47a07): the guard's sash is a darker magenta
    (#A6008E, luma about 0.26). The heist draws the sash at about half its
    value. Round 19's magenta came out at luma 43 to 50 on a carpet of 57
    to 107, so the dusk and close pictures lost it. Round 20's comes out
    at 42 to 45 on a carpet of 74 to 108 at close, clear of it, and stays
    saturated and off the carpet's hue (M122 (1): the hue moved, not the
    saturation). `actor_tests.gd` checks the sash's saturation, its value,
    its hue off the carpet and its luma (0.22 to 0.27). The test failed on
    round 19's colour.
- **Pictures:** `round17/` to `round20/` (the four heist pictures,
  `audit.json` and `lost.jpg` each). The main picture for the blind
  comparison is now `round20/heist_play.jpg` against
  `before/heist_play.jpg`. Main since round 20's render is docs only, so
  round 20 stands as the render on main.
- **Q3, main 30a56ff against rounds 19 and 20** (the card's goal is under
  5%; bold is under it):

  | figure | play main | r19 | r20 | world main | r19 | r20 | close main | r19 | r20 | dusk main | r19 | r20 |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|
  | c0 | 0.138 | 0.058 | 0.057 | 0.124 | **0.046** | **0.044** | 0.141 | **0.029** | **0.028** | 0.050 | **0.038** | **0.037** |
  | c1 | 0.152 | **0.041** | **0.041** | 0.177 | 0.097 | 0.101 | 0.179 | 0.086 | 0.083 | 0.141 | 0.095 | 0.091 |
  | c2 | 0.148 | **0.023** | **0.021** | 0.140 | 0.075 | 0.066 | 0.128 | 0.077 | 0.059 | 0.183 | 0.067 | 0.069 |
  | g0 | 0.245 | 0.098 | 0.097 | 0.243 | 0.100 | 0.096 | | | | 0.290 | 0.100 | 0.102 |
  | g1 | 0.190 | 0.083 | 0.068 | 0.137 | 0.091 | 0.083 | 0.155 | 0.068 | 0.063 | 0.141 | 0.104 | 0.079 |

  - Rounds 17 and 18 for the record (play / world / close / dusk): g0
    0.111 / 0.110 / - / 0.148 and 0.097 / 0.105 / - / 0.103; g1 0.073 /
    0.089 / 0.086 / 0.118 and 0.073 / 0.091 / 0.073 / 0.097; c1 0.055 /
    0.144 / 0.110 / 0.111 and 0.054 / 0.144 / 0.114 / 0.112.
  - Every figure is under main's in every picture, by a third to
    two-thirds. Five of nineteen readings are under 5% (c0 in world, close
    and dusk, c1 and c2 at play). c0 at play is at 5.7%.
  - **What is left is mostly the ink lines.** About half of a guard's lost
    pixels (3 to 4% of the figure) are the anti-aliased pixels on the
    inner ink lines and part borders. Between the bright body and the dark
    ink, one pixel's blend crosses the ground's gray. These are inside the
    figure, not on its edge, and they are there on every figure with ink
    lines. Making the body darker or lighter moves them; it does not
    remove them. The rest are the guard's spikes against the ground and
    its shaded side at dusk.
- **Q4 (heads seen), round 20:**

  | shot | c0 | c1 | c2 | g0 | g1 |
  |---|---|---|---|---|---|
  | play | 1.000 | 0.937 | **0.909** | 1.000 | 1.000 |
  | world | 1.000 | 1.000 | 0.974 | 1.000 | 1.000 |
  | close | 1.000 | 1.000 | 0.994 | | 1.000 |
  | dusk | 1.000 | 1.000 | 0.974 | 1.000 | 1.000 |

  c2's head at play is at 0.909 (M122 (4): at least 0.80).
- **Budget (round 20; rounds 18 and 19 are the same):**

  | shot | heist triangles (mesh + outline), main | round 20 | calls, main | round 20 | shadow triangles, main | round 20 | frame, main | round 20 |
  |---|---|---|---|---|---|---|---|---|
  | heist_play | 86572 (59158 + 27414) | 85332 (58244 + 27088) | 91 | 89 | 66488 | 65836 | 163174 | 161282 |
  | heist_world | 86262 (58848 + 27414) | 85022 (57934 + 27088) | 90 | 88 | 66488 | 65836 | 155720 | 153828 |
  | heist_close | 78076 (54046 + 24030) | 77130 (53426 + 23704) | 82 | 81 | 61782 | 61130 | 142724 | 141126 |
  | heist_dusk | 86310 (58896 + 27414) | 85070 (57982 + 27088) | 90 | 88 | 66488 | 65836 | 155768 | 153876 |

  Under main's in every column of every shot, the outline and shadow
  passes too (round 16 was over main's in both). No budget exception
  (M122 (3)).
- **Heights (Q2):** the guards measure 34.4 and 35.0 px at world (round
  17: 38.9 and 39.6), g1 74.7 px at close (84.5). The guards' bodies are
  the same size. Round 17's halo spread wider and was counted in the
  guard's bounds. The plan sets no size target for Q2 (section 4.2, D3),
  but mask.md's "Tolerances" row reads "each end within 8% of the plan's
  range" (guards 38): g0's 34.4 is just under 38 × 0.92 = 34.96, g1's
  35.0 just over. `audit.py compare` applies its 8% run against run, not
  against the plan's range, so no check flags it. Round 16's 34.4 was
  the same body; the verifier decides whether the row applies.
- **g1's shadow at play:** the measure counts 48 px of it from round 17
  on, against round 16's 922 (Q12; c0, c1, c2 and g0 are steady). The
  count fell with round 17's wider spread at play, which moved g1 among
  c1 and c2 and onto the red alarm tiles. In the picture the shadow is
  still there, a dark patch to g1's right on those tiles. The measure
  counts only the pixels its id pass tags as g1's shadow, and only 48 of
  them are tagged there. The cause is not pinned down further.
  Non-blocking (M122).
- **Line 1: 1.** The rim reads as a dark line of each figure's own tone.
  Q3 is a third to two-thirds of main's, under 5% in 5 of 19 readings,
  the guards at 6 to 10%.
- **Line 3: 1.** As round 16, with the crew spread clear at play.
- **Line 6: 2.** The guards' sash reads as a saturated magenta in every
  picture, apart from the carpet by hue and by value.
- **Total: 4 of 6** (13 of 20 on the sheet's scale).
- **Still missing:** Q3 under 5% on c1 (world, close, dusk), c2 (world,
  close, dusk), c0 at play and both guards. What is left is mostly the
  anti-aliased pixels of the inner ink lines. The handoff
  (`docs/progress/AC1.md`) asks whether Q3 should count them.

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
