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
	EMISSION = c * m.a * glow * (1.0 + 1.6 * night);
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float shade = smoothstep(0.2, 0.8, ATTENUATION);
	// A wrapped, smooth light: the paint already carries the form's shading,
	// so the sun lifts the lit side warm and leaves the shade a clear violet
	// step lower, colour kept.
	float w = smoothstep(-0.25, 0.8, ndl);
	float lit = mix(0.42, 1.12, w * mix(0.6, 1.0, shade));
	vec3 tint = mix(shadow_tint.rgb, lit_tint.rgb, clamp(lit, 0.0, 1.0));
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * lit * tint;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength;
}
