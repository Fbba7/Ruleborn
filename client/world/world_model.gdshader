// A sculpted world model's body (3D quality plan, task H): the building's
// own paint, baked by tools/art/world/export_world.mjs with its form light,
// its occlusion, its sky light and its warm ground light, lit by the sun in
// one soft look (D16): a smooth, wrapped light with violet shade, no steps
// and no outline.
//
// One bake serves every realm. The mask holds how much of each texel is
// wall (R), roof (G) and trim (B), and what glows (A). Each channel turns
// the paint from the colour it was painted in (`*_ref`, the heart realm's)
// to the realm's, texel by texel, so the brushwork's light and dark stay.
// Glows under one half are the realm's accent (the gems); fires above it
// keep their own colour.
shader_type spatial;
render_mode specular_disabled;
// Marks the stencil where the body is drawn: the markers' show-through
// pass (WorldModel.show_through) draws only there, so a ring shows through
// a building, never through a figure (WorldModel.STENCIL_REF).
stencil_mode write, compare_always, 1;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
uniform vec4 wall : source_color = vec4(0.988, 0.878, 0.847, 1.0);
uniform vec4 roof : source_color = vec4(0.612, 0.2, 0.502, 1.0);
uniform vec4 trim : source_color = vec4(0.914, 0.714, 0.361, 1.0);
uniform vec4 glow_colour : source_color = vec4(0.878, 0.361, 0.706, 1.0);
uniform vec4 wall_ref : source_color = vec4(0.988, 0.878, 0.847, 1.0);
uniform vec4 roof_ref : source_color = vec4(0.612, 0.2, 0.502, 1.0);
uniform vec4 trim_ref : source_color = vec4(0.914, 0.714, 0.361, 1.0);
uniform vec4 glow_ref : source_color = vec4(0.878, 0.361, 0.706, 1.0);
// 0 by day, 1 at night (WorldModel.by_hour): what glows shines brighter.
uniform float night = 0.0;
uniform float glow = 1.0;
uniform vec4 shadow_tint : source_color = vec4(0.66, 0.6, 0.9, 1.0);
uniform vec4 lit_tint : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform vec4 rim_colour : source_color = vec4(1.0, 0.86, 0.96, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;
// How much of the sky's fill a side turned from the sun gives back (task 5,
// the route's first condition). The fill lights every side alike and
// outweighs the sun, so without this a wall in the sun's shade read barely
// darker than its lit neighbour (about 18 gray levels on the hearth). As the
// toon light does for the kit, part of the fill is taken back there, toward
// violet, so a main form's shade side reads clearly darker.
uniform float form_shade : hint_range(0.0, 1.0) = 0.95;
// The sky's fill on an upward face, linear and times its energy (WorldLook
// hands it out with the realm and the hour).
global uniform vec3 look_fill;

// A piece's moving part (task 5: a pylon's crest, a ward's coil ball or
// lantern): the vertices with red 1 in COLOR move by the kit's idle motion
// about `motion`'s pivot (xyz, in the model's units), of `motion`'s kind (w,
// Geo.Anim's; 0 keeps the model still, as every building is).
#include "res://world/kit_anim.gdshaderinc"
uniform vec4 motion = vec4(0.0);

// The gold trim's glint (task 5, the vault's sheet line 4: gold that reads
// as metal). The trim channel of the mask carries it from the fragment to
// the light, so only the gold shines; walls, roofs and gems stay matte.
uniform float metal_glint : hint_range(0.0, 2.0) = 1.3;
uniform float metal_tightness = 12.0;
varying float trim_amount;
varying vec3 trim_albedo;

void vertex() {
	if (motion.w > 0.5 && COLOR.r > 0.5) {
		// Each piece keeps its own phase, from where it stands.
		float t = TIME + dot(NODE_POSITION_WORLD.xz, vec2(1.31, 0.77));
		kit_move(VERTEX, NORMAL, motion, t);
	}
}

vec3 retint(vec3 c, vec3 to, vec3 from, float w) {
	return c * mix(vec3(1.0), to / max(from, vec3(0.02)), w);
}

void fragment() {
	vec3 c = texture(paint, UV).rgb;
	vec4 m = texture(mask, UV);
	c = retint(c, wall.rgb, wall_ref.rgb, m.r);
	// Where roof and trim share a texel (a rib's edge, blended by the filter),
	// the trim holds the roof's tint back, so the gold keeps its colour.
	c = retint(c, roof.rgb, roof_ref.rgb, m.g * (1.0 - m.b));
	c = retint(c, trim.rgb, trim_ref.rgb, m.b);
	float gem = smoothstep(0.05, 0.1, m.a) * (1.0 - smoothstep(0.45, 0.55, m.a)) * (1.0 - m.b);
	c = clamp(retint(c, glow_colour.rgb, glow_ref.rgb, gem), 0.0, 1.0);
	ALBEDO = c;
	trim_amount = m.b;
	trim_albedo = c;
	EMISSION = c * m.a * glow * (1.0 + 1.6 * night);
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float shade = smoothstep(0.2, 0.8, ATTENUATION);
	// A wrapped, smooth light: the paint already carries the form's shading,
	// so the sun lifts the lit side warm and leaves the shade a clear violet
	// step lower, colour kept. The floor is low (0.16) so even a pale form,
	// the star well's stone ring, keeps 40 gray levels or more between its
	// lit and shade sides (the route's first condition); the fill below
	// still lifts the shade side's colour.
	float w = smoothstep(-0.25, 0.8, ndl);
	float lit = mix(0.16, 1.12, w * mix(0.6, 1.0, shade));
	vec3 tint = mix(shadow_tint.rgb, lit_tint.rgb, clamp(lit, 0.0, 1.0));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * tint;
	if (LIGHT_IS_DIRECTIONAL) {
		// Turned from the sun: the fill is partly taken back, its blue kept
		// most, so the shade side cools toward violet rather than going gray.
		float away = 1.0 - smoothstep(-0.1, 0.5, ndl);
		// A dim moon on a dim fill: half as much, so night's shade side stays
		// violet, not black.
		float strength = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
		float dim = 1.0 - smoothstep(0.17, 0.23, strength);
		DIFFUSE_LIGHT -= look_fill * form_shade * away * mix(1.0, 0.5, dim) * (vec3(1.0) - shadow_tint.rgb * 0.45);
	}
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength;
	// Metal: a tight highlight tinted by the gold itself, where the sun falls.
	vec3 h = normalize(LIGHT + VIEW);
	float glint = pow(max(dot(NORMAL, h), 0.0), metal_tightness) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * mix(trim_albedo, vec3(1.0), 0.35) * glint * metal_glint * trim_amount;
}
