// Exports the world's sculpted buildings to client/art/world/ (3D quality
// plan, task H). For each building: its parts are meshed from their signed
// distance fields, decimated, unwrapped into one atlas, and baked; then a
// .glb of the meshes, the painted colour (jpg, sRGB), the relief normals
// (jpg, object space, linear) and the masks (png: R roof tint, G emission,
// B occlusion) are written, with a manifest.
//
//   node tools/art/world/export_world.mjs [--size 2048] [--out client/art/world] [--threads 4]
//
// Nothing here reads art/design/; the shapes and paint are in this folder.

import { mkdirSync, writeFileSync, unlinkSync, readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import os from 'node:os';
import {
  surfaceNets, project, fieldNormals, orient, orientAll, meshNormals, decimate, compact, dropUnderside, unwrap, rasterise, dilate,
} from './mesh.mjs';
import { bake } from './bake.mjs';
import { writeGlb, writePng } from './glb.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../..');

const arg = (k, d) => {
  const i = process.argv.indexOf(k);
  return i >= 0 ? process.argv[i + 1] : d;
};
const SIZE = Number(arg('--size', '2048'));
const OUT = path.resolve(repo, arg('--out', 'client/art/world'));
const THREADS = Number(arg('--threads', String(Math.max(1, Math.min(8, os.cpus().length)))));

// Each building: its module, and per part the grid cell and triangle budget.
const BUILDINGS = {
  vault: {
    module: './vault.mjs',
    parts: {
      Base: { cell: 0.009, tris: 2200, underside: 0.006 },
      Lid: { cell: 0.008, tris: 1300 },
      Hoard: { cell: 0.006, tris: 700 },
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

async function exportBuilding(name, spec) {
  const modUrl = new URL(spec.module, import.meta.url).href;
  const mod = await import(modUrl);
  const meshes = [];
  const names = Object.keys(spec.parts);
  // The game mesh is built from the forms alone; the bake (its workers load
  // the module afresh) reads the full carving.
  if (mod.setDetail) mod.setDetail(0);
  for (const part of names) {
    const ps = spec.parts[part];
    const P = mod.PARTS[part];
    const dense = surfaceNets(P.sdf, P.min, P.max, ps.cell);
    project(P.sdf, dense.pos, 2, ps.cell);
    let nrm = fieldNormals(P.sdf, dense.pos, ps.cell * 1.5);
    const f1 = orientAll(dense.pos, nrm, dense.idx);
    // The underside never shows: dropped before decimating, so the budget
    // goes to what the camera sees.
    let idx = dense.idx;
    if (ps.underside) {
      const keep = [];
      for (let t = 0; t < idx.length; t += 3) {
        const a = idx[t] * 3, b = idx[t + 1] * 3, c = idx[t + 2] * 3;
        const low = dense.pos[a + 1] < ps.underside && dense.pos[b + 1] < ps.underside && dense.pos[c + 1] < ps.underside;
        const down = nrm[a + 1] + nrm[b + 1] + nrm[c + 1] < -1.5;
        if (low && down) continue;
        keep.push(idx[t], idx[t + 1], idx[t + 2]);
      }
      idx = new Uint32Array(keep);
    }
    idx = await decimate(dense.pos, nrm, idx, ps.tris, 1.0);
    const c = compact(dense.pos, idx);
    // The low mesh's own normals: the relief map carries the detail.
    nrm = meshNormals(c.pos, c.idx);
    const f2 = 0;
    if (process.env.WM_DEBUG) log('debug', part, 'orient flips', f1, f2);
    if (process.env.WM_DEBUG) {
      let flip = 0, sliver = 0;
      const P = c.pos, I = c.idx;
      for (let t = 0; t < I.length; t += 3) {
        const a = I[t] * 3, b = I[t + 1] * 3, d = I[t + 2] * 3;
        const ux = P[b] - P[a], uy = P[b + 1] - P[a + 1], uz = P[b + 2] - P[a + 2];
        const vx = P[d] - P[a], vy = P[d + 1] - P[a + 1], vz = P[d + 2] - P[a + 2];
        const fx = uy * vz - uz * vy, fy = uz * vx - ux * vz, fz = ux * vy - uy * vx;
        const fl = Math.hypot(fx, fy, fz);
        const nx = nrm[a] + nrm[b] + nrm[d], ny = nrm[a + 1] + nrm[b + 1] + nrm[d + 1], nz = nrm[a + 2] + nrm[b + 2] + nrm[d + 2];
        if (fx * nx + fy * ny + fz * nz < 0) flip++;
        const per = Math.hypot(ux, uy, uz) + Math.hypot(vx, vy, vz) + Math.hypot(P[d] - P[b], P[d + 1] - P[b + 1], P[d + 2] - P[b + 2]);
        if (fl / (per * per) < 0.01) sliver++;
      }
      log('debug', part, 'flipped', flip, 'slivers', sliver, 'of', I.length / 3);
    }
    meshes.push({ pos: c.pos, nrm, idx: c.idx });
    log(name, part, 'dense', dense.idx.length / 3, '->', c.idx.length / 3, 'triangles,', c.pos.length / 3, 'vertices');
  }
  if (mod.setDetail) mod.setDetail(1);
  const atlas = await unwrap(meshes, SIZE, Math.max(2, Math.round(SIZE / 256)));
  log(name, "atlas", atlas.width, "x", atlas.height, "count", atlas.count);
  if (process.env.WM_DEBUG) for (const [i, m] of atlas.meshes.entries()) {
    const n = m.pos.length / 3, par = new Int32Array(n).map((_, k) => k);
    const f = (x) => { while (par[x] !== x) { par[x] = par[par[x]]; x = par[x]; } return x; };
    for (let t = 0; t < m.idx.length; t += 3) { par[f(m.idx[t])] = f(m.idx[t + 1]); par[f(m.idx[t + 1])] = f(m.idx[t + 2]); }
    const cs = new Map(); for (let t = 0; t < m.idx.length; t += 3) { const r = f(m.idx[t]); cs.set(r, (cs.get(r) || 0) + 1); }
    const v = [...cs.values()].sort((a, b) => b - a);
    log('debug', names[i], 'islands', v.length, 'tiny(<=4 tris)', v.filter((x) => x <= 4).length, 'top', v.slice(0, 6).join(','));
  }
  const size = SIZE;
  const { owner, data } = rasterise(atlas.meshes, size);
  let covered = 0;
  for (let i = 0; i < owner.length; i++) if (owner[i] >= 0) covered++;
  log(name, 'covered', (covered / owner.length * 100).toFixed(1) + '%');
  const img = await bake(modUrl, names, owner, data, size, THREADS);
  log(name, 'baked');
  const passes = Math.max(8, Math.round(SIZE / 64));
  dilate(img.paint, 3, owner, size, passes);
  dilate(img.relief, 3, owner, size, passes);
  dilate(img.mask, 3, owner, size, passes);
  mkdirSync(OUT, { recursive: true });
  const n = size * size * 3;
  const tmp = (s) => path.join(OUT, `${name}_${s}.tmp.png`);
  writePng(tmp('paint'), size, size, 3, toBytes(img.paint, n, (v) => v));
  jpg(tmp('paint'), path.join(OUT, `${name}_paint.jpg`), 92);
  // Relief: renormalise after dilation, then pack n * 0.5 + 0.5.
  for (let i = 0; i < n; i += 3) {
    const l = Math.hypot(img.relief[i], img.relief[i + 1], img.relief[i + 2]) || 1;
    for (let c = 0; c < 3; c++) img.relief[i + c] /= l;
  }
  writePng(tmp('relief'), size, size, 3, toBytes(img.relief, n, (v) => v * 0.5 + 0.5));
  jpg(tmp('relief'), path.join(OUT, `${name}_relief.jpg`), 95);
  writePng(path.join(OUT, `${name}_mask.png`), size, size, 3, toBytes(img.mask, n, (v) => v));
  // The meshes: the lid hangs from its hinge, so it opens by turning its node.
  const nodes = atlas.meshes.map((m, i) => {
    const part = names[i];
    const pivot = part === 'Lid' ? mod.PIVOT : [0, 0, 0];
    const pos = new Float32Array(m.pos);
    for (let v = 0; v < pos.length; v += 3) for (let c = 0; c < 3; c++) pos[v + c] -= pivot[c];
    return { name: part, translation: pivot, pos, nrm: m.nrm, uv: m.uv, idx: m.idx };
  });
  writeGlb(path.join(OUT, `${name}.glb`), name[0].toUpperCase() + name.slice(1), nodes, name);
  const tris = Object.fromEntries(nodes.map((nd) => [nd.name, nd.idx.length / 3]));
  return { tris, size, files: [`${name}.glb`, `${name}_paint.jpg`, `${name}_relief.jpg`, `${name}_mask.png`] };
}

const manifest = { generator: 'tools/art/world/export_world.mjs', size: SIZE, buildings: {} };
for (const [name, spec] of Object.entries(BUILDINGS)) {
  const r = await exportBuilding(name, spec);
  const src = readFileSync(new URL(spec.module, import.meta.url));
  manifest.buildings[name] = {
    ...r,
    source: `tools/art/world/${spec.module.slice(2)}`,
    source_sha1: createHash('sha1').update(src).digest('hex'),
  };
  log(name, 'written', JSON.stringify(r.tris));
}
writeFileSync(path.join(OUT, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
log('done');
