// The hearth, sculpted (3D quality plan, task 5): the realm's first home, a
// thatched stone cottage on a flagstone pad. Shapes in signed distance fields,
// paint through paint.mjs; exported by export_world.mjs (buildings.mjs).
//
// Built in the building kit's units (client/world/building_kit.gd: one unit is
// the side times 0.92; the hearth is side 2), so it stands where the kit's
// hearth stood: the walls, the roof's pitch and its eaves, the door on +z.
// The model's units are the kit's times K; the game scales it by side / 2.
//
// What reads at the play camera comes first: the big blocks of the walls, the
// thatch's three tiers and its ridge roll, the glowing windows, the round
// door, the chimney. The straw, the joints and the planks come after.

import { clamp, mix, smoothstep, len2, roundBox, cylY, capsule, octPrism, sphere, ellipsoid, torusZ, noise3, fbm3, hash2, smin, smax } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, flagstones, blocks, stoneFrom, planks,
  FORM, SOFT, METAL, GLOW, MATTE, WALL, ROOF,
} from './paint.mjs';

export const K = 1.84;

export const PAD = 0, PLINTH = 1, STONE = 2, STONE2 = 3, PLASTER = 4, WOOD = 5, THATCH = 6, RIDGE = 7,
  GLASS = 8, GOLD = 9, BRICK = 10, LEAF = 11, IRON = 12, LANTERN = 13, DARK = 14, BARREL = 15;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The kit's measures (kit units).
const WX = 0.41, WZ = 0.33; // the walls' half sizes
const W0 = 0.085, W1 = 0.445; // the walls' foot and top
const RW = 0.49, RZ = 0.475; // the roof's half width (eaves) and half length
const RIDGE_Y = 0.86, S = 0.875; // the ridge's height and the slope
const COS = 1 / Math.sqrt(1 + S * S);
const TIERS = 3;

// ------------------------------------------------------------------ pieces

// One window on a face: `u` along the face, `v` up it, `n` out of it (0 on
// the face). Carves the wall (returned) and adds its frame, sill and glass.
function windowAt(wall, u, v, n, hw, hh) {
  if (Math.abs(u) > hw + 0.05 || Math.abs(v) > hh + 0.06 || n > 0.05 || n < -0.06) return wall;
  const hole = Math.max(roundBox(u, v, 0, hw, hh, 1, 0.01), -n - 0.022);
  wall = Math.max(wall, -hole);
  // The glass, set back in the opening.
  U(roundBox(u, v, n + 0.02, hw, hh, 0.004, 0.002), GLASS);
  // The frame, standing a little proud, with its cross bars.
  const outer = roundBox(u, v, n - 0.004, hw + 0.022, hh + 0.022, 0.012, 0.006);
  const frame = Math.max(outer, -roundBox(u, v, n, hw, hh, 0.05, 0.004));
  const bars = Math.min(roundBox(u, v, n + 0.012, 0.007, hh, 0.006, 0.003), roundBox(u, v - hh * 0.1, n + 0.012, hw, 0.007, 0.006, 0.003));
  U(Math.min(frame, bars), WOOD);
  // The sill.
  U(roundBox(u, v + hh + 0.03, n - 0.012, hw + 0.035, 0.012, 0.02, 0.006), STONE2);
  return wall;
}

// The round-topped door on +z: its outline in the face's plane.
function doorShape(x, y) {
  const r = 0.11, cy = 0.2;
  const rect = Math.max(Math.abs(x) - r, Math.max(W0 - y, y - cy));
  const arc = len2(x, y - cy) - r;
  return Math.min(rect, arc);
}

function walls(x, y, z) {
  let w = roundBox(x, y - (W0 + W1) / 2, z, WX, (W1 - W0) / 2, WZ, 0.014);
  if (w > 0.12) return w;
  if (DET > 0 && w < 0.03) {
    // Big blocks laid in courses: the joints are cut, each block sits a
    // little proud or back of its neighbours.
    const side = Math.abs(x) - WX > Math.abs(z) - WZ;
    const u = side ? z : x;
    const b = blocks(u + (side ? 3.1 : 0), y - W0, 0.11, 0.06, side ? 2 : 1);
    w += 0.008 * (1 - smoothstep(0.0, 0.012, b.e)) - (b.id - 0.5) * 0.005;
    w += 0.0015 * noise3(x * 70, y * 70, z * 70);
  }
  // The door.
  const dz = z - WZ;
  if (dz > -0.08 && Math.abs(x) < 0.2 && y < 0.36) {
    const ds = doorShape(x, y);
    w = Math.max(w, -Math.max(ds, -dz - 0.025));
    // The door itself, set back.
    let door = Math.max(ds + 0.003, Math.abs(dz + 0.024) - 0.008);
    if (DET > 0) door += 0.002 * (1 - smoothstep(0.0, 0.004, Math.abs(((x + 0.11) / 0.044) % 1 - 0.5) * 0.044 - 0.018));
    U(door, WOOD);
    // Its ring of dressed stone.
    const ring = Math.max(Math.max(ds - 0.032, -ds - 0.002), Math.abs(dz - 0.004) - 0.012);
    U(Math.max(ring, W0 - y), STONE2);
    U(sphere(x - 0.062, y - 0.17, dz + 0.012, 0.012), GOLD);
  }
  // The windows: two at the front, one each side, two at the back.
  w = windowAt(w, Math.abs(x) - 0.25, y - 0.275, z - WZ, 0.05, 0.065);
  w = windowAt(w, Math.abs(x) - 0.2, y - 0.275, -z - WZ, 0.05, 0.065);
  w = windowAt(w, z, y - 0.275, Math.abs(x) - WX, 0.055, 0.065);
  return w;
}

// The gable ends: plaster in the triangle under the roof, on a beam.
function gables(x, y, z) {
  const plane = (y + S * Math.abs(x) - RIDGE_Y) * COS;
  let g = Math.max(Math.max(plane + 0.01, W1 - 0.01 - y), Math.max(Math.abs(z) - (WZ - 0.012), Math.abs(x) - WX));
  if (g > 0.1) return g;
  if (DET > 0) g += 0.0025 * fbm3(x * 25, y * 25, z * 25, 2);
  // The round window high in the front gable.
  const rz = z - (WZ - 0.012);
  const rr = len2(x, y - 0.6);
  if (rr < 0.1 && rz > -0.06) {
    g = Math.max(g, -Math.max(rr - 0.05, -rz - 0.02));
    U(Math.max(rr - 0.05, Math.abs(rz + 0.018) - 0.004), GLASS);
    U(torusZ(x, y - 0.6, rz - 0.004, 0.058, 0.012), WOOD);
    U(Math.max(Math.abs(x) - 0.006, Math.max(rr - 0.055, Math.abs(rz + 0.006) - 0.005)), WOOD);
  }
  U(roundBox(x, y - W1, z, WX + 0.02, 0.022, WZ + 0.015, 0.008), WOOD);
  return g;
}

// The thatch: a thick, puffy slab over the walls in three tiers, each lip
// lapping the tier below, its eaves and ends rolled.
function roof(x, y, z) {
  const ax = Math.abs(x);
  const plane = (y + S * ax - RIDGE_Y) * COS;
  if (plane > 0.2 || plane < -0.2 || y < W1 - 0.12) return Math.max(Math.abs(plane) - 0.1, 0.05);
  const f = clamp(ax / RW, 0, 1.2) * TIERS;
  const k = Math.floor(f), fr = f - k;
  // Thicker toward each tier's lip, then rolled under it.
  let T = 0.05 + 0.04 * smoothstep(0.0, 0.9, fr) - 0.03 * smoothstep(0.9, 1.0, fr);
  // The ends of each tier swell a little where they wrap the gable.
  T += 0.012 * smoothstep(RZ - 0.12, RZ, Math.abs(z));
  if (DET > 0) {
    // Straw running down the slope, in clumps.
    T += 0.006 * noise3(ax * 9, y * 9, z * 70) + 0.008 * fbm3(ax * 7, y * 7, z * 11, 2);
  }
  let d = Math.max(plane - T, -plane - 0.015) * 0.8;
  // The eaves rolled, the ends rounded.
  d = smax(d, ax - RW - 0.02 * (1 - smoothstep(0.0, 0.1, plane + 0.02)), 0.05);
  d = smax(d, Math.abs(z) - RZ, 0.05);
  return d;
}

function ridgeRoll(x, y, z) {
  let d = capsule(x, y, z, 0, RIDGE_Y + 0.07, -RZ + 0.02, 0, RIDGE_Y + 0.07, RZ - 0.02, 0.06);
  if (d < 0.05 && DET > 0) {
    // Bound in bundles.
    const b = Math.abs(((z + 1) / 0.12) % 1 - 0.5) * 0.12;
    d += 0.008 * (1 - smoothstep(0.0, 0.012, b)) + 0.003 * noise3(x * 50, y * 50, z * 50);
  }
  return d;
}

function chimney(x, y, z) {
  const cx = x - 0.27, cz = z + 0.16;
  let d = roundBox(cx, y - 0.82, cz, 0.085, 0.21, 0.085, 0.01);
  if (d > 0.08) return d;
  if (DET > 0 && d < 0.02) {
    const side = Math.abs(cx) > Math.abs(cz);
    const b = blocks(side ? cz : cx, y, 0.06, 0.032, side ? 5 : 4);
    d += 0.004 * (1 - smoothstep(0.0, 0.006, b.e));
  }
  U(d, BRICK);
  const cap = roundBox(cx, y - 1.04, cz, 0.108, 0.022, 0.108, 0.01);
  const hole = roundBox(cx, y - 1.07, cz, 0.06, 0.04, 0.06, 0.01);
  U(Math.max(cap, -hole), STONE2);
  U(roundBox(cx, y - 1.01, cz, 0.062, 0.02, 0.062, 0.005), DARK);
  return d;
}

// The yard's things: flower boxes under the front windows, a barrel, a
// crate and a lantern by the door, a step.
function yard(x, y, z) {
  // Flower boxes.
  const fx = Math.abs(x) - 0.25;
  if (Math.abs(fx) < 0.14 && z > 0.3 && z < 0.44 && y > 0.12 && y < 0.25) {
    U(roundBox(fx, y - 0.168, z - 0.365, 0.085, 0.02, 0.03, 0.006), WOOD);
    let leaves = ellipsoid(fx, y - 0.2, z - 0.368, 0.085, 0.03, 0.035);
    if (DET > 0 && leaves < 0.03) leaves += -0.008 * fbm3(x * 40, y * 40, z * 40, 2);
    U(leaves, LEAF);
  }
  // The barrel, bellied, with its hoops.
  const bx = x - 0.37, bz = z - 0.44;
  if (len2(bx, bz) < 0.12 && y < 0.25) {
    const h = clamp((y - 0.03) / 0.18, 0, 1);
    const r = 0.066 + 0.01 * Math.sin(Math.PI * h);
    const bd = Math.max(len2(bx, bz) - r, Math.abs(y - 0.12) - 0.09) * 0.9;
    const hoop = Math.min(Math.abs(y - 0.065), Math.abs(y - 0.175));
    U(bd, hoop < 0.01 ? IRON : y > 0.205 ? WOOD : BARREL);
  }
  // The crate, turned a little.
  const c = Math.cos(0.4), s = Math.sin(0.4);
  const qx = x + 0.39, qz = z - 0.43;
  const rx = c * qx - s * qz, rz = s * qx + c * qz;
  if (Math.abs(rx) < 0.1 && Math.abs(rz) < 0.1 && y < 0.2) {
    let cd = roundBox(rx, y - 0.1, rz, 0.065, 0.065, 0.065, 0.008);
    if (DET > 0) cd += 0.003 * (1 - smoothstep(0.0, 0.006, Math.min(Math.abs(Math.abs(rx) - 0.055), Math.abs(Math.abs(rz) - 0.055), Math.abs(Math.abs(y - 0.1) - 0.055))));
    U(cd, WOOD);
  }
  // The lantern on its bracket by the door.
  const lx = x + 0.19, ly = y - 0.34, lz = z - 0.37;
  if (len2(lx, lz) < 0.08 && Math.abs(ly) < 0.08) {
    U(ellipsoid(lx, ly, lz, 0.026, 0.032, 0.026), LANTERN);
    U(roundBox(lx, ly - 0.036, lz, 0.026, 0.008, 0.026, 0.004), IRON);
    U(capsule(lx, ly, lz, 0, 0.045, 0, 0, 0.045, -0.04, 0.007), IRON);
  }
  // The step before the door.
  U(roundBox(x, y - 0.1, z - 0.37, 0.125, 0.016, 0.035, 0.008), STONE2);
}

function field(x, y, z) {
  acc.reset();
  // The pad: flagstones on an octagon, a little above the grass.
  let pad = octPrism(x, y, z, 0.54, -0.03, 0.03, 0.012);
  if (DET > 0 && pad < 0.02 && y > 0) {
    const v = flagstonesDepth(x, z);
    pad += v;
  }
  U(pad, PAD);
  // The plinth: a course of rough chunky stones.
  let pl = roundBox(x, y - 0.057, z, 0.47, 0.03, 0.41, 0.014);
  if (DET > 0 && pl < 0.03) {
    const side = Math.abs(x) - 0.47 > Math.abs(z) - 0.41;
    const b = blocks(side ? z : x, y - 0.027, 0.12, 0.06, 7);
    pl += 0.006 * (1 - smoothstep(0.0, 0.01, b.e)) - (b.id - 0.5) * 0.006;
  }
  U(pl, PLINTH);
  if (y > 0.04) {
    U(walls(x, y, z), STONE);
    U(gables(x, y, z), PLASTER);
    if (y > W1 - 0.15) {
      U(roof(x, y, z), THATCH);
      U(ridgeRoll(x, y, z), RIDGE);
      chimney(x, y, z);
    }
  }
  if (z > 0.25 && y < 0.45) yard(x, y, z);
  return acc.done();
}

function flagstonesDepth(x, z) {
  // Joints between the stones, cut a little.
  const a = 0.13;
  const fx = x / a + 11.3, fz = z / a + 4.7;
  const n = noise3(fx * 0.9, 0, fz * 0.9);
  const e = Math.abs(n) * a;
  return 0.004 * (1 - smoothstep(0.0, 0.01, e));
}

// The model's field, in model units.
export function body(x, y, z) {
  const d = field(x / K, y / K, z / K) * K;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: body, min: [-1.02, -0.06, -1.12], max: [1.02, 2.02, 1.12] },
};

export function occluder(part, x, y, z) {
  return body(x, y, z);
}

// ---------------------------------------------------------------- the paint

// Heart's palette, as the kit's first-tier hearth wears it (building_kit.gd:
// the wall toward sandstone, the roof thatch toward heart's roof), each with
// a light, a mid and a shadow tone. The game tints walls and roof to every
// realm through the mask; wood, iron, gold, brick, glass and leaves keep
// their own colours.
const PAL = {
  [PAD]: [hex('#EADBC0'), hex('#BCA88C'), hex('#6A5654')],
  [PLINTH]: [hex('#B4A0AE'), hex('#806A84'), hex('#3E3050')],
  [STONE]: [hex('#FFF2DE'), hex('#EBCBAE'), hex('#9C6E62')],
  [STONE2]: [hex('#FFF6E8'), hex('#E2C8B4'), hex('#8A6A66')],
  [PLASTER]: [hex('#FFF6EA'), hex('#F4E2CC'), hex('#A88478')],
  [WOOD]: [hex('#A06A40'), hex('#74482C'), hex('#3A2016')],
  [BARREL]: [hex('#B07A48'), hex('#87563A'), hex('#40241A')],
  [THATCH]: [hex('#D8709E'), hex('#A84C7C'), hex('#4E1A40')],
  [RIDGE]: [hex('#C05E8E'), hex('#8E3A6A'), hex('#3E1232')],
  [GLASS]: [hex('#FFF0B0'), hex('#FFC870'), hex('#E08A3A')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [BRICK]: [hex('#D07A60'), hex('#A04E3E'), hex('#4E2028')],
  [LEAF]: [hex('#A8D460'), hex('#5E9A3A'), hex('#24481E')],
  [IRON]: [hex('#9E95C0'), hex('#5A5070'), hex('#2C2440')],
  [LANTERN]: [hex('#FFF7C0'), hex('#FFB23A'), hex('#FF7A2E')],
  [DARK]: [hex('#3A2E4C'), hex('#2A2038'), hex('#140E1C')],
};

export const EMIT = { [GLASS]: 0.7, [LANTERN]: 0.9 };

const FLOWER_A = hex('#FF8CC8'), FLOWER_B = hex('#FFE07A');

// Stone in the vault's manner (D39, bar line 4): each block its own bold
// tone, its middle sun-bleached, its edges worn, and its joints wide and dark
// enough to survive the play camera and the game's shade side. `e` is in kit
// units, and `jw` is the joint's half-width there.
function boldStone(pal, b, jw) {
  let c = lerp3(pal[1], b.id > 0.5 ? pal[0] : pal[2], Math.abs(b.id - 0.5) * 0.9);
  c = lerp3(c, pal[0], smoothstep(jw * 1.6, jw * 4, b.e) * 0.45);
  const joint = 1 - smoothstep(jw * 0.6, jw * 1.5, b.e);
  return lerp3(c, [pal[2][0] * 0.45, pal[2][1] * 0.38, pal[2][2] * 0.45], joint * 0.9);
}

function wallStone(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / K, ky = y / K, kz = z / K;
  const side = Math.abs(nx) > Math.abs(nz);
  const b = blocks((side ? kz + 3.1 : kx), ky - W0, 0.11, 0.06, side ? 2 : 1);
  let c = boldStone(pal, b, 0.0075);
  // Corner stones a shade lighter, so the corners read.
  if (Math.abs(kx) > WX - 0.06 && Math.abs(kz) > WZ - 0.06) c = lerp3(c, pal[0], 0.25);
  // Grime and a little moss along the foot.
  const foot = 1 - smoothstep(W0, W0 + 0.09, ky);
  c = lerp3(c, lerp3(pal[2], hex('#6E8A44'), 0.4), foot * 0.35);
  return c;
}

function thatch(m, x, y, z, nx, ny, nz, pal) {
  const ax = Math.abs(x / K), kz = z / K;
  const f = clamp(ax / RW, 0, 1.2) * TIERS;
  const fr = f - Math.floor(f);
  // Each tier lighter toward its lip, dark in the shadow under the lip above.
  let c = lerp3(pal[1], pal[0], smoothstep(0.35, 0.92, fr) * 0.45);
  c = lerp3(c, pal[2], (1 - smoothstep(0.0, 0.25, fr)) * 0.6);
  // Straw strokes down the slope, in clumps.
  const s = noise3(ax * 14, 0.3, kz * 90) * 0.6 + noise3(ax * 30, 1.7, kz * 160) * 0.4;
  c = lerp3(c, s > 0 ? pal[0] : pal[2], Math.abs(s) * 0.4);
  const clump = fbm3(ax * 6, 0, kz * 6, 2);
  return lerp3(c, clump > 0 ? mul3(c, 1.08) : mul3(c, 0.9), Math.abs(clump) * 0.8);
}

function ridge(m, x, y, z, nx, ny, nz, pal) {
  const kz = z / K;
  const b = Math.abs(((kz + 1) / 0.12) % 1 - 0.5) * 0.12;
  let c = lerp3(pal[1], pal[0], smoothstep(0.3, 0.9, ny) * 0.4);
  c = lerp3(c, mul3(pal[2], 1.1), (1 - smoothstep(0.0, 0.014, b)) * 0.7);
  const s = noise3(x * 60, y * 20, kz * 20);
  return lerp3(c, s > 0 ? pal[0] : pal[2], Math.abs(s) * 0.3);
}

function brick(m, x, y, z, nx, ny, nz, pal) {
  const cx = x / K - 0.27, cz = z / K + 0.16;
  const side = Math.abs(nx) > Math.abs(nz);
  const b = blocks(side ? cz : cx, y / K, 0.06, 0.032, side ? 5 : 4);
  return stoneFrom(pal, b, 0.004);
}

function wood(m, x, y, z, nx, ny, nz, pal) {
  // Planks run across the face: up a door, along a beam.
  const kx = x / K, ky = y / K;
  const upright = Math.abs(ny) < 0.5 && ky < 0.4 && ky > W0 && Math.abs(kx) < 0.12 && z / K > WZ - 0.06;
  return upright ? planks(ky, kx + 1, 0.044, pal, x, y, z) : planks(Math.abs(nx) > 0.5 ? z : x, y + (Math.abs(ny) > 0.5 ? z : 0), 0.035, pal, x, y, z);
}

function barrel(m, x, y, z, nx, ny, nz, pal) {
  const a = Math.atan2(z / K - 0.44, x / K - 0.37);
  return planks(y, a * 0.07 + 1, 0.012, pal, x, y, z);
}

function leaf(m, x, y, z, nx, ny, nz, pal) {
  let c = lerp3(pal[1], pal[0], smoothstep(0.2, 0.9, ny) * 0.5 + fbm3(x * 50, y * 50, z * 50, 2) * 0.3);
  const n = noise3(x * 70, y * 70, z * 70);
  if (n > 0.32 && ny > 0.1) c = lerp3(c, hash2(Math.floor(x * 60), Math.floor(z * 60)) > 0.5 ? FLOWER_A : FLOWER_B, smoothstep(0.32, 0.42, n));
  return c;
}

function pad(m, x, y, z, nx, ny, nz, pal) {
  return flagstones(x / K, z / K, pal, 0.13, 0.36, 0.53);
}

function plaster(m, x, y, z, nx, ny, nz, pal) {
  const p = fbm3(x * 8, y * 8, z * 8, 3);
  let c = lerp3(pal[1], p > 0 ? pal[0] : pal[2], Math.abs(p) * 0.35);
  // Patches where the plaster has worn to the stone behind.
  if (fbm3(x * 5 + 3, y * 5, z * 5, 2) > 0.38) c = lerp3(c, hex('#D9B898'), 0.6);
  return c;
}

const paintTable = painter({
  [PAD]: { pal: PAL[PAD], kind: SOFT, pattern: pad },
  [PLINTH]: { pal: PAL[PLINTH], kind: FORM, mask: WALL, pattern: (m, x, y, z, nx, ny, nz, pal) => {
    const side = Math.abs(nx) > Math.abs(nz);
    return boldStone(pal, blocks(side ? z / K : x / K, y / K - 0.027, 0.12, 0.06, 7), 0.008);
  } },
  [STONE]: { pal: PAL[STONE], kind: FORM, mask: WALL, pattern: wallStone },
  [STONE2]: { pal: PAL[STONE2], kind: SOFT, mask: WALL },
  [PLASTER]: { pal: PAL[PLASTER], kind: FORM, mask: WALL, pattern: plaster },
  [WOOD]: { pal: PAL[WOOD], kind: SOFT, pattern: wood },
  [BARREL]: { pal: PAL[BARREL], kind: SOFT, pattern: barrel },
  [THATCH]: { pal: PAL[THATCH], kind: FORM, mask: ROOF, pattern: thatch },
  [RIDGE]: { pal: PAL[RIDGE], kind: FORM, mask: ROOF, pattern: ridge },
  [GLASS]: { pal: PAL[GLASS], kind: GLOW, emit: EMIT[GLASS], pattern: (m, x, y, z, nx, ny, nz, pal) => lerp3(pal[0], pal[1], smoothstep(-0.02, 0.06, (y / K) % 0.13 - 0.06)) },
  [GOLD]: { pal: PAL[GOLD], kind: METAL },
  [BRICK]: { pal: PAL[BRICK], kind: FORM, pattern: brick },
  [LEAF]: { pal: PAL[LEAF], kind: SOFT, pattern: leaf },
  [IRON]: { pal: PAL[IRON], kind: METAL },
  [LANTERN]: { pal: PAL[LANTERN], kind: GLOW, emit: EMIT[LANTERN] },
  [DARK]: { pal: PAL[DARK], kind: MATTE },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

// Unused imports kept out of the bundle's way.
void mix; void cylY; void smin;
