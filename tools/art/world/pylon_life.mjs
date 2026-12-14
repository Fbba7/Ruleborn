// The law pylon of the life school, sculpted (3D quality plan, task 5): the
// slice's standing pylon. A stepped stone plinth with a glowing inlay round
// its upper step; a chamfered obelisk shaft carved with three glowing glyphs
// on each face and climbed by ivy; a gold collar and a cut pyramidion
// carrying a gold bowl, its rim clawed (the lamp's cradle, D39: "the lamp
// posts are weird"); and seated in the bowl a sprout of three crystal
// leaves round a bud (the crest, the lamp's flame), which turns slowly in
// the game. Shapes in signed distance fields, paint
// through paint.mjs; exported by export_world.mjs (buildings.mjs).
//
// Built in metres at PieceKit.pylon's measures (client/world/piece_kit.gd),
// times PS: the bake's occlusion and edge widths are fixed in model units,
// sized for a building two units across, so a piece a metre tall is built
// twice its size and the game scales it by 1 / PS.
//
// What reads at the play camera comes first: the pale obelisk against the
// ground, its gold cradle, the green glow of the crest and the glyphs, the dark
// ivy on its foot. The stone courses and the chisel marks come after.

import { clamp, smoothstep, len2, capsule, ellipsoid, noise3, fbm3, hash2 } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, blocks, stoneFrom,
  FORM, SOFT, METAL, GLOW, MATTE,
} from './paint.mjs';

export const PS = 2;

export const PLINTH = 0, SHAFT = 1, RUNE = 2, GOLD = 3, LEAF = 4, STEM = 5, CRYSTAL = 6, BUD = 7;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The measures (metres).
const P0 = 0.075, P1 = 0.17; // the plinth's steps' tops
const S1 = 1.27; // the shaft's top, under the collar
const SA0 = 0.15, SA1 = 0.095; // the shaft's half width at its foot and its top
const TIP = 1.46; // where the pyramidion's apex would be
const CUT = 1.4; // where it is cut, under the cradle's neck
const BOWL = 1.535; // the bowl's rim (and its sphere's centre)
const BR = 0.1; // the bowl's radius
// The crest's pivot: where it turns about the upright axis, its bud seated
// in the bowl.
export const PIVOT = [0, 1.56 * PS, 0];
const TAU = Math.PI * 2;

// The octagonal radius: the largest distance along the eight face normals.
const ON = (x, z) => {
  const ax = Math.abs(x), az = Math.abs(z);
  return Math.max(ax, az, (ax + az) * Math.SQRT1_2);
};

const shaftHalf = (y) => SA0 + (SA1 - SA0) * clamp((y - P1) / (S1 - P1), 0, 1);

// A square with its corners chamfered: the obelisk's section.
function section(x, z, a) {
  const ax = Math.abs(x), az = Math.abs(z);
  return Math.max(Math.max(ax, az) - a, (ax + az) * Math.SQRT1_2 - a * 1.05);
}

// The face a point looks out of (0 front +z, 1 right +x, 2 back, 3 left) and
// its coordinate across that face.
function face(x, z) {
  if (Math.abs(z) >= Math.abs(x)) return z > 0 ? [0, x] : [2, -x];
  return x > 0 ? [1, -z] : [3, z];
}

// The distance to a face's glyphs, in the face's (u across, y up): a ring, a
// leaf, a sprout, from the foot up; each face starts the cycle one further on.
function glyph(u, y, f) {
  let best = 1;
  for (let i = 0; i < 3; i++) {
    const yc = 0.42 + i * 0.25 - i * i * 0.012;
    const s = 1 - 0.12 * i; // narrower up the shaft
    const v = (y - yc) / s, w = u / s;
    if (Math.abs(v) > 0.08 || Math.abs(w) > 0.08) continue;
    const k = (i + f) % 3;
    let d;
    if (k === 0) d = Math.abs(len2(w, v) - 0.04);
    else if (k === 1) {
      // A leaf: two arcs meeting at its tips, and its midrib.
      const r = 0.07, o = 0.045;
      const a = Math.abs(len2(Math.abs(w) + o, v) - r);
      d = Math.min(Math.max(a, Math.abs(v) - 0.055), Math.max(Math.abs(w), Math.abs(v) - 0.045));
    } else {
      // A sprout: a stem and two leaves curling out.
      d = Math.max(Math.abs(w), Math.abs(v + 0.01) - 0.05);
      const l = Math.abs(len2(Math.abs(w) - 0.035, v - 0.035) - 0.033);
      d = Math.min(d, Math.max(l, -(v - 0.035) - 0.002, -Math.abs(w) + 0.004));
    }
    best = Math.min(best, d * s);
  }
  return best;
}

// A rounded octagonal step: octagonal radius `a`, from y0 to y1, its edges
// rounded by e.
function step(r, y, a, y0, y1, e) {
  const qx = r - a + e, qy = Math.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + e;
  return len2(Math.max(qx, 0), Math.max(qy, 0)) + Math.min(Math.max(qx, qy), 0) - e;
}

function plinth(x, y, z) {
  const r = ON(x, z);
  // Rounded a little, as worn stone is.
  let low = step(r, y, 0.3, -0.05, P0, 0.014);
  let up = step(r, y, 0.235, P0 - 0.01, P1, 0.012);
  if (DET > 0) {
    const n = noise3(x * 28, y * 28, z * 28) * 0.0035;
    low += n;
    up += n;
  }
  U(low, PLINTH);
  // The inlay: a glowing groove round the upper step's middle.
  const groove = Math.abs(y - 0.122) - 0.011;
  if (DET > 0 && groove < 0 && up < 0.01) U(up + 0.005, RUNE);
  else U(up, PLINTH);
}

function shaft(x, y, z) {
  if (y < P1 - 0.02 || y > BOWL + 0.07 || len2(x, z) > 0.32) return;
  let d = Math.max(section(x, z, shaftHalf(y)), P1 - 0.01 - y, y - S1);
  let m = SHAFT;
  if (DET > 0 && d < 0.012) {
    const [f, u] = face(x, z);
    const g = glyph(u, y, f);
    if (g < 0.009) {
      d += 0.005 * (1 - smoothstep(0.005, 0.009, g));
      m = RUNE;
    }
    // Chisel marks and weather.
    d += noise3(x * 40, y * 12, z * 40) * 0.0018;
  }
  U(d, m);
  // The gold collar and the pyramidion.
  const collar = Math.max(section(x, z, SA1 + 0.014), Math.abs(y - S1 - 0.018) - 0.02) - 0.002;
  U(collar, GOLD);
  const w = 0.108 * clamp((TIP - y) / (TIP - S1 - 0.03), 0, 1);
  const pyr = Math.max((Math.max(Math.abs(x), Math.abs(z)) - w) * 0.86, S1 + 0.03 - y, y - CUT);
  U(pyr, GOLD);
  // The cradle: a short neck, a round bowl open at its top, a rolled rim
  // and four claws flaring up from it, between which the crest turns.
  const r = len2(x, z);
  if (y < CUT - 0.02) return;
  U(Math.max(r - 0.034, CUT - 0.01 - y, y - BOWL + 0.08) - 0.003, GOLD);
  const sph = Math.sqrt(r * r + (y - BOWL) * (y - BOWL));
  U(Math.max(Math.abs(sph - BR + 0.009) - 0.009, y - BOWL), GOLD);
  U(len2(r - BR + 0.004, y - BOWL - 0.002) - 0.012, GOLD);
  for (let k = 0; k < 4; k++) {
    const a = (k + 0.5) * (TAU / 4), c = Math.cos(a), s = Math.sin(a);
    U(capsule(x, y, z, c * (BR - 0.004), BOWL, s * (BR - 0.004), c * 0.13, BOWL + 0.04, s * 0.13, 0.0105), GOLD);
  }
}

// The ivy climbing the shaft's foot: a stem winding up two turns, leaves
// along it.
const IVY = [];
for (let i = 0; i <= 15; i++) {
  const s = i / 15;
  const a = 0.7 + s * 1.9 * TAU;
  const y = 0.15 + s * 0.66;
  const r = shaftHalf(y) * 1.16 + 0.008;
  IVY.push({ a, y, r, x: Math.sin(a) * r, z: Math.cos(a) * r, size: 1 - 0.45 * s, flip: hash2(i, 3) > 0.5 });
}

function ivy(x, y, z) {
  if (y < 0.12 || y > 0.9 || len2(x, z) > 0.27) return;
  for (let i = 0; i < IVY.length; i++) {
    const p = IVY[i];
    if (Math.abs(y - p.y) > 0.08) continue;
    if (i < IVY.length - 1) {
      const q = IVY[i + 1];
      U(capsule(x, y, z, p.x, p.y, p.z, q.x, q.y, q.z, 0.0065 * p.size + 0.002), STEM);
    }
    // The leaf lies on the stone, turned out from the stem.
    const c = Math.cos(p.a), s = Math.sin(p.a);
    const rad = s * x + c * z, tan = c * x - s * z;
    const t0 = Math.sin(p.a) * 0, side = p.flip ? 0.03 : -0.03;
    const lt = tan - (c * p.x - s * p.z) - side * p.size, ly = y - p.y - 0.012;
    const lr = rad - p.r - 0.004 + t0;
    U(ellipsoid(lr, ly, lt, 0.009, 0.026 * p.size, 0.03 * p.size), LEAF);
  }
}

function body(x, y, z) {
  acc.reset();
  if (y < P1 + 0.02) plinth(x, y, z);
  shaft(x, y, z);
  ivy(x, y, z);
  return acc.done();
}

// An octahedron stretched to (a, b, c): a crystal.
const crystalSdf = (x, y, z, a, b, c) => (Math.abs(x) / a + Math.abs(y) / b + Math.abs(z) / c - 1) * Math.min(a, b, c) * 0.58;

const CREST = 1.35; // the crest's size against PieceKit's crystal

function crest(px, py, pz) {
  acc.reset();
  const cy = PIVOT[1] / PS;
  const x = px / CREST, y = cy + (py - cy) / CREST, z = pz / CREST;
  // The bud, upright on the axis.
  U(crystalSdf(x, y - cy, z, 0.04, 0.095, 0.04), BUD);
  // Three leaves, tilted out.
  for (let k = 0; k < 3; k++) {
    const a = (k / 3) * TAU + 0.3;
    const c = Math.cos(a), s = Math.sin(a);
    const rad = s * x + c * z, tan = c * x - s * z;
    const tilt = 0.62, ct = Math.cos(tilt), st = Math.sin(tilt);
    const ry = y - cy + 0.02, rr = rad - 0.035;
    // Into the leaf's frame: up along the tilted axis.
    const up = ct * ry + st * rr, out = -st * ry + ct * rr;
    U(crystalSdf(out, up - 0.085, tan, 0.02, 0.11, 0.04), CRYSTAL);
  }
  return acc.done() * CREST;
}

// The parts' fields, in model units.
export function bodyPart(x, y, z) {
  const d = body(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export function crestPart(x, y, z) {
  const d = crest(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: bodyPart, min: [-0.66, -0.02, -0.66], max: [0.66, 3.22, 0.66] },
  Crest: { sdf: crestPart, min: [-0.5, 2.78, -0.5], max: [0.5, 3.72, 0.5] },
};

// One draw: the crest moves (red 1 in COLOR_0), the rest stands.
export function MESHES(p, { merged }) {
  return [merged('Body', [p.Body, p.Crest], [0, 1])];
}

export function occluder(part, x, y, z) {
  const m = mat;
  const d = Math.min(bodyPart(x, y, z), crestPart(x, y, z));
  mat = m;
  return d;
}

// ---------------------------------------------------------------- the paint

// The stone keeps its own pale colour in every realm (PieceKit's #D8CFC2);
// the glow is life's green, retinted to the school's colour in the game.
const PAL = {
  [PLINTH]: [hex('#E8DCCB'), hex('#B8A894'), hex('#5E4E66')],
  [SHAFT]: [hex('#F4ECDF'), hex('#D2C6B4'), hex('#6A5C74')],
  [RUNE]: [hex('#C8FFC0'), hex('#5CC46A'), hex('#2E8A4A')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [LEAF]: [hex('#9CE07A'), hex('#4E9E48'), hex('#1A4A34')],
  [STEM]: [hex('#6A6A3A'), hex('#46402A'), hex('#201A16')],
  [CRYSTAL]: [hex('#C0FFC4'), hex('#3ED06A'), hex('#17783E')],
  [BUD]: [hex('#E8FFD8'), hex('#6AE88A'), hex('#239A50')],
};

export const EMIT = { [RUNE]: 0.4, [CRYSTAL]: 0.42, [BUD]: 0.44, [GOLD]: 0.3 };

function plinthPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / PS, ky = y / PS, kz = z / PS;
  if (ny > 0.7) return lerp3(pal[1], pal[0], 0.55 + 0.25 * fbm3(kx * 9, 0, kz * 9, 3));
  return stoneFrom(pal, blocks(Math.atan2(kz, kx) * 0.3 + 3, ky + (ky > P0 ? 0.02 : 0), 0.13, P0, 2), 0.005);
}

function shaftPaint(m, x, y, z, nx, ny, nz, pal) {
  const kx = x / PS, ky = y / PS, kz = z / PS;
  const [f, u] = face(kx, kz);
  // Long courses of stone, a streak of weather down from the collar.
  const b = blocks(u + f * 0.4 + 2, ky - P1, 0.6, 0.27, 5 + f);
  let c = stoneFrom(pal, b, 0.004);
  const streak = smoothstep(0.55, 1.0, fbm3(u * 30, ky * 2.5, f * 3.1, 3) * 0.5 + 0.5) * smoothstep(0.5, 1.2, ky);
  c = lerp3(c, mul3(pal[1], 0.82), streak * 0.35);
  // Moss low on the shaft.
  const moss = smoothstep(0.55, 0.85, fbm3(kx * 14, ky * 10, kz * 14, 3) * 0.5 + 0.5) * (1 - smoothstep(0.25, 0.55, ky));
  return lerp3(c, hex('#6E9A4A'), moss * 0.6);
}

function runePaint(m, x, y, z, nx, ny, nz, pal) {
  return lerp3(pal[1], pal[0], 0.35);
}

function leafPaint(m, x, y, z, nx, ny, nz, pal) {
  const id = hash2(Math.floor(y * 40), Math.floor((x + z) * 30));
  return lerp3(pal[1], id > 0.5 ? pal[0] : pal[2], Math.abs(id - 0.5) * 0.5);
}

function crystalPaint(m, x, y, z, nx, ny, nz, pal) {
  // Brighter toward each leaf's tip and on its upper facets.
  const ky = y / PS - PIVOT[1] / PS;
  return lerp3(pal[1], pal[0], clamp(0.25 + ky * 3 + ny * 0.3, 0, 1));
}

const paintTable = painter({
  [PLINTH]: { pal: PAL[PLINTH], kind: FORM, pattern: plinthPaint },
  [SHAFT]: { pal: PAL[SHAFT], kind: FORM, pattern: shaftPaint },
  [RUNE]: { pal: PAL[RUNE], kind: GLOW, emit: EMIT[RUNE], pattern: runePaint },
  [GOLD]: { pal: PAL[GOLD], kind: METAL, emit: EMIT[GOLD] },
  [LEAF]: { pal: PAL[LEAF], kind: SOFT, pattern: leafPaint },
  [STEM]: { pal: PAL[STEM], kind: SOFT },
  [CRYSTAL]: { pal: PAL[CRYSTAL], kind: GLOW, emit: EMIT[CRYSTAL], pattern: crystalPaint },
  [BUD]: { pal: PAL[BUD], kind: GLOW, emit: EMIT[BUD], pattern: crystalPaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}

void MATTE;
