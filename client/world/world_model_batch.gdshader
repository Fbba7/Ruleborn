// The sculpted world models of one place drawn as one (WorldModel.batch):
// the bodies a parent holds at the mid level, joined into one mesh, so a
// town of them costs one draw. Each model keeps its own paint and mask (a
// layer of the two texture arrays, UV2.x), its own tint (index UV2.y into
// the ratio arrays below) and its own idle motion (CUSTOM0: its origin in
// the batch's space and its scale; CUSTOM1: its motion's pivot in the
// model's units and Geo.Anim's kind). Otherwise it is world_model.gdshader.
shader_type spatial;
render_mode specular_disabled;
// As world_model.gdshader: the markers' show-through pass draws where a
// sculpted body is (WorldModel.STENCIL_REF).
stencil_mode write, compare_always, 1;

uniform sampler2DArray paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray mask : filter_linear_mipmap, repeat_disable;
// Each model's tint, as a ratio of the realm's colour to the painted one,
// in linear light (WorldModel.batch works it out from the model's own
// material): wall, roof and what glows. The trim is gold in every realm.
uniform vec4 wall_k[32];
uniform vec4 roof_k[32];
uniform vec4 glow_k[32];
#include "res://world/world_model.gdshaderinc"
#include "res://world/kit_anim.gdshaderinc"

void vertex() {
	if (CUSTOM1.w > 0.5 && COLOR.r > 0.5) {
		vec3 origin = CUSTOM0.xyz;
		float s = CUSTOM0.w;
		// Each piece keeps its own phase, from where it stands.
		float t = TIME + dot((MODEL_MATRIX * vec4(origin, 1.0)).xz, vec2(1.31, 0.77));
		vec3 local = (VERTEX - origin) / s;
		kit_move(local, NORMAL, CUSTOM1, t);
		VERTEX = origin + local * s;
	}
}

void fragment() {
	vec3 at = vec3(UV, floor(UV2.x + 0.5));
	int i = int(UV2.y + 0.5);
	vec4 m = texture(mask, at);
	vec3 one = vec3(1.0);
	vec3 c = painted(texture(paint, at).rgb, m, wall_k[i].rgb, one, roof_k[i].rgb, one, one, one,
			glow_k[i].rgb, one);
	ALBEDO = c;
	trim_amount = m.b;
	trim_albedo = c;
	EMISSION = c * m.a * glow * (1.0 + 1.6 * night);
}
