// The realm's ground, painted (§21.3: "hand-painted gradient textures only"):
// the vertex colour carries the paint KitGround laid (the island meadow's own
// colour beside the grid, worn earth, trails, banks, moss), and this lays the
// meadow's shared brush over it (look_brush.gdshaderinc), exactly as the
// island's meadow wears it next to the grid, so the two are one ground; then
// the cobbles of a gravel path, the
// strata of a cliff, and seams at the tiles' edges faint enough to read the
// grid as texture, not a chequer.
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

#include "res://world/toon_light.gdshaderinc"
#include "res://world/look_brush.gdshaderinc"

// Where tile edges fall: 0 for an even grid, 0.5 for an odd one.
uniform vec2 grid_offset = vec2(0.0);
uniform float seam = 0.035;
// The builder's grid (RealmKit.show_grid): 0 none, 1 every tile drawn as a
// pale rounded square on flat ground, so a tile can be picked at a glance.
uniform float grid_show = 0.0;
// Half the grid's size in tiles: no tile is drawn past it.
uniform vec2 grid_half = vec2(7.0);
uniform vec4 cobble : source_color = vec4(0.91, 0.84, 0.74, 1.0);
uniform vec4 mortar : source_color = vec4(0.62, 0.52, 0.45, 1.0);
// The worn trails between doors, world xz of each end (RealmKit's), drawn
// crisp: trodden earth with a ragged edge and a darker rim of worn grass.
uniform vec4 lanes[48];
uniform int lane_count = 0;
uniform vec4 lane_earth : source_color = vec4(0.72, 0.6, 0.45, 1.0);
uniform vec4 strata : source_color = vec4(0.42, 0.33, 0.30, 1.0);
// The realm's own marks, the very texture the island's meadow wears (T2's
// LookPaint.deco, `deco_scale` metres a tile in world space): the Heart's
// petals, Tidehold's shells, …; `deco_glow` makes them light. Faded in from
// the grid's edge, where the meadow's own fade out.
uniform sampler2D deco : source_color, filter_linear_mipmap, repeat_enable;
uniform float deco_scale = 0.0;
uniform float deco_glow = 0.0;
// Pebbles strewn over the grass, as the design's meadow has them.
uniform vec4 pebble : source_color = vec4(0.62, 0.58, 0.6, 1.0);
// The painted meadow (D39): the grid's grass and its trodden earth, as the
// vertex colour carries them (no colour conversion), to tell grass from worn
// ground; and the flowers its clumps hold.
uniform vec3 grass_ref = vec3(0.5, 0.64, 0.38);
uniform vec3 earth_ref = vec3(0.55, 0.43, 0.33);
uniform vec4 flower_a : source_color = vec4(1.0, 0.97, 0.88, 1.0);
uniform vec4 flower_b : source_color = vec4(1.0, 0.82, 0.3, 1.0);
uniform vec4 flower_c : source_color = vec4(0.88, 0.36, 0.7, 1.0);
// 0 lays the plain brush only (the meadow as it was), 1 the painted meadow.
uniform float meadow_paint = 1.0;
// The Heart's clock-dial plaza round the Spire, as the design's heist draws
// it (02-heist): centre xz, radius in metres, and 1 to draw it (0 none).
uniform vec4 dial = vec4(0.0);
uniform vec4 dial_face : source_color = vec4(1.0, 0.88, 0.96, 1.0);
uniform vec4 dial_ink : source_color = vec4(0.48, 0.35, 0.6, 1.0);
uniform vec4 dial_line : source_color = vec4(0.6, 0.48, 0.72, 1.0);
// Each hour's numeral as its letters, base 4, last letter lowest: 1 I, 2 V,
// 3 X; XII first, then clockwise.
const int NUMERALS[12] = int[12](3 * 16 + 1 * 4 + 1, 1, 5, 21, 1 * 4 + 2, 2, 2 * 4 + 1, 2 * 16 + 1 * 4 + 1,
	2 * 64 + 21, 1 * 4 + 3, 3, 3 * 4 + 1);
varying vec3 wpos;
varying float up;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = NORMAL.y;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float segment(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0));
}

// How far `p` (in a numeral's own frame, letters `h` tall, centred) is from
// the strokes of hour `k`'s Roman numeral.
float numeral(vec2 p, int k, float h) {
	int code = NUMERALS[k];
	int letters[4] = int[4](0, 0, 0, 0);
	int n = 0;
	float width = 0.0;
	for (int i = 0; i < 4; i++) {
		if (code == 0) {
			break;
		}
		letters[i] = code - (code / 4) * 4;
		code /= 4;
		width += (letters[i] == 1 ? 0.0 : 0.6) * h + (n > 0 ? 0.3 * h : 0.0);
		n++;
	}
	// The letters were read last first: lay them from the right.
	float x = width * 0.5;
	float best = 9.0;
	for (int i = 0; i < 4; i++) {
		if (i >= n) {
			break;
		}
		int l = letters[i];
		float w = l == 1 ? 0.0 : 0.6 * h;
		float cx = x - w * 0.5;
		vec2 q = p - vec2(cx, 0.0);
		float hh = h * 0.5;
		if (l == 1) {
			best = min(best, segment(q, vec2(0.0, -hh), vec2(0.0, hh)));
		} else if (l == 2) {
			best = min(best, segment(q, vec2(-w * 0.5, hh), vec2(0.0, -hh)));
			best = min(best, segment(q, vec2(w * 0.5, hh), vec2(0.0, -hh)));
		} else {
			best = min(best, segment(q, vec2(-w * 0.5, hh), vec2(w * 0.5, -hh)));
			best = min(best, segment(q, vec2(-w * 0.5, -hh), vec2(w * 0.5, hh)));
		}
		x -= w + 0.3 * h;
	}
	// A serif bar over and under the whole numeral, as the dial's lettering.
	best = min(best, segment(p, vec2(-width * 0.5 - 0.1 * h, h * 0.5), vec2(width * 0.5 + 0.1 * h, h * 0.5)));
	best = min(best, segment(p, vec2(-width * 0.5 - 0.1 * h, -h * 0.5), vec2(width * 0.5 + 0.1 * h, -h * 0.5)));
	return best;
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x),
		f.y);
}

// Distance to the nearest cell centre and to the next: cobbles.
vec3 cells(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(hash(i + g), hash(i + g + 7.31)) * 0.8 + 0.1;
			float d = length(g + o - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				id = hash(i + g + 3.7);
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec3(d1, d2, id);
}

// A field of grass tufts (D39), `q` in tuft cells: about two in three cells
// hold a tuft of three to five blades fanned up the screen (−z) from a root,
// each blade tapered to its tip. Returns how much of a blade covers `q`, how
// far up that blade (0 root, 1 tip), and how deep in a tuft's shadow it lies.
vec3 tufts(vec2 q, float aa) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	float cov = 0.0;
	float tip = 0.0;
	float shadow = 0.0;
	for (int y = 0; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 cell = i + g;
			float h1 = hash(cell + 0.37);
			if (h1 < 0.34) {
				continue;
			}
			float h2 = hash(cell + 5.17);
			float h3 = hash(cell + 9.31);
			vec2 root = g + vec2(0.2 + 0.6 * h2, 0.3 + 0.5 * h3);
			vec2 d0 = f - root;
			// The tuft's shadow: a soft oval under its root, a little down the screen.
			vec2 so = (d0 - vec2(0.0, 0.06)) / vec2(0.36, 0.16);
			shadow = max(shadow, 1.0 - smoothstep(0.4, 1.0, length(so)));
			int n = 3 + int(h1 * 2.99);
			float size = 0.75 + 0.45 * h3;
			for (int k = 0; k < 5; k++) {
				if (k >= n) {
					break;
				}
				float s = float(k) / float(n - 1) - 0.5;
				float hk = hash(cell + float(k) * 1.93);
				float ang = s * 1.25 + (hk - 0.5) * 0.35;
				vec2 dir = vec2(sin(ang), -cos(ang));
				float len = size * (0.62 + 0.38 * (1.0 - abs(s) * 1.4)) * (0.85 + 0.3 * hk);
				vec2 b0 = root + vec2(s * 0.1, 0.0);
				vec2 d = f - b0;
				float t = clamp(dot(d, dir) / len, 0.0, 1.0);
				float dist = length(d - dir * t * len);
				float w = 0.085 * (1.0 - 0.75 * t);
				float k_ = 1.0 - smoothstep(w - aa, w + aa, dist);
				if (k_ > cov * 0.9) {
					cov = max(cov, k_);
					tip = t;
				}
			}
		}
	}
	return vec3(cov, tip, shadow);
}

// Short strokes laid everywhere in the grass, finer than the tufts: a
// combed texture, light on one side of each stroke, dark on the other.
float strokes(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	float v = 0.0;
	for (int y = 0; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 cell = i + g;
			float h1 = hash(cell + 2.71);
			float h2 = hash(cell + 6.13);
			vec2 root = g + vec2(h1, h2);
			vec2 dir = normalize(vec2((h2 - 0.5) * 0.8, -1.0));
			vec2 d = f - root;
			float t = clamp(dot(d, dir) / 1.1, 0.0, 1.0);
			float dist = length(d - dir * t * 1.1);
			float k = 1.0 - smoothstep(0.06, 0.14, dist);
			float val = k * (h1 > 0.5 ? 1.0 : -0.8) * (0.4 + 0.6 * t);
			if (abs(val) > abs(v)) {
				v = val;
			}
		}
	}
	return v;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float path = UV.x;
	float lush = UV.y;
	float cliff = UV2.x;
	float stone = UV2.y;
	vec2 p = wpos.xz;
	float n1 = vnoise(p * 0.9) * 0.6 + vnoise(p * 2.3 + 5.0) * 0.4;
	float grassy = (1.0 - cliff) * (1.0 - smoothstep(0.4, 0.46, path)) * (1.0 - stone * 0.6);
	// The meadow's brush (look_brush.gdshaderinc), the very one the island's
	// meadow wears beside the grid, so the two meet as one painted ground.
	c = look_brush(c, p, grassy);
	vec3 glow = vec3(0.0);
	// The painted meadow (D39): never one flat sheet of colour.
	float flat_up = step(0.6, up) * (1.0 - cliff);
	vec3 ge = grass_ref - earth_ref;
	float greenness = clamp(dot(COLOR.rgb - earth_ref, ge) / max(dot(ge, ge), 0.0001), 0.0, 1.2);
	float meadowy = smoothstep(0.35, 0.75, greenness) * grassy * flat_up * meadow_paint;
	float worn = (1.0 - smoothstep(0.25, 0.7, greenness)) * flat_up * (1.0 - smoothstep(0.3, 0.45, path))
		* meadow_paint;
	// How many pixels a metre spans here: the strokes thin out where they
	// would be smaller than a pixel.
	float mpp = max(fwidth(p.x), fwidth(p.y));
	float fine = 1.0 - smoothstep(0.025, 0.06, mpp);
	// Tufts at play size, on the lawn and in patches on worn earth.
	vec3 tf = vec3(0.0);
	if (meadowy + worn > 0.0) {
		tf = tufts(p * 1.7, mpp * 1.7 * 0.9);
	}
	if (meadowy > 0.0) {
		// Broad zones in value steps (cool deep grass, mid, warm and sunlit),
		// laid like a painter's flats with soft edges, several tiles across.
		float zn = vnoise(p * 0.3 + 3.1) * 0.55 + vnoise(p * 0.74 - 8.3) * 0.3 + vnoise(p * 1.9 + 1.7) * 0.15;
		float bandf = clamp((zn - 0.22) * 1.8, 0.0, 0.999) * 4.0;
		float lvl = (floor(bandf) + smoothstep(0.35, 0.65, fract(bandf))) / 4.0;
		float value = mix(0.88, 1.2, lvl);
		float temp = smoothstep(0.3, 0.7, vnoise(p * 0.45 + 20.0));
		vec3 tint = mix(vec3(0.9, 0.98, 1.06), vec3(1.08, 1.03, 0.82), temp);
		c = mix(c, c * value * tint, meadowy);
		float luma = dot(c, vec3(0.299, 0.587, 0.114));
		c = mix(c, mix(vec3(luma), c, 1.12), meadowy);
		// Combed strokes over the whole lawn.
		float st = strokes(p * vec2(9.0, 7.0));
		c = mix(c, c * (1.0 + 0.16 * st), meadowy * fine);
		// Tufts at play size: a dark root in its own shadow, lit tips.
		float tuft_on = meadowy * (0.55 + 0.45 * fine);
		c = mix(c, c * 0.84, tf.z * 0.5 * tuft_on);
		vec3 blade = mix(c * vec3(0.62, 0.7, 0.66), c * vec3(1.28, 1.26, 1.05) + vec3(0.03, 0.03, 0.0),
			smoothstep(0.1, 0.95, tf.y));
		c = mix(c, blade, tf.x * tuft_on);
		// Flowers in clumps: little five-petalled heads, each clump one colour.
		float clump = smoothstep(0.6, 0.72, vnoise(p * 0.55 + 40.0));
		vec3 fl = cells(p * 4.0 + 17.0);
		float show = step(mix(0.985, 0.5, clump), fl.z) * meadowy * (1.0 - tf.x);
		if (show > 0.0) {
			float pick = hash(floor(p * 0.55 + 40.0) + 0.5);
			vec3 col = pick < 0.4 ? flower_a.rgb : (pick < 0.7 ? flower_b.rgb : flower_c.rgb);
			float r = fl.x / 4.0;
			float petals = 0.05 + 0.015 * fl.z;
			float head = 1.0 - smoothstep(petals - mpp, petals + mpp, r);
			float eye = 1.0 - smoothstep(0.012, 0.012 + mpp, r);
			c = mix(c, c * 0.72, (1.0 - smoothstep(petals, petals + 0.03, r)) * 0.5 * show);
			c = mix(c, col * (0.92 + 0.12 * fl.z), head * show);
			c = mix(c, vec3(0.98, 0.72, 0.22), eye * show * 0.9);
		}
	}
	if (worn > 0.0) {
		// Trodden earth: blotches, scuffs and grit, never a flat patch.
		float bl = vnoise(p * 3.1 + 7.0) * 0.6 + vnoise(p * 8.3) * 0.4;
		c *= mix(1.0, 0.86 + 0.24 * bl, worn);
		vec3 ck = cells(p * 4.2 + 3.0);
		float crack = 1.0 - smoothstep(0.02, 0.05, ck.y - ck.x);
		c = mix(c, c * 0.8, crack * 0.35 * worn * fine);
		vec3 gr = cells(p * 11.0 + 5.0);
		float grit = (1.0 - smoothstep(0.1, 0.18, gr.x)) * step(0.6, gr.z);
		c = mix(c, c * (gr.z > 0.8 ? 1.25 : 0.75), grit * worn * fine * 0.8);
		// Grass creeping back in patches: tufts in the realm's green.
		float creep = smoothstep(0.5, 0.66, vnoise(p * 0.8 + 31.0)) * worn;
		vec3 g = grass_ref;
		c = mix(c, c * 0.82, tf.z * 0.45 * creep);
		vec3 wblade = mix(g * 0.7, g * 1.15 + vec3(0.03, 0.03, 0.0), smoothstep(0.1, 0.95, tf.y));
		c = mix(c, wblade, tf.x * creep);
	}
	// Moss: soft cushions, each a little dome of light over a darker hollow.
	if (lush > 0.05) {
		vec3 mc = cells(p * 6.0);
		float cushion = 1.0 - smoothstep(0.0, 0.42, mc.x);
		float m = smoothstep(0.3, 0.8, lush) * (1.0 - cliff);
		c *= mix(1.0, mix(0.8, 1.12, cushion) * (0.94 + 0.12 * mc.z), m);
	}
	// A worn trail as the design's lanes: rounded flat stones three abreast,
	// each with a lit top and a shaded foot, on a strip of trodden earth with
	// a rim of worn grass.
	if (lane_count > 0 && up > 0.6) {
		float best = 9.0;
		float along = 0.0;
		float side = 0.0;
		float which = 0.0;
		for (int i = 0; i < 48; i++) {
			if (i >= lane_count) {
				break;
			}
			vec2 a = lanes[i].xy;
			vec2 b = lanes[i].zw;
			vec2 ab = b - a;
			float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
			float dl = length(p - (a + ab * t));
			if (dl < best) {
				best = dl;
				along = t * length(ab);
				vec2 nrm = normalize(vec2(-ab.y, ab.x) + vec2(0.0001));
				side = dot(p - a, nrm);
				which = float(i);
			}
		}
		float wob = (vnoise(p * 5.0) - 0.5) * 0.05;
		float d = best + wob;
		float off_path = 1.0 - smoothstep(0.4, 0.46, path);
		float rim = 1.0 - smoothstep(0.38, 0.48, d);
		float earth = 1.0 - smoothstep(0.33, 0.36, d);
		c = mix(c, c * 0.84, rim * (1.0 - earth) * grassy);
		vec3 dirt = lane_earth.rgb * (0.86 + 0.14 * vnoise(p * 6.0));
		c = mix(c, dirt, earth * off_path * (1.0 - cliff));
		// The stones, as the design's pebble lanes (02-heist): a broad ribbon
		// three stones abreast, the rows staggered, one every 0.3 m in each
		// row, each nudged aside a little.
		float step_len = 0.3;
		float row = clamp(floor((side + 0.3) / 0.2), 0.0, 2.0);
		float shift = along / step_len + row * 0.5;
		float k = floor(shift);
		float h1 = hash(vec2(k + row * 31.0, which));
		vec2 q = vec2(fract(shift) - 0.5 + (h1 - 0.5) * 0.12, 0.0) * step_len;
		q.y = side - (row - 1.0) * 0.2 - (hash(vec2(which, k + 3.1 + row * 7.0)) - 0.5) * 0.04;
		vec2 e = q / vec2(0.135, 0.095 + 0.02 * h1);
		float r = length(e);
		float stone_in = (1.0 - smoothstep(0.86, 1.0, r)) * (1.0 - smoothstep(0.32, 0.35, abs(side)));
		float lit = clamp(0.5 - e.y * 0.35 + 0.35 * (1.0 - r), 0.0, 1.0);
		vec3 slab = mix(cobble.rgb, lane_earth.rgb, 0.3) * (0.92 + 0.12 * h1) * mix(0.84, 1.12, lit);
		float shade = (1.0 - smoothstep(0.95, 1.18, r)) * (1.0 - stone_in);
		float on_lane = off_path * (1.0 - cliff) * step(best, 0.42);
		c = mix(c, c * 0.72, shade * on_lane * 0.6);
		c = mix(c, slab, stone_in * on_lane);
		grassy *= 1.0 - max(earth, stone_in * on_lane);
	}
	// A path: a ribbon of cobbles laid in worn earth (UV.x is how near the
	// path's middle line this is), a darker kerb at its edge.
	if (path > 0.3) {
		vec3 cb = cells(p * 3.4);
		float edge = smoothstep(0.03, 0.1, cb.y - cb.x);
		// Each stone lit on its upper side, so the ribbon reads as rounded
		// stones, not a mosaic.
		float dome = 1.0 - smoothstep(0.0, 0.55, cb.x);
		vec3 stoneC = cobble.rgb * (0.86 + 0.12 * cb.z + 0.1 * dome) * (0.97 + 0.04 * n1);
		vec3 pathC = mix(mortar.rgb, stoneC, edge);
		float wob = (vnoise(p * 9.0) - 0.5) * 0.06;
		float inside_ = smoothstep(0.43, 0.47, path + wob);
		float kerb = smoothstep(0.43, 0.47, path + wob) * (1.0 - smoothstep(0.47, 0.53, path + wob));
		c = mix(c, pathC, inside_);
		c = mix(c, mortar.rgb * 0.8, kerb * 0.7);
	}
	// The Heart's clock dial round the Spire (02-heist): a pale face, a
	// double rim, sixty ticks, the twelve Roman hours, and an inner ring of
	// twelve pink and cyan wedges round the Spire's terrace.
	if (dial.w > 0.0 && up > 0.6) {
		vec2 dv = p - dial.xy;
		float rr = length(dv) / dial.z;
		float px = (fwidth(p.x) + fwidth(p.y)) / dial.z;
		float face = 1.0 - smoothstep(1.0 - px, 1.0 + px, rr);
		if (face > 0.0) {
			// Clockwise from north (−z), as the dial is read from the south.
			float ang = atan(dv.x, -dv.y);
			float turn = fract(ang / 6.2831853 + 1.0);
			vec3 fc = dial_face.rgb * (0.97 + 0.04 * n1);
			if (rr < 0.5) {
				float wedge = mod(floor(turn * 12.0), 2.0);
				fc = mix(fc, wedge > 0.5 ? vec3(0.61, 0.92, 0.95) : vec3(0.97, 0.65, 0.85), wedge > 0.5 ? 0.35 : 0.3);
			}
			float ink = 0.0;
			ink = max(ink, 1.0 - smoothstep(0.014, 0.014 + px, abs(rr - 0.976)));
			ink = max(ink, 1.0 - smoothstep(0.005, 0.005 + px, abs(rr - 0.84)));
			ink = max(ink, 1.0 - smoothstep(0.005, 0.005 + px, abs(rr - 0.5)));
			// Ticks: every minute short, every fifth long and bold.
			float tick = turn * 60.0;
			float ti = floor(tick + 0.5);
			bool major = mod(ti, 5.0) < 0.5;
			float across = abs(tick - ti) * 6.2831853 / 60.0 * rr;
			float tlen = major ? 0.08 : 0.036;
			float tw = major ? 0.009 : 0.004;
			float in_tick = (1.0 - smoothstep(tw, tw + px, across)) * step(0.84 - tlen, rr) * step(rr, 0.84);
			ink = max(ink, in_tick);
			vec3 line_c = dial_line.rgb;
			// The hour's numeral, upright to the south camera.
			float hour = floor(turn * 12.0 + 0.5);
			float ha = hour / 12.0 * 6.2831853;
			vec2 at_ = vec2(sin(ha), -cos(ha)) * 0.68 * dial.z;
			vec2 lp = vec2(dv.x - at_.x, -(dv.y - at_.y));
			float nh = 0.105 * dial.z;
			float dn = numeral(lp, int(mod(hour, 12.0)), nh);
			float numer = (1.0 - smoothstep(0.045 * nh, 0.045 * nh + px * dial.z, dn)) * 0.85;
			fc = mix(fc, line_c, ink);
			fc = mix(fc, dial_ink.rgb, numer);
			c = mix(c, fc, face);
			grassy *= 1.0 - face;
			path *= 1.0 - face;
		}
	}
	// Pebbles in the grass: a few small stones, lit above, shaded below.
	// They lie in clumps (D39), thicker on worn earth, each with a lit top
	// and a dark shadow under it.
	float pclump = max(smoothstep(0.6, 0.74, vnoise(p * 0.6 - 13.0)), worn * 0.45) * meadow_paint;
	vec3 pb = cells(p * 2.5 + 11.0);
	vec2 pcell = floor(p * 2.5 + 11.0);
	float pr = 0.12 + 0.08 * hash(pcell + 1.3);
	float on_pb = step(mix(0.985, 0.55, pclump), pb.z) * max(grassy, worn) * step(0.6, up) * step(path, 0.4);
	float stone_dot = (1.0 - smoothstep(pr - 0.03, pr, pb.x)) * on_pb;
	float pshadow = (1.0 - smoothstep(pr, pr + 0.12, pb.x)) * on_pb * (1.0 - stone_dot);
	c = mix(c, c * 0.66, pshadow * 0.7);
	float plit = 1.0 - smoothstep(0.0, pr, pb.x) * 0.6;
	c = mix(c, pebble.rgb * (0.78 + 0.22 * pb.z) * mix(0.85, 1.18, plit), stone_dot);
	// The realm's marks over the grass.
	if (deco_scale > 0.0 && up > 0.6) {
		vec4 dm = texture(deco, p / deco_scale);
		vec2 inside_grid = grid_half - abs(p);
		dm.a *= 0.8 * grassy * smoothstep(0.2, 1.6, min(inside_grid.x, inside_grid.y));
		c = mix(c, dm.rgb, dm.a * (1.0 - deco_glow));
		glow += dm.rgb * dm.a * deco_glow;
	}
	// Scree and bare rock: grit.
	c *= 1.0 - stone * (hash(floor(p * 30.0)) - 0.5) * 0.25;
	// A cliff: strata bands, uneven, and darker toward the foot.
	if (cliff > 0.01) {
		float band = sin(wpos.y * 26.0 + vnoise(p * 3.0) * 4.0);
		c = mix(c, c * mix(vec3(1.0), strata.rgb * 1.6, 0.35), cliff * smoothstep(0.55, 0.95, band));
		c *= 1.0 - cliff * (vnoise(vec2(p.x + p.y, wpos.y) * 9.0) - 0.5) * 0.18;
	}
	// The grid: a faint seam where tiles meet, on flat ground only.
	vec2 g = abs(fract(p + grid_offset) - 0.5);
	float to_edge = 0.5 - max(g.x, g.y);
	float line = 1.0 - smoothstep(0.0, 0.03, to_edge);
	c *= 1.0 - seam * line * smoothstep(0.85, 0.98, up) * (1.0 - cliff);
	if (grid_show > 0.0) {
		// Each tile a soft rounded square inset from its neighbours, as the
		// design's terrain editor draws it (21-terrain-editor): a pale rim, a
		// lighter face, and a darker gutter between tiles.
		float px = fwidth(p.x) + fwidth(p.y);
		vec2 q = fract(p + grid_offset) - 0.5;
		vec2 k = abs(q) - vec2(0.5 - 0.07 - 0.13);
		float box = length(max(k, 0.0)) + min(max(k.x, k.y), 0.0) - 0.13;
		float rim = 1.0 - smoothstep(0.018, 0.018 + px * 1.2, abs(box));
		float face = 1.0 - smoothstep(-px, px, box);
		vec2 past = abs(p) - grid_half;
		float flat_ = smoothstep(0.6, 0.9, up) * step(max(past.x, past.y), 0.0);
		float s_ = grid_show * flat_;
		c = mix(c, c * 0.78, (1.0 - face) * (1.0 - rim) * 0.8 * s_);
		c = mix(c, c * 1.1 + 0.03, face * (1.0 - rim) * s_);
		c = mix(c, vec3(1.0, 0.97, 0.9), rim * 0.6 * s_);
	}
	ALBEDO = saturated(c);
	EMISSION = glow;
}
