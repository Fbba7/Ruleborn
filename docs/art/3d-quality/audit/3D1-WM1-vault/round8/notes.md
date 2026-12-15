# Round 8: the drum keeps its girth at MID (the clasp)

Renders: this branch at `89833ad3` with the clasp in the working tree
(`audit.json` reads `89833ad3`; the change was committed with this round).
Compares: round 7 (left) against this round (right).
`drum_close_r7_r8.jpg`: the drum at heist_close, round 7 and round 8.

Why this round: the full checks on `403cfb9b` and `7372932f` failed one
client test, `_vault_drum` at level 1 (MID, the home level): dome 1.22,
drum 0.52, ratio 2.35 (at most 1.15, M121). The drum itself was full
width; at MID's budget (Base 150 triangles) the decimator kept only the
two course-joint rings that M131 modelled (world y about 0.72 and 1.30),
so no vertex fell in the test's band (y 0.85 to 1.15).

Change since round 7:
- **A brass clasp on each strap** where it crosses the middle course
  (`vault.mjs`, `CLASP_Y`). Modelled, it holds a vertex at the drum's full
  girth at mid height at MID too: level 1 now dome 1.22, low drum 1.16,
  ratio 1.05; level 0 ratio 1.07.
- Tried and dropped: raising the Base MID budget. 170, 190 and 260
  triangles did not put a vertex in the band; 360 did, but realm_home
  would pass its cap (25,409; about 29 triangles to spare).

Triangles: FULL shut 2,608, open 2,908 (round 7: 2,614 and 2,914); MID
shut 331, open 431 (330 and 430).

Measures at play (`vault_measure.json`): ratio to the hearth 1.576 (bar
1.5); lower luma of the drum 88.0 (bar 70).

Budget (`audit.json`): heist_play 58,572 mesh triangles, 90 draws;
heist_close 53,460 mesh, 81 draws; heist_dusk 58,358 mesh, 89 draws;
realm_home 25,381 triangles (at most 25,409), 95 draws. All `ok`. Draw
calls equal round 7's.

Q3 at heist_dusk: c1 0.1484, c2 0.1657.

At play and at close the pictures read as round 7's; the clasp shows as
a small brass block on the side strap. Score unchanged from round 7.
