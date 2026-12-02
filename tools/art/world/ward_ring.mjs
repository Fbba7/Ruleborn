// The stone ring the slice's wards stand in (ward_static_coil.mjs,
// ward_lantern_glare.mjs): eight cut stones set round a dark sunken well, at
// PieceKit.ward's measures (client/world/piece_kit.gd), in metres. Each stone
// has its own height and settle, a domed top whose rounded edges fall into
// shade, and a glyph of its ward carved into it, glowing; the well's rim
// glows too. The glyphs and the rim are carved in the bake only (DET > 0).

import { clamp, smoothstep, len2, len3, noise3, fbm3, hash2 } from './sdf.mjs';
import { hex, lerp3, mul3 } from './paint.mjs';

const TAU = Math.PI * 2;

// The ring's inner and outer radius and the stones' tops.
export const R0 = 0.265, R1 = 0.42;
const TOP = 0.065;

// The stones: eight, centred between the kit's studs.
const STONES = [];
for (let i = 0; i < 8; i++) {
  STONES.push({
    a: (i / 8) * TAU + TAU / 16,
    h: TOP - 0.012 + hash2(i, 11) * 0.022,
    tilt: (hash2(i, 5) - 0.5) * 0.12,
    flip: hash2(i, 9) > 0.5,
  });
}

// A rounded box, half sizes (bx, by, bz), its edges rounded by e.
export function rbox(x, y, z, bx, by, bz, e) {
  const qx = Math.abs(x) - bx + e, qy = Math.abs(y) - by + e, qz = Math.abs(z) - bz + e;
  return len3(Math.max(qx, 0), Math.max(qy, 0), Math.max(qz, 0)) + Math.min(Math.max(qx, qy, qz), 0) - e;
}

// The stone a point lies over, and the point in its frame: u out from the
// centre (0 at the ring's middle), v along the ring, w up.
function stoneFrame(x, y, z) {
  const ang = Math.atan2(z, x);
  const i = ((Math.round((ang - TAU / 16) / (TAU / 8)) % 8) + 8) % 8;
  const s = STONES[i];
  const c = Math.cos(s.a), sn = Math.sin(s.a);
  const rad = c * x + sn * z, tan = -sn * x + c * z;
  return { s, i, u: rad - (R0 + R1) / 2, v: tan, w: y };
}

// The distance to a polyline in a stone's top (u, v), for glyphs.
export function strokes(pts, u, v) {
  let best = 1;
  for (let k = 0; k < pts.length - 1; k++) {
    const [ax, ay] = pts[k], [bx, by] = pts[k + 1];
    const px = u - ax, py = v - ay, dx = bx - ax, dy = by - ay;
    const h = clamp((px * dx + py * dy) / (dx * dx + dy * dy), 0, 1);
    best = Math.min(best, len2(px - dx * h, py - dy * h));
  }
  return best;
}

// The ring at (x, y, z), metres, into the accumulator's U: `m` names the
// stone, well and glyph materials, `glyph(u, v)` the glyph's distance in a
// stone's top, `det` the module's detail.
export function ring(U, x, y, z, det, m, glyph) {
  const r = len2(x, z);
  if (r > R1 + 0.03 || y > TOP + 0.03) return;
  const f = stoneFrame(x, y, z);
  const s = f.s;
  // The stone's half width along the ring, less a joint between stones.
  const half = (R0 + R1) / 2 * Math.tan(TAU / 16) - 0.011;
  // Tilted a little along the ring, as set stones settle.
  const w = f.w - f.v * s.tilt;
  // Wider at its outer end: the sides follow the ring's spokes.
  const flare = 1 + f.u * 2.2;
  // Domed a little, higher in the middle, so the top catches the light and
  // its rounded edges fall into shade.
  const dome = 0.012 * (1 - (f.u * f.u) / 0.006 - (f.v * f.v) / 0.012);
  let d = rbox(f.u, w - dome - (s.h - 0.05) / 2, f.v / flare, (R1 - R0) / 2, (s.h + 0.05) / 2, half, 0.024);
  if (det > 0) d += noise3(x * 30, y * 30, z * 30) * 0.003;
  // The glyph, carved into the top and glowing.
  if (det > 0 && w > s.h - 0.012 && d < 0.008) {
    const g = glyph(f.u, s.flip ? -f.v : f.v);
    if (g < 0.011) {
      U(d + 0.003 * smoothstep(0.006, 0.011, g), m.rune);
      return;
    }
  }
  U(d, m.stone);
  // The well: a dark floor inside the ring, a little sunk, its rim glowing.
  if (r < R0 + 0.01) {
    U(y - 0.022, m.well);
    if (det > 0 && r > R0 - 0.018 && y < 0.03) U(y - 0.0225, m.rune);
  }
}

export const STONE_PAL = [hex('#E8DECF'), hex('#B6A994'), hex('#5E5068')];
export const WELL_PAL = [hex('#4E4260'), hex('#30283C'), hex('#18121F')];

// The stones' paint: each its own tone, tops lighter and worn, chips dark,
// moss in the joints, the sides a little darker than the tops (the stone's
// own weathering, which the sun's shade side then deepens). Model units in,
// PS the module's scale.
export function stonePaint(PS, x, y, z, nx, ny, nz, pal) {
  const kx = x / PS, ky = y / PS, kz = z / PS;
  const f = stoneFrame(kx, ky, kz);
  const id = hash2(f.i, 3);
  let c = lerp3(pal[1], id > 0.5 ? pal[0] : lerp3(pal[1], pal[2], 0.3), Math.abs(id - 0.5) * 0.8);
  if (ny > 0.6) c = lerp3(c, pal[0], 0.35 + 0.2 * fbm3(kx * 12, 0, kz * 12, 3));
  const chip = smoothstep(0.62, 0.8, fbm3(kx * 26, ky * 26, kz * 26, 3) * 0.5 + 0.5);
  c = lerp3(c, mul3(pal[2], 0.9), chip * 0.45);
  const moss = smoothstep(0.5, 0.8, fbm3(kx * 16, ky * 12, kz * 16, 3) * 0.5 + 0.5) * (1 - smoothstep(0.02, 0.05, ky));
  c = lerp3(c, hex('#6E9A4A'), moss * 0.55);
  return mul3(c, 0.8 + 0.2 * clamp(ny, 0, 1));
}

// The well's floor: darker in rays from the middle (scorch, or soot).
export function wellPaint(PS, x, y, z, nx, ny, nz, pal) {
  const kx = x / PS, kz = z / PS;
  const a = Math.atan2(kz, kx), r = len2(kx, kz);
  const ray = smoothstep(0.55, 0.95, noise3(a * 5, r * 4, 2.3) * 0.5 + 0.5);
  return lerp3(pal[1], pal[2], 0.3 + ray * 0.5);
}
