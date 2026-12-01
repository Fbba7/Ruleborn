// §21.3's one toon look: "the designs' diorama ramp of four steps, with its
// 10% extra saturation, coloured shadows tinted toward violet, a soft rim
// light". The ramp is the diorama's gradient map, [62, 140, 215, 255] of 255
// (Screens v3, realm_diorama.js:485), read as three.js's toon material reads
// it: by N·L remapped from [-1, 1] to [0, 1], so a face turned side-on to the
// sun still stands in the third step. The sun's shadow takes a lit face down
// to the second step, not to black. Shared by every world material.

uniform vec4 shadow_tint : source_color = vec4(0.55, 0.47, 0.82, 1.0);
uniform vec4 rim_colour : source_color = vec4(1.0, 0.86, 0.96, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.28;
// How deep a cast shadow reads (3D1-LL1-shadows). The sun is a small share
// of the light beside the sky's fill, so its shadow alone took a lit face
// down by barely a tenth and read as nothing at the play camera. A cast
// shadow also takes back part of the fill, toward violet, on faces turned
// to the sun: those are the ones a shadow falls across.
uniform float shadow_depth : hint_range(0.0, 3.0) = 1.4;

vec3 saturated(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	return clamp(mix(vec3(l), c, 1.1), 0.0, 1.0);
}

float toon_ramp(float ndl) {
	float x = ndl * 0.5 + 0.5;
	if (x < 0.25) return 62.0 / 255.0;
	if (x < 0.5) return 140.0 / 255.0;
	if (x < 0.75) return 215.0 / 255.0;
	return 1.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	// A soft-edged shadow: half a step of blur, so pieces sit on the ground.
	float shade = smoothstep(0.2, 0.8, ATTENUATION);
	float lit = toon_ramp(mix(min(ndl, -0.12), ndl, shade));
	// Shade falls toward violet, not toward black.
	vec3 tint = mix(shadow_tint.rgb, vec3(1.0), lit);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * tint;
	if (LIGHT_IS_DIRECTIONAL) {
		float cast = (1.0 - shade) * smoothstep(-0.05, 0.25, ndl);
		// A low sun's long shadows cover much of the frame: ease them to two
		// thirds as the sun nears the horizon, so dusk stays readable.
		float height = (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).y;
		cast *= mix(0.66, 1.0, smoothstep(0.15, 0.6, height));
		// A dim light (the moon) sits on a dim fill: taking back as much of it
		// crushes the shadow to black, so ease it a little there (a dusk sun
		// is dim too, and its long shadows must still show).
		float strength = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b));
		cast *= mix(0.75, 1.0, smoothstep(0.15, 0.6, strength));
		// Cool: the fill's blue is taken back least, so a shadow reads violet.
		DIFFUSE_LIGHT -= LIGHT_COLOR / PI * cast * shadow_depth * (vec3(1.0) - shadow_tint.rgb * 0.65);
	}
	// A soft rim on the lit side.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength;
}
