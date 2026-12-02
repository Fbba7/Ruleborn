# Vault, round 13 (rejected, not kept)

Tried: round 12's lesson, a heavier door from lit metal and not from a
dark ring. The brass frame's tube went from 0.032 to 0.046 m, with twelve
gold bolts of 0.024 m (there were eight of 0.017 m). The wheel lock went
bolder too: ring 0.084 m with a 0.019 m tube, 0.012 m spokes, 0.026 m
knobs and a 0.038 m boss. Triangles: FULL 1470 and 1770, MID 577 and 677.

Seen against round 10 (`door_compare.png`: round 10 on top;
`play_compare.png`: round 10 on the left):

- The bolder wheel bakes as a black squiggle. Its spokes and knobs come
  out as dark holes, read at play size as a glyph on the door.
- The frame's upper half takes a dark green cast. The frame does not
  read as brass all round.

The result is worse, so the change is reverted. The committed vault
stays round 10's (c1d2104f). Larger door hardware breaks in the bake at
this triangle budget. A heavier door would need the bake fixed for small,
deep parts first (the wheel sits in a 0.06 m pocket in front of the
leaf). That stays on the missing list.
