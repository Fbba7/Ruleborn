# Vault round 6: bigger tiles, a darker shade side, thicker gold

Made after a blind re-score of round 5 and the round 4 heist pictures
(scoring sheet lines 1 to 7, pictures only): play 7 of 14 (about 10 of 20),
close 6 of 14 (about 9 of 20), line 7 at 0 at the close zoom (a thin,
faceted rim). Far from D20's 20 of 20.

Changes in `tools/art/world/vault.mjs`:

- dome tiles: 4 rows (was 5), 13 at the widest row (was 20), so each tile
  is about 1.5 times as wide and tall; proud by 0.022 (was 0.016);
- gold ribs: 0.06 wide and 0.04 thick (were 0.044 and 0.032);
- gold rim: tube 0.046 (was 0.032), so the dome no longer ends in a
  knife-thin lip;
- dome paint: the tiles' own light and dark halved (lip 0.5, tone 0.15),
  and the dome's form light starts lower (0.16, was 0.3) with more of the
  violet shade (0.7), so the dome's shade side is its darkest part.

Measured (the shade script, 45 degrees, noon): vault lit 88, shade 14,
split 73 gray levels (round 5: 69). Triangles unchanged by the budget:
FULL 1473 shut / 1773 open, MID 575 / 675. Client tests 519 ok, 25 not
ok (all server-bound, as main); export test 2 of 2.

Pictures: `play.png`, `close.png`, their gray versions, and
`before_round5_close.png` (round 5 at the same close zoom).

Still missing, by the blind scorer: the decimated dome shows facets at
the close zoom; the ribs carry an orange fringe from the atlas edges
(texture bleed in the shared bake); the drum reads weakly; the dome's
saturated colour competes with the gem as the accent (the colour is the
realm's roof tint). Small dark specks at the dome's top edge in the close
gray are gaps between the rim and the decimated dome.

Self-score (lines 1 to 7, 0 to 2): outline 1, three tones 2 (73-level
split, shade side darkest), grounding 1, materials 1, three sizes of
detail 1, accent 1, chunky form 1: 8 of 14, about 11.4 of 20.
