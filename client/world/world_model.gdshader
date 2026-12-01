// A sculpted world model's one material (3D quality plan, task H): the
// building's own paint, baked by tools/art/world/export_world.mjs with its
// form light and occlusion, lit in one of D16's two looks.
//
// - Toon (`soft` 0): §21.3's four-step ramp with violet shade and a soft
//   rim, as toon_light.gdshaderinc lights the kit, and the ink outline as
//   the next pass.
// - Soft (`soft` 1): a smooth painted light, its shade toward violet, no
//   outline: the softly shaded, painted finish D16 puts beside it.
//
// The relief map holds the sculpt's full-detail normals in the model's own
// space (n * 0.5 + 0.5), so it needs no tangents. The mask holds the roof's
// tint (R), what glows (G) and the baked occlusion (B).
shader_type spatial;
render_mode specular_disabled;

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D relief : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
// The realm's roof colour, and the paint's own roof colour it replaces.
uniform vec4 roof : source_color = vec4(0.612, 0.2, 0.502, 1.0);
uniform vec4 roof_painted : source_color = vec4(0.612, 0.2, 0.502, 1.0);
uniform float relief_strength : hint_range(0.0, 1.0) = 1.0;
// 0 by day, 1 at night (WorldModel.by_hour): what glows shines brighter.
uniform float night = 0.0;
uniform float glow = 1.0;
uniform float soft = 0.0;
uniform vec4 shadow_tint : source_color = vec4(0.55, 0.47, 0.82, 1.0);
uniform vec4 rim_colour : source_color = vec4(1.0, 0.86, 0.96, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.28;

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

float toon_ramp(float ndl) {
	float x = ndl * 0.5 + 0.5;
	if (x < 0.25) return 62.0 / 255.0;
	if (x < 0.5) return 140.0 / 255.0;
	if (x < 0.75) return 215.0 / 255.0;
	return 1.0;
}

void fragment() {
	vec3 c = texture(paint, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	// The roof keeps its brushwork's light and dark; only its hue is the realm's.
	float l = dot(c, LUMA) / max(0.05, dot(roof_painted.rgb, LUMA));
	c = mix(c, clamp(roof.rgb * l, 0.0, 1.0), m.r * step(0.001, distance(roof.rgb, roof_painted.rgb)));
	vec3 n = texture(relief, UV).rgb * 2.0 - 1.0;
	vec3 nv = normalize((VIEW_MATRIX * (MODEL_MATRIX * vec4(n, 0.0))).xyz);
	NORMAL = normalize(mix(NORMAL, nv, relief_strength));
	// The toon look carries the kit's 10% extra saturation (toon_light's `saturated`).
	vec3 sat = clamp(mix(vec3(dot(c, LUMA)), c, 1.1), 0.0, 1.0);
	ALBEDO = mix(sat, c, soft);
	EMISSION = c * m.g * glow * (1.0 + 1.6 * night);
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float shade = smoothstep(0.2, 0.8, ATTENUATION);
	float lit;
	if (soft > 0.5) {
		// A wrapped, smooth light: the paint already carries the form's shading,
		// so the sun only lifts and lowers it, and its shadow is gentle.
		float w = smoothstep(-0.6, 1.0, ndl);
		lit = mix(0.42, 1.0, w * mix(0.55, 1.0, shade));
	} else {
		lit = toon_ramp(mix(min(ndl, -0.12), ndl, shade));
	}
	vec3 tint = mix(shadow_tint.rgb, vec3(1.0), lit);
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * tint;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength;
}
