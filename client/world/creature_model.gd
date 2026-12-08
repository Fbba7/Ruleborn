class_name CreatureModel
extends Node3D
## One character as the design sculpted it (§21.6, §21.9): the kind's model
## exported from `art/design/creatures/` by `tools/art/export.mjs`, with its
## skeleton, the design's clips by their names, its expressions, sockets, and
## its forms, in §21.3's toon look.
##
## Three calls put one in a scene:
##     var c := CreatureModel.make(&"featherkin")
##     c.place(Vector3(2.5, 0, 4.5), Vector3.FORWARD)
##     c.play(&"walk")
## Forward is −Z and one unit is one metre; the model stands on y = 0 at the
## height §21.6 gives it.

## §21.3 asks for character outlines; the design's handoff says the owner had
## them removed. One switch, on by default (docs/art/tracks/t1-characters.md).
const OUTLINE := true
const OUTLINE_PX := 1.5
## The design's cross-fade between clips (creature-kit.js `play`: 280 ms).
const BLEND := 0.28
## The Echo form's ghosts trail by this much each (Featherkin_Rig.html: 0.3 s),
## and how strongly each is drawn (11.10: "faint ghost outlines that trail a
## step behind").
const ECHO_DELAY := 0.3
const ECHO_GHOSTS := [0.8, 0.45]
## The Hush form's ink: a deep violet, finer (11.10: "soft, silent edges").
const HUSH_INK := Color("#2E2457")
## Clips that play once and hold or hand back (`ko` holds, `hit` returns).
const ONCE := [&"hit", &"ko"]
const FORMS := [&"base", &"hush", &"spark", &"echo"]
const MANIFEST := "res://art/creatures/manifest.json"
## The guard form's rim (CreatureGear.SASH, lifted).
const GUARD_RIM := Color("#FF6F5E")
## A guard's ink in the heist (§21.3's #1A0C14 toward the sash's red, as dark).
const GUARD_INK := Color("#2A0510")
## A guard's ink off the rig (the scout's and hero's stages, the portraits).
const PORTRAIT_GUARD_INK := Color("#4A0A14")
## How much the ink takes the body's paint (D29's darker, tinted rim, in the heist).
const RIM_TINT := 0.5
## Each kind's own form pattern (§21.6: forms change "pattern, glow and one
## accessory"; creature_look.gdshaderinc): [shape, cells over the body's
## height]. Shapes: 0 spots, 1 bands, 2 chevrons, 3 rings, 4 scales, 5 swirl,
## 6 zigzag. Read from each kind's look: a feather's chevrons, a shell's
## bands, a storm's zigzag, a clock's swirl. Kinds not listed take spots.
const FORM_PATTERN := {
	"featherkin": [2, 7.0], "skyskipper": [1, 6.0], "rambler": [0, 5.0], "glassgolem": [4, 6.0],
	"quarryback": [1, 9.0], "prismmite": [4, 10.0], "tidewalker": [3, 6.0], "hourkeeper": [5, 4.0],
	"stillwatch": [2, 10.0], "emberling": [6, 6.0], "stormhound": [6, 9.0], "sparkwright": [0, 9.0],
	"mossbear": [0, 4.0], "bloomling": [3, 8.0], "rootrunner": [1, 5.0], "echoplate": [4, 5.0],
	"lanternwisp": [5, 6.0], "soulmender": [3, 5.0],
}
## Corrections toward the design's portraits (art/design/stills/portraits),
## where the hero pages' sheen and glass carry a kind's paint further than
## the shared tone does: the body material's uniforms by name (the tone,
## light paint toward white; a tint on the paint; the paint's value range).
## Each kind's sheen colour is its design's, from the manifest. Judged beside
## each portrait.
const LOOK := {
	"featherkin": {"tone": 0.15, "paint_tint": Vector3(0.94, 1.03, 1.12)},
	"glassgolem": {"tone": 0.15, "paint_tint": Vector3(1.12, 1.08, 1.02), "paint_contrast": 0.35, "paint_mid": 0.5,
		"flatten": 0.5, "hero_sheen": 0.2, "gear_tint": Vector3(2.5, 2.4, 2.55)},
	"bloomling": {"pastel": 0.45, "pastel_colour": Color(0.88, 0.74, 1.0), "paint_tint": Vector3(1.0, 0.98, 0.84),
		"red_tint": Vector3(0.84, 1.4, 1.3)},
	"emberling": {"tone": 0.1, "body_gloss": 0.05, "glow_vc": 0.6, "glow_from": 0.4, "glow_to": 0.75, "hot_core": 0.85,
		"sheen": Color(1.0, 0.95, 0.84)},
	"prismmite": {"pastel": 0.35, "pastel_colour": Color(0.94, 0.9, 1.0)},
	"rambler": {"tone": 0.08},
	"quarryback": {"tone": 0.1},
	"lamplighter": {"paint_tint": Vector3(1.06, 1.0, 0.84)},
	"stillwatch": {"paint_tint": Vector3(1.03, 1.02, 0.95)},
	"mossbear": {"paint_tint": Vector3(0.9, 1.02, 0.9)},
	"lanternwisp": {"tone": 0.3, "paint_tint": Vector3(1.0, 1.1, 0.84), "pastel": 0.55,
		"pastel_colour": Color(1.0, 0.88, 0.76), "pastel_by_value": 1.0},
	"soulmender": {"tone": 0.4, "paint_tint": Vector3(1.0, 1.14, 0.82), "pastel": 0.65,
		"pastel_colour": Color(1.0, 0.86, 0.97), "pastel_by_value": 0.75},
}
## The rim's strength by day and by night, and night's lamplit rim colour.
const DAY_RIM := 0.38
const NIGHT_RIM := 1.6
const NIGHT_RIM_COLOUR := Color("#FFD89A")
## Small on screen the rim's light all round (creature_look's far_rim_colour).
const FAR_RIM := Color(1.0, 0.96, 0.86)
## The heights the ruleborn band (0.5–1.4 m) is drawn at in a heist.
const READABLE := Vector2(0.95, 1.4)
## In the heist's scene (under an actor's "Rig"), the body's paint as the kind
## paints it: no lift toward white, a low floor small on screen, so a gold
## kind reads gold and a dark kind dark against the ground (scoring lines 1
## and 6). Then per kind, over that. LOOK stays the portrait's look.
const SCENE := {"tone": 0.04, "far_value": 0.26, "far_floor": 0.82, "exposure": 1.12, "flatten": 0.35}
const SCENE_KIND := {
	"featherkin": {"paint_tint": Vector3(1.04, 0.98, 0.84)},
	"emberling": {"far_value": 0.0, "far_floor": 0.0, "exposure": 0.3, "flatten": 0.0,
		"paint_tint": Vector3(0.55, 0.5, 0.5), "glow_from": 0.5, "gear_tint": Vector3(2.2, 2.2, 2.2)},
	"tidewalker": {"exposure": 1.45, "far_value": 0.32, "flatten": 0.85},
	"glassgolem": {"far_value": 0.4, "far_floor": 0.92, "exposure": 2.2, "flatten": 0.9},
}
## The crew's day rim in the scene: their role colour, a little stronger.
const SCENE_RIM := 0.55
## In the scene, the glass parts' opacity is at least this (D29's Q3): at the
## heist's 40 px a thin crystal spike lets the ground's gray through and the
## figure's edge is lost; near-solid glass keeps its own colour and rim.
const SCENE_GLASS := {"glassgolem": 1.0, "emberling": 1.0}
## The crew scarf's own glow on a kind the scene draws dark (CreatureGear.crew_kit).
const SCARF_GLOW := {"emberling": 0.6}
## How much lighter that scarf is painted, against the scene's dimming of the kind.
const SCARF_LIGHT := {"emberling": 0.55}
## The sneak (L6), made from the walk: this much slower, the rig squashed from
## the ground (low on its legs), the lean bone tipped this far forward, and
## its bob kept to this share, so it is told from the walk and the run.
const SNEAK_PACE := 1.45
const SNEAK_SQUAT := Vector3(1.06, 0.84, 1.06)
const SNEAK_LEAN := 0.25
const SNEAK_BOB := 0.5
## Keys a second when the walk is sampled into the sneak.
const SNEAK_RATE := 30.0

static var _manifest: Dictionary = {}
static var _shader: Shader = load("res://world/creature.gdshader")
static var _glass_shader: Shader = load("res://world/creature_glass.gdshader")
static var _outline_shader: Shader = load("res://world/creature_outline.gdshader")
static var _fur_shader: Shader = load("res://world/creature_fur.gdshader")
# The figures in the scene, for drawing apart those that share a tile.
static var _staged: Array[CreatureModel] = []
static var _spread_frame := -1

## The kind (a key of the manifest), its manifest entry, and its state.
var kind: StringName = &""
var info: Dictionary = {}
var form: StringName = &"base"
var guard := false
var night := false
var clip: StringName = &""
var expression: StringName = &""
## Whether the body wears the scene's look (`SCENE`): under an actor's rig.
var in_scene := false
## The body's skinned mesh (the export's, or with gear merged into it).
var body: MeshInstance3D:
	get:
		return _mesh

var _model: Node3D
var _skeleton: Skeleton3D
var _mesh: MeshInstance3D
var _player: AnimationPlayer
var _material: ShaderMaterial
var _glass: ShaderMaterial
var _sockets: Dictionary = {}
var _loop_clip: StringName = &"idle"
var _echoes: Array[CreatureModel] = []
# Where the body has been (time, transform), for the Echo ghosts to follow.
var _trail: Array = []
var _clock := 0.0
var _outline: ShaderMaterial
var _gear: Dictionary = {}
# The body mesh as exported, while gear is merged into it (put back when the
# gear is dropped).
var _bare_mesh: ArrayMesh = null
# What is welded into the body (merge_into_body's arguments), to weld it again.
var _weld: Array = []
# The body as exported, while the scene's glass floor (SCENE_GLASS) is on.
var _clear_mesh: ArrayMesh = null
var _fur := 0
var _lift := 0.5
## The crew's role colour for the rim, when set_night gives one.
var _side := Color(0, 0, 0, 0)


## A new model of `kind_name`, playing its idle; null for an unknown kind.
static func make(kind_name: StringName, fur_shells := 0) -> CreatureModel:
	var entry: Dictionary = manifest().get(String(kind_name), {})
	if entry.is_empty():
		push_warning("CreatureModel: no kind %s" % kind_name)
		return null
	var c := CreatureModel.new()
	c.name = String(kind_name)
	c._build(kind_name, entry, fur_shells)
	return c


## The export's manifest: every kind with its triangles, clips, sockets, scale.
static func manifest() -> Dictionary:
	if _manifest.is_empty():
		# Loaded as Godot's JSON resource, so an exported pack carries it.
		var res := load(MANIFEST) as JSON
		if res != null and res.data is Dictionary:
			_manifest = (res.data as Dictionary).get("kinds", {})
	return _manifest


## Every exported kind, in §21.9's order (ruleborn, Sages, visitors, ...).
static func kinds(group := "") -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in manifest():
		if group == "" or str((manifest()[k] as Dictionary).get("group", "")) == group:
			out.append(k)
	return out


## Stand at `at` (metres, on the ground) facing `facing` (any horizontal direction).
func place(at: Vector3, facing := Vector3.FORWARD) -> void:
	position = at
	face(facing)


## Turn to face a horizontal direction; the model's front is −Z.
func face(direction: Vector3) -> void:
	var d := Vector3(direction.x, 0.0, direction.z)
	if d.length_squared() < 0.000001:
		return
	rotation.y = atan2(-d.x, -d.z)


## Play one of the design's clips: idle, idle2, walk, run, carry, climb, leap,
## slide, wade, hit, ko, celebrate, nap, work, ability, sneak (made from the
## walk) and any the kind adds.
## `speed` scales it (a walk matched to the ground speed). A missing sneak
## falls back to the walk, any other unknown clip to idle.
func play(clip_name: StringName, speed := 1.0) -> void:
	if clip_name == &"sneak" and not _player.has_animation(clip_name):
		clip_name = &"walk"
	var name_ok := clip_name if _player.has_animation(clip_name) else &"idle"
	clip = name_ok
	expression = &""
	if not ONCE.has(name_ok):
		_loop_clip = name_ok
	_player.play(name_ok, BLEND, speed)
	for g: CreatureModel in _echoes:
		g.play(name_ok, speed)


## Hold one of the design's expressions (curious, focus, startled, caught) over
## a breathing stand; an empty name goes back to the last clip.
func set_expression(expression_name: StringName) -> void:
	var anim := StringName("expr_" + String(expression_name))
	if expression_name == &"" or not _player.has_animation(anim):
		expression = &""
		play(_loop_clip)
		return
	expression = expression_name
	_player.play(anim, BLEND)
	for g: CreatureModel in _echoes:
		g.set_expression(expression_name)


## §21.6's forms (11.10), each changing pattern, glow and one accessory in
## its note's colour: base; hush (midnight paint with star freckles, soft
## violet edges and a moonlit rim, a crescent charm); spark (lit from within,
## ember flecks and arcs crackling at the edges, embers rising, a star charm);
## echo (rings running up the body, faint ghost outlines a step behind where
## the body was, a ring charm).
func set_form(form_name: StringName) -> void:
	form = form_name if FORMS.has(form_name) else &"base"
	# The body and its fur shells alike. Midnight does not pale toward the day's sheen.
	_body_param("hush", 1.0 if form == &"hush" else 0.0)
	_body_param("lift", minf(1.0, _lift * (1.7 if night else 1.0)) * (0.25 if form == &"hush" else 1.0))
	_body_param("spark", 1.0 if form == &"spark" else 0.0)
	_body_param("echo_form", 1.0 if form == &"echo" else 0.0)
	if _glass != null:
		_glass.set_shader_parameter("hush", 1.0 if form == &"hush" else 0.0)
		_glass.set_shader_parameter("spark", 1.0 if form == &"spark" else 0.0)
	_ink()
	for key: StringName in [&"hush", &"spark", &"echo"]:
		_drop_gear(key)
	if form != &"base":
		_gear[form] = CreatureGear.form_charm(self, form)
	if form == &"spark":
		_drop_gear(&"embers")
		_gear[&"embers"] = CreatureGear.embers(self)
	else:
		_drop_gear(&"embers")
	if form == &"echo" and _echoes.is_empty():
		_trail.clear()
		for i in ECHO_GHOSTS.size():
			var g := CreatureModel.make(kind)
			g.name = "echo" if i == 0 else "echo%d" % (i + 1)
			g._ghost(float(ECHO_GHOSTS[i]))
			add_child(g)
			g.top_level = true
			g.global_transform = global_transform if is_inside_tree() else transform
			g.play(clip)
			_echoes.append(g)
	elif form != &"echo" and not _echoes.is_empty():
		for g: CreatureModel in _echoes:
			g.queue_free()
		_echoes.clear()


## As a guard (§21.6: "ruleborn add a sash and a small lantern"): a sash across
## the chest and a lantern at the hand, on the kind's own bones.
func set_guard(on: bool) -> void:
	guard = on
	_drop_gear(&"guard")
	if on:
		_drop_gear(&"crew")
		_gear[&"guard"] = CreatureGear.guard_kit(self)
	# A guard's rim is the sash's warm red, so at the heist's size a guard
	# is told from the crew by its edge as well as its kit.
	_material.set_shader_parameter("rim_colour", _rim())
	# Small on screen the rim pales toward warm white; a guard's stays red.
	_material.set_shader_parameter("far_rim_colour", GUARD_RIM if on else FAR_RIM)
	# And its ink is a dark crimson: as dark a line, but the whole silhouette
	# says "guard" at 40 px, on every kind, from any side.
	_ink()


## By night (§21.2: "lanterns and glows carry the realm") a stronger, warmer
## rim and a paler sheen, so the figure reads against the dark ground; the
## kind's own sheen and the guard's red rim are kept under it. `side`, when
## given, is the rim of the player's own side (a crew member's role colour),
## so the crew read as theirs against painted grass by day.
func set_night(on: bool, side := Color(0, 0, 0, 0)) -> void:
	night = on
	_side = side
	_material.set_shader_parameter("rim_strength", NIGHT_RIM if on else _day_rim())
	_body_param("lift", minf(1.0, _lift * (1.7 if on else 1.0)) * (0.25 if form == &"hush" else 1.0))
	_material.set_shader_parameter("rim_colour", _rim())
	# The crew's scarf in its role's colour (the side given is the role's,
	# lightened for the rim; the scarf takes the role's own).
	if guard or side.a <= 0.0:
		_drop_gear(&"crew")
	else:
		var role := _unlighten(side)
		var kit: Node = _gear.get(&"crew", null)
		if kit == null or not (kit.get_meta("colour") as Color).is_equal_approx(role):
			_drop_gear(&"crew")
			_gear[&"crew"] = CreatureGear.crew_kit(self, role)


## The scene's look on or off (on by itself under an actor's "Rig"): the
## kind's paint unwashed, for the heist's play camera; off, the portrait's.
func _set_scene(on: bool) -> void:
	in_scene = on
	var look: Dictionary = LOOK.get(String(kind), {})
	var scene := SCENE.duplicate()
	scene.merge(SCENE_KIND.get(String(kind), {}), true)
	for u: String in scene:
		if on:
			_body_param(StringName(u), scene[u])
		elif look.has(u):
			_body_param(StringName(u), look[u])
		else:
			_body_param(StringName(u), RenderingServer.shader_get_parameter_default(_shader.get_rid(), StringName(u)))
	if not night:
		_material.set_shader_parameter("rim_strength", _day_rim())
	_scene_glass(on)
	# The heist's ink and guard kit (D29's tinted rim, the heist sash); off the
	# rig, main's. A guard made before it stood on the rig is dressed again.
	if guard:
		set_guard(true)
	else:
		_ink()


# The scene's glass floor (SCENE_GLASS): the glass surfaces' vertex alpha (the
# glass shader's opacity) raised to the kind's floor, in a copy of the mesh.
func _scene_glass(on: bool) -> void:
	var floor_a := float(SCENE_GLASS.get(String(kind), 0.0))
	if _glass == null or floor_a <= 0.0 or on == (_clear_mesh != null):
		return
	# A welded scarf is taken off and welded again on the new body, so the
	# floor comes on and off whichever came first.
	var weld := _weld
	if not weld.is_empty():
		_unmerge_body()
	_glass_floor(on, floor_a)
	if not weld.is_empty():
		merge_into_body(weld[0], weld[1], weld[2], weld[3])


func _glass_floor(on: bool, floor_a: float) -> void:
	if not on:
		_mesh.mesh = _clear_mesh
		_clear_mesh = null
		_surfaces()
		return
	var src := _mesh.mesh as ArrayMesh
	var out := ArrayMesh.new()
	for i in src.get_surface_count():
		var arrays := src.surface_get_arrays(i)
		var mat := src.surface_get_material(i)
		if mat != null and mat.resource_name == "creature_glass" and arrays[Mesh.ARRAY_COLOR] != null:
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			for k in cols.size():
				cols[k].a = maxf(cols[k].a, floor_a)
			arrays[Mesh.ARRAY_COLOR] = cols
		var flags := src.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(i), arrays, [], {}, flags)
		out.surface_set_material(i, mat)
		out.surface_set_name(i, src.surface_get_name(i))
	_clear_mesh = src
	_mesh.mesh = out
	_surfaces()


## A socket by name (a node that follows its bone): the design's glow points
## (`socket_<n>`), ember points (`ember_<n>`), and the standard ones every kind
## has: `head_top`, `hand_R`, `hand_L`, `chest`, `back`, `feet`.
func socket(socket_name: StringName) -> Node3D:
	return _sockets.get(socket_name, null)


## Height in metres as drawn (§21.6's table, from the manifest).
func height() -> float:
	return float(info.get("height", 1.0))


## The kind's clip names.
func clip_names() -> PackedStringArray:
	var out := PackedStringArray()
	for a: StringName in _player.get_animation_list():
		if not String(a).begins_with("expr_"):
			out.append(String(a))
	return out


## Fur shells over the body: the manifest's count is the design's; the phone's
## world keeps 0 and the Character screen asks for more.
func _set_fur(shells: int) -> void:
	_fur = clampi(shells, 0, int((info.get("fur", {}) as Dictionary).get("shells", 0)))
	_chain_passes()


## The hero view (the Character screen, portraits; T7's stage): softer light
## steps, an image light of cool sky and warm bounce, and the paint's sheen at
## grazing angles, as the design's hero pages draw a sculpt; with `on` the
## fur shells the design gives the kind come too (each one more draw).
func set_hero(on: bool) -> void:
	_material.set_shader_parameter("hero", 1.0 if on else 0.0)
	_set_fur(int((info.get("fur", {}) as Dictionary).get("shells", 0)) if on else 0)


## A light readability scale on top of §21.6's height (1 is true size): the
## heist's camera shows a character 30–60 px tall, and a caller there may draw
## it a little larger without changing what the simulation measures.
func set_display_scale(factor: float) -> void:
	_model.scale = Vector3.ONE * float(info.get("scale", 1.0)) * clampf(factor, 0.5, 2.0)


## The heist's readability scale (§21.6's heights, read at 40 px): the
## ruleborn band 0.5–1.4 m drawn as `READABLE` (0.95–1.4 m), so the smallest
## kinds grow most, the largest not at all, and the order of heights holds.
## Anything over the band keeps its true size. Hand it to `set_display_scale`
## or scale the node by it.
func readable_scale() -> float:
	var tall := maxf(0.1, height())
	var t := clampf((tall - 0.5) / 0.9, 0.0, 1.0)
	return maxf(1.0, lerpf(READABLE.x, READABLE.y, t) / tall)


## The animation player, for callers that sync or seek clips.
func player() -> AnimationPlayer:
	return _player


## The skeleton, for attachments a caller adds itself.
func skeleton() -> Skeleton3D:
	return _skeleton


## Gear merged into the body's first surface, rigidly on the bone of a socket,
## so it costs no draw of its own (a mesh of its own is one more draw at every
## figure: M113's budget) and the body's ink outline edges it. `part` is a
## SurfaceTool's arrays in the socket's frame, moved by `offset`; it takes the
## atlas's white cell, so its colour is its vertex colour, and its UV2 flags
## (an accessory's gloss and glow) as the export's gear does. One part at a
## time: a second replaces the first. `cull`, when given, takes a point in the
## part's frame and says whether the part hides it: the body's triangles whose
## three corners it hides are not drawn (every vertex stays, so the skin and the
## outline's welded normals are untouched), and the part costs no triangles the
## body did not already pay (M122, rule 6). Returns where it went (`joint`,
## `from`, `count`, `culled` triangles), or {} when the body has no skin or the
## socket no bone.
func merge_into_body(part: Array, socket_name: StringName, offset := Vector3.ZERO,
		cull := Callable()) -> Dictionary:
	var mark := socket(socket_name)
	var att := mark.get_parent() as BoneAttachment3D if mark != null else null
	var skin := _mesh.skin
	if att == null or skin == null:
		return {}
	var bone := _skeleton.find_bone(att.bone_name)
	var joint := -1
	for j in skin.get_bind_count():
		if skin.get_bind_bone(j) == bone or skin.get_bind_name(j) == att.bone_name:
			joint = j
			break
	if joint < 0:
		return {}
	if _bare_mesh == null:
		_bare_mesh = _mesh.mesh as ArrayMesh
	_weld = [part, socket_name, offset, cull]
	var src := _bare_mesh
	# Bone frame to mesh frame: skinning draws a vertex at bone × bind × v.
	var to_mesh := skin.get_bind_pose(joint).affine_inverse() * Transform3D(Basis(), mark.position + offset)
	var turn := to_mesh.basis.inverse().transposed()
	var atlas := _material.get_shader_parameter("atlas") as Texture2D
	var ts := float(atlas.get_width()) if atlas != null else 512.0
	var white := Vector2(16.0 / ts, (ts - 32.0) / ts)
	var arrays := src.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var from := verts.size()
	var p_verts: PackedVector3Array = part[Mesh.ARRAY_VERTEX]
	var p_norms: PackedVector3Array = part[Mesh.ARRAY_NORMAL]
	var p_cols: PackedColorArray = part[Mesh.ARRAY_COLOR]
	var p_uv2: PackedVector2Array = part[Mesh.ARRAY_TEX_UV2]
	var count := p_verts.size()
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var has_tans := arrays[Mesh.ARRAY_TANGENT] != null
	var has_uvs := arrays[Mesh.ARRAY_TEX_UV] != null
	var tans: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] if has_tans else PackedFloat32Array()
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if has_uvs else PackedVector2Array()
	var cols := PackedColorArray()
	if arrays[Mesh.ARRAY_COLOR] != null:
		cols = arrays[Mesh.ARRAY_COLOR]
	else:
		cols.resize(from)
		cols.fill(Color.WHITE)
	var uv2s := PackedVector2Array()
	if arrays[Mesh.ARRAY_TEX_UV2] != null:
		uv2s = arrays[Mesh.ARRAY_TEX_UV2]
	else:
		# No gear in the export: every vertex is body (UV2.x past one half).
		uv2s.resize(from)
		uv2s.fill(Vector2(1.0, 0.0))
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / maxi(1, from)
	for k in count:
		verts.append(to_mesh * p_verts[k])
		var n := (turn * p_norms[k]).normalized()
		norms.append(n)
		if has_tans:
			var t := Vector3.UP.cross(n).normalized() if absf(n.y) < 0.9 else Vector3.RIGHT
			tans.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		cols.append(p_cols[k])
		if has_uvs:
			uvs.append(white)
		uv2s.append(p_uv2[k])
		for b in per:
			bones.append(joint if b == 0 else 0)
			weights.append(1.0 if b == 0 else 0.0)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	if has_tans:
		arrays[Mesh.ARRAY_TANGENT] = tans
	arrays[Mesh.ARRAY_COLOR] = cols
	if has_uvs:
		arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = weights
	var culled := 0
	if arrays[Mesh.ARRAY_INDEX] != null:
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if cull.is_valid():
			var back := to_mesh.affine_inverse()
			var hid := PackedByteArray()
			hid.resize(from)
			for k in from:
				hid[k] = 1 if cull.call(back * verts[k]) else 0
			var kept := PackedInt32Array()
			for t in range(0, idx.size(), 3):
				if hid[idx[t]] == 1 and hid[idx[t + 1]] == 1 and hid[idx[t + 2]] == 1:
					culled += 1
				else:
					kept.append_array([idx[t], idx[t + 1], idx[t + 2]])
			idx = kept
		for k in count:
			idx.append(from + k)
		arrays[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	for i in src.get_surface_count():
		var flags := src.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(i), arrays if i == 0 else src.surface_get_arrays(i),
			[], {}, flags)
		out.surface_set_material(i, src.surface_get_material(i))
		out.surface_set_name(i, src.surface_get_name(i))
	_mesh.mesh = out
	_surfaces()
	return {"joint": joint, "from": from, "count": count, "culled": culled}


## The body as exported again, the merged gear gone.
func _unmerge_body() -> void:
	_weld = []
	if _bare_mesh != null:
		_mesh.mesh = _bare_mesh
		_bare_mesh = null
		_surfaces()


## The body's material (forms, flashes and tints are its parameters).
func material() -> ShaderMaterial:
	return _material


func _build(kind_name: StringName, entry: Dictionary, fur_shells: int) -> void:
	kind = kind_name
	info = entry
	var scene := load("res://art/creatures/" + str(entry["file"])) as PackedScene
	_model = scene.instantiate() as Node3D
	# The export faces +Z (glTF's front); this node's front is −Z.
	_model.rotation.y = PI
	_model.scale = Vector3.ONE * float(entry.get("scale", 1.0))
	add_child(_model)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_mesh = _skeleton.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	_player = _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_materials()
	_set_loops()
	_make_sneak()
	_make_sockets()
	_player.animation_finished.connect(_on_finished)
	_fur = clampi(fur_shells, 0, int((entry.get("fur", {}) as Dictionary).get("shells", 0)))
	_chain_passes()
	add_child(CreatureGear.blob(self))
	play(&"idle")


func _materials() -> void:
	var mesh := _mesh.mesh
	var atlas: Texture2D = null
	var normals: Texture2D = null
	for i in mesh.get_surface_count():
		var src := mesh.surface_get_material(i) as BaseMaterial3D
		if src != null and src.albedo_texture != null:
			atlas = src.albedo_texture
			normals = src.normal_texture
	_material = ShaderMaterial.new()
	_material.shader = _shader
	_material.set_shader_parameter("atlas", atlas)
	_material.set_shader_parameter("normals", normals)
	_material.set_shader_parameter("relief", float(info.get("relief", 1.0)))
	var surface: Dictionary = info.get("surface", {})
	var metal := float(surface.get("metal", 0.0))
	_material.set_shader_parameter("body_metal", metal)
	_material.set_shader_parameter("body_gloss", clampf(float(surface.get("gloss", 0.0)) * 0.8, 0.0, 1.0))
	_material.set_shader_parameter("body_iris", float(surface.get("iris", 0.0)))
	var emit: Array = surface.get("emit", [0.0, 0.0, 0.0])
	_material.set_shader_parameter("body_emit", Vector3(float(emit[0]), float(emit[1]), float(emit[2])))
	# Metal keeps its greys; only paint pales toward the design's sheen.
	_lift = (0.2 + 0.2 * float(surface.get("gloss", 0.0))) * (1.0 - metal)
	_material.set_shader_parameter("lift", _lift)
	_material.set_shader_parameter("rim_colour", Color(str(info.get("rim", "#9FD4FF"))))
	_material.set_shader_parameter("glow_vc", float(info.get("glow", 0.0)))
	_material.set_shader_parameter("unit_height", height() / maxf(0.0001, float(info.get("scale", 1.0))))
	# The design's own sheen per kind (its hero pages' sheenColor), else the shader's warm white.
	if info.has("sheen"):
		_material.set_shader_parameter("sheen", Color(str(info["sheen"])))
	var look: Dictionary = LOOK.get(String(kind), {})
	for u: String in look:
		_material.set_shader_parameter(u, look[u])
	var pattern: Array = FORM_PATTERN.get(String(kind), [0, 6.0])
	_material.set_shader_parameter("form_pattern", float(pattern[0]))
	_material.set_shader_parameter("form_scale", float(pattern[1]))
	for i in mesh.get_surface_count():
		var src := mesh.surface_get_material(i)
		if src != null and src.resource_name == "creature_glass":
			_glass = ShaderMaterial.new()
			_glass.shader = _glass_shader
			_glass.set_shader_parameter("atlas", atlas)
			_glass.set_shader_parameter("rim_colour", Color(str(info.get("rim", "#9FD4FF"))))
	_surfaces()


# Each surface's material: the glass one's glass, the rest the body's.
func _surfaces() -> void:
	var mesh := _mesh.mesh
	for i in mesh.get_surface_count():
		var src := mesh.surface_get_material(i)
		if src != null and src.resource_name == "creature_glass" and _glass != null:
			_mesh.set_surface_override_material(i, _glass)
		else:
			_mesh.set_surface_override_material(i, _material)


# The body's extra passes: fur shells (each one more draw), then the ink outline.
func _chain_passes() -> void:
	var last: Material = _material
	var fur: Dictionary = info.get("fur", {})
	var cells := 512.0 * 900.0 / maxf(1.0, float(info.get("texels_per_unit", 300.0)))
	for s in _fur:
		var m := ShaderMaterial.new()
		m.shader = _fur_shader
		m.set_shader_parameter("atlas", _material.get_shader_parameter("atlas"))
		m.set_shader_parameter("normals", _material.get_shader_parameter("normals"))
		m.set_shader_parameter("rim_colour", _material.get_shader_parameter("rim_colour"))
		# The body's own sheen: the shader's default lift pales fleece to pink-white.
		m.set_shader_parameter("lift", _lift)
		for p: StringName in [&"form_pattern", &"form_scale", &"unit_height", &"hush", &"spark", &"echo_form", &"hero",
				&"sheen"]:
			m.set_shader_parameter(p, _material.get_shader_parameter(p))
		for u: String in LOOK.get(String(kind), {}):
			m.set_shader_parameter(u, _material.get_shader_parameter(u))
		m.set_shader_parameter("layer", float(s + 1) / float(_fur + 1))
		m.set_shader_parameter("fur_len", float(fur.get("len", 0.0045)) * 2.2)
		m.set_shader_parameter("strand_cells", cells)
		last.next_pass = m
		last = m
	if OUTLINE:
		var o := ShaderMaterial.new()
		o.shader = _outline_shader
		o.set_shader_parameter("width_px", OUTLINE_PX)
		# The export marks a faceted body by giving it no relief map.
		o.set_shader_parameter("smooth_push", 0.6 if float(info.get("relief", 1.0)) == 0.0 else 0.0)
		last.next_pass = o
		_outline = o
		# Every figure carries its ink from the start, not only after a change of look.
		_ink()
	else:
		last.next_pass = null


# A uniform on the body's material and every fur shell after it.
func _body_param(param: StringName, value: Variant) -> void:
	var m: Material = _material
	while m != null and m != _outline:
		(m as ShaderMaterial).set_shader_parameter(param, value)
		m = m.next_pass


func _set_loops() -> void:
	for a: StringName in _player.get_animation_list():
		var anim := _player.get_animation(a)
		anim.loop_mode = Animation.LOOP_NONE if ONCE.has(a) else Animation.LOOP_LINEAR


# The sneak from the walk (SNEAK_*). The import compresses a clip's tracks,
# which cannot be edited, so the walk is sampled into a new clip. A kind's
# clips are one library that its models share, so it is made once.
func _make_sneak() -> void:
	if _player.has_animation(&"sneak") or not _player.has_animation(&"walk"):
		return
	var walk := _player.get_animation(&"walk")
	var sneak := Animation.new()
	sneak.length = walk.length * SNEAK_PACE
	var steps := maxi(8, ceili(walk.length * SNEAK_RATE))
	var rig := NodePath(String(_skeleton.get_parent().name) + "/Skeleton3D:rig")
	var lean := NodePath(String(_skeleton.get_parent().name) + "/Skeleton3D:lean")
	var tip := Quaternion(Vector3.RIGHT, SNEAK_LEAN)
	var leaned := false
	var squatted := false
	for t: int in range(walk.get_track_count()):
		var type := walk.track_get_type(t)
		var path := walk.track_get_path(t)
		if type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var n := sneak.add_track(type)
		sneak.track_set_path(n, path)
		var values: Array = []
		for i: int in range(steps + 1):
			var at := walk.length * i / steps
			match type:
				Animation.TYPE_POSITION_3D:
					values.append(walk.position_track_interpolate(t, at))
				Animation.TYPE_ROTATION_3D:
					values.append(walk.rotation_track_interpolate(t, at))
				_:
					values.append(walk.scale_track_interpolate(t, at))
		if type == Animation.TYPE_POSITION_3D and path == rig:
			var mean := 0.0
			for v: Vector3 in values:
				mean += v.y / values.size()
			values = values.map(func(v: Vector3) -> Vector3: return Vector3(v.x, mean + (v.y - mean) * SNEAK_BOB, v.z))
		elif type == Animation.TYPE_ROTATION_3D and path == lean:
			values = values.map(func(q: Quaternion) -> Quaternion: return tip * q)
			leaned = true
		elif type == Animation.TYPE_SCALE_3D and path == rig:
			values = values.map(func(v: Vector3) -> Vector3: return v * SNEAK_SQUAT)
			squatted = true
		for i: int in range(steps + 1):
			sneak.track_insert_key(n, sneak.length * i / steps, values[i])
	if not leaned:
		var n := sneak.add_track(Animation.TYPE_ROTATION_3D)
		sneak.track_set_path(n, lean)
		sneak.rotation_track_insert_key(n, 0.0, tip)
	if not squatted:
		var n := sneak.add_track(Animation.TYPE_SCALE_3D)
		sneak.track_set_path(n, rig)
		sneak.scale_track_insert_key(n, 0.0, SNEAK_SQUAT)
		sneak.scale_track_insert_key(n, sneak.length, SNEAK_SQUAT)
	sneak.loop_mode = Animation.LOOP_LINEAR
	_player.get_animation_library(&"").add_animation(&"sneak", sneak)


func _make_sockets() -> void:
	for s: Dictionary in info.get("sockets", []):
		var bone := str(s.get("bone", ""))
		var idx := _skeleton.find_bone(bone)
		if idx < 0:
			continue
		var att := BoneAttachment3D.new()
		att.name = "socket_" + str(s.get("name", bone))
		att.bone_name = bone
		_skeleton.add_child(att)
		var mark := Marker3D.new()
		mark.name = str(s.get("name", bone))
		var off: Array = s.get("offset", [0.0, 0.0, 0.0])
		mark.position = Vector3(float(off[0]), float(off[1]), float(off[2]))
		att.add_child(mark)
		_sockets[StringName(str(s.get("name", bone)))] = mark


func _on_finished(anim: StringName) -> void:
	if anim == &"hit":
		play(_loop_clip)


# The outline's ink: §21.3's, Hush's violet, a guard's crimson.
func _ink() -> void:
	if _outline == null:
		return
	# D29's rim: the ink's alpha tints it by the body's own paint (darker, and
	# of the figure's hue), so the line no longer fades through the ground's gray.
	var guard_ink := GUARD_INK if in_scene else PORTRAIT_GUARD_INK
	var ink: Color = HUSH_INK if form == &"hush" else (guard_ink if guard else CreatureGear.INK)
	# The tinted rim is the heist's (figures against its ground, D29); off the
	# rig the ink stays pure, as on main.
	ink.a = 1.0 - RIM_TINT if in_scene else 1.0
	_outline.set_shader_parameter("ink", ink)
	_outline.set_shader_parameter("width_px", OUTLINE_PX * (0.7 if form == &"hush" else 1.0))


# The day rim's strength: the crew's role colour a little stronger in the scene.
func _day_rim() -> float:
	return SCENE_RIM if in_scene and not guard else DAY_RIM


# The role's colour from the rim's (world_view lightens it by 0.35 for the rim).
static func _unlighten(side: Color) -> Color:
	var k := 0.35
	return Color(clampf((side.r - k) / (1.0 - k), 0.0, 1.0), clampf((side.g - k) / (1.0 - k), 0.0, 1.0),
		clampf((side.b - k) / (1.0 - k), 0.0, 1.0))


# Once a frame, the first figure on stage draws apart those that share a tile:
# each by its own offset along the screen's sideways axis, its rig (the rules'
# place) untouched.
static func _spread() -> void:
	var frame := Engine.get_process_frames()
	if frame == _spread_frame:
		return
	_spread_frame = frame
	var live: Array[CreatureModel] = []
	var at: Array = []
	var gone: Array = []
	for c: Variant in _staged:
		if not is_instance_valid(c):
			gone.append(c)
			continue
		var m := c as CreatureModel
		if m.is_inside_tree() and m.get_parent() is Node3D:
			live.append(m)
			at.append((m.get_parent() as Node3D).global_position)
	for c: Variant in gone:
		_staged.erase(c)
	if live.is_empty():
		return
	var right := Vector3.RIGHT
	var cam := live[0].get_viewport().get_camera_3d()
	if cam != null:
		right = cam.global_basis.x
	var out := ActorBuilder.spread(at, right)
	for i in live.size():
		var rig_basis := (live[i].get_parent() as Node3D).global_basis
		# A rig squashed flat for a frame (a fall, a fade) keeps its last offset.
		if absf(rig_basis.determinant()) < 0.0001:
			continue
		var off := rig_basis.inverse() * (out[i] as Vector3)
		if off.is_finite():
			live[i].position = off


# The rim's colour: the kind's, the guard's red, warmed toward lamplight by night.
func _rim() -> Color:
	var c := GUARD_RIM if guard else (_side if _side.a > 0.0 else Color(str(info.get("rim", "#9FD4FF"))))
	return c.lerp(NIGHT_RIM_COLOUR, 0.6) if night else c


func _drop_gear(key: StringName) -> void:
	if _gear.has(key):
		var holder := _gear[key] as Node
		# Out of the tree at once, so gear made again in the same frame keeps
		# its names (guard_gear, crew_kit).
		for part: Node in holder.get_meta("parts", []):
			if is_instance_valid(part):
				if part.get_parent() != null:
					part.get_parent().remove_child(part)
				part.queue_free()
		if holder.has_meta("merged"):
			_unmerge_body()
		if holder.get_parent() != null:
			holder.get_parent().remove_child(holder)
		holder.queue_free()
		_gear.erase(key)


# An Echo ghost: every surface in the glass material's echo colour, drawn
# mostly at its edges, at `strength` of full.
func _ghost(strength: float) -> void:
	var g := ShaderMaterial.new()
	g.shader = _glass_shader
	g.set_shader_parameter("atlas", _material.get_shader_parameter("atlas"))
	g.set_shader_parameter("echo", strength)
	g.set_shader_parameter("unit_height", _material.get_shader_parameter("unit_height"))
	for i in _mesh.mesh.get_surface_count():
		_mesh.set_surface_override_material(i, g)
	_material = g
	_outline = null
	for c in get_children():
		if c is MeshInstance3D and c != _model:
			c.queue_free()
	_player.speed_scale = 1.0


func _enter_tree() -> void:
	var rig := get_parent()
	if rig != null and rig.name == &"Rig" and rig is Node3D:
		if not _staged.has(self):
			_staged.append(self)
		if not in_scene:
			_set_scene(true)
	elif in_scene:
		# Taken off its rig: the portrait's look again.
		_set_scene(false)


func _exit_tree() -> void:
	_staged.erase(self)


func _process(delta: float) -> void:
	if _staged.has(self):
		_spread()
	if _echoes.is_empty():
		return
	# Remember where the body has been; each ghost stands where it stood a
	# step ago, on the same clip that much earlier.
	_clock += delta
	_trail.append([_clock, global_transform])
	var keep := ECHO_DELAY * float(ECHO_GHOSTS.size()) + 0.1
	while _trail.size() > 2 and float(_trail[1][0]) < _clock - keep:
		_trail.pop_front()
	var a := _player.current_animation
	for i in _echoes.size():
		var g := _echoes[i]
		var lag := ECHO_DELAY * float(i + 1)
		var then := _trail_at(_clock - lag)
		# Standing still, a ghost still shows: a little behind and aside.
		var back := global_transform.basis * (Vector3(0.1, 0.0, 0.16) * float(i + 1) * height())
		var still := clampf(1.0 - then.origin.distance_to(global_position) / maxf(0.05, 0.2 * height()), 0.0, 1.0)
		g.global_transform = Transform3D(then.basis, then.origin + back * still)
		if a == "":
			continue
		if g._player.current_animation != a:
			g._player.play(a, 0.0)
		var length := _player.get_animation(a).length
		var t := _player.current_animation_position - lag
		if t < 0.0:
			t = fposmod(t, length) if _player.get_animation(a).loop_mode != Animation.LOOP_NONE else 0.0
		g._player.seek(t, true)


func _trail_at(time: float) -> Transform3D:
	var best: Transform3D = global_transform
	for e: Array in _trail:
		if float(e[0]) <= time:
			best = e[1]
		else:
			break
	return best
