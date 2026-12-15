# Round 7: the drum's joints crisp at close

Renders: this branch at `77bead02` (rendered with the paint change in the
working tree, so `audit.json` reads `2a4a1ed2`; it was committed unchanged). Compares: `before_m131` (left)
against this round (right). `drum_close_main_r6_r7.jpg`: the drum at
heist_close, main, round 6 and round 7.

Changes since round 6:
- **The drum's painted joints are wider and darker** (`vault.mjs`): a dark
  core to 0.016 and a soft shoulder to 0.04 (was 0.012 to 0.03). In round
  6 the rock foot and the course shared the atlas with the drum and its
  joints read soft at close; main's were crisper.
- Tried and dropped: giving the rock foot a smaller share of the atlas
  (a per-part texel weight in `mesh.mjs`). The drum's joints read the same,
  so the change was reverted; the shared exporter is unchanged.

Measures at play (`vault_measure.json`): ratio to the hearth 1.577 (bar
1.5); lower luma of the drum 88.3 (bar 70).

Budget (`audit.json`): heist_play 58,578 mesh triangles (main 57,432; at
most about 60,000), 90 draws (frame 143; under 150); heist_close 53,466
mesh, 81 draws; heist_dusk 58,364 mesh, 89 draws; realm_home 25,380
triangles (at most 25,409; main 25,384), 95 draws. All four `ok`.

Q3 at heist_dusk: c1 0.124, c2 0.1591 (main's vault at the same settings
0.1332 and 0.1673): within the audit's tolerance (0.03); see the handoff.

Score, the vault (lines 1-7, my reading; the verifier scores blind):
outline 2, three tones 2, grounding 2 (the rock foot rises into the
plinth, its lowest band and the ground's patch in shade), materials 2,
three sizes of detail 2, accent 2, chunky form 2.

Still short of the bar: the drum's block joints inside each facet are
shallow in the mesh at FULL's budget (the course's joints and the door's
frame stones are deep); a deeper cut there needs more triangles on the
drum.
