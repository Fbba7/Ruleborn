# Vault, round 10

Pictures: `play.png`, `close.png` (and their gray versions); before: `before_round9_play.png`, `before_round9_close.png`.

## What changed (the round 7 blind score's "gold that reads as metal, with a highlight")

- `client/world/world_model.gdshader`: a metal glint on the gold trim only. The mask's trim channel is passed from the fragment to the light, which adds a highlight tinted by the gold itself (Blinn, tightness 12, strength 1.3) where the sun falls. Walls, roofs and gems stay matte (D16: soft look, no outline).
- It applies to every sculpted kind's trim. Shade splits re-measured, all at 40 or more: storehouse 50, garden 50, star well 49, guardian post 45, hearth 48, life pylon 84, static coil 53, lantern glare 47 (43 before), vault 64.

## Self-score and what is still missing

- The ribs and rim now brighten toward the sun and fall off away from it, so the gold reads as metal at the close zoom; at the play camera the ribs read lighter and cleaner.
- Still missing: grounding (LL1's shadows, not on the branch), chips and wear on the tile edges, a chunkier base and heavier door, black slivers at the rim near the star, bevelled rib ends.
- Self-score 7/14 (about 10/20). Not scored blind.
