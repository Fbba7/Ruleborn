# Round 6: contact shade at the foot, the untextured mesh

Renders: this branch at `2a4a1ed2`. heist_close, heist_play and
heist_dusk were rendered with the contact change in the working tree
and committed unchanged as `2a4a1ed2`; realm_home was rendered at
`2a4a1ed2`, and `audit.json`'s header is from that run. Compares:
`before_m131` (left) against this round (right).

Changes since round 5 (line 3 at close: contact darkening and a thrown
shadow that read):
- **The rock's lowest band is in shade**: the warm bounce spares it and a
  contact band darkens it toward the shade tone (`vault.mjs`). The foot's
  paint is 0.66 of the course's light (test `_vault_contact`, at most 0.7;
  it read 1.30 before the change).
- **The ground's contact patch covers the vault's footprint**: radius
  1.0 (`VAULT_RADIUS`), fully dark just past the rock (0.96) and past
  the corner (0.97).
- `foot_zoom.jpg`: main, round 5, round 6 at close; `close_wide.jpg`:
  main against round 6.

The untextured game mesh (D40's check), main (left) against this branch
(right), same light, no paint:
- `gray_close.jpg`: 4.6 units across, 900 px.
- `gray_play.jpg`: the play size (230 px), enlarged three times.
- `gray_low.jpg`: low and turned 25°, 2.6 units across.
It shows the rock skirt with its slopes and crevices, the chunky stepped
course with its blocks, the flat drum facets with real arrises, the
buttresses and the door's frame stones; main stands on a flat slab. The
drum's block joints inside each facet are shallow at FULL's 2,614
triangles: they read in the paint and as a soft line in the mesh, not as
a deep cut.

Measures at play: ratio 1.577, lower luma 91.1.

Budget: heist_play 58,578 mesh, 90 draws (frame 143); heist_close
53,466, 81; heist_dusk 58,364, 89; realm_home 25,380 triangles, 95 draws.

Q3 at heist_dusk: c1 0.1399, c2 0.1652 (main's vault 0.1332 and 0.1673).
