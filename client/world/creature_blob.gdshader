// The soft shadow under a character (the diorama's `shMat`): a ground quad
// darkening toward violet at its centre; turned to the camera, a halo. Characters do not cast the sun's
// shadow on the phone (docs/analysis/screens-v3/3d-pipeline.md §5).
// Premultiplied: the colour is written times its share, and what lies under
// it is kept by one less the alpha, so the blob is a plain blend and the halo
// can add its light (3D1-LL1-shadows).
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 shade : source_color = vec4(0.16, 0.10, 0.30, 0.42);
// The same soft disc turned to the camera is a lantern's halo.
uniform bool face_camera = false;
// A halo is light: this share of it is added over what lies under it, not
// blended in. Blended, it lay over its bearer's own dusk shadow and came out
// as dark as the ground without him (heist_dusk's guard, Q3).
uniform float halo_adds : hint_range(0.0, 1.0) = 0.45;

void vertex() {
	if (face_camera) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
}

void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float a = shade.a * smoothstep(1.0, 0.25, r);
	ALBEDO = shade.rgb * a;
	ALPHA = a;
	if (face_camera) {
		ALPHA = a * (1.0 - halo_adds);
	}
}
