// The lantern glare ward, sculpted (3D quality plan, task 5; remade as a
// lamp post by D39, the owner on R7: "the lamp posts are weird"): the
// spirit school's ward of the slice. The stone ring of the wards
// (ward_ring.mjs), each stone carved with a glowing eye; in its well a
// chunky two-step stone plinth carrying a square oak post, banded in iron,
// capped and crowned with a gold finial; from the post an iron bracket and
// brace, and hung from the bracket's hook a big iron-framed lantern whose
// panes glow, its roof knob gold, which swings in the game. Its light falls
// in a pale pool on the well's floor beneath it. Shapes in signed distance
// fields, paint through paint.mjs; exported by export_world.mjs
// (buildings.mjs).
//
// Built in metres at PieceKit.ward's measures (client/world/piece_kit.gd),
// times PS, as the coil ward is (ward_static_coil.mjs): the game scales it
// by 1 / PS.
//
// What reads at the play camera comes first: the pale stone ring and plinth
// against the ground, the big bright lantern under its dark roof, the dark
// post and bracket against the stone, the one gold accent (the finial and
// the lantern's knob). The eyes, the frame's bars, the bands and the wood's
// grain come after.

import { clamp, smoothstep, len2, len3, capsule, noise3, fbm3 } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator, blocks, stoneFrom,
  FORM, METAL, GLOW, MATTE,
} from './paint.mjs';
import { ring, strokes, rbox, stonePaint, wellPaint, R0, STONE_PAL, WELL_PAL } from './ward_ring.mjs';

export const PS = 2;

export const STONE = 0, WELL = 1, RUNE = 2, WOOD = 3, IRON = 4, PANE = 5, ROOF = 6, BASE = 7, GOLD = 8;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;

// The measures (metres).
const PX = 0.09; // the post's axis, in the well
const B0 = 0.07, B1 = 0.15; // the plinth's steps' tops
const BA0 = 0.112, BA1 = 0.094; // their octagonal half widths
const POST = 0.62; // the post's top, under its cap
const PA = 0.042; // the post's half width
const ARM = 0.585; // the bracket's height
const HX = -0.1; // where the lantern hangs
const HOOK_Y = ARM - 0.025;
// The lantern, top to bottom.
const L_TOP = HOOK_Y - 0.035; // the roof's apex
const L_EAVE = L_TOP - 0.055; // the roof's eaves
const L_BOT = L_EAVE - 0.2; // the body's foot
const LH = 0.098; // the body's half width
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

// The octagonal radius: the largest distance along the eight face normals.
const ON = (x, z) => {
  const ax = Math.abs(x), az = Math.abs(z);
  return Math.max(ax, az, (ax + az) * Math.SQRT1_2);
};

// A square with its corners chamfered: the post's section.
function section(x, z, a) {
  const ax = Math.abs(x), az = Math.abs(z);
  return Math.max(Math.max(ax, az) - a, (ax + az) * Math.SQRT1_2 - a * 1.1);
}

function post(x, y, z) {
  const px = x - PX;
  if (y > 0.76 || px > 0.14 || px < HX - PX - 0.04 || Math.abs(z) > 0.14) return;
  // The plinth: two octagonal steps of stone, bevelled, the upper set in.
  const o = ON(px, z);
  const step = (yb, yt, a) => {
    const dx = o - a, dy = Math.max(yb - y, y - yt);
    return Math.min(Math.max(dx, dy), 0) + len2(Math.max(dx + 0.012, 0), Math.max(dy + 0.012, 0)) - 0.012;
  };
  let d = Math.min(step(0.0, B0, BA0), step(B0 - 0.01, B1, BA1));
  if (DET > 0) d += noise3(x * 34, y * 34, z * 34) * 0.0025;
  U(d, BASE);
  // The post: square oak, chamfered, a little narrower at its top.
  const pa = PA - 0.005 * clamp((y - B1) / (POST - B1), 0, 1);
  let w = Math.max(section(px, z, pa), Math.max(B1 - 0.01 - y, y - POST));
  if (DET > 0) w += noise3(px * 60, y * 9, z * 60) * 0.002;
  U(w, WOOD);
  // Iron bands round the post's foot and under its bracket.
  for (const [by, bh] of [[B1 + 0.03, 0.013], [ARM - 0.055, 0.011]]) {
    U(Math.max(section(px, z, PA + 0.006), Math.abs(y - by) - bh) - 0.002, IRON);
  }
  // The cap: an iron block, a low pyramid, the gold finial on top.
  U(Math.max(section(px, z, PA + 0.012), Math.abs(y - POST - 0.014) - 0.016) - 0.003, IRON);
  const k = clamp((y - POST - 0.03) / 0.04, 0, 1);
  U(Math.max(section(px, z, (PA + 0.004) * (1 - k) + 0.006), Math.max(POST + 0.028 - y, y - POST - 0.07)), IRON);
  U(len3(px, y - POST - 0.09, z) - 0.027, GOLD);
  // The bracket: a flat iron arm out to the lantern, a curl at its end, a
  // brace beneath it, and the hook down to the lantern's handle.
  U(rbox(x - (PX + HX - 0.02) / 2, y - ARM, z, (PX - HX + 0.02) / 2, 0.011, 0.009, 0.004), IRON);
  U(len2(len2(x - HX + 0.026, y - ARM - 0.018) - 0.016, z) - 0.006, IRON);
  U(capsule(x, y, z, PX - PA, ARM - 0.12, 0, PX - 0.12, ARM - 0.006, 0, 0.0085), IRON);
  U(capsule(x, y, z, HX, ARM, 0, HX, HOOK_Y, 0, 0.008), IRON);
}

function lantern(x, y, z) {
  acc.reset();
  const lx = x - HX;
  if (Math.abs(lx) > 0.16 || Math.abs(z) > 0.16 || y > HOOK_Y + 0.03 || y < L_BOT - 0.06) return acc.done();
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
  U(len3(lx, y - L_TOP, z) - 0.016, GOLD);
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
  post(x, y, z);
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
  Lantern: { sdf: lanternPart, min: [-0.5, 0.36, -0.34], max: [0.18, 1.2, 0.34] },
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
  [BASE]: [hex('#EAE0D0'), hex('#B8AA96'), hex('#5E5068')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
};

// The panes are the flame's own light, pale at the core: past 0.55, kept as
// painted, not retinted.
export const EMIT = { [RUNE]: 0.4, [PANE]: 0.62, [GOLD]: 0.3 };

function woodPaint(m, x, y, z, nx, ny, nz, pal) {
  // Darker in the grain's furrows, lighter on the bend's worn top.
  const g = noise3(x * 30, y * 5, z * 30) * 0.5 + 0.5;
  const c = lerp3(pal[1], pal[2], smoothstep(0.55, 0.85, g) * 0.6);
  return lerp3(c, pal[0], clamp(ny, 0, 1) * 0.3);
}

function basePaint(m, x, y, z, nx, ny, nz, pal) {
  // Pale worn tops, the steps' sides cut in blocks with dark joints, moss
  // at the foot.
  const kx = x / PS - PX, ky = y / PS, kz = z / PS;
  if (ny > 0.7) return lerp3(pal[1], pal[0], 0.55 + 0.3 * fbm3(kx * 14, 0, kz * 14, 3));
  let c = stoneFrom(pal, blocks(Math.atan2(kz, kx) * 0.12 + 3, ky + (ky > B0 ? 0.02 : 0), 0.06, B0, 2), 0.004);
  const moss = smoothstep(0.55, 0.85, fbm3(kx * 18, ky * 14, kz * 18, 3) * 0.5 + 0.5) * (1 - smoothstep(0.02, 0.06, ky));
  return lerp3(c, hex('#6E9A4A'), moss * 0.55);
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
  [BASE]: { pal: PAL[BASE], kind: FORM, pattern: basePaint },
  [GOLD]: { pal: PAL[GOLD], kind: METAL, emit: EMIT[GOLD] },
  [ROOF]: { pal: PAL[ROOF], kind: METAL, pattern: ironPaint },
  [PANE]: { pal: PAL[PANE], kind: GLOW, emit: EMIT[PANE], pattern: panePaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}
