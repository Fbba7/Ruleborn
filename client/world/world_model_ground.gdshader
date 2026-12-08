// A sculpted model's ground piece (3D quality plan, task H; D4: no shadow
// map): one quad under the building, multiplied onto the ground, carrying
// a soft dark contact patch where the building stands, a worn patch around
// it, and the building's thrown shadow, soft-edged, falling away from the
// sun (WorldModel.by_hour sets `sun`, the direction toward it).
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform vec3 sun = vec3(0.4, 0.8, 0.45);
// The building's height and footprint radius (metres).
uniform float height = 1.6;
uniform float radius = 0.92;
uniform vec4 contact_colour : source_color = vec4(0.45, 0.38, 0.6, 1.0);
uniform vec4 worn_colour : source_color = vec4(1.0, 0.9, 0.78, 1.0);
uniform vec4 shadow_colour : source_color = vec4(0.52, 0.47, 0.74, 1.0);
uniform float contact_strength = 0.7;
uniform float worn_strength = 0.55;
uniform float shadow_strength = 0.8;

varying vec2 p;

void vertex() {
	// In the world's turning, its scale divided out: the piece turns with its
	// building, but `sun` is the world's, so a turned building's shadow must
	// still fall away from it.
	p = (mat3(MODEL_MATRIX) * VERTEX).xz / max(length(MODEL_MATRIX[0].xyz), 1e-4);
}

float capsule(vec2 q, vec2 a, vec2 b, float r) {
	vec2 pa = q - a, ba = b - a;
	float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
	return length(pa - ba * h) - r;
}

void fragment() {
	float d = length(p);
	// Where the building meets the ground: dark, tight, soft.
	float contact = 1.0 - smoothstep(radius * 0.85, radius * 1.18, d);
	// The ground worn by feet around it: a wide, ragged ring.
	float rag = 0.06 * sin(atan(p.y, p.x) * 7.0) + 0.04 * sin(atan(p.y, p.x) * 13.0 + 1.7);
	float worn = (1.0 - smoothstep(radius * 1.15, radius * (1.75 + rag), d)) * (1.0 - contact);
	// The thrown shadow: as long as the sun is low, falling away from it.
	vec2 away = -normalize(sun.xz + vec2(1e-4, 0.0));
	float len = clamp(height * length(sun.xz) / max(sun.y, 0.15), 0.7, 1.45);
	float s = capsule(p, vec2(0.0), away * len, radius * 0.72);
	float thrown = (1.0 - smoothstep(-0.25, 0.22, s)) * (1.0 - contact * 0.6);
	// Fade at the quad's edge, so it never shows.
	float edge = 1.0 - smoothstep(1.7, 2.15, max(abs(p.x), abs(p.y)));
	vec3 c = vec3(1.0);
	c = mix(c, c * worn_colour.rgb, worn * worn_strength * edge);
	c = mix(c, c * shadow_colour.rgb, thrown * shadow_strength * edge);
	c = mix(c, c * contact_colour.rgb, contact * contact_strength);
	ALBEDO = c;
}
