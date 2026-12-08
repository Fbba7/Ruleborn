// The lantern glare ward, sculpted (3D quality plan, task 5): the spirit
// school's ward of the slice. The stone ring of the wards (ward_ring.mjs),
// each stone carved with a glowing eye; at its edge a gnarled wooden crook,
// bent over at the top; and hung from the crook's hook, an iron-framed
// lantern whose panes glow, which swings in the game. Its light falls in a
// pale pool on the well's floor beneath it. Shapes in signed distance
// fields, paint through paint.mjs; exported by export_world.mjs
// (buildings.mjs).
//
// Built in metres at PieceKit.ward's measures (client/world/piece_kit.gd),
// times PS, as the coil ward is (ward_static_coil.mjs): the game scales it
// by 1 / PS.
//
// What reads at the play camera comes first: the pale stone ring against the
// ground, the bright lantern under its dark roof, the dark crook's curve
// against the stone. The eyes, the frame's bars and the wood's grain come
// after.

import { clamp, smoothstep, len2, len3, capsule, noise3, fbm3 } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator,
  FORM, METAL, GLOW, MATTE,
} from './paint.mjs';
import { ring, strokes, rbox, stonePaint, wellPaint, R0, STONE_PAL, WELL_PAL } from './ward_ring.mjs';

export const PS = 2;

export const STONE = 0, WELL = 1, RUNE = 2, WOOD = 3, IRON = 4, PANE = 5, ROOF = 6;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The measures (metres).
const SX = 0.14; // the crook's shaft, at the ring's edge
const SHAFT = 0.62; // where it starts to bend
const CX = 0.04, CR = 0.1; // the crook's bend: its centre's x, its radius
const BEND = 2.9; // how far round it bends (radians)
const HX = -0.06; // where the lantern hangs
const HOOK_Y = CR * Math.sin(BEND) + SHAFT - 0.008;
// The lantern, top to bottom.
const L_TOP = HOOK_Y - 0.038; // the roof's apex
const L_EAVE = L_TOP - 0.04; // the roof's eaves
const L_BOT = L_EAVE - 0.19; // the body's foot
const LH = 0.084; // the body's half width
// The lantern's pivot (model units): it swings about it, on the hook.
export const PIVOT = [HX * PS, HOOK_Y * PS, 0];

// The eye glyph on a stone's top: an almond and its pupil.
// Laid along the ring, where the stone's top is longest; the lids drawn thin
// (the ring carves within 0.011 of a glyph) and the pupil a round dot, so it
// never reads as the life school's leaf.
const LID = [[-0.068, 0], [-0.04, 0.024], [0, 0.034], [0.04, 0.024], [0.068, 0]];
const LID2 = LID.map(([a, b]) => [a, -b]);
const eye = (u, v) => Math.min(strokes(LID, v, u) + 0.0055, strokes(LID2, v, u) + 0.0055, len2(u, v) - 0.003);
const RING = { stone: STONE, well: WELL, rune: RUNE };

function crook(x, y, z) {
  if (y > SHAFT + CR + 0.06 || x > SX + 0.09 || x < HX - 0.06 || Math.abs(z) > 0.09) return;
  // The shaft, a little crooked, thicker at the foot, with a flared root.
  const lean = Math.sin(y * 9) * 0.006;
  const rr = 0.05 - 0.012 * clamp(y / SHAFT, 0, 1) + 0.02 * Math.max(0, 0.06 - y) / 0.06;
  let d = Math.max(len2(x - SX - lean, z) - rr, Math.max(-y, y - SHAFT - 0.01));
  // The bend: an arc over toward the lantern, narrowing to the hook.
  const px = x - CX, py = y - SHAFT;
  let a = Math.atan2(py, px);
  if (a < -0.4) a += Math.PI * 2;
  const ac = clamp(a, 0, BEND);
  const t = ac / BEND;
  const qx = Math.cos(ac) * CR, qy = Math.sin(ac) * CR;
  d = Math.min(d, len3(px - qx, py - qy, z) - (0.038 - 0.014 * t));
  // The hook's tip, turned down.
  const ex = CX + Math.cos(BEND) * CR, ey = SHAFT + Math.sin(BEND) * CR;
  d = Math.min(d, capsule(x, y, z, ex, ey, 0, HX, HOOK_Y - 0.004, 0, 0.014));
  // Knots, and the grain (carved in the bake).
  if (DET > 0) {
    d += noise3(x * 40, y * 12, z * 40) * 0.003;
    for (const ky of [0.21, 0.43]) d = Math.min(d, len3(x - SX - 0.026, y - ky, z + 0.012) - 0.017);
  }
  U(d, WOOD);
}

function lantern(x, y, z) {
  acc.reset();
  const lx = x - HX;
  if (Math.abs(lx) > 0.135 || Math.abs(z) > 0.135 || y > HOOK_Y + 0.03 || y < L_BOT - 0.06) return acc.done();
  const yc = (L_EAVE + L_BOT) / 2, hy = (L_EAVE - L_BOT) / 2;
  // The handle: a ring across the swing, through the hook.
  const hr = len2(y - (L_TOP + 0.016), z);
  U(len2(hr - 0.018, lx) - 0.0055, IRON);
  // The roof: a four-sided cap, its eaves overhanging, a knob on top.
  const ax = Math.abs(lx), az = Math.abs(z);
  const k = clamp((y - L_EAVE) / (L_TOP - L_EAVE), 0, 1);
  const rw = (LH + 0.016) * (1 - k) + 0.012;
  const roof = Math.max(Math.max(ax, az) - rw, Math.max(L_EAVE - 0.008 - y, y - L_TOP));
  U(roof - 0.003, ROOF);
  U(len3(lx, y - L_TOP, z) - 0.014, ROOF);
  // The body: the glowing panes, inset in an iron frame.
  U(rbox(lx, y - yc, z, LH - 0.006, hy, LH - 0.006, 0.006), PANE);
  // The frame: corner posts, bands at top and foot, a cross bar in each pane.
  const post = len2(ax - LH + 0.004, az - LH + 0.004) - 0.011;
  U(Math.max(post, Math.abs(y - yc) - hy - 0.004), IRON);
  const band = (yy, h) => rbox(lx, y - yy, z, LH + 0.004, h, LH + 0.004, 0.004);
  U(Math.min(band(L_EAVE - 0.006, 0.01), band(L_BOT + 0.004, 0.012)), IRON);
  if (Math.abs(y - yc) < hy) {
    const bar = Math.min(Math.max(Math.abs(y - yc) - 0.005, Math.max(ax, az) - LH - 0.002), Math.max(Math.min(ax, az) - 0.005, Math.max(ax, az) - LH - 0.002));
    U(bar, IRON);
  }
  // The foot: a drip point below.
  U(capsule(lx, y, z, 0, L_BOT - 0.004, 0, 0, L_BOT - 0.04, 0, 0.012 * clamp((y - L_BOT + 0.045) / 0.04, 0.2, 1)), IRON);
  return acc.done();
}

function body(x, y, z) {
  acc.reset();
  ring(U, x, y, z, DET, RING, eye);
  crook(x, y, z);
  return acc.done();
}

// The parts' fields, in model units.
export function bodyPart(x, y, z) {
  const d = body(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export function lanternPart(x, y, z) {
  const d = lantern(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: bodyPart, min: [-0.9, -0.02, -0.9], max: [0.9, 1.52, 0.9] },
  Lantern: { sdf: lanternPart, min: [-0.42, 0.58, -0.3], max: [0.18, 1.36, 0.3] },
};

// One draw: the lantern moves (red 1 in COLOR_0), the rest stands.
export function MESHES(p, { merged }) {
  return [merged('Body', [p.Body, p.Lantern], [0, 1])];
}

export function occluder(part, x, y, z) {
  const m = mat;
  const d = Math.min(bodyPart(x, y, z), lanternPart(x, y, z));
  mat = m;
  return d;
}

// ---------------------------------------------------------------- the paint

// The stone and the wood keep their own colours; the eyes and the panes glow
// in the spirit school's colour (GLOW_REF), retinted to the ward's in the
// game.
export const GLOW_REF = '#E05CB4';
const PAL = {
  [STONE]: STONE_PAL,
  [WELL]: WELL_PAL,
  [RUNE]: [hex('#FFD8F0'), hex(GLOW_REF), hex('#9C3380')],
  [WOOD]: [hex('#A07850'), hex('#5E3E2A'), hex('#2A1A14')],
  [IRON]: [hex('#9A96AA'), hex('#4A4658'), hex('#1E1A26')],
  [PANE]: [hex('#FFF6E8'), hex('#F4A8D8'), hex(GLOW_REF)],
  [ROOF]: [hex('#6E6680'), hex('#38324A'), hex('#18141F')],
};

// The panes are the flame's own light, pale at the core: past 0.55, kept as
// painted, not retinted.
export const EMIT = { [RUNE]: 0.4, [PANE]: 0.62 };

function woodPaint(m, x, y, z, nx, ny, nz, pal) {
  // Darker in the grain's furrows, lighter on the bend's worn top.
  const g = noise3(x * 30, y * 5, z * 30) * 0.5 + 0.5;
  const c = lerp3(pal[1], pal[2], smoothstep(0.55, 0.85, g) * 0.6);
  return lerp3(c, pal[0], clamp(ny, 0, 1) * 0.3);
}

function ironPaint(m, x, y, z, nx, ny, nz, pal) {
  const n = fbm3(x * 9, y * 9, z * 9, 3);
  return lerp3(pal[1], hex('#5E4A44'), smoothstep(0.2, 0.7, n) * 0.3); // a little rust
}

function panePaint(m, x, y, z, nx, ny, nz, pal) {
  // A pale core in each pane's middle, the flame behind it, the school's
  // colour toward the frame.
  const ky = y / PS - (L_EAVE + L_BOT) / 2;
  const kx = x / PS - HX, kz = z / PS;
  const side = Math.abs(nx) > Math.abs(nz) ? kz : kx;
  const core = 1 - clamp(len2(side / LH, ky / 0.095 + 0.15), 0, 1);
  return lerp3(lerp3(pal[2], pal[1], smoothstep(0.0, 0.35, core)), pal[0], smoothstep(0.35, 0.85, core));
}

function wellPool(m, x, y, z, nx, ny, nz, pal) {
  // The lantern's light, a pale pool on the floor beneath it.
  const base = wellPaint(PS, x, y, z, nx, ny, nz, pal);
  const r = len2(x / PS - HX, z / PS);
  return lerp3(base, hex('#C89AB8'), (1 - smoothstep(0.03, R0, r)) * 0.75);
}

const paintTable = painter({
  [STONE]: { pal: PAL[STONE], kind: FORM, pattern: (m, x, y, z, nx, ny, nz, pal) => stonePaint(PS, x, y, z, nx, ny, nz, pal) },
  [WELL]: { pal: PAL[WELL], kind: MATTE, pattern: wellPool },
  [RUNE]: { pal: PAL[RUNE], kind: GLOW, emit: EMIT[RUNE] },
  [WOOD]: { pal: PAL[WOOD], kind: FORM, pattern: woodPaint },
  [IRON]: { pal: PAL[IRON], kind: METAL, pattern: ironPaint },
  [ROOF]: { pal: PAL[ROOF], kind: METAL, pattern: ironPaint },
  [PANE]: { pal: PAL[PANE], kind: GLOW, emit: EMIT[PANE], pattern: panePaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}
