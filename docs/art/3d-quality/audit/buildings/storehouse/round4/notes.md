# Storehouse, round 4

Fix from round 3: the export keeps sharp edges sharp. A building part can
set `crease` (degrees) in tools/art/world/buildings.mjs; its normals then
come from `creaseNormals` in tools/art/world/mesh.mjs, which splits a
vertex where its faces turn more than that angle and averages each side on
its own. The storehouse sets 50 degrees. The hearth, star well and garden
export as before. `roof-top-plain.png` is the roof from straight above in
plain gray, with no ground and no shadow: both slopes are even, and the
wedge is gone. The triangle counts stay 1,773 at FULL and 690 at MID; the
vertex count grows with the split edges.

What reads in gray at play size: the two-pitched roof, its knee and ridge,
the shingle courses, the dark frame on light planks, the doors' crosses and
the star lock, the loft's hay, the crates and the sacks on a flagstone pad
that stands off the grass.

Still missing:
- The roof's lit and shade slopes are close in tone when the barn faces
  the camera: both slopes face the camera and the sun nearly alike. The
  split is clear on the side view; the in-game split is measured once the
  stage hook is in.
- The plinth stones are small at play size; a broader course would read
  sooner.

Score (sheet lines 1-7): silhouette 2, read at play size 2, materials 2,
light and form 1, ground contact 2, colour 2, finish 2: 13 of 14, about 18/20.
