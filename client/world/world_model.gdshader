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
#include "res://world/world_model.gdshaderinc"

// A piece's moving part (task 5: a pylon's crest, a ward's coil ball or
// lantern): the vertices with red 1 in COLOR move by the kit's idle motion
// about `motion`'s pivot (xyz, in the model's units), of `motion`'s kind (w,
// Geo.Anim's; 0 keeps the model still, as every building is).
#include "res://world/kit_anim.gdshaderinc"
uniform vec4 motion = vec4(0.0);

void vertex() {
	if (motion.w > 0.5 && COLOR.r > 0.5) {
		// Each piece keeps its own phase, from where it stands.
		float t = TIME + dot(NODE_POSITION_WORLD.xz, vec2(1.31, 0.77));
		kit_move(VERTEX, NORMAL, motion, t);
	}
}

void fragment() {
	vec4 m = texture(mask, UV);
	vec3 c = painted(texture(paint, UV).rgb, m, wall.rgb, wall_ref.rgb, roof.rgb, roof_ref.rgb, trim.rgb,
			trim_ref.rgb, glow_colour.rgb, glow_ref.rgb);
	ALBEDO = c;
	trim_amount = m.b;
	trim_albedo = c;
	EMISSION = c * m.a * glow * (1.0 + 1.6 * night);
}
