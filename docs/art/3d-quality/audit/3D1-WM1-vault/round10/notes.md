# Round 10: WM1-R28 as a skip-chance cut (the rim test kept)

Renders: this branch with main `61797e4f` merged (GR1's relief,
1882a3d3, in) and the cut below. Compares: round 9 (left) against this
round (right), each at half size. The vault itself is unchanged since
round 9 (`vault_measure.json` identical).

Why this round: round 9's cut (WM1-R28's first default: `rim_stones`
density 2.5 to 2.4 blocks per metre, `ground_relief.gd:129`) failed the
full checks on `f60e4091`. Changing the stone count re-draws the whole
rim from the same seed, and GR1's own test (`ground_relief_tests.gd`
`_rim_rocks`) then read 26 of 72 arcs rocky against its bar of 28. With
the full suite's island the world also still read 60,006 triangles (the
suite's `_budgets` island is not the audit's heist_play). Measured in the
full suite:

| Rim cut | World (`_budgets`) | Rim arcs rocky (bar 28) |
|---|---:|---:|
| none (main's 2.5) | 60,034 | 31 |
| density 2.45 | 60,006 | 26 |
| density 2.4 | 60,006 | 26 |
| density 2.3 | under 60,000 | 23 |
| **skip 0.22 to 0.28, density 2.5** | **59,922 (passes; 4 stones, 112 triangles, fewer)** | **31 (passes)** |

Change since round 9:
- `ground_relief.gd:129` back to main's 2.5.
- `ground_relief.gd:132`: each stone's skip chance 0.22 becomes 0.28. The
  count and the random sequence are unchanged, so no stone moves; a stone
  whose draw falls between 0.22 and 0.28 is left out. On the world's island
  that is 4 of 16 stones; on the rim test's island none (15 placed, 31
  arcs rocky, 0 falls blocked). 0.24 and 0.26 removed none on the world's
  island; 0.35 dropped the rim test to 25.
- Nothing of the vault was cut.

Triangles of the vault (unchanged): FULL shut 2,608, open 2,908 (cap
2,950); MID shut 331, open 431.

Measures at play (`vault_measure.json`): ratio to the hearth 1.576 (bar
1.5); lower luma of the drum 87.2 (bar 70). Unchanged.

Budget (`audit.json`), all `ok`, draw calls equal main's:

| Picture | Mesh triangles | Draws | Main with relief |
|---|---:|---:|---:|
| heist_play | 59,900 (cap 60,000) | 90 | 58,932 |
| heist_close | 54,788 | 81 | 53,820 |
| heist_dusk | 59,686 | 89 | 58,718 |
| realm_home | 25,254 | 95 | 25,582 |

WM1-R18 (my delta over main's realm_home, at most about 1,150): −328.

Q3 at heist_dusk: c0 0.0474, c1 0.1288, c2 0.1653 (round 9: 0.0474,
0.1252, 0.1445); heist_play c0 0.1529, c1 0.1547, c2 0.1291.

Score: the vault 14 of 14 on lines 1 to 7, unchanged from rounds 7 to 9.
Four rim stones fewer on the island's far edge do not show at the heist
camera; nothing else in the pictures moved beyond the scene's own
animation (petals, flicker).
