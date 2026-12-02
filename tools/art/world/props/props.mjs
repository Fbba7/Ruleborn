// The realm's props, sculpted in code (3D quality plan, task 6,
// 3D1-KT1-props): round-crowned trees and trees in blossom, a chunky boulder,
// a cluster of stones, a leafy bush and a bush in flower. Each is a signed
// distance function in tile units (one tile is 1 wide), its foot at y = 0.
//
// The game mesh is meshed from the plain forms (setDetail(0)); the bake reads
// the full carving (setDetail(1)): the crowns' leaf clumps, the bark's
// grooves, the rock's chips. The paint gives each leaf clump its own lit top
// and shaded underside, so the crown reads as many clumps at the play camera,
// and the shade side of every main form sits well below its lit side.
//
// One bake serves every realm: the mask's wall channel is the foliage (the
// realm's plant colour in the game), its roof channel the rock (the realm's
// rock). The blossom, the flowers and the bark keep their painted colour.

import {
  clamp, mix, smoothstep, len2, len3, smin, smax, roundBox, ellipsoid, capsule, hash3, noise3, fbm3,
} from '../sdf.mjs';

export const LEAF = 0, BLOSSOM = 1, BARK = 2, ROCK = 3, BLOOM = 4;

let D = 1e9;
let M = 0;
let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;
function U(d, m) {
  if (d < D) {
    D = d;
    M = m;
  }
}
function done() {
  mat = M;
  return D;
}

// ---------------------------------------------------------------- clumps

// Cellular noise in 3D: the nearest seed (its centre and id) and the gap to
// the second nearest, for the leaf clumps and the rock's facets.
function worley3(x, y, z) {
  const ix = Math.floor(x), iy = Math.floor(y), iz = Math.floor(z);
  let d1 = 1e9, d2 = 1e9, cx = 0, cy = 0, cz = 0, id = 0;
  for (let k = -1; k <= 1; k++) for (let j = -1; j <= 1; j++) for (let i = -1; i <= 1; i++) {
    const gx = ix + i, gy = iy + j, gz = iz + k;
    const px = gx + 0.15 + 0.7 * hash3(gx, gy, gz);
    const py = gy + 0.15 + 0.7 * hash3(gx + 71, gy + 13, gz + 5);
    const pz = gz + 0.15 + 0.7 * hash3(gx + 7, gy + 101, gz + 29);
    const d = len3(px - x, py - y, pz - z);
    if (d < d1) {
      d2 = d1; d1 = d; cx = px; cy = py; cz = pz; id = hash3(gx + 3, gy + 17, gz + 41);
    } else if (d < d2) {
      d2 = d;
    }
  }
  return { d1, d2, cx, cy, cz, id };
}

// The size of a leaf clump (tile units) and how far its puff stands out.
const CLUMP = 0.17;
const PUFF = 0.04;

// A crown's surface, its leaf clumps raised at the bake.
function leafy(d, x, y, z, seed) {
  if (!DET || d > 0.08) return d;
  const w = worley3(x / CLUMP + seed, y / CLUMP, z / CLUMP - seed);
  // Each clump a dome: highest at its seed, sunk into a crease at its edge.
  const dome = 1 - smoothstep(0.0, 0.75, w.d1);
  return d - PUFF * dome + PUFF * 0.35 + 0.006 * noise3(x * 70, y * 70, z * 70);
}

// ---------------------------------------------------------------- trees

// A trunk that flares into roots at its foot and forks into the crown.
function trunk(x, y, z, h, r, lean) {
  let d = capsule(x, y, z, 0, -0.05, 0, lean, h, lean * 0.4, r * (1 - 0.25 * clamp(y / h, 0, 1)));
  // The root flare: three roots splayed into the ground.
  for (let k = 0; k < 3; k++) {
    const a = k * 2.094 + 0.6;
    d = smin(d, capsule(x, y, z, 0, 0.16, 0, Math.cos(a) * 0.17, -0.02, Math.sin(a) * 0.17, r * 0.5), 0.07);
  }
  // Two boughs up into the crown.
  d = smin(d, capsule(x, y, z, lean * 0.6, h * 0.62, 0, lean + 0.17, h + 0.06, 0.05, r * 0.55), 0.05);
  d = smin(d, capsule(x, y, z, lean * 0.6, h * 0.66, 0, lean - 0.14, h + 0.08, -0.07, r * 0.5), 0.05);
  if (DET && d < 0.03) {
    // Grooves that run up the bark.
    const a = Math.atan2(z, x);
    d += 0.007 * Math.abs(Math.sin(a * 7 + noise3(x * 9, y * 4, z * 9) * 2.5)) - 0.003;
  }
  return d;
}

// The crown's lobes: [x, y, z, rx, ry, rz] each, merged softly.
function crown(x, y, z, lobes, k) {
  let d = 1e9;
  for (const l of lobes) d = smin(d, ellipsoid(x - l[0], y - l[1], z - l[2], l[3], l[4], l[5]), k);
  return d;
}

const ROUND = [
  [0, 0.86, 0, 0.47, 0.4, 0.45],
  [0.22, 1.06, 0.1, 0.3, 0.27, 0.3],
  [-0.2, 1.1, -0.08, 0.28, 0.26, 0.28],
  [0.05, 0.74, 0.27, 0.27, 0.22, 0.24],
  [-0.24, 0.8, 0.12, 0.24, 0.22, 0.24],
];
const TALL = [
  [0, 0.92, 0, 0.38, 0.5, 0.37],
  [0.08, 1.28, 0.05, 0.26, 0.26, 0.26],
  [-0.16, 0.78, 0.17, 0.25, 0.25, 0.25],
  [0.2, 0.84, -0.12, 0.22, 0.24, 0.22],
];

function tree(x, y, z, lobes, leaf, seed, h, lean) {
  D = 1e9;
  U(trunk(x, y, z, h, 0.085, lean), BARK);
  U(leafy(crown(x, y, z, lobes, 0.1), x, y, z, seed), leaf);
  return done();
}

const treeA = (x, y, z) => tree(x, y, z, ROUND, LEAF, 0, 0.72, 0.03);
const treeB = (x, y, z) => tree(x, y, z, TALL, LEAF, 3.7, 0.66, -0.02);
const blossomA = (x, y, z) => tree(x, y, z, ROUND, BLOSSOM, 11.3, 0.72, 0.03);
const blossomB = (x, y, z) => tree(x, y, z, TALL, BLOSSOM, 17.9, 0.66, -0.02);

// ---------------------------------------------------------------- rocks

// A rock: a rounded block cut by a few planes into broad facets, so it reads
// as stone (flat, lit tops and steep shaded sides), chipped at the bake.
function rockShape(x, y, z, sx, sy, sz, seed) {
  let d = roundBox(x, y - sy * 0.82, z, sx, sy, sz, Math.min(sx, sy, sz) * 0.55);
  for (let k = 0; k < 5; k++) {
    const a = seed * 1.7 + k * 1.31, t = 0.5 + 0.55 * hash3(k, seed | 0, 9);
    const nx = Math.cos(a) * t, nz = Math.sin(a) * t, ny = 0.7 + 0.5 * hash3(seed | 0, k, 3);
    const l = len3(nx, ny, nz);
    const off = (0.82 + 0.14 * hash3(k + 5, seed | 0, 1)) * (sx + sy + sz) / 3 * 1.35;
    d = smax(d, (x * nx + (y - sy * 0.6) * ny + z * nz) / l - off, 0.02);
  }
  // Its top is a flatter plane, slightly tilted.
  d = smax(d, y - sy * 1.62 - x * 0.08 + z * 0.05, 0.03);
  if (DET && d < 0.03) {
    const w = worley3(x * 9 + seed, y * 9, z * 9);
    d += 0.012 * smoothstep(0.0, 0.25, w.d2 - w.d1) - 0.012 + 0.005 * fbm3(x * 30, y * 30, z * 30, 2);
  }
  return d;
}

function boulder(x, y, z) {
  D = 1e9;
  U(rockShape(x, y, z, 0.3, 0.17, 0.25, 2), ROCK);
  U(rockShape(x - 0.3, y, z - 0.16, 0.12, 0.07, 0.11, 5), ROCK);
  U(rockShape(x + 0.22, y, z + 0.22, 0.09, 0.05, 0.08, 7), ROCK);
  return done();
}

function stones(x, y, z) {
  D = 1e9;
  U(rockShape(x - 0.08, y, z + 0.02, 0.13, 0.08, 0.11, 11), ROCK);
  U(rockShape(x + 0.14, y, z - 0.08, 0.1, 0.06, 0.08, 13), ROCK);
  U(rockShape(x + 0.06, y, z + 0.15, 0.07, 0.04, 0.07, 17), ROCK);
  return done();
}

// ---------------------------------------------------------------- bushes

const BUSH = [
  [0, 0.17, 0, 0.27, 0.19, 0.25],
  [0.18, 0.13, 0.1, 0.17, 0.14, 0.16],
  [-0.17, 0.12, 0.08, 0.16, 0.13, 0.15],
  [0.02, 0.27, -0.04, 0.17, 0.14, 0.17],
];

function bushOf(x, y, z, leaf, seed) {
  D = 1e9;
  U(leafy(smax(crown(x, y, z, BUSH, 0.08), -y - 0.01, 0.04), x, y, z, seed), leaf);
  return done();
}
const bush = (x, y, z) => bushOf(x, y, z, LEAF, 23.1);
const bushBloom = (x, y, z) => bushOf(x, y, z, BLOOM, 29.5);

// ---------------------------------------------------------------- parts

const TREE_BOX = { min: [-0.62, -0.06, -0.58], max: [0.62, 1.5, 0.58] };
export const PARTS = {
  tree_a: { sdf: treeA, ...TREE_BOX },
  tree_b: { sdf: treeB, ...TREE_BOX },
  tree_blossom_a: { sdf: blossomA, ...TREE_BOX },
  tree_blossom_b: { sdf: blossomB, ...TREE_BOX },
  boulder: { sdf: boulder, min: [-0.48, -0.02, -0.4], max: [0.4, 0.5, 0.4] },
  stones: { sdf: stones, min: [-0.26, -0.02, -0.22], max: [0.28, 0.24, 0.26] },
  bush: { sdf: bush, min: [-0.4, -0.02, -0.32], max: [0.42, 0.46, 0.34] },
  bush_bloom: { sdf: bushBloom, min: [-0.4, -0.02, -0.32], max: [0.42, 0.46, 0.34] },
};

// The bake's occlusion: the part itself and the ground it stands on, so the
// foot of each prop sinks into a soft dark ring.
export function occluder(part, x, y, z) {
  return Math.min(PARTS[part].sdf(x, y, z), y + 0.004);
}

// ---------------------------------------------------------------- the paint

const hex = (h) => [parseInt(h.slice(1, 3), 16) / 255, parseInt(h.slice(3, 5), 16) / 255, parseInt(h.slice(5, 7), 16) / 255];
const lerp3 = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];
const mul3 = (a, k) => [a[0] * k, a[1] * k, a[2] * k];

// The colours the game tints from (PropModels): the heart realm's plant and
// rock (RealmPalette), each mixed as a light, a mid and a shadow tone.
export const REF = { leaf: '#5CC46A', rock: '#9C8A7A' };
const PAL = {
  [LEAF]: [hex('#B6F07A'), hex('#5CC46A'), hex('#1E5A4A')],
  [BLOOM]: [hex('#B6F07A'), hex('#5CC46A'), hex('#1E5A4A')],
  [BLOSSOM]: [hex('#FFE2F0'), hex('#F49CCB'), hex('#9A3C86')],
  [BARK]: [hex('#B07A4E'), hex('#6A4028'), hex('#2E1A22')],
  [ROCK]: [hex('#F2E6D2'), hex('#9C8A7A'), hex('#3E3450')],
};
const FLOWER = [hex('#FFF4FA'), hex('#FF8AC8'), hex('#B0306E')];
const GOLD = [hex('#FFF0B0'), hex('#FFC23C'), hex('#B0601E')];
const BERRY = [hex('#FFB27A'), hex('#E8503C')];
const MOSS = [hex('#C6EA7C'), hex('#6CB04E'), hex('#2C5A3A')];

const SHADE = hex('#5C4A9C'); // the toon ramp's violet shadow

// m: material; (x,y,z) point; (nx,ny,nz) normal; ao in [0,1] (1 open);
// cx convexity in [0,1]. Returns [r, g, b, wall, roof, trim, emit].
export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  const pal = PAL[m] || PAL[ROCK];
  // The props are placed at any yaw, so the bake's light comes from above
  // only (lit tops, dark undersides) and the game's sun adds the side light;
  // a baked side light would turn with each prop and fight the sun.
  const ndl = ny * 0.9 + 0.1;
  let wall = 0, roof = 0;
  let col;
  if (m === LEAF || m === BLOSSOM || m === BLOOM) {
    wall = m === BLOSSOM ? 0 : 1;
    // Each clump lit as its own small dome: its normal leans from the
    // crown's surface towards the clump's own centre.
    const s = m === BLOSSOM ? 7.9 : m === BLOOM ? 4.2 : 0;
    const w = worley3(x / CLUMP + s, y / CLUMP, z / CLUMP - s);
    let qx = (x / CLUMP + s - w.cx), qy = (y / CLUMP - w.cy), qz = (z / CLUMP - s - w.cz);
    const ql = len3(qx, qy, qz) || 1;
    qx /= ql; qy /= ql; qz /= ql;
    const bx = nx * 0.55 + qx * 0.45, by = ny * 0.55 + qy * 0.45, bz = nz * 0.55 + qz * 0.45;
    const bl = len3(bx, by, bz) || 1;
    const cl = (by / bl) * 0.9 + 0.1;
    // The crown's form light first (lit top, shaded underside), then each
    // clump's own light on it, and a dark crease between clumps.
    // The form leads, so the crown reads as one lit mass at the play camera
    // with its shade side well below its lit side; the clumps ride on it.
    const form = smoothstep(-0.25, 0.85, ndl);
    const clump = smoothstep(-0.3, 0.9, cl);
    let t = clamp(form * 0.85 + clump * 0.28 - 0.08, 0, 1);
    t *= mix(0.72, 1, smoothstep(0.02, 0.18, w.d2 - w.d1));
    // A firmer split between the lit top and the shaded sides and underside.
    t = smoothstep(0.05, 0.95, t);
    col = t < 0.5 ? lerp3(pal[2], pal[1], t * 2) : lerp3(pal[1], pal[0], (t - 0.5) * 2);
    // Clumps differ a little in tone, as a painter's dabs.
    col = mul3(col, 0.95 + 0.1 * w.id);
    // Leaf tips: a few sunlit specks on the lit clumps.
    if (noise3(x * 140, y * 140, z * 140) > 0.45 && clump > 0.6) col = lerp3(col, pal[0], 0.45);
    if (m === BLOOM) {
      const f = worley3(x * 9 + 3, y * 9, z * 9);
      if (f.d1 < 0.5 && ny > -0.35) {
        // The bush in flower is the realm's warm accent: dense gold blooms
        // over its lit side, a few white ones among them, so the whole
        // bush reads as one bright spot at the play camera.
        const p = f.id > 0.85 ? FLOWER : GOLD;
        let fc = f.id > 0.85 ? p[0] : f.id > 0.4 ? p[0] : p[1];
        fc = lerp3(p[2], fc, smoothstep(-0.4, 0.6, ndl) * 0.75 + 0.25);
        const k = smoothstep(0.5, 0.3, f.d1);
        col = lerp3(col, fc, k);
        wall *= 1 - k;
      }
    } else if (m === LEAF && cl > 0.35) {
      // A few warm berries on the leafy bushes and trees' lit clumps: small
      // accents of a second hue, so the green does not read as one flat field.
      const f = worley3(x * 12 - 5, y * 12, z * 12 + 5);
      if (f.id > 0.8 && f.d1 < 0.3 && ny > 0) {
        const k = smoothstep(0.3, 0.16, f.d1);
        col = lerp3(col, lerp3(BERRY[1], BERRY[0], smoothstep(0.2, 0.9, ndl)), k);
        wall *= 1 - k;
      }
    }
  } else if (m === BARK) {
    const a = Math.atan2(z, x);
    const g = Math.abs(Math.sin(a * 7 + noise3(x * 9, y * 4, z * 9) * 2.5));
    const t = smoothstep(-0.6, 0.7, ndl);
    col = lerp3(pal[2], pal[1], t);
    col = lerp3(col, pal[0], t * smoothstep(0.6, 1.0, g) * 0.35);
    col = lerp3(col, pal[2], (1 - smoothstep(0.0, 0.3, g)) * 0.5);
  } else {
    roof = 1;
    // Stone: flat lit tops, steep shaded sides, pale worn edges, a few
    // darker blotches; moss creeps over the tops.
    const t = smoothstep(-0.5, 0.8, ndl);
    col = t < 0.5 ? lerp3(pal[2], pal[1], t * 2) : lerp3(pal[1], pal[0], (t - 0.5) * 2 * 0.8);
    const blot = fbm3(x * 8, y * 8, z * 8, 3);
    col = mul3(col, 0.93 + 0.14 * blot);
    if (noise3(x * 60, y * 60, z * 60) > 0.5) col = mul3(col, 0.9);
    const moss = smoothstep(0.62, 0.9, ny + 0.25 * fbm3(x * 7, y * 7, z * 7, 3)) * smoothstep(0.05, 0.12, y);
    if (moss > 0) {
      const mc = lerp3(MOSS[2], lerp3(MOSS[1], MOSS[0], smoothstep(0.3, 0.9, ndl)), smoothstep(-0.2, 0.6, ndl));
      col = lerp3(col, mc, moss);
      // Moss takes the realm's plant colour; the rock under it its rock.
      wall = moss;
      roof = 1 - moss;
    }
  }
  // Worn, sunlit edges; a cool occlusion; sky light on what faces up.
  const edge = smoothstep(0.3, 0.8, cx);
  col = lerp3(col, [Math.min(1, col[0] * 1.2 + 0.05), Math.min(1, col[1] * 1.18 + 0.05), Math.min(1, col[2] * 1.12 + 0.04)], edge * 0.5);
  const occ = 1 - ao;
  col = lerp3(col, [col[0] * SHADE[0] * 1.1, col[1] * SHADE[1] * 1.1, col[2] * SHADE[2] * 1.1], clamp(occ * 1.4, 0, 0.75));
  // The foot sits in its own shade, so the prop stands off the ground.
  col = lerp3(col, mul3(col, 0.55), (1 - smoothstep(0.0, 0.07, y)) * 0.8);
  const sky = clamp(ny, 0, 1) * ao;
  col = lerp3(col, [col[0] * 0.95 + 0.03, col[1] * 0.99 + 0.04, col[2] * 1.05 + 0.07], sky * 0.25);
  return [clamp(col[0], 0, 1), clamp(col[1], 0, 1), clamp(col[2], 0, 1), wall, roof, 0, 0];
}
