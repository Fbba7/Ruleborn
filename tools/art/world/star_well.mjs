// The star well, sculpted (3D quality plan, task 5): the realm's first
// producer of Starlight, a round stone well on a stepped base, its water
// glowing gold, under a little shingled roof on two posts with a crank and a
// bucket, a star crystal on the ridge. Shapes in signed distance fields,
// paint through paint.mjs; exported by export_world.mjs (buildings.mjs).
//
// Built in the building kit's units (client/world/building_kit.gd, _star_well:
// one unit is the side times 0.92; the star well is side 2), so it stands
// where the kit's well stood: the base, the ring of blocks, the posts and the
// beam along x, the roof's slopes facing the front (+z) and the back. The
// model's units are the kit's times K; the game scales it by side / 2.
//
// What reads at the play camera comes first: the ring's big blocks and its
// dressed rim, the gold water, the roof's broad shingle rows, the crystal.
// The joints, the grain and the rope come after.

import { clamp, smoothstep, len2, roundBox, cylY, capsule, octPrism, noise3, fbm3, hash2, smax } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, flagstones, blocks, stoneFrom, planks,
  FORM, SOFT, METAL, GLOW, MATTE, WALL, ROOF, TRIM,
} from './paint.mjs';

export const K = 1.84;

export const BASE = 0, STONE = 1, RIM = 2, WATER = 3, WOOD = 4, SHINGLE = 5, RIDGE = 6, GEM = 7, GOLD = 8,
  IRON = 9, ROPE = 10, CRATE = 11, MOSS = 12, PAD = 13;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;
const TAU = Math.PI * 2;

// The kit's measures (kit units).
const RING_R = 0.33, RING_IN = 0.265, RING_OUT = 0.395; // the well's ring of blocks
const RING_Y0 = 0.18, RING_Y1 = 0.42, COURSE = 0.12;
const RIM_Y = 0.445, RIM_T = 0.052; // the dressed rim (a torus)
const WATER_Y = 0.395;
const POST_X = 0.36, BEAM_Y = 1.22;
const RIDGE_Y = 1.55, EAVE_Z = 0.36, ROOF_X = 0.55; // the roof: 45 degrees, ridge along x
const AXLE_Y = 1.02, WHEEL_X = 0.43;
const GEM_Y = 1.86;
const R2 = Math.SQRT1_2;

// A block of the ring: its course, its id and how far the point is from a
// joint, by arc length round the ring.
function ringBlock(x, y, z) {
  const a = Math.atan2(z, x);
  return blocks(a * RING_R, y - RING_Y0, (TAU * RING_R) / 12, COURSE, 1);
}

// The base: two stepped rounds of rough stone.
function base(x, y, z) {
  const r = len2(x, z);
  // The lower round flares a little to the ground.
  let d = cylY(x, y, z, 0.515 + 0.025 * (1 - smoothstep(0.0, 0.1, y)), 0.0, 0.1, 0.02);
  let d2 = cylY(x, y, z, 0.465, 0.08, RING_Y0 + 0.005, 0.015);
  if (DET > 0) {
    if (d < 0.03) {
      const a = Math.atan2(z, x);
      const b = blocks(a * 0.55, y + 0.04, (TAU * 0.55) / 15, 0.14, 3);
      // Big flags on top, chunky stones round the side.
      const top = blocks(x + 2.3, z + 1.1, 0.16, 0.13, 5);
      const e = y > 0.085 ? top.e : b.e;
      const id = y > 0.085 ? top.id : b.id;
      d += 0.006 * (1 - smoothstep(0.0, 0.01, e)) - (id - 0.5) * 0.007 + 0.002 * noise3(x * 60, y * 60, z * 60);
    }
    if (d2 < 0.03) {
      const a = Math.atan2(z, x);
      const b = blocks(a * 0.465, y - 0.08, (TAU * 0.465) / 14, 0.1, 4);
      d2 += 0.005 * (1 - smoothstep(0.0, 0.009, b.e)) - (b.id - 0.5) * 0.005;
    }
  }
  void r;
  U(d, BASE);
  U(d2, STONE);
}

// The ring of big blocks in two courses, each block a little proud or back.
function ring(x, y, z) {
  const r = len2(x, z);
  let d = Math.max(Math.max(r - RING_OUT, RING_IN - r), Math.abs(y - (RING_Y0 + RING_Y1) / 2) - (RING_Y1 - RING_Y0) / 2);
  if (d > 0.06) return;
  if (DET > 0 && d < 0.03) {
    const b = ringBlock(x, y, z);
    d += 0.008 * (1 - smoothstep(0.0, 0.012, b.e)) - (b.id - 0.5) * 0.008;
    d += 0.0018 * noise3(x * 70, y * 70, z * 70);
  }
  U(d * 0.9, STONE);
}

// The dressed rim on the ring, the gold water inside it, and moss in the
// joints by the foot.
function rim(x, y, z) {
  const r = len2(x, z);
  const t = len2(r - RING_R, y - RIM_Y) - RIM_T;
  U(t, RIM);
  // The water, a little below the rim, with slow ripples.
  let w = Math.max(r - (RING_IN + 0.01), Math.abs(y - (WATER_Y - 0.03)) - 0.03);
  if (DET > 0) w += 0.002 * Math.sin(r * 90 - 1.3);
  U(w, WATER);
}

// The two posts on their stone feet, the beam, the knee braces, the axle,
// the crank wheel, the rope and the bucket.
function frame(x, y, z) {
  const ax = Math.abs(x);
  const px = ax - POST_X;
  if (Math.abs(px) < 0.12 && Math.abs(z) < 0.12) {
    U(roundBox(px, y - 0.49, z, 0.062, 0.045, 0.062, 0.014), RIM);
    let post = roundBox(px, y - 0.86, z, 0.038, 0.36, 0.038, 0.01);
    if (DET > 0 && post < 0.02) post += 0.0025 * noise3(x * 40, y * 8, z * 40);
    U(post, WOOD);
    // Iron bands near the top and the foot.
    U(Math.max(roundBox(px, y - 0.6, z, 0.043, 0.012, 0.043, 0.004), -post - 0.01), IRON);
  }
  // The beam with its ends cut square, a little proud of the posts.
  let beam = roundBox(x, y - BEAM_Y, z, 0.45, 0.034, 0.04, 0.01);
  if (DET > 0 && beam < 0.02) beam += 0.002 * noise3(x * 6, y * 60, z * 60);
  U(beam, WOOD);
  // Knee braces from the posts to the beam.
  U(capsule(ax, y, z, POST_X - 0.02, 1.06, 0, POST_X - 0.15, 1.2, 0, 0.017), WOOD);
  // The axle through the posts, and the crank wheel on the right.
  if (y > AXLE_Y - 0.14 && y < AXLE_Y + 0.14) {
    U(capsule(x, y, z, -POST_X - 0.04, AXLE_Y, 0, WHEEL_X + 0.03, AXLE_Y, 0, 0.026), WOOD);
    const wx = x - WHEEL_X, wy = y - AXLE_Y;
    U(len2(len2(wy, z) - 0.095, wx) - 0.019, WOOD);
    U(roundBox(wx, wy, z, 0.01, 0.1, 0.012, 0.004), WOOD);
    U(roundBox(wx, wy, z, 0.01, 0.012, 0.1, 0.004), WOOD);
    U(capsule(x, y, z, WHEEL_X, AXLE_Y + 0.085, 0, WHEEL_X + 0.08, AXLE_Y + 0.085, 0, 0.014), IRON);
    // The rope wound round the axle.
    U(capsule(x, y, z, -0.08, AXLE_Y, 0, 0.08, AXLE_Y, 0, 0.038), ROPE);
  }
  // The rope down to the bucket, and the bucket, bellied, its band of iron.
  U(capsule(x, y, z, 0, 0.72, 0, 0, AXLE_Y - 0.03, 0, 0.009), ROPE);
  if (len2(x, z) < 0.1 && y > 0.56 && y < 0.8) {
    const h = clamp((y - 0.6) / 0.1, 0, 1);
    let bk = Math.max(len2(x, z) - (0.058 - 0.012 * (1 - h)), Math.abs(y - 0.655) - 0.052) * 0.9;
    bk = Math.max(bk, -Math.max(len2(x, z) - 0.044, 0.69 - y));
    U(bk, Math.abs(y - 0.69) < 0.012 ? IRON : WOOD);
    U(Math.max(len2(x, z) - 0.046, Math.abs(y - 0.68) - 0.012), WATER);
    U(len2(len2(x, y - 0.72) - 0.055, z) - 0.006, IRON);
  }
}

// The roof: two slopes of broad shingles in three rows each side, each row's
// lip lapping the row below, its ridge capped; the gable ends open.
function roof(x, y, z) {
  const az = Math.abs(z), ax = Math.abs(x);
  const plane = (y + az - RIDGE_Y) * R2;
  if (Math.abs(plane) > 0.15 || y < 1.05) return;
  // Down the slope, from the ridge: three rows.
  const s = clamp((RIDGE_Y - y + az) * R2 / ((EAVE_Z + 0.02) * Math.SQRT2), 0, 1.2) * 3;
  const fr = s - Math.floor(s);
  let T = 0.026 + 0.022 * smoothstep(0.0, 0.92, fr) - 0.016 * smoothstep(0.92, 1.0, fr);
  if (DET > 0) {
    // Shingles across each row, every other row shifted half a shingle.
    const row = Math.floor(s);
    const u = (x + 3) / 0.1 + (row % 2) * 0.5;
    const e = Math.abs(u - Math.floor(u) - 0.5);
    T -= 0.006 * smoothstep(0.42, 0.5, e);
    T += 0.004 * (hash2(Math.floor(u), row) - 0.5) + 0.0015 * noise3(x * 40, y * 40, z * 40);
  }
  let d = Math.max(plane - T, -plane - 0.012) * 0.8;
  d = smax(d, az - EAVE_Z - 0.01, 0.025);
  d = smax(d, ax - ROOF_X - 0.012 * (1 - smoothstep(0.0, 0.05, plane)), 0.02);
  U(d, SHINGLE);
  // The ridge cap.
  U(Math.max(len2(y - RIDGE_Y - 0.03, z) - 0.04, ax - ROOF_X - 0.025), RIDGE);
}

// The star crystal on a gold mount above the ridge.
function crystal(x, y, z) {
  const gy = y - GEM_Y;
  if (Math.abs(gy) > 0.4 || Math.abs(x) > 0.2 || Math.abs(z) > 0.2) return;
  // Four-sided and tall, a star drawn up from the well, turned a quarter of
  // a side to face the camera with an edge, so one face is lit and one is
  // in shade.
  const c = R2;
  const rx = c * x - c * z, rz = c * x + c * z;
  const g = (Math.abs(rx) + Math.abs(rz) + Math.abs(gy) * (0.11 / 0.2) - 0.11) * 0.7;
  U(g, GEM);
  // The mount: a thin gold collar on a stub from the ridge.
  U(cylY(x, y, z, 0.022, RIDGE_Y + 0.04, GEM_Y - 0.16, 0.006), GOLD);
  U(len2(len2(x, z) - 0.05, gy + 0.17) - 0.011, GOLD);
}

// The crate by the base, turned a little; a sack of stars leaning on it.
function yard(x, y, z) {
  const c = Math.cos(0.5), s = Math.sin(0.5);
  const qx = x - 0.43, qz = z - 0.43;
  const rx = c * qx - s * qz, rz = s * qx + c * qz;
  if (Math.abs(rx) < 0.11 && Math.abs(rz) < 0.11 && y < 0.2) {
    let cd = roundBox(rx, y - 0.095, rz, 0.065, 0.065, 0.065, 0.01);
    if (DET > 0) cd += 0.003 * (1 - smoothstep(0.0, 0.006, Math.min(Math.abs(Math.abs(rx) - 0.055), Math.abs(Math.abs(rz) - 0.055), Math.abs(Math.abs(y - 0.095) - 0.055))));
    U(cd, CRATE);
  }
  // A tuft of moss and grass where the base meets the ground at the back.
  const mx = x + 0.38, mz = z + 0.36;
  if (len2(mx, mz) < 0.14 && y < 0.12) {
    let m = Math.max(len2(mx, mz) - 0.09, Math.abs(y - 0.03) - 0.04);
    if (DET > 0) m += -0.01 * fbm3(x * 30, y * 30, z * 30, 2);
    U(m, MOSS);
  }
}

// The pad: flagstones on an octagon, a little above the grass, as the
// hearth's, so the slice's buildings stand on one kind of ground.
function pad(x, y, z) {
  let d = octPrism(x, y, z, 0.58, -0.03, 0.03, 0.012);
  if (DET > 0 && d < 0.02 && y > 0) {
    const v = voronoi(x, z);
    d += 0.004 * (1 - smoothstep(0.0, 0.01, v));
  }
  U(d, PAD);
}

function voronoi(x, z) {
  const a = 0.13;
  return Math.abs(noise3((x / a + 11.3) * 0.9, 0, (z / a + 4.7) * 0.9)) * a;
}

function field(x, y, z) {
  acc.reset();
  if (y < 0.05) pad(x, y, z);
  if (y < RING_Y0 + 0.05) base(x, y, z);
  if (y > RING_Y0 - 0.06 && y < RIM_Y + 0.1) {
    ring(x, y, z);
    rim(x, y, z);
  }
  if (y > 0.42) frame(x, y, z);
  if (y > 1.05) roof(x, y, z);
  if (y > RIDGE_Y - 0.05) crystal(x, y, z);
  if (y < 0.2) yard(x, y, z);
  return acc.done();
}

// The model's field, in model units.
export function body(x, y, z) {
  const d = field(x / K, y / K, z / K) * K;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: body, min: [-1.12, -0.06, -1.12], max: [1.12, 3.78, 1.12] },
};

export function occluder(part, x, y, z) {
  return body(x, y, z);
}

// ---------------------------------------------------------------- the paint

// Heart's palette, as the kit's first-tier star well wears it: the stone and
// the rim toward heart's wall, the shingles toward heart's roof, through the
// mask; wood, iron, gold, the water and the crystal keep their own colours.
const PAL = {
  [BASE]: [hex('#B4A0AE'), hex('#806A84'), hex('#3E3050')],
  [STONE]: [hex('#FFF2DE'), hex('#EBCBAE'), hex('#9C6E62')],
  [RIM]: [hex('#FFF6E8'), hex('#E2C8B4'), hex('#8A6A66')],
  [WATER]: [hex('#FFF4B8'), hex('#FFD23C'), hex('#E0902A')],
  [WOOD]: [hex('#A06A40'), hex('#74482C'), hex('#3A2016')],
  [CRATE]: [hex('#C89A64'), hex('#9A6E44'), hex('#4E3020')],
  [SHINGLE]: [hex('#D8709E'), hex('#A84C7C'), hex('#4E1A40')],
  [RIDGE]: [hex('#C05E8E'), hex('#8E3A6A'), hex('#3E1232')],
  [GEM]: [hex('#FFF8D0'), hex('#FFD860'), hex('#C0702A')],
  [PAD]: [hex('#EADBC0'), hex('#BCA88C'), hex('#6A5654')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [IRON]: [hex('#9E95C0'), hex('#5A5070'), hex('#2C2440')],
  [ROPE]: [hex('#E8D8B0'), hex('#C0A878'), hex('#6A5638')],
  [MOSS]: [hex('#A8D460'), hex('#5E9A3A'), hex('#24481E')],
};

export const EMIT = { [WATER]: 0.75, [GEM]: 0.5 };

function ringStone(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  let c = stoneFrom(pal, ringBlock(kx, ky, kz), 0.007);
  // Grime and moss low on the ring, a gold wet sheen just under the rim.
  c = lerp3(c, lerp3(pal[2], hex('#6E8A44'), 0.45), (1 - smoothstep(RING_Y0, RING_Y0 + 0.08, ky)) * 0.4);
  return c;
}

function baseStone(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  const top = ny > 0.7;
  const b = top ? blocks(kx + 2.3, kz + 1.1, 0.16, 0.13, 5) : blocks(Math.atan2(kz, kx) * 0.55, ky + 0.04, (TAU * 0.55) / 15, 0.14, 3);
  let c = stoneFrom(pal, b, 0.008);
  // Moss creeping up from the grass.
  const creep = 1 - smoothstep(0.0, 0.07, ky + fbm3(x * 9, 0, z * 9, 2) * 0.05);
  return lerp3(c, hex('#5E7E36'), creep * 0.55);
}

function innerStone(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  return stoneFrom(pal, blocks(Math.atan2(kz, kx) * 0.465, ky - 0.08, (TAU * 0.465) / 14, 0.1, 4), 0.006);
}

function rimStone(m, x, y, z, nx, ny, nz, pal) {
  // Dressed stones round the rim: long, smooth, each its own tone.
  const kx = x / K, kz = z / K;
  const a = Math.atan2(kz, kx);
  const b = blocks(a * RING_R, 0.5, (TAU * RING_R) / 8, 1, 6);
  let c = lerp3(pal[1], b.id > 0.5 ? pal[0] : pal[2], Math.abs(b.id - 0.5) * 0.4);
  c = lerp3(c, mul3(pal[2], 0.7), (1 - smoothstep(0.002, 0.01, b.e)) * 0.8);
  return lerp3(c, pal[0], smoothstep(0.4, 0.95, ny) * 0.35);
}

function water(m, x, y, z, nx, ny, nz, pal) {
  // Bright rings of starlight from the middle, sparkles on them.
  const r = len2(x / K, z / K);
  const ripple = 0.5 + 0.5 * Math.sin(r * 70 - 1.3);
  let c = lerp3(pal[1], pal[0], ripple * 0.55 + (1 - smoothstep(0.0, 0.18, r)) * 0.35);
  c = lerp3(c, pal[2], smoothstep(0.17, 0.26, r) * 0.5);
  if (noise3(x * 90, 0.5, z * 90) > 0.42) c = lerp3(c, [1, 1, 0.95], 0.7);
  return c;
}

function wood(m, x, y, z, nx, ny, nz, pal) {
  // Grain runs along each piece: up a post, along the beam.
  const kx = Math.abs(x / K), ky = y / K;
  const upright = Math.abs(kx - POST_X) < 0.05 && ky < BEAM_Y - 0.03;
  return upright ? planks(ky, (Math.abs(nx) > 0.5 ? z : x) + 1, 0.025, pal, x, y, z) : planks(x, y + (Math.abs(ny) > 0.5 ? z : 0), 0.03, pal, x, y, z);
}

function crate(m, x, y, z, nx, ny, nz, pal) {
  return planks(Math.abs(nx) > 0.5 ? z : x, y + (Math.abs(ny) > 0.5 ? z : 0), 0.03, pal, x, y, z);
}

function shingles(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, az = Math.abs(z / K);
  const s = clamp((RIDGE_Y - ky + az) * R2 / ((EAVE_Z + 0.02) * Math.SQRT2), 0, 1.2) * 3;
  const row = Math.floor(s), fr = s - row;
  const u = (kx + 3) / 0.1 + (row % 2) * 0.5;
  const id = hash2(Math.floor(u), row + 3);
  // Each shingle its own tone, lighter toward its lip, dark under the row above.
  let c = lerp3(pal[1], id > 0.5 ? pal[0] : pal[2], Math.abs(id - 0.5) * 0.5);
  c = lerp3(c, pal[0], smoothstep(0.4, 0.92, fr) * 0.4);
  c = lerp3(c, pal[2], (1 - smoothstep(0.0, 0.25, fr)) * 0.5);
  const e = Math.abs(u - Math.floor(u) - 0.5);
  c = lerp3(c, mul3(pal[2], 0.8), smoothstep(0.43, 0.5, e) * 0.6);
  return c;
}

function gem(m, x, y, z, nx, ny, nz, pal) {
  // Facets, hard-edged: the ones toward the sun's side (+x) and the sky
  // light, the others amber, so the star reads as cut, not as a blob.
  const f = clamp(0.5 + 0.5 * (nx * 0.7 + ny * 0.5 + nz * 0.2), 0, 1);
  return lerp3(pal[2], pal[0], smoothstep(0.42, 0.62, f));
}

function padStone(m, x, y, z, nx, ny, nz, pal) {
  return flagstones(x / K, z / K, pal, 0.13, 0.4, 0.57);
}

function moss(m, x, y, z, nx, ny, nz, pal) {
  return lerp3(pal[1], pal[0], smoothstep(0.2, 0.9, ny) * 0.5 + fbm3(x * 50, y * 50, z * 50, 2) * 0.3);
}

const paintTable = painter({
  [BASE]: { pal: PAL[BASE], kind: FORM, mask: WALL, pattern: baseStone },
  [STONE]: { pal: PAL[STONE], kind: FORM, mask: WALL, pattern: (m, x, y, z, nx, ny, nz, pal) => (y / K > RING_Y0 - 0.005 ? ringStone : innerStone)(m, x, y, z, nx, ny, nz, pal) },
  [RIM]: { pal: PAL[RIM], kind: SOFT, mask: WALL, pattern: rimStone },
  [WATER]: { pal: PAL[WATER], kind: GLOW, emit: EMIT[WATER], pattern: water },
  [WOOD]: { pal: PAL[WOOD], kind: SOFT, pattern: wood },
  [CRATE]: { pal: PAL[CRATE], kind: SOFT, pattern: crate },
  [SHINGLE]: { pal: PAL[SHINGLE], kind: FORM, mask: ROOF, pattern: shingles },
  [RIDGE]: { pal: PAL[RIDGE], kind: FORM, mask: ROOF },
  [GEM]: { pal: PAL[GEM], kind: GLOW, emit: EMIT[GEM], pattern: gem },
  [GOLD]: { pal: PAL[GOLD], kind: METAL, mask: TRIM },
  [IRON]: { pal: PAL[IRON], kind: METAL },
  [ROPE]: { pal: PAL[ROPE], kind: SOFT },
  [MOSS]: { pal: PAL[MOSS], kind: SOFT, pattern: moss },
  [PAD]: { pal: PAL[PAD], kind: SOFT, pattern: padStone },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

void MATTE;
