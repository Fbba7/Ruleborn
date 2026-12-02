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
uniform float shadow_depth : hint_range(0.0, 3.0) = 1.0;
// Grass and flowers are lit as the ground they grow from, not by their own
// thin blades: a blade turned from the sun read as a dark mark, and a meadow
// of them as black speckles under a side light (3D1-LL1-shadows).
uniform float lit_from_above : hint_range(0.0, 1.0) = 0.0;
// The sun stands behind the camera and SUN_ROUND degrees round to its left
// (WorldLook.set_hour), so a building's camera-facing wall on its right sits
// in the sun's shade. Under a directional light on the camera's side a wall
// (not a roof or the ground) is lit partway toward the view's facing, never
// below the sun's own, so that wall stays readable as the middle tone and the
// side away from both keeps the darkest. A light from behind the subject (a
// studio's rim) gets none (3D1-LL1-shadows). A kit piece takes half as much:
// under the lift's brighter sky its fill already lights that wall, and the
// whole share lifted the pieces' walls turned from the sun to 0.72 of their
// lit tops (main's 0.60 to 0.68), so a house lost its dark side (M101).
#ifdef KIT_PIECE
uniform float front_fill : hint_range(0.0, 1.0) = 0.1;
#else
uniform float front_fill : hint_range(0.0, 1.0) = 0.35;
#endif
// The least share of its unshadowed light a face keeps under a cast shadow
// (3D1-LL1-light, D26): every thrown shadow and patch reads at least 60% of
// the lit ground beside it in gray. At about a fifth they lay as near-black
// navy holes ("some shadows are too dark", the owner's R3).
uniform float shade_floor : hint_range(0.0, 1.0) = 0.5;
// The least share on a standing face (a cliff, a wall, a trunk) and on every
// face of a kit piece (a shader that defines KIT_PIECE): D26 asks for a pale
// shadow on the ground, but at the ground's share a house kept its porch
// deck and lower wall near their lit gray under its own shadow, and lost its
// dark side (the verifier's send-back M101). Main's 0.22 laid that shade as
// heavy indigo (about a third of the lit wall); this keeps it a clear step,
// not a hole: a sunward wall in a thrown shadow reads 0.3 to 0.5 of the same
// wall in sun in every realm at noon (at 0.3 the stronger fill left
// Crystalline's at 0.52). A ground face blends from this to shade_floor as it
// turns up toward the sky.
uniform float wall_floor : hint_range(0.0, 1.0) = 0.25;
// Light bounced up from the sunlit ground onto faces turned from the sun,
// as a share of the sun, warmed by the ground (D26): a side away from the
// sun reads as lit shade, not as a flat dark plane.
#ifdef KIT_PIECE
uniform float bounce : hint_range(0.0, 1.0) = 0.06;
#else
uniform float bounce : hint_range(0.0, 1.0) = 0.16;
#endif
uniform vec4 bounce_colour : source_color = vec4(1.0, 0.9, 0.74, 1.0);
#ifdef KIT_PIECE
// The share of the sky's fill (look_fill) a kit piece's side turned from the
// sun gives back (M101). The lift brightens the sky with the sun, and on a
// house's camera-facing wall that fill alone read paler than main's whole
// dark side: with the key's ramp at nothing the wall still stood at L43
// against main's L32 (heist_play), so no ramp could bring the dark side back.
uniform float far_take : hint_range(0.0, 1.0) = 0.0;
#endif
// The sky's fill on an upward face, linear and times its energy (WorldLook
// sets it with the realm and the hour). The ambient is added outside light(),
// so the light cannot read it otherwise.
global uniform vec3 look_fill;
// The share of the realm's lifted light this material takes (1 = all of it).
// WorldLook.ease_ground sets it on the meadow and the kit's ground, which
// washed out to a pale flat sheet under the lift; it scales the key light and
// takes the same share of the sky's fill back from upward faces.
uniform float light_gain : hint_range(0.0, 2.0) = 1.0;
// The sky's light on an upward face as the hemisphere really gives it, linear
// (WorldLook.ease_ground sets it with light_gain). look_fill is the fill the
// shadows were tuned on, under half the sky's true strength: easing only that
// left the eased meadow most of the pink sky against a cut sun, and its green
// greyed (the realm view's Heart meadow, M101). Under 0 it falls back to
// look_fill.
uniform vec3 sky_up = vec3(-1.0);

vec3 saturated(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	return clamp(mix(vec3(l), c, 1.1), 0.0, 1.0);
}

// The kit's buildings, props and ground are shaded softly, in three tones
// from the one key light: a lit top, a middle side and a dark side, blended
// at their edges (3D1-LL1-light). The dark side deepens from 140 toward
// main's deepest step as the face turns from the sun, so a house keeps its
// dark side (M101). The cast shadow takes a face to N·L -0.12 (x 0.44), past
// that deepening, where the dark tone holds, so a shadow reads as before. The
// figures keep the diorama's four hard steps (toon.gdshader defines
// TOON_STEPPED) until 3D1-AC1-actors decides.
float toon_ramp(float ndl) {
	float x = ndl * 0.5 + 0.5;
#ifndef TOON_STEPPED
	float dark = mix(80.0 / 255.0, 140.0 / 255.0, smoothstep(0.15, 0.40, x));
	float upper = mix(215.0 / 255.0, 1.0, smoothstep(0.70, 0.80, x));
	return mix(dark, upper, smoothstep(0.44, 0.56, x));
#else
	if (x < 0.25) return 62.0 / 255.0;
	if (x < 0.5) return 140.0 / 255.0;
	if (x < 0.75) return 215.0 / 255.0;
	return 1.0;
#endif
}

void light() {
	vec3 n = NORMAL;
	if (lit_from_above > 0.0) {
		n = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, lit_from_above));
	}
	// The sun's own facing: the cast shadow is read from it, not from the fill.
	float sun_ndl = dot(n, LIGHT);
	float ndl = sun_ndl;
	if (LIGHT_IS_DIRECTIONAL && front_fill > 0.0) {
		float wall = 1.0 - clamp(abs((INV_VIEW_MATRIX * vec4(n, 0.0)).y), 0.0, 1.0);
		float facing = smoothstep(-0.1, 0.3, dot(LIGHT, VIEW));
		ndl = max(ndl, mix(ndl, dot(n, VIEW), front_fill * wall * facing));
	}
	// How high the light stands (1 overhead, 0 on the horizon): a low sun
	// stretches the shadow map's texels along its long shadows.
	float height = LIGHT_IS_DIRECTIONAL ? (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).y : 1.0;
	float low = 1.0 - smoothstep(0.2, 0.7, height);
	// Dusk's sun is warm (RealmPalette.light_at blends the hour's amber in),
	// and its shadows must lie as tinted shade, never as black blocks, even
	// where the realm keeps the sun high (the heart at 19 stands at about
	// 0.6, so `low` alone barely eases it). LIGHT_COLOR is linear: dusk's
	// amber suns have blue at most 0.46 of red. Emberreach's and Verdant's
	// noon suns are as warm (WorldLook lifts them toward their own colour),
	// but stronger: every dusk sun stands at most 0.56 (below), every warm
	// noon at least 0.65, so only a warm sun under 0.58 is read as dusk's.
	// It is read as a low sun.
	float strength = max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)) / PI;
	if (LIGHT_IS_DIRECTIONAL) {
		float warm = 1.0 - LIGHT_COLOR.b / max(LIGHT_COLOR.r, 0.001);
		low = max(low, 0.7 * smoothstep(0.43, 0.52, warm) * (1.0 - smoothstep(0.58, 0.63, strength)));
	}
	// The moon is a dim light on a dim fill, and stands high, so `low` leaves
	// it alone: its shadows took back nearly all of the fill under it and lay
	// as black pools, with a tree's far side black beside them (Verdant at 23).
	// A dim light is eased as a low one is, its edge softened and its shadowed
	// step lifted. LIGHT_COLOR carries the light's energy times PI. Every
	// realm's moon stands at most 0.17, every day and dusk sun at least 0.24,
	// and Lantern Vale's dawn is eased as a moon (0.17). Lantern Vale's day
	// and dusk (0.31 and 0.24, lifted by 3D1-LL1-light) now throw their
	// shadows as the other realms' days do.
	float dim = 1.0 - smoothstep(0.17, 0.23, strength);
	if (!LIGHT_IS_DIRECTIONAL) {
		dim = 0.0;
	}
	float ease = max(low, dim);
	// The shadow map's own dark, or full shade for a piece that stands in
	// for a cast shadow (LookShadowPatches: lit exactly as the shade it
	// lies in, so it matches the realm's and hour's shade and never doubles
	// a real shadow under it).
	float att = ATTENUATION;
#ifdef TOON_FULL_SHADE
	if (LIGHT_IS_DIRECTIONAL) {
		att = 0.0;
	}
#endif
	// A soft-edged shadow: half a step of blur, so pieces sit on the ground;
	// wider under a low sun, so its stretched edge reads soft, not ragged.
	float shade = smoothstep(mix(0.2, 0.0, ease), mix(0.8, 1.0, ease), att);
	// A face turned from the sun is in its own shade, which its facing already
	// gives; the shadow map's dark there is that same shade, not a shadow cast
	// on it, so the fill still lights it (a house's camera-facing wall).
	if (LIGHT_IS_DIRECTIONAL) {
		shade = max(shade, 1.0 - smoothstep(-0.12, 0.02, sun_ndl));
	}
	float lit = toon_ramp(mix(min(ndl, -0.12), ndl, shade));
	// Under a low sun the shadowed step is lifted most of the way back toward
	// the lit one: dusk's long shadows lie across open ground, and a full step
	// down there read as dark holes (Emberreach at 19); less than this left
	// the dusk guard's own shade and the patch behind him near the ground's
	// gray (heist_dusk). A dim moon's is lifted less: night's shade lies as
	// its violet, not as black, but lifted as far as dusk's a tree's shadow
	// under the moon read fainter than before and lost the blind pick.
	lit = mix(lit, toon_ramp(ndl), max(0.65 * low, 0.45 * dim));
	// Shade falls toward violet, not toward black.
	vec3 tint = mix(shadow_tint.rgb, vec3(1.0), lit);
	vec3 given = LIGHT_COLOR / PI * lit * tint;
	if (LIGHT_IS_DIRECTIONAL) {
		given += LIGHT_COLOR / PI * bounce * clamp(-sun_ndl, 0.0, 1.0) * bounce_colour.rgb;
	}
	vec3 taken = vec3(0.0);
	if (LIGHT_IS_DIRECTIONAL) {
		float cast = (1.0 - shade) * smoothstep(-0.05, 0.25, sun_ndl);
		// A low sun's long shadows cover much of the frame: ease them to an
		// eighth as the sun nears the horizon, so dusk stays readable and its
		// shadows lie as soft pools, not dark holes (at a quarter the dusk
		// guard's own shadow, under his lantern's clear halo, sank toward the
		// ground's gray).
		cast *= mix(1.0, 0.12, low);
		// Under the moon the take-back is cut to half: the fill it takes from
		// is night's own dim one, and the floor below keeps it from black (at
		// a third a tree's shadow read too faint).
		cast *= mix(1.0, 0.5, dim);
		// Cool: the fill's blue is taken back least, so a shadow reads violet.
		// A dusk sun is deep orange, and taking back its own hue left only the
		// fill's blue (navy pools): under a low sun the light taken back is
		// mostly its grey, and leans less toward violet, so the shadow keeps
		// the ground's warmth.
		vec3 take = mix(LIGHT_COLOR, vec3(dot(LIGHT_COLOR, vec3(0.299, 0.587, 0.114))), 0.8 * low);
		taken = take / PI * cast * shadow_depth * (vec3(1.0) - shadow_tint.rgb * mix(0.9, 0.6, low));
#ifdef KIT_PIECE
		// A kit piece's shaded side gives back part of the sky's fill, its
		// blue least, so it reads as deep indigo shade, not as a greyed copy
		// of its lit face (M101). Shaded means turned from the sun, or in a
		// cast shadow: a house's camera-facing wall stands nearly edge-on to
		// the sun under its own eaves, so its facing alone barely counted.
		// The floor below still holds it at wall_floor, and under a dim moon
		// it is kept, so night's far sides never go black.
		float away = max(1.0 - smoothstep(-0.12, 0.08, sun_ndl), 1.0 - shade);
		taken += far_take * look_fill * away * (1.0 - dim) * (vec3(1.0) - 0.6 * shadow_tint.rgb);
#endif
	}
	// A light's own sum may go below nothing (its shadow takes back part of
	// the fill), but never by more than a set share of that light: a face both
	// turned from it and in its cast lost both, and went black.
	vec3 least = -0.35 * LIGHT_COLOR / PI;
	// Nor does a sun's cast shadow leave a face less than `shade_floor` of what the
	// sun and the sky give it: the take-back was set where the fill is about
	// half the sun (Verdant at noon, whose shade keeps about that share),
	// and where the fill is weak (the Heart at noon, Emberreach at dusk,
	// Lantern Vale at every hour) it left nothing under the shadow.
	if (LIGHT_IS_DIRECTIONAL) {
#ifdef KIT_PIECE
		float upward = 0.0;
#else
		float upward = smoothstep(0.5, 0.9, dot(n, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz));
#endif
		float keep = mix(wall_floor, shade_floor, upward);
		least = max(least, keep * (look_fill + LIGHT_COLOR / PI * toon_ramp(ndl)) - look_fill);
	}
	DIFFUSE_LIGHT += max(given - taken, least);
	// An eased ground (light_gain under 1) gives back that share of the key
	// light and of the sky's fill on its upward faces.
	if (LIGHT_IS_DIRECTIONAL && light_gain != 1.0) {
		float up = clamp(dot(n, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz), 0.0, 1.0);
		vec3 sky = sky_up.r < 0.0 ? look_fill : sky_up;
		DIFFUSE_LIGHT -= (1.0 - light_gain) * (max(given - taken, least) + sky * up);
	}
	// A soft rim on the lit side. An eased ground takes the same share of it:
	// on the realm view's far, slanting meadow the lifted rim was left whole
	// and paled the island's outer band (M101).
	float rim = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0) * step(0.0, ndl) * shade;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * rim_colour.rgb * rim * rim_strength * light_gain;
}
