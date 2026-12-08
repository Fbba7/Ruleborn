// The storehouse, sculpted (3D quality plan, task 5): the realm's barn. Plank
// walls on a stone plinth inside a dark timber frame, a two-pitched roof of
// lapped shingles (steep below, shallow above), great double doors with
// cream cross braces and a gold star lock, a hay loft high in the front
// gable with a hoist beam and a sack on its rope, and crates and grain sacks
// by the doors. Shapes in signed distance fields, paint through paint.mjs;
// exported by export_world.mjs (buildings.mjs).
//
// Built in the building kit's units (client/world/building_kit.gd,
// _storehouse, first look), so it stands where the kit's storehouse stood:
// the ridge along z, the doors on +z. The model's units are the kit's times
// K; the game scales it by side / 2.
//
// What reads at the play camera comes first: the barn's broken roof line,
// the big doors with their crosses, the dark frame at the corners and the
// hay loft. The shingles, the plank joints and the crate slats come after.

import { clamp, smoothstep, len2, roundBox, capsule, ellipsoid, star5, noise3, fbm3, hash2, smax } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, flagstones, planks, blocks, stoneFrom,
  FORM, SOFT, METAL, GLOW, MATTE, WALL, ROOF, TRIM,
} from './paint.mjs';

export const K = 1.84;

export const PAD = 0, PLINTH = 1, PLANK = 2, FRAME = 3, SHINGLE = 4, RIDGE = 5, DOOR = 6, BRACE = 7, GOLD = 8,
  IRON = 9, GLASS = 10, DARK = 11, HAY = 12, CRATE = 13, SACK = 14, ROPE = 15;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The kit's measures (kit units).
const WX = 0.46, WZ = 0.36; // the walls' half sizes
const W0 = 0.085, W1 = 0.58; // the walls' foot and the eaves' beam
const RZ = 0.45; // the roof's half length, past the gables
// The roof's profile, from the eave to the ridge: steep below, shallow above.
const P0 = [0.535, 0.545], P1 = [0.315, 0.79], P2 = [0, 0.925];
const ROOF_T = 0.045; // the shingles' thickness
const PADX = 0.57, PADZ = 0.53;

// ------------------------------------------------------------- the profile

// The signed distance in the (|x|, y) plane to the roof's profile, positive
// above it, and how far along it from the ridge (for the shingle rows).
function profile(ax, y) {
  const seg = (a, b) => {
    const ex = b[0] - a[0], ey = b[1] - a[1];
    const t = clamp(((ax - a[0]) * ex + (y - a[1]) * ey) / (ex * ex + ey * ey), 0, 1);
    return { d: len2(ax - a[0] - ex * t, y - a[1] - ey * t), t, l: len2(ex, ey) };
  };
  const lo = seg(P0, P1), hi = seg(P1, P2);
  const h = ax > P1[0] ? P1[1] + (ax - P1[0]) * (P0[1] - P1[1]) / (P0[0] - P1[0]) : P2[1] + ax * (P1[1] - P2[1]) / P1[0];
  const below = y < h;
  if (lo.d < hi.d) return { d: below ? -lo.d : lo.d, s: hi.l + (1 - lo.t) * lo.l, lower: true };
  return { d: below ? -hi.d : hi.d, s: (1 - hi.t) * hi.l, lower: false };
}

// ------------------------------------------------------------------ pieces

// One window on a face: `u` along it, `v` up it, `n` out of it (0 on the
// face). Carves the wall (returned) and adds its frame, sill and glass.
function windowAt(wall, u, v, n, hw, hh) {
  if (Math.abs(u) > hw + 0.05 || Math.abs(v) > hh + 0.06 || n > 0.05 || n < -0.06) return wall;
  const hole = Math.max(roundBox(u, v, 0, hw, hh, 1, 0.008), -n - 0.02);
  wall = Math.max(wall, -hole);
  U(roundBox(u, v, n + 0.018, hw, hh, 0.004, 0.002), GLASS);
  const outer = roundBox(u, v, n - 0.004, hw + 0.02, hh + 0.02, 0.012, 0.005);
  const fr = Math.max(outer, -roundBox(u, v, n, hw, hh, 0.05, 0.004));
  const bars = Math.min(roundBox(u, v, n + 0.01, 0.006, hh, 0.006, 0.003), roundBox(u, v, n + 0.01, hw, 0.006, 0.006, 0.003));
  U(Math.min(fr, bars), FRAME);
  U(roundBox(u, v + hh + 0.026, n - 0.01, hw + 0.03, 0.01, 0.018, 0.005), FRAME);
  return wall;
}

// The barn's body: plank walls up to the eaves, the gables filling the roof's
// profile at each end, with the door, the hay loft and the windows cut.
function body0(x, y, z) {
  const ax = Math.abs(x), az = Math.abs(z);
  const pr = profile(ax, y);
  let w = Math.max(roundBox(x, y - 0.5, z, WX, 0.5 - W0, WZ, 0.01), pr.d + 0.012);
  if (w > 0.1) return w;
  if (DET > 0 && w < 0.025) {
    // Upright boards, a groove between each: along x on the ends, along z on
    // the sides; in the gables, the boards run across.
    const side = ax - WX > az - WZ;
    const u = side ? z : x;
    const gable = !side && y > W1 + 0.01;
    const f = gable ? (y - W1) / 0.06 : (u + 1) / 0.075;
    const g = Math.abs(f - Math.floor(f) - 0.5);
    w += 0.004 * smoothstep(0.42, 0.5, g) + 0.0015 * (hash2(Math.floor(f), side ? 3 : 1) - 0.5);
    w += 0.0012 * noise3(x * 60, y * 12, z * 60);
  }
  // The great doors' opening.
  const dz = z - WZ;
  if (dz > -0.06 && ax < 0.25 && y < 0.5) {
    w = Math.max(w, -Math.max(roundBox(x, y - 0.26, 0, 0.19, 0.185, 1, 0.006), -dz - 0.03));
  }
  // The hay loft's opening, high in the front gable.
  if (dz > -0.06 && ax < 0.13 && Math.abs(y - 0.705) < 0.11) {
    w = Math.max(w, -Math.max(roundBox(x, y - 0.705, 0, 0.075, 0.075, 1, 0.006), -dz - 0.035));
  }
  // The windows: two at the back, two on each side, lit.
  w = windowAt(w, ax - 0.24, y - 0.34, -z - WZ, 0.05, 0.062);
  w = windowAt(w, az - 0.16, y - 0.34, ax - WX, 0.05, 0.062);
  return w;
}

// The dark timber frame: corner posts, the sill and the eaves' beams, the
// door's posts and lintel, the gable's beam, and a brace in each side bay.
function frame(x, y, z) {
  const ax = Math.abs(x), az = Math.abs(z);
  let f = 1e9;
  // Corner posts.
  f = Math.min(f, roundBox(ax - WX, y - (W0 + W1) / 2, az - WZ, 0.032, (W1 - W0) / 2 + 0.01, 0.032, 0.008));
  // The sill and the eaves' beams, round all four sides.
  for (const by of [W0 + 0.022, W1 - 0.012]) {
    f = Math.min(f, Math.max(roundBox(x, y - by, z, WX + 0.022, 0.022, WZ + 0.022, 0.006), -roundBox(x, y - by, z, WX - 0.012, 0.05, WZ - 0.012, 0)));
  }
  // The door's posts and lintel.
  if (z > WZ - 0.04) {
    f = Math.min(f, roundBox(ax - 0.215, y - 0.27, z - WZ - 0.006, 0.026, 0.205, 0.026, 0.006));
    f = Math.min(f, roundBox(x, y - 0.478, z - WZ - 0.008, 0.25, 0.026, 0.028, 0.006));
    // The hay loft's frame.
    const lf = roundBox(x, y - 0.705, z - WZ - 0.004, 0.095, 0.095, 0.018, 0.005);
    f = Math.min(f, Math.max(lf, -roundBox(x, y - 0.705, z - WZ, 0.075, 0.075, 0.1, 0.004)));
  }
  // A knee brace at each corner of the long sides, post to eaves' beam,
  // clear of the windows.
  if (ax > WX - 0.03) {
    const u = az, v = y;
    const a0 = [WZ - 0.03, W1 - 0.15], a1 = [WZ - 0.13, W1 - 0.02];
    const ex = a1[0] - a0[0], ey = a1[1] - a0[1];
    const t = clamp(((u - a0[0]) * ex + (v - a0[1]) * ey) / (ex * ex + ey * ey), 0, 1);
    const db = len2(u - a0[0] - ex * t, v - a0[1] - ey * t);
    f = Math.min(f, Math.max(db - 0.016, Math.abs(ax - WX - 0.006) - 0.014));
  }
  if (DET > 0 && f < 0.012) f += 0.0018 * noise3(x * 70, y * 20, z * 70);
  U(f, FRAME);
}

// The roof: a slab of lapped shingles on the profile, its rows stepping down
// the slope, each tile's foot a little proud; the eaves and the gable ends
// overhang.
function roof(x, y, z) {
  const ax = Math.abs(x), az = Math.abs(z);
  if (y < 0.48 || az > RZ + 0.03 || ax > P0[0] + 0.06) return;
  const pr = profile(ax, y);
  if (pr.d > 0.12 || pr.d < -0.08) return;
  let T = ROOF_T;
  if (DET > 0) {
    // Shingle rows, each thicker toward its foot; staggered tile joints.
    const row = 0.066;
    const fr = pr.s / row - Math.floor(pr.s / row);
    T += 0.009 * smoothstep(0.1, 0.95, fr) - 0.007 * smoothstep(0.95, 1.0, fr);
    const k = Math.floor(pr.s / row);
    const tz = (z + 1) / 0.09 + (k % 2) * 0.5;
    const j = Math.abs(tz - Math.floor(tz) - 0.5);
    T -= 0.004 * smoothstep(0.43, 0.5, j);
    T += 0.0025 * (hash2(Math.floor(tz), k) - 0.5) + 0.0015 * noise3(x * 40, y * 40, z * 40);
  }
  let d = Math.max(pr.d - T, -pr.d) * 0.85;
  // The eaves cut square across, the gables' ends overhanging.
  d = smax(d, ax - P0[0] - 0.01, 0.015);
  d = smax(d, az - RZ, 0.012);
  U(d, SHINGLE);
  // The ridge: a rounded cap along the top, and a board down each gable's
  // edge under the shingles.
  let r = capsule(x, y, z, 0, P2[1] + 0.035, -RZ - 0.01, 0, P2[1] + 0.035, RZ + 0.01, 0.034);
  if (DET > 0 && r < 0.02) {
    const b = Math.abs(((z + 1) / 0.11) % 1 - 0.5) * 0.11;
    r += 0.005 * (1 - smoothstep(0.0, 0.008, b));
  }
  U(r, RIDGE);
  // The batten along the roof's knee, where the steep slope meets the
  // shallow one: a line that marks the barn's broken roof at play size.
  const kx = ax - P1[0] - 0.012, ky = y - P1[1] - ROOF_T - 0.006;
  U(Math.max(len2(kx, ky) - 0.02, az - RZ - 0.005), RIDGE);
  if (az > RZ - 0.05) {
    const edge = Math.max(Math.abs(pr.d + 0.012) - 0.02, Math.abs(az - RZ + 0.018) - 0.018);
    U(Math.max(edge, ax - P0[0] - 0.005), FRAME);
  }
}

// The great doors: two leaves of boards, each with a cream cross brace and
// two iron straps, and the gold star lock where they meet.
function doors(x, y, z) {
  const dz = z - WZ;
  if (dz < -0.05 || dz > 0.08 || Math.abs(x) > 0.22 || y > 0.47) return;
  const ax = Math.abs(x);
  // Each leaf, a little open on the right so the gap reads dark.
  const lx = ax - 0.093, ly = y - 0.26, lz = dz + 0.012;
  let leaf = roundBox(lx, ly, lz, 0.088, 0.172, 0.012, 0.004);
  if (DET > 0 && leaf < 0.01) {
    const f = (lx + 1) / 0.044;
    leaf += 0.003 * smoothstep(0.4, 0.5, Math.abs(f - Math.floor(f) - 0.5));
  }
  U(leaf, DOOR);
  // The cross brace and its frame of boards on each leaf.
  const bz = lz - 0.016;
  const rim = Math.max(roundBox(lx, ly, bz, 0.088, 0.172, 0.007, 0.003), -roundBox(lx, ly, bz, 0.072, 0.156, 0.05, 0.002));
  const diag = (s) => {
    const ex = 0.144, ey = 0.31 * s;
    const t = clamp(((lx + 0.072) * ex + (ly + 0.155 * s) * ey) / (ex * ex + ey * ey), 0, 1);
    return len2(lx + 0.072 - ex * t, ly + 0.155 * s - ey * t);
  };
  let cross = Math.min(diag(1), diag(-1)) - 0.013;
  cross = Math.max(Math.max(cross, Math.abs(bz) - 0.007), Math.max(Math.abs(lx) - 0.088, Math.abs(ly) - 0.172));
  U(Math.min(rim, cross), BRACE);
  // The iron straps, from the hinge side, with round nail heads.
  for (const sy of [-0.11, 0.11]) {
    U(roundBox(lx - 0.03, ly - sy, bz - 0.006, 0.058, 0.011, 0.004, 0.003), IRON);
  }
  // The star lock, a gold star on a round iron boss.
  U(Math.max(len2(x, y - 0.3) - 0.056, Math.abs(dz - 0.016) - 0.008), IRON);
  const st = star5(x, y - 0.3, 0.066, 0.45);
  U(Math.max(st, Math.abs(dz - 0.026) - 0.01) * 0.9, GOLD);
}

// The hay loft: hay spilling out of the opening, a hoist beam over it with a
// pulley, its rope down to a sack.
function loft(x, y, z) {
  const dz = z - WZ;
  if (dz < -0.08 || dz > 0.25 || Math.abs(x) > 0.15 || y < 0.48) return;
  // The dark loft inside.
  U(roundBox(x, y - 0.705, dz + 0.05, 0.075, 0.075, 0.02, 0.004), DARK);
  // The hay: a heap on the loft's floor, tufts hanging over the sill.
  let h = ellipsoid(x, y - 0.648, dz + 0.0, 0.074, 0.042, 0.05);
  h = Math.min(h, ellipsoid(x + 0.03, y - 0.668, dz - 0.006, 0.04, 0.045, 0.034));
  if (DET > 0 && h < 0.015) h += 0.007 * Math.abs(noise3(x * 140, y * 60, z * 140)) - 0.002;
  U(h * 0.85, HAY);
  // The hoist beam, out from under the ridge, with its pulley and rope.
  U(roundBox(x, y - 0.855, dz - 0.07, 0.022, 0.022, 0.1, 0.006), FRAME);
  U(Math.max(len2(y - 0.825, dz - 0.15) - 0.022, Math.abs(x) - 0.008), IRON);
  U(capsule(x, y, z, 0, 0.81, WZ + 0.172, 0, 0.71, WZ + 0.172, 0.0055), ROPE);
  // Its iron hook.
  U(Math.max(Math.abs(len2(x, y - 0.7) - 0.014) - 0.0045, Math.abs(dz - 0.172) - 0.0045), IRON);
}

// The crates and sacks by the doors: two crates and one on top at the
// right, two fat grain sacks and a small one at the left.
function yard(x, y, z) {
  if (z < WZ - 0.02 || y > 0.3) return;
  const crates = [[0.32, 0.065, 0.45, 0.065, 0.2], [0.465, 0.06, 0.44, 0.06, -0.15], [0.39, 0.185, 0.445, 0.06, 0.4]];
  for (const [cx, cy, cz, r, a] of crates) {
    const c = Math.cos(a), s = Math.sin(a);
    const qx = c * (x - cx) - s * (z - cz), qz = s * (x - cx) + c * (z - cz), qy = y - cy;
    if (Math.abs(qx) > r + 0.02 || Math.abs(qz) > r + 0.02 || Math.abs(qy) > r + 0.02) continue;
    let b = roundBox(qx, qy, qz, r, r, r, 0.006);
    if (DET > 0 && b < 0.01) {
      // Slats, and the edge boards a little proud.
      const m = Math.max(Math.abs(qx), Math.abs(qz), Math.abs(qy));
      const edge = Math.min(r - Math.abs(qx), r - Math.abs(qy), r - Math.abs(qz));
      const nearEdge = [r - Math.abs(qx), r - Math.abs(qy), r - Math.abs(qz)].sort((p, q) => p - q)[1];
      b -= 0.004 * (1 - smoothstep(0.012, 0.016, nearEdge));
      const f = (qy + 1) / (r * 0.66);
      b += 0.0025 * smoothstep(0.42, 0.5, Math.abs(f - Math.floor(f) - 0.5)) * smoothstep(0.012, 0.018, nearEdge);
      void m; void edge;
    }
    U(b, CRATE);
  }
  // Sacks.
  const sacks = [[-0.33, 0.44, 0.07, 0.3], [-0.45, 0.42, 0.062, -0.5], [-0.38, 0.52, 0.045, 1.0]];
  for (const [sx, sz, r, a] of sacks) {
    const qx = x - sx, qz = z - sz;
    if (Math.abs(qx) > r + 0.03 || Math.abs(qz) > r + 0.03 || y > r * 2.4) continue;
    const c = Math.cos(a), s = Math.sin(a);
    const ux = c * qx - s * qz, uz = s * qx + c * qz;
    const t = clamp(y / (r * 2.1), 0, 1);
    let d = ellipsoid(ux, y - r * 0.82, uz, r * (1.0 - 0.15 * t), r * 0.9, r * 0.85);
    d = Math.min(d, ellipsoid(ux, y - r * 1.75, uz, r * 0.32, r * 0.3, r * 0.3));
    if (DET > 0 && d < 0.01) d += 0.002 * noise3(x * 80, y * 80, z * 80);
    U(d, SACK);
    U(Math.max(Math.abs(len2(ux, uz) - r * 0.36) - 0.006, Math.abs(y - r * 1.55) - 0.008), ROPE);
  }
}

// The plinth: big dressed stones under the walls, and the pad of flagstones
// all round, a little above the grass, as the slice's other buildings.
function base(x, y, z) {
  let p = roundBox(x, y - 0.045, z, WX + 0.04, 0.045, WZ + 0.04, 0.012);
  if (DET > 0 && p < 0.02) {
    const side = Math.abs(x) - WX > Math.abs(z) - WZ;
    const b = blocks(side ? z + 2 : x, y, 0.13, 0.09, side ? 3 : 2);
    p += 0.005 * (1 - smoothstep(0.0, 0.008, b.e)) - (b.id - 0.5) * 0.004;
  }
  U(p, PLINTH);
  let d = roundBox(x, y, z, PADX, 0.03, PADZ, 0.02);
  if (DET > 0 && d < 0.02 && y > 0) {
    const a = 0.13;
    const v = Math.abs(noise3((x / a + 11.3) * 0.9, 0, (z / a + 4.7) * 0.9)) * a;
    d += 0.004 * (1 - smoothstep(0.0, 0.01, v));
  }
  U(d, PAD);
}

function field(x, y, z) {
  acc.reset();
  if (y < 0.12) base(x, y, z);
  const w = body0(x, y, z);
  U(w, PLANK);
  if (w < 0.12) frame(x, y, z);
  roof(x, y, z);
  doors(x, y, z);
  loft(x, y, z);
  yard(x, y, z);
  return acc.done();
}

// The model's field, in model units.
export function body(x, y, z) {
  const d = field(x / K, y / K, z / K) * K;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: body, min: [-1.12, -0.06, -1.12], max: [1.12, 1.86, 1.12] },
};

export function occluder(part, x, y, z) {
  return body(x, y, z);
}

// ---------------------------------------------------------------- the paint

// Heart's palette, as the kit's first-look storehouse wears it: the planks
// toward heart's wall, the shingles toward heart's roof, the braces as trim,
// through the mask; the frame, the stone, the gold, the hay and the goods
// keep their own colours.
const PAL = {
  [PAD]: [hex('#EADBC0'), hex('#BCA88C'), hex('#6A5654')],
  [PLINTH]: [hex('#B4A0AE'), hex('#806A84'), hex('#3E3050')],
  [PLANK]: [hex('#F6CC94'), hex('#DCA066'), hex('#7A4A30')],
  [FRAME]: [hex('#7E4C2C'), hex('#52301C'), hex('#24120C')],
  [SHINGLE]: [hex('#E47CA8'), hex('#B04E82'), hex('#4E1840')],
  [RIDGE]: [hex('#C85E90'), hex('#8E3A6A'), hex('#3E1232')],
  [DOOR]: [hex('#D8805A'), hex('#A4523A'), hex('#4A1E1E')],
  [BRACE]: [hex('#FFEFD0'), hex('#E8CC9C'), hex('#8A6C4C')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [IRON]: [hex('#9E95C0'), hex('#5A5070'), hex('#2C2440')],
  [GLASS]: [hex('#FFF0B0'), hex('#FFC870'), hex('#E08A3A')],
  [DARK]: [hex('#3A2E4C'), hex('#2A2038'), hex('#140E1C')],
  [HAY]: [hex('#FFEC9E'), hex('#EBC45E'), hex('#8E6A28')],
  [CRATE]: [hex('#E2B074'), hex('#B07C46'), hex('#54321C')],
  [SACK]: [hex('#F6E8C4'), hex('#DCC498'), hex('#7E6A50')],
  [ROPE]: [hex('#E8D09A'), hex('#B89A62'), hex('#5E4A2E')],
};

export const EMIT = { [GLASS]: 0.7, [GOLD]: 0.45 };

function plankPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  const side = Math.abs(nx) > Math.abs(nz);
  const gable = !side && ky > W1 + 0.01;
  // Boards: each its own tone between the mid and the light, grain in
  // streaks, the groove between boards dark.
  const v = gable ? (ky - W1) / 0.06 : ((side ? kz : kx) + 1) / 0.075;
  const k = Math.floor(v), f = v - k;
  const id = hash2(k, gable ? 9 : 5);
  let c = lerp3(pal[1], pal[0], 0.15 + id * 0.55);
  const grain = noise3((gable ? kx : ky) * 14 + id * 13, v * 6, 1.7);
  c = lerp3(c, mul3(pal[1], 0.85), clamp(grain, 0, 1) * 0.3);
  c = lerp3(c, mul3(pal[2], 0.8), (1 - smoothstep(0.0, 0.1, Math.min(f, 1 - f))) * 0.85);
  // Weathered darker toward the foot, a little moss at the very bottom.
  const foot = 1 - smoothstep(W0, W0 + 0.1, ky + 0.03 * fbm3(x * 8, 0, z * 8, 2));
  c = lerp3(c, lerp3(pal[2], hex('#6E8A44'), 0.35), foot * 0.35);
  // Under the eaves, in their shadow.
  c = lerp3(c, pal[2], smoothstep(W1 - 0.05, W1, ky) * (gable ? 0 : 0.2));
  return c;
}

function framePaint(m, x, y, z, nx, ny, nz, pal) {
  const ky = y / K;
  const along = Math.abs(ny) > 0.6 ? x + z : Math.abs(nx) > 0.5 ? (Math.abs(ky - W0) < 0.05 || Math.abs(ky - W1) < 0.05 ? z : y) : (Math.abs(ky - W0) < 0.05 || Math.abs(ky - W1) < 0.05 ? x : y);
  return planks(along, (x + z) * 0.3 + 2, 0.03, pal, x, y, z);
}

function shinglePaint(m, x, y, z, nx, ny, nz, pal) {
  const pr = profile(Math.abs(x / K), y / K);
  const row = 0.066;
  const k = Math.floor(pr.s / row), fr = pr.s / row - k;
  const tz = (z / K + 1) / 0.09 + (k % 2) * 0.5;
  const id = hash2(Math.floor(tz), k);
  // Each tile its own tone, lighter at its foot, dark in the lap under the
  // row above; alternate rows a shade apart, as the kit's.
  let c = lerp3(pal[1], id > 0.5 ? pal[0] : mul3(pal[1], 0.86), Math.abs(id - 0.5) * 0.55);
  if (k % 2) c = mul3(c, 0.95);
  c = lerp3(c, pal[0], smoothstep(0.55, 0.95, fr) * 0.35);
  c = lerp3(c, pal[2], (1 - smoothstep(0.0, 0.25, fr)) * 0.5);
  const j = Math.abs(tz - Math.floor(tz) - 0.5);
  c = lerp3(c, pal[2], smoothstep(0.42, 0.5, j) * 0.55);
  // A little moss on the lower, steep slope.
  const moss = smoothstep(0.25, 0.6, fbm3(x * 4, y * 4, z * 4, 2)) * (pr.lower ? 0.35 : 0.15);
  return lerp3(c, hex('#7C9A4A'), moss);
}

function ridgePaint(m, x, y, z, nx, ny, nz, pal) {
  const b = Math.abs(((z / K + 1) / 0.11) % 1 - 0.5) * 0.11;
  const c = lerp3(pal[1], pal[0], smoothstep(0.3, 0.9, ny) * 0.4);
  return lerp3(c, mul3(pal[2], 1.1), (1 - smoothstep(0.0, 0.01, b)) * 0.7);
}

function doorPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K;
  const c = planks(y, kx + 1, 0.044, pal, x, y, z);
  return lerp3(c, pal[2], (1 - smoothstep(0.0, 0.012, Math.abs(kx))) * 0.6);
}

function bracePaint(m, x, y, z, nx, ny, nz, pal) {
  const n = noise3(x * 30, y * 90, z * 30);
  return lerp3(pal[1], n > 0 ? pal[0] : pal[2], Math.abs(n) * 0.35);
}

function plinthPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  if (ny > 0.7) return lerp3(pal[1], pal[0], 0.5);
  const side = Math.abs(nx) > Math.abs(nz);
  return stoneFrom(pal, blocks(side ? kz + 2 : kx, ky, 0.13, 0.09, side ? 3 : 2), 0.006);
}

function hayPaint(m, x, y, z, nx, ny, nz, pal) {
  const s = noise3(x * 260, y * 50, z * 260);
  return lerp3(pal[1], s > 0 ? pal[0] : pal[2], Math.abs(s) * 0.7);
}

function cratePaint(m, x, y, z, nx, ny, nz, pal) {
  return planks(Math.abs(ny) > 0.6 ? x : x + z, y + (Math.abs(ny) > 0.6 ? z : 0), 0.026, pal, x, y, z);
}

function sackPaint(m, x, y, z, nx, ny, nz, pal) {
  let c = lerp3(pal[1], pal[0], clamp(Math.sin(x * 700) * Math.sin(y * 700), 0, 1) * 0.3);
  // A stamped star on the fat sacks.
  const kx = x / K, ky = y / K, kz = z / K;
  for (const [sx, sz, r] of [[-0.33, 0.44, 0.07], [-0.45, 0.42, 0.062]]) {
    if (kz > sz + r * 0.5 && star5(kx - sx, ky - r * 0.85, r * 0.42, 0.45) < 0) c = lerp3(c, hex('#B05A3A'), 0.8);
  }
  return c;
}

function padStone(m, x, y, z, nx, ny, nz, pal) {
  return flagstones(x / K, z / K, pal, 0.13, 0.52, 0.78);
}

const paintTable = painter({
  [PAD]: { pal: PAL[PAD], kind: SOFT, pattern: padStone },
  [PLINTH]: { pal: PAL[PLINTH], kind: FORM, pattern: plinthPaint },
  [PLANK]: { pal: PAL[PLANK], kind: FORM, mask: WALL, pattern: plankPaint },
  [FRAME]: { pal: PAL[FRAME], kind: SOFT, pattern: framePaint },
  [SHINGLE]: { pal: PAL[SHINGLE], kind: FORM, mask: ROOF, pattern: shinglePaint },
  [RIDGE]: { pal: PAL[RIDGE], kind: FORM, mask: ROOF, pattern: ridgePaint },
  [DOOR]: { pal: PAL[DOOR], kind: FORM, pattern: doorPaint },
  [BRACE]: { pal: PAL[BRACE], kind: SOFT, mask: TRIM, pattern: bracePaint },
  [GOLD]: { pal: PAL[GOLD], kind: METAL, emit: EMIT[GOLD] },
  [IRON]: { pal: PAL[IRON], kind: METAL },
  [GLASS]: { pal: PAL[GLASS], kind: GLOW, emit: EMIT[GLASS], pattern: (m, x, y, z, nx, ny, nz, pal) => lerp3(pal[0], pal[1], smoothstep(0.3, 0.38, y / K)) },
  [DARK]: { pal: PAL[DARK], kind: MATTE },
  [HAY]: { pal: PAL[HAY], kind: SOFT, pattern: hayPaint },
  [CRATE]: { pal: PAL[CRATE], kind: SOFT, pattern: cratePaint },
  [SACK]: { pal: PAL[SACK], kind: SOFT, pattern: sackPaint },
  [ROPE]: { pal: PAL[ROPE], kind: SOFT },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

void GLOW;
