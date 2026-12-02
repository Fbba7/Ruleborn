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

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../../..');
const exporter = path.join(repo, 'tools/art/world/export_world.mjs');
const committed = path.join(repo, 'client/art/world');

assert.ok(existsSync(path.join(repo, 'tools/art/node_modules/meshoptimizer')),
  'tools/art/node_modules is missing: run `npm ci` in tools/art');

// The slice's building kinds that load from sculpted models (card 5,
// docs/art/3d-quality/phase1-tasks.md).
const SLICE = ['vault', 'hearth'];

function exportMid(threads, only = '', out = '') {
  out = out || mkdtempSync(path.join(os.tmpdir(), 'world-export-'));
  const args = [exporter, '--levels', 'mid', '--threads', String(threads), '--out', out];
  if (only) args.push('--only', only);
  execFileSync('node', args, { stdio: 'pipe', timeout: 600000 });
  return out;
}

const sha1 = (file) => createHash('sha1').update(readFileSync(file)).digest('hex');
const most = (tris) => Math.max(...Object.values(tris));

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

test('the manifest names the sources it was made from, within the budgets', () => {
  const m = JSON.parse(readFileSync(path.join(committed, 'manifest.json'), 'utf8'));
  assert.deepEqual(Object.keys(m.buildings).sort(), Object.keys(BUILDINGS).sort());
  let all = 0;
  for (const [name, b] of Object.entries(m.buildings)) {
    assert.equal(b.source_sha1, sha1(path.join(repo, b.source)), `${name}: ${b.source} changed since the export`);
    assert.ok(most(b.levels.full.tris) <= 1800, `${name} FULL: ${JSON.stringify(b.levels.full.tris)} triangles`);
    assert.ok(most(b.levels.mid.tris) <= 700, `${name} MID: ${JSON.stringify(b.levels.mid.tris)} triangles`);
    assert.ok(b.levels.full.bytes <= 0.35 * 1024 * 1024, `${name} FULL: ${b.levels.full.bytes} bytes`);
    assert.equal(b.levels.full.size, 512);
    for (const f of [...b.levels.full.files, ...b.levels.mid.files]) assert.ok(existsSync(path.join(committed, f)), f);
    all += b.levels.full.bytes + b.levels.mid.bytes;
  }
  assert.ok(all <= 25 * 1024 * 1024, `all models: ${all} bytes`);
});
