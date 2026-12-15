# Round 11: M138 (the drum's block courses, chunky form, the rock foot)

Renders: this branch (main `61797e4f` or later merged, GR1's relief in).
The before for every compare and crop is `../before_m138/`, rendered on main
8a5a2085 with the relief, so the blind pair is not confounded by GR1's
ground (M138 item 5). Each `compare_*.jpg` is the before (left) against this
round (right), at half size.

## What changed, by M138 item

1. **The drum's courses** (`vault.mjs`, the Drum part, `courseMesh`). The
   drum is an explicit mesh of regular block courses: even course height
   (three courses of about 0.40 each, from the ledge at 0.505 to the lid
   at 1.70), straight level joints and verticals staggered by half a
   block on alternate courses. The paint's baked joints are drawn from the
   same course table, so they sit in the modelled cuts. `play_crop.jpg` is
   the box M138 names (x 540-780, y 1250-1500 of heist_play), enlarged 3×,
   with the before on the left.
2. **Line 7, chunky form.** The fin blunting in `mesh.mjs`
   (`bluntFins`) rounds knife-edged shards on the base, the lid and the
   hoard; the star keeps its points (`bluntKeepAbove`). The drum's block
   edges are bevelled, and the dressed course is a kept-whole mesh with its
   edges creased. `gray_close.jpg` and `gray_low.jpg` show main's vault
   (left) against this mesh (right), untextured.
3. **Line 3 and D40, the rock foot.** The foot's outline is broken (no
   straight run of more than 4 recess steps on any face). Its rock takes
   GR1's darker tones, and the grass tucks against it. The skirt's
   up-facing ledge, which still read pale at the close camera, is painted
   weathered-dark: the ledge pixel at heist_close (760, 1655) went from
   (204, 164, 184) to (115, 83, 109). `seam_close.jpg` is heist_close at
   the vault's foot, enlarged 2×: the rock meets GR1's relief with no gap
   and no floating edge, and its contact shadow runs along the seam.
4. **Paid inside the vault.** The FULL budgets were rebalanced against
   round 10 (Footing 600 to 440, Course 240 new, Base 780 to 740, Lid 520
   to 500, Hoard 300 to 285; main's Base is 1,500, with the drum's stone in
   it, and has no Drum part). Nothing outside the vault was cut beyond WM1-R28's rim stones.

## Measures

| Measure | This round | Bar | Before (main) |
|---|---:|---:|---:|
| Vault FULL shut / open | 2,651 / 2,935 tris | 2,950 | 2,608 / 2,908 (round 10) |
| Vault FULL bytes | 379,994 | 419,430 | 367,876 (round 10) |
| Vault MID shut / open | 331 / 431 tris | 340 shut, 700 | 329 / 429 |
| Ratio to the hearth | 1.583 | 1.5 | 1.575 |
| Drum lower-half luma | 78.7 | 70 | 69.5 |
| Courses: level share | 0.962 | test | — |
| Courses: stagger misses | 0 | 0 | — |
| Fin share (shut, open) | 0.014, 0.016 | test | — |
| Dome / drum width | 1.02 (MID 1.05) | test | — |
| Plinth corner, recess runs | 0.870; 4, 4 | test | — |

Budget (`audit.json`), all `ok`, draw calls equal to main's:

| Picture | Mesh triangles | Draws | Main with relief |
|---|---:|---:|---:|
| heist_play | 59,943 (cap 60,000) | 90 | 58,932 |
| heist_close | 54,831 | 81 | 53,820 |
| heist_dusk | 59,729 | 89 | 58,718 |
| realm_home | 25,254 | 95 | 25,582 |

WM1-R18 (my delta over main's realm_home, at most about 1,150): −328.

## Checks

- Export tests (`node --test tools/art/world/test/export_world.test.mjs`):
  8 of 8, with a new test for `bluntKeepAbove`.
- The client's tests with this round's paint: all of `world_model*` pass,
  including the new `_vault_course_rock` (the course's colour stays below
  GR1's rock and green-leaning, not purple), the drum courses, no fins and
  `_budgets`. No bar was loosened.

## What is left for a reader to judge

The drum now shows modelled, staggered blocks at both heist cameras, where
main shows a painted wall. Around the door, the left flank stays softer than
the right in the gray views (the door recess's drape); it does not show
through the paint at play.

## The review's fix: MID's drum

The code review of this round found that MID, the level realm_home draws,
caved in. MID has no block shell, and the core behind the blocks was cut
at every level. The simplifier, left with 134 triangles for the whole
base, folded the drum's plain back away, so that from the back, at a
height of 1.5, no surface stood for 240 degrees. A new test,
`_vault_mid_drum_whole` in `world_model_vault2_tests.gd`, failed on it
(y 1.1 least 0.885, y 1.5 least 0.000). Raising the base's budget did not
fix it: the fold moved with every budget tried (136, 150, 170).

- MID now draws its drum as a plain band at the blocks' face: 15 facets of
  20 degrees, from post to post round the back, from the ledge to the lid,
  30 triangles. Its joints are baked from the same course table.
- Below FULL, the core is meshed uncut behind the band (`sdfLow`), and the
  bake's occluder counts the band.
- The base and the lid pay for the band. MID's budgets are now Base 118
  (from 136) and Lid 120 (from 132).
- MID is 331 shut and 431 open. Every 30-degree bin off the door reaches
  1.23 at both heights. FULL's files are unchanged.
- At realm_home's scale the band's joints read a little softer than the
  folded mesh's did.
