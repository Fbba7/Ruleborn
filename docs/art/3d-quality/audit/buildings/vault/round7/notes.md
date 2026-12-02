# Vault round 7: clean gold ribs, sharper tiles

Made after round 6's open fault: the gold ribs carried an orange, blocky
fringe at both zooms.

## The cause

Not the bake. The paint maps were right in the files; the fringe came
from Godot's texture import. The world textures were set to VRAM
compression at normal quality (S3TC/DXT1 on desktop), and the vault's
were flipped to it by "detect 3D" on first use. DXT1 packs each 4 by 4
block into two colours, so a thin gold line on violet became gold,
violet and a muddy orange between them, in blocks.

## The fix

- Every texture under `client/art/world/` (36 `.import` files) now
  imports with VRAM compression at high quality (BPTC on desktop, ASTC
  on phones) and "detect 3D" off, so the setting stays as written.
  Cost: 8 bits per texel instead of 4, about 0.35 MB of video memory per
  512 map with its mipmaps, against about 0.17 MB before. The files on
  disk (the jpg and png the budget counts) are unchanged in size.
- `tools/art/world/vault.mjs`: on the dome the gold of the ribs is
  painted from the ribs' own centre lines, not from whichever detailed
  surface a texel was pulled onto, and the light across each rib follows
  a smooth rounded band. The low mesh cannot follow the ribs' edges, and
  the pull had left them ragged.
- `tools/art/world/bake.mjs`: passes the low mesh's own point to a
  model's `paint` as three extra arguments, so patterns can line up with
  what is drawn. The other models ignore them.

## Measured

Shade script (45 degrees, noon): split 74 gray levels (round 6: 73).
Triangles unchanged: FULL 1473 shut / 1773 open, MID 575 / 675.
Export test 5 of 5.

## Pictures

`play.png`, `close.png`, their gray versions, and `before_round6_close.png`
(round 6 at the same close zoom, with the fringe).

## Self-score

Lines 1 to 7, 0 to 2: outline 1, three tones 2, grounding 1, materials 1
(the gold now reads as metal at both zooms), three sizes of detail 2
(tiles, ribs and gem read at play size), accent 1, chunky form 1:
9 of 14, about 12.9 of 20. Not yet scored blind.

## Still missing

- The decimated dome still shows facets at the close zoom, at its edge.
- The drum reads weakly beside the dome: plain wall, small door.
- The dome's saturated roof tint competes with the gem as the accent.
- Small dark specks at the dome's top edge, by the star (gaps between
  rim and decimated dome).
- The ribs' relief is flatter than round 6's: the paint now carries
  their light more than their shape does.
