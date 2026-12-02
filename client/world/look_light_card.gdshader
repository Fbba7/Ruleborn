// A light card (LookLightCards): a soft disc of a window's or a lamp's glow,
// turned to face the camera and added over the scene, so the light reads as
// spilling round its source at dusk and night without a full-screen pass.
// One quad per card in a MultiMesh; the card's size is its instance scale,
// its glow colour the instance colour. It is nudged toward the camera so a
// wall behind it does not cut it in half.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// 0 by day (the cards are hidden then), about half at dusk, 1 at night.
uniform float strength = 0.0;
// How far toward the camera the card is drawn, in metres.
uniform float nudge = 0.45;

varying vec2 at;
varying vec3 glow;

void vertex() {
	at = vec2(VERTEX.x, -VERTEX.z) * 2.0;
	glow = COLOR.rgb;
	float size = length(MODEL_MATRIX[0].xyz);
	vec4 centre = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	centre.xyz += normalize(-centre.xyz) * nudge;
	centre.xy += at * 0.5 * size;
	POSITION = PROJECTION_MATRIX * centre;
}

void fragment() {
	float r = length(at);
	// A bright small core in a wide soft halo, gone before the quad's edge.
	float halo = exp(-r * r * 3.2) * (1.0 - smoothstep(0.75, 1.0, r));
	float core = exp(-r * r * 26.0);
	ALBEDO = glow * (halo * 0.55 + core * 0.45) * strength;
}
