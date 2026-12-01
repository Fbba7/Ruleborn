# Round 4: the baked light follows the game's sun, stone blocks with dark joints, a gold glint

`sheet.jpg` holds every audit view, laid out as before (main) | after |
after in gray, with the same settings (audit.py and the stored day-0
shots). `play.jpg` and `close.jpg` are the play camera and the close
zoom, panels hidden; the `_gray` and `before_*` files are their gray and
before versions. `realms.jpg` is question 1's picture (below).

What changed from round 3:

- **The bake's key light comes from the game's sun.** Rounds 1 to 3 baked
  the light from the upper left (−x). Every realm's sun in the game comes
  from +x (RealmPalette LIGHTS), so the two lights cancelled out and the
  dome's shade side stayed close to its lit side. The key light is now
  (12, 20, 8), normalised, and the vault is lit on the right in the bake
  and in the game alike.
- **The drum is laid in stone blocks.** It used to read as pale plaster.
  Each block is now painted on its own, a warm sand-ochre, with darker
  joints between the blocks.
- **The gold has a glint.** A bright highlight is baked where the light
  strikes the ribs and rim.
- **The roof tint no longer bleeds into the ribs.** When the game tints
  the vault (tidehold), the gold ribs used to turn greenish at their
  edges. The shader now weights the roof tint by `m.g * (1.0 - m.b)`.

A fifth round was tried: a wider form light on the dome's scales and a
cool shade side. It changed the paint by about 1 level in 255 on average,
and the gray patches by at most 1 level, with no difference to be seen
side by side. It was reverted, so the bake on the branch is round 4's.

## Score (scoring sheet lines 1 to 7, the vault only; 0, 1 or 2 each)

Judged at the play camera first, then the close zoom.

| Line | Before | Round 2 | Round 3 | Round 4 | What is missing |
|---|---:|---:|---:|---:|---|
| 1 Outline | 1 | 1 | 2 | 2 | Dome on drum on plinth reads at once in gray, at the heist and at home |
| 2 Three tones | 1 | 1 | 1 | 1 | The drum and plinth now have a clear lit side and shade side (drum 136 against 58 in gray). The dome's scales carry their own light and dark, so its shade side is still only a little below its lit side (121 against 112). The dome needs larger forms of light and shade than the scales, for example fewer, bigger scale rows, or a darker painted band on its shade side |
| 3 Grounding | 0 | 1 | 2 | 2 | Contact patch plus a soft thrown shadow, visible at play size |
| 4 Materials | 0 | 1 | 1 | 2 | Tiles, gold, block stone and plinth stone are told apart at play size; the gold glints at the close zoom |
| 5 Three sizes | 1 | 2 | 2 | 2 | Dome, drum and plinth; ribs, blocks, door ring and lanterns; tiles, joints, rivets and chips |
| 6 Accent | 2 | 1 | 2 | 2 | The magenta dome and its gem are the strongest accent near the vault; in gray the vault stands off the ground |
| 7 Chunky, bevelled | 1 | 2 | 2 | 2 | No thin part and no knife edge |
| **Total of 14** | **6** | **9** | **12** | **13** | |
| **Of 20** | **9 (below)** | **13 (below)** | **17 (near)** | **18.6 (at, by my own reading)** | |

This is my own score. The verifier scores without reading it.

## Measures (audit.py, against main's befores)

Gray values in `close_gray.jpg` (mean of a 13 × 13 patch, 0 to 255):

| Patch | Round 3 | Round 4 |
|---|---:|---:|
| Dome top | 139 | 144 |
| Dome, left (shade) | 116 | 112 |
| Dome, right (lit) | 106 | 121 |
| Drum, left (shade) | 62 | 58 |
| Drum, right (lit) | 111 | 136 |
| Plinth front | 84 | 95 |

In round 3 the dome's lit side was darker than its shade side. In round
4 the order is right, and the drum's step from shade to lit is 78 levels.

- Mask figures are unchanged from main: band 0.8372, panels 0.0609, the
  same heights in every view.
- Budget lines are no worse than main:
  - heist_world: 84602 triangles and 70 draws, against 85446 and 70;
  - heist_close: 76416 and 71, against 77260 and 73;
  - realm_home: 29207 and 74, against 29790 and 76;
  - heist_dusk: 84650 and 70; builder: 35178 and 72.

## Question 1: one tinted bake or a bake per realm

`realms.jpg`, left to right:

1. the heart's bake as the game shows it at the heart;
2. the same bake, tinted in the game with tidehold's colours through the
   mask;
3. a bake painted for tidehold in full colour.

The tinted vault (2) and tidehold's own bake (3) are close. They have
the same gold ribs, the same stone and the same light. The tinted roof is
a little darker and greener than tidehold's own, which is bluer and a
little lighter. That gap is in the realm's roof colour and its reference
colour, which the game's palette can tune; it is not in the bake. One
neutral bake with a tint mask wins. A bake per realm would add, per building:

- full level: 164767 bytes;
- mid level: 54472 bytes;
- together: 219239 bytes, about 0.21 MB per realm.

Over 7 realms that is about 1.5 MB, or about 1.3 MB more than the one
bake, for a gain that cannot be seen.
