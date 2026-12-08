# Vault, round 14

Pictures: `play.png`, `mid.png`, `close.png` (and the gray versions `play_gray.png`, `close_gray.png`); before: `before_round10_play.png`, `before_round10_close.png`. The play framing matches round 10's.

## What changed (D28's screen area, WM1-R11's default)

- WM1-R11's default is applied while the overseer has not answered. The vault's upper part grows and its foot stays the same, so the base stays on its tile and the lanes stay open. The spires (star well, guardian post) and the kit's kinds stay out of the comparison.
- `tools/art/world/vault.mjs`:
  - the drum's top flares wider (`KX_DRUM_TOP` 2.08 to 2.34);
  - the drum stands taller (`KY_DRUM` 2.25 to 2.565);
  - the dome is wider and taller (`KX_LID` 2.05 to 2.27, `KY_LID` 1.8 to 2.052);
  - the parts' bounds are widened to fit.
- `client/world/world_model.gd`: `VAULT_HEIGHT` 3.1 to 3.45, so the ground piece's shadow follows the new height.
- Size: 2.930 x 3.485 x 2.926 m (round 10: 3.03 m tall).
- Triangles: 1,475 shut and 1,773 open at FULL, 577 and 677 at MID (budgets about 1,800 and 700). The FULL look is 0.34 MB (about 0.35).

## Measures

- Screen area at the play camera, the same method as in WM1.md:

  | Against | FULL ratio (vault 28,151 px) | MID ratio (vault 27,540 px) |
  |---|---:|---:|
  | hearth | 1.50 | 1.54 |
  | garden | 2.00 | 2.01 |
  | storehouse | 1.29 | 1.30 |
  | star well (spire) | 1.16 | |
  | guardian post (spire) | 1.12 | |

- Why it stops at 1.29 against the storehouse: the heist's world test requires the vault to stay under 3.0 m wide (2.930 now), and that test is never loosened. Taller growth adds almost no area at the play camera's pitch: +0.43 m of height gave +1.3%. 1.5 times the storehouse (about 32,700 px) would need the dome's rim past that width.
- Q4 (`tools/render/audit.py`, heist_play and heist_world):
  - c0, just behind the vault, is 0.945 seen (1.00 at round 10);
  - c2 is 0.974, g0 1.00 and g1 0.964;
  - c1 is 0.08, as on the branch before this round (0.083). The vault does not cause it;
  - every marker is 1.00 seen.
- Q12: c0's own shadow is partly covered by the bigger vault (96 to 45 px). It is still counted: 4 of 5 figures have shadows, as before.
- The route's first condition: the gray split between the lit and shade sides is 60 at hour 12, yaw 0.785 (round 10: 64; at least 40).
- Budget lines: +2 triangles over round 10 (86,558 to 86,560).
- The full client tests: 519 ok, 25 not ok (all server-bound, the baseline).

## Self-score and what is still missing

- The dome is clearly bigger and leads the slice by mass. The broad hearth and garden are well behind it.
- The mushroom or gazebo read is stronger: the cap overhangs a slimmer foot.
- Dark slivers at the right rim, and on the drum's right under the rim.
- Still missing from round 10's list: grounding, chips on the tile edges, a heavier door, bevelled rib ends.
- Self-score 7/14 (about 10/20). Not scored blind.
