// Meshing, unwrapping and baking for the world's sculpted buildings (3D
// quality plan, task H). A part's signed distance function becomes a dense
// surface (surface nets), is decimated (meshoptimizer), unwrapped (xatlas),
// and then every texel of its atlas is baked from the full-detail field:
// painted colour with its light, an object-space relief normal, and masks.

import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { MeshoptSimplifier } from 'meshoptimizer';
import { Api } from 'xatlasjs/dist/node/api.mjs';

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));

// ------------------------------------------------------------ surface nets

// Samples `sdf` on a grid of cell `h` over [min, max] and returns a closed
// triangle surface. Blocks of 4^3 cells whose corners are all far from the
// surface are skipped (filled with their corner's sign).
export function surfaceNets(sdf, min, max, h) {
  const nx = Math.ceil((max[0] - min[0]) / h) + 1;
  const ny = Math.ceil((max[1] - min[1]) / h) + 1;
  const nz = Math.ceil((max[2] - min[2]) / h) + 1;
  const at = (i, j, k) => (k * ny + j) * nx + i;
  const val = new Float32Array(nx * ny * nz).fill(NaN);
  const S = 4;
  const far = 2.0 * S * h * Math.sqrt(3);
  const X = (i) => min[0] + i * h, Y = (j) => min[1] + j * h, Z = (k) => min[2] + k * h;
  const ev = (i, j, k) => {
    const n = at(i, j, k);
    let v = val[n];
    if (Number.isNaN(v)) {
      v = sdf(X(i), Y(j), Z(k));
      val[n] = v;
    }
    return v;
  };
  for (let k0 = 0; k0 < nz - 1; k0 += S) {
    const k1 = Math.min(k0 + S, nz - 1);
    for (let j0 = 0; j0 < ny - 1; j0 += S) {
      const j1 = Math.min(j0 + S, ny - 1);
      for (let i0 = 0; i0 < nx - 1; i0 += S) {
        const i1 = Math.min(i0 + S, nx - 1);
        let mn = Infinity;
        let sgn = 0;
        for (const k of [k0, k1]) for (const j of [j0, j1]) for (const i of [i0, i1]) {
          const v = ev(i, j, k);
          if (Math.abs(v) < mn) mn = Math.abs(v);
          sgn = v;
        }
        const skip = mn > far;
        for (let k = k0; k <= k1; k++) for (let j = j0; j <= j1; j++) for (let i = i0; i <= i1; i++) {
          const n = at(i, j, k);
          if (!Number.isNaN(val[n])) continue;
          val[n] = skip ? sgn : sdf(X(i), Y(j), Z(k));
        }
      }
    }
  }
  // One vertex per cell the surface crosses: the mean of its edge crossings.
  const cell = new Int32Array((nx - 1) * (ny - 1) * (nz - 1)).fill(-1);
  const cat = (i, j, k) => (k * (ny - 1) + j) * (nx - 1) + i;
  const pos = [];
  const EDGES = [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]];
  const cv = new Float64Array(8);
  for (let k = 0; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
    let neg = 0;
    for (let c = 0; c < 8; c++) {
      const v = val[at(i + (c & 1), j + ((c >> 1) & 1), k + ((c >> 2) & 1))];
      cv[c] = v;
      if (v < 0) neg++;
    }
    if (neg === 0 || neg === 8) continue;
    let sx = 0, sy = 0, sz = 0, cnt = 0;
    for (const [a, b] of EDGES) {
      const va = cv[a], vb = cv[b];
      if ((va < 0) === (vb < 0)) continue;
      const t = va / (va - vb);
      sx += (a & 1) + t * ((b & 1) - (a & 1));
      sy += ((a >> 1) & 1) + t * (((b >> 1) & 1) - ((a >> 1) & 1));
      sz += ((a >> 2) & 1) + t * (((b >> 2) & 1) - ((a >> 2) & 1));
      cnt++;
    }
    cell[cat(i, j, k)] = pos.length / 3;
    pos.push(X(i + sx / cnt), Y(j + sy / cnt), Z(k + sz / cnt));
  }
  // A quad round every grid edge the surface crosses.
  const idx = [];
  const quad = (a, b, c, d, flip) => {
    if (a < 0 || b < 0 || c < 0 || d < 0) return;
    if (flip) idx.push(a, c, b, a, d, c);
    else idx.push(a, b, c, a, c, d);
  };
  for (let k = 1; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
    const a = val[at(i, j, k)], b = val[at(i + 1, j, k)];
    if ((a < 0) === (b < 0)) continue;
    quad(cell[cat(i, j - 1, k - 1)], cell[cat(i, j, k - 1)], cell[cat(i, j, k)], cell[cat(i, j - 1, k)], a < 0);
  }
  for (let k = 1; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) {
    const a = val[at(i, j, k)], b = val[at(i, j + 1, k)];
    if ((a < 0) === (b < 0)) continue;
    quad(cell[cat(i - 1, j, k - 1)], cell[cat(i - 1, j, k)], cell[cat(i, j, k)], cell[cat(i, j, k - 1)], a < 0);
  }
  for (let k = 0; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) {
    const a = val[at(i, j, k)], b = val[at(i, j, k + 1)];
    if ((a < 0) === (b < 0)) continue;
    quad(cell[cat(i - 1, j - 1, k)], cell[cat(i, j - 1, k)], cell[cat(i, j, k)], cell[cat(i - 1, j, k)], a < 0);
  }
  return { pos: new Float32Array(pos), idx: new Uint32Array(idx) };
}

// --------------------------------------------------------------- geometry

export function gradient(sdf, x, y, z, e) {
  const gx = sdf(x + e, y, z) - sdf(x - e, y, z);
  const gy = sdf(x, y + e, z) - sdf(x, y - e, z);
  const gz = sdf(x, y, z + e) - sdf(x, y, z - e);
  const l = Math.hypot(gx, gy, gz) || 1;
  return [gx / l, gy / l, gz / l];
}

// Pulls each vertex onto the surface along the field's gradient.
export function project(sdf, pos, iters, maxMove) {
  for (let v = 0; v < pos.length; v += 3) {
    let x = pos[v], y = pos[v + 1], z = pos[v + 2];
    const x0 = x, y0 = y, z0 = z;
    for (let it = 0; it < iters; it++) {
      const d = sdf(x, y, z);
      const g = gradient(sdf, x, y, z, 0.002);
      x -= g[0] * d; y -= g[1] * d; z -= g[2] * d;
    }
    const mv = Math.hypot(x - x0, y - y0, z - z0);
    if (mv > maxMove) {
      const s = maxMove / mv;
      x = x0 + (x - x0) * s; y = y0 + (y - y0) * s; z = z0 + (z - z0) * s;
    }
    pos[v] = x; pos[v + 1] = y; pos[v + 2] = z;
  }
}

// Smooth vertex normals from the field (a wide step, so the fine relief left
// to the normal map does not ripple the outline).
export function fieldNormals(sdf, pos, e) {
  const n = new Float32Array(pos.length);
  for (let v = 0; v < pos.length; v += 3) {
    const g = gradient(sdf, pos[v], pos[v + 1], pos[v + 2], e);
    n[v] = g[0]; n[v + 1] = g[1]; n[v + 2] = g[2];
  }
  return n;
}

// Turns every triangle so it faces along its vertices' normals.
export function orient(pos, nrm, idx) {
  let flipped = 0;
  for (let t = 0; t < idx.length; t += 3) {
    const a = idx[t] * 3, b = idx[t + 1] * 3, c = idx[t + 2] * 3;
    const ux = pos[b] - pos[a], uy = pos[b + 1] - pos[a + 1], uz = pos[b + 2] - pos[a + 2];
    const vx = pos[c] - pos[a], vy = pos[c + 1] - pos[a + 1], vz = pos[c + 2] - pos[a + 2];
    const fx = uy * vz - uz * vy, fy = uz * vx - ux * vz, fz = ux * vy - uy * vx;
    const mx = nrm[a] + nrm[b] + nrm[c], my = nrm[a + 1] + nrm[b + 1] + nrm[c + 1], mz = nrm[a + 2] + nrm[b + 2] + nrm[c + 2];
    if (fx * mx + fy * my + fz * mz < 0) {
      const s = idx[t + 1];
      idx[t + 1] = idx[t + 2];
      idx[t + 2] = s;
      flipped++;
    }
  }
  return flipped;
}

// Surface nets wind every face the same way; turn the whole mesh outward if
// most faces point against the field's normals. Flipping faces one by one
// would break that consistency wherever the sampled normal is noisy.
export function orientAll(pos, nrm, idx) {
  let agree = 0;
  for (let t = 0; t < idx.length; t += 3) {
    const a = idx[t] * 3, b = idx[t + 1] * 3, c = idx[t + 2] * 3;
    const ux = pos[b] - pos[a], uy = pos[b + 1] - pos[a + 1], uz = pos[b + 2] - pos[a + 2];
    const vx = pos[c] - pos[a], vy = pos[c + 1] - pos[a + 1], vz = pos[c + 2] - pos[a + 2];
    const fx = uy * vz - uz * vy, fy = uz * vx - ux * vz, fz = ux * vy - uy * vx;
    const mx = nrm[a] + nrm[b] + nrm[c], my = nrm[a + 1] + nrm[b + 1] + nrm[c + 1], mz = nrm[a + 2] + nrm[b + 2] + nrm[c + 2];
    agree += fx * mx + fy * my + fz * mz < 0 ? -1 : 1;
  }
  if (agree >= 0) return 0;
  for (let t = 0; t < idx.length; t += 3) {
    const s = idx[t + 1];
    idx[t + 1] = idx[t + 2];
    idx[t + 2] = s;
  }
  return idx.length / 3;
}

// Vertex normals from the mesh itself: each face's normal, weighted by its
// angle at the vertex. The decimator keeps the winding consistent, so these
// never fold, where a field sampled with a wide step can on thin parts.
export function meshNormals(pos, idx) {
  const out = new Float32Array(pos.length);
  for (let t = 0; t < idx.length; t += 3) {
    const v = [idx[t] * 3, idx[t + 1] * 3, idx[t + 2] * 3];
    const ux = pos[v[1]] - pos[v[0]], uy = pos[v[1] + 1] - pos[v[0] + 1], uz = pos[v[1] + 2] - pos[v[0] + 2];
    const wx = pos[v[2]] - pos[v[0]], wy = pos[v[2] + 1] - pos[v[0] + 1], wz = pos[v[2] + 2] - pos[v[0] + 2];
    let fx = uy * wz - uz * wy, fy = uz * wx - ux * wz, fz = ux * wy - uy * wx;
    const fl = Math.hypot(fx, fy, fz);
    if (fl < 1e-12) continue;
    fx /= fl; fy /= fl; fz /= fl;
    for (let k = 0; k < 3; k++) {
      const p = v[k], q = v[(k + 1) % 3], r = v[(k + 2) % 3];
      const ax = pos[q] - pos[p], ay = pos[q + 1] - pos[p + 1], az = pos[q + 2] - pos[p + 2];
      const bx = pos[r] - pos[p], by = pos[r + 1] - pos[p + 1], bz = pos[r + 2] - pos[p + 2];
      const d = (ax * bx + ay * by + az * bz) / (Math.hypot(ax, ay, az) * Math.hypot(bx, by, bz) || 1);
      const ang = Math.acos(Math.max(-1, Math.min(1, d)));
      out[p] += fx * ang; out[p + 1] += fy * ang; out[p + 2] += fz * ang;
    }
  }
  for (let i = 0; i < out.length; i += 3) {
    const l = Math.hypot(out[i], out[i + 1], out[i + 2]) || 1;
    out[i] /= l; out[i + 1] /= l; out[i + 2] /= l;
  }
  return out;
}

// Normals that keep a sharp edge sharp: a vertex is split where faces meeting
// at it turn more than `deg` degrees from each other, and each copy averages
// only the faces on its side (by angle, as meshNormals). A decimated roof's
// eave or knee otherwise bends the slope's normals toward the eave's
// underside, and a long triangle carries that dark band far up the slope.
// Returns { pos, nrm, idx } with the copies added.
export function creaseNormals(pos, idx, deg) {
  const nt = idx.length / 3, cosT = Math.cos((deg * Math.PI) / 180);
  const fn = new Float32Array(nt * 3), fa = new Float32Array(idx.length);
  for (let t = 0; t < nt; t++) {
    const v = [idx[3 * t] * 3, idx[3 * t + 1] * 3, idx[3 * t + 2] * 3];
    const ux = pos[v[1]] - pos[v[0]], uy = pos[v[1] + 1] - pos[v[0] + 1], uz = pos[v[1] + 2] - pos[v[0] + 2];
    const wx = pos[v[2]] - pos[v[0]], wy = pos[v[2] + 1] - pos[v[0] + 1], wz = pos[v[2] + 2] - pos[v[0] + 2];
    let fx = uy * wz - uz * wy, fy = uz * wx - ux * wz, fz = ux * wy - uy * wx;
    const fl = Math.hypot(fx, fy, fz) || 1;
    fn[3 * t] = fx / fl; fn[3 * t + 1] = fy / fl; fn[3 * t + 2] = fz / fl;
    for (let k = 0; k < 3; k++) {
      const p = v[k], q = v[(k + 1) % 3], r = v[(k + 2) % 3];
      const ax = pos[q] - pos[p], ay = pos[q + 1] - pos[p + 1], az = pos[q + 2] - pos[p + 2];
      const bx = pos[r] - pos[p], by = pos[r + 1] - pos[p + 1], bz = pos[r + 2] - pos[p + 2];
      const d = (ax * bx + ay * by + az * bz) / (Math.hypot(ax, ay, az) * Math.hypot(bx, by, bz) || 1);
      fa[3 * t + k] = Math.acos(Math.max(-1, Math.min(1, d)));
    }
  }
  const nv = pos.length / 3, around = Array.from({ length: nv }, () => []);
  for (let i = 0; i < idx.length; i++) around[idx[i]].push(i);
  const P = [], N = [], out = new Uint32Array(idx.length);
  for (let v = 0; v < nv; v++) {
    const corners = around[v];
    const copies = []; // { n: [x, y, z], at: index }
    for (const c of corners) {
      const t = (c / 3) | 0;
      let x = 0, y = 0, z = 0;
      for (const o of corners) {
        const u = (o / 3) | 0;
        if (fn[3 * t] * fn[3 * u] + fn[3 * t + 1] * fn[3 * u + 1] + fn[3 * t + 2] * fn[3 * u + 2] < cosT) continue;
        x += fn[3 * u] * fa[o]; y += fn[3 * u + 1] * fa[o]; z += fn[3 * u + 2] * fa[o];
      }
      const l = Math.hypot(x, y, z) || 1;
      x /= l; y /= l; z /= l;
      let hit = copies.find((k) => k.n[0] * x + k.n[1] * y + k.n[2] * z > 0.999);
      if (!hit) {
        hit = { n: [x, y, z], at: P.length / 3 };
        copies.push(hit);
        P.push(pos[3 * v], pos[3 * v + 1], pos[3 * v + 2]);
        N.push(x, y, z);
      }
      out[c] = hit.at;
    }
  }
  return { pos: new Float32Array(P), nrm: new Float32Array(N), idx: out };
}

// Keeps only the vertices the index buffer uses.
export function compact(pos, idx, extra = []) {
  const map = new Int32Array(pos.length / 3).fill(-1);
  let n = 0;
  const out = new Uint32Array(idx.length);
  for (let i = 0; i < idx.length; i++) {
    let m = map[idx[i]];
    if (m < 0) {
      m = n++;
      map[idx[i]] = m;
    }
    out[i] = m;
  }
  const remap = (src, w) => {
    const dst = new Float32Array(n * w);
    for (let v = 0; v < map.length; v++) {
      if (map[v] < 0) continue;
      for (let c = 0; c < w; c++) dst[map[v] * w + c] = src[v * w + c];
    }
    return dst;
  };
  return { pos: remap(pos, 3), idx: out, extra: extra.map(([a, w]) => remap(a, w)) };
}

// Drops triangles of a surface's flat underside (never seen; the ground hides it).
export function dropUnderside(pos, idx, y0) {
  const keep = [];
  for (let t = 0; t < idx.length; t += 3) {
    const a = idx[t] * 3, b = idx[t + 1] * 3, c = idx[t + 2] * 3;
    if (pos[a + 1] < y0 && pos[b + 1] < y0 && pos[c + 1] < y0) continue;
    keep.push(idx[t], idx[t + 1], idx[t + 2]);
  }
  return new Uint32Array(keep);
}

export async function decimate(pos, nrm, idx, targetTris, maxError) {
  await MeshoptSimplifier.ready;
  MeshoptSimplifier.useExperimentalFeatures = true;
  let out;
  try {
    [out] = MeshoptSimplifier.simplifyWithAttributes(idx, pos, 3, nrm, 3, [0.35, 0.35, 0.35], null, targetTris * 3, maxError, []);
  } catch (e) {
    [out] = MeshoptSimplifier.simplify(idx, pos, 3, targetTris * 3, maxError, []);
  }
  return out;
}

// ------------------------------------------------------------------ atlas

let XA = null;
async function xatlas() {
  if (XA) return XA;
  const create = require(path.join(here, '../node_modules/xatlasjs/dist/node/xatlas.js'));
  const Cls = Api(create);
  const wasm = path.join(here, '../node_modules/xatlasjs/dist/node/xatlas.wasm');
  XA = await new Promise((res) => {
    const a = new Cls(() => res(a), () => wasm);
  });
  return XA;
}

// Unwraps several meshes into one atlas. Each mesh is {pos, nrm, idx}; the
// result gives each its split vertices, normals, indices and uvs in 0..1.
function surfaceArea(meshes) {
  let s = 0;
  for (const me of meshes) {
    const p = me.pos, ix = me.idx, k2 = (me.texel ?? 1) ** 2;
    for (let t = 0; t < ix.length; t += 3) {
      const a = ix[t] * 3, b = ix[t + 1] * 3, c = ix[t + 2] * 3;
      const ux = p[b] - p[a], uy = p[b + 1] - p[a + 1], uz = p[b + 2] - p[a + 2];
      const vx = p[c] - p[a], vy = p[c + 1] - p[a + 1], vz = p[c + 2] - p[a + 2];
      s += 0.5 * k2 * Math.hypot(uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx);
    }
  }
  return s;
}

// Chart growth: normals may bend further inside one chart than xatlas's
// default, so the decimated mesh's small facets join big charts instead of
// shattering into thousands of islands.
const CHARTS = {
  maxIterations: 2, normalDeviationWeight: 0.6, roundnessWeight: 0.01, straightnessWeight: 3, normalSeamWeight: 4,
  textureSeamWeight: 0.5, maxCost: 8, maxChartArea: 0, maxBoundaryLength: 0,
};

export async function unwrap(meshes, resolution, padding) {
  const xa = await xatlas();
  // Texel density chosen so the charts fill one atlas of the given size:
  // xatlas sizes the atlas to the charts when no resolution is set, so scale
  // the density by how far that size is from the one wanted, and repeat.
  const area = surfaceArea(meshes);
  let tpu = resolution * Math.sqrt(0.6 / area);
  let at = null;
  for (let tries = 0; tries < 8; tries++) {
    if (at) xa.destroyAtlas();
    xa.createAtlas();
    for (let m = 0; m < meshes.length; m++) {
      const me = meshes[m];
      // A mesh with `texel` takes that many times the atlas's density (its
      // charts are packed as if it were that much bigger); the uvs are the
      // same, the positions handed back are its own.
      const k = me.texel ?? 1;
      const pos = k === 1 ? me.pos : me.pos.map((v) => v * k);
      xa.addMesh(new Uint16Array(me.idx), pos, me.nrm, null, m, true, false, 1);
    }
    at = xa.generateAtlas(
      CHARTS,
      { resolution: 0, padding, bilinear: true, rotateCharts: true, blockAlign: false, bruteForce: true, texelsPerUnit: tpu },
    );
    const side = Math.max(at.width, at.height);
    if (side <= resolution && side > resolution * 0.97) break;
    tpu *= (resolution * 0.985) / side;
  }
  const out = at.meshes.map((r) => {
    const me = meshes[r.mesh];
    const n = r.vertexCount;
    const pos = new Float32Array(n * 3), nrm = new Float32Array(n * 3), uv = new Float32Array(n * 2);
    let mx = 0;
    for (let i = 0; i < r.vertex.coords1.length; i++) mx = Math.max(mx, r.vertex.coords1[i]);
    const su = mx > 1.5 ? 1 / at.width : 1, sv = mx > 1.5 ? 1 / at.height : 1;
    for (let i = 0; i < n; i++) {
      const o = r.oldIndexes[i];
      for (let c = 0; c < 3; c++) {
        pos[i * 3 + c] = me.pos[o * 3 + c];
        nrm[i * 3 + c] = me.nrm[o * 3 + c];
      }
      uv[i * 2] = r.vertex.coords1[i * 2] * su;
      uv[i * 2 + 1] = r.vertex.coords1[i * 2 + 1] * sv;
    }
    return { pos, nrm, uv, idx: new Uint32Array(r.index) };
  });
  // xatlas packs into its own size; scale the uvs so the atlas fills the square.
  xa.destroyAtlas();
  return { meshes: out, width: at.width, height: at.height, count: at.atlasCount };
}

// Rasterises triangles into texel space. For each covered texel it gives the
// part, its interpolated position and normal. `meshes[i].part` names the part.
export function rasterise(meshes, size) {
  const owner = new Int32Array(size * size).fill(-1);
  const data = new Float32Array(size * size * 6);
  for (let m = 0; m < meshes.length; m++) {
    const { pos, nrm, uv, idx } = meshes[m];
    for (let t = 0; t < idx.length; t += 3) {
      const ia = idx[t], ib = idx[t + 1], ic = idx[t + 2];
      const ax = uv[ia * 2] * size, ay = uv[ia * 2 + 1] * size;
      const bx = uv[ib * 2] * size, by = uv[ib * 2 + 1] * size;
      const cx = uv[ic * 2] * size, cy = uv[ic * 2 + 1] * size;
      const area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
      if (Math.abs(area) < 1e-12) continue;
      const x0 = Math.max(0, Math.floor(Math.min(ax, bx, cx) - 1)), x1 = Math.min(size - 1, Math.ceil(Math.max(ax, bx, cx) + 1));
      const y0 = Math.max(0, Math.floor(Math.min(ay, by, cy) - 1)), y1 = Math.min(size - 1, Math.ceil(Math.max(ay, by, cy) + 1));
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
        const px = x + 0.5, py = y + 0.5;
        let w0 = ((bx - px) * (cy - py) - (by - py) * (cx - px)) / area;
        let w1 = ((cx - px) * (ay - py) - (cy - py) * (ax - px)) / area;
        let w2 = 1 - w0 - w1;
        // Texels a hair outside the triangle (its edge pixels) are kept but
        // clamped to it; texels well inside always win.
        const inside = w0 >= 0 && w1 >= 0 && w2 >= 0;
        const o = y * size + x;
        if (!inside) {
          if (owner[o] >= 0) continue;
          const tol = 1.0 / Math.sqrt(Math.abs(area));
          if (w0 < -tol || w1 < -tol || w2 < -tol) continue;
          w0 = Math.max(0, w0); w1 = Math.max(0, w1); w2 = Math.max(0, w2);
          const s = w0 + w1 + w2;
          w0 /= s; w1 /= s; w2 /= s;
          owner[o] = -2 - m; // provisional
        } else {
          owner[o] = m;
        }
        for (let c = 0; c < 3; c++) {
          data[o * 6 + c] = pos[ia * 3 + c] * w0 + pos[ib * 3 + c] * w1 + pos[ic * 3 + c] * w2;
          data[o * 6 + 3 + c] = nrm[ia * 3 + c] * w0 + nrm[ib * 3 + c] * w1 + nrm[ic * 3 + c] * w2;
        }
      }
    }
  }
  for (let o = 0; o < owner.length; o++) if (owner[o] <= -2) owner[o] = -2 - owner[o];
  return { owner, data };
}

// Grows the baked texels outwards into the empty ones, so mipmaps and
// filtering never pull in the background.
export function dilate(img, chans, owner, size, passes) {
  let filled = new Uint8Array(size * size);
  for (let o = 0; o < filled.length; o++) filled[o] = owner[o] >= 0 ? 1 : 0;
  for (let p = 0; p < passes; p++) {
    const next = filled.slice();
    for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
      const o = y * size + x;
      if (filled[o]) continue;
      let n = 0;
      const acc = new Float32Array(chans);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]) {
        const xx = x + dx, yy = y + dy;
        if (xx < 0 || yy < 0 || xx >= size || yy >= size) continue;
        const q = yy * size + xx;
        if (!filled[q]) continue;
        for (let c = 0; c < chans; c++) acc[c] += img[q * chans + c];
        n++;
      }
      if (n === 0) continue;
      for (let c = 0; c < chans; c++) img[o * chans + c] = acc[c] / n;
      next[o] = 1;
    }
    filled = next;
  }
}
// Blunts a decimated mesh's knife edges: each vertex on a convex fold
// sharper than `deg` (its two faces turned more than that from each other)
// is pulled toward the middle of its ring, a few times over. A vertex higher
// than `keepAbove` (in the mesh's own units) is left where it is: a carving
// whose points are its form, such as the vault's star, keeps them.
export function bluntFins(pos, idx, deg = 100, rounds = 12, pull = 0.3, keepAbove = Infinity) {
  const nv = pos.length / 3, nt = idx.length / 3;
  const lim = Math.cos((deg * Math.PI) / 180);
  const ring = Array.from({ length: nv }, () => new Set());
  for (let t = 0; t < nt; t++)
    for (let e = 0; e < 3; e++) {
      const a = idx[t * 3 + e], b = idx[t * 3 + ((e + 1) % 3)];
      ring[a].add(b);
      ring[b].add(a);
    }
  const P = (v, c) => pos[v * 3 + c];
  const normal = (t) => {
    const a = idx[t * 3], b = idx[t * 3 + 1], c = idx[t * 3 + 2];
    const u = [P(b, 0) - P(a, 0), P(b, 1) - P(a, 1), P(b, 2) - P(a, 2)];
    const w = [P(c, 0) - P(a, 0), P(c, 1) - P(a, 1), P(c, 2) - P(a, 2)];
    const n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
    const l = Math.hypot(...n) || 1;
    return n.map((x) => x / l);
  };
  let left = 0;
  for (let r = 0; r <= rounds; r++) {
    const edges = new Map();
    for (let t = 0; t < nt; t++)
      for (let e = 0; e < 3; e++) {
        const a = idx[t * 3 + e], b = idx[t * 3 + ((e + 1) % 3)];
        const k = a < b ? a * nv + b : b * nv + a;
        (edges.get(k) || edges.set(k, []).get(k)).push(t);
      }
    const sharp = new Set();
    for (const [k, ts] of edges) {
      if (ts.length !== 2) continue;
      const n0 = normal(ts[0]), n1 = normal(ts[1]);
      if (n0[0] * n1[0] + n0[1] * n1[1] + n0[2] * n1[2] >= lim) continue;
      // Convex when the second face's far corner lies behind the first face.
      const t1 = ts[1], a = Math.floor(k / nv), b = k % nv;
      let o = idx[t1 * 3];
      for (let c = 0; c < 3; c++) if (idx[t1 * 3 + c] !== a && idx[t1 * 3 + c] !== b) o = idx[t1 * 3 + c];
      const d = n0[0] * (P(o, 0) - P(a, 0)) + n0[1] * (P(o, 1) - P(a, 1)) + n0[2] * (P(o, 2) - P(a, 2));
      if (d < 0) {
        if (P(a, 1) <= keepAbove) sharp.add(a);
        if (P(b, 1) <= keepAbove) sharp.add(b);
      }
    }
    left = sharp.size;
    if (r === rounds || !sharp.size) break;
    const moved = [];
    for (const v of sharp) {
      const m = [0, 0, 0];
      for (const u of ring[v]) for (let c = 0; c < 3; c++) m[c] += P(u, c) / ring[v].size;
      moved.push([v, m]);
    }
    for (const [v, m] of moved) for (let c = 0; c < 3; c++) pos[v * 3 + c] += (m[c] - pos[v * 3 + c]) * pull;
  }
  return left;
}
