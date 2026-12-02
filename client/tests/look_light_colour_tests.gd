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
## writes the frame to $SHOT. Needs a real renderer: under --headless it
## prints SKIP.

## Design colours from the realms' palettes: a meadow, a roof, a stone, a
## violet, a pale wall (sRGB, as the palettes write them).
const COLOURS := ["#6A8F4A", "#C0603A", "#8A7F74", "#5A4A8C", "#E8DCC4"]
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


func _initialize() -> void:
	_go()


func _go() -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP colour: needs a real renderer (tools/render/shoot.sh)")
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
		lines.append("%s at noon: a lit top shows %.2f of its brightness in the design (meadow #%s, design #%s; a channel off by up to %d)"
			% [realm, ratio, meadow.to_html(false).to_upper(), design_lit(Color(COLOURS[0]), realm).to_html(false).to_upper(), int(hue)])
		view.queue_free()
		await process_frame
	for line in lines:
		print("  ", line)
	print("%s noon: every realm's lit top within %.2f of its design brightness (worst %.2f)"
		% ["PASS" if worst <= NOON_TOLERANCE else "FAIL", NOON_TOLERANCE, worst])
	print("%s noon hue: every lit top's channels within %d of the design's (worst %d)"
		% ["PASS" if worst_hue <= NOON_HUE_TOLERANCE else "FAIL", int(NOON_HUE_TOLERANCE), int(worst_hue)])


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
