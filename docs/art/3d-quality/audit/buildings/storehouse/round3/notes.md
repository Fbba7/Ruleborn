# Storehouse, round 3

Fixes from round 2: the side braces stop at the windows' frames; the
shingles are sculpted in relief (courses lapped in the bake), with a ridge
capsule and a batten at the roof's knee; the front gable gets framing
boards around the loft.

What reads in gray at play size: the two-pitched roof and its knee, the
shingle courses, the frame, the doors' crosses, the loft, the crates.

Still wrong:
- A dark wedge runs up the roof's back slope from the eave, on both sides,
  in every light. Not the shadow map (it stays with shadows off), not the
  paint (it stays with a plain gray material): the mesh's vertex normals.
  After decimation, long triangles join the slope to the eave's underside
  and the knee, and the smooth normals bend toward the underside, so the
  shader shades part of the slope as if it faced down.
- The roof's lit and shade slopes are close in tone at the close zoom.

Score (sheet lines 1-7): silhouette 2, read at play size 2, materials 2,
light and form 1, ground contact 2, colour 2, finish 0: 11 of 14, about 15/20
(the wedge is a fault a player sees at play size).
