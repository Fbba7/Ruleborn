// The static coil ward, sculpted (3D quality plan, task 5): the energy
// school's ward of the slice. A ring of eight cut stones set round a dark
// well, each stone carved with a glowing lightning glyph; in the middle an
// iron post on a riveted foot, wound with a copper coil, crowned by three
// copper prongs; and cradled above them, floating, a glowing orb, which bobs
// in the game. Shapes in signed distance fields, paint through paint.mjs;
// exported by export_world.mjs (buildings.mjs).
//
// Built in metres at PieceKit.ward's measures (client/world/piece_kit.gd),
// times PS, as the pylon is (pylon_life.mjs): the game scales it by 1 / PS.
//
// What reads at the play camera comes first: the pale stone ring against the
// ground, the bright orb, the copper coil's bands on the dark post. The
// glyphs, the rivets and the patina come after.

import { clamp, smoothstep, len2, len3, capsule, noise3, fbm3, hash2 } from './sdf.mjs';
import {
  hex, lerp3, mul3, painter, accumulator,
  FORM, METAL, GLOW, MATTE,
} from './paint.mjs';
import { ring, strokes, stonePaint, wellPaint, STONE_PAL, WELL_PAL } from './ward_ring.mjs';

export const PS = 2;

export const STONE = 0, WELL = 1, RUNE = 2, IRON = 3, COPPER = 4, ORB = 5;

let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;

const acc = accumulator();
const U = acc.u;
const TAU = Math.PI * 2;

// The measures (metres).
const POST = 0.56; // the post's top
const ORB_Y = 0.685, ORB_R = 0.084;
// The orb's pivot (model units): it bobs about it.
export const PIVOT = [0, ORB_Y * PS, 0];

// The lightning glyph on a stone's top: a zigzag of three strokes.
const BOLT = [[-0.05, -0.012], [-0.012, 0.016], [0.004, -0.008], [0.05, 0.018]];
const RING = { stone: STONE, well: WELL, rune: RUNE };
const bolt = (u, v) => strokes(BOLT, u, v);

// The copper coil: a helix round the post, narrowing as it climbs.
const C0 = 0.13, PITCH = 0.068, TURNS = 4.6, TUBE = 0.021;
const coilR = (t) => 0.122 - 0.01 * t;
function coil(x, y, z) {
  if (y < C0 - 0.05 || y > C0 + PITCH * TURNS + 0.05) return 1;
  const r = len2(x, z);
  if (Math.abs(r - 0.11) > 0.07) return 1;
  const th = (Math.atan2(z, x) + TAU) % TAU / TAU;
  const k0 = Math.round((y - C0) / PITCH - th);
  let best = 1;
  for (let k = k0 - 1; k <= k0 + 1; k++) {
    let t = k + th;
    let d;
    if (t < 0 || t > TURNS) {
      // Past the coil's ends: the distance to the end itself.
      t = clamp(t, 0, TURNS);
      const a = t * TAU, R = coilR(t);
      d = len3(x - Math.cos(a) * R, y - (C0 + PITCH * t), z - Math.sin(a) * R) - TUBE;
    } else {
      const yh = C0 + PITCH * t;
      d = len2(r - coilR(t), (y - yh) * 0.97) - TUBE;
    }
    best = Math.min(best, d);
  }
  return best;
}

function post(x, y, z) {
  const r = len2(x, z);
  if (r > 0.16 || y > POST + 0.05) return;
  // The foot: a riveted iron drum, stepped.
  const foot = Math.max(r - 0.1, Math.abs(y - 0.035) - 0.04) ;
  const step = Math.max(r - 0.075, Math.abs(y - 0.085) - 0.015);
  // The post, tapering, with a collar where the prongs leave it.
  const pr = 0.052 - 0.012 * clamp(y / POST, 0, 1);
  const shaft = Math.max(r - pr, Math.abs(y - POST / 2) - POST / 2);
  const collar = Math.max(r - 0.062, Math.abs(y - (POST - 0.02)) - 0.018);
  U(Math.min(foot, step, shaft, collar) - 0.004, IRON);
  // Rivets round the foot (carved in the bake).
  if (DET > 0 && y > 0.04 && y < 0.07) {
    const a = Math.atan2(z, x);
    const q = Math.round(a / (TAU / 10)) * (TAU / 10);
    U(len3(x - Math.cos(q) * 0.1, y - 0.055, z - Math.sin(q) * 0.1) - 0.011, IRON);
  }
}

function crown(x, y, z) {
  if (y < POST - 0.06 || y > ORB_Y + 0.02 || len2(x, z) > 0.13) return;
  // Three prongs, curving out from the collar to hold the orb.
  for (let k = 0; k < 3; k++) {
    const a = (k / 3) * TAU + 0.5;
    const c = Math.cos(a), s = Math.sin(a);
    const mx = c * 0.07, mz = s * 0.07, tx = c * 0.082, tz = s * 0.082;
    const d1 = capsule(x, y, z, c * 0.035, POST - 0.03, s * 0.035, mx, POST + 0.02, mz, 0.015);
    const d2 = capsule(x, y, z, mx, POST + 0.02, mz, tx, POST + 0.085, tz, 0.012);
    U(Math.min(d1, d2), COPPER);
  }
}

function body(x, y, z) {
  acc.reset();
  ring(U, x, y, z, DET, RING, bolt);
  post(x, y, z);
  const d = coil(x, y, z);
  if (d < 1) U(d, COPPER);
  crown(x, y, z);
  return acc.done();
}

function orb(x, y, z) {
  acc.reset();
  // A little flattened, with a faint ripple: charged, not glass.
  let d = len3(x, (y - ORB_Y) * 1.04, z) - ORB_R;
  if (DET > 0) d += noise3(x * 60, y * 60, z * 60) * 0.0015;
  U(d, ORB);
  return acc.done();
}

// The parts' fields, in model units.
export function bodyPart(x, y, z) {
  const d = body(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export function orbPart(x, y, z) {
  const d = orb(x / PS, y / PS, z / PS) * PS;
  mat = acc.mat;
  return d;
}

export const PARTS = {
  Body: { sdf: bodyPart, min: [-0.9, -0.02, -0.9], max: [0.9, 1.38, 0.9] },
  Orb: { sdf: orbPart, min: [-0.22, 1.12, -0.22], max: [0.22, 1.6, 0.22] },
};

// One draw: the orb moves (red 1 in COLOR_0), the rest stands.
export function MESHES(p, { merged }) {
  return [merged('Body', [p.Body, p.Orb], [0, 1])];
}

export function occluder(part, x, y, z) {
  const m = mat;
  const d = Math.min(bodyPart(x, y, z), orbPart(x, y, z));
  mat = m;
  return d;
}

// ---------------------------------------------------------------- the paint

// The stone keeps its own pale colour; the glyphs and the orb glow in the
// energy school's colour (GLOW_REF), retinted to the ward's in the game.
export const GLOW_REF = '#F2C640';
const PAL = {
  [STONE]: STONE_PAL,
  [WELL]: WELL_PAL,
  [RUNE]: [hex('#FFF2B0'), hex(GLOW_REF), hex('#A8741E')],
  [IRON]: [hex('#A4A2B4'), hex('#545066'), hex('#221E2C')],
  [COPPER]: [hex('#FFCDA0'), hex('#C87A4A'), hex('#62301E')],
  [ORB]: [hex('#FFFBE4'), hex(GLOW_REF), hex('#C88A24')],
};

export const EMIT = { [RUNE]: 0.4, [ORB]: 0.44 };

function ironPaint(m, x, y, z, nx, ny, nz, pal) {
  const n = fbm3(x * 9, y * 9, z * 9, 3);
  return lerp3(pal[1], hex('#6A4A3E'), smoothstep(0.2, 0.7, n) * 0.35); // a little rust
}

function copperPaint(m, x, y, z, nx, ny, nz, pal) {
  // Bright where the coil faces out and up; green patina in its crevices.
  const n = fbm3(x * 14, y * 14, z * 14, 3) * 0.5 + 0.5;
  const patina = smoothstep(0.6, 0.85, n) * (1 - clamp(ny, 0, 1) * 0.6);
  return lerp3(lerp3(pal[1], pal[0], 0.25), hex('#5FA894'), patina * 0.6);
}

function orbPaint(m, x, y, z, nx, ny, nz, pal) {
  // A pale core toward the top and the viewer, the school's colour round it,
  // and bright filaments crossing it.
  const ky = y / PS - ORB_Y;
  const core = clamp(0.5 + ky * 7 + ny * 0.3, 0, 1);
  const fil = 1 - smoothstep(0.0, 0.12, Math.abs(noise3(x * 18, y * 18, z * 18)));
  return lerp3(lerp3(pal[1], pal[0], core), pal[0], fil * 0.6);
}

const paintTable = painter({
  [STONE]: { pal: PAL[STONE], kind: FORM, pattern: (m, x, y, z, nx, ny, nz, pal) => stonePaint(PS, x, y, z, nx, ny, nz, pal) },
  [WELL]: { pal: PAL[WELL], kind: MATTE, pattern: (m, x, y, z, nx, ny, nz, pal) => wellPaint(PS, x, y, z, nx, ny, nz, pal) },
  [RUNE]: { pal: PAL[RUNE], kind: GLOW, emit: EMIT[RUNE] },
  [IRON]: { pal: PAL[IRON], kind: METAL, pattern: ironPaint },
  [COPPER]: { pal: PAL[COPPER], kind: METAL, pattern: copperPaint },
  [ORB]: { pal: PAL[ORB], kind: GLOW, emit: EMIT[ORB], pattern: orbPaint },
}, { turns: true });

export function paint(m, x, y, z, nx, ny, nz, ao, cx) {
  return paintTable(m, x, y, z, nx, ny, nz, ao, cx);
}
