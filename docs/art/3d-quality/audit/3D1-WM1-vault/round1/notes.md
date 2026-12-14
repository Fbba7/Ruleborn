# Vault, round 1: the footing

Before: `../before/` (main at e06291af, the vault as 3D1-WM1-buildings left it).

Change (tools/art/world/vault.mjs, buildings.mjs): a square stone footing
under the drum (sheet line 3), its corners kept inside D20's 0.96 square
below y 0.25. The footing is its own part (`Footing`, 100 triangles at
FULL, 40 at MID), so the drum's own budget is unchanged.

Measures at play (`vault_measure.json`, heist_play, 1080x2340):
- vault area 32,925 px; the hearth 20,612 px; ratio 1.597 (bar: 1.5).
- the dome's width over the drum's: 1.281 (bar: about 1.15). Not yet met.
- the drum's lower-half luma 74.0 (bar: 70).

Budget: heist_play 83,994 triangles (mesh under 60,000), draws under 150.

What reads: the vault now stands on a pale stone step instead of sitting
in the grass; the step catches the light on its top face and throws a
contact shadow.

Still missing: the dome is too broad for the drum (line 1); the drum's
stone is plain at play size (line 5).

Score (sheet lines 1-7): outline 1, three tones 2, grounding 2,
materials 2, three sizes of detail 1, accent 2, chunky form 2: 12 of 14.
