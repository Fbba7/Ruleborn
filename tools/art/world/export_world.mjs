// Exports the world's sculpted buildings to client/art/world/ (3D quality
// plan, task H; docs/art/3d-quality/hero-piece.md). For each building and
// each detail level (FULL for the heist, MID for home): its parts are meshed
// from their signed distance fields, decimated to the level's budget,
// unwrapped into one atlas and baked at twice the map's size, then boxed
// down. Written per level: a .glb of two meshes, "Shut" and "Open" (the lid
// swung back on its hinge, the hoard in), sharing one atlas; the paint (jpg,
// sRGB, its light baked in) and the tint mask (png, RGBA: wall, roof, trim,
// glow), with a manifest. The same sources give the same bytes.
//
//   node tools/art/world/export_world.mjs [--out client/art/world] [--threads 4]
//        [--levels full,mid] [--realm tidehold]
//
// --realm paints that realm's own palette into the bake instead of heart's
// (question 1 of the brief: one tinted bake against a bake per realm); give
// it its own --out.
//
// Nothing here reads art/design/; the shapes and paint are in this folder.

import { mkdirSync, writeFileSync, unlinkSync, readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import os from 'node:os';
import {
  surfaceNets, project, fieldNormals, orientAll, meshNormals, decimate, compact, unwrap, rasterise, dilate,
} from './mesh.mjs';
import { bake } from './bake.mjs';
import { writeGlb, writePng } from './glb.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../..');

const arg = (k, d) => {
  const i = process.argv.indexOf(k);
  return i >= 0 ? process.argv[i + 1] : d;
};
const OUT = path.resolve(repo, arg('--out', 'client/art/world'));
const THREADS = Number(arg('--threads', String(Math.max(1, Math.min(8, os.cpus().length)))));
const REALM = arg('--realm', '');
if (REALM) process.env.WORLD_REALM = REALM; // read by the module (and its bake workers)
const LEVELS = arg('--levels', 'full,mid').split(',');

// The detail levels (BuildingKit.FULL and MID): the map's side and each
// part's triangle budget. The open look (base, lid and hoard) stays within
// the brief's ~1,800 (FULL) and ~700 (MID).
const LEVEL = {
  full: { suffix: '', size: 512, tris: { Base: 960, Lid: 520, Hoard: 300 } },
  mid: { suffix: '_mid', size: 256, tris: { Base: 380, Lid: 200, Hoard: 100 } },
};

// Each building: its module, and per part the meshing grid cell.
const BUILDINGS = {
  vault: {
    module: './vault.mjs',
    parts: {
      Base: { cell: 0.009, underside: 0.006 },
      Lid: { cell: 0.008 },
      Hoard: { cell: 0.01 },
    },
  },
};

function log(...a) {
  console.log(`[${(process.uptime()).toFixed(1)}s]`, ...a);
}

function toBytes(img, n, f) {
  const out = new Uint8Array(n);
  for (let i = 0; i < n; i++) out[i] = Math.round(clamp01(f(img[i], i)) * 255);
  return out;
}
const clamp01 = (v) => (v < 0 ? 0 : v > 1 ? 1 : v);

function jpg(png, out, quality) {
  execFileSync('python3', ['-I', '-c',
    'import sys; from PIL import Image; Image.open(sys.argv[1]).convert("RGB").save(sys.argv[2], quality=int(sys.argv[3]), subsampling=0, optimize=True)',
    png, out, String(quality)]);
  unlinkSync(png);
}

// One part meshed from its field, its underside dropped, decimated.
function dense(P, ps) {
  const d = surfaceNets(P.sdf, P.min, P.max, ps.cell);
  project(P.sdf, d.pos, 2, ps.cell);
  const nrm = fieldNormals(P.sdf, d.pos, ps.cell * 1.5);
  orientAll(d.pos, nrm, d.idx);
  // The underside never shows: dropped before decimating, so the budget
  // goes to what the camera sees.
  let idx = d.idx;
  if (ps.underside) {
    const keep = [];
    for (let t = 0; t < idx.length; t += 3) {
      const a = idx[t] * 3, b = idx[t + 1] * 3, c = idx[t + 2] * 3;
      const low = d.pos[a + 1] < ps.underside && d.pos[b + 1] < ps.underside && d.pos[c + 1] < ps.underside;
      const down = nrm[a + 1] + nrm[b + 1] + nrm[c + 1] < -1.5;
      if (low && down) continue;
      keep.push(idx[t], idx[t + 1], idx[t + 2]);
    }
    idx = new Uint32Array(keep);
  }
  return { pos: d.pos, nrm, idx };
}

// Turns a mesh about the x axis through `pivot` (as Godot's rotation.x does).
function turned(m, pivot, a) {
  const c = Math.cos(a), s = Math.sin(a);
  const pos = new Float32Array(m.pos), nrm = new Float32Array(m.nrm);
  for (let v = 0; v < pos.length; v += 3) {
    const y = m.pos[v + 1] - pivot[1], z = m.pos[v + 2] - pivot[2];
    pos[v + 1] = pivot[1] + y * c - z * s;
    pos[v + 2] = pivot[2] + y * s + z * c;
    const ny = m.nrm[v + 1], nz = m.nrm[v + 2];
    nrm[v + 1] = ny * c - nz * s;
    nrm[v + 2] = ny * s + nz * c;
  }
  return { ...m, pos, nrm };
}

// Several meshes as one (one draw).
function merged(name, list) {
  let nv = 0, ni = 0;
  for (const m of list) {
    nv += m.pos.length / 3;
    ni += m.idx.length;
  }
  const pos = new Float32Array(nv * 3), nrm = new Float32Array(nv * 3), uv = new Float32Array(nv * 2);
  const idx = new Uint32Array(ni);
  let ov = 0, oi = 0;
  for (const m of list) {
    pos.set(m.pos, ov * 3);
    nrm.set(m.nrm, ov * 3);
    uv.set(m.uv, ov * 2);
    for (let i = 0; i < m.idx.length; i++) idx[oi + i] = m.idx[i] + ov;
    ov += m.pos.length / 3;
    oi += m.idx.length;
  }
  return { name, translation: [0, 0, 0], pos, nrm, uv, idx };
}

// A float image of `chans` channels, `side` square, boxed down by two.
function half(img, chans, side) {
  const h = side / 2, out = new Float32Array(h * h * chans);
  for (let y = 0; y < h; y++) for (let x = 0; x < h; x++) for (let c = 0; c < chans; c++) {
    const a = ((2 * y) * side + 2 * x) * chans + c, b = a + side * chans;
    out[(y * h + x) * chans + c] = (img[a] + img[a + chans] + img[b] + img[b + chans]) * 0.25;
  }
  return out;
}

async function exportLevel(name, spec, mod, modUrl, parts, lv) {
  const L = LEVEL[lv];
  const names = Object.keys(spec.parts);
  const meshes = [];
  for (const part of names) {
    const d = parts[part];
    const idx = await decimate(d.pos, d.nrm, d.idx, L.tris[part], 1.0);
    const c = compact(d.pos, idx);
    meshes.push({ pos: c.pos, nrm: meshNormals(c.pos, c.idx), idx: c.idx });
    log(name, lv, part, d.idx.length / 3, '->', c.idx.length / 3, 'triangles');
  }
  const big = L.size * 2;
  const atlas = await unwrap(meshes, big, Math.max(4, Math.round(big / 128)));
  log(name, lv, 'atlas', atlas.width, 'x', atlas.height, 'count', atlas.count);
  const { owner, data } = rasterise(atlas.meshes, big);
  const img = await bake(modUrl, names, owner, data, big, THREADS);
  const passes = Math.max(8, Math.round(big / 64));
  dilate(img.paint, 3, owner, big, passes);
  dilate(img.mask, 4, owner, big, passes);
  const paint = half(img.paint, 3, big), mask = half(img.mask, 4, big);
  const size = L.size, base = `${name}${L.suffix}`;
  mkdirSync(OUT, { recursive: true });
  const tmp = path.join(OUT, `${base}_paint.tmp.png`);
  writePng(tmp, size, size, 3, toBytes(paint, size * size * 3, (v) => v));
  jpg(tmp, path.join(OUT, `${base}_paint.jpg`), 92);
  writePng(path.join(OUT, `${base}_mask.png`), size, size, 4, toBytes(mask, size * size * 4, (v) => v));
  // Two meshes on one atlas: shut, and open (the lid turned back on its
  // hinge, the hoard in the drum).
  const byPart = Object.fromEntries(names.map((p, i) => [p, atlas.meshes[i]]));
  const shut = merged('Shut', [byPart.Base, byPart.Lid]);
  const open = merged('Open', [byPart.Base, turned(byPart.Lid, mod.PIVOT, mod.OPEN_ANGLE), byPart.Hoard]);
  writeGlb(path.join(OUT, `${base}.glb`), name[0].toUpperCase() + name.slice(1), [shut, open], name);
  const files = [`${base}.glb`, `${base}_paint.jpg`, `${base}_mask.png`];
  const bytes = files.reduce((t, f) => t + readFileSync(path.join(OUT, f)).length, 0);
  return { size, tris: { shut: shut.idx.length / 3, open: open.idx.length / 3 }, files, bytes };
}

async function exportBuilding(name, spec) {
  const modUrl = new URL(spec.module, import.meta.url).href;
  const mod = await import(modUrl);
  // The game mesh is built from the forms alone; the bake (its workers load
  // the module afresh) reads the full carving.
  if (mod.setDetail) mod.setDetail(0);
  const parts = {};
  for (const part of Object.keys(spec.parts)) parts[part] = dense(mod.PARTS[part], spec.parts[part]);
  if (mod.setDetail) mod.setDetail(1);
  const levels = {};
  for (const lv of LEVELS) levels[lv] = await exportLevel(name, spec, mod, modUrl, parts, lv);
  return { levels };
}

const manifest = { generator: 'tools/art/world/export_world.mjs', realm: REALM || 'heart (tinted in the game)', buildings: {} };
for (const [name, spec] of Object.entries(BUILDINGS)) {
  const r = await exportBuilding(name, spec);
  const src = readFileSync(new URL(spec.module, import.meta.url));
  manifest.buildings[name] = {
    ...r,
    source: `tools/art/world/${spec.module.slice(2)}`,
    source_sha1: createHash('sha1').update(src).digest('hex'),
  };
  log(name, 'written', JSON.stringify(Object.fromEntries(Object.entries(r.levels).map(([k, v]) => [k, v.tris]))));
}
writeFileSync(path.join(OUT, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
log('done');
