// The shared hand paint of the world's sculpted buildings (3D quality plan,
// task 5). A building module lists its materials, each with a light, a mid
// and a shadow tone, a kind (how it is painted) and the tint mask channel it
// feeds; `painter` turns that table into the module's `paint` function.
//
// The route decision's conditions (plan section 6) are built in:
//   - the key light is the game's sun (12, 20, 8), so the baked light and the
//     game's light agree; a main form's shade side is painted well below its
//     lit side (the `form` ramp), cooler, toward the toon ramp's violet;
//   - detail that reads at the play camera comes first: each material's own
//     pattern is broad (blocks, tiers, planks) before it is fine;
//   - one neutral bake: everything is painted in heart's colours and the
//     game tints walls, roofs, trim and glows through the mask.
//
// A building the game turns to face its lanes (every kind but the round
// vault) cannot carry the sun in its bake: turned a quarter, its baked lit
// side would face away from the game's sun. Its table is painted with
// `{ turns: true }`: the key light comes from straight overhead (tops lit,
// sides even, undersides dark), and world_model.gdshader's own sun light
// makes the lit and shade sides in the game, whichever way it faces.

import { clamp, mix, smoothstep, len2, len3, fbm3, noise3, hash2, voronoi2 } from './sdf.mjs';

export const hex = (h) => [parseInt(h.slice(1, 3), 16) / 255, parseInt(h.slice(3, 5), 16) / 255, parseInt(h.slice(5, 7), 16) / 255];
export const lerp3 = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];
export const mul3 = (a, k) => [a[0] * k, a[1] * k, a[2] * k];

export const SHADE = hex('#5C4A9C'); // the violet of the toon ramp's shadow
export const LX = 12, LY = 20, LZ = 8;
const LL = len3(LX, LY, LZ);
export const L = [LX / LL, LY / LL, LZ / LL];
export const V = [0, 0.72, 0.69]; // the play camera's view, from above and in front

export const ndotl = (nx, ny, nz) => nx * L[0] + ny * L[1] + nz * L[2];

// Kinds of material.
//   form: a main form (walls, roofs, stone): the wide lit-to-shade ramp.
//   soft: a smaller part: a narrower ramp, so it does not go muddy.
//   metal: polished, with a highlight where the light glances off.
//   glow: lit from inside (windows, fire, gems): no shading.
//   matte: dark parts (iron, openings).
export const FORM = 'form', SOFT = 'soft', METAL = 'metal', GLOW = 'glow', MATTE = 'matte';

// Tint mask channels.
export const WALL = 'wall', ROOF = 'roof', TRIM = 'trim';

// Flagstones on a pad: each stone its own tone, darker joints, a lighter worn
// middle, and moss creeping in from the rim (r0 to r1 from the centre).
export function flagstones(x, z, pal, size, r0, r1) {
  const v = voronoi2(x / size + 11.3, z / size + 4.7, 0.9);
  let c = lerp3(pal[1], v.id > 0.5 ? pal[0] : lerp3(pal[1], pal[2], 0.35), Math.abs(v.id - 0.5) * 1.2);
  const e = v.edge * size;
  c = lerp3(c, pal[2], (1 - smoothstep(0.0, size * 0.12, e)) * 0.6);
  c = lerp3(c, pal[0], smoothstep(size * 0.16, size * 0.42, e) * 0.25);
  const r = len2(x, z);
  const moss = hex('#5E7E36');
  const creep = smoothstep(r0, r1, r + fbm3(x * 9, 0, z * 9, 2) * 0.12);
  c = lerp3(c, moss, (1 - smoothstep(0.0, size * 0.2, e)) * creep * 0.8);
  c = lerp3(c, lerp3(moss, pal[2], 0.35), smoothstep(r1 - 0.08, r1 + 0.04, r) * 0.7);
  return c;
}

// Blocks laid in courses on a wall: `u` along the wall, `v` up it (metres),
// block `w` by `h`, each course offset by half a block. Returns the block's
// id (0 to 1) and how far the point is from its nearest joint.
export function blocks(u, v, w, h, seed = 0) {
  const row = Math.floor(v / h);
  const fv = v - row * h;
  const a = u / w + (row % 2) * 0.5 + seed * 0.37;
  const col = Math.floor(a);
  const fa = (a - col) * w;
  const e = Math.min(fv, h - fv, fa, w - fa);
  return { id: hash2(col + 31 * seed, row + 7), e, row, col };
}

// A stone colour from a block layout: the block's own tone, lighter in its
// middle, its joints dark.
export function stoneFrom(pal, b, jointW) {
  let c = lerp3(pal[1], b.id > 0.5 ? pal[0] : pal[2], Math.abs(b.id - 0.5) * 0.55);
  c = lerp3(c, pal[0], smoothstep(jointW * 1.5, jointW * 4, b.e) * 0.2);
  const joint = 1 - smoothstep(jointW * 0.4, jointW * 1.4, b.e);
  return lerp3(c, mul3(pal[2], 0.62), joint * 0.85);
}

// Wood planks running along `u`, each `w` wide across `v`, with grain.
export function planks(u, v, w, pal, x, y, z) {
  const k = Math.floor(v / w);
  const f = v / w - k;
  const id = hash2(k, 5);
  let c = lerp3(pal[1], id > 0.5 ? pal[0] : pal[2], Math.abs(id - 0.5) * 0.6);
  const grain = noise3(u * 9 + id * 13, v * 60, 1.7);
  c = lerp3(c, pal[2], clamp(grain, 0, 1) * 0.35);
  const gap = 1 - smoothstep(0.0, 0.12, Math.min(f, 1 - f));
  return lerp3(c, mul3(pal[2], 0.7), gap * 0.8);
}

// Builds a module's paint function from its material table.
//   table[m] = { pal: [light, mid, shadow], kind, mask, emit, pattern }
//   pattern(m, x, y, z, nx, ny, nz, pal) -> a base colour, or undefined for
//   the plain mid tone brightened toward its top.
// The paint returns [r, g, b, wall, roof, trim, glow], as bake.mjs reads it.
export function painter(table, opts = {}) {
  const turns = !!opts.turns;
  const K = turns ? [0, 1, 0] : L;
  return function paint(m, x, y, z, nx, ny, nz, ao, cx) {
    const spec = table[m] || table[0];
    const pal = spec.pal;
    const ndl = nx * K[0] + ny * K[1] + nz * K[2];
    const t = clamp(0.5 + 0.5 * ndl, 0, 1);
    let base = spec.pattern ? spec.pattern(m, x, y, z, nx, ny, nz, pal) : undefined;
    if (!base) base = lerp3(pal[1], pal[0], smoothstep(0.3, 0.9, ny) * 0.5);
    let col = base;
    const kind = spec.kind || SOFT;
    if (kind === GLOW) {
      col = base;
    } else {
      let lit;
      if (kind === FORM) lit = turns ? 0.74 + 0.36 * smoothstep(0.3, 0.95, t) : 0.46 + 0.72 * smoothstep(0.3, 0.95, t);
      else if (kind === METAL) {
        const hx = K[0] + V[0], hy = K[1] + V[1], hz = K[2] + V[2];
        const ndh = clamp((nx * hx + ny * hy + nz * hz) / len3(hx, hy, hz), 0, 1);
        col = lerp3(pal[2], col, smoothstep(-0.45, 0.35, ndl));
        col = lerp3(col, pal[0], clamp(Math.pow(ndh, 10) * 2.0, 0, 1));
        col = lerp3(col, [1, 1, 0.92], clamp((Math.pow(ndh, 40) - 0.2) * 1.4, 0, 0.7));
        lit = 0.8 + 0.25 * t;
      } else if (kind === MATTE) lit = 0.75 + 0.3 * t;
      else lit = turns ? 0.78 + 0.3 * smoothstep(0.15, 0.95, t) : 0.62 + 0.5 * smoothstep(0.15, 0.95, t);
      col = mul3(col, lit);
      // The shade side cools toward the toon ramp's violet; the lit side warms.
      if (kind === FORM || kind === SOFT) {
        const cool = (1 - smoothstep(0.35, 0.7, t)) * (kind === FORM ? 0.28 : 0.18);
        col = lerp3(col, [col[0] * SHADE[0] * 1.5, col[1] * SHADE[1] * 1.5, col[2] * SHADE[2] * 1.5], cool);
        const warm = smoothstep(0.7, 0.95, t) * 0.12;
        col = lerp3(col, [col[0] * 1.06 + 0.02, col[1] * 1.02 + 0.01, col[2] * 0.92], warm);
      }
      // Broad brush blotches.
      const blot = fbm3(x * 5.0, y * 5.0, z * 5.0, 3) * 0.5 + fbm3(x * 17, y * 17, z * 17, 2) * 0.2;
      col = lerp3(col, [col[0] * 1.12, col[1] * 1.1, col[2] * 1.04], clamp(blot, 0, 1) * 0.3);
      col = lerp3(col, [col[0] * 0.9, col[1] * 0.87, col[2] * 0.93], clamp(-blot, 0, 1) * 0.5);
      // Occlusion toward the violet shadow.
      const occ = 1 - ao;
      col = lerp3(col, [col[0] * SHADE[0] * 1.2, col[1] * SHADE[1] * 1.2, col[2] * SHADE[2] * 1.2], clamp(occ * 1.3, 0, 0.72));
      // Warm-lit worn edges.
      const edge = smoothstep(0.25, 0.75, cx);
      col = lerp3(col, [Math.min(1, col[0] * 1.22 + 0.07), Math.min(1, col[1] * 1.2 + 0.06), Math.min(1, col[2] * 1.12 + 0.04)], edge * 0.6);
      // Sky light on what faces up.
      const sky = clamp(ny, 0, 1) * ao;
      col = lerp3(col, [col[0] * 0.95 + 0.03, col[1] * 0.99 + 0.04, col[2] * 1.05 + 0.07], sky * 0.3);
      // Warm bounce low down from the sunlit ground.
      const low = (1 - smoothstep(0.05, 0.4, y)) * clamp(1 - ny, 0, 1);
      col = lerp3(col, [col[0] * 1.1 + 0.03, col[1] * 1.0 + 0.01, col[2] * 0.86], low * 0.4);
    }
    const w = spec.mask === WALL ? 1 : 0, r = spec.mask === ROOF ? 1 : 0, tr = spec.mask === TRIM ? 1 : 0;
    return [clamp(col[0], 0, 1), clamp(col[1], 0, 1), clamp(col[2], 0, 1), w, r, tr, spec.emit || 0];
  };
}

// The nearest-surface accumulator a module's fields share: `u(d, m)` keeps
// the nearest distance and its material, `done()` returns the distance and
// leaves the material in `acc.mat`.
export function accumulator() {
  const acc = { D: 1e9, M: 0, mat: 0 };
  acc.reset = () => {
    acc.D = 1e9;
    acc.M = 0;
  };
  acc.u = (d, m) => {
    if (d < acc.D) {
      acc.D = d;
      acc.M = m;
    }
  };
  acc.done = () => {
    acc.mat = acc.M;
    return acc.D;
  };
  return acc;
}
