// The bake: every covered texel of the atlas is pulled onto the full-detail
// surface of its part and painted there (colour with its light), and its
// tint mask (wall, roof, trim, glow) is stored. Runs on worker threads.

import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { clamp } from './sdf.mjs';

const PART_NAMES = ['Base', 'Lid', 'Hoard'];

async function load(modulePath) {
  return import(modulePath);
}

function grad(f, x, y, z, e) {
  const gx = f(x + e, y, z) - f(x - e, y, z);
  const gy = f(x, y + e, z) - f(x, y - e, z);
  const gz = f(x, y, z + e) - f(x, y, z - e);
  const l = Math.hypot(gx, gy, gz) || 1;
  return [gx / l, gy / l, gz / l];
}

// Bakes rows [y0, y1) into the shared outputs.
function bakeRows(mod, parts, owner, data, out, size, y0, y1, low) {
  for (let y = y0; y < y1; y++) {
    for (let x = 0; x < size; x++) {
      const o = y * size + x;
      const pi = owner[o];
      if (pi < 0) continue;
      const name = parts[pi];
      // Below FULL a part may have a plainer field (the vault's uncut core).
      const f = (low && mod.PARTS[name].sdfLow) || mod.PARTS[name].sdf;
      let px = data[o * 6], py = data[o * 6 + 1], pz = data[o * 6 + 2];
      const ox = px, oy = py, oz = pz;
      let nx = data[o * 6 + 3], ny = data[o * 6 + 4], nz = data[o * 6 + 5];
      const nl = Math.hypot(nx, ny, nz) || 1;
      nx /= nl; ny /= nl; nz /= nl;
      // Onto the detailed surface, along the low mesh's normal first (so
      // texels stay with their own side of thin parts), then the gradient.
      for (let it = 0; it < 4; it++) {
        const d = f(px, py, pz);
        if (Math.abs(d) < 1e-4) break;
        const g = it < 2 ? [nx, ny, nz] : grad(f, px, py, pz, 0.0015);
        const s = clamp(d, -0.03, 0.03);
        px -= g[0] * s; py -= g[1] * s; pz -= g[2] * s;
      }
      f(px, py, pz);
      const m = mod.mat;
      const hn = grad(f, px, py, pz, 0.0018);
      // Ambient occlusion against the whole model (shut, or open for the
      // cavity and hoard).
      const occf = (a, b, c) => mod.occluder(name, a, b, c, low);
      let occ = 0, sca = 1;
      for (let i = 1; i <= 5; i++) {
        const h = 0.008 + 0.11 * (i / 5);
        const d = occf(px + hn[0] * h, py + hn[1] * h, pz + hn[2] * h);
        occ += (h - d) * sca;
        sca *= 0.8;
      }
      const ao = clamp(1 - 2.6 * occ, 0, 1);
      // Convexity: how much closer to the surface a point just inside is
      // than it would be under a flat face.
      const k = 0.012;
      const din = f(px - hn[0] * k, py - hn[1] * k, pz - hn[2] * k);
      const cx = clamp((k + din) / k, 0, 1);
      // The low mesh's own point goes last, for patterns that must line up
      // with what is drawn rather than with the detailed surface.
      const c = mod.paint(m, px, py, pz, hn[0], hn[1], hn[2], ao, cx, ox, oy, oz);
      out.paint[o * 3] = c[0];
      out.paint[o * 3 + 1] = c[1];
      out.paint[o * 3 + 2] = c[2];
      for (let k = 0; k < 4; k++) out.mask[o * 4 + k] = c[3 + k];
    }
  }
}

if (!isMainThread) {
  const w = workerData;
  const mod = await load(w.module);
  const owner = new Int32Array(w.owner);
  const data = new Float32Array(w.data);
  const out = { paint: new Float32Array(w.paint), mask: new Float32Array(w.mask) };
  const ctr = new Int32Array(w.counter);
  for (;;) {
    const y0 = Atomics.add(ctr, 0, w.band);
    if (y0 >= w.size) break;
    bakeRows(mod, w.parts, owner, data, out, w.size, y0, Math.min(w.size, y0 + w.band), w.low);
  }
  parentPort.postMessage('done');
}

// owner: Int32Array (part index per texel, -1 empty); data: Float32Array of
// pos+normal per texel. Returns float images: paint (3 channels) and mask (4).
export async function bake(modulePath, parts, owner, data, size, threads, low = false) {
  const sh = (n, T) => {
    const b = new SharedArrayBuffer(n * T.BYTES_PER_ELEMENT);
    return [b, new T(b)];
  };
  const [ob, oa] = sh(owner.length, Int32Array);
  oa.set(owner);
  const [db, da] = sh(data.length, Float32Array);
  da.set(data);
  const [pb, pa] = sh(size * size * 3, Float32Array);
  const [mb, ma] = sh(size * size * 4, Float32Array);
  // Workers take bands of rows in turn from a shared counter.
  const band = 8;
  const counter = new SharedArrayBuffer(4);
  await Promise.all(Array.from({ length: threads }, () => new Promise((res, rej) => {
    const wk = new Worker(new URL(import.meta.url), {
      workerData: { module: modulePath, parts, owner: ob, data: db, paint: pb, mask: mb, size, band, counter, low },
    });
    wk.once('message', () => { wk.terminate(); res(); });
    wk.once('error', rej);
  })));
  return { paint: pa, mask: ma };
}

export { PART_NAMES };
