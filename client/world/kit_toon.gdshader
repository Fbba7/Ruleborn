// The kit's opaque material: toon.gdshader's look (the shared ramp, rim and
// violet shade of toon_light.gdshaderinc) with the kit's idle motion, and a
// slow breath on whatever glows (lanterns, crystals, windows).
shader_type spatial;
render_mode diffuse_toon, specular_disabled;

// Its pieces keep a deeper shade under a thrown shadow than the ground does
// (toon_light's wall_floor).
#define KIT_PIECE
#include "res://world/toon_light.gdshaderinc"
#include "res://world/kit_anim.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float glow_from_alpha = 1.0;
// 0 by day, 1 at night (RealmKit.by_hour): glows shine brighter after dark.
uniform float night = 0.0;
// The share of the sky's ambient a kit piece keeps by day (M101): the
// lift brightens the sky as it does the sun, and on a wall turned from the
// sun that ambient alone stood as bright as main's whole dark side, more
// than any take-back in the light could undo. The share falls on the
// faces that stand up (a lit face keeps all its sun, AO_LIGHT_AFFECT is 0);
// a top that faces the open sky keeps all of its blue, or Skyfield's cream
// tops greyed at noon (the colour test's noon hue), and the night keeps
// all of it, so a far side never goes black. At 0.6 a wall turned from
// the sun read too close to its lit neighbour in heist_play; 0.45 gives the
// kit a clearer lit-against-shade split (M107).
uniform float side_sky : hint_range(0.0, 1.0) = 0.45;

varying float breath;
varying float contact;
varying float under;
// 1 on a face turned to the open sky (world space), 0 on a wall.
varying float sky_face;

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
	sky_face = smoothstep(0.75, 0.97, normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y);
	breath = 0.82 + 0.18 * sin(TIME * 2.2 + VERTEX.x * 0.9 + VERTEX.z * 1.3);
}

void fragment() {
	ALBEDO = saturated(COLOR.rgb * tint.rgb) * mix(0.7, 1.0, contact) * under;
	// A soft painted edge at the silhouette, under the kit's ink (D28 keeps
	// the ink until each piece is replaced by its sculpted model): without
	// it the props sank into the ground round them (the blind pick, by day
	// and by night). A face turned from the eye darkens, light by day and
	// deeper at night.
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float day_edge = smoothstep(0.35, 0.8, rim);
	float night_edge = smoothstep(0.15, 0.65, rim);
	float dark = smoothstep(0.6, 1.0, night);
	ALBEDO *= 1.0 - mix(0.3 * day_edge, 0.55 * night_edge, dark);
	AO = mix(side_sky, 1.0, max(dark, sky_face));
	AO_LIGHT_AFFECT = 0.0;
	EMISSION = COLOR.rgb * (1.0 - COLOR.a) * glow_from_alpha * breath * (1.0 + 1.6 * night);
}
