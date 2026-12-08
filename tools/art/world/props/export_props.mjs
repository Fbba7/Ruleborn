// Exports the realm's sculpted props to client/art/world/props/ (3D quality
// plan, task 6, 3D1-KT1-props): trees, trees in blossom, a boulder, stones,
// a bush and a bush in flower. Each part is meshed from its signed distance
// field (props.mjs), its underside dropped, decimated to its budget; all are
// unwrapped into one atlas and baked at twice the map's size, then boxed
// down. Written: props.glb (one mesh per part, sharing the atlas), the paint
// (jpg, its light baked in), the tint mask (png, RGBA: foliage, rock, -, -)
// and a manifest. The same sources give the same bytes.
//
//   node tools/art/world/props/export_props.mjs [--out client/art/world/props] [--threads 4]

import { mkdirSync, writeFileSync, unlinkSync, readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import os from 'node:os';
import {
  surfaceNets, project, fieldNormals, orientAll, meshNormals, decimate, compact, unwrap, rasterise, dilate,
} from '../mesh.mjs';
import { bake } from '../bake.mjs';
import { writeGlb, writePng } from '../glb.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../../..');

const arg = (k, d) => {
  const i = process.argv.indexOf(k);
  return i >= 0 ? process.argv[i + 1] : d;
};
const OUT = path.resolve(repo, arg('--out', 'client/art/world/props'));
const THREADS = Number(arg('--threads', String(Math.max(1, Math.min(8, os.cpus().length)))));

// The map's side, and per part its meshing cell and triangle budget: a
// lived-in realm places a few dozen props, all inside KitPropsTests'
// 9,000 triangles.
const SIZE = 512;
export const SPEC = {
  tree_a: { cell: 0.02, tris: 112 },
  tree_b: { cell: 0.02, tris: 100 },
  tree_blossom_a: { cell: 0.02, tris: 112 },
  tree_blossom_b: { cell: 0.02, tris: 100 },
  boulder: { cell: 0.012, tris: 56 },
  stones: { cell: 0.01, tris: 40 },
  bush: { cell: 0.014, tris: 48 },
  bush_bloom: { cell: 0.014, tris: 48 },
};
const UNDERSIDE = 0.012;

function log(...a) {
  console.log(`[${(process.uptime()).toFixed(1)}s]`, ...a);
}
const clamp01 = (v) => (v < 0 ? 0 : v > 1 ? 1 : v);
function toBytes(img, n) {
  const out = new Uint8Array(n);
  for (let i = 0; i < n; i++) out[i] = Math.round(clamp01(img[i]) * 255);
  return out;
}
function jpg(png, out, quality) {
  execFileSync('python3', ['-I', '-c',
    'import sys; from PIL import Image; Image.open(sys.argv[1]).convert("RGB").save(sys.argv[2], quality=int(sys.argv[3]), subsampling=0, optimize=True)',
    png, out, String(quality)]);
  unlinkSync(png);
}
function half(img, chans, side) {
  const h = side / 2, out = new Float32Array(h * h * chans);
  for (let y = 0; y < h; y++) for (let x = 0; x < h; x++) for (let c = 0; c < chans; c++) {
    const a = ((2 * y) * side + 2 * x) * chans + c, b = a + side * chans;
    out[(y * h + x) * chans + c] = (img[a] + img[a + chans] + img[b] + img[b + chans]) * 0.25;
  }
  return out;
}

// One part meshed from its field, the face it stands on dropped.
function dense(P, cell) {
  const d = surfaceNets(P.sdf, P.min, P.max, cell);
  project(P.sdf, d.pos, 2, cell);
  const nrm = fieldNormals(P.sdf, d.pos, cell * 1.5);
  orientAll(d.pos, nrm, d.idx);
  const keep = [];
  for (let t = 0; t < d.idx.length; t += 3) {
    const a = d.idx[t] * 3, b = d.idx[t + 1] * 3, c = d.idx[t + 2] * 3;
    const low = d.pos[a + 1] < UNDERSIDE && d.pos[b + 1] < UNDERSIDE && d.pos[c + 1] < UNDERSIDE;
    if (low && nrm[a + 1] + nrm[b + 1] + nrm[c + 1] < -1.5) continue;
    keep.push(d.idx[t], d.idx[t + 1], d.idx[t + 2]);
  }
  return { pos: d.pos, nrm, idx: new Uint32Array(keep) };
}

const modUrl = new URL('./props.mjs', import.meta.url).href;
const mod = await import(modUrl);
const names = Object.keys(SPEC);
mod.setDetail(0);
const meshes = [];
const tris = {};
for (const name of names) {
  const d = dense(mod.PARTS[name], SPEC[name].cell);
  mod.setDetail(0);
  const idx = await decimate(d.pos, d.nrm, d.idx, SPEC[name].tris, 1.0);
  const c = compact(d.pos, idx);
  meshes.push({ pos: c.pos, nrm: meshNormals(c.pos, c.idx), idx: c.idx });
  tris[name] = c.idx.length / 3;
  log(name, d.idx.length / 3, '->', tris[name], 'triangles');
}
mod.setDetail(1);
const big = SIZE * 2;
const atlas = await unwrap(meshes, big, Math.max(4, Math.round(big / 128)));
log('atlas', atlas.width, 'x', atlas.height, 'count', atlas.count);
const { owner, data } = rasterise(atlas.meshes, big);
const img = await bake(modUrl, names, owner, data, big, THREADS);
const passes = Math.max(8, Math.round(big / 64));
dilate(img.paint, 3, owner, big, passes);
dilate(img.mask, 4, owner, big, passes);
const paint = half(img.paint, 3, big), mask = half(img.mask, 4, big);
mkdirSync(OUT, { recursive: true });
const tmp = path.join(OUT, 'props_paint.tmp.png');
writePng(tmp, SIZE, SIZE, 3, toBytes(paint, SIZE * SIZE * 3));
jpg(tmp, path.join(OUT, 'props_paint.jpg'), 92);
writePng(path.join(OUT, 'props_mask.png'), SIZE, SIZE, 4, toBytes(mask, SIZE * SIZE * 4));
const nodes = names.map((name, i) => ({ name, translation: [0, 0, 0], ...atlas.meshes[i] }));
writeGlb(path.join(OUT, 'props.glb'), 'Props', nodes, 'props');
const files = ['props.glb', 'props_paint.jpg', 'props_mask.png'];
const manifest = {
  generator: 'tools/art/world/props/export_props.mjs',
  source: 'tools/art/world/props/props.mjs',
  source_sha1: createHash('sha1').update(readFileSync(new URL('./props.mjs', import.meta.url))).digest('hex'),
  realm: 'heart (tinted in the game)',
  size: SIZE,
  tris,
  files,
  bytes: files.reduce((t, f) => t + readFileSync(path.join(OUT, f)).length, 0),
};
writeFileSync(path.join(OUT, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
log('done', JSON.stringify(tris));
