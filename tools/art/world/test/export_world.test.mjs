// The world exporter is deterministic (3D quality plan, tasks H and 5): the
// same sources give the same bytes, whatever the number of bake threads,
// and the models in client/art/world/ are the ones the sources give.
//
//   node --test tools/art/world/test/export_world.test.mjs
//
// Needs tools/art/node_modules (`npm ci` in tools/art) and python3 with PIL.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, readdirSync, rmSync, existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { BUILDINGS, files } from '../buildings.mjs';
import { meshNormals, creaseNormals, bluntFins, unwrap } from '../mesh.mjs';
import { writeGlb } from '../glb.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../../..');
const exporter = path.join(repo, 'tools/art/world/export_world.mjs');
const committed = path.join(repo, 'client/art/world');

assert.ok(existsSync(path.join(repo, 'tools/art/node_modules/meshoptimizer')),
  'tools/art/node_modules is missing: run `npm ci` in tools/art');

// The slice's building kinds that load from sculpted models (card 5,
// docs/art/3d-quality/phase1-tasks.md).
const SLICE = ['vault', 'hearth', 'star_well', 'garden', 'storehouse', 'guardian_post'];

function exportMid(threads, only = '', out = '') {
  out = out || mkdtempSync(path.join(os.tmpdir(), 'world-export-'));
  const args = [exporter, '--levels', 'mid', '--threads', String(threads), '--out', out];
  if (only) args.push('--only', only);
  execFileSync('node', args, { stdio: 'pipe', timeout: 600000 });
  return out;
}

const sha1 = (file) => createHash('sha1').update(readFileSync(file)).digest('hex');
const most = (tris) => Math.max(...Object.values(tris));

// A roof's eave: a slope folded down at a right angle. Smooth normals bend
// the slope's corner normals toward the fold and shade it dark; crease
// normals keep each face's own normal and split the fold's vertices.
test('crease normals keep a sharp fold sharp', () => {
  const pos = new Float32Array([0, 1, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 0, 1]);
  const idx = new Uint32Array([0, 2, 1, 1, 2, 3, 2, 4, 3, 3, 4, 5]);
  const smooth = meshNormals(pos, idx);
  assert.ok(smooth[2 * 3 + 1] < 0.9, 'the fold bends the smooth normals');
  const c = creaseNormals(pos, idx, 50);
  assert.equal(c.idx.length, idx.length);
  assert.equal(c.pos.length / 3, 8, 'the fold\'s two vertices are split');
  for (let t = 0; t < 4; t++) {
    const want = t < 2 ? [0, 1, 0] : [0, 0, 1];
    for (let k = 0; k < 3; k++) {
      const v = c.idx[3 * t + k];
      const d = c.nrm[3 * v] * want[0] + c.nrm[3 * v + 1] * want[1] + c.nrm[3 * v + 2] * want[2];
      assert.ok(d > 0.999, `face ${t} corner ${k} keeps its face's normal (${d.toFixed(3)})`);
    }
  }
  const soft = creaseNormals(pos, idx, 100);
  assert.equal(soft.pos.length / 3, 6, 'above the fold\'s angle nothing is split');
});

test('blunting leaves the vertices above keepAbove where they are (the vault\'s star)', () => {
  // A tetrahedron: every edge is a convex fold of about 109 degrees.
  const pts = [[0, 1, 0], [1, -0.33, 0], [-0.5, -0.33, 0.87], [-0.5, -0.33, -0.87]];
  const faces = [];
  for (const [a, b, c, o] of [[0, 1, 2, 3], [0, 2, 3, 1], [0, 3, 1, 2], [1, 3, 2, 0]]) {
    const u = pts[b].map((x, k) => x - pts[a][k]), w = pts[c].map((x, k) => x - pts[a][k]);
    const n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
    const out = n[0] * (pts[a][0] - pts[o][0]) + n[1] * (pts[a][1] - pts[o][1]) + n[2] * (pts[a][2] - pts[o][2]) > 0;
    faces.push(...(out ? [a, b, c] : [a, c, b]));
  }
  const idx = new Uint32Array(faces);
  const all = new Float32Array(pts.flat());
  bluntFins(all, idx, 100);
  assert.ok(Math.abs(all[1] - 1) > 0.01, 'without keepAbove the apex is pulled in');
  const kept = new Float32Array(pts.flat());
  bluntFins(kept, idx, 100, 12, 0.3, 0.5);
  assert.deepEqual(Array.from(kept.slice(0, 3)), [0, 1, 0], 'the apex, above keepAbove, stays');
  assert.ok(Math.abs(kept[3] - 1) > 0.01, 'a vertex below keepAbove is still pulled in');
});

// Reads one attribute or index accessor of a binary glTF back as numbers.
function readAccessor(glb, json, i) {
  const a = json.accessors[i], v = json.bufferViews[a.bufferView];
  const per = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4 }[a.type];
  const T = { 5126: Float32Array, 5123: Uint16Array, 5125: Uint32Array }[a.componentType];
  const start = 28 + glb.readUInt32LE(12) + v.byteOffset + (a.byteOffset || 0);
  const end = start + a.count * per * T.BYTES_PER_ELEMENT;
  assert.ok(end <= 28 + glb.readUInt32LE(12) + v.byteOffset + v.byteLength, `accessor ${i} runs past its view`);
  return Array.from(new T(glb.buffer.slice(glb.byteOffset + start, glb.byteOffset + end)));
}

test('a part with `texel` gets that many times the atlas density; the others keep theirs (the vault\'s dome)', async () => {
  // Two equal boxes, split at the corners; the second asks for twice the
  // density, so its charts should take about four times the uv area.
  const box = () => {
    const pos = [], nrm = [], idx = [];
    const faces = [[0, 1], [0, -1], [1, 1], [1, -1], [2, 1], [2, -1]];
    for (const [ax, sg] of faces) {
      const u = (ax + 1) % 3, v = (ax + 2) % 3, b = pos.length / 3;
      for (const [a, c] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) {
        const p = [0, 0, 0], n = [0, 0, 0];
        p[ax] = sg; p[u] = a; p[v] = c; n[ax] = sg;
        pos.push(...p); nrm.push(...n);
      }
      idx.push(...(sg > 0 ? [b, b + 1, b + 2, b, b + 2, b + 3] : [b, b + 2, b + 1, b, b + 3, b + 2]));
    }
    return { pos: new Float32Array(pos), nrm: new Float32Array(nrm), idx: new Uint32Array(idx) };
  };
  const plain = box(), dense = { ...box(), texel: 2 };
  const { meshes: out } = await unwrap([plain, dense], 256, 2);
  const uvArea = (r) => {
    let s = 0;
    for (let t = 0; t < r.idx.length; t += 3) {
      const a = r.idx[t] * 2, b = r.idx[t + 1] * 2, c = r.idx[t + 2] * 2;
      s += Math.abs((r.uv[b] - r.uv[a]) * (r.uv[c + 1] - r.uv[a + 1]) - (r.uv[c] - r.uv[a]) * (r.uv[b + 1] - r.uv[a + 1])) / 2;
    }
    return s;
  };
  const ratio = uvArea(out[1]) / uvArea(out[0]);
  assert.ok(ratio > 3.2 && ratio < 4.8, `uv area ratio ${ratio.toFixed(2)}, wanted about 4`);
  // The positions handed back are the mesh's own, not the scaled ones.
  assert.ok(Math.max(...out[1].pos.map(Math.abs)) <= 1.0001);
});

test('a look that starts with the vertices the look before it ends with stores them once', () => {
  // The vault's open look is its shut look with the lid turned and the hoard
  // added: the parts both carry are written once (D41's 0.40 MiB).
  const quad = (x, y) => [x, y, 0, x + 1, y, 0, x + 1, y + 1, 0, x, y + 1, 0];
  const look = (name, vs) => {
    const pos = vs.flat(), nv = pos.length / 3, idx = [];
    for (let q = 0; q < nv / 4; q++) idx.push(q * 4, q * 4 + 1, q * 4 + 2, q * 4, q * 4 + 2, q * 4 + 3);
    return { name, translation: [0, 0, 0], pos: new Float32Array(pos), nrm: new Float32Array(nv * 3).fill(0.5),
      uv: new Float32Array(pos.filter((_, i) => i % 3 !== 2)), idx: new Uint32Array(idx) };
  };
  const shut = look('Shut', [quad(9, 9), quad(0, 0), quad(1, 0), quad(2, 0)]);
  const open = look('Open', [quad(0, 0), quad(1, 0), quad(2, 0), quad(5, 5), quad(6, 6)]);
  const dir = mkdtempSync(path.join(os.tmpdir(), 'world-glb-'));
  const both = path.join(dir, 'both.glb'), one = path.join(dir, 'one.glb');
  writeGlb(both, 'Vault', [shut, open], 'vault');
  writeGlb(one, 'Vault', [shut], 'vault');
  const glb = readFileSync(both), json = JSON.parse(glb.subarray(20, 20 + glb.readUInt32LE(12)).toString('utf8'));
  // Only the open look's own 8 vertices (32 bytes each) and its 30 indices are added.
  const bin = (f) => readFileSync(f).readUInt32LE(20 + readFileSync(f).readUInt32LE(12));
  assert.ok(bin(both) - bin(one) <= 8 * 32 + 30 * 2, `${bin(both) - bin(one)} bytes for the open look`);
  for (const [m, src] of [[0, shut], [1, open]]) {
    const prim = json.meshes[m].primitives[0];
    assert.deepEqual(readAccessor(glb, json, prim.attributes.POSITION), Array.from(src.pos));
    assert.deepEqual(readAccessor(glb, json, prim.attributes.NORMAL), Array.from(src.nrm));
    assert.deepEqual(readAccessor(glb, json, prim.attributes.TEXCOORD_0), Array.from(src.uv));
    assert.deepEqual(readAccessor(glb, json, prim.indices), Array.from(src.idx));
    const acc = json.accessors[prim.attributes.POSITION];
    assert.deepEqual(acc.min, [0, 0, 0].map((_, c) => Math.min(...Array.from(src.pos).filter((_, i) => i % 3 === c))));
    assert.deepEqual(acc.max, [0, 0, 0].map((_, c) => Math.max(...Array.from(src.pos).filter((_, i) => i % 3 === c))));
  }
  rmSync(dir, { recursive: true, force: true });
});

test('every kind of the slice has its sculpted model', () => {
  for (const k of SLICE) assert.ok(BUILDINGS[k], `${k} has no entry in tools/art/world/buildings.mjs`);
});

test('the same sources give the same bytes, whatever the threads; --only adds to the manifest', () => {
  const a = exportMid(1, 'hearth');
  const b = exportMid(3, 'hearth');
  try {
    const expect = ['manifest.json', ...files('hearth', 'mid')].sort();
    assert.deepEqual(readdirSync(a).sort(), expect);
    assert.deepEqual(readdirSync(b).sort(), expect);
    for (const f of expect) assert.equal(sha1(path.join(b, f)), sha1(path.join(a, f)), f);
    // A second --only export into the same folder keeps the first's entry.
    exportMid(3, 'vault', a);
    const m = JSON.parse(readFileSync(path.join(a, 'manifest.json'), 'utf8'));
    assert.deepEqual(Object.keys(m.buildings).sort(), ['hearth', 'vault']);
  } finally {
    rmSync(a, { recursive: true, force: true });
    rmSync(b, { recursive: true, force: true });
  }
});

test('the game\'s models are the ones the sources give', () => {
  const a = exportMid(Math.max(1, Math.min(4, os.cpus().length)));
  try {
    const expect = ['manifest.json', ...Object.keys(BUILDINGS).flatMap((n) => files(n, 'mid'))].sort();
    assert.deepEqual(readdirSync(a).sort(), expect);
    // The paint goes through the JPEG encoder, so only the lossless files
    // are compared.
    for (const f of expect.filter((x) => /\.(glb|png)$/.test(x))) {
      assert.equal(sha1(path.join(committed, f)), sha1(path.join(a, f)), `client/art/world/${f} is stale: re-export`);
    }
  } finally {
    rmSync(a, { recursive: true, force: true });
  }
});

// D13's starting budget per building at FULL: about 1,800 triangles and 0.35 MiB.
// D41 (plan section 12) raises the vault's own, the hero piece whose relief is
// geometry (D40), to 2,950 triangles and 0.40 MiB; every other building keeps D13's.
const FULL_CAP = { tris: 1800, mib: 0.35 };
const FULL_CAP_OF = { vault: { tris: 2950, mib: 0.4 } };
const fullCap = (name) => FULL_CAP_OF[name] ?? FULL_CAP;

test('only the vault has its own FULL budget (D41), and it is no higher than D41 sets', () => {
  assert.deepEqual(Object.keys(FULL_CAP_OF), ['vault']);
  assert.deepEqual(fullCap('vault'), { tris: 2950, mib: 0.4 });
  for (const name of SLICE.filter((n) => n !== 'vault')) assert.deepEqual(fullCap(name), { tris: 1800, mib: 0.35 });
});

test('the manifest names the sources it was made from, within the budgets', () => {
  const m = JSON.parse(readFileSync(path.join(committed, 'manifest.json'), 'utf8'));
  assert.deepEqual(Object.keys(m.buildings).sort(), Object.keys(BUILDINGS).sort());
  let all = 0;
  for (const [name, b] of Object.entries(m.buildings)) {
    const cap = fullCap(name);
    assert.equal(b.source_sha1, sha1(path.join(repo, b.source)), `${name}: ${b.source} changed since the export`);
    assert.ok(most(b.levels.full.tris) <= cap.tris, `${name} FULL: ${JSON.stringify(b.levels.full.tris)} triangles`);
    assert.ok(most(b.levels.mid.tris) <= 700, `${name} MID: ${JSON.stringify(b.levels.mid.tris)} triangles`);
    assert.ok(b.levels.full.bytes <= cap.mib * 1024 * 1024, `${name} FULL: ${b.levels.full.bytes} bytes`);
    assert.equal(b.levels.full.size, 512);
    for (const f of [...b.levels.full.files, ...b.levels.mid.files]) assert.ok(existsSync(path.join(committed, f)), f);
    all += b.levels.full.bytes + b.levels.mid.bytes;
  }
  assert.ok(all <= 25 * 1024 * 1024, `all models: ${all} bytes`);
});
