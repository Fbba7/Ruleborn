// The world's sculpted buildings (3D quality plan, tasks H and 5): each
// one's sculpt module and, per part, its meshing grid cell and its
// triangle budget at each detail level. A building's looks (its meshes in
// the .glb) stay within the plan's ~1,800 triangles at FULL and ~700 at
// MID (plan section 5), save the vault's FULL, whose modelled relief (D40)
// takes it to about 2,900 (its tris below).
//
// A module exports PARTS (its signed distance fields and their boxes),
// `mat`, `paint`, `occluder` and, if it has more than one look, MESHES:
// (byPart, { merged, turned }) -> the meshes to write. Without MESHES the
// building is one mesh, "Body", of all its parts.

export const LEVEL = {
  full: { suffix: '', size: 512 },
  mid: { suffix: '_mid', size: 256 },
};

export const BUILDINGS = {
  vault: {
    module: './vault.mjs',
    // The paint at JPEG quality 88 keeps FULL under its 0.4 MiB (M139: the
    // modelled joints add UV seams, so the mesh grew).
    paintQuality: 88,
    parts: {
      // The rock foot and the plinth apart from the drum, so the plinth's
      // course keeps its corners at MID (3D1-WM1-vault); the base's cut
      // foot, hidden in the plinth, is dropped like an underside.
      Footing: { cell: 0.01, underside: 0.006 },
      // The dressed course, an explicit mesh (M138): kept whole, its block
      // edges creased; MID has its plain ring.
      Course: { crease: 40 },
      Base: { cell: 0.014, underside: 0.12, blunt: 100 },
      // The star above the crown's ball (world y 2.87: carving y 1.27 in the
      // lid's space) keeps its points: they are its form, not a fin.
      Lid: { cell: 0.016, blunt: 100, bluntKeepAbove: 2.87, meshCrease: 40, texel: 1.7 },
      Hoard: { cell: 0.016, blunt: 100 },
      // The drum's block courses, an explicit mesh (M138): kept whole at
      // FULL, left out at MID, where the base's drum stands in.
      Drum: { crease: 35 },
      // The door, an explicit mesh (M139): a closed disc in a bevelled
      // frame, kept whole at FULL; MID's base draws its door.
      Door: { crease: 35 },
      // The heaped boulders at the foot's corners (M139 item 4): faceted
      // hulls, kept whole at FULL, their facets creased; left out at MID.
      Rocks: { crease: 35 },
      // The braziers (M139), an explicit mesh: kept whole at FULL, their
      // facets creased; left out at MID, where the base's field draws them.
      Sconce: { crease: 35 },
    },
    tris: {
      // D40: the joints, the rock foot and the door-frame stones are modelled
      // in the game mesh, so FULL carries more (within rule 6's phone budget).
      // M138: the blocks are the Drum part's, so the base needs fewer.
      // M138 round 11: the course takes its share from the footing, and the
      // base gets 40 more (its stagger kept), paid by the lid and the hoard.
      // M139: the boulders (Rocks, 120) are paid by the footing (400 to 300),
      // whose corners they now cover. The braziers (Sconce, 60), modelled
      // apart from the base, are paid by the base (480 to 460, the braziers
      // no longer in it; below 460 it covers the drum's course joint), the
      // hoard (285 to 262) and the footing (300 to 292).
      full: { Footing: 255, Course: 240, Base: 460, Lid: 760, Hoard: 262, Drum: 800, Door: 400, Rocks: 120, Sconce: 60 },
      // MID's drum is a plain band of 30 (the decimated core alone caved
      // in), paid by the base, whose drum it hides, and the lid.
      mid: { Footing: 30, Course: 18, Base: 118, Lid: 120, Hoard: 100, Drum: 30, Door: 0, Rocks: 0, Sconce: 0 },
    },
  },
  hearth: {
    module: './hearth.mjs',
    parts: { Body: { cell: 0.012, underside: 0.006 } },
    tris: { full: { Body: 1780 }, mid: { Body: 690 } },
  },
  star_well: {
    module: './star_well.mjs',
    parts: { Body: { cell: 0.011, underside: 0.006 } },
    tris: { full: { Body: 1780 }, mid: { Body: 690 } },
  },
  garden: {
    module: './garden.mjs',
    parts: { Body: { cell: 0.009, underside: 0.006 } },
    tris: { full: { Body: 1780 }, mid: { Body: 690 } },
  },
  storehouse: {
    module: './storehouse.mjs',
    parts: { Body: { cell: 0.01, underside: 0.006, crease: 50 } },
    tris: { full: { Body: 1780 }, mid: { Body: 690 } },
  },
  guardian_post: {
    module: './guardian_post.mjs',
    parts: { Body: { cell: 0.01, underside: 0.006, crease: 50 } },
    tris: { full: { Body: 1780 }, mid: { Body: 690 } },
  },
  // The slice's pieces (fx_ground.gd's pieces()): built at twice their size
  // in metres (their module's PS), each one draw with its moving part. They
  // stand a tile wide at half scale, so their MID takes about 420 triangles:
  // the heist draws them beside the vault within main's triangles (M119).
  pylon_life: {
    module: './pylon_life.mjs',
    parts: {
      Body: { cell: 0.01, underside: 0.006, crease: 50 },
      Crest: { cell: 0.008, crease: 50 },
    },
    tris: { full: { Body: 1500, Crest: 280 }, mid: { Body: 340, Crest: 80 } },
  },
  ward_static_coil: {
    module: './ward_static_coil.mjs',
    parts: {
      Body: { cell: 0.008, underside: 0.006, crease: 50 },
      Orb: { cell: 0.008, crease: 50 },
    },
    tris: { full: { Body: 1560, Orb: 220 }, mid: { Body: 350, Orb: 70 } },
  },
  ward_lantern_glare: {
    module: './ward_lantern_glare.mjs',
    parts: {
      Body: { cell: 0.008, underside: 0.006, crease: 50 },
      Lantern: { cell: 0.007, crease: 50 },
    },
    tris: { full: { Body: 1420, Lantern: 360 }, mid: { Body: 330, Lantern: 90 } },
  },
};

// The files one building writes at one level.
export function files(name, level) {
  const base = `${name}${LEVEL[level].suffix}`;
  return [`${base}.glb`, `${base}_mask.png`, `${base}_paint.jpg`];
}
