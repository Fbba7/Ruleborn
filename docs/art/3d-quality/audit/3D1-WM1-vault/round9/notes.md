# Round 9: the rock foot toned as GR1's relief (WM1-R26), rim stones for the 60,000 (WM1-R28)

Renders: this branch at `f60e4091`, with main `61797e4f` merged (GR1's
relief, 1882a3d3, in). Compares: round 8 (left) against this round
(right), each at half size. `foot_close_r8_r9.jpg` and
`foot_play_r8_r9.jpg`: the vault's rock foot, old paint against new, on
the same main and before the rim-stone cut.

Why this round: M137 (D41) lifted WM1-R27 and gave the vault its own FULL
cap, 2,950 triangles and 0.40 MiB (`export_world.test.mjs`, `FULL_CAP_OF`,
4ff413f6; only the vault has its own cap). With GR1's relief merged the
vault's rock skirt had to match the relief's rock (WM1-R26), and
heist_play had to stay at or under 60,000 mesh triangles.

Change since round 8:
- **The skirt's rock retoned as GR1's `_rock`** (`vault.mjs`, PAD palette
  `#AC9D8F`, `#968475`, `#463E37`; alternate boulder `#857466`; the final
  blend toward `#9C8A7A` at 0.25). It was warmer and lighter; the foot now
  reads in the relief's lavender-grey, the same family as the stone
  stairs. Luma of the vault's bottom tenth: heist_close 99.6 to 94.4,
  heist_play 106.6 to 103.6.
- **WM1-R28, by its default:** on 4ff413f6 heist_play read 60,012 mesh
  triangles, 12 over the cap. In `ground_relief.gd` `rim_stones`, the
  non-light islands' density 2.5 became 2.4 (relief outside the play
  grid; one stone of 28 triangles cut at play). 2.3 was not needed. The
  vault was not cut.

Triangles (unchanged by the retone): FULL shut 2,608, open 2,908 (cap
2,950); MID shut 331, open 431.

Measures at play (`vault_measure.json`): ratio to the hearth 1.576 (bar
1.5); lower luma of the drum 87.2 (bar 70; round 8 88.0).

Budget (`audit.json`), all `ok`, draw calls equal main's:

| Picture | Mesh triangles | Draws | Main with relief |
|---|---:|---:|---:|
| heist_play | 59,984 (cap 60,000) | 90 | 58,932 |
| heist_close | 54,872 | 81 | 53,820 |
| heist_dusk | 59,770 | 89 | 58,718 |
| realm_home | 25,226 | 95 | 25,582 |

WM1-R18 (my delta over main's realm_home, at most about 1,150): −356.

Q3 at heist_dusk: c1 0.1252, c2 0.1445 (heist_play c1 0.1531, c2 0.1279).

Score: the vault 14 of 14 on lines 1 to 7, unchanged from rounds 7 and 8.
The retone is subtle at the heist camera: the foot no longer reads warmer
than the rock around it, and nothing else in the pictures moved.
