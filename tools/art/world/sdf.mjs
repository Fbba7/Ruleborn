// Signed distance helpers for the world's sculpted buildings (3D quality
// plan, task H). Scalar arguments throughout: the mesher and the baker call
// these millions of times, so nothing here allocates.

export const clamp = (x, a, b) => (x < a ? a : x > b ? b : x);
export const mix = (a, b, t) => a + (b - a) * t;
export const smoothstep = (a, b, x) => {
  const t = clamp((x - a) / (b - a), 0, 1);
  return t * t * (3 - 2 * t);
};
export const len2 = (x, y) => Math.sqrt(x * x + y * y);
export const len3 = (x, y, z) => Math.sqrt(x * x + y * y + z * z);

// Polynomial smooth minimum and maximum (k is the blend width).
export function smin(a, b, k) {
  const h = clamp(0.5 + (0.5 * (b - a)) / k, 0, 1);
  return mix(b, a, h) - k * h * (1 - h);
}
export function smax(a, b, k) {
  return -smin(-a, -b, k);
}

export const sphere = (x, y, z, r) => len3(x, y, z) - r;

// A box of half sizes (bx, by, bz) with its edges rounded by r.
export function roundBox(x, y, z, bx, by, bz, r) {
  const qx = Math.abs(x) - bx + r;
  const qy = Math.abs(y) - by + r;
  const qz = Math.abs(z) - bz + r;
  const ox = Math.max(qx, 0), oy = Math.max(qy, 0), oz = Math.max(qz, 0);
  return len3(ox, oy, oz) + Math.min(Math.max(qx, Math.max(qy, qz)), 0) - r;
}

// An upright cylinder of radius r between y0 and y1, its rims rounded by e.
export function cylY(x, y, z, r, y0, y1, e = 0) {
  const h = (y1 - y0) / 2;
  const dx = len2(x, z) - r + e;
  const dy = Math.abs(y - (y0 + y1) / 2) - h + e;
  return Math.min(Math.max(dx, dy), 0) + len2(Math.max(dx, 0), Math.max(dy, 0)) - e;
}

// A cylinder along z, radius r, between z0 and z1, rims rounded by e.
export function cylZ(x, y, z, r, z0, z1, e = 0) {
  return cylY(x, z, y, r, z0, z1, e);
}

// A torus round the y axis (major R, tube r).
export const torusY = (x, y, z, R, r) => len2(len2(x, z) - R, y) - r;
// A torus round the z axis, in the xy plane.
export const torusZ = (x, y, z, R, r) => len2(len2(x, y) - R, z) - r;

// An ellipsoid (iq's bound, good near the surface).
export function ellipsoid(x, y, z, rx, ry, rz) {
  const k0 = len3(x / rx, y / ry, z / rz);
  const k1 = len3(x / (rx * rx), y / (ry * ry), z / (rz * rz));
  return k1 > 1e-9 ? (k0 * (k0 - 1)) / k1 : -Math.min(rx, Math.min(ry, rz));
}

export function capsule(x, y, z, ax, ay, az, bx, by, bz, r) {
  const px = x - ax, py = y - ay, pz = z - az;
  const ex = bx - ax, ey = by - ay, ez = bz - az;
  const h = clamp((px * ex + py * ey + pz * ez) / (ex * ex + ey * ey + ez * ez), 0, 1);
  return len3(px - ex * h, py - ey * h, pz - ez * h) - r;
}

// The distance in the xz plane to a regular octagon of apothem a (flat
// faces towards +x, +z and the diagonals at 45 degrees... rotated by 22.5).
const C8 = Math.cos(Math.PI / 8), S8 = Math.sin(Math.PI / 8);
export function octagon2(x, z, a) {
  // iq's sdOctogon, its flats facing the axes.
  const kx = -0.9238795325, ky = 0.3826834323, kz = 0.4142135623;
  let px = Math.abs(x), py = Math.abs(z);
  let d = 2 * Math.min(kx * px + ky * py, 0);
  px -= d * kx; py -= d * ky;
  d = 2 * Math.min(-kx * px + ky * py, 0);
  px -= d * -kx; py -= d * ky;
  px -= clamp(px, -kz * a, kz * a);
  py -= a;
  return len2(px, py) * Math.sign(py);
}
export function octPrism(x, y, z, a, y0, y1, e = 0) {
  const dx = octagon2(x, z, a - e) - 0 + 0;
  const dxx = dx;
  const dy = Math.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + e;
  return Math.min(Math.max(dxx, dy), 0) + len2(Math.max(dxx, 0), Math.max(dy, 0)) - e;
}
export { C8, S8 };

// iq's five-pointed star in 2D (outer radius r, inner ratio rf).
export function star5(x, y, r, rf) {
  const k1x = 0.809016994375, k1y = -0.587785252292;
  const k2x = -k1x, k2y = k1y;
  let px = Math.abs(x), py = y;
  let d = 2 * Math.max(k1x * px + k1y * py, 0);
  px -= d * k1x; py -= d * k1y;
  d = 2 * Math.max(k2x * px + k2y * py, 0);
  px -= d * k2x; py -= d * k2y;
  px = Math.abs(px);
  py -= r;
  const bax = rf * -k1y - 0, bay = rf * k1x - 1;
  const h = clamp((px * bax + py * bay) / (bax * bax + bay * bay), 0, r);
  const qx = px - bax * h, qy = py - bay * h;
  return len2(qx, qy) * Math.sign(py * bax - px * bay);
}

// Hashes and value noise, seeded and stable across runs.
export function hash3(x, y, z) {
  let h = (x | 0) * 374761393 + (y | 0) * 668265263 + (z | 0) * 2147483647;
  h = (h ^ (h >>> 13)) * 1274126177;
  h = h ^ (h >>> 16);
  return (h >>> 0) / 4294967296;
}
export function hash2(x, y) {
  return hash3(x, y, 1013);
}

export function noise3(x, y, z) {
  const ix = Math.floor(x), iy = Math.floor(y), iz = Math.floor(z);
  const fx = x - ix, fy = y - iy, fz = z - iz;
  const ux = fx * fx * (3 - 2 * fx), uy = fy * fy * (3 - 2 * fy), uz = fz * fz * (3 - 2 * fz);
  const a = hash3(ix, iy, iz), b = hash3(ix + 1, iy, iz);
  const c = hash3(ix, iy + 1, iz), d = hash3(ix + 1, iy + 1, iz);
  const e = hash3(ix, iy, iz + 1), f = hash3(ix + 1, iy, iz + 1);
  const g = hash3(ix, iy + 1, iz + 1), h = hash3(ix + 1, iy + 1, iz + 1);
  const x0 = mix(mix(a, b, ux), mix(c, d, ux), uy);
  const x1 = mix(mix(e, f, ux), mix(g, h, ux), uy);
  return mix(x0, x1, uz) * 2 - 1;
}

export function fbm3(x, y, z, oct = 4) {
  let s = 0, a = 0.5, f = 1;
  for (let i = 0; i < oct; i++) {
    s += a * noise3(x * f, y * f, z * f);
    f *= 2.03;
    a *= 0.5;
  }
  return s;
}

// Cellular noise in the xz plane: the nearest cell's id, and the distance to
// the border with the next one (for flagstones and cobbles).
export function voronoi2(x, z, jitter = 0.85) {
  const ix = Math.floor(x), iz = Math.floor(z);
  let d1 = 1e9, d2 = 1e9, id = 0, cx1 = 0, cz1 = 0;
  for (let j = -1; j <= 1; j++) {
    for (let i = -1; i <= 1; i++) {
      const gx = ix + i, gz = iz + j;
      const px = gx + 0.5 + (hash2(gx, gz) - 0.5) * jitter;
      const pz = gz + 0.5 + (hash2(gz * 7 + 3, gx * 13 + 1) - 0.5) * jitter;
      const d = len2(px - x, pz - z);
      if (d < d1) {
        d2 = d1; d1 = d; id = hash2(gx * 31 + 7, gz * 17 + 5); cx1 = px; cz1 = pz;
      } else if (d < d2) {
        d2 = d;
      }
    }
  }
  // The exact border distance needs a second pass against the nearest seed.
  let edge = 1e9;
  for (let j = -2; j <= 2; j++) {
    for (let i = -2; i <= 2; i++) {
      const gx = ix + i, gz = iz + j;
      const px = gx + 0.5 + (hash2(gx, gz) - 0.5) * jitter;
      const pz = gz + 0.5 + (hash2(gz * 7 + 3, gx * 13 + 1) - 0.5) * jitter;
      const dx = px - cx1, dz = pz - cz1;
      const l = len2(dx, dz);
      if (l < 1e-6) continue;
      const mx = (px + cx1) / 2, mz = (pz + cz1) / 2;
      const e = ((mx - x) * dx + (mz - z) * dz) / l;
      if (e < edge) edge = e;
    }
  }
  return { id, edge, d1, d2, cx: cx1, cz: cz1 };
}
