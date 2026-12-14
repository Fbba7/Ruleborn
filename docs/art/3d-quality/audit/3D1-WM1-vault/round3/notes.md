# Round 3: the vault's corner lamp, the lamp posts, the house's stone

Renders: this branch at 5eb9d410 (the `head` in `audit.json` says
e37b7159 because the house's stone change was in the working tree when
the audit ran; it was committed unchanged as 5eb9d410).

Changes since round 2:
- **The vault drops the kit's corner lamp** (f7e35152): the footing buried
  it. Test first (`_vault_lamp_clear`).
- **The lamp posts are remade** (5f877dd5; D39, asks A9 and A11, "the lamp
  posts are weird"): `pylon_life` and `ward_lantern_glare` are sculpted,
  painted pieces with a chunky octagonal stone base, a clear lamp head
  (the pylon's gold cap and crystal crest; the ward's hanging lantern on
  an arm) and one accent each (green life runes; the lantern's glow).
  Test `_lamp_posts`. Close-ups: `../../buildings/pylon_life/round4/`,
  `../../buildings/ward_lantern_glare/round4/`.
- **The house's kit lamp is a lamp post** (e37b7159): a post with a base
  and a head; tests `_kit_lamp` and `_well_lamp_on_pad`.
- **The house's stone** (5eb9d410, lines 4 and 5 at play size): bold
  per-block tones and dark, deep joints on the walls and the plinth
  (`boldStone` in tools/art/world/hearth.mjs), deeper carving between the
  blocks, a darker shadow under each thatch tier. `compare_house_play.jpg`
  and `compare_house_close.jpg` are round 2 (left) against round 3
  (right). FULL 1,774 and MID 688 triangles (budget about 1,800 and 700).

Measures at play (`vault_measure.json`): ratio to the hearth 1.589 (bar
1.5); dome over drum 1.206 on screen, 1.018 over the drum's top; lower
luma 75.1 (bar 70).

Budget (`audit.json`): heist_play 83,887 triangles (58,658 mesh, 25,229
outline), 90 draws; heist_close 75,391; heist_dusk 83,673; realm_home
25,398 (R18: at most 25,409). All four pictures `ok`.

Score, the vault (lines 1-7): outline 2, three tones 2, grounding 2,
materials 2, three sizes of detail 2, accent 2, chunky form 2. Score, the
house: outline 2, three tones 2, grounding 2, materials 2 (stone, thatch,
timber, brick), three sizes of detail 2 (walls and roof; blocks and
tiers; joints and planks), accent 2 (the warm window), chunky form 2.
These are my readings; the verifier scores blind.

Still short of the bar, for the handoff: the thatch's own texture is soft
at play size; a shader-side rim on the roof (LL1's files) would separate
its tiers further.

## After the code review (requesting-code-review, on 3b35bf94)

- **The dome's bar is the model's measure.** M121's bar ("the dome at
  most about 1.15 times the drum") is the test `_vault_drum`, on the
  model at mid height (the drum's stone y 0.85 to 1.15 against the dome
  above): 1.01 at FULL, passing, as in the buildings rounds 32 to 34
  (1.10 to 1.14). `_vault_footing` holds it at the drum's low stone too
  (1.05). The screen readings in `vault_measure.json` are a second look:
  1.018 against the drum's top rows, 1.206 against the median of its
  waist (the drum narrows under its skirt of sconces, so its waist reads
  thinner than its stone). The comment in `tools/art/world/vault.mjs`
  ("seen at play") means this model measure; it is left as it is so the
  vault's `source_sha1` in the manifest still matches its export. Request
  WM1-R23 in the handoff asks the verifier which reading is the bar.
- **The kit's house lamp post is stouter** (`building_kit.gd`): its oak
  post 0.068 of a unit across (was 0.052), so `_kit_lamp` reads it at
  0.045 or more by its oak colour. That test had been counting nothing
  in its height band, so it passed without measuring the post. The
  round 3 pictures predate this widening by 0.016 of a unit; at play size
  the change is under a pixel.
- **`audit.json`'s `main` field** holds the commit the pictures were
  rendered on (the branch's head, e37b7159, which held main at that
  time), not main's own head.
- **The lantern ward's MID is 419 triangles** as exported
  (`client/art/world/manifest.json`), 19 over the prop's "about 400"; it
  was 416 before this task. The pylon's MID is 384. FULL: ward 1,780,
  pylon 1,756. Both fit inside the heist's budget above.
- **The D39 tests are in `client/tests/world_model_vault_tests.gd`**
  (`_vault_footing`, `_vault_lamp_clear`, `_kit_lamp`, `_lamp_posts`),
  which `WorldModelTests` runs. They moved there because the full checks
  on 3b35bf94 failed gdlint: `world_model_tests.gd` had grown past its
  1,000 lines.
