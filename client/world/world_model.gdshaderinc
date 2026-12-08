// What a sculpted world model's body shares with the batch of them
// (world_model.gdshader, world_model_batch.gdshader): the hour's light,
// the tint from the painted colours to the realm's, and the sun's light in
// one soft look (D16).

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
// The sky's rim on a side turned from the sun (the vault's sheet line 1:
// its outline weak against the grass, where its shade side met its own
// shadow). Only the grazing edge takes it, so the middle of the shade side
// stays as dark as form_shade makes it and the three tones hold.
uniform float sky_rim : hint_range(0.0, 2.0) = 1.6;
// The sky's fill on an upward face, linear and times its energy (WorldLook
// hands it out with the realm and the hour).
global uniform vec3 look_fill;

// The gold trim's glint (task 5, the vault's sheet line 4: gold that reads
// as metal). The trim channel of the mask carries it from the fragment to
// the light, so only the gold shines; walls, roofs and gems stay matte.
uniform float metal_glint : hint_range(0.0, 2.0) = 1.3;
uniform float metal_tightness = 12.0;
varying float trim_amount;
varying vec3 trim_albedo;

vec3 retint(vec3 c, vec3 to, vec3 from, float w) {
	return c * mix(vec3(1.0), to / max(from, vec3(0.02)), w);
}

// The paint `c` with mask `m`, tinted from the painted colours (`*_ref`)
// to the realm's.
vec3 painted(vec3 c, vec4 m, vec3 wall_to, vec3 wall_from, vec3 roof_to, vec3 roof_from, vec3 trim_to,
		vec3 trim_from, vec3 glow_to, vec3 glow_from) {
	c = retint(c, wall_to, wall_from, m.r);
	// Where roof and trim share a texel (a rib's edge, blended by the filter),
	// the trim holds the roof's tint back, so the gold keeps its colour.
	c = retint(c, roof_to, roof_from, m.g * (1.0 - m.b));
	c = retint(c, trim_to, trim_from, m.b);
	float gem = smoothstep(0.05, 0.1, m.a) * (1.0 - smoothstep(0.45, 0.55, m.a)) * (1.0 - m.b);
	return clamp(retint(c, glow_to, glow_from, gem), 0.0, 1.0);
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
		// The shade side's edge: a cool line of the sky's own light, which
		// parts the form from its shadow on the ground.
		float sky_edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * (1.0 - smoothstep(-0.2, 0.35, ndl));
		DIFFUSE_LIGHT += look_fill * sky_edge * sky_rim * mix(1.0, 0.5, dim);
	}
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength;
	// Metal: a tight highlight tinted by the gold itself, where the sun falls.
	vec3 h = normalize(LIGHT + VIEW);
	float glint = pow(max(dot(NORMAL, h), 0.0), metal_tightness) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * mix(trim_albedo, vec3(1.0), 0.35) * glint * metal_glint * trim_amount;
}
