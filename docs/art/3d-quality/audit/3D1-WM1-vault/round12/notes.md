# Round 12: M139 (the door and rim, modelled ribs and courses, the drum's cuts, the rock foot, the budget test)

Renders: this branch at `57132bd8` (main `e74a35cb` merged, GR1's relief in).
The before for every compare and crop is `../before_m138/`, rendered on main
8a5a2085 with the relief, as in round 11. Each `compare_*.jpg` is the before
(left) against this round (right), at half size. `play_crop.jpg` is the box
of heist_play x 540-780, y 1250-1500, enlarged 3×; `seam_close.jpg` is
heist_close x 600-960, y 1500-1760, enlarged 2×. `gray_close.jpg` and
`gray_low.jpg` show main's vault (left) against this mesh (right),
untextured.

## What changed, by M139 item

1. **The door and the dome's rim** (`vault.mjs`, the Door and Lid parts).
   The door is a closed bevelled disc in a modelled frame, with bolts on
   the frame, a wheel and the star on its face: no holes (the client test
   `_vault_door_closed` finds 0 open edges of 566). The dome's rim is a
   solid bevelled ring, closed all round (`_vault_rim_even`: no empty bins,
   radial spread 0.009), and no fins hang from it (`_vault_no_fins`).
2. **The gold ribs and the tile courses.** The dome is an explicit mesh:
   the eight ribs stand 0.104 proud as raised bands, and the tile courses
   step in geometry (0.020 per course), aligned with the paint's joints.
   The dome's lumpy facets are gone: the shell is smooth between the steps.
   The tile joints are painted dark at the step's lip and beside each rib,
   and the dome gets 1.7 times the atlas density of the other parts (a
   `texel` weight per part in `mesh.mjs`'s `unwrap`, with its own export
   test), so its tiles read at play.
3. **The drum's block cuts** run round the visible front half, not only
   the two panels beside the door: the drum joints are cut 0.045 deep, and
   the paint's joints sit in the cuts.
4. **The rock foot.** Heaped boulders break the foot's straight outline
   (11 of 20 outline bins off the line), in GR1's darker rock tones, with
   the grass tucked against them. `seam_close.jpg` shows the seam with
   GR1's relief: no gap, no floating edge, the contact shadow along it.
5. **The heist budget test.** Two causes, both in the measure:
   `WorldView.figure_maker` is set by `App.ready()` only, so WorldTests run
   alone drew stand-in figures, not the sculpted cast; and the meshes the
   batch joins (layers 0, drawn by the ModelBatch alone) were counted a
   second time. WM1-R29's 9-line patch to `client/tests/world_tests.gd`
   fixes both, with the 60,000 bar unchanged. The footing gave back 36
   triangles (FULL shut 2,682 to 2,646, below round 11's 2,651), so
   heist_play has a margin of 62.
6. **The braziers** beside the door are modelled as their own part
   (Sconce, 60 triangles), not painted.

## Measures

| Measure | This round | Bar | Round 11 |
|---|---:|---:|---:|
| Vault FULL shut / open | 2,646 / 2,908 tris | 2,950 | 2,651 / 2,935 |
| Vault FULL bytes | 414,247 | 419,430 | 379,994 |
| Vault MID shut / open | 331 / 431 tris | 340 shut, 700 | 331 / 431 |
| Ratio to the hearth | 1.648 | 1.5 | 1.583 |
| Drum lower-half luma | 82.7 | 70 | 78.7 |
| Ribs proud | 0.104 | test | paint only |
| Tile step | 0.020 | test | paint only |
| Door open edges | 0 of 566 | 0 | holes |
| Drum joint depth (front half) | 0.045 | test | two panels |
| Rock outline bins off the line | 11 of 20 | test | straight |

Budget (`audit.json`), all `ok`, draw calls equal to main's:

| Picture | Mesh triangles | Draws | Round 11 | Main with relief |
|---|---:|---:|---:|---:|
| heist_play | 59,938 (cap 60,000) | 90 | 59,943 | 58,932 |
| heist_close | 54,826 | 81 | 54,831 | 53,820 |
| heist_dusk | 59,724 | 89 | 59,729 | 58,718 |
| realm_home | 25,254 | 95 | 25,254 | 25,582 |

## Checks

- Export tests (`node --test tools/art/world/test/export_world.test.mjs`):
  9 of 9, with a new test for the `texel` weight (it fails with the
  weight at 1).
- The client's `world_model*` tests, with the new M139 tests
  (`world_model_vault3_tests.gd`): ribs proud, courses stepped, rim even,
  door closed, drum joints cut, rock outline broken. No bar was loosened.
- The heist budget test, with WM1-R29's patch: see the handoff for the
  counts in both run orders.

## What is left for a reader to judge

Whether the whole heist_play frame shows a clear gain: the vault is about
1.6 times the hearth, so its changes are a small share of the frame. The
crops (`play_crop.jpg`, `seam_close.jpg`) show the modelled door, ribs,
courses and rock at both cameras.
