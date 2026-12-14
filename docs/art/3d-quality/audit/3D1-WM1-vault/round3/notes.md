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
