// The Vault, sculpted in code (3D quality plan, task H): a strongbox of
// dressed stone on a stepped square plinth, girt in brass, its iron door
// wheel-locked, its dome scaled in the realm's roof colour, ribbed and
// crowned in gold, on a foot of rough rock. Two braziers burn before it.
// When open the dome swings back on its hinge and shows the hoard.
//
// Units are the game's world units (one tile is about 1.84 wide here); the
// foot is at y = 0 and the door faces +z.
//
// The objective is the realm's largest building (plan section 12, D20): its
// rock foot and plinth keep to its tile, and everything above the plinth
// is grown. The drum, its door and the hoard are carved in a smaller space
// and drawn KY_DRUM times taller about the plinth's top, KX_DRUM times wider
// at its foot and flaring to KX_DRUM_TOP times at its top, so the base keeps
// to the tile and the bulk is high; the lid KX_LID times wider and KY_LID
// times taller about the drum's new top. The dome's rim reaches a little past
// the drum, as a cornice.
//
// Each part is a signed distance function of (x, y, z) in the vault's space.
// It returns the distance and leaves the material id of the nearest surface
// in `mat`. The paint function turns a material and a surface point into a
// hand-painted colour, with its light baked in.

import {
  clamp, mix, smoothstep, len2, len3, smin, smax, sphere, roundBox, cylY, cylZ, torusY, torusZ,
  ellipsoid, capsule, octPrism, star5, hash2, hash3, fbm3, noise3, voronoi2,
} from './sdf.mjs';

export const PAD = 0, PLINTH = 1, STONE = 2, BRASS = 3, GOLD = 4, IRON = 5, ROOF = 6, GEM = 7, FIRE = 8,
  DARK = 9, COINS = 10, COALS = 11, BOULDER = 12;

// The growth above the plinth (D20): the carving space's DRUM_Y1 is drawn
// at TOP, the lid's foot.
export const KX_DRUM = 1.55, KX_DRUM_TOP = 2.09, KY_DRUM = 3.0, KX_LID = 1.88, KY_LID = 1.92;
// The drum keeps KX_DRUM up to its foot's top (D20: the foot on its tile),
// grows behind the skirt to KX_SKIRT by the skirt's ledge, then to
// KX_DRUM_TOP a little above it, so it stands as an upright tower nearly as
// wide as the dome it carries (M121; 3D1-WM1-vault: the dome at most about
// 1.15 times the drum seen at play).
const KX_SKIRT = 1.95, FOOT_Y = 0.25, LEDGE_Y = 0.5, MID_Y = 0.85;
const Y0 = 0.185;
export const TOP = Y0 + (0.75 - Y0) * KY_DRUM;
export const PIVOT = [0, TOP, -0.6 * KX_LID];
export const OPEN_ANGLE = -1.95;

// The vault's two looks on one atlas: shut, and open (the lid turned back on
// its hinge, the hoard in the drum). The drum's block courses are left out
// at MID, where the drum's own stone stands in for them. The shut look ends
// with the parts the open look begins with, so the file stores them once
// (glb.mjs; D41's 0.40 MiB).
export function MESHES(p, { merged, turned }) {
  return [
    merged('Shut', [p.Lid, p.Footing, p.Rocks, p.Course, p.Base, p.Sconce, p.Drum, p.Door].filter(Boolean)),
    merged('Open', [p.Footing, p.Rocks, p.Course, p.Base, p.Sconce, p.Drum, p.Door, turned(p.Lid, PIVOT, OPEN_ANGLE), p.Hoard].filter(Boolean)),
  ];
}

const TAU = Math.PI * 2;

// The nearest-surface accumulator shared by the parts.
let D = 1e9;
let M = 0;
// Distances measured in a grown part's carving space are multiplied by its
// smaller growth, so the field never overstates its distance.
let SCL = 1;

// How much of the fine carving (joints, chips, wear) the field carries: 1 for
// the bake, which paints it into the relief map, 0 for the mesher, so the
// game mesh keeps the forms and the decimator is not held by every groove.
let DET = 1;
export function setDetail(v) {
  DET = v;
}
export let mat = 0;
function U(d, m) {
  d *= SCL;
  if (d < D) {
    D = d;
    M = m;
  }
}

// ---------------------------------------------------------------- the base

const DRUM_R = 0.56, DRUM_Y0 = 0.17, DRUM_Y1 = 0.75;
const DOOR_Y = 0.455, DOOR_R = 0.2;
const CAV_R = 0.47, CAV_Y = 0.54;

// Where a face's relief fades out: the back of the vault, which the heist
// camera never sees, keeps its forms plain, so the triangles go to the front.
function frontFade(z) {
  return smoothstep(-0.75, -0.6, z);
}

// The foot (D40: the footing is modelled, not painted). The vault stands on
// a skirt of rough rock that grows out of its own tile, battered and split
// into boulders by deep crevices, and on it a dressed course of big bevelled
// blocks, stepped in, under the drum's battered skirt. Everything outside
// the tile is the ground's (GR1-relief): the rock meets the ground at y = 0
// along a rounded square ROCK_H from the centre, its corners ROCK_K round,
// so the ground rises to that edge with no gap (WM1.md, the seam).
export const ROCK_H = 0.925, ROCK_K = 0.09;
const ROCK_BATTER = 0.3, ROCK_TOP = 0.1;
// Which boulder a point of the rock is in, and how far (in metres) it is
// from the crevice round it: tall cells round the foot, so the crevices
// run up the face, about eight across each side.
function rockCell(x, y, z) {
  const v = voronoi2(Math.atan2(x, z) * (0.95 / 0.15) + 3.1, y / 0.6 + 1.7, 0.85);
  return { e: v.edge * 0.15, id: v.id };
}
function rockSdf(x, y, z) {
  const a = Math.atan2(x, z);
  // The foot's outline wanders in and out along each face (M138 item 3: not
  // a straight slab), its mean a little inside ROCK_H so no boulder passes the tile's 0.95.
  const wob = 0.042 * noise3(Math.cos(a) * 2.5, Math.sin(a) * 2.5, 4.2) + 0.02 * noise3(Math.cos(a) * 6.5, Math.sin(a) * 6.5, 1.3)
    + 0.014 * noise3(Math.cos(a) * 12, Math.sin(a) * 12, 7.7) - 0.011;
  const h = ROCK_H + wob - ROCK_BATTER * Math.max(y, 0);
  const qx = Math.abs(x) - (h - ROCK_K), qz = Math.abs(z) - (h - ROCK_K);
  // The batter's slope makes the side's field a little long; 0.95 keeps it honest.
  const side = (len2(Math.max(qx, 0), Math.max(qz, 0)) + Math.min(Math.max(qx, qz), 0) - ROCK_K) * 0.95;
  let d = smax(side, y - ROCK_TOP, 0.02);
  if (d > 0.04) return Math.max(d, -y);
  const c = rockCell(x, y, z);
  // Deep crevices between the boulders (modelled, at a depth the play
  // camera's light catches), each boulder a little proud or sunk.
  d += frontFade(z) * (0.026 * (1 - smoothstep(0.0, 0.022, c.e)) + (c.id - 0.5) * 0.03);
  d += DET * 0.004 * noise3(x * 28, y * 28, z * 28);
  return Math.max(d, -y);
}

// Joints cut radially every `step` radians from `start`, as an arc distance.
function radialJoint(x, z, step, start) {
  const a = Math.atan2(x, z) - start;
  const k = a / step;
  const f = Math.abs(k - Math.round(k)) * step;
  return f * len2(x, z);
}

// The dressed course on the rock (3D1-WM1-vault, line 7: a chunky, bevelled,
// stepped plinth with modelled blocks): one square course of big blocks,
// COURSE_BLOCK long, a corner block wrapping each corner. Its foot sinks into
// the rock, so their seam is solid.
const COURSE_H = 0.86, COURSE_Y0 = 0.06, COURSE_Y1 = 0.2, COURSE_BLOCK = 0.34;
// Which of the course's blocks a point is in and how far it is from its
// nearest joint (metres).
function courseBlock(x, z) {
  const ax = Math.abs(x), az = Math.abs(z);
  const t = ax > az ? z * Math.sign(x) : -x * Math.sign(z);
  if (Math.abs(t) > 1.5 * COURSE_BLOCK) {
    // A corner block: from the last joint round the corner.
    return { e: Math.abs(t) - 1.5 * COURSE_BLOCK, id: hash2((x > 0 ? 1 : 0) + (z > 0 ? 2 : 0) + 31, 5), corner: true };
  }
  const face = ax > az ? (x > 0 ? 0 : 2) : (z > 0 ? 1 : 3);
  const u = t / COURSE_BLOCK + 0.5;
  const fu = u - Math.floor(u);
  return { e: Math.min(fu, 1 - fu) * COURSE_BLOCK, id: hash2(Math.floor(u) + face * 17 + 135, 2) };
}
// Each block's set: proud or sunk by up to COURSE_SET, and leaning in or
// out by up to COURSE_LEAN at its top, so the course's face is broken, not
// a straight slab (M138 item 3). The corner blocks stand proud, holding
// the corners. The field (for the paint) and the mesh share it.
const COURSE_SET = 0.028, COURSE_LEAN = 0.008, COURSE_JOINT = 0.028;
function courseSet(b) {
  if (b.corner) return { set: 0.01, lean: 0 };
  return { set: (b.id - 0.5) * 2 * COURSE_SET, lean: (hash2(b.id * 97 + 5, 11) - 0.5) * 2 * COURSE_LEAN };
}
function courseSdf(x, y, z) {
  const hy = (COURSE_Y1 - COURSE_Y0) / 2;
  let d = roundBox(x, y - COURSE_Y0 - hy, z, COURSE_H, hy, COURSE_H, 0.016);
  if (d > 0.04) return d;
  const b = courseBlock(x, z);
  const { set, lean } = courseSet(b);
  // V-cut joints, each block its own set and lean, then chips knocked out
  // of the faces and arrises.
  d += frontFade(z) * (COURSE_JOINT * (1 - smoothstep(0.0, 0.03, b.e)) - set - lean * (y - (COURSE_Y0 + hy)) / hy);
  d += 0.006 * smoothstep(0.35, 0.75, noise3(x * 11 + 3, y * 11, z * 11 - 2));
  d += DET * 0.003 * noise3(x * 30, y * 30, z * 30);
  return d;
}

// The course as an explicit mesh (M138, lines 3 and 7): a field's
// decimation traded its joints and corners for the rock's broken outline,
// so its blocks are laid by hand. A strip runs round the square: its foot
// sunk in the rock, its face, a bevel to the tread, and the tread back
// under the skirt (to an octagon inside the skirt's). Each joint is a V
// cut into the face and the tread's edge; each block stands at its own set
// and lean; the corner blocks wrap their corners. The back, which the
// camera never sees, is plain (frontFade). `low` is MID's: the plain ring.
const COURSE_FOOT = 0.04, COURSE_BEV = 0.03, COURSE_TREAD_IN = 0.74;
const FACES = [[1, 0], [0, 1], [-1, 0], [0, -1]];
// A point t along face k (the layout of courseBlock), as (x, z).
const onFace = (k, t, h) => {
  const [nx, nz] = FACES[k];
  return [nx * h - nz * t, nz * h + nx * t];
};
function courseMesh(low = false) {
  const H = COURSE_H, hy = (COURSE_Y1 - COURSE_Y0) / 2, ym = COURSE_Y0 + hy;
  const J = 1.5 * COURSE_BLOCK, M = 0.5 * COURSE_BLOCK;
  // The columns round the square: each a base point, an outward direction
  // (a corner's is both faces' normals), and whether it is a joint.
  const cols = [];
  for (let k = 0; k < 4; k++) {
    const [ax, az] = onFace(k, -H, H);
    const [px, pz] = FACES[(k + 3) % 4];
    cols.push({ x: ax, z: az, nx: FACES[k][0] + px, nz: FACES[k][1] + pz, joint: false });
    if (low || frontFade(onFace(k, 0, H)[1]) === 0) continue;
    for (const j of [-J, -M, M, J]) {
      for (const [dt, joint] of [[-COURSE_BEV, false], [0, true], [COURSE_BEV, false]]) {
        const [x, z] = onFace(k, j + dt, H);
        cols.push({ x, z, nx: FACES[k][0], nz: FACES[k][1], joint });
      }
    }
  }
  const pos = [], idx = [];
  const oct = (x, z) => Math.max(Math.abs(x), Math.abs(z), (Math.abs(x) + Math.abs(z)) / Math.SQRT2);
  for (const c of cols) {
    const f = frontFade(c.z);
    // The block this column belongs to, read a hair inside it.
    const b = courseBlock(c.x - c.nx * 0.01, c.z - c.nz * 0.01);
    const { set, lean } = c.joint ? { set: -COURSE_JOINT, lean: 0 } : courseSet(b);
    const out = (y) => f * (set + lean * (y - ym) / hy);
    const top = COURSE_Y1 - (c.joint ? 0.015 * f : 0);
    const rows = low
      ? [[COURSE_FOOT, out(COURSE_FOOT)], [COURSE_Y1, out(COURSE_Y1)]]
      : [[COURSE_FOOT, out(COURSE_FOOT)], [COURSE_Y1 - COURSE_BEV, out(COURSE_Y1 - COURSE_BEV)],
          [top, out(COURSE_Y1) - COURSE_BEV - (c.joint ? 0.5 * COURSE_JOINT * f : 0)]];
    for (const [y, o] of rows) pos.push(c.x + c.nx * o, y, c.z + c.nz * o);
    const k = COURSE_TREAD_IN / oct(c.x, c.z);
    pos.push(c.x * k, COURSE_Y1, c.z * k);
  }
  const R = low ? 3 : 4, n = cols.length;
  for (let i = 0; i < n; i++) {
    const a = i * R, b = ((i + 1) % n) * R;
    for (let r = 0; r < R - 1; r++) {
      for (const t of [[a + r, b + r, b + r + 1], [a + r, b + r + 1, a + r + 1]]) {
        // Wound outward and up.
        const [p, q, w] = t.map((v) => v * 3);
        const ux = pos[q] - pos[p], uy = pos[q + 1] - pos[p + 1], uz = pos[q + 2] - pos[p + 2];
        const vx = pos[w] - pos[p], vy = pos[w + 1] - pos[p + 1], vz = pos[w + 2] - pos[p + 2];
        const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
        const cx = pos[p] + pos[q] + pos[w], cz = pos[p + 2] + pos[q + 2] + pos[w + 2];
        if (nx * cx + ny + nz * cz < 0) idx.push(t[0], t[2], t[1]);
        else idx.push(...t);
      }
    }
  }
  const nrm = new Float32Array(pos.length);
  for (let k = 0; k < idx.length; k += 3) {
    const [a, b, c] = [idx[k] * 3, idx[k + 1] * 3, idx[k + 2] * 3];
    const ux = pos[b] - pos[a], uy = pos[b + 1] - pos[a + 1], uz = pos[b + 2] - pos[a + 2];
    const vx = pos[c] - pos[a], vy = pos[c + 1] - pos[a + 1], vz = pos[c + 2] - pos[a + 2];
    const v = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
    for (const q of [a, b, c]) for (let e = 0; e < 3; e++) nrm[q + e] += v[e];
  }
  for (let q = 0; q < nrm.length; q += 3) {
    const l = len3(nrm[q], nrm[q + 1], nrm[q + 2]) || 1;
    nrm[q] /= l; nrm[q + 1] /= l; nrm[q + 2] /= l;
  }
  return { pos: new Float32Array(pos), nrm, idx: new Uint32Array(idx) };
}

// Which of the drum's blocks a point is in (`id`, 0 to 1) and how far it is
// from that block's nearest joint (`e`, metres): the carving and the paint
// share one layout, so each painted tone and dark joint sits on its block.
function drumBlock(x, y, z) {
  const h = (DRUM_Y1 - DRUM_Y0) / 3;
  const c = clamp(Math.floor((y - DRUM_Y0) / h), 0, 2);
  const fy = y - DRUM_Y0 - c * h;
  const ey = Math.min(fy, h - fy);
  const a = Math.atan2(x, z) / TAU * 12 + (c % 2) * 0.5 + 0.25;
  const fa = a - Math.floor(a);
  const ea = Math.min(fa, 1 - fa) * TAU / 12 * DRUM_R;
  return { e: Math.min(ey, ea), id: hash2(Math.floor(a) + 40, c) };
}

// The drum's dressed stone: three staggered courses of twelve blocks.
function drumStone(x, y, z) {
  // The drum's foot sinks into the plinth (hidden), so the seam is solid.
  let d = cylY(x, y, z, DRUM_R, DRUM_Y0 - 0.07, DRUM_Y1, 0.02);
  if (d > 0.04) return d;
  const { e, id } = drumBlock(x, y, z);
  // The blocks themselves are the Drum part's (M138): this stone is the
  // core they are laid on, plain in the game mesh, and it shows only in
  // their joints and on the door's front, where the bake marks its joints.
  d += DET * 0.004 * (1 - smoothstep(0.0, 0.01, e));
  d += DET * 0.002 * (id - 0.5);
  d += DET * 0.004 * smoothstep(0.4, 0.8, noise3(x * 12 + 5, y * 12, z * 12));
  d += DET * 0.0025 * noise3(x * 30, y * 30, z * 30);
  return d;
}

// The door's frame stones (D40): a ring of ten voussoirs proud of the drum
// round the brass frame, a keystone at the crown standing out further and
// taller. Their block, joint distance and whether a point is near them, for
// the paint too.
const VOUS_IN = 0.235, VOUS_OUT = 0.29, VOUS_N = 10;
function voussoir(x, dy) {
  const rr = len2(x, dy);
  const u = Math.atan2(x, dy) / (TAU / VOUS_N);
  const k = Math.round(u);
  const fu = u + 0.5 - Math.floor(u + 0.5);
  return { rr, k, e: Math.min(fu, 1 - fu) * (TAU / VOUS_N) * rr, id: hash2(k + 60, 7) };
}
function voussoirs(x, y, z) {
  const dy = y - DOOR_Y;
  const v = voussoir(x, dy);
  const key = v.k === 0 ? 1 : 0;
  const outer = VOUS_OUT + 0.02 * key;
  // Proud of the drum's block courses (M138), which stand out of its core.
  const front = DRUM_R + 0.04 + 0.015 * key;
  let d = smax(len2(x, z) - front, smax(VOUS_IN - v.rr, v.rr - outer, 0.02), 0.02);
  // The ring stops at the drum's foot either side of the door.
  d = Math.max(d, (Math.abs(Math.atan2(x, dy)) - 1.9) * v.rr, 0.45 - z);
  if (d > 0.03) return d;
  d += DET * 0.008 * (1 - smoothstep(0.0, 0.012, v.e));
  d += DET * 0.004 * smoothstep(0.45, 0.85, noise3(x * 14, y * 14, z * 14 + 3));
  return d;
}

function inDoorGap(x, z, half) {
  return z > 0 && Math.abs(Math.atan2(x, z)) < half;
}

function bands(x, y, z) {
  let d = 1e9;
  for (const [y0, y1] of [[0.185, 0.25], [0.69, 0.765]]) {
    const b = cylY(x, y, z, 0.6, y0, y1, 0.01);
    d = Math.min(d, b);
  }
  if (inDoorGap(x, z, 0.5)) d = Math.max(d, 0.02);
  // Straps: a brass strap up the drum between each pair of buttresses
  // binds the two bands (3D1-WM1-vault, line 1: the drum keeps its full
  // round there instead of reading as one flat face). It stands proud of
  // the drum's block courses (M138), iron over stone, not flush with it.
  for (const s of STRAPS) {
    const c = Math.cos(s), sn = Math.sin(s);
    const across = x * c - z * sn, out = x * sn + z * c;
    d = Math.min(d, roundBox(across, y - 0.47, out - 0.59, 0.03, 0.23, 0.02, 0.016));
    // A clasp where the strap crosses the middle course: modelled, it
    // keeps the drum's full girth at mid height at MID as well, where the
    // decimator keeps only the course-joint rings (M121's drum test).
    d = Math.min(d, roundBox(across, y - CLASP_Y, out - 0.608, 0.05, 0.04, 0.02, 0.016));
  }
  return d;
}
const STRAPS = [Math.PI / 2, -Math.PI / 2, Math.PI];
const CLASP_Y = 0.47;

function rivets(x, y, z) {
  // Round-headed rivets round both bands, and three up each strap.
  const r = len2(x, z);
  if (Math.abs(r - 0.61) > 0.04) return 1e9;
  let d = 1e9;
  const a = Math.atan2(x, z);
  for (const yc of [0.2175, 0.7275]) {
    if (Math.abs(y - yc) > 0.04) continue;
    const k = Math.round(a / (TAU / 24));
    const ak = k * (TAU / 24);
    if (Math.abs(ak) < 0.55) continue;
    d = Math.min(d, sphere(x - Math.sin(ak) * 0.601, y - yc, z - Math.cos(ak) * 0.601, 0.014));
  }
  for (const s of STRAPS) {
    for (const yc of [0.36, 0.47, 0.58]) {
      d = Math.min(d, sphere(x - Math.sin(s) * 0.61, y - yc, z - Math.cos(s) * 0.61, 0.013));
    }
  }
  return d;
}

// Two battered buttresses behind, each wider and deeper at its foot so the
// drum stands braced on its plinth (sheet lines 3 and 7), a brass shoe at its
// foot and rivets up its face. The pair that framed the door went with the
// modelled courses (round 13): cut by the proud blocks they read as spikes.
const BUTTRESSES = [(2 * Math.PI) / 3, (-2 * Math.PI) / 3];
function buttressFrame(x, z, s) {
  const c = Math.cos(s), sn = Math.sin(s);
  return [x * c - z * sn, x * sn + z * c]; // across, outwards
}
function buttressOuter(y) {
  return 0.695 - 0.085 * clamp((y - 0.17) / 0.55, 0, 1);
}
function buttresses(x, y, z, wx, wy, wz) {
  if (y < 0.1 || y > 0.74 || len2(x, z) < 0.45) return;
  // Nor past the course's face: at the side the foot would hang out over
  // the rock. The cut leans back above the course, a chamfered toe.
  const inCourse = Math.max(Math.abs(wx), Math.abs(wz)) - (COURSE_H - 0.015) - Math.max(0, wy - COURSE_Y1) * 1.5;
  for (const s of BUTTRESSES) {
    const [lx, lz] = buttressFrame(x, z, s);
    if (lz < 0.3 || Math.abs(lx) > 0.12) continue;
    const f = clamp((y - 0.17) / 0.55, 0, 1);
    const outer = buttressOuter(y), hw = 0.062 - 0.016 * f;
    // Its foot stands on the dressed course's top, not through its face.
    const onCourse = (Y0 + (COURSE_Y1 - Y0) / KY_DRUM - y) * KY_DRUM;
    const body = roundBox(lx, y - 0.42, lz - (0.48 + outer) / 2, hw, 0.32, (outer - 0.48) / 2, 0.016) * 0.9;
    U(Math.max(body, onCourse, inCourse / SCL), STONE);
    U(Math.max(roundBox(lx, y - 0.21, lz - (0.48 + outer) / 2 - 0.006, hw + 0.012, 0.03, (outer - 0.48) / 2 + 0.006, 0.01), onCourse, (inCourse - 0.006) / SCL), BRASS);
    for (const yc of [0.36, 0.48, 0.6]) U(sphere(lx, y - yc, lz - buttressOuter(yc) - 0.004, 0.015), BRASS);
  }
}

function door(x, y, z) {
  if (z < 0.35 || Math.abs(x) > 0.36 || Math.abs(y - DOOR_Y) > 0.36) return 1e9;
  U(voussoirs(x, y, z), STONE);
  // FULL's door is the Door part, modelled (M139); the base keeps its arch.
  if (CORE_CUT) return D;
  const dy = y - DOOR_Y;
  const rr = len2(x, dy);
  // The iron leaf, domed, with a ring cut and radial plate seams.
  let leaf = Math.max(rr - DOOR_R, sphere(x, dy, z + 0.28, 0.9), 0.4 - z);
  if (leaf < 0.02 && DET > 0) {
    leaf += 0.004 * (1 - smoothstep(0.0, 0.006, Math.abs(rr - 0.135)));
    const a = Math.atan2(x, dy) / TAU * 8 + 0.5;
    const fa = Math.abs(a - Math.round(a)) * TAU / 8 * rr;
    if (rr > 0.135) leaf += 0.003 * (1 - smoothstep(0.0, 0.005, fa));
  }
  U(leaf, IRON);
  // The brass frame and its gold bolts.
  U(torusZ(x, dy, z - 0.588, 0.222, 0.032), BRASS);
  if (Math.abs(rr - 0.222) < 0.05 && z > 0.58) {
    const k = Math.round(Math.atan2(x, dy) / (TAU / 8)) * (TAU / 8);
    U(sphere(x - Math.sin(k) * 0.222, dy - Math.cos(k) * 0.222, z - 0.612, 0.017), GOLD);
  }
  // The wheel lock: a ring on four spokes round a gold boss.
  if (rr < 0.11 && z > 0.6) {
    U(torusZ(x, dy, z - 0.66, 0.078, 0.016), BRASS);
    let sp = 1e9;
    for (let k = 0; k < 4; k++) {
      const a = k * Math.PI / 2 + Math.PI / 4;
      sp = Math.min(sp, capsule(x, dy, z, 0, 0, 0.66, Math.sin(a) * 0.078, Math.cos(a) * 0.078, 0.66, 0.013));
      // Knobs on the wheel.
      sp = Math.min(sp, sphere(x - Math.sin(a) * 0.078, dy - Math.cos(a) * 0.078, z - 0.66, 0.017));
    }
    U(sp, BRASS);
    U(cylZ(x, dy, z, 0.016, 0.6, 0.665, 0.004), IRON);
    U(sphere(x, dy, z - 0.665, 0.028), GOLD);
  }
  // A small gold star set above the wheel, the Vault's mark.
  if (Math.abs(x) < 0.06 && Math.abs(dy - 0.158) < 0.06 && z > 0.58) {
    const s = star5(x, dy - 0.158, 0.038, 0.48);
    const zz = z - 0.6;
    U(smax(s, Math.abs(zz) - 0.016, 0.01), GOLD);
  }
  return D;
}

function brazier(wx, wy, wz) {
  if (wz < 0.4 || wy < 0.45 || wy > 1.4) return;
  const [bx, y, bz, side] = sconceLocal(wx, wy, wz);
  if (len3(bx, y - 0.4, bz) > 0.26) return;
  // The bracket: an iron arm from the drum, a stem under the bowl.
  const ix = -side * Math.sin(SCONCE_A), iz = -Math.cos(SCONCE_A);
  U(capsule(bx, y, bz, 0, 0.27, 0, ix * 0.13, 0.2, iz * 0.13, 0.012), IRON);
  U(capsule(bx, y, bz, ix * 0.13, 0.13, iz * 0.13, ix * 0.13, 0.31, iz * 0.13, 0.016), IRON);
  U(cylY(bx, y, bz, 0.02, 0.22, 0.3, 0.004), IRON);
  U(sphere(bx, y - 0.25, bz, 0.026), BRASS);
  // The bowl, its brass lip, the coals heaped in it and their flame.
  const bowl = smax(sphere(bx, y - 0.34, bz, 0.078), y - 0.345, 0.01);
  U(bowl, IRON);
  U(torusY(bx, y - 0.345, bz, 0.074, 0.012), BRASS);
  const coal = smax(sphere(bx, y - 0.32, bz, 0.066), y - 0.375, 0.01) - 0.006 * (noise3(wx * 45, wy * 45, wz * 45) + 1);
  U(coal, COALS);
  const t = clamp((y - 0.35) / 0.17, 0, 1);
  const w = 0.055 * Math.pow(Math.sin(Math.min(t * 1.25, 1) * Math.PI * 0.9 + 0.1), 0.9) * (1 - t * 0.45);
  const sway = 0.012 * Math.sin(t * 5.5 + (side > 0 ? 0 : 2));
  const flame = Math.max(len2(bx - sway * t, bz) - w, 0.355 - y, y - 0.535) + 0.003 * noise3(wx * 30, wy * 30, wz * 30);
  U(flame * 0.8, FIRE);
}

// A point of the grown drum's space, in the space it is carved in.
function drumK(y) {
  return KX_DRUM + (KX_SKIRT - KX_DRUM) * smoothstep(FOOT_Y, LEDGE_Y + 0.06, y)
    + (KX_DRUM_TOP - KX_SKIRT) * smoothstep(LEDGE_Y + 0.06, MID_Y, y);
}
function drumSpace(x, y, z) {
  const k = drumK(y);
  return [x / k, Y0 + (y - Y0) / KY_DRUM, z / k];
}

// ---------------------------------------------- the drum's block courses
// The drum is laid as three regular courses of dressed blocks (M138): each
// block a real solid, standing proud of the drum's plain core, its edges
// bevelled, its joints open between it and its neighbours. Even course
// heights, straight level joints, every second course's joints a half block
// round. The blocks are modelled in the world's own space (not grown from
// the carving), as an explicit mesh: a field's decimation cannot keep a
// joint straight. The door's arch stands in front of them, and the blocks
// stop either side of it.
// The courses overlap by a hair at their level joints, so each joint is a
// clean V between two bevels, with no core showing at its root.
const SHELL_COURSES = [[0.505, 0.903, 0], [0.897, 1.303, 15], [1.297, 1.7, 0]];
const SHELL_START = [30, 33, 30];
const SHELL_OUT = 0.045, SHELL_IN = 0.035, SHELL_GAP = 0.003, SHELL_CORE = 0.008;
const SHELL_BEV = 0.04, SHELL_BEV_Y = 0.035;
const DEG = Math.PI / 180;
const drumR = (wy) => DRUM_R * drumK(wy);
// The courses stand plumb (M138): the drum's core flares out under the
// lowest course, but the blocks' faces keep the drum's full girth from the
// skirt's ledge up, so all three courses are one height, one face, and the
// lowest stands on the ledge.
const SHELL_FACE_Y = MID_Y;
const shellR = (wy) => drumR(Math.max(wy, SHELL_FACE_Y));

// The courses' vertical joints, in degrees round the drum (0 is the door),
// mirrored either side. Every course shows joints round the front half, not
// only beside the door (M139 item 3): no joint hides under the buttress (60)
// or the strap (90), and the middle course's joints fall between the outer
// courses' (a running bond).
const SHELL_JOINTS = [[30, 45, 75, 105, 135, 165], [33, 52, 68, 90, 120, 150], [30, 45, 75, 105, 135, 165]]
  .map((h, c) => [...h, ...(c === 1 ? [180] : []), ...h.map((a) => 360 - a).reverse()]);

// A course's blocks, as [from, to] in degrees round the drum (0 is the door).
function courseBlocks(c) {
  const j = SHELL_JOINTS[c];
  const out = [];
  for (let i = 0; i + 1 < j.length; i++) out.push([j[i], j[i + 1]]);
  return out;
}
const SHELL_BLOCKS = [0, 1, 2].map(courseBlocks);

// Where a world point is in the courses: its course, its distance to the
// course's level joints (dv) and to its block's ends (du, along the face),
// its block's tone (id), and its distance to the nearest joint (e, for the
// paint). `block` is false in front, by the door, where the core shows.
function shellAt(wx, wy, wz) {
  const c = wy < 0.9 ? 0 : wy < 1.3 ? 1 : 2;
  const [y0, y1] = SHELL_COURSES[c];
  const s = SHELL_START[c];
  const dv = Math.min(wy - y0, y1 - wy);
  let t = Math.atan2(wx, wz) / DEG;
  if (t < 0) t += 360;
  let k = SHELL_BLOCKS[c].findIndex(([lo, hi]) => t >= lo && t < hi);
  const front = k < 0;
  const rf = shellR(wy) + SHELL_OUT;
  let du = 0, ea = Math.abs(Math.min(t, 360 - t) - s) * DEG * rf;
  if (front) k = 99;
  else {
    const [lo, hi] = SHELL_BLOCKS[c][k];
    du = Math.min(t - lo, hi - t) * DEG * rf - SHELL_GAP;
    ea = du + SHELL_GAP;
  }
  return { c, dv, du, block: !front, front, e: Math.min(dv, ea), id: hash2(k + 80, c) };
}

// The blocks' field, for the bake: the bevelled block where there is one,
// and the drum's core (a little inside it) between them.
function drumShell(wx, wy, wz) {
  mat = STONE;
  const sh = shellAt(wx, clamp(wy, SHELL_COURSES[0][0], SHELL_COURSES[2][1]), wz);
  let s = shellR(wy) - SHELL_IN;
  if (sh.block && sh.du > 0 && sh.dv > 0) {
    s += (SHELL_OUT + SHELL_IN) * clamp(Math.min(sh.du / SHELL_BEV, sh.dv / SHELL_BEV_Y), 0, 1);
  }
  const d = (len2(wx, wz) - s) * 0.9;
  return Math.max(d, SHELL_COURSES[0][0] - 0.02 - wy, wy - SHELL_COURSES[2][1] - 0.02);
}

// The blocks' mesh: per block a 5 x 4 grid, its rim on the core and its
// face proud, so each block is a bevelled slab of 24 triangles. `low` is
// MID's: one plumb band at the blocks' face, from the ledge to the lid and
// round the back from door post to door post, 15 facets of 20 degrees, its
// joints baked (the decimated core alone caved in at MID: 3D1-WM1-vault,
// review).
function drumShellMesh(low = false) {
  const pos = [], idx = [];
  if (low) {
    const s = SHELL_START[0], n = 15, step = (360 - 2 * s) / n;
    // The facets' mid-lines stand at the face, their corners a little proud.
    const r = (shellR(MID_Y) + SHELL_OUT) / Math.cos((step / 2) * DEG);
    for (let i = 0; i <= n; i++) {
      const t = (s + i * step) * DEG;
      for (const y of [SHELL_COURSES[0][0], SHELL_COURSES[2][1]]) pos.push(r * Math.sin(t), y, r * Math.cos(t));
    }
    for (let i = 0; i < n; i++) {
      const v = i * 2;
      idx.push(v, v + 1, v + 3, v, v + 3, v + 2);
    }
  }
  for (let c = 0; c < 3 && !low; c++) {
    const [y0, y1] = SHELL_COURSES[c];
    const ys = [y0, y0 + SHELL_BEV_Y, y1 - SHELL_BEV_Y, y1];
    const rm = shellR((y0 + y1) / 2) + SHELL_OUT;
    const bev = SHELL_BEV / rm / DEG, gap = SHELL_GAP / rm / DEG;
    for (const [lo, hi] of SHELL_BLOCKS[c]) {
      // A dressed block: a flat face (a middle column where the block is
      // wide, so the face follows the drum) and four bevels down to the
      // core, each one quad: 10 triangles, 14 with the middle column.
      const ts = hi - lo > 20 ? [lo + gap + bev, (lo + hi) / 2, hi - gap - bev] : [lo + gap + bev, hi - gap - bev];
      const n = ts.length;
      const tr = [lo + gap, ...ts.slice(1, -1), hi - gap];
      const v0 = pos.length / 3;
      // Rows: 0 the rim's foot, 1 and 2 the face, 3 the rim's top.
      for (let j = 0; j < 4; j++) {
        for (let i = 0; i < n; i++) {
          const rim = j === 0 || j === 3;
          const t = (rim ? tr[i] : ts[i]) * DEG;
          const r = shellR(ys[j]) + (rim ? -SHELL_IN : SHELL_OUT);
          pos.push(r * Math.sin(t), ys[j], r * Math.cos(t));
        }
      }
      const V = (j, i) => v0 + j * n + i;
      // The face and the top and foot bevels.
      for (let j = 0; j < 3; j++) {
        for (let i = 0; i + 1 < n; i++) idx.push(V(j, i), V(j, i + 1), V(j + 1, i + 1), V(j, i), V(j + 1, i + 1), V(j + 1, i));
      }
      // The end bevels: the rim's corners to the face's ends.
      idx.push(V(0, 0), V(1, 0), V(2, 0), V(0, 0), V(2, 0), V(3, 0));
      idx.push(V(0, n - 1), V(3, n - 1), V(2, n - 1), V(0, n - 1), V(2, n - 1), V(1, n - 1));
    }
  }
  const nrm = new Float32Array(pos.length);
  for (let k = 0; k < idx.length; k += 3) {
    const [a, b, c] = [idx[k] * 3, idx[k + 1] * 3, idx[k + 2] * 3];
    const ux = pos[b] - pos[a], uy = pos[b + 1] - pos[a + 1], uz = pos[b + 2] - pos[a + 2];
    const vx = pos[c] - pos[a], vy = pos[c + 1] - pos[a + 1], vz = pos[c + 2] - pos[a + 2];
    const n = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
    for (const q of [a, b, c]) for (let e = 0; e < 3; e++) nrm[q + e] += n[e];
  }
  for (let q = 0; q < nrm.length; q += 3) {
    const l = len3(nrm[q], nrm[q + 1], nrm[q + 2]) || 1;
    nrm[q] /= l; nrm[q + 1] /= l; nrm[q + 2] /= l;
  }
  return { pos: new Float32Array(pos), nrm, idx: new Uint32Array(idx) };
}

// The skirt: a battered course of dressed stone round the drum's foot, from
// the plinth's tread up to a lit ledge, so the wide drum stands on
// stone as wide as it, not on its narrow foot. It starts inside the
// plinth's dressed course, so the course's tread shows round it (3D1-WM1-vault),
// and below FOOT_Y it keeps inside D20's foot. In front a step is cut to the
// door's threshold.
const SKIRT_A = 0.79, SKIRT_BATTER = 1.2, SKIRT_Y = 0.15, SKIRT_FOOT = COURSE_Y1;
// The base (drum, skirt, buttresses) stops at BASE_CUT, just under the
// dressed course's tread, which hides the cut. Lower down, the drum's flared
// foot and the skirt's octagon corners would stand past the course's face
// (M138: the course is its own mesh now, and no longer swallows them).
const BASE_CUT = COURSE_Y1 - 0.025;
const SKIRT_JOINT_Y = (SKIRT_FOOT + LEDGE_Y) / 2;
function skirtSdf(x, y, z) {
  const a = SKIRT_A + SKIRT_BATTER * Math.max(y - SKIRT_FOOT, 0);
  // The battered face, measured across it (the factor is its slope's, so
  // the field stays honest).
  const face = octPrism(x, y, z, a, SKIRT_Y, LEDGE_Y - 0.035, 0.012) * 0.64;
  // The ledge: a lit cap that juts a little past the face.
  const ledge = octPrism(x, y, z, SKIRT_A + SKIRT_BATTER * (LEDGE_Y - 0.035 - SKIRT_FOOT) + 0.035, LEDGE_Y - 0.05, LEDGE_Y, 0.012);
  let d = Math.min(face, ledge);
  // The threshold step before the door.
  const step = Math.max(Math.abs(x) - 0.36, -z, 0.3 - y);
  d = smax(d, -step, 0.01);
  if (d > 0.03) return d;
  // Its joints are modelled (D40), deep enough to catch the light at play.
  const f = frontFade(z);
  const j = radialJoint(x, z, Math.PI / 8, y < LEDGE_Y - 0.05 ? Math.PI / 16 : 0);
  d += f * 0.012 * (1 - smoothstep(0.0, 0.018, j));
  // A coursing joint halfway up the face.
  d += f * 0.01 * (1 - smoothstep(0.0, 0.014, Math.abs(y - SKIRT_JOINT_Y)));
  return d;
}

// The braziers hang as sconces on the drum either side of the door, their
// bowls at SCONCE_Y, carved in a space SCONCE_K times smaller, the bowl at
// its local height 0.34. Returns the local point of the nearer sconce.
const SCONCE_A = 0.52, SCONCE_Y = 0.85, SCONCE_K = 1.65;
// How much of a sconce's warm light falls on the drum at (wx, wy, wz):
// a soft pool round each flame, taller below it than above.
function sconcePool(wx, wy, wz) {
  if (wz < 0) return 0;
  const r = DRUM_R * drumK(SCONCE_Y) + 0.17;
  const fy = SCONCE_Y + 0.12, cz = r * Math.cos(SCONCE_A), sx = r * Math.sin(SCONCE_A);
  let p = 0;
  for (const s of [-1, 1]) {
    const dx = wx - s * sx, dz = wz - cz, dy = (wy - fy) * (wy < fy ? 0.55 : 1.2);
    p = Math.max(p, Math.exp(-(dx * dx + dy * dy + dz * dz) / (0.42 * 0.42)));
  }
  return p;
}
function sconceLocal(wx, wy, wz) {
  const s = Math.sign(wx) || 1;
  const r = DRUM_R * drumK(SCONCE_Y) + 0.17;
  const cx = s * r * Math.sin(SCONCE_A), cz = r * Math.cos(SCONCE_A);
  return [(wx - cx) / SCONCE_K, 0.34 + (wy - SCONCE_Y) / SCONCE_K, (wz - cz) / SCONCE_K, s];
}

// The rock foot and the plinth's dressed course, a part of their own
// (3D1-WM1-vault, D40): meshed apart from the drum, they keep their own
// triangles, so the course's square blocks and lit corners survive the MID level's cut instead of melting
// into the skirt.
export function footing(wx, wy, wz) {
  D = 1e9;
  M = PAD;
  SCL = 1;
  U(rockSdf(wx, wy, wz), PAD);
  mat = M;
  return D;
}

// The dressed course on the rock, its own part (M138): with its own
// triangles its blocks, joints and square corners are not traded away for
// the rock foot's broken outline, at FULL or at MID.
export function course(wx, wy, wz) {
  D = 1e9;
  M = PLINTH;
  SCL = 1;
  if (Math.max(Math.abs(wx), Math.abs(wz)) < 0.95 && wy < 0.26) U(courseSdf(wx, wy, wz), PLINTH);
  mat = M;
  return D;
}

// Whether the core is cut back behind the block shell: true for FULL, false
// below it (baseLow), where no shell is drawn.
let CORE_CUT = true;

// The base as the levels below FULL draw it: the drum's own stone, uncut.
export function baseLow(wx, wy, wz) {
  CORE_CUT = false;
  try {
    return base(wx, wy, wz);
  } finally {
    CORE_CUT = true;
  }
}

export function base(wx, wy, wz) {
  D = 1e9;
  M = PLINTH;
  SCL = 1;
  if (len2(wx, wz) < 1.3 && wy > SKIRT_Y - 0.08 && wy < LEDGE_Y + 0.02) U(skirtSdf(wx, wy, wz), PLINTH);
  const [x, y, z] = drumSpace(wx, wy, wz);
  // Where the drum grows fastest its carving space bends; the smaller
  // factor there keeps the field from overstating its distance.
  SCL = wy > FOOT_Y && wy < LEDGE_Y + 0.12 ? 1.1 : Math.min(KX_DRUM, KY_DRUM);
  if (y > 0.12 && y < 0.82 && len2(x, z) < 0.66) {
    let stone = drumStone(x, y, z);
    // Behind the block courses the core keeps inside their rims (M138), so
    // their level and vertical joints stay open to the core's depth and no
    // core stone fills them. In front, by the door, the core is the face.
    // FULL's alone: below it the core stays whole behind the drum's plain
    // band, so the simplifier has no cut to fold in.
    if (CORE_CUT && wy > SHELL_COURSES[0][0] && wy < SHELL_COURSES[2][1] && !shellAt(wx, wy, wz).front) {
      stone = Math.max(stone, (len2(wx, wz) - shellR(wy) + SHELL_IN + SHELL_CORE) / SCL);
    }
    U(stone, STONE);
    U(bands(x, y, z), BRASS);
    U(rivets(x, y, z), BRASS);
    buttresses(x, y, z, wx, wy, wz);
    door(x, y, z);
    // The cavity the hoard sits in, carved last through stone and bands.
    const cav = cylY(x, y, z, CAV_R, CAV_Y, 1.2, 0.015);
    if (-cav > D) {
      D = -cav;
      M = len2(x, z) > CAV_R - 0.004 ? DARK : STONE;
      if (y < CAV_Y + 0.004) M = DARK;
    }
  }
  // FULL meshes the braziers as their own part (sconces, M139), so the
  // base's budget no longer melts their bowls and flames away.
  if (!CORE_CUT) {
    SCL = SCONCE_K;
    brazier(wx, wy, wz);
    SCL = 1;
  }
  // Cut flat inside the rock foot's top: the footing part draws the foot
  // and the plinth, and this cut's cap is dropped like an underside.
  D = Math.max(D, BASE_CUT - wy);
  mat = M;
  return D;
}

// The two braziers either side of the door, a part of their own at FULL
// (M139: inside the base's decimated drum they were lost, bowls and flames).
export function sconces(wx, wy, wz) {
  D = 1e9;
  M = IRON;
  SCL = SCONCE_K;
  brazier(wx, wy, wz);
  SCL = 1;
  mat = M;
  return D;
}

// ----------------------------------------------------------------- the lid

// The dome is low (3D1-WM1-vault, line 1: more drum shows under it at
// play); its crown stands CROWN_DY lower than on the hero piece's dome.
const DOME_Y = 0.75, DOME_RX = 0.6, DOME_RY = 0.42, CROWN_DY = -0.08;

function domeShape(x, y, z) {
  return Math.max(ellipsoid(x, y - DOME_Y, z, DOME_RX, DOME_RY, DOME_RX), DOME_Y - y);
}

// Scale tiles over the dome: rows by elevation, each scale's lower edge
// round and proud of the next row.
function domeScales(x, y, z) {
  const qx = x / DOME_RX, qy = (y - DOME_Y) / DOME_RY, qz = z / DOME_RX;
  const l = len3(qx, qy, qz) || 1;
  const el = Math.asin(clamp(qy / l, -1, 1));
  const rows = 4, top = 1.22;
  if (el > top || el < 0.04) return { h: 0, row: -1, u: 0, v: 0 };
  const rh = top / rows;
  const fr = el / rh;
  const row = Math.floor(fr);
  const vd = 1 - (fr - row); // 0 at the scale's top, 1 at its round lower edge
  const count = Math.max(8, Math.round(13 * Math.cos((row + 0.5) * rh)));
  const az = Math.atan2(qx, qz) / TAU * count + (row % 2) * 0.5;
  const u = az - Math.floor(az) - 0.5;
  // Rounded lower edge: the scale ends at vd = edge(u).
  const edge = 0.62 + 0.38 * Math.sqrt(Math.max(0, 1 - 4 * u * u));
  const inside = edge - vd; // > 0 inside the scale
  const side = 0.5 - Math.abs(u);
  const dist = Math.min(inside * rh * 0.5, side / count * TAU * 0.6 * Math.cos(el));
  const prof = (0.25 + 0.75 * Math.min(vd / edge, 1)) * smoothstep(0.0, 0.012, dist);
  return { h: 0.022 * prof, row, u, v: vd / edge, cnt: count };
}

const RIBS = Array.from({ length: 8 }, (_, k) => (k * TAU) / 8 + TAU / 16);

// The lid's field. `full` is FULL's: it follows the lid's own mesh (lidMesh:
// stepped tile rows, raised ribs, a closed bevelled rim, the rib bosses), so
// the bake paints the mesh's own forms; the plain one meshes MID's lid.
export const lid = (wx, wy, wz) => lidField(wx, wy, wz, false);
export const lidFull = (wx, wy, wz) => lidField(wx, wy, wz, true);

function lidField(wx, wy, wz, full) {
  D = 1e9;
  M = ROOF;
  const x = wx / KX_LID, y = DOME_Y + (wy - TOP) / KY_LID, z = wz / KX_LID;
  const y0 = y;
  SCL = Math.min(KX_LID, KY_LID);
  if (full && y < RIM_Y0 - 0.06) {
    mat = GOLD;
    const d = Math.max(RIM_Y0 - y, len2(x, z) - RIM_R) * SCL;
    SCL = 1;
    return d;
  }
  if (y < DOME_Y - 0.06) {
    mat = ROOF;
    const d = Math.max(DOME_Y - 0.06 - y, domeShape(x, y, z)) * SCL;
    SCL = 1;
    return d;
  }
  const shape = domeShape(x, y, z);
  if (shape < 0.08) {
    const sc = domeScales(x, y, z);
    U(shape - (full ? rowLift(x, y, z) : sc.h), ROOF);
  } else {
    U(shape, ROOF);
  }
  // Eight gold ribs riding the dome, flat bands with a rounded crown.
  if (shape < 0.06 && y > DOME_Y) {
    const e = ellipsoid(x, y - DOME_Y, z, DOME_RX, DOME_RY, DOME_RX);
    for (const a of RIBS) {
      const s = Math.sin(a), c = Math.cos(a);
      const along = x * s + z * c;
      if (along < 0) continue;
      const across = x * c - z * s;
      const rib = full ? roundBox(across, e - 0.023, 0, 0.0285, 0.027, 1, 0.006) : roundBox(across, e - 0.014, 0, 0.03, 0.02, 1, 0.014);
      U(rib, GOLD);
    }
  }
  // The gold rim and its bolts.
  if (full && y < DOME_Y + 0.12) {
    const r = len2(x, z);
    U(Math.max(r - RIM_R, RIM_Y0 - y, ((r - RIM_R) * 0.025 + (y - RIM_Y1) * 0.056) / 0.0613), GOLD);
    const a = Math.atan2(x, z);
    const k = Math.round((a - TAU / 16) / (TAU / 8));
    const ak = k * (TAU / 8) + TAU / 16;
    const rad = x * Math.sin(ak) + z * Math.cos(ak), tan = x * Math.cos(ak) - z * Math.sin(ak);
    U(roundBox(rad - BOSS_R, y - (BOSS_Y0 + BOSS_Y1) / 2, tan, 0.02, (BOSS_Y1 - BOSS_Y0) / 2, 0.04, 0.004), GOLD);
  } else if (y < DOME_Y + 0.1) {
    U(torusY(x, y - DOME_Y - 0.012, z, 0.61, 0.046), GOLD);
    U(cylY(x, y, z, 0.59, DOME_Y, DOME_Y + 0.02, 0.006), GOLD);
    // Round bolt heads on the rim's upper face, and a bigger boss where
    // each rib comes down onto it: the small size of detail (sheet line 5).
    const r = len2(x, z);
    if (Math.abs(r - 0.63) < 0.06) {
      const a = Math.atan2(x, z);
      const k = Math.round((a - TAU / 16) / (TAU / 32));
      const ak = k * (TAU / 32) + TAU / 16;
      const rib = k % 4 === 0;
      const br = rib ? 0.034 : 0.019;
      U(sphere(x - Math.sin(ak) * 0.632, y - DOME_Y - 0.05, z - Math.cos(ak) * 0.632, br), GOLD);
    }
  }
  // The hinge at the back.
  if (!full && z < -0.5 && Math.abs(x) < 0.15) {
    U(roundBox(x, y - DOME_Y - 0.02, z + 0.6, 0.1, 0.03, 0.035, 0.012), BRASS);
    U(cylY(0, x, len2(y - DOME_Y - 0.02, z + 0.63), 0.022, -0.12, 0.12, 0.006), IRON);
  }
  // The crown: a gold collar, a stem and ball, and the star gem.
  if (y > 1.1 + CROWN_DY) {
    const y = y0 - CROWN_DY;
    if (full) {
      // FULL's crown as lidMesh models it (local heights, not the crown's).
      const ly = y0, r = len2(x, z);
      const cr = mix(COLLAR[0][0], COLLAR[1][0], clamp((ly - COLLAR[0][1]) / (COLLAR[1][1] - COLLAR[0][1]), 0, 1));
      U(Math.max(r - cr, COLLAR[0][1] - ly, ly - COLLAR[1][1]), GOLD);
      U(sphere(x, ly - BALL[0], z, BALL[1]), GOLD);
      U(cylY(x, ly, z, 0.025, BALL[0], STAR_Y, 0), GOLD);
    } else {
      U(cylY(x, y, z, 0.13, 1.17, 1.25, 0.025), GOLD);
      U(torusY(x, y - 1.2, z, 0.13, 0.022), GOLD);
      U(cylY(x, y, z, 0.045, 1.24, 1.34, 0.01), GOLD);
      U(sphere(x, y - 1.33, z, 0.058), GOLD);
    }
    // The star, larger and tipped back toward the play camera (which looks
    // down at about 45 degrees), so its face, not its edge, is what the
    // camera sees: the one accent (sheet line 6).
    const gy = y - 1.52;
    if (Math.abs(x) < 0.25 && Math.abs(gy) < 0.25 && Math.abs(z) < 0.2) {
      const ca = 0.82, sa = 0.57; // tipped back 35 degrees
      const ly = gy * ca - z * sa, lz = gy * sa + z * ca;
      const s = star5(x, ly, 0.205, 0.48);
      const g = (s + Math.abs(lz) * 1.5) / Math.sqrt(1 + 1.5 * 1.5);
      U(smax(g, Math.abs(lz) - 0.075, 0.004), GEM);
    }
  }
  SCL = 1;
  mat = M;
  return D;
}

// FULL's lid as an explicit mesh (M139 items 1 and 2: real form, not paint),
// in the lid's own space, then grown to the world. The tile rows step out in
// the geometry (each row's round lower edge proud of the row below, as the
// paint shades it), the eight gold ribs are raised bands, the rim is a
// closed bevelled ring with a block boss where each rib lands, and the
// crown is a collar, a ball and the star. 16 columns round the dome, so its
// facets read smooth under the crease normals.
const RIM_R = 0.656, RIM_Y0 = 0.704, RIM_Y1 = 0.785, RIM_IN = [0.6, 0.81];
const BOSS_R = 0.63, BOSS_Y0 = 0.78, BOSS_Y1 = 0.845;
const ROW_TOP = 1.22, ROW_N = 4, ROW_LO = 0.006, ROW_HI = 0.024, ROW_EPS = 0.01;
const COLLAR = [[0.17, 1.11], [0.14, 1.18]];
const BALL = [1.235, 0.058];
const STAR_Y = 1.44;
const RIB_EL = [0, 0.38, 0.76, 1.08, 1.3];

// How far the stepped rows stand off the bare dome, as lidMesh lifts them:
// each row high at its round lower edge and low under the next row's edge.
function rowLift(x, y, z) {
  const qx = x / DOME_RX, qy = (y - DOME_Y) / DOME_RY, qz = z / DOME_RX;
  const el = Math.asin(clamp(qy / (len3(qx, qy, qz) || 1), -1, 1));
  if (el <= 0) return ROW_HI;
  if (el >= ROW_TOP) return ROW_LO;
  const fr = el / (ROW_TOP / ROW_N);
  return ROW_LO + (ROW_HI - ROW_LO) * (1 - (fr - Math.floor(fr)));
}

// The dome's point, its outward normal, its meridian and its tangent.
function domeFrame(el, phi) {
  const ce = Math.cos(el), se = Math.sin(el), sp = Math.sin(phi), cp = Math.cos(phi);
  const P = [DOME_RX * ce * sp, DOME_Y + DOME_RY * se, DOME_RX * ce * cp];
  let N = [ce * sp / DOME_RX, se / DOME_RY, ce * cp / DOME_RX];
  let l = len3(...N); N = N.map((v) => v / l);
  const T = [cp, 0, -sp];
  // M = N x T, so T x M = N (right-handed).
  const M = [N[1] * T[2] - N[2] * T[1], N[2] * T[0] - N[0] * T[2], N[0] * T[1] - N[1] * T[0]];
  return { P, N, T, M };
}

// The star's outline: its ten corners, found on the field's own star.
const STAR_CORNERS = Array.from({ length: 10 }, (_, k) => {
  const t = Math.PI / 2 + (k * TAU) / 10;
  let lo = 0, hi = 0.4;
  for (let n = 0; n < 40; n++) {
    const m = (lo + hi) / 2;
    if (star5(m * Math.cos(t), m * Math.sin(t), 0.205, 0.48) < 0) lo = m; else hi = m;
  }
  return [lo * Math.cos(t), lo * Math.sin(t)];
});

// Normals for an explicit mesh: each corner's faces summed.
function finishMesh(pos, idx) {
  const nrm = new Float32Array(pos.length);
  for (let k = 0; k < idx.length; k += 3) {
    const [a, b, c] = [idx[k] * 3, idx[k + 1] * 3, idx[k + 2] * 3];
    const ux = pos[b] - pos[a], uy = pos[b + 1] - pos[a + 1], uz = pos[b + 2] - pos[a + 2];
    const vx = pos[c] - pos[a], vy = pos[c + 1] - pos[a + 1], vz = pos[c + 2] - pos[a + 2];
    const n = [uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx];
    for (const q of [a, b, c]) for (let e = 0; e < 3; e++) nrm[q + e] += n[e];
  }
  for (let q = 0; q < nrm.length; q += 3) {
    const l = len3(nrm[q], nrm[q + 1], nrm[q + 2]) || 1;
    nrm[q] /= l; nrm[q + 1] /= l; nrm[q + 2] /= l;
  }
  return { pos: new Float32Array(pos), nrm, idx: new Uint32Array(idx) };
}

// ---------------------------------------------------------------- the boulders
// M139 item 4 (D40, line 3): rough boulders heaped at the foot's seen
// corners, so the foot's outline breaks well above the course top and reads
// as rock, not as a dressed slab. Each is a faceted hull, chunky planes and
// no noise, and its field is the max of the same planes, so the bake paints
// exactly the stone the mesh draws. They keep to the corners (every point
// beyond about 0.6 out on both axes), clear of the course's relief, the foot's
// crevice and section bands the tests measure, and inside the tile (0.95).
// [x, z, radius, height] on the +x side, mirrored to -x.
const BOULDER_SITES = [
  [0.84, 0.84, 0.16, 0.32],
  [0.7, 0.9, 0.115, 0.31],
  [0.9, 0.7, 0.115, 0.31],
  [0.9, -0.72, 0.11, 0.31],
];

// Each boulder's points: a jittered base ring on the ground, a mid ring
// leaning a little toward the vault and a narrow top, every point held
// inside the tile with a jittered margin so no four are flat together.
function boulderPoints(k, [cx, cz, r, h]) {
  const pts = [];
  const j = (i, e) => hash3(k * 7 + 3, i, e);
  const inX = -Math.sign(cx), inZ = -Math.sign(cz);
  // Toward the vault the rock foot rises to the course: the base points on
  // that side sit up on it, as a boulder rests on a slope.
  const cl = len2(cx, cz);
  const ring = (n, y0, y1, rr, lean, seed, seat = 0) => {
    const a0 = j(seed, 0) * TAU;
    for (let i = 0; i < n; i++) {
      const a = a0 + ((i + (j(seed + i, 1) - 0.5) * 0.5) * TAU) / n;
      const q = rr * (0.85 + 0.25 * j(seed + i, 2));
      const up = seat * Math.max(0, -(Math.cos(a) * cx + Math.sin(a) * cz) / cl);
      pts.push([cx + inX * lean + Math.cos(a) * q, mix(y0, y1, j(seed + i, 3)) + up, cz + inZ * lean + Math.sin(a) * q]);
    }
  };
  ring(5, -0.008, -0.008, r, 0, 10, 0.08);
  ring(4, 0.5 * h, 0.62 * h, r * 0.95, r * 0.1, 20);
  ring(3, 0.8 * h, h, r * 0.75, r * 0.12, 30);
  return pts.map((p, i) => {
    const lim = 0.948 - 0.006 * j(40 + i, 4);
    return [Math.sign(p[0]) * Math.min(Math.abs(p[0]), lim), p[1], Math.sign(p[2]) * Math.min(Math.abs(p[2]), lim)];
  });
}

// The convex hull of a few points, by brute force: a triple is a face when
// every other point lies behind it. Faces are wound outward.
function hull(pts) {
  const faces = [];
  const n = pts.length;
  for (let a = 0; a < n; a++) for (let b = a + 1; b < n; b++) for (let c = b + 1; c < n; c++) {
    const [p, q, s] = [pts[a], pts[b], pts[c]];
    const u = [q[0] - p[0], q[1] - p[1], q[2] - p[2]], v = [s[0] - p[0], s[1] - p[1], s[2] - p[2]];
    let nrm = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
    const l = len3(nrm[0], nrm[1], nrm[2]);
    if (l < 1e-9) continue;
    nrm = nrm.map((e) => e / l);
    let pos = 0, neg = 0;
    for (let i = 0; i < n; i++) {
      if (i === a || i === b || i === c) continue;
      const d = (pts[i][0] - p[0]) * nrm[0] + (pts[i][1] - p[1]) * nrm[1] + (pts[i][2] - p[2]) * nrm[2];
      if (d > 1e-7) pos++;
      else if (d < -1e-7) neg++;
    }
    if (pos && neg) continue;
    if (pos) faces.push({ i: [a, c, b], n: nrm.map((e) => -e), d: -(p[0] * nrm[0] + p[1] * nrm[1] + p[2] * nrm[2]) });
    else faces.push({ i: [a, b, c], n: nrm, d: p[0] * nrm[0] + p[1] * nrm[1] + p[2] * nrm[2] });
  }
  return faces;
}

const BOULDERS = (() => {
  const out = [];
  BOULDER_SITES.forEach((s, k) => {
    for (const sx of [1, -1]) {
      const site = [s[0] * sx, s[1], s[2], s[3]];
      const pts = boulderPoints(k * 2 + (sx > 0 ? 0 : 1), site);
      const faces = hull(pts);
      const c = pts.reduce((acc, p) => [acc[0] + p[0] / pts.length, acc[1] + p[1] / pts.length, acc[2] + p[2] / pts.length], [0, 0, 0]);
      const rb = Math.max(...pts.map((p) => len3(p[0] - c[0], p[1] - c[1], p[2] - c[2])));
      out.push({ pts, faces, c, rb });
    }
  });
  return out;
})();

// The boulders' field: per boulder the max of its hull planes, the nearest
// boulder wins; far from one, its bounding sphere stands in.
export function rocks(wx, wy, wz) {
  let best = 1e9;
  for (const B of BOULDERS) {
    const far = len3(wx - B.c[0], wy - B.c[1], wz - B.c[2]) - B.rb;
    if (far > 0.05 && far > best) continue;
    let d = -1e9;
    for (const f of B.faces) d = Math.max(d, wx * f.n[0] + wy * f.n[1] + wz * f.n[2] - f.d);
    best = Math.min(best, far > 0.05 ? Math.max(d, far) : d);
  }
  mat = BOULDER;
  return best;
}

// The boulders' mesh: the hull faces that can be seen, not their bottoms on
// the ground and not those buried in the rock foot, the course or the skirt.
function boulderMesh() {
  const pos = [], idx = [];
  const hidden = (p) => Math.min(footing(...p), course(...p), base(...p)) < -0.003;
  for (const B of BOULDERS) {
    const map = new Map();
    const v = (i) => {
      if (!map.has(i)) {
        pos.push(...B.pts[i]);
        map.set(i, pos.length / 3 - 1);
      }
      return map.get(i);
    };
    for (const f of B.faces) {
      if (f.n[1] < -0.5) continue;
      if (f.i.every((i) => hidden(B.pts[i]))) continue;
      idx.push(...f.i.map(v));
    }
  }
  return finishMesh(pos, idx);
}

// ---------------------------------------------------------------- the braziers
// M139: the two braziers either side of the door, modelled low and whole
// (decimated from their field they shrank to a few shards): a six-sided iron
// bowl, its coals heaped to a low cone, a four-sided twisted flame and the arm to the
// drum. Built in the sconce's own space (sconceLocal) and grown SCONCE_K
// times into the world; the field (sconces) paints them.
function sconceMesh() {
  const pos = [], idx = [];
  for (const s of [-1, 1]) {
    const r = DRUM_R * drumK(SCONCE_Y) + 0.17;
    const cx = s * r * Math.sin(SCONCE_A), cz = r * Math.cos(SCONCE_A);
    const w = ([x, y, z]) => [cx + x * SCONCE_K, SCONCE_Y + (y - 0.34) * SCONCE_K, cz + z * SCONCE_K];
    // Each face wound away from a point inside its solid.
    const tri = (a, b, c, inner) => {
      const [A, B, C] = [a, b, c].map(w);
      const u = [B[0] - A[0], B[1] - A[1], B[2] - A[2]], v = [C[0] - A[0], C[1] - A[1], C[2] - A[2]];
      const n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
      const I = w(inner);
      const out = n[0] * (A[0] + B[0] + C[0] - 3 * I[0]) + n[1] * (A[1] + B[1] + C[1] - 3 * I[1]) + n[2] * (A[2] + B[2] + C[2] - 3 * I[2]);
      const k = pos.length / 3;
      for (const P of out >= 0 ? [A, B, C] : [A, C, B]) pos.push(...P);
      idx.push(k, k + 1, k + 2);
    };
    const ring = (n, y, rad, a0 = 0) => Array.from({ length: n }, (_, i) => {
      const a = a0 + (i * TAU) / n;
      return [rad * Math.sin(a), y, rad * Math.cos(a)];
    });
    const band = (lo, hi, inner) => lo.forEach((_, i) => {
      const j = (i + 1) % lo.length;
      tri(lo[i], lo[j], hi[j], inner);
      tri(lo[i], hi[j], hi[i], inner);
    });
    const fan = (rg, apex, inner) => rg.forEach((_, i) => tri(rg[i], rg[(i + 1) % rg.length], apex, inner));
    // The bowl, a six-sided cone under its rim, the coals heaped in it.
    const rim = ring(6, 0.345, 0.088);
    const bowlIn = [0, 0.32, 0];
    fan(rim, [0, 0.385, 0], bowlIn);
    fan(rim, [0, 0.262, 0], bowlIn);
    // The flame, its base sunk in the coals, its middle ring turned a half
    // step so its faces twist up to the tip.
    const fIn = [0, 0.43, 0];
    const fLo = ring(4, 0.37, 0.032), fMid = ring(4, 0.44, 0.055, Math.PI / 4);
    band(fLo, fMid, fIn);
    fan(fMid, [0.012 * s, 0.555, 0], fIn);
    // The iron arm from under the bowl back to the drum, a three-sided bar
    // with its flat side down.
    const ix = -s * Math.sin(SCONCE_A), iz = -Math.cos(SCONCE_A);
    const p0 = [0, 0.29, 0], p1 = [ix * 0.17, 0.25, iz * 0.17];
    const h = 0.015, side2 = [iz, 0, -ix];
    const sq = (p) => [[0, 1], [0.87, -0.5], [-0.87, -0.5]].map(([a, b]) =>
      [p[0] + side2[0] * a * h, p[1] + b * h, p[2] + side2[2] * a * h]);
    const mid = [(p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, (p0[2] + p1[2]) / 2];
    band(sq(p0), sq(p1), mid);
  }
  return finishMesh(pos, idx);
}

function lidMesh() {
  const pos = [], idx = [];
  const v = (p) => (pos.push(p[0], p[1], p[2]), pos.length / 3 - 1);
  const quad = (a, b, c, d) => idx.push(a, b, c, a, c, d);
  const add = (p, ...ts) => ts.reduce((q, [d, s]) => [q[0] + d[0] * s, q[1] + d[1] * s, q[2] + d[2] * s], p);
  const ring = (n, f) => Array.from({ length: n }, (_, i) => v(f((i * TAU) / n)));
  const band = (lo, hi) => { for (let i = 0; i < lo.length; i++) { const j = (i + 1) % lo.length; quad(lo[i], lo[j], hi[j], hi[i]); } };

  // The shell: four rows of tiles, each a band from its proud lower edge up
  // to a low top tucked under the next row's edge, then the cap to the apex.
  const COLS = 16, rh = ROW_TOP / ROW_N;
  const els = [];
  for (let r = 0; r < ROW_N; r++) els.push([r * rh, ROW_HI], [(r + 1) * rh - ROW_EPS, ROW_LO]);
  els.push([ROW_TOP, ROW_LO]);
  const rings = els.map(([el, h]) => ring(COLS, (phi) => { const f = domeFrame(el, phi); return add(f.P, [f.N, h]); }));
  for (let k = 0; k + 1 < rings.length; k++) band(rings[k], rings[k + 1]);
  const apex = v([0, DOME_Y + DOME_RY + ROW_LO, 0]);
  const top = rings[rings.length - 1];
  for (let i = 0; i < COLS; i++) idx.push(top[i], top[(i + 1) % COLS], apex);

  // The ribs: raised gold bands, a little narrower on top, from the rim to
  // the collar, their upper end closed.
  const SEC = [[-0.032, -0.004], [-0.025, 0.05], [0.025, 0.05], [0.032, -0.004]];
  for (const a of RIBS) {
    const st = RIB_EL.map((el) => { const f = domeFrame(el, a); return SEC.map(([w, h]) => v(add(f.P, [f.T, w], [f.N, h]))); });
    for (let j = 0; j + 1 < st.length; j++) for (let k = 0; k < 3; k++) quad(st[j][k], st[j][k + 1], st[j + 1][k + 1], st[j + 1][k]);
    const e = st[st.length - 1];
    idx.push(e[0], e[1], e[2], e[0], e[2], e[3]);
  }

  // The rim: a closed ring, upright outside, its top bevelled in to the
  // dome, its underside shut (it shows when the lid stands open).
  const RS = 24;
  const prof = [[RIM_R, RIM_Y0], [RIM_R, RIM_Y1], RIM_IN];
  const rr = prof.map(([r, y]) => ring(RS, (t) => [r * Math.sin(t), y, r * Math.cos(t)]));
  band(rr[0], rr[1]);
  band(rr[1], rr[2]);
  for (let i = 1; i + 1 < RS; i++) idx.push(rr[0][0], rr[0][i + 1], rr[0][i]);

  // A block boss where each rib comes down onto the rim.
  for (const a of RIBS) {
    const R = [Math.sin(a), 0, Math.cos(a)], T = [Math.cos(a), 0, -Math.sin(a)];
    const at = (rh2, th, y) => [[-th, -rh2], [-th, rh2], [th, rh2], [th, -rh2]].map(([t, r]) => v([R[0] * (BOSS_R + r) + T[0] * t, y, R[2] * (BOSS_R + r) + T[2] * t]));
    const b = at(0.024, 0.045, BOSS_Y0), t = at(0.016, 0.036, BOSS_Y1);
    band(b, t);
    idx.push(t[0], t[1], t[2], t[0], t[2], t[3]);
  }

  // The crown: a collar, the ball on it, a stem up to the star.
  const [[c0r, c0y], [c1r, c1y]] = COLLAR;
  const cb = ring(8, (t) => [c0r * Math.sin(t), c0y, c0r * Math.cos(t)]);
  const ct = ring(8, (t) => [c1r * Math.sin(t), c1y, c1r * Math.cos(t)]);
  band(cb, ct);
  for (let i = 1; i + 1 < 8; i++) idx.push(ct[0], ct[i], ct[i + 1]);
  const [by, br] = BALL;
  const bt = v([0, by + br, 0]), bb = v([0, by - br, 0]);
  const bu = ring(6, (t) => [br * 0.866 * Math.sin(t), by + br * 0.5, br * 0.866 * Math.cos(t)]);
  const bl = ring(6, (t) => [br * 0.866 * Math.sin(t + TAU / 12), by - br * 0.5, br * 0.866 * Math.cos(t + TAU / 12)]);
  for (let i = 0; i < 6; i++) {
    const j = (i + 1) % 6;
    idx.push(bu[i], bu[j], bt, bl[j], bl[i], bb);
    idx.push(bl[i], bl[j], bu[j], bl[i], bu[j], bu[i]);
  }
  const sb = ring(4, (t) => [0.025 * Math.sin(t), by + br * 0.6, 0.025 * Math.cos(t)]);
  const sTop = ring(4, (t) => [0.025 * Math.sin(t), STAR_Y, 0.025 * Math.cos(t)]);
  band(sb, sTop);

  // The star: a ten-cornered gem with a point front and back, tipped back
  // as the field tips it (35 degrees), so the play camera sees its face.
  const ca = 0.82, sa = 0.57;
  const star = ([px, ly], lz) => [px, STAR_Y + ly * ca + lz * sa, -ly * sa + lz * ca];
  const o = STAR_CORNERS.map((c) => v(star(c, 0)));
  const f = v(star([0, 0], 0.075)), bk = v(star([0, 0], -0.075));
  for (let k = 0; k < 10; k++) {
    const n = (k + 1) % 10;
    idx.push(f, o[k], o[n], bk, o[n], o[k]);
  }

  // The lid's space to the world's.
  for (let q = 0; q < pos.length; q += 3) {
    pos[q] *= KX_LID;
    pos[q + 1] = TOP + (pos[q + 1] - DOME_Y) * KY_LID;
    pos[q + 2] *= KX_LID;
  }
  return finishMesh(pos, idx);
}

// --------------------------------------------------------------- the hoard

const COIN_LIST = (() => {
  const out = [];
  for (let i = 0; i < 46; i++) {
    const a = hash2(i, 1) * TAU;
    const t = Math.sqrt(hash2(i, 2)) * 0.92;
    const x = Math.sin(a) * 0.42 * t, z = Math.cos(a) * 0.42 * t;
    const y = CAV_Y + 0.235 * Math.sqrt(Math.max(0, 1 - t * t)) + 0.005;
    // Tilted to the mound, then jumbled.
    let nx = x / (0.42 * 0.42) * 0.235 * 0.9 + (hash2(i, 3) - 0.5) * 0.9;
    let ny = 1;
    let nz = z / (0.42 * 0.42) * 0.235 * 0.9 + (hash2(i, 4) - 0.5) * 0.9;
    const l = len3(nx, ny, nz);
    out.push([x, y, z, nx / l, ny / l, nz / l]);
  }
  return out;
})();

function coin(x, y, z, c) {
  const px = x - c[0], py = y - c[1], pz = z - c[2];
  const h = px * c[3] + py * c[4] + pz * c[5];
  const rx = px - c[3] * h, ry = py - c[4] * h, rz = pz - c[5] * h;
  const r = len3(rx, ry, rz) - 0.036;
  const t = Math.abs(h) - 0.006;
  return Math.min(Math.max(r, t), 0) + len2(Math.max(r, 0), Math.max(t, 0)) - 0.002;
}

export function hoard(wx, wy, wz) {
  D = 1e9;
  M = COINS;
  const [x, y, z] = drumSpace(wx, wy, wz);
  SCL = Math.min(KX_DRUM, KY_DRUM);
  const mound = smin(
    ellipsoid(x, y - CAV_Y, z, 0.44, 0.235, 0.44),
    cylY(x, y, z, CAV_R - 0.005, CAV_Y - 0.01, CAV_Y + 0.07, 0.01),
    0.04,
  ) - 0.004 * (DET * noise3(x * 45, y * 45, z * 45) + 0.6);
  // Closed by a floor inside the drum, so the heap has no open edge to
  // hold its triangles.
  U(Math.max(mound, CAV_Y - 0.005 - y), COINS);
  // The coins are carving: the bake paints them onto the mound, the game
  // mesh keeps the heap, the bars and the gem.
  if (mound < 0.06 && DET > 0) {
    for (const c of COIN_LIST) {
      const dc = len3(x - c[0], y - c[1], z - c[2]);
      if (dc - 0.045 > D) continue;
      U(coin(x, y, z, c), COINS);
    }
  }
  // Gold bars stacked on the heap.
  const bars = [[-0.12, 0.745, 0.08, 0.5], [0.05, 0.765, -0.1, -0.3], [-0.04, 0.8, -0.01, 0.15]];
  for (const [bx, by, bz, a] of bars) {
    const c = Math.cos(a), s = Math.sin(a);
    const lx = (x - bx) * c - (z - bz) * s, lz = (x - bx) * s + (z - bz) * c, ly = y - by;
    if (len3(lx, ly, lz) > 0.2) continue;
    // Tapered: narrower at the top.
    const taper = 1 - clamp((ly + 0.025) / 0.05, 0, 1) * 0.25;
    U(roundBox(lx / taper, ly, lz / taper, 0.1, 0.022, 0.04, 0.01) * taper, GOLD);
  }
  // A great round-cut gem on the top.
  const gx = x - 0.13, gy = y - 0.79, gz = z - 0.12;
  if (len3(gx, gy, gz) < 0.12) {
    const oct = (Math.abs(gx) + Math.abs(gy) * 1.25 + Math.abs(gz)) * 0.57735 - 0.05;
    U(Math.max(sphere(gx, gy, gz, 0.065), oct), GEM);
  }
  SCL = 1;
  mat = M;
  return D;
}

// ----------------------------------------------------------- the door (M139)
// FULL's door is its own part, modelled as an explicit mesh (M139 item 1): a
// closed iron disc, domed a little, inside a bevelled brass frame with gold
// bolts, and a brass wheel on four spokes round a gold boss, with the
// Vault's star above it. The base keeps only the voussoirs at FULL; below
// FULL its field draws the whole door. The field below matches the mesh, so
// the bake paints each piece in its own metal.
const DF_IN = 0.194, DF_OUT = 0.25, DF_Z0 = 0.572, DF_Z1 = 0.612, DF_BEV = 0.006, DF_BACK = 0.44;
const DW_IN = 0.064, DW_OUT = 0.092, DW_Z0 = 0.612, DW_Z1 = 0.637, DW_BEV = 0.008;
const DS_Y = 0.158, DS_R = 0.038;

// The door's local space to the world: the drum's carving space, but grown
// by one even factor across, so the disc stands flat and upright and does
// not lean back with the drum's foot (M139: a closed, flat disc). Its frame
// runs back into the drum, so no gap shows where the foot draws in.
const KX_DOOR = 2.05;
function doorWorld(x, y, z) {
  return [x * KX_DOOR, Y0 + (y - Y0) * KY_DRUM, z * KX_DOOR];
}

export function doorPart(wx, wy, wz) {
  D = 1e9;
  M = IRON;
  const x = wx / KX_DOOR, y = Y0 + (wy - Y0) / KY_DRUM, z = wz / KX_DOOR;
  SCL = KX_DOOR;
  const dy = y - DOOR_Y;
  const rr = len2(x, dy);
  U(Math.max(rr - DOOR_R, sphere(x, dy, z + 0.28, 0.9), 0.5 - z), IRON);
  U(roundBox(rr - (DF_IN + DF_OUT) / 2, z - (DF_BACK + DF_Z1) / 2, 0, (DF_OUT - DF_IN) / 2, (DF_Z1 - DF_BACK) / 2, 1, DF_BEV), BRASS);
  if (Math.abs(rr - 0.222) < 0.05) {
    const k = Math.round(Math.atan2(x, dy) / (TAU / 8)) * (TAU / 8);
    U(sphere(x - Math.sin(k) * 0.222, dy - Math.cos(k) * 0.222, z - DF_Z1, 0.016), GOLD);
  }
  U(roundBox(rr - (DW_IN + DW_OUT) / 2, z - (DW_Z0 + DW_Z1) / 2, 0, (DW_OUT - DW_IN) / 2, (DW_Z1 - DW_Z0) / 2, 1, DW_BEV), BRASS);
  let sp = 1e9;
  for (let k = 0; k < 4; k++) {
    const a = k * Math.PI / 2 + Math.PI / 4;
    sp = Math.min(sp, capsule(x, dy, z, 0, 0, 0.625, Math.sin(a) * 0.07, Math.cos(a) * 0.07, 0.625, 0.008));
  }
  U(sp, BRASS);
  U(Math.max(len2(x, dy) - 0.03 * (0.66 - z) / 0.045, 0.615 - z, z - 0.66), GOLD);
  U(smax(star5(x, dy - DS_Y, DS_R, 0.48), Math.abs(z - 0.611) - 0.011, 0.006), GOLD);
  SCL = 1;
  mat = M;
  return D;
}

function doorMesh() {
  const pos = [], idx = [];
  // The frame's lowest points sit on the threshold: held above the foot
  // line (D20 measures the foot below y .25), as the old door's bounds did.
  const v = (p) => {
    const w = doorWorld(p[0], DOOR_Y + p[1], p[2]);
    w[1] = Math.max(w[1], 0.26);
    return pos.push(...w), pos.length / 3 - 1;
  };
  const L = [];
  const lv = (p) => (L.push(p), v(p));
  // Each face is wound to face `want` (in the door's space), so the winding
  // never depends on how a band was listed.
  const face = (ids, want) => {
    const [a, b, c] = ids.map((i) => L[i]);
    const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], w = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
    const n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
    const ok = n[0] * want[0] + n[1] * want[1] + n[2] * want[2] >= 0;
    const t = ok ? ids : [ids[0], ...ids.slice(1).reverse()];
    for (let i = 1; i + 1 < t.length; i++) idx.push(t[0], t[i], t[i + 1]);
  };
  const R = (a) => [Math.sin(a), Math.cos(a), 0];
  const at = (cx, cy, r, a, z) => [cx + Math.sin(a) * r, cy + Math.cos(a) * r, z];
  // A ring swept round (cx, cy) through a profile of [r, z] points, from
  // its inner back edge over its face to its outer back edge.
  const sweep = (n, cx, cy, prof) => {
    const rings = prof.map(([r, z]) => Array.from({ length: n }, (_, i) => lv(at(cx, cy, r, (i * TAU) / n, z))));
    for (let p = 0; p + 1 < prof.length; p++) {
      const dr = prof[p + 1][0] - prof[p][0], dz = prof[p + 1][1] - prof[p][1];
      for (let i = 0; i < n; i++) {
        const j = (i + 1) % n, a = ((i + 0.5) * TAU) / n, r = R(a);
        // The face's outward normal in the profile's plane: (-dz, dr).
        const want = [-r[0] * dz, -r[1] * dz, dr];
        face([rings[p][i], rings[p][j], rings[p + 1][j], rings[p + 1][i]], want);
      }
    }
  };
  // The leaf: a shallow cone, its edge under the frame.
  const N = 16;
  const c = lv([0, 0, 0.62]);
  const edge = Array.from({ length: N }, (_, i) => lv(at(0, 0, 0.2, (i * TAU) / N, 0.5975)));
  for (let i = 0; i < N; i++) face([c, edge[i], edge[(i + 1) % N]], [0, 0, 1]);
  // The frame, bevelled on both edges of its face.
  sweep(N, 0, 0, [[DF_IN, DF_Z0], [DF_IN + DF_BEV, DF_Z1], [DF_OUT - DF_BEV, DF_Z1], [DF_OUT, DF_Z0], [DF_OUT, DF_BACK]]);
  // Eight gold bolts on the frame, each a low pyramid.
  for (let k = 0; k < 8; k++) {
    const a = (k * TAU) / 8, [cx, cy] = [Math.sin(a) * 0.222, Math.cos(a) * 0.222];
    const top = lv([cx, cy, DF_Z1 + 0.02]);
    const b = [0, 1, 2, 3].map((q) => lv(at(cx, cy, 0.016, a + Math.PI / 4 + (q * Math.PI) / 2, DF_Z1 - 0.002)));
    for (let q = 0; q < 4; q++) {
      const m = R(a + Math.PI / 2 + (q * Math.PI) / 2);
      face([b[q], b[(q + 1) % 4], top], [m[0], m[1], 0.6]);
    }
  }
  // The wheel and its four spokes.
  sweep(8, 0, 0, [[DW_IN, DW_Z0], [DW_IN + DW_BEV, DW_Z1], [DW_OUT - DW_BEV, DW_Z1], [DW_OUT, DW_Z0]]);
  for (let k = 0; k < 4; k++) {
    const a = k * Math.PI / 2 + Math.PI / 4, r = R(a), t = [Math.cos(a), -Math.sin(a), 0], w = 0.009;
    const P = (s, side, z) => lv([r[0] * s + t[0] * w * side, r[1] * s + t[1] * w * side, z]);
    const [a0, a1, b0, b1] = [P(0.02, -1, 0.633), P(0.066, -1, 0.633), P(0.02, 1, 0.633), P(0.066, 1, 0.633)];
    const [c0, c1, d0, d1] = [P(0.02, -1, 0.616), P(0.066, -1, 0.616), P(0.02, 1, 0.616), P(0.066, 1, 0.616)];
    face([a0, a1, b1, b0], [0, 0, 1]);
    face([c0, c1, a1, a0], [-t[0], -t[1], 0]);
    face([b0, b1, d1, d0], [t[0], t[1], 0]);
  }
  // The gold boss, a six-sided cone.
  const tip = lv([0, 0, 0.66]);
  const boss = Array.from({ length: 6 }, (_, i) => lv(at(0, 0, 0.03, (i * TAU) / 6, 0.615)));
  for (let i = 0; i < 6; i++) {
    const m = R(((i + 0.5) * TAU) / 6);
    face([boss[i], boss[(i + 1) % 6], tip], [m[0], m[1], 1]);
  }
  // The star above the wheel, its front a low pyramid on its ten corners.
  const sc = lv([0, DS_Y, 0.622]);
  const s = DS_R / 0.205;
  const corners = STAR_CORNERS.map(([px, py]) => lv([px * s, DS_Y + py * s, 0.6]));
  for (let i = 0; i < corners.length; i++) face([sc, corners[i], corners[(i + 1) % corners.length]], [0, 0, 1]);
  return finishMesh(pos, idx);
}

export const PARTS = {
  Footing: { sdf: footing, min: [-1.02, -0.02, -1.02], max: [1.02, 0.3, 1.02] },
  Rocks: { sdf: rocks, mesh: boulderMesh, min: [-0.96, -0.02, -0.96], max: [0.96, 0.36, 0.96] },
  Course: { sdf: course, mesh: courseMesh, meshLow: () => courseMesh(true), min: [-0.95, 0.02, -0.95], max: [0.95, 0.26, 0.95] },
  Base: { sdf: base, sdfLow: baseLow, min: [-1.4, BASE_CUT - 0.04, -1.4], max: [1.4, TOP + 0.12, 1.4] },
  Sconce: { sdf: sconces, mesh: sconceMesh, min: [-1.25, 0.45, 0.6], max: [1.25, 1.45, 1.65] },
  Drum: { sdf: drumShell, mesh: drumShellMesh, meshLow: () => drumShellMesh(true), min: [-1.35, 0.45, -1.35], max: [1.35, 1.75, 1.35] },
  Door: { sdf: doorPart, mesh: doorMesh, min: [-0.62, 0.3, 0.7], max: [0.62, 1.7, 1.5] },
  Lid: { sdf: lidFull, sdfLow: lid, mesh: lidMesh, min: [-1.5, TOP - 0.14, -1.52], max: [1.5, TOP + 1.95, 1.5] },
  Hoard: { sdf: hoard, min: [-1.04, TOP - 0.85, -1.04], max: [1.04, TOP + 0.35, 1.04] },
};

// The open look's lid space and the shut model's occluders, for the bake.
// `low`: the levels below FULL, whose core is uncut behind the plain band.
export function occluder(part, wx, wy, wz, low = false) {
  const [x, y, z] = drumSpace(wx, wy, wz);
  const b = low ? baseLow : base;
  if (part === 'Hoard' || (len2(x, z) < CAV_R + 0.02 && y > CAV_Y - 0.02 && y < DOME_Y + 0.01 && part === 'Base')) {
    return Math.min(b(wx, wy, wz), hoard(wx, wy, wz));
  }
  return Math.min(footing(wx, wy, wz), low ? 1e9 : rocks(wx, wy, wz), course(wx, wy, wz), b(wx, wy, wz), (low ? lid : lidFull)(wx, wy, wz), drumShell(wx, wy, wz),
    low ? 1e9 : doorPart(wx, wy, wz), low ? 1e9 : sconces(wx, wy, wz));
}
// ---------------------------------------------------------------- the paint

const hex = (h) => [parseInt(h.slice(1, 3), 16) / 255, parseInt(h.slice(3, 5), 16) / 255, parseInt(h.slice(5, 7), 16) / 255];
const lerp3 = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];

// Heart's palette (client/world/kit_style.gd), pushed brighter and given a
// light, a mid and a shadow tone each, as a painter would mix them. The game
// tints this one bake to every realm (WorldModel); WORLD_REALM=tidehold paints
// the tidehold palette instead, only for the comparison of hero-piece.md's
// question 1 (export_world.mjs --realm).
const PAL = {
  // The rock foot in the realm's own rock (RealmPalette heart "rock" #9C8A7A),
  // toned as GR1's relief toned its outcrops (ground_relief_grid.gd, _rock):
  // crown lightened 0.16, shoulder darkened 0.04, crevice darkened 0.55, so
  // the vault's foot and the ground's rocks read as one stone (WM1-R26).
  [PAD]: [hex('#AC9D8F'), hex('#968475'), hex('#463E37')],
  // The heaped boulders (M139 item 4): GR1's darker outcrop stone, so they
  // read as rock against the lilac course, not as more dressed slabs.
  [BOULDER]: [hex('#A39689'), hex('#6E6055'), hex('#3A322C')],
  [PLINTH]: [hex('#D6C6CC'), hex('#A893A6'), hex('#5E4C6C')],
  [STONE]: [hex('#FFF0D2'), hex('#F0CC9C'), hex('#A87462')],
  [BRASS]: [hex('#FFE59A'), hex('#E0A63E'), hex('#8E4F22')],
  [GOLD]: [hex('#FFF6BE'), hex('#FFC531'), hex('#B4621A')],
  [IRON]: [hex('#B0A8D2'), hex('#6A6088'), hex('#2C2440')],
  // A deep plum, quieter than the gem, so the star is the one accent.
  [ROOF]: [hex('#B4589A'), hex('#6A2660'), hex('#2C0A30')],
  [GEM]: [hex('#FFE0F6'), hex('#FF5ECB'), hex('#9A1880')],
  [FIRE]: [hex('#FFF7C0'), hex('#FFB23A'), hex('#FF5A1E')],
  [DARK]: [hex('#5A4A6E'), hex('#3A2E4C'), hex('#1E1628')],
  [COINS]: [hex('#FFF4B0'), hex('#FFC93A'), hex('#B86818')],
  [COALS]: [hex('#FFD060'), hex('#FF6A1A'), hex('#6A1A10')],
};

const TIDEHOLD = {
  [PLINTH]: [hex('#BFD0D4'), hex('#8EA2AC'), hex('#4A5A74')],
  [STONE]: [hex('#F4FFFC'), hex('#D2E8E6'), hex('#7A92A6')],
  [ROOF]: [hex('#4AB8C8'), hex('#1F7F95'), hex('#0C3248')],
  [GEM]: [hex('#DFFBFF'), hex('#3CC6D8'), hex('#10708A')],
};
if (typeof process !== 'undefined' && process.env.WORLD_REALM === 'tidehold') Object.assign(PAL, TIDEHOLD);

// How much each material glows. Glows under one half take the realm's
// accent in the game (the gems); fires above it keep their own colour.
export const EMIT = { [FIRE]: 1.0, [COALS]: 0.8, [GEM]: 0.48, [COINS]: 0.12 };

const SHADE = hex('#5C4A9C'); // the violet of the toon ramp's shadow
// The dressed course is rock (M138): its shade and its joints darken to a
// grey of GR1's rock, not to the wall's violet, so it reads as one stone
// with the foot under it.
const ROCK_SHADE = hex('#5A5250');
// The baked key light comes from where the game's sun stands at noon
// (RealmPalette LIGHTS' 12, 20, 8 turned by world_look.gd's SUN_ROUND, 70
// degrees: from above it stands 25 degrees to the left of straight ahead),
// so the paint's lit side, the sun's lit side and the thrown shadow agree.
// The vault is round and never turned, so its bake can carry the sun.
const LX = -6.1, LY = 20, LZ = 13.1; // normalised below
const LL = len3(LX, LY, LZ);
const VX = 0, VY = 0.72, VZ = 0.69; // the play camera's view, from above and in front
// The form light the painter shades by (sheet line 2: three tones from one
// light at the upper left). The sun stands nearly behind the play camera, so
// shading by it alone leaves the vault's seen side all lit and its shade
// side only a sliver at the right; the painter's light keeps the sun's side
// (left) but stands lower and further round, so the right third of the
// dome and drum turns to shade. The metals' highlight stays on the sun.
const FX = -0.7, FY = 0.6, FZ = 0.39;
const FL = len3(FX, FY, FZ);

// What the paint knows about a surface point.
//   m: material, (x,y,z) point, (nx,ny,nz) normal, ao in [0,1] (1 open),
//   cx: convexity in [0,1] (1 a sharp outer edge).
// Returns [r, g, b] in 0..1, then the tint mask's four channels: wall
// (stone and plinth), roof, trim (brass and gold) and glow (EMIT).
// On the dome the gold of the ribs is painted from their own lines, not from
// which surface a texel was pulled onto: the low mesh cannot follow the
// ribs' edges, and the pull would leave them ragged and fringed.
// Returns the offset across the nearest rib's centre line, scaled to -1..1
// over its band (with the rib's direction across), or null off the ribs.
function onRib(x, z, band) {
  for (const a of RIBS) {
    const s = Math.sin(a), c = Math.cos(a);
    if (x * s + z * c < 0) continue;
    const across = x * c - z * s;
    if (Math.abs(across) < band) return { u: across / band, c, s };
  }
  return null;
}

export function paint(m, x, y, z, nx, ny, nz, ao, cx, ox = x, oy = y, oz = z) {
  const lx = x / KX_LID, ly = DOME_Y + (y - TOP) / KY_LID, lz = z / KX_LID;
  if ((m === ROOF || m === GOLD) && ly > DOME_Y + 0.062 && !(ly > 1.15 + CROWN_DY && len2(lx, lz) < 0.16)) {
    // Within a rib's band and a little beyond, the light follows a smooth
    // rounded band on the dome, not the flanks the texel happened to land on.
    const r = onRib(ox / KX_LID, oz / KX_LID, 0.05);
    m = r && Math.abs(r.u) < 0.66 ? GOLD : ROOF;
    if (r) {
      let ex = lx / (DOME_RX * DOME_RX), ey = (ly - DOME_Y) / (DOME_RY * DOME_RY), ez = lz / (DOME_RX * DOME_RX);
      ex /= KX_LID; ey /= KY_LID; ez /= KX_LID;
      const el = len3(ex, ey, ez) || 1;
      const tilt = m === GOLD ? 0.7 * (r.u / 0.66) : 0;
      let qx = ex / el + r.c * tilt, qy = ey / el, qz = ez / el - r.s * tilt;
      const ql = len3(qx, qy, qz) || 1;
      nx = qx / ql; ny = qy / ql; nz = qz / ql;
    }
  }
  // The rock's top is at ROCK_TOP: a texel tagged rock above that is the
  // foot of a buttress or of the course, nearest to the rock, and takes
  // their stone.
  if (m === PAD && y > ROCK_TOP + 0.025) m = PLINTH;
  const pal = PAL[m] || PAL[STONE];
  // The grown parts' patterns follow their carving space (D20).
  const [dx, dy, dz] = drumSpace(x, y, z);
  // The modelled joints (D40) are drawn where the game mesh has them: from
  // the low mesh's own point, so the bake's projection onto the detailed
  // surface cannot slide a joint off its groove.
  const [jx, jy, jz] = drumSpace(ox, oy, oz);
  const ndl = (nx * FX + ny * FY + nz * FZ) / FL;
  // A soft wrap light, never black: the painter's form shading.
  let t = clamp(0.5 + 0.5 * ndl, 0, 1);
  // Broad brush blotches.
  const blot = fbm3(x * 6.0, y * 6.0, z * 6.0, 3) * 0.5 + fbm3(x * 19, y * 19, z * 19, 2) * 0.22;
  let roof = 0, emit = EMIT[m] || 0;
  let base, rockCourse = false;
  switch (m) {
    case PAD: {
      // The rock foot (M138 item 3): GR1's rock, each boulder its own tone
      // between the shoulder and a darker stone, only its sky-facing top
      // lightened, dark in its crevices, earth at its foot and the realm's
      // grass tucked in tufts along the ground and up the cracks.
      const c = rockCell(ox, oy, oz);
      base = lerp3(pal[1], hex('#76675B'), clamp(c.id * 1.3 - 0.15, 0, 1));
      base = lerp3(base, pal[0], smoothstep(0.45, 0.95, ny) * 0.15);
      const crev = 1 - smoothstep(0.004, 0.03, c.e);
      base = lerp3(base, pal[2], crev * 0.8);
      if (noise3(x * 90, y * 90, z * 90) > 0.5) base = lerp3(base, pal[2], 0.25);
      // The ground's earth (GR1's skirt) stains the lowest band.
      base = lerp3(base, hex('#5E4A39'), (1 - smoothstep(0.0, 0.045, y + fbm3(x * 9, 0, z * 9, 2) * 0.03)) * 0.6);
      // Grass tufts: blades of uneven height from the ground line, and grass
      // in the low cracks.
      const tuft = 0.02 + 0.06 * smoothstep(-0.15, 0.4, fbm3(x * 8, 0, z * 8, 2));
      const blade = 0.5 + 0.5 * noise3(x * 150, y * 6, z * 150);
      const g = Math.max(1 - smoothstep(tuft * (0.45 + 0.75 * blade) - 0.006, tuft * (0.45 + 0.75 * blade), y),
        crev * (1 - smoothstep(0.05, 0.1, y)) * smoothstep(0.1, 0.5, fbm3(x * 7, y * 7, z * 7, 2) + 0.4));
      const grass = lerp3(hex('#4C6A36'), hex('#6F9452'), blade * smoothstep(0.0, 0.05, y));
      base = lerp3(base, grass, g * 0.9);
      break;
    }
    case BOULDER: {
      // M139 item 4: each boulder a darker stone than the foot, toned by a
      // broad noise so no two read alike, its sky-facing planes lighter so
      // the facets read chunky, earth at its foot and grass tucked against it.
      base = lerp3(PAL[PAD][1], pal[1], clamp(0.35 + 0.8 * fbm3(x * 5, y * 5, z * 5, 2), 0, 1));
      base = lerp3(base, PAL[PAD][0], smoothstep(0.35, 0.95, ny) * 0.55);
      if (noise3(x * 80, y * 80, z * 80) > 0.55) base = lerp3(base, pal[2], 0.25);
      base = lerp3(base, hex('#5E4A39'), (1 - smoothstep(0.0, 0.05, y + fbm3(x * 9, 0, z * 9, 2) * 0.03)) * 0.7);
      const tuft = 0.025 + 0.05 * smoothstep(-0.2, 0.4, fbm3(x * 8, 0, z * 8, 2));
      const blade = 0.5 + 0.5 * noise3(x * 150, y * 6, z * 150);
      const g = 1 - smoothstep(tuft * (0.45 + 0.75 * blade) - 0.006, tuft * (0.45 + 0.75 * blade), y);
      base = lerp3(base, lerp3(hex('#4C6A36'), hex('#6F9452'), blade * smoothstep(0.0, 0.05, y)), g * 0.9);
      break;
    }
    case PLINTH:
    case STONE: {
      base = pal[1];
      const top = smoothstep(0.3, 0.9, ny);
      base = lerp3(base, pal[0], top * 0.6);
      // Each block its own tone; on the drum the tones and the dark joints
      // follow the carved blocks, and each block's face is lighter in its
      // middle, sun-bleached, than at its worn edges.
      const vs = voussoir(jx, jy - DOOR_Y);
      if (m === STONE && jz > 0.45 && vs.rr > VOUS_IN - 0.01 && vs.rr < VOUS_OUT + 0.03 &&
          len2(jx, jz) > DRUM_R + 0.004) {
        // The door's frame stones: paler, dressed, each its own tone.
        base = lerp3(pal[0], pal[1], vs.id * 0.6);
        base = lerp3(base, hex('#F2E6E2'), (vs.k === 0 ? 0.35 : 0.15) * smoothstep(0.01, 0.04, vs.e));
        base = lerp3(base, [pal[2][0] * 0.45, pal[2][1] * 0.38, pal[2][2] * 0.45], (1 - smoothstep(0.004, 0.016, vs.e)) * 0.85);
      } else if (m === STONE) {
        // The courses' blocks (M138): the tone and the joints come from the
        // same layout as the modelled blocks, from the low mesh's own point,
        // so each dark joint lies in its modelled cut. Above and below the
        // courses (the bands' stone, the buttresses) the old layout stays.
        const rl = len2(ox, oz), rd = shellR(oy);
        const inCourses = oy > SHELL_COURSES[0][0] - 0.01 && oy < SHELL_COURSES[2][1] + 0.01;
        const sh = inCourses ? shellAt(ox, oy, oz) : null;
        let b;
        if (sh && rl > rd + SHELL_OUT + 0.012) {
          // Proud stone (the buttresses): its own blocks, its level joints.
          b = { e: sh.dv, id: hash2(Math.round(Math.atan2(ox, oz) / (Math.PI / 3)) + 60, sh.c) };
        } else if (sh) {
          b = sh;
        } else {
          b = drumBlock(jx, jy, jz);
        }
        // Bold enough to read at the play camera, where the drum is small.
        base = lerp3(base, b.id > 0.5 ? pal[0] : pal[2], Math.abs(b.id - 0.5) * 0.75);
        base = lerp3(base, pal[0], smoothstep(0.025, 0.07, b.e) * 0.3);
        // The third size of detail (sheet line 5): a hairline crack across
        // some blocks, and chipped corners, fresh stone with a dark lip.
        const jc = [pal[2][0] * 0.55, pal[2][1] * 0.42, pal[2][2] * 0.55];
        if (sh && sh.block) {
          const k = hash2(Math.floor(sh.id * 997), 7);
          if (k > 0.5 && b.e > 0.018) {
            const cl = Math.abs(fbm3(jx * 9 + k * 7, jy * 13, jz * 9, 2) + (k - 0.75) * 0.4);
            base = lerp3(base, jc, (1 - smoothstep(0.008, 0.022, cl)) * 0.75);
          }
          const cd = len2(sh.du, sh.dv);
          if (cd < 0.045 && hash2(Math.floor(sh.id * 997) + (jy > 1 ? 3 : 0), Math.sign(jx) + 5) > 0.45) {
            base = lerp3(base, pal[0], (1 - smoothstep(0.024, 0.03, cd)) * 0.6);
            base = lerp3(base, jc, smoothstep(0.026, 0.031, cd) * (1 - smoothstep(0.034, 0.04, cd)) * 0.75);
          }
        }
        // A dark core where the joint is cut, and a soft shoulder: warm,
        // so the drum keeps its colour at the play camera.
        const joint = 1 - smoothstep(0.012, 0.03, b.e);
        base = lerp3(base, jc, joint * 0.9);
        // Deep in a joint, between the blocks, the core is in shade.
        if (sh && sh.block && rl > rd - 0.03 && rl < rd + SHELL_OUT) {
          const deep = clamp((rd + SHELL_OUT - rl) / 0.06, 0, 1);
          base = lerp3(base, [pal[2][0] * 0.4, pal[2][1] * 0.32, pal[2][2] * 0.42], deep * 0.45);
        }
      } else {
        // The plinth's square blocks take their tones and joints from its
        // carving; the skirt's courses from their angle.
        const jd = [pal[2][0] * 0.55, pal[2][1] * 0.5, pal[2][2] * 0.55];
        if (y < COURSE_Y1 + 0.005 && Math.max(Math.abs(x), Math.abs(z)) > SKIRT_A + 0.01) {
          // The dressed course is GR1's rock, dressed (M138 item 3): each
          // block its own warm grey between the heart rock and a darker
          // stone, its top a little lighter, dark joints, worn speckle. It
          // stays rock in every realm (no wall tint).
          rockCourse = true;
          const rk = PAL[PAD];
          const b = courseBlock(ox, oz);
          base = lerp3(hex('#8C8476'), b.id > 0.5 ? rk[1] : hex('#6C665A'), Math.abs(b.id - 0.5) * 1.4);
          base = lerp3(base, rk[0], top * 0.3);
          base = lerp3(base, [rk[2][0] * 0.8, rk[2][1] * 0.8, rk[2][2] * 0.8], (1 - smoothstep(0.006, 0.03, b.e)) * 0.85);
          if (noise3(x * 80, y * 80, z * 80) > 0.45) base = lerp3(base, rk[2], 0.2);
        } else {
          // The skirt's blocks, as its modelled joints cut them.
          const lowC = oy < SKIRT_JOINT_Y;
          const st = Math.PI / 8, s0 = oy < LEDGE_Y - 0.05 ? Math.PI / 16 : 0;
          const blk = hash3(Math.floor((Math.atan2(ox, oz) - s0) / st + 0.5) + 9, lowC ? 1 : 2, 3);
          base = lerp3(base, blk > 0.5 ? pal[0] : pal[2], Math.abs(blk - 0.5) * 0.5);
          const j = Math.min(radialJoint(ox, oz, st, s0), Math.abs(oy - SKIRT_JOINT_Y));
          base = lerp3(base, jd, (1 - smoothstep(0.004, 0.02, j)) * 0.65);
          // Its ledge, where it faces up to the sky, is weathered dark, not
          // sun-bleached: the foot no longer reads as a pale flat slab at
          // the play camera (M138 item 3).
          base = lerp3(base, [pal[2][0] * 0.9, pal[2][1] * 0.85, pal[2][2] * 0.85], top * 0.75);
        }
      }
      break;
    }
    case BRASS:
    case GOLD:
    case COINS: {
      // Polished metal: a bright band where the light glances off, a deep
      // warm shadow, a hot rim.
      const hx = LX / LL + VX, hy = LY / LL + VY, hz = LZ / LL + VZ;
      const hl = len3(hx, hy, hz);
      const ndh = clamp((nx * hx + ny * hy + nz * hz) / hl, 0, 1);
      const gold = m === GOLD || m === COINS;
      const spec = Math.pow(ndh, gold ? 10 : 12);
      base = lerp3(pal[2], pal[1], smoothstep(-0.45, 0.35, ndl));
      base = lerp3(base, pal[0], clamp(spec * (gold ? 2.2 : 1.4), 0, 1));
      // Gold: a hot white glint at the very top of the highlight.
      if (gold) base = lerp3(base, [1, 1, 0.92], clamp((Math.pow(ndh, 40) - 0.2) * 1.6, 0, 0.85));
      if (m === COINS) {
        const ring = Math.abs(Math.sin(len2(dx * 80, dz * 80)));
        base = lerp3(base, pal[2], ring > 0.92 ? 0.25 : 0);
      }
      t = 0.75 + 0.25 * t;
      break;
    }
    case IRON: {
      base = lerp3(pal[2], pal[1], smoothstep(-0.6, 0.5, ndl));
      base = lerp3(base, pal[0], Math.pow(clamp(ny * 0.5 + nz * 0.5, 0, 1), 5) * 0.5);
      t = 0.8 + 0.2 * t;
      break;
    }
    case ROOF: {
      roof = 1;
      const sc = domeScales(lx, ly, lz);
      // Each scale lit at its top and shadowed under its lip.
      const v = sc.row >= 0 ? sc.v : 0.5;
      base = lerp3(pal[0], pal[1], smoothstep(0.0, 0.55, v));
      base = lerp3(base, pal[2], smoothstep(0.7, 1.0, v) * 0.5);
      const tone = sc.row >= 0 ? hash2(Math.floor((sc.u + 0.5) * 97 + sc.row * 13), sc.row) : 0.5;
      base = lerp3(base, tone > 0.5 ? pal[0] : pal[2], Math.abs(tone - 0.5) * 0.3);
      // Glazed tiles (sheet line 4): each scale's belly catches a soft glint
      // on the side turned to the light, so the roof reads as fired glaze
      // beside the gold and the stone, not as flat paint.
      if (sc.row >= 0) {
        const gu = sc.u / 0.2, gv = (v - 0.6) / 0.2;
        const glint = Math.exp(-(gu * gu + gv * gv)) * smoothstep(-0.35, 0.5, ndl);
        base = lerp3(base, hex('#F2B6E2'), clamp(glint * 0.75, 0, 0.75));
        // The lip's own bright edge, just above its dark undercut.
        const lip = smoothstep(0.78, 0.88, v) * (1 - smoothstep(0.9, 0.97, v));
        base = lerp3(base, hex('#D886C4'), lip * 0.5 * smoothstep(-0.5, 0.4, ndl));
      }
      // The joints between the tiles (M139 item 2): the FULL lid's mesh
      // steps the rows but does not dent each tile, so the bake's shading no
      // longer darkens their outlines; draw them, dark at each tile's round
      // lower edge and between neighbours in a row, aligned with the rows.
      if (sc.row >= 0) {
        const low = smoothstep(0.9, 0.99, v);
        const side = smoothstep(0.41, 0.48, Math.abs(sc.u)) * (1 - smoothstep(0.8, 0.95, v));
        base = lerp3(base, pal[2], Math.max(low, side) * 0.8);
      }
      // The dome brightens to its crown.
      base = lerp3(base, pal[0], smoothstep(0.95 + CROWN_DY, 1.2 + CROWN_DY, ly) * 0.3);
      break;
    }
    case GEM: {
      // Cut facets: the colour steps with the normal.
      const f = Math.floor((nx * 2.3 + ny * 1.7 + nz * 2.9) * 2.0);
      const k = hash2(f, 9);
      base = lerp3(pal[2], pal[1], smoothstep(-0.3, 0.6, ndl));
      base = lerp3(base, pal[0], k > 0.7 ? 0.65 : k * 0.25);
      t = 0.85 + 0.15 * t;
      break;
    }
    case FIRE: {
      const h = clamp((sconceLocal(x, y, z)[1] - 0.355) / 0.18, 0, 1);
      base = lerp3(pal[0], pal[1], smoothstep(0.0, 0.5, h));
      base = lerp3(base, pal[2], smoothstep(0.45, 1.0, h));
      t = 1;
      ao = 1;
      break;
    }
    case COALS: {
      const c = noise3(x * 55, y * 55, z * 55);
      base = c > 0.1 ? lerp3(pal[1], pal[0], (c - 0.1) * 2) : lerp3(pal[2], pal[1], c + 0.9);
      t = 1;
      break;
    }
    case DARK:
    default: {
      base = lerp3(pal[2], pal[1], smoothstep(-0.2, 0.6, ndl));
      t = 0.85 + 0.15 * t;
      break;
    }
  }
  let col = base;
  if (m !== FIRE && m !== COALS) {
    // Form light, brush blotches, a cool shadow and warm-lit worn edges.
    // Roof and stone carry a wider range, so their form reads at the play camera.
    const form = m === ROOF || m === STONE || m === PLINTH;
    // The dome's scales are told apart by their lips, so its own light and
    // dark stay smaller than its form's: its shade side is the darkest. The
    // drum's seen side is the one the game's sun leaves in shade, and the
    // game's light shades it again, so its stone keeps most of its value
    // here (a higher floor, less violet) and its blocks still read there.
    // The skirt's battered face looks down and away from the sun: its floor
    // is raised too, so it reads as the drum's lit stone, not its shadow (round 34).
    const floor = m === ROOF ? 0.16 : m === STONE ? 0.9 : m === PLINTH ? 0.72 : 0.3;
    const lit = form ? floor + (1.16 - floor) * t * t * (3 - 2 * t) : 0.72 + 0.4 * t;
    col = [col[0] * lit, col[1] * lit, col[2] * lit];
    // The big forms' shade side turns cool, toward the toon ramp's violet,
    // so lit and shade part clearly at the play camera (scoring line 2).
    const sh = rockCourse ? ROCK_SHADE : SHADE;
    if (form) {
      const away = (1 - smoothstep(0.25, 0.6, t)) * (m === ROOF ? 0.7 : m === STONE ? 0.25 : 0.32);
      col = lerp3(col, [col[0] * sh[0] * 1.5, col[1] * sh[1] * 1.5, col[2] * sh[2] * 1.5], away);
    }
    col = lerp3(col, m === ROOF ? PAL[ROOF][0] : [col[0] * 1.15, col[1] * 1.12, col[2] * 1.05], clamp(blot, 0, 1) * 0.35);
    col = lerp3(col, [col[0] * 0.9, col[1] * 0.86, col[2] * 0.92], clamp(-blot, 0, 1) * 0.6);
    const occ = 1 - ao;
    // Under the dome's eaves the drum keeps its stone (sheet line 4): the
    // eaves darken it less than a deep crevice.
    const occMax = m === STONE ? (y < 1.2 ? 0.28 : 0.42) : 0.72;
    col = lerp3(col, [col[0] * sh[0] * 1.2, col[1] * sh[1] * 1.2, col[2] * sh[2] * 1.2], clamp(occ * 1.3, 0, occMax));
    const edge = smoothstep(0.25, 0.75, cx);
    col = lerp3(col, [Math.min(1, col[0] * 1.25 + 0.08), Math.min(1, col[1] * 1.22 + 0.07), Math.min(1, col[2] * 1.15 + 0.05)], edge * 0.7);
    // Sky light: what faces up takes a cool lift from the open sky.
    const sky = clamp(ny, 0, 1) * ao;
    col = lerp3(col, [col[0] * 0.95 + 0.03, col[1] * 0.99 + 0.04, col[2] * 1.05 + 0.07], sky * 0.35);
    // Warm bounce from the sunlit ground on what faces out low down.
    // It does not reach the rock foot's lowest band, which sits in the
    // ground's contact shade (line 3 at close, M131).
    const low = (1 - smoothstep(0.05, 0.42, y)) * clamp(1 - ny, 0, 1) * (m === PAD || m === BOULDER ? smoothstep(0.03, 0.09, y) : 1);
    col = lerp3(col, [col[0] * 1.1 + 0.03, col[1] * 1.0 + 0.01, col[2] * 0.86], low * (rockCourse ? 0.15 : m === PLINTH ? 0.65 : m === PAD || m === BOULDER ? 0.2 : 0.45));
    // Contact: where the rock meets the ground it darkens to the ground's
    // cool contact shade, so the vault sits in the ground, not on it.
    if (m === PAD || m === BOULDER) {
      const contact = 1 - smoothstep(0.0, 0.06, y + fbm3(x * 11, 0, z * 11, 2) * 0.015);
      col = lerp3(col, [col[0] * SHADE[0] * 0.75, col[1] * SHADE[1] * 0.75, col[2] * SHADE[2] * 0.75], contact * 0.7);
    }
    // The sconces' fire throws a warm pool on the drum and the skirt below
    // it, so the drum's lower half, in the game's shade, still reads lit (M121).
    if (m === STONE || m === PLINTH) {
      const pool = sconcePool(x, y, z);
      col = lerp3(col, [Math.min(1, col[0] * 1.18 + 0.12), Math.min(1, col[1] * 1.1 + 0.07), col[2] * 0.95 + 0.02], pool * (rockCourse ? 0.2 : 0.6));
    }
  }
  const wall = (m === STONE || m === PLINTH) && !rockCourse ? 1 : 0;
  const trim = m === BRASS || m === GOLD ? 1 : 0;
  return [clamp(col[0], 0, 1), clamp(col[1], 0, 1), clamp(col[2], 0, 1), wall, roof, trim, emit];
}
