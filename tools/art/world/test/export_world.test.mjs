// The world exporter is deterministic (3D quality plan, task H): the same
// sources give the same bytes, whatever the number of bake threads, and the
// models in client/art/world/ are the ones the sources give.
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

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../../../..');
const exporter = path.join(repo, 'tools/art/world/export_world.mjs');
const committed = path.join(repo, 'client/art/world');

assert.ok(existsSync(path.join(repo, 'tools/art/node_modules/meshoptimizer')),
  'tools/art/node_modules is missing: run `npm ci` in tools/art');

function exportMid(threads) {
  const out = mkdtempSync(path.join(os.tmpdir(), 'world-export-'));
  execFileSync('node', [exporter, '--levels', 'mid', '--threads', String(threads), '--out', out],
    { stdio: 'pipe', timeout: 300000 });
  return out;
}

const sha1 = (file) => createHash('sha1').update(readFileSync(file)).digest('hex');

test('the same sources give the same bytes, whatever the threads', () => {
  const a = exportMid(1);
  const b = exportMid(3);
  try {
    const files = readdirSync(a).sort();
    assert.deepEqual(files, ['manifest.json', 'vault_mid.glb', 'vault_mid_mask.png', 'vault_mid_paint.jpg']);
    assert.deepEqual(readdirSync(b).sort(), files);
    for (const f of files) assert.equal(sha1(path.join(b, f)), sha1(path.join(a, f)), f);
    // The game's copies are the ones these sources give (the paint goes
    // through the JPEG encoder, so only the lossless files are compared).
    for (const f of ['vault_mid.glb', 'vault_mid_mask.png']) {
      assert.equal(sha1(path.join(committed, f)), sha1(path.join(a, f)), `client/art/world/${f} is stale: re-export`);
    }
  } finally {
    rmSync(a, { recursive: true, force: true });
    rmSync(b, { recursive: true, force: true });
  }
});

test('the manifest names the sources it was made from', () => {
  const m = JSON.parse(readFileSync(path.join(committed, 'manifest.json'), 'utf8'));
  for (const [name, b] of Object.entries(m.buildings)) {
    assert.equal(b.source_sha1, sha1(path.join(repo, b.source)), `${name}: ${b.source} changed since the export`);
    assert.ok(b.levels.full.tris.open <= 1800, `${name} FULL open: ${b.levels.full.tris.open} triangles`);
    assert.ok(b.levels.mid.tris.open <= 700, `${name} MID open: ${b.levels.mid.tris.open} triangles`);
    assert.ok(b.levels.full.bytes <= 0.35 * 1024 * 1024, `${name} FULL: ${b.levels.full.bytes} bytes`);
    assert.equal(b.levels.full.size, 512);
    for (const f of [...b.levels.full.files, ...b.levels.mid.files]) assert.ok(existsSync(path.join(committed, f)), f);
  }
});
