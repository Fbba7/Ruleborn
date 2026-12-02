// The kit's opaque material: toon.gdshader's look (the shared ramp, rim and
// violet shade of toon_light.gdshaderinc) with the kit's idle motion, and a
// slow breath on whatever glows (lanterns, crystals, windows).
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

#include "res://world/toon_light.gdshaderinc"
#include "res://world/kit_anim.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float glow_from_alpha = 1.0;
// 0 by day, 1 at night (RealmKit.by_hour): glows shine brighter after dark.
uniform float night = 0.0;

varying float breath;
varying float contact;
varying float under;

void vertex() {
	// A contact shade at a piece's foot: still pieces carry their foot's
	// height in CUSTOM0.y, swaying ones their pivot, which is their foot.
	int kind = int(CUSTOM0.w + 0.5);
	// A wall's foot meets the ground in a soft dark band about half a metre
	// tall (3D1-LL1-light: the walls read as standing in the ground).
	contact = (kind == 0 || kind == 1 || kind == 8) ? smoothstep(0.0, 0.45, VERTEX.y - CUSTOM0.y) : 1.0;
	// Faces turned down (eaves, overhangs, a bridge's belly) see little of
	// the sky: a soft shade, so roofs stand off their walls.
	float down = -normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
	under = mix(1.0, 0.8, smoothstep(0.2, 0.8, down));
	kit_move(VERTEX, NORMAL, CUSTOM0, TIME);
	// Grass and reeds are lit as the ground they grow from: a thin blade
	// turned from a side sun read as a dark mark, and a meadow of them as
	// dark grit (3D1-LL1-shadows).
	if (kind == 8) {
		NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.85));
	}
	breath = 0.82 + 0.18 * sin(TIME * 2.2 + VERTEX.x * 0.9 + VERTEX.z * 1.3);
}

void fragment() {
	ALBEDO = saturated(COLOR.rgb * tint.rgb) * mix(0.7, 1.0, contact) * under;
	EMISSION = COLOR.rgb * (1.0 - COLOR.a) * glow_from_alpha * breath * (1.0 + 1.6 * night);
}
