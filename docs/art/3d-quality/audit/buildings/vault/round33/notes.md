# Vault, round 33: lit stone at the drum's foot (M121, first item)

Round 32 left the drum's lower half under the target: 65.2 at play and 68.1 at close, against 70. This round changes only the paint, not the geometry.

## What changed (`vault.mjs`)

- **A lighter plinth stone.** The skirt's palette moves to D6C6CC, A893A6 and 5E4C6C, warmer and lighter than the drum's.
- **The sconces light the stone.** Each sconce throws a warm pool (`sconcePool`) on the drum's stone and the skirt around it, so the door's two sides read lit.
- **Less painted shade.** The occlusion at the drum's foot and under the eave is capped (`occMax`), and the floor of each material's shade is raised, so the stone never paints down to violet-black.

## Measures (heist_play, heist_close)

| | Round 32 | Round 33 | Target |
|---|---|---|---|
| Vault area ÷ hearth, play | 1.574 | **1.574** | ≥ 1.5 |
| Vault area ÷ hearth, close | 1.754 | 1.754 | |
| Dome ÷ drum (mid height) | 1.10 to 1.14 | **1.10 to 1.14** | ≤ 1.15 |
| Lower half of the vault's mask, mean luma (shot.png), play | 65.2 | **69.9** (bands 5 to 9: 74.9, 66.2, 71.0, 68.9, 61.5) | ≥ 70 |
| The same, close | 68.1 | **73.3** | ≥ 70 |

## Pictures

- `compare_play.jpg` and `compare_close.jpg`: round 32 on the left, round 33 on the right.
- `after_play.jpg` and `after_close.jpg`: round 33 alone.

## Score: 19/20 at play, 19/20 at close

- **Line 4 (the drum keeps its stone):** gained. The drum's foot now reads as warm grey stone by the door, not violet shade. Close is over the target, at 73.3.
- **Still short at play:** 69.9, just under 70. The darkest band is the skirt's battered face (band 9, 61.5): it faces away from the sun and down.
- **Next (round 34):** lift the skirt's face only, with a light rim at its foot and a little more of the sconces' pool on it, keeping the drum as it is.
