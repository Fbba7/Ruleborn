# Round 3: warmer stone, darker plinth, mossy pad, warmer light, a thrown shadow you can see

`sheet.jpg` holds every audit view, laid out as before (main) | after |
after in gray, with the same settings (audit.py and the stored day-0
shots). `play.jpg` and `close.jpg` are the play camera and the close
zoom, panels hidden; the `_gray` and `before_*` files are their gray and
before versions.

The first home render of this round showed the MID dome as a dark hollow.
Godot's importer had generated its own levels of detail from the already
budgeted mesh, and at home's distance the lowest of them dropped the lid.
The vault's glbs are now imported without LODs or shadow meshes. A test
fails before that change and passes after it (WorldModelTests, "keeps its
whole mesh at every distance"). The pictures here are taken after the
change.

## Score (scoring sheet lines 1 to 7, the vault only; 0, 1 or 2 each)

Judged at the play camera first, then the close zoom.

| Line | Before | Round 2 | Round 3 | What is missing |
|---|---:|---:|---:|---|
| 1 Outline | 1 | 1 | 2 | Dome on drum on plinth reads at once in gray, at the heist and at home; the MID dome is round now |
| 2 Three tones | 1 | 1 | 1 | Lit top and lit side separate, but the shade side is only a little darker than the lit side; in gray the dome's dark side does not drop far enough |
| 3 Grounding | 0 | 1 | 2 | Contact patch plus a soft thrown shadow, visible at play size |
| 4 Materials | 0 | 1 | 1 | Tiles, gold ribs and plinth stone are told apart; the drum still reads as pale lavender plaster more than warm stone, and the gold has no bright highlight at play size |
| 5 Three sizes | 1 | 2 | 2 | Dome, drum and plinth; ribs, blocks, door ring and lanterns; tiles, rivets and chips |
| 6 Accent | 2 | 1 | 2 | The magenta dome and its gem are the strongest accent near it; in gray the vault stands off the ground |
| 7 Chunky, bevelled | 1 | 2 | 2 | No thin part and no knife edge |
| **Total of 14** | **6** | **9** | **12** | |
| **Of 20** | **9 (below)** | **13 (below)** | **17 (near)** | |

## Measures (audit.py, against main's befores)

- Mask figures are unchanged from main: band 0.8372, panels 0.0609, the
  same heights in every view.
- Budget lines are no worse than main:
  - heist_world: 84602 triangles and 70 draws, against 85446 and 70;
  - heist_close: 76416 and 71, against 77260 and 73;
  - realm_home: 29207 and 74, against 29790 and 76.

## Revise for round 4

- Three tones: a deeper shade side, a narrower wrap, and more of the lit
  side's warmth kept off the shade, so the dome's dark side drops a full
  step in gray.
- Materials:
  - the drum's stone warmer, a sand-ochre with darker joints, so it no
    longer reads as plaster;
  - a bright highlight baked on the gold ribs and rim where the light
    strikes them.
