# Vault, round 32: a wider drum on a lit skirt (M121, first item)

M121 scored round 29 at 17/20 at play and 17/20 at close. It asked for three things:

- a wider drum on a lit stone plinth, so the dome is at most about 1.15 times the drum's width (it was 1.38);
- the drum's lower half at luma 70 or more;
- at least 1.5 times the hearth's area at play.

## What changed

- **The drum grows as it rises.** It starts at 1.55 at its foot and widens to 1.9 at the skirt's ledge. From there it widens to 2.16 at mid height (`drumK` in `vault.mjs`).
  - The dome is now 1.10 to 1.14 times the drum's width at mid height, at both levels. The new test `_vault_drum` checks this; it failed at 1.38 before the change.
- **A stone skirt carries the drum.** It is an octagonal base: its face is battered (it slopes inward as it rises), it has a lit ledge on top, and a threshold step cut in at the door, with joints. It is plinth stone, under the drum.
- **The two braziers became wall sconces**, hung on the drum either side of the door. Each has an iron bracket, a brass bowl, coals and a flame. The free-standing braziers had covered the drum's foot.

## Measures (heist_play, heist_close)

| | Round 29 | Round 32 | Target |
|---|---|---|---|
| Vault area ÷ hearth, play | 1.513 | **1.574** | ≥ 1.5 |
| Vault area ÷ hearth, close | — | 1.754 | |
| Dome ÷ drum (mid height) | 1.38 | **1.10 to 1.14** | ≤ 1.15 |
| Lower half of the vault's mask, mean luma (shot.png), play | 62.8 | **65.2** (bands 5 to 9: 65.9, 70.2, 66.4, 54.5, 68.8) | ≥ 70 |
| The same, close | 66.6 | 68.1 | ≥ 70 |
| Draw calls, heist_play | 91 (main) | 90 | |
| Triangles, full vault (shut, open) | | 1472, 1772 | |

## Pictures

- `compare_play.jpg` and `compare_close.jpg`: round 29 on the left, round 32 on the right.
- `after_play.jpg` and `after_close.jpg`: round 32 alone.

## Score: 18/20 at play, 18/20 at close

- **Line 1 (silhouette):** gained. The dome now sits on its drum, not over it, and the skirt grounds the building.
- **Line 4 (the drum keeps its stone):** still short. The drum's front faces away from the game's sun, under the dome's eave, so its lower half reads violet-grey. It reads 65.2 at play and 68.1 at close, under the target of 70, and the skirt's face at the bottom band reads 54.
- **Next (round 33):**
  - the sconces throw warm light pools on the drum and skirt;
  - a lighter plinth stone;
  - less painted shade at the drum's foot and under the eave.
