# Vault, round 12 (rejected, not kept)

Tried: a heavy surround around the door, so the door reads as a vault's
at play size. It is a thick ring (radius 0.22 to 0.30 m) standing proud of
the drum, with a bevelled front edge and twelve big brass rivets. It was
painted as iron first, then as plinth stone.

Measured and seen against round 10:

- The shade split rose from 64 to 66 (hour 12, yaw 0.785).
- Triangles: FULL 1479 shut and 1779 open, MID 578 and 678, all within
  budget.
- In either paint the ring bakes as a dark band that merges with the dark
  door leaf (`door_compare.png`: round 10 on top, then iron, then stone).
  Its outer outline is lumpy after decimation.
- It covers the lit drum stone and the tile courses around the door,
  which gave the front its value range.
- At the play camera (`play_iron.png`), the door reads a little larger
  but not heavier. The rivets read; the ring does not read as metal.

The gain is not "clear", so the ring is reverted. The committed vault
stays round 10's (c1d2104f). A heavier door needs a lighter, crisper
frame that the bake keeps lit, not a wider dark ring. That stays on the
missing list.
