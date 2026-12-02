// The garden, sculpted (3D quality plan, task 5): the realm's grower, a
// raised bed of boards on corner posts, its dark soil in three ridged rows of
// leafy sprouts, every third one a glowing starlight bud on its stem; two
// planters of flowers in front, a water butt by the side, and a scarecrow in
// a red coat standing in the back of the bed. Shapes in signed distance
// fields, paint through paint.mjs; exported by export_world.mjs
// (buildings.mjs).
//
// Built in the building kit's units (client/world/building_kit.gd, _garden,
// first look), so it stands where the kit's garden stood: the bed long along
// x, the planters toward the front (+z). The model's units are the kit's
// times K; the game scales it by side / 2.
//
// What reads at the play camera comes first: the bed's long box of boards,
// the dark soil, the rows of green tufts and their glowing buds, and the
// scarecrow's cross against the sky. The board grain, the clods and the
// flower heads come after.

import { clamp, smoothstep, len2, roundBox, cylY, capsule, ellipsoid, octPrism, noise3, fbm3, hash2 } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, flagstones, planks,
  FORM, SOFT, METAL, GLOW, WALL, ROOF, TRIM,
} from './paint.mjs';

export const K = 1.84;

export const PAD = 0, BOARD = 1, POST = 2, SOIL = 3, LEAF = 4, LEAF2 = 5, BUD = 6, STEM = 7, PLANTER = 8,
  FLOWER = 9, FLOWER2 = 10, BARREL = 11, IRON = 12, WATER = 13, CLOTH = 14, SACK = 15, STRAW = 16, HAT = 17;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The kit's measures (kit units).
const BED_X = 0.43, BED_Z = 0.31; // the bed's outer half sides
const BED_Y0 = 0.03, BED_Y1 = 0.225; // its boards' foot and top
const WALL_T = 0.035; // the boards' thickness
const SOIL_Y = 0.19; // the soil between the rows
const ROWS = [-0.17, 0, 0.17];
const COLS = [-0.3, -0.15, 0, 0.15, 0.3];
const CROW_X = -0.31, CROW_Z = -0.255; // the scarecrow's post
const BUTT_X = 0.5, BUTT_Z = 0.17, BUTT_R = 0.068;

// Whether the plant in column i, row r is a glowing bud (as the kit's).
const isBud = (i, r) => (i + r) % 3 === 0;

// The raised bed: four walls of two boards each, a groove between them, on
// four corner posts standing a little proud, with round caps.
function bed(x, y, z) {
  const ax = Math.abs(x), az = Math.abs(z);
  const mid = (BED_Y0 + BED_Y1) / 2, hy = (BED_Y1 - BED_Y0) / 2;
  const outer = roundBox(x, y - mid, z, BED_X, hy, BED_Z, 0.012);
  const inner = roundBox(x, y - mid - 0.05, z, BED_X - WALL_T, hy + 0.05, BED_Z - WALL_T, 0.006);
  let d = Math.max(outer, -inner);
  if (DET > 0 && d < 0.02) {
    // The groove between the two boards, and each board a little bowed.
    const g = Math.abs(y - (BED_Y0 + hy));
    d += 0.005 * (1 - smoothstep(0.0, 0.007, g));
    const along = ax > BED_X - WALL_T - 0.01 ? z : x;
    d += 0.0025 * noise3(along * 14, y * 40, 1.3) + 0.0012 * noise3(along * 3, y * 90, x * 50 + z * 50);
  }
  U(d, BOARD);
  // The corner posts, square, from the pad to a little above the boards.
  const px = ax - (BED_X - 0.012), pz = az - (BED_Z - 0.012);
  if (Math.abs(px) < 0.07 && Math.abs(pz) < 0.07) {
    let p = roundBox(px, y - (BED_Y0 + 0.13) / 2 - 0.005, pz, 0.036, (BED_Y1 + 0.03 - BED_Y0) / 2 + 0.01, 0.036, 0.008);
    if (DET > 0 && p < 0.015) p += 0.002 * noise3(x * 50, y * 9, z * 50);
    U(p, POST);
    U(len2(len2(px, pz) - 0.0, (y - (BED_Y1 + 0.035)) * 1.6) - 0.037, POST);
  }
}

// The soil: three ridged rows along x, furrows between, with clods.
function soil(x, y, z) {
  if (Math.abs(x) > BED_X || Math.abs(z) > BED_Z) return;
  let ridge = 0;
  for (const rz of ROWS) ridge = Math.max(ridge, 1 - smoothstep(0.0, 0.075, Math.abs(z - rz)));
  let top = SOIL_Y + 0.028 * ridge;
  if (DET > 0) top += 0.006 * fbm3(x * 30, 0, z * 30, 2);
  const d = Math.max(y - top, Math.max(Math.abs(x) - (BED_X - WALL_T + 0.004), Math.abs(z) - (BED_Z - WALL_T + 0.004)));
  U(Math.max(d, BED_Y0 + 0.02 - y), SOIL);
}

// A leaf: a flattened, tipped-up oval from (cx, cy, cz) out along yaw `a`.
function leaf(x, y, z, cx, cy, cz, a, len, wid, lift) {
  const c = Math.cos(a), s = Math.sin(a);
  const qx = x - cx, qz = z - cz;
  const u = c * qx + s * qz, w = -s * qx + c * qz;
  const lu = u - len * 0.8;
  const ly = y - cy - lift * u - 0.9 * lu * lu * (lu > 0 ? 1 : 0);
  return ellipsoid(lu, ly, w, len, wid * 0.32, wid);
}

// The plants: in each row, sprouts of three broad leaves round a short
// stem, and every third plant a glowing bud on a taller stem.
function plants(x, y, z) {
  if (y < SOIL_Y - 0.01 || y > 0.42) return;
  for (let r = 0; r < 3; r++) {
    const pz = ROWS[r];
    if (Math.abs(z - pz) > 0.13) continue;
    for (let i = 0; i < 5; i++) {
      const px = COLS[i] + 0.012 * (hash2(i, r) - 0.5);
      if (Math.abs(x - px) > 0.13) continue;
      const base = SOIL_Y + 0.026;
      const h = hash2(i + 7, r + 3);
      if (isBud(i, r)) {
        U(capsule(x, y, z, px, base, pz, px + 0.006, 0.29, pz, 0.012), STEM);
        // The bud: a round, slightly drawn-up bulb, closed at the top.
        U(ellipsoid(x - px - 0.006, y - 0.335, z - pz, 0.06, 0.066, 0.06), BUD);
        // Two leaves low on its stem.
        for (let k = 0; k < 2; k++) {
          U(leaf(x, y, z, px, base + 0.012, pz, k * Math.PI + 0.6 + h, 0.045, 0.032, 0.5), LEAF2);
        }
      } else {
        // A tuft: three leaves round a stub, each its own lean.
        U(capsule(x, y, z, px, base - 0.01, pz, px, base + 0.05, pz, 0.012), STEM);
        for (let k = 0; k < 4; k++) {
          const a = k * 1.571 + h * 2.1;
          U(leaf(x, y, z, px, base + 0.03, pz, a, 0.052, 0.04, 0.95 + 0.25 * hash2(k, i + r * 5)), (i + k) % 2 ? LEAF : LEAF2);
        }
        U(ellipsoid(x - px, y - base - 0.085, z - pz, 0.022, 0.05, 0.012 + 0.01 * h), LEAF2);
      }
    }
  }
}

// The two planters in front, each a long box of boards with a row of round
// flower heads, gold in one and pink in the other.
function planters(x, y, z) {
  if (z < 0.33 || z > 0.58 || y > 0.25) return;
  const spots = [[-0.25, FLOWER], [0.14, FLOWER2]];
  for (const [cx, fm] of spots) {
    const qx = x - cx, qz = z - 0.445;
    if (Math.abs(qx) > 0.18) continue;
    let b = Math.max(roundBox(qx, y - 0.075, qz, 0.13, 0.045, 0.058, 0.01), -roundBox(qx, y - 0.13, qz, 0.11, 0.05, 0.04, 0.004));
    if (DET > 0 && b < 0.015) b += 0.002 * noise3(x * 12, y * 50, z * 40);
    U(b, PLANTER);
    U(roundBox(qx, y - 0.1, qz, 0.112, 0.012, 0.042, 0.004), SOIL);
    // Five heads in a staggered row, each a cushion of petals.
    for (let k = 0; k < 4; k++) {
      const fx = -0.084 + k * 0.056, fz = (k % 2 ? 0.012 : -0.012);
      const fy = 0.145 + 0.012 * hash2(k, cx * 10);
      let f = ellipsoid(qx - fx, y - fy - (k % 2) * 0.012, qz - fz, 0.031, 0.024, 0.031);
      if (DET > 0 && f < 0.01) {
        const a = Math.atan2(qz - fz, qx - fx);
        f += 0.004 * (0.5 + 0.5 * Math.cos(a * 6)) * smoothstep(0.0, 0.02, len2(qx - fx, qz - fz));
      }
      U(f, fm);
      U(leaf(x, y, z, cx + fx, 0.12, 0.445 + fz, 1.2 + k * 1.9, 0.026, 0.02, 0.4), LEAF);
    }
  }
}

// The water butt at the bed's side: a bellied barrel, two iron hoops, the
// water a little below its rim.
function butt(x, y, z) {
  const qx = x - BUTT_X, qz = z - BUTT_Z;
  const r = len2(qx, qz);
  if (r > BUTT_R + 0.03 || y > 0.26) return;
  const t = clamp((y - 0.03) / 0.2, 0, 1);
  const belly = BUTT_R - 0.012 + 0.014 * Math.sin(t * Math.PI);
  let d = Math.max(r - belly, Math.abs(y - 0.13) - 0.1);
  d = Math.max(d, -Math.max(r - (belly - 0.012), 0.2 - y));
  if (DET > 0 && d < 0.01) {
    // Staves.
    const a = Math.atan2(qz, qx) * 14 / (Math.PI * 2);
    d += 0.0025 * smoothstep(0.42, 0.5, Math.abs(a - Math.floor(a) - 0.5));
  }
  U(d * 0.9, BARREL);
  for (const hy of [0.07, 0.19]) {
    const hb = BUTT_R - 0.012 + 0.014 * Math.sin(clamp((hy - 0.03) / 0.2, 0, 1) * Math.PI);
    U(Math.max(Math.abs(r - hb - 0.003) - 0.006, Math.abs(y - hy) - 0.011), IRON);
  }
  U(Math.max(r - (belly - 0.01), Math.abs(y - 0.205) - 0.008), WATER);
}

// The scarecrow: a post, a cross-arm, a red coat buttoned on, a sack head
// with a broad straw hat, straw at the cuffs and the hem.
function scarecrow(x, y, z) {
  const qx = x - CROW_X, qz = z - CROW_Z;
  if (Math.abs(qx) > 0.2 || Math.abs(qz) > 0.1 || y < SOIL_Y - 0.02) return;
  U(capsule(x, y, z, CROW_X, SOIL_Y, CROW_Z, CROW_X, 0.66, CROW_Z, 0.013), POST);
  // The cross-arm, sleeved in the coat to the elbows, straw at the cuffs.
  U(capsule(qx, y, qz, -0.15, 0.495, 0, 0.15, 0.495, 0, 0.011), POST);
  U(capsule(qx, y, qz, -0.11, 0.497, 0, 0.11, 0.497, 0, 0.027), CLOTH);
  for (const s of [-1, 1]) {
    let st = capsule(qx, y, qz, s * 0.11, 0.497, 0, s * 0.165, 0.485, 0, 0.018);
    if (DET > 0 && st < 0.01) st += 0.006 * Math.abs(noise3(x * 120, y * 120, z * 120));
    U(st, STRAW);
  }
  // The coat: wider at the hem, a little ragged.
  const ct = clamp((0.53 - y) / 0.17, 0, 1);
  let coat = roundBox(qx, y - 0.445, qz, 0.062 + 0.024 * ct, 0.088, 0.038 + 0.01 * ct, 0.016);
  if (DET > 0 && coat < 0.01) coat += 0.004 * Math.max(0, noise3(qx * 60, 0.5, qz * 60)) * smoothstep(0.38, 0.36, y);
  U(coat, CLOTH);
  let hem = capsule(qx, y, qz, -0.07, 0.355, 0, 0.07, 0.355, 0, 0.018);
  if (DET > 0 && hem < 0.01) hem += 0.006 * Math.abs(noise3(x * 120, y * 120, z * 120));
  U(hem, STRAW);
  // The head: a stuffed sack, tied at the neck.
  U(ellipsoid(qx, y - 0.635, qz, 0.05, 0.054, 0.046), SACK);
  U(len2(len2(qx, qz) - 0.02, y - 0.583) - 0.01, STRAW);
  // The hat: a broad, drooping brim and a pointed crown.
  const hr = len2(qx, qz);
  const brimY = 0.678 - 0.022 * smoothstep(0.03, 0.088, hr);
  U(Math.max(Math.abs(y - brimY) - 0.01, hr - 0.088) * 0.9, HAT);
  const crown = Math.max(hr - 0.05 * clamp((0.79 - y) / 0.12, 0, 1), Math.max(0.672 - y, y - 0.79));
  U(crown * 0.8, HAT);
}

// The pad: flagstones on an octagon, a little above the grass, as the
// hearth's and the star well's, so the slice's buildings stand on one kind
// of ground.
function pad(x, y, z) {
  let d = octPrism(x, y, z, 0.58, -0.03, 0.03, 0.012);
  if (DET > 0 && d < 0.02 && y > 0) {
    const a = 0.13;
    const v = Math.abs(noise3((x / a + 11.3) * 0.9, 0, (z / a + 4.7) * 0.9)) * a;
    d += 0.004 * (1 - smoothstep(0.0, 0.01, v));
  }
  U(d, PAD);
}

function field(x, y, z) {
  acc.reset();
  if (y < 0.05) pad(x, y, z);
  if (y < BED_Y1 + 0.08) {
    bed(x, y, z);
    soil(x, y, z);
    planters(x, y, z);
    butt(x, y, z);
  }
  plants(x, y, z);
  scarecrow(x, y, z);
  return acc.done();
}

// The model's field, in model units.
export function body(x, y, z) {
  const d = field(x / K, y / K, z / K) * K;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: body, min: [-1.12, -0.06, -1.12], max: [1.12, 1.52, 1.12] },
};

export function occluder(part, x, y, z) {
  return body(x, y, z);
}

// ---------------------------------------------------------------- the paint

// Heart's palette, as the kit's first-look garden wears it: the bed's boards
// toward heart's wall, the scarecrow's coat toward heart's roof, the iron
// hoops as trim, through the mask; the soil, the leaves, the buds and the
// flowers keep their own colours.
const PAL = {
  [PAD]: [hex('#EADBC0'), hex('#BCA88C'), hex('#6A5654')],
  [BOARD]: [hex('#E2B07A'), hex('#B98250'), hex('#5E3A24')],
  [POST]: [hex('#A06A40'), hex('#74482C'), hex('#3A2016')],
  [SOIL]: [hex('#8E6648'), hex('#64442E'), hex('#2A1A1C')],
  [LEAF]: [hex('#C8F870'), hex('#6CC850'), hex('#2A6A34')],
  [LEAF2]: [hex('#E0FC90'), hex('#8CDC5C'), hex('#367A3A')],
  [BUD]: [hex('#FAFFF2'), hex('#A8F2C8'), hex('#3AB094')],
  [STEM]: [hex('#9AD45C'), hex('#5E9A3A'), hex('#24481E')],
  [PLANTER]: [hex('#C89A64'), hex('#9A6E44'), hex('#4E3020')],
  [FLOWER]: [hex('#FFE680'), hex('#F2B43C'), hex('#B0601E')],
  [FLOWER2]: [hex('#FFC0DC'), hex('#EE6EA6'), hex('#8A2A5E')],
  [BARREL]: [hex('#B88456'), hex('#8A5C36'), hex('#42261A')],
  [IRON]: [hex('#9E95C0'), hex('#5A5070'), hex('#2C2440')],
  [WATER]: [hex('#9ED8F0'), hex('#4C8AB8'), hex('#1E3460')],
  [CLOTH]: [hex('#FF9468'), hex('#E05C36'), hex('#7A2426')],
  [SACK]: [hex('#F8ECCC'), hex('#E8D8B0'), hex('#8A7458')],
  [STRAW]: [hex('#FFE89A'), hex('#E6C060'), hex('#8A6A2A')],
  [HAT]: [hex('#FFE29A'), hex('#DDB058'), hex('#8A6428')],
};

export const EMIT = { [BUD]: 0.5 };

function boards(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  // Grain along each wall's length; across the top edge, along it too.
  const u = Math.abs(nx) > 0.6 ? kz : kx;
  let c = planks(u * K, ky * K - BED_Y0 * K + (Math.abs(nx) > 0.6 ? 0.37 : 0), 0.0975 * K, pal, x, y, z);
  // Damp and moss toward the foot.
  c = lerp3(c, lerp3(pal[2], hex('#5E7E36'), 0.5), (1 - smoothstep(BED_Y0, BED_Y0 + 0.07, ky + 0.03 * fbm3(x * 9, 0, z * 9, 2))) * 0.5);
  return c;
}

function post(m, x, y, z, nx, ny, nz, pal) {
  return planks(y, (Math.abs(nx) > 0.5 ? z : x) + 1, 0.025, pal, x, y, z);
}

function soilPaint(m, x, y, z, nx, ny, nz, pal) {
  const ky = y / K;
  // Darker, damp furrows; crumbly lighter tops on the ridges.
  let c = lerp3(pal[2], pal[1], smoothstep(SOIL_Y - 0.005, SOIL_Y + 0.025, ky));
  c = lerp3(c, pal[0], clamp(noise3(x * 70, y * 70, z * 70), 0, 1) * 0.5);
  return c;
}

function leafPaint(m, x, y, z, nx, ny, nz, pal) {
  // Lighter toward the tips and on the upper faces, a pale midrib.
  const ky = y / K;
  let c = lerp3(pal[1], pal[0], smoothstep(0.2, 0.9, ny) * 0.6 + smoothstep(SOIL_Y + 0.03, SOIL_Y + 0.08, ky) * 0.3);
  return lerp3(c, pal[2], (1 - smoothstep(SOIL_Y + 0.02, SOIL_Y + 0.045, ky)) * 0.6);
}

function budPaint(m, x, y, z, nx, ny, nz, pal) {
  // A bright heart, cooler at the foot, so the bud reads round as it glows.
  const f = clamp(0.5 + 0.5 * (ny * 0.75 + nx * 0.25 + nz * 0.35), 0, 1);
  const c = lerp3(pal[2], pal[1], smoothstep(0.1, 0.55, f));
  return lerp3(c, pal[0], smoothstep(0.6, 0.92, f));
}

function flowerPaint(m, x, y, z, nx, ny, nz, pal) {
  const f = clamp(ny, 0, 1);
  let c = lerp3(lerp3(pal[2], pal[1], 0.6), pal[0], smoothstep(0.4, 0.95, f) * 0.8);
  // Each head's eye: brown in the gold, gold in the pink.
  const cx = m === FLOWER ? -0.25 : 0.14;
  const qx = x / K - cx, qz = z / K - 0.445;
  for (let k = 0; k < 4; k++) {
    const e = len2(qx + 0.084 - k * 0.056, qz - (k % 2 ? 0.012 : -0.012));
    if (e < 0.012 && ny > 0.6) c = lerp3(c, m === FLOWER ? hex('#7A3E1A') : hex('#FFD23C'), 1 - smoothstep(0.008, 0.012, e));
  }
  return c;
}

function planterPaint(m, x, y, z, nx, ny, nz, pal) {
  return planks(Math.abs(nx) > 0.5 ? z : x, y, 0.045, pal, x, y, z);
}

function barrelPaint(m, x, y, z, nx, ny, nz, pal) {
  const a = Math.atan2(z / K - BUTT_Z, x / K - BUTT_X);
  return planks(y, (a / (Math.PI * 2)) * 14 * 0.03 + 3, 0.03, pal, x, y, z);
}

function waterPaint(m, x, y, z, nx, ny, nz, pal) {
  const r = len2(x / K - BUTT_X, z / K - BUTT_Z);
  return lerp3(pal[0], pal[1], smoothstep(0.0, 0.05, r));
}

function clothPaint(m, x, y, z, nx, ny, nz, pal) {
  // Woven, a darker patch sewn on, two gold buttons down the front.
  const qx = x / K - CROW_X, ky = y / K, qz = z / K - CROW_Z;
  let c = lerp3(pal[1], pal[0], clamp(noise3(x * 120, y * 30, z * 120), 0, 1) * 0.3);
  if (len2(qx + 0.03, ky - 0.42) < 0.022 && qz > 0) c = lerp3(c, hex('#8E6AB0'), 0.7);
  for (const by of [0.47, 0.42]) if (len2(qx, ky - by) < 0.008 && qz > 0) c = hex('#FFD23C');
  return c;
}

function strawPaint(m, x, y, z, nx, ny, nz, pal) {
  const s = noise3(x * 300, y * 40, z * 300);
  return lerp3(pal[1], s > 0 ? pal[0] : pal[2], Math.abs(s) * 0.7);
}

function sackPaint(m, x, y, z, nx, ny, nz, pal) {
  // Burlap, two stitched eyes and a stitched smile on the front.
  const qx = x / K - CROW_X, ky = y / K, qz = z / K - CROW_Z;
  let c = lerp3(pal[1], pal[0], clamp(Math.sin(x * 900) * Math.sin(y * 900), 0, 1) * 0.3);
  if (qz > 0.02) {
    for (const ex of [-0.018, 0.018]) if (len2(qx - ex, ky - 0.645) < 0.008) c = hex('#3A2A2E');
    const sm = Math.abs(len2(qx, ky - 0.65) - 0.03);
    if (sm < 0.003 && ky < 0.632) c = hex('#5A3A3A');
  }
  return c;
}

function hatPaint(m, x, y, z, nx, ny, nz, pal) {
  const ky = y / K;
  let c = pal[1];
  // A band of the coat's red round the crown's foot.
  if (ky > 0.68 && ky < 0.703 && len2(x / K - CROW_X, z / K - CROW_Z) < 0.06) c = hex('#C0502E');
  return c;
}

function padStone(m, x, y, z, nx, ny, nz, pal) {
  return flagstones(x / K, z / K, pal, 0.13, 0.4, 0.57);
}

const paintTable = painter({
  [PAD]: { pal: PAL[PAD], kind: SOFT, pattern: padStone },
  [BOARD]: { pal: PAL[BOARD], kind: FORM, mask: WALL, pattern: boards },
  [POST]: { pal: PAL[POST], kind: FORM, pattern: post },
  [SOIL]: { pal: PAL[SOIL], kind: SOFT, pattern: soilPaint },
  [LEAF]: { pal: PAL[LEAF], kind: SOFT, pattern: leafPaint },
  [LEAF2]: { pal: PAL[LEAF2], kind: SOFT, pattern: leafPaint },
  [BUD]: { pal: PAL[BUD], kind: GLOW, emit: EMIT[BUD], pattern: budPaint },
  [STEM]: { pal: PAL[STEM], kind: SOFT },
  [PLANTER]: { pal: PAL[PLANTER], kind: FORM, mask: WALL, pattern: planterPaint },
  [FLOWER]: { pal: PAL[FLOWER], kind: SOFT, pattern: flowerPaint },
  [FLOWER2]: { pal: PAL[FLOWER2], kind: SOFT, pattern: flowerPaint },
  [BARREL]: { pal: PAL[BARREL], kind: FORM, pattern: barrelPaint },
  [IRON]: { pal: PAL[IRON], kind: METAL, mask: TRIM },
  [WATER]: { pal: PAL[WATER], kind: SOFT, pattern: waterPaint },
  [CLOTH]: { pal: PAL[CLOTH], kind: FORM, mask: ROOF, pattern: clothPaint },
  [SACK]: { pal: PAL[SACK], kind: SOFT, pattern: sackPaint },
  [STRAW]: { pal: PAL[STRAW], kind: SOFT, pattern: strawPaint },
  [HAT]: { pal: PAL[HAT], kind: FORM, pattern: hatPaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

void mul3;
void cylY;
