// The guardian post, sculpted (3D quality plan, task 5): the realm's watch
// platform. A tapered octagonal tower of upright planks between dark corner
// logs, on a battered stone footing, with an arched door, a banner and a
// round shield on its faces; braced out at the top into a railed deck behind
// a pointed palisade; four posts holding a flared octagonal roof of shingles,
// a gold finial and a pennant; a lantern hung out over the front corner, and
// a barrel and a crate on the flagstones. Shapes in signed distance fields,
// paint through paint.mjs; exported by export_world.mjs (buildings.mjs).
//
// Built in the building kit's units (client/world/building_kit.gd,
// _guard_platform, first look), so it stands where the kit's post stood: the
// door on +z. The model's units are the kit's times K; the game scales it by
// side / 2.
//
// What reads at the play camera comes first: the tall pointed roof and its
// pennant, the dark open lookout under it, the palisade's teeth, the braces
// under the deck, the dark corner logs against the light planks, the banner
// and the lantern. The shingles, the board joints and the stone courses come
// after.

import { clamp, smoothstep, len2, roundBox, capsule, ellipsoid, star5, noise3, fbm3, hash2, smax } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, flagstones, planks, blocks, stoneFrom,
  FORM, SOFT, METAL, GLOW, MATTE, WALL, ROOF, TRIM,
} from './paint.mjs';

export const K = 1.84;

export const PAD = 0, FOOT = 1, PLANK = 2, LOG = 3, DECK = 4, SHINGLE = 5, RIDGE = 6, DOOR = 7, BANNER = 8,
  GOLD = 9, IRON = 10, GLASS = 11, DARK = 12, BARREL = 13, CRATE = 14;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The kit's measures (kit units).
const F0 = 0.03, F1 = 0.17; // the footing's foot and top
const T1 = 1.04; // the tower's top, under the deck
const A0 = 0.275, A1 = 0.215; // the tower's apothem at its foot and its top
const D0 = T1, D1 = 1.12; // the deck's underside and top
const PR = 0.36; // the palisade's apothem
const P1 = 1.235; // the palisade's top, below its teeth
// The roof's profile in (octagonal radius, height), eave to apex: flared low,
// steep above.
const R0 = [0.5, 1.53], R1 = [0.3, 1.675], R2 = [0, 2.03];
const ROOF_T = 0.045;
const PADA = 0.58;
const C8 = Math.cos(Math.PI / 8);

// The octagonal radius: the largest distance along the eight face normals
// (the faces toward the axes and the diagonals).
const ON = (x, z) => {
  const ax = Math.abs(x), az = Math.abs(z);
  return Math.max(ax, az, (ax + az) * Math.SQRT1_2);
};

// A rounded octagonal slab of apothem `a` from y0 to y1, its edges rounded by e.
function octSlab(x, y, z, a, y0, y1, e) {
  const dx = ON(x, z) - a + e;
  const dy = Math.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + e;
  return Math.min(Math.max(dx, dy), 0) + len2(Math.max(dx, 0), Math.max(dy, 0)) - e;
}

const aT = (y) => A0 + (A1 - A0) * clamp((y - F1) / (T1 - F1), 0, 1);

// The nearest corner (vertex) direction of the octagon, from the +x axis.
function corner(x, z) {
  const t = Math.atan2(z, x);
  const k = Math.round((t - Math.PI / 8) / (Math.PI / 4));
  return Math.PI / 8 + k * Math.PI / 4;
}

// ------------------------------------------------------------- the profile

function profile(r, y) {
  const seg = (a, b) => {
    const ex = b[0] - a[0], ey = b[1] - a[1];
    const t = clamp(((r - a[0]) * ex + (y - a[1]) * ey) / (ex * ex + ey * ey), 0, 1);
    return { d: len2(r - a[0] - ex * t, y - a[1] - ey * t), t, l: len2(ex, ey) };
  };
  const lo = seg(R0, R1), hi = seg(R1, R2);
  const h = r > R1[0] ? R1[1] + (r - R1[0]) * (R0[1] - R1[1]) / (R0[0] - R1[0]) : R2[1] + r * (R1[1] - R2[1]) / R1[0];
  const below = y < h;
  if (lo.d < hi.d) return { d: below ? -lo.d : lo.d, s: hi.l + (1 - lo.t) * lo.l, lower: true };
  return { d: below ? -hi.d : hi.d, s: (1 - hi.t) * hi.l, lower: false };
}

// ------------------------------------------------------------------ pieces

// The footing: a battered octagon of big stones, and the door's step.
function footing(x, y, z) {
  const a = 0.385 - 0.05 * clamp((y - F0) / (F1 - F0), 0, 1);
  let f = octSlab(x, y, z, a, F0 - 0.02, F1, 0.014);
  if (DET > 0 && f < 0.02) {
    const t = Math.atan2(z, x);
    const b = blocks(t * 0.36 + 4, y - F0, 0.12, 0.07, 4);
    f += 0.005 * (1 - smoothstep(0.0, 0.008, b.e)) - (b.id - 0.5) * 0.005;
  }
  U(f, FOOT);
  U(roundBox(x, y - 0.06, z - 0.39, 0.105, 0.035, 0.055, 0.01), FOOT);
}

// The tower: upright planks on a tapered octagon, a dark log at each corner,
// two ring beams, the door, the lit slits, the banner and the shield.
function tower(x, y, z) {
  if (y < F1 - 0.05 || y > T1 + 0.05) return;
  const a = aT(y);
  const r = ON(x, z);
  if (r > a + 0.12) return;
  let w = Math.max(r - a, Math.abs(y - (F1 + T1) / 2 + 0.01) - (T1 - F1) / 2 - 0.01);
  if (DET > 0 && w < 0.02) {
    // Boards upright, round the faces.
    const t = Math.atan2(z, x);
    const f = (t * a) / 0.064;
    const g = Math.abs(f - Math.floor(f) - 0.5);
    w += 0.004 * smoothstep(0.42, 0.5, g) + 0.0015 * (hash2(Math.floor(f), 2) - 0.5);
    w += 0.001 * noise3(x * 60, y * 14, z * 60);
  }
  // The door's arch, on +z.
  const n = z - a;
  if (n > -0.07 && Math.abs(x) < 0.12 && y < 0.44) {
    const hole = Math.min(roundBox(x, y - 0.255, 0, 0.072, 0.085, 1, 0.004), len2(x, y - 0.34) - 0.072);
    w = Math.max(w, -Math.max(hole, -n - 0.035));
  }
  // The slits, at the back and on -x: narrow and lit.
  for (const [u, nn] of [[x, -z - a], [z, -x - a]]) {
    if (Math.abs(u) < 0.05 && Math.abs(y - 0.7) < 0.09 && nn > -0.07) {
      w = Math.max(w, -Math.max(roundBox(u, y - 0.7, 0, 0.016, 0.065, 1, 0.006), -nn - 0.03));
      U(Math.max(roundBox(u, y - 0.7, 0, 0.02, 0.07, 1, 0.004), Math.abs(nn + 0.026) - 0.006), GLASS);
    }
  }
  U(w, PLANK);
  // The corner logs, a little proud of the boards.
  const cv = corner(x, z);
  const vr = a / C8 - 0.012;
  let lg = len2(x - Math.cos(cv) * vr, z - Math.sin(cv) * vr) - 0.03;
  lg = Math.max(lg, Math.abs(y - (F1 + T1) / 2) - (T1 - F1) / 2);
  if (DET > 0 && lg < 0.012) lg += 0.0025 * noise3(x * 50, y * 9, z * 50);
  U(lg, LOG);
  // The ring beams.
  for (const yb of [0.445, 0.95]) {
    if (Math.abs(y - yb) < 0.06) U(octSlab(x, y, z, aT(yb) + 0.024, yb - 0.026, yb + 0.026, 0.008), LOG);
  }
  // The door: the arched frame, and the planked leaf with its straps.
  if (n > -0.06 && Math.abs(x) < 0.12 && y < 0.45) {
    const outer = Math.min(roundBox(x, y - 0.255, 0, 0.094, 0.085, 1, 0.004), len2(x, y - 0.34) - 0.094);
    const inner = Math.min(roundBox(x, y - 0.255, 0, 0.072, 0.09, 1, 0.004), len2(x, y - 0.34) - 0.072);
    U(Math.max(Math.max(outer, -inner), Math.abs(n - 0.008) - 0.016), LOG);
    let leaf = Math.max(inner + 0.002, Math.abs(n + 0.028) - 0.008);
    if (DET > 0 && leaf < 0.01) {
      const f = (x + 1) / 0.036;
      leaf += 0.0025 * smoothstep(0.4, 0.5, Math.abs(f - Math.floor(f) - 0.5));
    }
    U(leaf, DOOR);
    for (const sy of [0.22, 0.33]) {
      U(Math.max(roundBox(x, y - sy, n + 0.018, 0.075, 0.01, 0.004, 0.003), inner), IRON);
    }
    U(len2(x - 0.04, y - 0.26, ) + Math.max(Math.abs(n + 0.012) - 0.006, 0) - 0.012, GOLD);
  }
  // The banner, hung from a gold rod on the front face, a swallowtail below.
  if (n > -0.02 && n < 0.05 && Math.abs(x) < 0.12 && y > 0.48 && y < 0.92) {
    const bot = 0.53 + 0.055 * (1 - Math.abs(x) / 0.075);
    let b = Math.max(Math.abs(x) - 0.075, Math.max(bot - y, y - 0.875));
    b = Math.max(b, Math.abs(n - 0.012) - 0.006);
    if (DET > 0 && b < 0.01) b += 0.002 * Math.sin(x * 90);
    U(b, BANNER);
    U(capsule(x, y, z, -0.095, 0.885, a + 0.016, 0.095, 0.885, a + 0.016, 0.011), GOLD);
    U(len2(Math.abs(x) - 0.1, y - 0.885, n - 0.016) - 0.018, GOLD);
  }
  // The round shield on +x, its gold boss.
  const sn = x - a;
  if (sn > -0.02 && sn < 0.06 && Math.abs(z) < 0.1 && Math.abs(y - 0.69) < 0.1) {
    const rr = len2(z, y - 0.69);
    U(Math.max(rr - 0.078, Math.abs(sn - 0.014 + 0.004 * (rr / 0.078) ** 2) - 0.008), BANNER);
    U(Math.max(Math.abs(rr - 0.074) - 0.008, Math.abs(sn - 0.016) - 0.01), IRON);
    U(ellipsoid(sn - 0.022, y - 0.69, z, 0.018, 0.022, 0.022), GOLD);
  }
}

// The top: the braces out under the deck, the joists' ends, the deck, the
// palisade with its rail, the four posts, the roof, the finial and pennant,
// and the lantern.
function top(x, y, z) {
  if (y < 0.85) return;
  const r = ON(x, z);
  if (r > 0.62) return;
  // Four braces on the diagonals, tower to the deck's rim.
  if (y < D1 && r > 0.15) {
    for (const [sx, sz] of [[1, 1], [-1, 1], [1, -1], [-1, -1]]) {
      const ux = sx * Math.SQRT1_2, uz = sz * Math.SQRT1_2;
      const a0 = aT(0.9) - 0.01, a1 = 0.34;
      U(capsule(x, y, z, ux * a0, 0.9, uz * a0, ux * a1, D0 - 0.01, uz * a1, 0.022), LOG);
    }
    // The joists' ends, out past the deck at each face.
    const cv = corner(x, z) - Math.PI / 8;
    const c = Math.cos(cv), s = Math.sin(cv);
    const along = c * x + s * z, across = -s * x + c * z;
    U(roundBox(along - 0.35, y - (D0 - 0.014), across, 0.05, 0.026, 0.026, 0.012), LOG);
  }
  // The deck: an octagon of boards, a little wider at its top.
  if (y < D1 + 0.04) {
    let d = octSlab(x, y, z, 0.355 + 0.035 * clamp((y - D0) / (D1 - D0), 0, 1), D0, D1, 0.01);
    if (DET > 0 && d < 0.012) {
      const f = (x + 1) / 0.05;
      d += 0.003 * smoothstep(0.42, 0.5, Math.abs(f - Math.floor(f) - 0.5)) * smoothstep(D1 - 0.02, D1, y);
    }
    U(d, DECK);
  }
  // The palisade: pointed boards round the deck, a rail beam outside.
  if (y > D1 - 0.02 && y < P1 + 0.06 && Math.abs(r - PR) < 0.06) {
    const t = Math.atan2(z, x);
    const f = (t * PR) / 0.046;
    const k = Math.floor(f), fr = f - k;
    const tip = P1 + 0.032 * (1 - Math.abs(2 * fr - 1)) + 0.01 * (hash2(k, 7) - 0.5);
    let p = Math.max(Math.abs(r - PR) - 0.014, Math.max((y - tip) * 0.6, D1 - 0.01 - y));
    p += 0.003 * smoothstep(0.4, 0.5, Math.abs(fr - 0.5));
    U(p, PLANK);
    U(octSlab(x, y, z, PR + 0.028, 1.16, 1.2, 0.008), LOG);
  }
  // The posts on the diagonals, deck to eaves, and a beam ring under the roof.
  {
    const ax = Math.abs(x), az = Math.abs(z);
    const pp = 0.31 * Math.SQRT1_2;
    let p = Math.max(len2(ax - pp, az - pp) - 0.026, Math.max(D1 - y, y - 1.56));
    if (DET > 0 && p < 0.01) p += 0.002 * noise3(x * 50, y * 9, z * 50);
    U(p, LOG);
    if (y > 1.45 && y < 1.59) U(Math.max(octSlab(x, y, z, 0.34, 1.48, 1.535, 0.008), -(ON(x, z) - 0.29)), LOG);
  }
  roof(x, y, z, r);
  lantern(x, y, z);
}

function roof(x, y, z, r) {
  if (y < 1.45) return;
  // The finial: a gold ball and the pennant on its staff.
  if (r < 0.25 && y > 1.93) {
    U(len2(x, y - 2.045, z) - 0.034, GOLD);
    U(Math.max(len2(x, z) - 0.009, Math.max(2.01 - y, y - 2.31)), IRON);
    U(len2(x, y - 2.315, z) - 0.016, GOLD);
    if (x > -0.01 && y > 2.08) {
      const u = clamp(x / 0.2, 0, 1);
      const yc = 2.24 - 0.01 * u + 0.012 * Math.sin(u * 6);
      const hh = 0.055 * (1 - u);
      let pn = Math.max(Math.abs(y - yc) - hh, Math.max(-x, x - 0.2));
      pn = Math.max(pn, Math.abs(z - 0.012 * Math.sin(u * 5 + 0.8)) - 0.006);
      U(pn * 0.8, BANNER);
    }
  }
  if (r > R0[0] + 0.06) return;
  const pr = profile(r, y);
  if (pr.d > 0.12 || pr.d < -0.08) return;
  let T = ROOF_T;
  if (DET > 0) {
    const row = 0.062;
    const fr = pr.s / row - Math.floor(pr.s / row);
    T += 0.009 * smoothstep(0.1, 0.95, fr) - 0.007 * smoothstep(0.95, 1.0, fr);
    const k = Math.floor(pr.s / row);
    const t = Math.atan2(z, x);
    const tz = (t * Math.max(r, 0.05)) / 0.075 + (k % 2) * 0.5;
    const j = Math.abs(tz - Math.floor(tz) - 0.5);
    T -= 0.004 * smoothstep(0.43, 0.5, j);
    T += 0.0025 * (hash2(Math.floor(tz), k) - 0.5) + 0.0015 * noise3(x * 40, y * 40, z * 40);
  }
  let d = Math.max(pr.d - T, -pr.d) * 0.85;
  d = smax(d, r - R0[0] - 0.005, 0.015);
  U(d, SHINGLE);
  // A dark fascia board round the eave, so the roof's edge reads.
  if (y < R0[1] + 0.04 && r > R0[0] - 0.06) U(Math.max(octSlab(x, y, z, R0[0] + 0.006, R0[1] - 0.05, R0[1] - 0.005, 0.008), -(r - R0[0] + 0.035)), LOG);
  // A hip cap down each of the eight corners.
  const cv = corner(x, z);
  const rxz = len2(x, z);
  const perp = Math.abs(Math.sin(Math.atan2(z, x) - cv)) * rxz;
  const hip = Math.max(len2(perp, Math.max(pr.d - T - 0.004, 0)) - 0.02, r - R0[0] + 0.005);
  U(Math.max(hip, -pr.d), RIDGE);
}

// The lantern, hung out over the front right corner on an iron arm.
function lantern(x, y, z) {
  const ux = Math.SQRT1_2, uz = Math.SQRT1_2;
  const along = ux * x + uz * z, across = -uz * x + ux * z;
  if (along < 0.2 || along > 0.56 || Math.abs(across) > 0.08 || y < 1.2 || y > 1.5) return;
  const L = 0.47;
  U(capsule(along, y, across, 0.22, 1.45, 0, L, 1.45, 0, 0.009), IRON);
  U(capsule(along, y, across, 0.3, 1.45, 0, 0.23, 1.39, 0, 0.007), IRON);
  U(capsule(along, y, across, L, 1.45, 0, L, 1.39, 0, 0.005), IRON);
  const ly = 1.325;
  U(roundBox(along - L, y - ly, across, 0.032, 0.042, 0.032, 0.006), GLASS);
  const cage = Math.max(roundBox(along - L, y - ly, across, 0.037, 0.046, 0.037, 0.004),
    -Math.min(roundBox(along - L, y - ly, across, 0.026, 0.05, 0.026, 0), roundBox(along - L, y - ly, across, 0.05, 0.034, 0.026, 0), roundBox(along - L, y - ly, across, 0.026, 0.034, 0.05, 0)));
  U(cage, IRON);
  const cap = Math.max(roundBox(along - L, y - ly - 0.058, across, 0.044, 0.014, 0.044, 0.005), -(y - ly - 0.044));
  U(Math.min(cap, len2(along - L, y - ly - 0.08, across) - 0.012), IRON);
}

// The barrel and the crate on the flagstones.
function yard(x, y, z) {
  if (y > 0.3) return;
  {
    const bx = x + 0.44, bz = z - 0.2;
    if (Math.abs(bx) < 0.12 && Math.abs(bz) < 0.12) {
      const t = clamp((y - 0.03) / 0.2, 0, 1);
      const rr = 0.08 + 0.014 * Math.sin(t * Math.PI);
      let b = Math.max(len2(bx, bz) - rr, Math.abs(y - 0.13) - 0.1);
      if (DET > 0 && b < 0.01) {
        const f = (Math.atan2(bz, bx) * 0.07) / 0.022;
        b += 0.002 * smoothstep(0.4, 0.5, Math.abs(f - Math.floor(f) - 0.5));
      }
      U(b, BARREL);
      for (const hy of [0.07, 0.19]) U(Math.max(len2(bx, bz) - rr - 0.004, Math.abs(y - hy) - 0.01), IRON);
    }
  }
  {
    const a = 0.35, c = Math.cos(a), s = Math.sin(a);
    const qx = c * (x - 0.43) - s * (z + 0.22), qz = s * (x - 0.43) + c * (z + 0.22);
    if (Math.abs(qx) < 0.1 && Math.abs(qz) < 0.1) {
      let b = roundBox(qx, y - 0.095, qz, 0.066, 0.066, 0.066, 0.008);
      if (DET > 0 && b < 0.01) {
        const nearEdge = [0.066 - Math.abs(qx), 0.066 - Math.abs(y - 0.095), 0.066 - Math.abs(qz)].sort((p, q) => p - q)[1];
        b -= 0.004 * (1 - smoothstep(0.011, 0.015, nearEdge));
      }
      U(b, CRATE);
    }
  }
}

// The pad of flagstones, a little above the grass.
function base(x, y, z) {
  let d = octSlab(x, y, z, PADA, -0.03, 0.03, 0.02);
  if (DET > 0 && d < 0.02 && y > 0) {
    const a = 0.13;
    const v = Math.abs(noise3((x / a + 11.3) * 0.9, 0, (z / a + 4.7) * 0.9)) * a;
    d += 0.004 * (1 - smoothstep(0.0, 0.01, v));
  }
  U(d, PAD);
}

function field(x, y, z) {
  acc.reset();
  if (y < 0.06) base(x, y, z);
  if (y < F1 + 0.05) footing(x, y, z);
  tower(x, y, z);
  top(x, y, z);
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
  Body: { sdf: body, min: [-1.12, -0.06, -1.12], max: [1.12, 4.3, 1.12] },
};

export function occluder(part, x, y, z) {
  return body(x, y, z);
}

// ---------------------------------------------------------------- the paint

// Heart's palette, as the kit's first-look post wears it: the planks toward
// heart's wall, the shingles toward heart's roof, the banner, the shield and
// the pennant as trim, through the mask; the logs, the stone, the gold and
// the goods keep their own colours.
const PAL = {
  [PAD]: [hex('#EADBC0'), hex('#BCA88C'), hex('#6A5654')],
  [FOOT]: [hex('#B4A0AE'), hex('#806A84'), hex('#3E3050')],
  [PLANK]: [hex('#F6CC94'), hex('#DCA066'), hex('#7A4A30')],
  [LOG]: [hex('#7E4C2C'), hex('#52301C'), hex('#24120C')],
  [DECK]: [hex('#C88A58'), hex('#9A6038'), hex('#4A2A18')],
  [SHINGLE]: [hex('#E47CA8'), hex('#B04E82'), hex('#4E1840')],
  [RIDGE]: [hex('#C85E90'), hex('#8E3A6A'), hex('#3E1232')],
  [DOOR]: [hex('#D8805A'), hex('#A4523A'), hex('#4A1E1E')],
  [BANNER]: [hex('#F070C8'), hex('#C83C9C'), hex('#5C1450')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [IRON]: [hex('#9E95C0'), hex('#5A5070'), hex('#2C2440')],
  [GLASS]: [hex('#FFF0B0'), hex('#FFC870'), hex('#E08A3A')],
  [DARK]: [hex('#3A2E4C'), hex('#2A2038'), hex('#140E1C')],
  [BARREL]: [hex('#D8A06A'), hex('#A87040'), hex('#54301A')],
  [CRATE]: [hex('#E2B074'), hex('#B07C46'), hex('#54321C')],
};

export const EMIT = { [GLASS]: 0.75, [GOLD]: 0.45 };

function plankPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  const palis = ky > D1 - 0.02;
  const a = palis ? PR : aT(ky);
  const v = (Math.atan2(kz, kx) * a + 4) / (palis ? 0.046 : 0.064);
  const k = Math.floor(v), f = v - k;
  const id = hash2(k, palis ? 9 : 5);
  let c = lerp3(pal[1], pal[0], 0.15 + id * 0.55);
  const grain = noise3(ky * 2.5 + id * 13, v * 9, 1.7);
  c = lerp3(c, mul3(pal[1], 0.85), clamp(grain, 0, 1) * 0.3);
  c = lerp3(c, mul3(pal[2], 0.8), (1 - smoothstep(0.0, 0.1, Math.min(f, 1 - f))) * 0.85);
  if (!palis) {
    // Weathered toward the foot, and in the deck's shadow at the top.
    const foot = 1 - smoothstep(F1, F1 + 0.12, ky + 0.03 * fbm3(x * 8, 0, z * 8, 2));
    c = lerp3(c, lerp3(pal[2], hex('#6E8A44'), 0.35), foot * 0.35);
    c = lerp3(c, pal[2], smoothstep(T1 - 0.12, T1, ky) * 0.3);
  } else {
    // The tips sun-bleached; the inner faces in the lookout's shade.
    c = lerp3(c, pal[0], smoothstep(P1 - 0.02, P1 + 0.03, ky) * 0.4);
    const rad = (nx * kx + nz * kz) / Math.max(len2(kx, kz), 1e-4);
    c = lerp3(c, mul3(pal[2], 0.75), (1 - smoothstep(-0.4, 0.1, rad)) * 0.8);
  }
  return c;
}

function logPaint(m, x, y, z, nx, ny, nz, pal) {
  const along = Math.abs(ny) > 0.7 ? x + z : y;
  const c = planks(along, Math.atan2(z, x) * 0.3 + 2, 0.03, pal, x, y, z);
  // The posts' inner faces in the lookout's shade.
  const kx = x / K, ky = y / K, kz = z / K;
  if (ky < D1 || ky > R0[1]) return c;
  const rad = (nx * kx + nz * kz) / Math.max(len2(kx, kz), 1e-4);
  return lerp3(c, mul3(pal[2], 0.8), (1 - smoothstep(-0.4, 0.1, rad)) * 0.7);
}

function deckPaint(m, x, y, z, nx, ny, nz, pal) {
  const c = planks(z, x + 1, 0.05 * K, pal, x, y, z);
  // Inside the palisade, under the roof: the lookout's shade.
  const inner = ny > 0.5 ? 1 - smoothstep(PR - 0.03, PR - 0.005, ON(x / K, z / K)) : 0;
  return lerp3(c, mul3(pal[2], 0.7), inner * 0.75);
}

function shinglePaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  const r = ON(kx, kz);
  const pr = profile(r, ky);
  const row = 0.062;
  const k = Math.floor(pr.s / row), fr = pr.s / row - k;
  const tz = (Math.atan2(kz, kx) * Math.max(r, 0.05)) / 0.075 + (k % 2) * 0.5;
  const id = hash2(Math.floor(tz), k);
  let c = lerp3(pal[1], id > 0.5 ? pal[0] : mul3(pal[1], 0.86), Math.abs(id - 0.5) * 0.55);
  if (k % 2) c = mul3(c, 0.95);
  c = lerp3(c, pal[0], smoothstep(0.55, 0.95, fr) * 0.35);
  c = lerp3(c, pal[2], (1 - smoothstep(0.0, 0.25, fr)) * 0.5);
  const j = Math.abs(tz - Math.floor(tz) - 0.5);
  c = lerp3(c, pal[2], smoothstep(0.42, 0.5, j) * 0.55);
  // The underside, in the lookout's dark.
  if (ny < -0.2) c = lerp3(c, pal[2], 0.6);
  const moss = smoothstep(0.3, 0.65, fbm3(x * 4, y * 4, z * 4, 2)) * (pr.lower ? 0.3 : 0.1);
  return lerp3(c, hex('#7C9A4A'), moss);
}

function doorPaint(m, x, y, z, nx, ny, nz, pal) {
  return planks(y, x / K + 1, 0.036, pal, x, y, z);
}

function bannerPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  let c = lerp3(pal[1], pal[0], clamp(Math.sin(kx * 90) * 0.5 + 0.2, 0, 1) * 0.4);
  // The banner: a cream border and a gold star; the shield: a cream ring.
  if (kz > 0.18 && ky > 0.45 && ky < 0.9) {
    const bot = 0.53 + 0.055 * (1 - Math.abs(kx) / 0.075);
    const e = Math.min(0.075 - Math.abs(kx), 0.875 - ky, ky - bot);
    c = lerp3(c, hex('#FFE8C8'), 1 - smoothstep(0.008, 0.013, e));
    if (star5(kx, ky - 0.715, 0.045, 0.45) < 0) c = lerp3(c, hex('#FFD860'), 0.95);
  } else if (kx > 0.18 && ky < 0.9) {
    const rr = len2(kz, ky - 0.69);
    c = lerp3(c, hex('#FFE8C8'), smoothstep(0.03, 0.034, rr) * (1 - smoothstep(0.044, 0.048, rr)));
  }
  return c;
}

function footPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  if (ny > 0.7) return lerp3(pal[1], pal[0], 0.5);
  return stoneFrom(pal, blocks(Math.atan2(kz, kx) * 0.36 + 4, ky - F0, 0.12, 0.07, 4), 0.006);
}

function barrelPaint(m, x, y, z, nx, ny, nz, pal) {
  if (ny > 0.7) return planks(x, z, 0.022 * K, pal, x, y, z);
  return planks(y, Math.atan2(z / K - 0.2, x / K + 0.44) * 0.07 + 1, 0.022, pal, x, y, z);
}

function cratePaint(m, x, y, z, nx, ny, nz, pal) {
  return planks(Math.abs(ny) > 0.6 ? x : x + z, y + (Math.abs(ny) > 0.6 ? z : 0), 0.026, pal, x, y, z);
}

function padStone(m, x, y, z, nx, ny, nz, pal) {
  return flagstones(x / K, z / K, pal, 0.13, 0.5, 0.76);
}

const paintTable = painter({
  [PAD]: { pal: PAL[PAD], kind: SOFT, pattern: padStone },
  [FOOT]: { pal: PAL[FOOT], kind: FORM, pattern: footPaint },
  [PLANK]: { pal: PAL[PLANK], kind: FORM, mask: WALL, pattern: plankPaint },
  [LOG]: { pal: PAL[LOG], kind: SOFT, pattern: logPaint },
  [DECK]: { pal: PAL[DECK], kind: SOFT, pattern: deckPaint },
  [SHINGLE]: { pal: PAL[SHINGLE], kind: FORM, mask: ROOF, pattern: shinglePaint },
  [RIDGE]: { pal: PAL[RIDGE], kind: FORM, mask: ROOF },
  [DOOR]: { pal: PAL[DOOR], kind: FORM, pattern: doorPaint },
  [BANNER]: { pal: PAL[BANNER], kind: SOFT, mask: TRIM, pattern: bannerPaint },
  [GOLD]: { pal: PAL[GOLD], kind: METAL, emit: EMIT[GOLD] },
  [IRON]: { pal: PAL[IRON], kind: METAL },
  [GLASS]: { pal: PAL[GLASS], kind: GLOW, emit: EMIT[GLASS] },
  [DARK]: { pal: PAL[DARK], kind: MATTE },
  [BARREL]: { pal: PAL[BARREL], kind: SOFT, pattern: barrelPaint },
  [CRATE]: { pal: PAL[CRATE], kind: SOFT, pattern: cratePaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

void GLOW;
void MATTE;
