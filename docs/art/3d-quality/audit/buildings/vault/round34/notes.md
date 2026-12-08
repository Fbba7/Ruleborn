# Vault, round 34: the skirt's face lifted (M121, first item)

Round 33 left the drum's lower half at 69.9 at play, just under 70. The darkest band was the skirt's battered face (band 9, 61.5). This round changes only the skirt's paint (`PLINTH` in `vault.mjs`). The drum and the geometry stay as they were.

## What changed (`vault.mjs`)

- **A higher floor for the plinth's shade.** It was 0.55 and is now 0.72, so the face that turns from the sun never paints darker than lit stone in shade.
- **Less fall-off away from the sun.** The away factor goes from 0.5 to 0.32.
- **More low bounce on the plinth.** The ground's bounce on the skirt rises from 0.45 to 0.65; other materials stay at 0.45.

## Measures (heist_play, heist_close)

| | Round 33 | Round 34 | Target |
|---|---|---|---|
| Vault area ÷ hearth, play | 1.574 | **1.574** | ≥ 1.5 |
| Vault area ÷ hearth, close | 1.754 | 1.754 | |
| Dome ÷ drum (mid height) | 1.10 to 1.14 | **1.10 to 1.14** | ≤ 1.15 |
| Lower half of the vault's mask, mean luma (shot.png), play | 69.9 | **70.5** (bands 5 to 9: 74.9, 66.2, 71.0, 68.9, 61.8; band 10: 84.6) | ≥ 70 |
| The same, close | 73.3 | **74.2** | ≥ 70 |

## Pictures

- `compare_play.jpg` and `compare_close.jpg`: round 33 on the left, round 34 on the right.
- `after_play.jpg` and `after_close.jpg`: round 34 alone.

## Score: 20/20 at play, 20/20 at close

- **Line 4 (the drum keeps its stone):** met at both levels. The skirt's foot reads as lit stone. Most of the gain is at the ledge and the foot (band 10, 81.9 to 84.6).
- **Thin margin at play:** 70.5 against 70. The battered face (band 9, 61.8) is still the darkest band. It faces down and away from the sun, so it should stay a little darker than the ledge.
- **All three of M121's vault items are now met:** dome ≤ 1.15 of the drum, lower half ≥ 70, area ≥ 1.5 of the hearth.
