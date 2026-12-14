# Vault, round 2: a slimmer dome on a wider drum, brass straps

Change (vault.mjs): the lid's dome is narrowed (`KX_LID` 1.88) and the
drum widened at its foot and top (`PL_LOW`, `PL_UP`), so the dome sits on
the drum instead of capping it like a mushroom; brass straps with rivets
cross the drum (a third size of detail, line 5). The test
`_vault_footing` (client/tests/world_model_tests.gd) checks the model's
dome over drum at most 1.15, the footing's corner (D20) and the MID
budget.

Measures at play (`vault_measure.json`):
- ratio to the hearth 1.597 (bar 1.5).
- dome over the drum's widest row 1.206 on screen; over the drum's top
  row 1.018. The camera's 50 degree pitch shows the dome's near rim below
  the drum's top, so the screen measure reads wider than the model; the
  model measure (test) is within 1.15.
- lower-half luma 75.1 (bar 70).

Budget: heist_play 83,989 triangles; FULL shut 1,468, MID shut 334 (R18's
340 holds).

Score: outline 2, three tones 2, grounding 2, materials 2, three sizes of
detail 2, accent 2, chunky form 2: 14 of 14 on my reading. The verifier
scores blind against the bar; my reading is not the verdict.
