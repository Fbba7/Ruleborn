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

## Seen from above, how far round to the left of the default camera's back
## the sun stands (set_hour).
const SUN_ROUND := 70.0
## How much each realm's light is lifted, sun and sky fill alike, so a top
## lit full on at noon shows the colour the design shows it in (3D1-LL1-light,
## the colour error). The colours were never read as linear on this renderer
## (its light is summed in display space, and a white sun at 1 shows a vertex
## colour as written); the realms' suns and fills were set low, and every lit
## top stood at three quarters of the design's brightness, so the world read
## dim and muddy. Measured by client/tests/look_light_colour_tests.gd.
const HEMI_STRENGTH := 0.4
## How far each realm's noon sun goes toward its own colour (1 unless named).
## The Heart's own pink sun greyed its green meadow against main (M101), so
## the Heart keeps RealmPalette's sun.
const SUN_OWN := {"heart": 0.0}
## Each realm's lift brings its noon to the design's (the colour test's NOON,
## within a tenth). The ground takes it back (GROUND_EASE) and the kit's
## pieces a little of it (KIT_EASE), so the meadows keep main's colour and
## the walls do not wash out.
const LIFT := {"heart": 1.72, "skyfield": 1.72, "crystalline": 1.85, "tidehold": 1.61,
	"emberreach": 2.11, "verdant": 1.43, "lanternvale": 2.39}
## How much of the lift the meadow and the kit's ground give back: their
## light_gain is lift^-GROUND_EASE. Lifted as the kit's tops are, the open
## ground washed out to a pale flat sheet and lost its props (the round 5
## blind pick, Skyfield at noon); at 1.0 it still read paler than main. Once
## the ease took back the sky's real upward light (sky_up) and eased the rim
## too (M101), 1.5 matches main's meadow in saturation and brightness in
## heist_play and realm_home; 1.7 grayed it, 1.4 paled it.
const GROUND_EASE := 1.5
## How much of the lift the kit's pieces give back on their sunlit faces
## (their light_gain is lift^-KIT_EASE; a face turned from the sun keeps its
## fill and bounce, so the dark side stays as M101 asked). At the whole lift
## the realm view's pale barn and house went near white and read pastel and
## washed out beside main's (M101, the blind pick of realm_home); at 0.3
## the Heart's roofs still stood a fifth brighter than main's and sheened
## pink in heist_close, and 0.85 brings them back to main's (M107).
const KIT_EASE := 0.85
## The crew's and the guards' share of the lift, sun and sky alike, as
## lift^-FIGURE_EASE (the global look_figure_gain, creature_look.gdshaderinc):
## at the whole lift the Heart's noon bloomed their lit sides white (M107).
## Only a figure standing in this look's world takes it: the look marks each
## of its drawn pieces (the instance flag look_lifted), so a portrait or a
## bust drawn in its own viewport keeps its full light (the M107 review).
const FIGURE_EASE := 1.0
## The sculpted world models' share of the lift (the vault, the kit's props,
## the buildings: world_model.gdshader), through their sun tints. Their paint
## carries its own form light, painted and judged under main's sun, so they
## give the whole lift back to the sun, as the figures do.
const MODEL_EASE := 1.0
## The world models' uniforms that carry the sun into their light().
const MODEL_TINTS := ["shadow_tint", "lit_tint", "rim_colour"]
## The sky's share goes through the figures' AO (the global
## look_figure_sky_gain), and it is not the sun's: this renderer reads the
## hemisphere's colour as sRGB and clips it at 1 before it lights anything,
## so its light grows with the strength's square and more, not in step with
## it. Taken back as lift^-FIGURE_EASE, as the sun is, the Heart's noon sky
## still lit a figure's shade side 1.8 times main's: the white bloom in
## heist_close (M109 (2)). figure_sky_gain() gives back what the sky truly
## gained, read the renderer's way at SKY_STEPS heights from below to above.
const SKY_STEPS := 5
## The toon light's rim takes lift^-RIM_EASE (the global look_rim_gain,
## toon_light.gdshaderinc), or the piece's own light_gain where that is
## less: scaled by the kit's share alone under the whole lift, it read about
## 1.5 times main's and sheened the Heart's roofs pink in heist_close (M107).
const RIM_EASE := 1.0
const LIFT_BY_HOUR := {"day": 1.0, "dusk": 0.7, "night": 0.2}
## Dawn keeps less of the lift than dusk: lifted as dusk is, its pale sun
## greyed Verdant, Crystalline and Tidehold at 7 in the blind pick.
const DAWN_LIFT := 0.45
## How far dawn's sun goes toward DAWN_SUN from the realm's dusk sun.
const DAWN_SUN_SHARE := 0.35
## Dawn's sky (top, middle, horizon, glow) and its light, blended over the
## realm's dusk.
const DAWN_SKY: Array[Color] = [Color("#86AEE6"), Color("#F4C6D8"), Color("#FFF0D6"), Color("#FFE6C4")]
const DAWN_SUN := Color("#FFE0CE")
## How many entries the list of marks holds before it drops its dead ones.
const MARKS_SLACK := 64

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
## The fill the toon light was last handed, and by which look. The global is
## the project's, and the universe map draws with the same toon light: only a
## look whose world is drawn hands its fill on, and it hands back the declared
## one (no floor) when that world leaves, so a stand-in look (UniverseClose's)
## or a closed screen's never floors the map's shadows with its realm's sky.
static var published_fill := Vector3.ONE
## The shaders' own colours, read once from their code (shader_colour).
static var _shader_colours := {}
static var _fill_from := 0
## The ground's share of the lift and the sky on an upward face, as the drawn
## look last handed them, for the see-through marks on the ground (ease_mark).
static var published_gain := 1.0
static var published_sky_up := Vector3(-1.0, -1.0, -1.0)
## The figures' share of the lift now handed out (FIGURE_EASE; 1 while no
## lifted world is drawn).
static var published_figure_gain := 1.0
## The figures' share of the lifted sky now handed out (figure_sky_gain; 1
## while no lifted world is drawn).
static var published_figure_sky_gain := 1.0
## The rim's share of the lift now handed out (RIM_EASE; 1 while no lifted
## world is drawn).
static var published_rim_gain := 1.0
static var _marks: Array[WeakRef] = []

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
## The sky's fill on an upward face, linear and times its energy: handed to
## the toon light (the global look_fill), which cannot read the ambient, so a
## sun's cast shadow never takes a face below a set share of the sun and sky
## it gets (3D1-LL1-shadows).
var fill := Vector3.ONE
## The sky's light on an upward face (set_hour), linear: the share of it an
## eased ground gives back (toon_light's sky_up).
var sky_on_ground := Vector3.ZERO
## The figures' share of this look's lifted sky (figure_sky_gain).
var _figure_sky := 1.0
var _world: Node3D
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
## The statics' grounding patches (LookShadowPatches), told where the sun is.
var _patches: LookShadowPatches
var _cards: LookLightCards
## Every island this look has built (StagePlan's outer isles share the
## view's look), so each one's cards and ground follow the hour.
var _isles: Array[Node3D] = []


## One warm sun with its shadow, a sky by the hour, ambient light from the
## sky so shade is violet, not black, fog and a vignette; added to `world`.
func _init(world: Node3D) -> void:
	_world = world
	world.tree_entered.connect(_hand_fill)
	world.tree_exiting.connect(_take_back_fill)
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
	sun.shadow_blur = 2.4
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
	var sky: Array[Color] = RealmPalette.realm_sky_at(hour, realm).duplicate()
	var key := RealmPalette.hour_key(hour)
	# Dawn is the morning's twilight, not dusk's again (3D1-LL1-light): the
	# palette keys both as "dusk", so dawn is set apart here, fresher and
	# paler, with a cool blue overhead and a pale rose-gold light, where dusk
	# keeps its deep amber.
	var dawn := key == "dusk" and hour < 12
	if dawn:
		sky[0] = sky[0].lerp(DAWN_SKY[0], 0.45)
		sky[1] = sky[1].lerp(DAWN_SKY[1], 0.4)
		sky[2] = sky[2].lerp(DAWN_SKY[2], 0.5)
		sky[3] = sky[3].lerp(DAWN_SKY[3], 0.5)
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
	# The lift is the noon light's; dusk keeps less of it and night little,
	# so night still reads as night.
	var lift := lift_at(hour, realm)
	# By day the sun keeps the realm's own colour, as the design lights it
	# (RealmPalette washes it toward white, and Emberreach's amber noon
	# showed its meadow olive, not gold).
	var own := Color(RealmPalette.TYPES.get(realm, RealmPalette.TYPES["heart"])["light"])
	sun.light_color = (light[0] as Color).lerp(own, float(SUN_OWN.get(realm, 1.0)) if key == "day" else 0.0)
	if dawn:
		sun.light_color = sun.light_color.lerp(DAWN_SUN, DAWN_SUN_SHARE)
	sun.light_energy = light[1] * lift
	environment.ambient_light_color = light[2]
	environment.ambient_light_energy = light[3]
	var hemi := RealmPalette.hemisphere_at(hour, realm)
	if dawn:
		hemi[0] = (hemi[0] as Color).lerp(DAWN_SKY[0].lightened(0.4), 0.3)
	hemi_material.set_shader_parameter("above", hemi[0])
	hemi_material.set_shader_parameter("below", hemi[1])
	# The sky's light is set by the hemisphere's own strength: once the sky
	# is built, the environment's ambient energy no longer moves the render.
	hemi_material.set_shader_parameter("strength", HEMI_STRENGTH * lift)
	# What that sky gives an upward face: its colour five sixths of the way
	# from below to above (the cosine-weighted mean height of the half sky
	# it sees is two thirds), at the hemisphere's strength.
	var sky_up := ((hemi[1] as Color).srgb_to_linear().lerp((hemi[0] as Color).srgb_to_linear(), 5.0 / 6.0)) \
		* HEMI_STRENGTH * lift
	sky_on_ground = Vector3(sky_up.r, sky_up.g, sky_up.b)
	var above := (hemi[0] as Color).srgb_to_linear() * float(light[3]) * lift
	fill = Vector3(above.r, above.g, above.b)
	_figure_sky = pow(figure_sky_gain(hemi[0], hemi[1], lift), FIGURE_EASE)
	_hand_fill()
	var at := RealmPalette.sun_from(hour, realm)
	# The light comes from the camera's left and a little toward it: never
	# from behind its shoulder, where the shadows hide behind their own
	# casters, nor from beyond the scene, where they fall over the fronts of
	# things toward the camera (3D1-LL1-shadows). The realm and the hour keep
	# the sun's height; seen from above it stands SUN_ROUND degrees round to
	# the left from the default heist and island camera's back (yaw 45°), so
	# the shadows fall to the right and a little away.
	var flat := Vector2(at.x, at.z).length()
	var round_to := deg_to_rad(45.0 - SUN_ROUND)
	at = Vector3(sin(round_to) * flat, at.y, cos(round_to) * flat)
	sun.basis = Basis.looking_at(-at, Vector3.UP if absf(at.y) < 0.99 else Vector3.FORWARD)
	if is_instance_valid(_patches):
		_patches.sun = at
	# The fog takes the sky's middle, lifted toward its horizon.
	environment.fog_light_color = sky[1].lerp(sky[2], 0.45)
	environment.fog_light_energy = 1.0
	for mist: ShaderMaterial in _mists:
		mist.set_shader_parameter("colour", sky[2].lerp(Color.WHITE, 0.55))
	var after_dark: float = {"day": 0.0, "dusk": 0.6, "night": 1.0}[key]
	if dawn:
		after_dark = 0.25
	for n: ShaderMaterial in _night:
		n.set_shader_parameter("appear", after_dark)
	for n: ShaderMaterial in _night_glows:
		n.set_shader_parameter("strength", 0.3 * after_dark)
	var card_glow: float = float({"day": 0.0, "dusk": LookLightCards.DUSK, "night": LookLightCards.NIGHT}[key])
	if dawn:
		card_glow = LookLightCards.DAWN
	var still: Array[Node3D] = []
	for isle: Node3D in _isles:
		if not is_instance_valid(isle):
			continue
		still.append(isle)
		var cards := isle.get_node_or_null(LookLightCards.NAME) as LookLightCards
		if cards != null:
			cards.strength = card_glow
			cards.follow()
		# Only a lifted world takes the ease back: a look whose world is not
		# drawn (the universe's close-ups) lends its island to another light.
		if is_instance_valid(_world) and _world.is_inside_tree():
			ease_ground(isle)
	_isles = still
	if _clouds != null:
		var lit: Color = light[0]
		_clouds.set_shader_parameter("top", Color.WHITE.lerp(lit, 0.25).lerp(sky[2], 0.12))
		_clouds.set_shader_parameter("under", sky[1].lerp(sky[2], 0.55).lerp(Color.WHITE, 0.3))
	var vm := vignette.material as ShaderMaterial
	var edge := sky[0].darkened(0.55)
	edge.a = 0.42
	vm.set_shader_parameter("edge", edge)
	_apply_haze(sky)


## What a figure's sky light keeps under a lift of `lift` (above 1: the sky
## gained more), at the hemisphere's colours `above` and `below`: the light
## of the unlifted sky over the lifted one's, each read as the renderer reads
## it (sRGB, clipped at 1) and summed over SKY_STEPS heights. See SKY_STEPS.
static func figure_sky_gain(above: Color, below: Color, lift: float) -> float:
	var was := 0.0
	var now := 0.0
	for i in SKY_STEPS:
		var c := below.lerp(above, float(i) / float(SKY_STEPS - 1))
		was += _sky_read(c * HEMI_STRENGTH)
		now += _sky_read(c * (HEMI_STRENGTH * lift))
	return was / now if now > 0.0 else 1.0


## The light the renderer takes from a hemisphere colour `c` (sRGB, clipped).
static func _sky_read(c: Color) -> float:
	var clipped := Color(clampf(c.r, 0.0, 1.0), clampf(c.g, 0.0, 1.0), clampf(c.b, 0.0, 1.0))
	return clipped.srgb_to_linear().get_luminance()


## How much a realm's light is lifted at an hour (LIFT, eased by LIFT_BY_HOUR).
static func lift_at(at_hour: int, of_realm: String) -> float:
	var key := RealmPalette.hour_key(at_hour)
	var share: float = DAWN_LIFT if key == "dusk" and at_hour < 12 else float(LIFT_BY_HOUR[key])
	return 1.0 + (float(LIFT.get(of_realm, 1.3)) - 1.0) * share


## Sets the ground's share of the lifted light (GROUND_EASE) on every meadow
## and kit-ground material under `root`, and the kit's pieces' smaller share
## (KIT_EASE). Called once the kit is built and again at each change of hour.
func ease_ground(root: Node) -> void:
	if root == null:
		return
	var g := pow(lift_at(hour, realm), -GROUND_EASE)
	var kit_g := pow(lift_at(hour, realm), -KIT_EASE)
	var model_g := pow(lift_at(hour, realm), -MODEL_EASE)
	# GeometryInstance3D, not MeshInstance3D: the meadow's tufts, flowers and
	# pebbles are MultiMeshes, and left out they kept the whole lift and
	# speckled the realm view's meadow pale (M101).
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		var sm := (n as GeometryInstance3D).material_override as ShaderMaterial
		if sm == null or sm.shader == null:
			continue
		var path := sm.shader.resource_path
		# The grounding patches lie on the meadow as its shade: their shader is
		# built in code, with no file to know it by, and left out they kept the
		# whole lift, so their full-shade ring at a wall drew lighter than the
		# eased meadow round it, a pale halo at the house walls (M109 (1)).
		# The water lies in the meadow too: left at the whole lift, the pond's
		# bank corners past its rounded shore drew lighter than the grass at
		# its rim, a pale diamond on the pond (M109 (3)).
		var ground := n is LookShadowPatches or path.ends_with("kit_ground.gdshader") \
				or path.ends_with("look_ground.gdshader") or path.ends_with("water.gdshader")
		if ground:
			sm.set_shader_parameter("light_gain", g)
			sm.set_shader_parameter("sky_up", sky_on_ground)
		elif path.ends_with("kit_toon.gdshader"):
			sm.set_shader_parameter("light_gain", kit_g)
		elif _is_model(sm):
			# The sculpted models light their paint by the sun through their
			# tints, with no share of their own: left at the whole lift, the
			# Heart's canopies blew to white and its rocks and bushes glowed
			# pale beside main's (M118). Their tints carry the ease.
			ease_model(sm, model_g)


## A shader's own colour for a uniform (its default, as written in the file),
## read from its code: the rendering server gives no defaults when it draws
## nothing (the headless tests), and read from it there the models' tints
## came back white and were eased to grey (M118, review I2).
static func shader_colour(shader: Shader, uniform: String) -> Color:
	var key := "%d|%s" % [shader.get_instance_id(), uniform]
	if _shader_colours.has(key):
		return _shader_colours[key]
	var found := _colour_in(shader.code, uniform, 0)
	var c := Color.WHITE
	if found == null:
		push_warning("WorldLook: no colour for %s in %s" % [uniform, shader.resource_path])
	else:
		var parts := found.get_string(1).split(",")
		var v: Array[float] = []
		for part: String in parts:
			v.append(part.strip_edges().to_float())
		if v.size() == 1:
			c = Color(v[0], v[0], v[0])
		elif v.size() >= 3:
			c = Color(v[0], v[1], v[2], v[3] if v.size() > 3 else 1.0)
	_shader_colours[key] = c
	return c


## Eases a sculpted model's sun tints by the models' share of the lift
## (MODEL_EASE), scaled in linear light from the shader's own colours.
static func ease_model(sm: ShaderMaterial, gain: float) -> void:
	for tint: String in MODEL_TINTS:
		var c := shader_colour(sm.shader, tint).srgb_to_linear() * gain
		c.a = 1.0
		sm.set_shader_parameter(tint, c.linear_to_srgb())


## Where `code`, or a file it includes, gives `uniform` its colour: the
## sculpted models' tints sit in world_model.gdshaderinc, shared by the
## single and the batched models (3D1-WM1-buildings).
static func _colour_in(code: String, uniform: String, depth: int) -> RegExMatch:
	var found := RegEx.create_from_string(
			"uniform\\s+vec[34]\\s+" + uniform + "\\b[^=;]*=\\s*vec[34]\\(([^)]*)\\)").search(code)
	if found != null or depth > 3:
		return found
	for inc: RegExMatch in RegEx.create_from_string("#include\\s+\"([^\"]+)\"").search_all(code):
		var part := load(inc.get_string(1)) as ShaderInclude
		if part != null:
			found = _colour_in(part.code, uniform, depth + 1)
			if found != null:
				return found
	return null


## A sculpted world model's material: one model's, or a place's batch of
## them (world_model_batch.gdshader, WorldModel.batch), which takes the same
## tints from the same shared code.
static func _is_model(sm: ShaderMaterial) -> bool:
	if sm == null or sm.shader == null:
		return false
	var path := sm.shader.resource_path
	return path.ends_with("world_model.gdshader") or path.ends_with("world_model_batch.gdshader")


## Hands the toon light this look's sky fill while its world is drawn.
func _hand_fill() -> void:
	if not (is_instance_valid(_world) and _world.is_inside_tree()):
		return
	_fill_from = get_instance_id()
	published_fill = fill
	RenderingServer.global_shader_parameter_set("look_fill", fill)
	_publish_ease(pow(lift_at(hour, realm), -GROUND_EASE), sky_on_ground)
	published_figure_gain = pow(lift_at(hour, realm), -FIGURE_EASE)
	RenderingServer.global_shader_parameter_set("look_figure_gain", published_figure_gain)
	published_figure_sky_gain = _figure_sky
	RenderingServer.global_shader_parameter_set("look_figure_sky_gain", published_figure_sky_gain)
	published_rim_gain = pow(lift_at(hour, realm), -RIM_EASE)
	RenderingServer.global_shader_parameter_set("look_rim_gain", published_rim_gain)
	for n: Node in _world.find_children("*", "GeometryInstance3D", true, false):
		_mark_figure(n)
	if not _world.get_tree().node_added.is_connected(_mark_figure):
		_world.get_tree().node_added.connect(_mark_figure)
	if not _world.get_tree().node_added.is_connected(_ease_added_model):
		_world.get_tree().node_added.connect(_ease_added_model)


## Marks a figure's drawn piece that stands in this look's world, in its own
## viewport (not a portrait's), to take the figures' share of the lift.
func _mark_figure(node: Node) -> void:
	if not node is GeometryInstance3D:
		return
	var figure := false
	var up := node
	while up != null and up != _world:
		figure = figure or up is CreatureModel
		if up is Viewport:
			return
		up = up.get_parent()
	if up == _world and figure:
		(node as GeometryInstance3D).set_instance_shader_parameter("look_lifted", 1.0)


## Eases a sculpted model that joins this look's world after the hour's easing
## pass, in its own viewport (not a portrait's): the heist's vault, the town's
## placed buildings and the ground's pieces are built after the realm's pieces
## were eased, and kept the whole lift until the next change of hour
## (M118, review I1).
func _ease_added_model(node: Node) -> void:
	if not node is GeometryInstance3D:
		return
	var sm := (node as GeometryInstance3D).material_override as ShaderMaterial
	if not _is_model(sm):
		return
	var up := node
	while up != null and up != _world:
		if up is Viewport:
			return
		up = up.get_parent()
	if up == _world:
		ease_model(sm, pow(lift_at(hour, realm), -MODEL_EASE))


## Hands back the declared fill when this look's world leaves, unless another
## drawn look has handed its own since.
func _take_back_fill() -> void:
	if is_instance_valid(_world) and _world.get_tree().node_added.is_connected(_mark_figure):
		_world.get_tree().node_added.disconnect(_mark_figure)
	if is_instance_valid(_world) and _world.get_tree().node_added.is_connected(_ease_added_model):
		_world.get_tree().node_added.disconnect(_ease_added_model)
	if _fill_from != get_instance_id():
		return
	_fill_from = 0
	published_fill = Vector3.ONE
	RenderingServer.global_shader_parameter_set("look_fill", published_fill)
	_publish_ease(1.0, Vector3(-1.0, -1.0, -1.0))
	published_figure_gain = 1.0
	RenderingServer.global_shader_parameter_set("look_figure_gain", 1.0)
	published_figure_sky_gain = 1.0
	RenderingServer.global_shader_parameter_set("look_figure_sky_gain", 1.0)
	published_rim_gain = 1.0
	RenderingServer.global_shader_parameter_set("look_rim_gain", 1.0)


## A see-through mark on the ground (a zone, a ring, the sight, a figure's
## blob) takes the ground's share of the lift, as the meadow under it does,
## now and at each change of hour: at the whole lift the Heart's vault zone
## and fallow plot glowed pink and the blobs paled (M101).
static func ease_mark(m: ShaderMaterial) -> void:
	m.set_shader_parameter("light_gain", published_gain)
	m.set_shader_parameter("sky_up", published_sky_up)
	# A dropped mark (a shock's ring, a blob) leaves a dead entry: drop them
	# here too, not only at a change of hour, so a long heist keeps none.
	if _marks.size() >= MARKS_SLACK:
		_marks = _marks.filter(func(w: WeakRef) -> bool: return w.get_ref() != null)
	_marks.append(weakref(m))


static func _publish_ease(gain: float, sky_up: Vector3) -> void:
	published_gain = gain
	published_sky_up = sky_up
	var live: Array[WeakRef] = []
	for w: WeakRef in _marks:
		var m := w.get_ref() as ShaderMaterial
		if m != null:
			m.set_shader_parameter("light_gain", gain)
			m.set_shader_parameter("sky_up", sky_up)
			live.append(w)
	_marks = live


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
	# The view adds its buildings, trees and props after the island, and
	# changes them as it goes: the patches watch what stands and follow it.
	var old := statics.get_node_or_null(LookShadowPatches.NAME)
	if old != null:
		old.name = "Gone"
		old.queue_free()
	_patches = LookShadowPatches.new(statics, _standing)
	statics.add_child(_patches)
	# Windows and lamps glow at dusk and night through light cards.
	var old_cards := statics.get_node_or_null(LookLightCards.NAME)
	if old_cards != null:
		old_cards.name = "Gone"
		old_cards.queue_free()
	LookLightCards.forget()
	_cards = LookLightCards.new(statics)
	statics.add_child(_cards)
	if statics not in _isles:
		_isles.append(statics)
	# Read the meshes' glows now, while the island loads, not at the switch to dusk.
	_cards.follow()
	# The hour's light and colours, the patches' sun among them.
	set_hour(hour)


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
	# Grass and flowers (the swaying meadow scatter) are lit as the ground.
	if tag == null and float(part[3]) > 0.0:
		m.set_shader_parameter("lit_from_above", 0.85)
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


## Where the view's standing pieces meet the ground, a tile at a time:
## (x, ground height, z, how tall what stands there is).
static func tile_patches(statics: Node3D) -> Array[Vector4]:
	return LookShadowPatches.spots_of(statics, LookShadowPatches.pieces_of(statics))
