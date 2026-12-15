# Round 5: flat drum faces, joints painted from the game mesh

Renders: this branch at `46a969db`. Compares: `before_m131` (left)
against this round (right); heist_close and heist_play only.

Changes since round 4:
- **The drum's faces are flat**, with chipped arrises between them, so the
  decimated joints run straight and the facets read as dressed blocks
  (line 7, "relief on the drum's facets").
- **The paint's joints follow the game mesh**: the bake takes each joint
  from the low mesh's own point, so the projection onto the detailed
  surface cannot slide a painted joint off its groove.
- **The buttresses' feet and collars** sit inside the course.
- **The plinth's bevel** is 0.016, so the MID level keeps its corners
  (it read under 0.84 at MID before).

Measures at play: ratio 1.577, lower luma 91.2.

Budget: heist_play 58,578 mesh, 90 draws; heist_close 53,466, 81.
