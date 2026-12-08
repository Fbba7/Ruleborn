# Vault round 8: a quieter dome, the gem as the accent

Made after a blind score of round 7 (scoring sheet lines 1 to 7, pictures
only, scorer without my score): play 6 of 14 and close 6 of 14, about 8.6
of 20 each, with line 3 (grounding) at 0 at both zooms. The scorer's main
asks: ground the building, quiet the dome so one accent leads, and make
the base read as a heavy vault.

Changes in `tools/art/world/vault.mjs`:

- dome: the roof palette is a deep plum (light #A84E8E, mid #6A2660,
  shadow #2C0A30; was #C9509E, #8E2A72, #420C3C), so the saturated dome no
  longer competes with the star;
- star gem: glow 0.48 (was 0.4);
- drum: each block's own tone and its sun-bleached middle are stronger,
  and the joints wider, so the courses read where the drum shows.

Measured (the shade script, 45 degrees, noon): lit 85, shade 14, split 71
gray levels (round 7: 74). Triangles unchanged: FULL 1473 shut / 1773
open, MID 575 / 675. Export test 5 of 5.

Pictures: `play.png`, `close.png`, their gray versions, and round 7's
play and close as `before_round7_*.png`.

Grounding: these renders are made on the branch, which has not merged
main yet. LL1's thrown shadows (3D1-LL1-shadows, on main) and its light
(3D1-LL1-light, not yet on main) are not in them, so the building has no
cast shadow here. Line 3 is scored again on main, after the merge (D25).

Still missing: rivets or bolts at the rib crossings and along the rim;
chips and wear on the tile edges; the drum is mostly hidden under the dome
at the play camera, so the gray shape still reads as a dome on a short
stem; the dark slivers at the rim near the star; the decimated dome's
facets at the close zoom.

Self-score (lines 1 to 7): outline 1, three tones 1, grounding 0 (no cast
shadow on the branch), materials 1, three sizes of detail 1, accent 1 (the
gem stands out more; the realm's accent hue is still close to the roof's),
chunky form 1: 6 of 14, about 8.6 of 20, the same as the blind score of
round 7. The change is a small step on line 6, not a full point.
