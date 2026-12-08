extends SceneTree
## The design's colours show as designed (3D1-LL1-light, the colour error):
## a real render, not a reading of the shaders' text. Each world material
## (toon, the kit's toon, the clear one) paints a flat patch in a design
## colour, under one white sun straight overhead at energy 1, with no sky
## light, no fill and a plain tone curve: lit full on, a patch must show its
## own colour, give or take the materials' small saturation lift. Read as
## linear, a vertex colour would come out paler than designed; on this
## renderer (Compatibility, display-space maths) it does not, and the test
## holds that. The real colour error was the second part: the realms' noon
## light lit a top at a third to three quarters of its design brightness,
## so every colour showed dim and muddy.
##
##   bash tools/render/shoot.sh client/tests/look_light_colour_tests.gd /tmp/colour.png 320 120
##
## Prints `PASS colour` or `FAIL colour` with each patch's reading, and
## writes the frame to $SHOT. Needs a real renderer: under --headless
## Godot draws nothing, so it prints SKIP there and the headless suite
## (client/tests/run.gd, tools/run_checks.sh) does not cover it. It runs
## only through shoot.sh, by hand, at each look round (the gap M101 named;
## LL1.md records each run's output).

## Design colours from the realms' palettes: a meadow, a roof, a stone, a
## violet, a pale wall (sRGB, as the palettes write them).
const COLOURS := ["#6A8F4A", "#C0603A", "#8A7F74", "#5A4A8C", "#E8DCC4"]
## The heist's ground (RealmKit's "ground"): D26's pale shade is read on it,
## not on a kit piece, whose shade under a thrown shadow is deeper (M101).
const GROUND := "res://world/kit_ground.gdshader"
const SHADERS := ["res://world/toon.gdshader", "res://world/kit_toon.gdshader", "res://world/toon_clear.gdshader"]
## How far a channel may stray from the design, in 0-255: the materials lift
## saturation by a tenth, which moves a channel up to about 14 on these.
const TOLERANCE := 16.0
const CELL := 40
## How far a lit top at noon may stray from the design's brightness.
const NOON_TOLERANCE := 0.12
## And how far one channel of a lit top may stray from the design's, in
## 0-255: its hue, so a realm's light neither greys nor shifts a colour.
const NOON_HUE_TOLERANCE := 16.0
const REALMS := ["heart", "skyfield", "crystalline", "tidehold", "emberreach", "verdant", "lanternvale"]
## The design's light by realm (Screens v3, art/design/diorama/realm-diorama.js
## `lights()`): the sun's colour and strength, the sky's colour above the
## hemisphere and its strength. The design lights in linear space and writes
## sRGB (three.js, `outputColorSpace = SRGBColorSpace`), a light of strength
## s giving a face s/PI of its colour.
const DESIGN_LIGHT := {
	"heart": ["#FFD8E8", 1.9, "#FFC8F0", 0.95],
	"skyfield": ["#FFF2D0", 2.2, "#CFE8FF", 0.95],
	"crystalline": ["#E0E8FF", 1.7, "#C8C0FF", 0.95],
	"tidehold": ["#E8FFFF", 1.8, "#B8F0F0", 0.95],
	"emberreach": ["#FFB070", 1.9, "#FF9A70", 0.95],
	"verdant": ["#FFF0B8", 2.0, "#D8FFC0", 0.95],
	"lanternvale": ["#8FA0FF", 0.9, "#6060B0", 0.7],
}


## D26 (the owner's R3 verdict, "some shadows are too dark"): at every
## realm and hour a thrown shadow, and a grounding patch, leave the ground
## at least SHADE_SHARE as bright in gray as the lit ground beside it. Each
## realm's real light at dawn, noon, dusk and night (WorldLook, its sun where
## the hour stands it), over a meadow-green ground: a slab held up in the air
## (seen by the sun only) throws its shadow, and a pole (likewise) gets its
## patch (LookShadowPatches).
const SHADE_SHARE := 0.6
const SHADE_HOURS := [7, 12, 19, 23]
## M107 (heist_close blind-rated worse than main: "weaker contact under the
## buildings"): a building's patch is darkest at its wall, half a tile out
## from its tile's middle, at most CONTACT_MOST of the lit ground's gray
## (still at least SHADE_SHARE, D26), and the ground CONTACT_BEYOND further
## out is lighter by at least CONTACT_FADE: contact that fades outward.
const CONTACT_MOST := 0.8
const CONTACT_BEYOND := 0.35
const CONTACT_FADE := 0.08
## M109 (1), "a halo at the house walls": with the ground eased as the game
## eases it, a building's patch at its wall is at most HALO_MOST of the lit
## ground's gray, never lighter than the meadow it lies on. The patches kept
## the whole lift while the meadow round them took its ease, and their ring
## at the wall drew up to twice the meadow's gray.
const HALO_MOST := 1.0
## The card took the ink off the kit's props, and at night they sank into
## the dark ground with nothing round them (the blind pick: Skyfield,
## Crystalline and Tidehold at 23), and by day blended into the ground
## round them (round 4 of the blind pick). The kit's toon darkens a prop's
## silhouette, a soft painted edge: by day to at most DAY_EDGE of its
## middle, and at night deeper by at least NIGHT_EDGE. A ball lit from the
## camera, its rim's gray against its middle's, at night and by day.
const NIGHT_EDGE := 0.15
const DAY_EDGE := 0.85
## The lift brought every lit top to the design's brightness, and it lifted
## the kit's dark side with it: the house's camera-facing wall, turned from
## the sun, read pale pink in heist_play, with no dark side left (the
## verifier's send-back M101). In each realm's noon light (a real WorldLook,
## its sun where the game puts it), a pale kit box seen from the heist
## camera shows its wall turned from the sun at most DARK_SIDE of its lit
## top's gray, as main's did before the lift (0.60 to 0.68 there).
const DARK_SIDE := 0.70
## What the verifier saw as the lost dark side was the roof's thrown shadow
## on the house's porch and lower wall: main laid it at about a third of the
## lit wall (gray 60 against 191), the branch at near the lit wall's own
## gray (209 against 241), because D26's floor, set for the ground, kept a
## standing face too at half its light. A wall facing the sun, under a
## thrown shadow, reads at most THROWN_WALL of the same wall in sun, and at
## least THROWN_LEAST, so the step does not fall back to main's indigo hole.
const THROWN_WALL := 0.5
const THROWN_LEAST := 0.25
## The M107 review: the figures' share of the lift (look_figure_gain) dimmed
## every creature drawn while a world was up, a studio portrait or a bust
## too, and it scaled their sun after a dim sun's eye boost had read the
## lifted value, so a dusk figure got less boost than main's. A figure with
## no look_lifted flag, under the gain, reads within FIGURE_MATCH of the same
## figure with no gain; a flagged figure under its world's lift L (the sun
## L times brighter, the gain 1/L) reads within FIGURE_MATCH of main's
## figure in the unlifted sun, at noon and at a dusk-dim sun alike.
const FIGURE_MATCH := 0.03
const FIGURE_LIFT := 1.72


func _initialize() -> void:
	_go()


func _go() -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP colour: NOT CHECKED under --headless, which draws nothing; run it through tools/render/shoot.sh")
		quit()
		return
	RenderingServer.global_shader_parameter_set("look_fill", Vector3.ZERO)
	var w := CELL * COLOURS.size()
	var h := CELL * SHADERS.size()
	var view := SubViewport.new()
	view.size = Vector2i(w, h)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.BLACK
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.BLACK
	env.environment.ambient_light_energy = 0.0
	env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color.WHITE
	sun.light_energy = 1.0
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-90, 0, 0)
	world.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = float(h) / CELL
	cam.position = Vector3(float(w) / CELL / 2.0, 10.0, float(h) / CELL / 2.0)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	world.add_child(cam)
	cam.make_current()
	for row in SHADERS.size():
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADERS[row])
		# The clear material blends over what lies behind it; full opacity
		# shows its own colour.
		if SHADERS[row].ends_with("toon_clear.gdshader"):
			mat.set_shader_parameter("opacity", 1.0)
		for col in COLOURS.size():
			var mi := MeshInstance3D.new()
			mi.mesh = _patch(Color(COLOURS[col]), Vector3(col, 1.0, row))
			mi.material_override = mat
			world.add_child(mi)
	for i in 8:
		await process_frame
	var image := view.get_texture().get_image()
	var path := OS.get_environment("SHOT")
	if path != "":
		image.save_png(path)
	var worst := 0.0
	var lines: Array[String] = []
	for row in SHADERS.size():
		for col in COLOURS.size():
			var got := image.get_pixel(col * CELL + CELL / 2, row * CELL + CELL / 2)
			var want := Color(COLOURS[col])
			var off := maxf(absf(got.r - want.r), maxf(absf(got.g - want.g), absf(got.b - want.b))) * 255.0
			worst = maxf(worst, off)
			lines.append("%s %s shows #%s (off %d)" % [SHADERS[row].get_file().get_basename(), COLOURS[col],
				got.to_html(false).to_upper(), int(off)])
	for line in lines:
		print("  ", line)
	print("%s colour: every patch within %d of its design colour (worst %d)"
		% ["PASS" if worst <= TOLERANCE else "FAIL", int(TOLERANCE), int(worst)])
	view.queue_free()
	await _noon()
	await _shade()
	await _night_edge()
	await _dark_side()
	await _figures()
	quit()


## In each realm's own light at noon (WorldLook: its sun, its sky's fill, its
## tone curve), a top lit full on shows the colour the design shows it in
## that realm's light: neither dimmed to a muddy dark nor washed out. Read as
## the patch's brightness against the design's, over all five colours.
func _noon() -> void:
	var worst := 0.0
	var worst_hue := 0.0
	var lines: Array[String] = []
	for realm: String in REALMS:
		var view := SubViewport.new()
		view.size = Vector2i(CELL * COLOURS.size(), CELL)
		view.own_world_3d = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var world := Node3D.new()
		view.add_child(world)
		var look := WorldLook.new(world)
		look.realm = realm
		look.set_hour(12)
		look.vignette.visible = false
		# The sun straight overhead, so the patch takes all of it.
		look.sun.basis = Basis.looking_at(Vector3.DOWN, Vector3.FORWARD)
		look.sun.shadow_enabled = false
		look.environment.fog_enabled = false
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 1.0
		cam.position = Vector3(COLOURS.size() / 2.0, 10.0, 0.5)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		world.add_child(cam)
		cam.make_current()
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADERS[1])
		for col in COLOURS.size():
			var mi := MeshInstance3D.new()
			mi.mesh = _patch(Color(COLOURS[col]), Vector3(col, 1.0, 0))
			mi.material_override = mat
			world.add_child(mi)
		for i in 8:
			await process_frame
		var image := view.get_texture().get_image()
		var shown := 0.0
		var want := 0.0
		var hue := 0.0
		for col in COLOURS.size():
			var got := image.get_pixel(col * CELL + CELL / 2, CELL / 2)
			var design := design_lit(Color(COLOURS[col]), realm)
			shown += got.get_luminance()
			want += design.get_luminance()
			hue = maxf(hue, maxf(absf(got.r - design.r), maxf(absf(got.g - design.g), absf(got.b - design.b))) * 255.0)
		var ratio := shown / want
		var meadow := image.get_pixel(CELL / 2, CELL / 2)
		worst = maxf(worst, absf(ratio - 1.0))
		worst_hue = maxf(worst_hue, hue)
		var design := design_lit(Color(COLOURS[0]), realm).to_html(false).to_upper()
		lines.append(("%s at noon: a lit top shows %.2f of its brightness in the design (meadow #%s, design #%s; "
			+ "a channel off by up to %d)") % [realm, ratio, meadow.to_html(false).to_upper(), design, int(hue)])
		view.queue_free()
		await process_frame
	for line in lines:
		print("  ", line)
	print("%s noon: every realm's lit top within %.2f of its design brightness (worst %.2f)"
		% ["PASS" if worst <= NOON_TOLERANCE else "FAIL", NOON_TOLERANCE, worst])
	print("%s noon hue: every lit top's channels within %d of the design's (worst %d)"
		% ["PASS" if worst_hue <= NOON_HUE_TOLERANCE else "FAIL", int(NOON_HUE_TOLERANCE), int(worst_hue)])



## D26: see SHADE_SHARE.
func _shade() -> void:
	var worst := INF
	var worst_patch := INF
	var wall_low := INF
	var wall_high := -INF
	var fade := INF
	var lines: Array[String] = []
	for realm: String in REALMS:
		for hour: int in SHADE_HOURS:
			var got: Vector4 = await _shade_at(realm, hour)
			worst = minf(worst, got.x)
			worst_patch = minf(worst_patch, got.y)
			wall_low = minf(wall_low, got.z)
			wall_high = maxf(wall_high, got.z)
			fade = minf(fade, got.w - got.z)
			lines.append(("%s at %d: a thrown shadow %.2f, a patch %.2f, at the wall %.2f, "
					+ "beyond it %.2f of the lit ground's gray")
				% [realm, hour, got.x, got.y, got.z, got.w])
	# The same scene with the ground eased, as the camera shows it: its
	# patches must not draw a halo (HALO_MOST). D26 above is read on the
	# light before the ease, as at M107; the eased lines are printed beside
	# it (LL1-R11).
	var halo := -INF
	var eased_lines: Array[String] = []
	for realm: String in REALMS:
		for hour: int in SHADE_HOURS:
			var got: Vector4 = await _shade_at(realm, hour, true)
			halo = maxf(halo, got.z)
			eased_lines.append(("%s at %d, eased: a thrown shadow %.2f, a patch %.2f, at the wall %.2f, "
					+ "beyond it %.2f of the lit ground's gray")
				% [realm, hour, got.x, got.y, got.z, got.w])
	for line in lines + eased_lines:
		print("  ", line)
	print("%s shade: every thrown shadow at least %.2f of the lit ground's gray (worst %.2f)"
		% ["PASS" if worst >= SHADE_SHARE else "FAIL", SHADE_SHARE, worst])
	print("%s patch: every grounding patch at least %.2f of the lit ground's gray (worst %.2f)"
		% ["PASS" if worst_patch >= SHADE_SHARE else "FAIL", SHADE_SHARE, worst_patch])
	var held := wall_low >= SHADE_SHARE and wall_high <= CONTACT_MOST and fade >= CONTACT_FADE
	print(("%s contact: a building's patch at its wall %.2f to %.2f of the lit ground's gray (%.2f to %.2f), "
			+ "and %.2f lighter %.2f m beyond it (at least %.2f)")
		% ["PASS" if held else "FAIL", SHADE_SHARE, CONTACT_MOST, wall_low, wall_high, fade, CONTACT_BEYOND, CONTACT_FADE])
	print(("%s halo: with the ground eased, every building's patch at its wall at most %.2f "
			+ "of the lit ground's gray (worst %.2f)")
		% ["PASS" if halo <= HALO_MOST else "FAIL", HALO_MOST, halo])


## (thrown shadow, patch) over lit ground, in gray, for one realm and hour.
## Eased, the ground is eased as the game eases it (WorldView calls
## look.ease_ground on its world): the meadow, the slab and the patches each
## take their share of the lift, so a patch is read against the meadow the
## camera shows (M109 (1)).
func _shade_at(realm: String, hour: int, eased := false) -> Vector4:
	const SPAN := 24
	const PX := 10
	var view := SubViewport.new()
	view.size = Vector2i(SPAN * PX, SPAN * PX)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var look := WorldLook.new(world)
	look.realm = realm
	look.set_hour(hour)
	look.vignette.visible = false
	look.environment.fog_enabled = false
	var at := -look.sun.global_transform.basis.z
	var flat := Vector3(at.x, 0, at.z).normalized()
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = SPAN
	cam.position = Vector3(0, 20, 0)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	cam.cull_mask = 1
	world.add_child(cam)
	cam.make_current()
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS[1])
	var meadow := ShaderMaterial.new()
	meadow.shader = load(GROUND)
	var ground := MeshInstance3D.new()
	ground.name = "Meadow"
	ground.mesh = _field(Color(COLOURS[0]), SPAN)
	ground.material_override = meadow
	world.add_child(ground)
	# The slab, a block high up (thick enough for the shadow map's bias), throws
	# its shadow away from the sun.
	var slab := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3, 1.0, 3)
	slab.mesh = box
	slab.position = Vector3(0, 3.0, 0) + flat * 3.0
	slab.material_override = mat
	# Seen, not hidden on a layer the camera leaves out: the shadow map
	# leaves out what the camera does. From straight above only its pale
	# top shows, never darker than its shadow.
	world.add_child(slab)
	# The pole, a building's height, gets its patch; read on its sun side,
	# clear of its own thin shadow.
	var pole := MeshInstance3D.new()
	pole.mesh = _pole(Vector3(-5.5, 0, -5.5) - flat * 3.0)
	pole.material_override = mat
	pole.layers = 2
	world.add_child(pole)
	var foot := Vector3(floorf(-5.5 - flat.x * 3.0) + 0.5, 0, floorf(-5.5 - flat.z * 3.0) + 0.5)
	var patches := LookShadowPatches.new(world, [] as Array[Vector3])
	patches.sun = at
	world.add_child(patches)
	patches.follow()
	if eased:
		look.ease_ground(world)
	for i in 10:
		await process_frame
	var image := view.get_texture().get_image()
	if OS.get_environment("SHADE_SHOT") != "":
		image.save_png(OS.get_environment("SHADE_SHOT") % [realm, hour])
	var read := func(p: Vector3) -> float:
		var px := Vector2i(int((p.x + SPAN / 2.0) * PX), int((p.z + SPAN / 2.0) * PX))
		return image.get_pixel(clampi(px.x, 0, view.size.x - 1), clampi(px.y, 0, view.size.y - 1)).get_luminance()
	var lit: float = read.call(Vector3(6, 0, 6) - flat * 4.0)
	# The shadow map's bias moves the slab's shadow a little toward the sun,
	# so it is found, not projected: the darkest ground within 5 m of the
	# slab (its pale top is lighter than any shade), past its softened edge (the
	# hundredth darkest pixel; the shadow covers about nine hundred).
	var grays: Array[float] = []
	for x in range(-50, 51):
		for z in range(-50, 51):
			var p := slab.position + Vector3(x, 0, z) / PX
			if Vector2(p.x, p.z).distance_to(Vector2(slab.position.x, slab.position.z)) <= 5.0:
				grays.append(read.call(p))
	grays.sort()
	var shade: float = grays[100]
	var patch: float = read.call(foot + flat * 0.2)
	# A building's wall stands half a tile out from its tile's middle.
	var wall: float = read.call(foot + flat * 0.5)
	var beyond: float = read.call(foot + flat * (0.5 + CONTACT_BEYOND))
	view.queue_free()
	await process_frame
	var l := maxf(lit, 0.001)
	return Vector4(shade / l, patch / l, wall / l, beyond / l)


func _night_edge() -> void:
	var share := []
	for night: float in [0.0, 1.0]:
		var view := SubViewport.new()
		view.size = Vector2i(CELL * 4, CELL * 4)
		view.own_world_3d = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var world := Node3D.new()
		view.add_child(world)
		var env := WorldEnvironment.new()
		env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR
		env.environment.background_color = Color.BLACK
		env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		world.add_child(env)
		var sun := DirectionalLight3D.new()
		sun.shadow_enabled = false
		sun.rotation_degrees = Vector3(-90, 0, 0)
		world.add_child(sun)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 1.2
		cam.position = Vector3(0, 10.0, 0)
		cam.rotation_degrees = Vector3(-90, 0, 0)
		world.add_child(cam)
		cam.make_current()
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADERS[1])
		mat.set_shader_parameter("night", night)
		var mi := MeshInstance3D.new()
		mi.mesh = _ball(Color(COLOURS[4]))
		mi.material_override = mat
		world.add_child(mi)
		for i in 8:
			await process_frame
		var image := view.get_texture().get_image()
		var c := CELL * 2
		var middle := image.get_pixel(c, c).get_luminance()
		# Just inside the rim (the ball is 1 m across in a 1.2 m frame).
		var rim := image.get_pixel(c + int(c * 0.78), c).get_luminance()
		share.append(rim / maxf(middle, 0.001))
		view.queue_free()
		await process_frame
	var drop: float = share[0] - share[1]
	print("  a prop's rim: %.2f of its middle by day, %.2f at night" % [share[0], share[1]])
	print("%s night edge: the kit's props darken their silhouette, by day to at most %.2f of the middle "
		% ["PASS" if drop >= NIGHT_EDGE and share[0] <= DAY_EDGE else "FAIL", DAY_EDGE]
		+ "and at night by at least %.2f more (day %.2f, drop %.2f)" % [NIGHT_EDGE, share[0], drop])


## M101: see DARK_SIDE and THROWN_WALL.
func _dark_side() -> void:
	var worst := 0.0
	var worst_thrown := 0.0
	var least_thrown := INF
	var lines: Array[String] = []
	for realm: String in REALMS:
		var darkest := INF
		var thrown := 0.0
		# Turned through a quarter, so some seen wall faces well away from the
		# sun, and some well toward it.
		for yaw: float in [0.0, 30.0, 60.0]:
			var got: Vector2 = await _walls(realm, yaw)
			darkest = minf(darkest, got.x)
			thrown = maxf(thrown, got.y)
		worst = maxf(worst, darkest)
		worst_thrown = maxf(worst_thrown, thrown)
		least_thrown = minf(least_thrown, thrown)
		lines.append(("%s at noon: the darkest wall %.2f of the lit top's gray; a sunward wall in a "
				+ "thrown shadow %.2f of its gray in sun")
			% [realm, darkest, thrown])
	for line in lines:
		print("  ", line)
	print("%s dark side: every realm's wall turned from the sun at most %.2f of its lit top (worst %.2f)"
		% ["PASS" if worst <= DARK_SIDE else "FAIL", DARK_SIDE, worst])
	print("%s thrown wall: every realm's sunward wall in a thrown shadow %.2f to %.2f of its gray in sun (%.2f to %.2f)"
		% ["PASS" if worst_thrown <= THROWN_WALL and least_thrown >= THROWN_LEAST else "FAIL",
			THROWN_LEAST, THROWN_WALL, least_thrown, worst_thrown])


## A pale kit box turned `yaw` degrees, seen from the heist camera in
## `realm`'s noon light, in gray: (its darkest seen wall against its lit top,
## its seen walls that face the sun under a thrown shadow against the same
## walls in sun, the brightest of them). A seen wall that faces the sun too
## little to read leaves 0 there; no wall seen at all reads 9.9 (and fails).
func _walls(realm: String, yaw: float) -> Vector2:
	var sunny: Image = await _shot(realm, yaw, false)
	var shaded: Image = await _shot(realm, yaw, true)
	var cam := _heist_cam()
	var at := _sun_at(realm)
	# Out of a tree, a camera cannot unproject; orthographic, its picture is
	# its basis scaled to the shot.
	var basis := cam.transform.basis
	var eye := cam.position
	var span := float(CELL * 4)
	var gray := func(image: Image, p: Vector3) -> float:
		var d := p - eye
		var px := Vector2(d.dot(basis.x), -d.dot(basis.y)) * (span / cam.size) + Vector2.ONE * span * 0.5
		var sum := 0.0
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				sum += image.get_pixel(int(px.x) + dx, int(px.y) + dy).get_luminance()
		return sum / 25.0
	var top: float = gray.call(sunny, Vector3(0, 4.0, 0))
	var back := cam.transform.basis.z
	var dark := INF
	var thrown := 0.0
	for side: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var n := side.rotated(Vector3.UP, deg_to_rad(yaw))
		# A wall seen square enough to read (not edge on).
		if n.dot(back) <= 0.25:
			continue
		var p := Vector3(0, 3.0, 0) + n
		dark = minf(dark, gray.call(sunny, p))
		# Facing the sun clearly: its own facing gives it no shade.
		if n.dot(-at) > 0.15:
			thrown = maxf(thrown, gray.call(shaded, p) / maxf(gray.call(sunny, p), 0.001))
	cam.free()
	if top <= 0.02 or dark == INF:
		return Vector2(9.9, 9.9)
	return Vector2(dark / top, thrown)


## The heist camera (WorldView: 50° down, turned 45°), framing a box round
## (0, 3, 0). Not in a tree: its basis and unproject are read from its own
## transform.
func _heist_cam() -> Camera3D:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 4.0
	cam.rotation_degrees = Vector3(-50, 45, 0)
	cam.position = Vector3(0, 3, 0) + cam.transform.basis.z * 20.0
	return cam


## Which way `realm`'s noon sun shines (its light's travel).
func _sun_at(realm: String) -> Vector3:
	var holder := Node3D.new()
	var look := WorldLook.new(holder)
	look.realm = realm
	look.set_hour(12)
	var at := -look.sun.transform.basis.z
	holder.free()
	return at


## The pale box in `realm`'s noon light, from the heist camera; `shaded`
## holds a broad slab up toward the sun, unseen, whose shadow covers the box.
func _shot(realm: String, yaw: float, shaded: bool) -> Image:
	var view := SubViewport.new()
	view.size = Vector2i(CELL * 4, CELL * 4)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var look := WorldLook.new(world)
	look.realm = realm
	look.set_hour(12)
	look.vignette.visible = false
	look.environment.fog_enabled = false
	var cam := _heist_cam()
	world.add_child(cam)
	cam.make_current()
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS[1])
	var mi := MeshInstance3D.new()
	mi.mesh = _box(Color(COLOURS[4]), Vector3(0, 3, 0))
	mi.material_override = mat
	mi.rotation_degrees.y = yaw
	mi.position = Vector3(0, 3, 0) - Vector3(0, 3, 0).rotated(Vector3.UP, deg_to_rad(yaw))
	world.add_child(mi)
	if shaded:
		var slab := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(5, 0.5, 5)
		slab.mesh = box
		var at := -look.sun.global_transform.basis.z
		slab.position = Vector3(0, 3, 0) - at * 4.0
		slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		slab.material_override = mat
		world.add_child(slab)
	if look.has_method("ease_ground"):
		look.call("ease_ground", world)
	for i in 8:
		await process_frame
	var image := view.get_texture().get_image()
	view.queue_free()
	await process_frame
	return image


## A box 2 m a side round `at`, in one vertex colour, its foot well below it.
func _box(colour: Color, at: Vector3) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = Vector3(2, 2, 2)
	var a := box.get_mesh_arrays()
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c := PackedColorArray()
	var custom := PackedFloat32Array()
	for i in verts.size():
		verts[i] += at
		c.append(colour)
		custom.append_array([0.0, -5.0, 0.0, 0.0])
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_CUSTOM0] = custom
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {},
		Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return mesh


## A ball 1 m across, in one vertex colour, its foot well below it.
func _ball(colour: Color) -> ArrayMesh:
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	var a := sphere.get_mesh_arrays()
	var count: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var c := PackedColorArray()
	var custom := PackedFloat32Array()
	for i in count:
		c.append(colour)
		custom.append_array([0.0, -5.0, 0.0, 0.0])
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_CUSTOM0] = custom
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {},
		Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return mesh


## A flat ground `span` tiles a side round the origin, one quad per tile, so
## the patches read its colour on every tile.
func _field(colour: Color, span: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	for x in span:
		for z in span:
			var o := Vector3(x - span / 2.0, 0, z - span / 2.0)
			for v: Vector3 in [o, o + Vector3(1, 0, 0), o + Vector3(1, 0, 1), o, o + Vector3(1, 0, 1), o + Vector3(0, 0, 1)]:
				st.set_normal(Vector3.UP)
				st.set_color(colour)
				st.set_custom(0, Color(0, -5, 0, 0))
				st.add_vertex(v)
	return st.commit()


## A thin square pole 1.6 m tall standing at `at`.
func _pole(at: Vector3) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = Vector3(0.08, 1.6, 0.08)
	var arrays := box.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i] += at + Vector3(0, 0.8, 0)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A colour as the design shows it on a top lit full on in `realm`'s light,
## the sun overhead: linear colour times (sun + sky) over PI, written as sRGB.
static func design_lit(colour: Color, realm: String) -> Color:
	var l: Array = DESIGN_LIGHT[realm]
	var light := Color(l[0]).srgb_to_linear() * (float(l[1]) / PI) + Color(l[2]).srgb_to_linear() * (float(l[3]) / PI)
	var c := colour.srgb_to_linear()
	return Color(c.r * light.r, c.g * light.g, c.b * light.b).clamp().linear_to_srgb()


## A flat square a tile wide, facing up, in one vertex colour; its foot well
## below it, so the kit's contact shade leaves it alone.
func _patch(colour: Color, at: Vector3) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var p := PackedVector3Array([at, at + Vector3(1, 0, 0), at + Vector3(1, 0, 1), at,
		at + Vector3(1, 0, 1), at + Vector3(0, 0, 1)])
	a[Mesh.ARRAY_VERTEX] = p
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var custom := PackedFloat32Array()
	for i in p.size():
		n.append(Vector3.UP)
		c.append(colour)
		custom.append_array([0.0, -5.0, 0.0, 0.0])
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_CUSTOM0] = custom
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {},
		Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return mesh


## M107's review: see FIGURE_MATCH.
func _figures() -> void:
	var worst := 0.0
	var lines: Array[String] = []
	# The last cases light the figure with the world's sky as well, in sun
	# and in full shade (M109 (2)): the lift raises the hemisphere's strength
	# with the sun, and a lifted figure must give that back too, or it blooms
	# past main's, its shade side most.
	for case: Vector2 in [Vector2(1.0, 0.0), Vector2(0.15, 0.0), Vector2(1.0, WorldLook.HEMI_STRENGTH),
			Vector2(0.0, WorldLook.HEMI_STRENGTH)]:
		var sun := case.x
		var sky := case.y
		var main_fig: Image = await _figure_shot(sun, 1.0, false, sky)
		var studio: Image = await _figure_shot(sun, 0.5, false, sky)
		var lifted: Image = await _figure_shot(sun * FIGURE_LIFT, 1.0 / FIGURE_LIFT, true, sky * FIGURE_LIFT,
				WorldLook.figure_sky_gain(_noon_hemi()[0], _noon_hemi()[1], FIGURE_LIFT))
		var base := _figure_gray(main_fig, main_fig)
		var off_studio := absf(_figure_gray(studio, main_fig) - base) / base
		var off_lifted := absf(_figure_gray(lifted, main_fig) - base) / base
		worst = maxf(worst, maxf(off_studio, off_lifted))
		lines.append("sun %.2f, sky %.2f: main %.3f, a studio figure under the gain off by %.3f, a lifted figure off by %.3f"
			% [sun, sky, base, off_studio, off_lifted])
	RenderingServer.global_shader_parameter_set("look_figure_gain", 1.0)
	RenderingServer.global_shader_parameter_set("look_figure_sky_gain", 1.0)
	for line in lines:
		print("  ", line)
	print("%s figures: only a flagged figure takes the gain, on its sun before the dusk boost" %
		("PASS" if worst <= FIGURE_MATCH else "FAIL"),
		" (worst off %.3f, at most %.2f)" % [worst, FIGURE_MATCH])


## A creature under a white sun of `sun` strength, seen from the heist
## camera, the figures' gain at `gain` (the sky's share at `sky_gain`, or
## `gain` when that is below 0), flagged or not. With `sky` above 0 the
## world's hemisphere (look_hemi.gdshader, the Heart's noon colours) lights
## it at that strength, as WorldLook's does; at 0 there is no sky light.
func _figure_shot(sun: float, gain: float, flagged: bool, sky := 0.0, sky_gain := -1.0) -> Image:
	RenderingServer.global_shader_parameter_set("look_figure_gain", gain)
	RenderingServer.global_shader_parameter_set("look_figure_sky_gain", gain if sky_gain < 0.0 else sky_gain)
	var view := SubViewport.new()
	view.size = Vector2i(CELL * 4, CELL * 4)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color.BLACK
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.BLACK
	env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	if sky > 0.0:
		var hemi := Sky.new()
		var hm := ShaderMaterial.new()
		hm.shader = load("res://world/look_hemi.gdshader")
		var colours: Array = _noon_hemi()
		hm.set_shader_parameter("above", colours[0])
		hm.set_shader_parameter("below", colours[1])
		hm.set_shader_parameter("strength", sky)
		hemi.sky_material = hm
		hemi.radiance_size = Sky.RADIANCE_SIZE_32
		env.environment.sky = hemi
		env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.environment.ambient_light_sky_contribution = 1.0
	world.add_child(env)
	var light := DirectionalLight3D.new()
	light.light_energy = sun
	light.shadow_enabled = false
	light.rotation_degrees = Vector3(-58, 30, 0)
	world.add_child(light)
	var cam := _heist_cam()
	cam.size = 2.0
	cam.position = Vector3(0, 0.6, 0) + cam.transform.basis.z * 20.0
	world.add_child(cam)
	cam.make_current()
	var fig := CreatureModel.make(&"archivist")
	world.add_child(fig)
	if flagged:
		for n: Node in fig.find_children("*", "GeometryInstance3D", true, false):
			(n as GeometryInstance3D).set_instance_shader_parameter("look_lifted", 1.0)
	for i in 8:
		await process_frame
	var image := view.get_texture().get_image()
	view.queue_free()
	await process_frame
	return image


## The Heart's noon hemisphere (above, below), as WorldLook hands its sky.
static func _noon_hemi() -> Array[Color]:
	return RealmPalette.hemisphere_at(12, "heart")


## The mean gray of `image` over the pixels where `mask` shows the figure.
static func _figure_gray(image: Image, mask: Image) -> float:
	var total := 0.0
	var count := 0
	for y in mask.get_height():
		for x in mask.get_width():
			if mask.get_pixel(x, y).get_luminance() > 0.02:
				total += image.get_pixel(x, y).get_luminance()
				count += 1
	return total / maxf(1.0, count)
