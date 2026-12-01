class_name WorldLook
extends RefCounted
## How a realm looks around its grid (§21.1: "Picture-book dioramas floating in
## a violet sky"; §21.2's skies; §21.4's realms): the light, the sky by the
## realm and the hour, the fog that sinks the rock into the sky, the
## vignette, and the floating island the grid stands on with its scatter,
## roots, waterfalls and clouds. `WorldView` asks for these and draws the
## simulation's pieces on top.

## FULL for the heist and the home realm; LIGHT where a screen's own pieces
## need the room (the realm view, curation, the universe's close-up): fewer,
## larger grass tufts, fewer flowers and rocks, a coarser meadow and rim,
## and no fireflies or pools of light beyond the realm's signature.
enum Detail { FULL, LIGHT }

static var _sky: Shader = load("res://world/sky.gdshader")
static var _toon: Shader = load("res://world/toon.gdshader")
static var _ground: Shader = load("res://world/look_ground.gdshader")
static var _fall: Shader = load("res://world/look_fall.gdshader")
static var _mist: Shader = load("res://world/look_mist.gdshader")
static var _cloud: Shader = load("res://world/look_cloud.gdshader")
static var _hemi: Shader = load("res://world/look_hemi.gdshader")
static var _glow: Shader = load("res://world/look_glow.gdshader")
static var _bird: Shader = load("res://world/look_bird.gdshader")
static var _streak: Shader = load("res://world/look_streak.gdshader")
static var _vignette: Shader = load("res://world/look_vignette.gdshader")
static var _spark: Shader = load("res://world/look_spark.gdshader")

var environment: Environment
var sun: DirectionalLight3D
## The realm type the look is drawn for (§21.4), and the hour (§21.2).
var realm := "heart"
var hour := 12
## How much the island draws (§21.3's budgets): set before `island`.
var detail := Detail.FULL
var vignette: ColorRect
## The sky's gradient (sky.gdshader), drawn behind the world.
var sky_material: ShaderMaterial
## The ambient's hemisphere (look_hemi.gdshader).
var hemi_material: ShaderMaterial
var _mists: Array[ShaderMaterial] = []
var _clouds: ShaderMaterial
## What shows only after dark: its share by the hour.
var _night: Array[ShaderMaterial] = []
var _night_glows: Array[ShaderMaterial] = []
## The haze under the world: where it starts and how strong (haze_under).
var _haze := Vector2(0.6, 0.0)
## The island's own standing scatter (trees, rocks, bushes) as footprints on
## the ground, xz centre and radius, for the contact patches.
var _standing: Array[Vector3] = []


## One warm sun with its shadow, a sky by the hour, ambient light from the
## sky so shade is violet, not black, fog and a vignette; added to `world`.
func _init(world: Node3D) -> void:
	environment = Environment.new()
	# The sky is a gradient over the whole screen, at the far plane.
	environment.background_mode = Environment.BG_COLOR
	sky_material = ShaderMaterial.new()
	sky_material.shader = _sky
	# First of everything: drawn without depth, it is sorted with the see-through
	# pieces and would otherwise cover clouds and mist sorted before it.
	sky_material.render_priority = Material.RENDER_PRIORITY_MIN
	var sky_quad := MeshInstance3D.new()
	sky_quad.mesh = _quad()
	sky_quad.material_override = sky_material
	sky_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sky_quad.custom_aabb = AABB(Vector3(-1e5, -1e5, -1e5), Vector3(2e5, 2e5, 2e5))
	world.add_child(sky_quad)
	# The ambient comes from a hemisphere: the realm's sky above, its ground
	# below (look_hemi.gdshader), seen by the light but never drawn.
	var hemi := Sky.new()
	hemi_material = ShaderMaterial.new()
	hemi_material.shader = _hemi
	hemi.sky_material = hemi_material
	hemi.radiance_size = Sky.RADIANCE_SIZE_32
	environment.sky = hemi
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_sky_contribution = 1.0
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	# The rock sinks into the sky below the island (the diorama's `Fog`, :490).
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	environment.fog_density = 0.0
	environment.fog_height = -4.0
	environment.fog_height_density = 0.03
	environment.fog_sky_affect = 0.0
	var env_node := WorldEnvironment.new()
	env_node.environment = environment
	world.add_child(env_node)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	# Four splits, not one orthogonal map: over a 120 m reach one map's
	# texels grow too coarse for a figure's shadow (3D1-LL1-shadows). The
	# distance is measured from the camera, and the heist camera stands
	# about 75 m from what it looks at, so it must reach past that and
	# over the island; 48 left the whole heist without a shadow. Soft
	# enough that pieces sit on the ground (§21.1's "toy-like").
	sun.directional_shadow_max_distance = 120.0
	# Faded only past the farthest heist ground (about 109 m at the widest zoom).
	sun.directional_shadow_fade_start = 0.93
	sun.shadow_blur = 1.6
	# Enough bias that a round canopy under a low sun or the moon keeps no
	# speckled self-shadow.
	sun.shadow_bias = 0.08
	sun.shadow_normal_bias = 2.2
	world.add_child(sun)
	var layer := CanvasLayer.new()
	layer.layer = -1
	vignette = ColorRect.new()
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vm := ShaderMaterial.new()
	vm.shader = _vignette
	vignette.material = vm
	layer.add_child(vignette)
	world.add_child(layer)
	set_hour(Time.get_datetime_dict_from_system()["hour"])


## §21.2: the sky follows the player's local time, and the light with it: a
## warm sun by day, a low amber one at dusk, a cool moon at night, when
## lanterns and glows carry the realm. The realm's own sky and light
## (§21.4) are crossed with the hour's.
func set_hour(new_hour: int) -> void:
	hour = new_hour
	var sky := RealmPalette.realm_sky_at(hour, realm)
	var m := sky_material
	m.set_shader_parameter("top", sky[0])
	m.set_shader_parameter("middle", sky[1])
	m.set_shader_parameter("bottom", sky[2])
	var glow := sky[3]
	glow.a = 0.4
	m.set_shader_parameter("glow", glow)
	var dark := sky[0].get_luminance() < 0.2
	m.set_shader_parameter("stars", 0.9 if dark or realm == "crystalline" else 0.0)
	# A moon over the night realms (§21.2's night sky), low and soft.
	m.set_shader_parameter("moon", 1.0 if RealmPalette.hour_key(hour) == "night" or realm == "lanternvale" else 0.0)
	var light: Array = RealmPalette.light_at(hour, realm)
	sun.light_color = light[0]
	sun.light_energy = light[1]
	environment.ambient_light_color = light[2]
	environment.ambient_light_energy = light[3]
	var hemi := RealmPalette.hemisphere_at(hour, realm)
	hemi_material.set_shader_parameter("above", hemi[0])
	hemi_material.set_shader_parameter("below", hemi[1])
	var at := RealmPalette.sun_from(hour, realm)
	# The light comes from the camera's left (the default heist and island
	# views look along yaw 45°), never from behind its shoulder, where the
	# shadows hide behind their own casters (3D1-LL1-shadows).
	at.x = -absf(at.x)
	sun.basis = Basis.looking_at(-at, Vector3.UP if absf(at.y) < 0.99 else Vector3.FORWARD)
	# The fog takes the sky's middle, lifted toward its horizon.
	environment.fog_light_color = sky[1].lerp(sky[2], 0.45)
	environment.fog_light_energy = 1.0
	for mist: ShaderMaterial in _mists:
		mist.set_shader_parameter("colour", sky[2].lerp(Color.WHITE, 0.55))
	var after_dark: float = {"day": 0.0, "dusk": 0.6, "night": 1.0}[RealmPalette.hour_key(hour)]
	for n: ShaderMaterial in _night:
		n.set_shader_parameter("appear", after_dark)
	for n: ShaderMaterial in _night_glows:
		n.set_shader_parameter("strength", 0.3 * after_dark)
	if _clouds != null:
		var lit: Color = light[0]
		_clouds.set_shader_parameter("top", Color.WHITE.lerp(lit, 0.25).lerp(sky[2], 0.12))
		_clouds.set_shader_parameter("under", sky[1].lerp(sky[2], 0.55).lerp(Color.WHITE, 0.3))
	var vm := vignette.material as ShaderMaterial
	var edge := sky[0].darkened(0.55)
	edge.a = 0.42
	vm.set_shader_parameter("edge", edge)
	_apply_haze(sky)


## A haze over the lower part of the world (look_vignette.gdshader), from
## `from` of the frame's height (0 its top) to its foot at `strength`, in the
## sky's low colour: for a screen whose sheet or hub controls cover the lower
## screen, so the world fades into them instead of being cut. 0 removes it.
func haze_under(from: float, strength: float) -> void:
	_haze = Vector2(from, strength)
	_apply_haze(RealmPalette.realm_sky_at(hour, realm))


func _apply_haze(sky: Array[Color]) -> void:
	var vm := vignette.material as ShaderMaterial
	var c := sky[2].lerp(sky[1], 0.5)
	c.a = _haze.y
	vm.set_shader_parameter("haze", c)
	vm.set_shader_parameter("haze_from", _haze.x)


## The floating rock round a grid of `grid` tiles, its scatter and the sky's
## dressing, added to `statics`. `type` is §21.4's realm; without it the
## palette names it.
func island(statics: Node3D, grid: Vector2i, seed_from: int, colours: Dictionary, type := "") -> void:
	var builder := IslandBuilder.new(grid, seed_from, colours, type)
	builder.light = detail == Detail.LIGHT
	realm = builder.kind
	_mists.clear()
	_night.clear()
	_night_glows.clear()
	var paint_scale := 4.2
	var meadow := _decorated(_painted(LookPaint.grass(), paint_scale))
	meadow.set_shader_parameter("grid_blend", IslandBuilder.GRID_BLEND)
	meadow.set_shader_parameter("brush", 1.0)
	_add(statics, "Meadow", _piece(builder.meadow(), meadow, false))
	_add(statics, "Cliffs", _piece(builder.cliffs(), _painted(LookPaint.rock(), 0.0), true))
	var roots := builder.roots()
	_add(statics, "Roots", _piece(roots[0], _painted(LookPaint.rock(), 0.0, 0.5), true))
	var vines := _painted(null, 0.0)
	vines.set_shader_parameter("sway", 0.18)
	vines.set_shader_parameter("sway_by_uv", true)
	_add(statics, "Vines", _piece(roots[1], vines, false))
	_standing.clear()
	for part: Array in builder.scatter():
		_add(statics, "Scatter", _scatter_part(part))
		_keep_standing(part)
	var mist_at: Array[Transform3D] = []
	var mist_alpha: Array[float] = []
	var falls := builder.waterfalls()
	if falls[0] != null:
		var fm := ShaderMaterial.new()
		fm.shader = _fall
		var pm := ShaderMaterial.new()
		pm.shader = load("res://world/water.gdshader")
		if realm == "emberreach":
			# Lava falls off Emberreach's rim (§21.4: "Lava glows brighter").
			fm.set_shader_parameter("water", Color("#FF6A1C"))
			fm.set_shader_parameter("foam", Color("#FFD27A"))
			fm.set_shader_parameter("speed", 0.6)
			pm.set_shader_parameter("deep", Color("#C8401E"))
			pm.set_shader_parameter("foam", Color("#FFC24A"))
			pm.set_shader_parameter("glowing", 0.8)
		_add(statics, "Falls", _piece(falls[0], fm, false))
		_add(statics, "Pools", _piece(falls[1], pm, false))
		var stones: Array[Transform3D] = falls[3]
		var grey: Array[Color] = []
		for i in stones.size():
			grey.append((colours["stone"] as Color).darkened(0.1 + 0.15 * (i % 2)))
		_add(statics, "PoolStones", _scatter(IslandBuilder.ico_mesh(), stones, grey, 0.0, 0.0))
		for foot: Vector3 in falls[2]:
			for j in 3 if realm != "emberreach" else 0:
				mist_at.append(Transform3D(Basis().scaled(Vector3(2.4 + j, (2.4 + j) * 0.6, 1.0)),
					foot + Vector3((j - 1) * 0.5, j * 0.3, 0)))
				mist_alpha.append(1.0)
	var dressing := builder.sky_dressing()
	# The islets lie in the far shadow split, where a cast shadow is coarse
	# and black against the sky: they take none (3D1-LL1-shadows).
	_add(statics, "Islets", _piece(dressing[0], _painted(LookPaint.rock(), 0.0, 0.6), false))
	_add(statics, "Clouds", _clouds_of(dressing[1], seed_from))
	# The cloud sea under the island: soft, wide and slow.
	var r := builder.radius()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from
	for i in 6:
		var a := rng.randf() * TAU
		var d := r * (0.5 + rng.randf() * 0.7)
		var w := 9.0 + rng.randf() * 5.0
		mist_at.append(Transform3D(Basis().scaled(Vector3(w, w * 0.3, 1.0)),
			Vector3(cos(a) * d, -6.5 - rng.randf() * 3.0, sin(a) * d)))
		mist_alpha.append(0.45)
	_add(statics, "Mists", _mists_of(mist_at, mist_alpha))
	set_hour(hour)
	# The view adds its buildings, trees and props after the island: the
	# patches under them are laid once it has.
	_patches_of.call_deferred(statics)


## One kind of the builder's scatter, drawn as its tag asks (IslandBuilder.
## signature): a rise for sparks, pools of light, the flock, butterflies,
## wind streaks, sparkles, or what shows only after dark.
func _scatter_part(part: Array) -> MultiMeshInstance3D:
	var tag: Variant = part[5] if part.size() > 5 else null
	if tag is String and tag == "streak":
		return _streaks_of(part[1])
	if tag is float or (tag is String and (tag == "night" or tag == "spark")):
		return _sparks_of(part, tag)
	var mi := _scatter(part[0], part[1], part[2], part[3], part[4])
	var m := mi.material_override as ShaderMaterial
	if tag is String:
		match tag:
			"twinkle":
				m.set_shader_parameter("twinkle", 0.8)
			"glow", "night glow":
				var gm := ShaderMaterial.new()
				gm.shader = _glow
				gm.set_shader_parameter("strength", 0.42)
				mi.material_override = gm
				if tag == "night glow":
					_night_glows.append(gm)
			"bird", "butterfly":
				var bm := ShaderMaterial.new()
				bm.shader = _bird
				if tag == "butterfly":
					bm.set_shader_parameter("coloured", true)
					bm.set_shader_parameter("beat", 16.0)
					bm.set_shader_parameter("turn", 0.03)
					bm.set_shader_parameter("wander", 0.8)
				mi.material_override = bm
				# The flock wheels round the island in the shader, beyond its placed box.
				mi.custom_aabb = AABB(Vector3(-30, -10, -30), Vector3(60, 20, 60))
	return mi


## Specks of light (look_spark.gdshader): a firefly shown after dark ("night"),
## a drifting fly ("spark"), or a mote or spark rising `tag` metres.
func _sparks_of(part: Array, tag: Variant) -> MultiMeshInstance3D:
	var mi := _scatter(_quad(), part[1], part[2], 0.0, 0.0)
	var m := ShaderMaterial.new()
	m.shader = _spark
	m.set_shader_parameter("drift", part[4])
	if tag is float:
		m.set_shader_parameter("rise", tag)
		# Motes and sparks show by day too: fainter and finer than fireflies.
		m.set_shader_parameter("min_px", 7.0)
		m.set_shader_parameter("strength", 0.5)
	elif tag == "night":
		_night.append(m)
	mi.material_override = m
	# They wander and rise beyond their placed box.
	mi.custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 15, 60))
	return mi


## The clouds: painted sprites facing the camera (look_cloud.gdshader), one
## MultiMesh; each transform's scale is a cloud's width (x) and height (y).
func _clouds_of(at: Array[Transform3D], seed_from: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	# Colours on as well: the Compatibility renderer misreads an instance's
	# data with custom data and no colours.
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _quad()
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_color(i, Color.WHITE)
		var shape := float(posmod(seed_from + i * 7919, 1000)) / 37.0
		mm.set_instance_custom_data(i, Color(0, 0, 0, shape))
	_clouds = ShaderMaterial.new()
	_clouds.shader = _cloud
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _clouds
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Clouds drift a little beyond their placed box.
	mi.custom_aabb = AABB(Vector3(-40, -20, -40), Vector3(80, 40, 80))
	return mi


## Wind streaks: long thin dashes facing the camera, one MultiMesh; each
## transform's scale gives a streak's length (x) and thickness (y).
static func _streaks_of(at: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _quad()
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var m := ShaderMaterial.new()
	m.shader = _streak
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The material for the grid's ground (T3's flagstones): the toon ramp with
## the meadow's painted texture laid lightly over it, so the grid and the
## island read as one painted ground.
func ground_material() -> ShaderMaterial:
	var m := _decorated(_painted(LookPaint.grass(), 4.2, 0.55))
	# Lighter on the grid, where the simulation's tiles must still read.
	m.set_shader_parameter("deco_strength", 0.4)
	return m


## `m` with the realm's own marks laid over it (LookPaint.deco).
func _decorated(m: ShaderMaterial) -> ShaderMaterial:
	var d := LookPaint.deco(realm)
	if d != null:
		m.set_shader_parameter("deco", d)
		m.set_shader_parameter("deco_scale", 8.0)
		m.set_shader_parameter("deco_glow", 1.0 if realm == "lanternvale" else 0.0)
	return m


## `node` added under `parent` as `label` (numbered when repeated), so a
## budget count can name the look's parts.
static func _add(parent: Node, label: String, node: Node) -> void:
	node.name = label
	parent.add_child(node, true)


static func _piece(mesh: Mesh, mat: Material, shadows: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows \
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The painted ground material: `paint` laid at `scale` metres a tile, or by
## the mesh's UV when `scale` is 0; no paint when null.
static func _painted(paint: Texture2D, scale: float, strength := 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _ground
	if paint != null:
		m.set_shader_parameter("paint", paint)
		m.set_shader_parameter("paint_strength", strength)
	else:
		m.set_shader_parameter("paint_strength", 0.0)
	m.set_shader_parameter("world_scale", scale)
	return m


## One kind of scatter as a MultiMesh: one draw call however many there are.
static func _scatter(mesh: Mesh, at: Array[Transform3D], colours: Array[Color], sway: float,
		drift: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_color(i, colours[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := _painted(null, 0.0)
	m.set_shader_parameter("sway", sway)
	m.set_shader_parameter("drift", drift)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## The mist at the waterfalls' feet and the cloud sea: soft puffs facing
## the camera, one MultiMesh; `alpha` is each one's share of the opacity.
func _mists_of(at: Array[Transform3D], alpha: Array[float]) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _quad()
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		var w := at[i].basis.x.length()
		mm.set_instance_color(i, Color(at[i].basis.y.length() / w, 0, 0, alpha[i]))
		mm.set_instance_custom_data(i, Color(0, 0, at[i].origin.z, w))
	var m := ShaderMaterial.new()
	m.shader = _mist
	m.set_shader_parameter("opacity", 0.34)
	m.set_shader_parameter("drift", 0.8)
	_mists.append(m)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## A unit quad facing +Z, centred, with its UV: the sky's and the mists'.
static func _quad() -> ArrayMesh:
	var m := LookMesh.new()
	var a := Vector3(-0.5, -0.5, 0)
	var b := Vector3(0.5, -0.5, 0)
	var c := Vector3(0.5, 0.5, 0)
	var d := Vector3(-0.5, 0.5, 0)
	m.tri(a, b, c, Color.WHITE, Vector3.BACK, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0))
	m.tri(a, c, d, Color.WHITE, Vector3.BACK, Vector2(0, 1), Vector2(1, 0), Vector2(0, 0))
	return m.mesh()


## The soft dark patch where each thing meets the ground (§ the bar's
## "grounding": a soft dark patch under every object). One MultiMesh of soft
## violet discs mixed over the ground, so one draw call however many:
## under the island's standing scatter, and under every tile where the
## view's buildings, trees and props stand on the ground.
const PATCH_NAME := "Patches"
const PATCH_TINT := Color(0.09, 0.07, 0.18, 0.55)
const _GROUND_PIECES := ["Meadow"]
const _ISLAND_PIECES := ["Cliffs", "Roots", "Vines", "Scatter", "Falls", "Pools", "PoolStones", "Islets", "Clouds",
	"Mists"]


func _keep_standing(part: Array) -> void:
	var tag: Variant = part[5] if part.size() > 5 else null
	if tag != null and not (tag is String and tag == "twinkle"):
		return
	var mesh := part[0] as Mesh
	if mesh == null:
		return
	var box := mesh.get_aabb()
	for t: Transform3D in part[1]:
		var tall := (t.basis * Vector3(0, box.size.y, 0)).length()
		# Grass tufts and flowers along the rim stay bare: a patch under each
		# drew a dark ring round the island.
		if tall < 0.9:
			continue
		var wide := maxf((t.basis * Vector3(box.size.x, 0, 0)).length(), (t.basis * Vector3(0, 0, box.size.z)).length())
		var foot := t * Vector3(box.get_center().x, box.position.y, box.get_center().z)
		_standing.append(Vector3(foot.x, foot.y, foot.z))
		_standing.append(Vector3(wide * 0.5, tall, 0))


## Lays the patches over `statics` once the view has filled it.
func _patches_of(statics: Node3D) -> void:
	if not is_instance_valid(statics):
		return
	var old := statics.get_node_or_null(PATCH_NAME)
	if old != null:
		old.free()
	var at: Array[Transform3D] = []
	var alpha: Array[float] = []
	for i in range(0, _standing.size(), 2):
		var foot := _standing[i]
		var r := _standing[i + 1].x * 1.5 + 0.2
		at.append(Transform3D(Basis().scaled(Vector3(r * 2.0, 1, r * 2.0)), foot + Vector3(0, 0.04, 0)))
		alpha.append(clampf(_standing[i + 1].y / 1.5, 0.45, 1.0))
	for spot: Vector4 in tile_patches(statics):
		var tall := spot.w
		var w := 1.25 + 0.35 * clampf(tall / 3.0, 0.0, 1.0)
		at.append(Transform3D(Basis().scaled(Vector3(w, 1, w)), Vector3(spot.x, spot.y + 0.035, spot.z)))
		alpha.append(clampf(tall / 2.0, 0.5, 1.0))
	if at.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
		var c := PATCH_TINT
		c.a *= alpha[i]
		mm.set_instance_color(i, c)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = _patch
	mi.material_override = m
	_add(statics, PATCH_NAME, mi)


## Where the view's standing pieces meet the ground, a tile at a time:
## (x, ground height, z, how tall what stands there is). A tile counts when
## something reaches half a metre over its ground and starts at it, so a
## canopy over a tile it does not stand on gets none.
static func tile_patches(statics: Node3D) -> Array[Vector4]:
	var ground := {}
	var low := {}
	var high := {}
	for node: Node in statics.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible or str(mi.name) in _ISLAND_PIECES:
			continue
		var kind := _kind_of(mi)
		if kind == "":
			continue
		for s in mi.mesh.get_surface_count():
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for v0: Vector3 in verts:
				var v := mi.transform * v0
				var key := Vector2i(floori(v.x), floori(v.z))
				if kind == "ground":
					ground[key] = maxf(ground.get(key, -INF), v.y)
				else:
					low[key] = minf(low.get(key, INF), v.y)
					high[key] = maxf(high.get(key, -INF), v.y)
	var out: Array[Vector4] = []
	for key: Vector2i in high:
		var g: float = ground.get(key, low[key])
		var tall: float = high[key] - g
		if tall > 0.5 and low[key] < g + 0.6:
			out.append(Vector4(key.x + 0.5, g, key.y + 0.5, tall))
	return out


## "ground" for what the patches lie on, "stand" for what they lie under,
## "" for neither (water, see-through pieces, the island's own pieces).
static func _kind_of(mi: MeshInstance3D) -> String:
	if str(mi.name) in _GROUND_PIECES:
		return "ground"
	var m := mi.material_override as ShaderMaterial
	if m == null or m.shader == null:
		return ""
	var path := m.shader.resource_path
	if path.contains("ground"):
		return "ground"
	if path.contains("toon") and not path.contains("clear"):
		return "stand"
	return ""


static var _patch: Shader = _patch_shader()


static func _patch_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A soft disc of the shadow's colour laid over the ground: densest at the
// middle, gone at the rim. (Multiplied blending draws nothing under the
// Compatibility renderer, so the disc is mixed in by its alpha.)
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float a = (1.0 - smoothstep(0.15, 1.0, r));
	a *= a;
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * a;
}
"""
	return sh
