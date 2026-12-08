class_name LookLightCardsTests
extends RefCounted
## 3D1-LL1-light's soft tones, light cards and undersides, run from
## LookLightShadowsTests.run() on its heist view (split out to keep each file
## under gdlint's 1000 lines).

const TOON: Shader = preload("res://world/toon.gdshader")
const KIT_TOON: Shader = preload("res://world/kit_toon.gdshader")
const KIT_GROUND: Shader = preload("res://world/kit_ground.gdshader")
const LOOK_GROUND: Shader = preload("res://world/look_ground.gdshader")
const WORLD_MODEL: Shader = preload("res://world/world_model.gdshader")
const WORLD_MODEL_BATCH: Shader = preload("res://world/world_model_batch.gdshader")
## world_model.gdshader's sun tints as written in the file, so the ease is
## measured against fixed colours, not read back through the code it tests.
const MODEL_TINTS := {
	"shadow_tint": Color(0.66, 0.6, 0.9),
	"lit_tint": Color(1.0, 0.96, 0.88),
	"rim_colour": Color(1.0, 0.86, 0.96),
}

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run(view: WorldView) -> void:
	_soft()
	_far_side()
	_tinted_floor()
	_cards(view)
	_bare_cards()
	_undersides()
	_ink(view)
	_ground_ease(view)
	_patches_eased(view)
	_water_eased(view)
	_models_eased(view)
	_models_eased_at_build(view)
	_batch_eased(view)
	_marks_eased(view)
	_sky_up(view)
	_second_isle(view)
	_figure_ease(view)
	_rim_ease(view)


## The kit's buildings, props and ground are shaded softly, in three tones
## from one key light: a lit top, a middle side and a dark side, blended at
## their edges (3D1-LL1-light). The dark side deepens as it turns from the
## sun, toward main's deepest step: held at the shadow's tone it lost the
## house's dark side (M101). The figures keep the diorama's four hard
## steps until 3D1-AC1-actors decides. A cast shadow still reads as the
## dark tone: the soft ramp gives the same value where the shadow takes a
## face (N·L at -0.12), so D26's shade measures hold.
func _soft() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var start := code.find("float toon_ramp(")
	var body := code.substr(start, code.find("\n}", start) - start) if start >= 0 else ""
	var pairs: Array = []
	var edge_pair := RegEx.create_from_string("smoothstep\\(([0-9.]+), ([0-9.]+), x\\)")
	for found: RegExMatch in edge_pair.search_all(body):
		pairs.append([found.get_string(1).to_float(), found.get_string(2).to_float()])
	pairs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var edges: Array[float] = []
	if pairs.size() == 3:
		edges = [pairs[0][0], pairs[0][1], pairs[1][0], pairs[1][1], pairs[2][0], pairs[2][1]]
	var deep := RegEx.create_from_string("mix\\(([0-9.]+) / 255\\.0, 140\\.0 / 255\\.0,").search(body)
	var deepest := deep.get_string(1).to_float() if deep != null else -1.0
	var ramp := func(ndl: float) -> float:
		if edges.size() < 6:
			return -1.0
		var x := ndl * 0.5 + 0.5
		var low := lerpf(deepest, 140.0, smoothstep(edges[0], edges[1], x))
		var mid := lerpf(215.0, 255.0, smoothstep(edges[4], edges[5], x))
		return lerpf(low, mid, smoothstep(edges[2], edges[3], x))
	var dark: float = ramp.call(-1.0)
	var shadowed: float = ramp.call(-0.12)
	var side: float = ramp.call(0.2)
	var top: float = ramp.call(0.8)
	var soft := code.contains("#ifdef TOON_STEPPED") or code.contains("#ifndef TOON_STEPPED")
	# The ramp above rebuilds the shader's tones: hold the shader to the same ones.
	soft = soft and code.contains("mix(215.0 / 255.0, 1.0,") and code.contains("mix(dark, upper,")
	check.call("kit and ground shade in three soft tones (dark side, middle side, lit top), "
			+ "the dark side deepening as it turns from the sun, and a cast shadow keeps the dark tone",
		soft and dark >= 62.0 and dark <= 100.0 and absf(shadowed - 140.0) < 2.0 and absf(side - 215.0) < 2.0 \
			and absf(top - 255.0) < 1.0 and edges.size() == 6 and edges[1] > edges[0] and edges[1] < 0.44 \
			and edges[3] > edges[2] and edges[5] > edges[4],
		"soft branch %s, dark %.0f, shadowed %.0f, side %.0f, top %.0f" % [soft, dark, shadowed, side, top])
	var figure := TOON.code
	var stepped := figure.find("#define TOON_STEPPED")
	var kit_soft := true
	for path: String in [KIT_TOON.resource_path, KIT_GROUND.resource_path, LOOK_GROUND.resource_path]:
		var src := FileAccess.get_file_as_string(path)
		kit_soft = kit_soft and not src.contains("TOON_STEPPED") and src.contains("toon_light.gdshaderinc")
	check.call("the figures keep the four hard steps; the kit, its ground and the look ground take the soft ramp",
		stepped >= 0 and stepped < figure.find("toon_light.gdshaderinc") and kit_soft,
		"figures stepped %s, kit soft %s" % [stepped >= 0, kit_soft])


## A kit piece keeps only a share of the sky's ambient by day (M101): the
## lift brightens the sky with the sun, and that ambient alone held the
## house's camera-facing wall, turned from the sun, paler than main's whole
## dark side, past anything the light pass could take back (the ambient is
## added after it). The share falls on the ambient only, so a lit face keeps
## all its sun (AO_LIGHT_AFFECT 0), and it eases to the whole sky at night,
## so a far side never goes black. A top turned to the open sky keeps the
## whole sky too (sky_face, in world space), so a lit roof is not greyed at
## noon. The render checks are the colour test's DARK_SIDE and NOON_HUE,
## under shoot.sh.
func _far_side() -> void:
	var code := FileAccess.get_file_as_string("res://world/kit_toon.gdshader")
	var decl := RegEx.create_from_string("uniform float side_sky[^=]*= ([0-9.]+);").search(code)
	var share := decl.get_string(1).to_float() if decl != null else -1.0
	var eased := code.contains("float dark = smoothstep(0.6, 1.0, night);") \
		and code.contains("AO = mix(side_sky, 1.0, max(dark, sky_face));")
	var tops := code.contains("sky_face = smoothstep(") \
		and code.contains("(MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y);")
	var keeps_sun := code.contains("AO_LIGHT_AFFECT = 0.0;")
	check.call("a kit wall keeps part of the sky's ambient by day, all of its sun, and the whole sky "
			+ "at night; a top keeps the whole sky",
		share >= 0.4 and share <= 0.75 and eased and tops and keeps_sun,
		"side_sky %.2f, eased by night %s, tops spared %s, sun kept %s" % [share, eased, tops, keeps_sun])


## A kit piece's floor under a thrown shadow keeps the floor's brightness,
## not its colour: held channel by channel it took back the sky's whole fill,
## bluer than a standing face's share of it, and a house's sunward wall under
## its roof's shadow read pale gray-lavender, its saturation down from main's
## 142 to 88 (M101). The brightness the channel-by-channel floor would add is
## added in the shade's own violet instead, and the floor's share stays a cliff's.
func _tinted_floor() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var kit := code.find("#ifdef KIT_PIECE\n\t\t// A kit piece keeps the floor's brightness")
	var gray := code.find("dot(max(given - taken, floor_gray), luma) - dot(given - taken, luma)", kit)
	var violet := code.find("vec3 violet = LIGHT_COLOR * tint;", kit)
	var added := code.contains("DIFFUSE_LIGHT += max(given - taken, least) + lack;")
	var floors := RegEx.create_from_string("uniform float wall_floor[^=]*= ([0-9.]+);").search_all(code)
	check.call("a kit piece's floor under a thrown shadow keeps its gray and is made up in the shade's violet",
		kit >= 0 and gray > kit and violet > kit and added and floors.size() == 1,
		"kit block %s, gray %s, violet %s, added %s, wall_floor declared %d"
				% [kit >= 0, gray > kit, violet > kit, added, floors.size()])


## Where nothing glows (a bare island), the cards make no MultiMesh at all,
## so the island's share of §21.3's draw calls is unchanged.
func _bare_cards() -> void:
	var world := Node3D.new()
	tree.root.add_child(world)
	var look := WorldLook.new(world)
	var statics := Node3D.new()
	world.add_child(statics)
	look.island(statics, Vector2i(14, 14), 5, RealmPalette.of("skyfield"), "skyfield")
	look.set_hour(23)
	var node := statics.get_node_or_null(LookLightCards.NAME)
	var drawers := node.find_children("*", "MultiMeshInstance3D", true, false).size() if node != null else -1
	check.call("light cards: an island where nothing glows makes no cards and costs no draw call (21.3)",
		node != null and drawers == 0, "cards node %s, %d MultiMesh drawers" % [node != null, drawers])
	world.free()


## Windows and lamps are lit at dusk and night, their glow drawn by light
## cards (camera-facing soft discs added over the scene, one draw call),
## with no full-screen pass; by day the cards are hidden and cost nothing
## (3D1-LL1-light).
func _cards(view: WorldView) -> void:
	var was := view.hour
	var strengths := {}
	var shown := {}
	var count := 0
	var near := true
	var node: LookLightCards = null
	for at_hour: int in [12, 19, 23]:
		view.set_sky_hour(at_hour)
		node = view.statics.get_node_or_null("LightCards") as LookLightCards
		if node == null or not node.has_method("follow"):
			break
		node.call("follow")
		shown[at_hour] = node.visible and node.multimesh != null and node.multimesh.instance_count > 0
		strengths[at_hour] = float(node.get("strength"))
		if at_hour == 23:
			count = node.multimesh.instance_count if node.multimesh != null else 0
			# Each card stands on a glowing part: a window, a lamp, a crystal.
			var glows: PackedVector3Array = node.call("glows_of", view.statics)
			var laid: PackedVector3Array = node.get("laid")
			for c: Vector3 in laid:
				var best := INF
				for g: Vector3 in glows:
					best = minf(best, c.distance_to(g))
				near = near and best < 0.9
	# At dawn the kit's windows still glow a little, so their cards do too.
	var dawn := -1.0
	if node != null:
		view.set_sky_hour(7)
		dawn = float(node.get("strength"))
	view.set_sky_hour(was)
	# A toon piece whose material does not glow (toon.gdshader's glow_from_alpha
	# left at 0) gets no card, however low its vertex alpha.
	var dull_cells := -1
	if node != null:
		var dull := MeshInstance3D.new()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector3 in [Vector3(0, 1, 0), Vector3(0.2, 1, 0), Vector3(0, 1.2, 0)]:
			st.set_color(Color(1, 0.8, 0.4, 0.2))
			st.add_vertex(v)
		dull.mesh = st.commit()
		var dm := ShaderMaterial.new()
		dm.shader = TOON
		dull.material_override = dm
		var lone: Array[MeshInstance3D] = [dull]
		dull_cells = (node.get_script() as GDScript).call("_cells", lone, view.statics).size()
		dull.free()
	check.call("light cards: a little at dawn, none on a toon piece that does not glow",
		dawn > 0.0 and dawn < float(strengths.get(19, 0.0)) and dull_cells == 0,
		"dawn strength %.2f (dusk %s), cards on a dull piece %d" % [dawn, strengths.get(19, 0.0), dull_cells])
	var m := node.material_override as ShaderMaterial if node != null else null
	var code := m.shader.code if m != null and m.shader != null else ""
	var drawers: Array[Node] = node.find_children("*", "MultiMeshInstance3D", false, false) if node != null else []
	var card := code.contains("blend_add") and code.contains("unshaded") and not code.contains("screen_texture") \
		and drawers.size() == 1 \
		and (drawers[0] as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check.call("windows and lamps glow at dusk and night through light cards on their glowing parts, hidden by day",
		node != null and card and count >= 3 and near and not shown.get(12, true) and shown.get(19, false) \
			and shown.get(23, false) and float(strengths.get(23, 0.0)) > float(strengths.get(19, 0.0)) \
			and float(strengths.get(19, 0.0)) > 0.0,
		"cards %s, additive card %s, at 23 %d cards on glows %s, shown %s, strength %s" \
			% [node != null, card, count, near, shown, strengths])


## Undersides and wall feet (3D1-LL1-light): the kit's faces turned down
## (eaves, overhangs, a bridge's belly) sit in a soft shade, and a wall's foot
## in a deeper, taller contact shade than the shadows task left it.
func _undersides() -> void:
	var code: String = KIT_TOON.code
	var under := code.contains("varying float under") and code.contains("contact) * under")
	var foot := RegEx.create_from_string("smoothstep\\(0\\.0, ([0-9.]+), VERTEX\\.y - CUSTOM0\\.y\\)").search(code)
	var shade := RegEx.create_from_string("mix\\(([0-9.]+), 1\\.0, contact\\)").search(code)
	var tall := float(foot.get_string(1)) if foot != null else 0.0
	var deep := float(shade.get_string(1)) if shade != null else 1.0
	check.call("the kit's undersides sit in soft shade and its wall feet in a contact shade at least 0.4 m tall",
		under and tall >= 0.4 and deep <= 0.74 and deep >= 0.6,
		"under %s, foot %.2f m, foot shade %.2f" % [under, tall, deep])


## The kit's buildings draw soft three-tone shading and keep their ink
## outline until each piece is replaced by its sculpted model (plan D28: the
## blind picks against main went main 22 to 6 with the kit's ink removed,
## 18 to 9 for the branch with it kept); the figures keep theirs too.
func _ink(view: WorldView) -> void:
	var kit := KIT_TOON
	var figure := TOON
	var inked := []
	var figures := 0
	for mi: MeshInstance3D in view.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override as ShaderMaterial
		if m == null:
			continue
		if m.shader == kit and m.next_pass != null:
			inked.append(String(mi.get_path()).get_file())
		elif m.shader == figure and m.next_pass != null:
			figures += 1
	check.call("the assembled kit's buildings keep their ink outline until replaced (D28); the figures keep theirs",
		not inked.is_empty() and figures > 0, "inked %s, figures inked %d" % [inked, figures])


## The realm's light is lifted so the kit's tops read at their design
## colours, but the open ground under that lift washed out to a pale, flat
## sheet and lost the props on it (the round 5 blind pick, Skyfield at noon):
## the meadow and the kit's ground take back most of the lift. The kit's
## pieces give back a little of it on their sunlit faces (KIT_EASE): at the
## whole lift the realm view's pale barn and house read pastel and washed out
## beside main's (M101, the blind pick of realm_home).
func _ground_ease(view: WorldView) -> void:
	var grounds := [KIT_GROUND, LOOK_GROUND]
	var kit := KIT_TOON
	var wrong := []
	var by_hour := {}
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.GROUND_EASE)
		var kit_want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.KIT_EASE)
		var eased := 0
		var kit_eased := 0
		for mi: MeshInstance3D in view.statics.find_children("*", "MeshInstance3D", true, false):
			var m := mi.material_override as ShaderMaterial
			if m == null:
				continue
			var gain: Variant = m.get_shader_parameter("light_gain")
			if m.shader in grounds:
				eased += 1
				if gain == null or absf(float(gain) - want) > 0.001:
					wrong.append([at, mi.name, gain, want])
			elif m.shader == kit:
				kit_eased += 1
				if gain == null or absf(float(gain) - kit_want) > 0.001:
					wrong.append([at, mi.name, gain, kit_want])
		by_hour[at] = [eased, want, kit_eased, kit_want]
	view.set_sky_hour(was)
	var day: Array = by_hour[12]
	check.call("under the lifted light the meadow and the kit's ground take back the lift (its "
			+ "GROUND_EASE power), at each hour, and the kit's pieces a little of it (KIT_EASE, "
			+ "3D1-LL1-light, D24, M101)",
		wrong.is_empty() and int(day[0]) >= 2 and float(day[1]) < 0.9 and int(day[2]) >= 1
			and float(day[3]) < 0.95 and float(day[3]) > float(day[1]),
		"%s %s" % [wrong.slice(0, 6), by_hour])


## The grounding patches lie on the eased meadow as its own shade: their
## material is built in code (LookShadowPatches.shader()), so ease_ground,
## which knew the ground by its shader file, left them the whole lift, and
## their full-shade ring at the walls drew lighter than the eased meadow
## round it, a pale halo at the house walls (M109 (1)). They take the
## ground's share of the lift and its sky, at each hour.
func _patches_eased(view: WorldView) -> void:
	var wrong := []
	var seen := 0
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.GROUND_EASE)
		for p: Node in view.statics.find_children("*", "MultiMeshInstance3D", true, false):
			if not p is LookShadowPatches:
				continue
			var m := (p as LookShadowPatches).material_override as ShaderMaterial
			seen += 1
			var gain: Variant = m.get_shader_parameter("light_gain")
			var sky: Variant = m.get_shader_parameter("sky_up")
			if gain == null or absf(float(gain) - want) > 0.001 or sky != view.look.sky_on_ground:
				wrong.append([at, p.name, gain, want, sky, view.look.sky_on_ground])
	view.set_sky_hour(was)
	check.call("the grounding patches take the ground's share of the lift and its sky, as the "
			+ "meadow they lie on does, so no ring at a wall draws lighter than the meadow (M109 (1))",
		seen >= 2 and wrong.is_empty(), "seen %d, %s" % [seen, wrong.slice(0, 4)])


## The water lies in the eased meadow: the pond, the streams and the falls'
## pools draw with the water shader, which takes the toon light, so they
## take the ground's share of the lift and its sky, as the meadow round them
## does. Left at the whole lift, the pond's bank corners past its rounded
## shore drew lighter than the grass at its rim, a pale diamond (M109 (3)).
func _water_eased(view: WorldView) -> void:
	var wrong := []
	var seen := 0
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.GROUND_EASE)
		for n: Node in view.find_children("*", "GeometryInstance3D", true, false):
			var m := (n as GeometryInstance3D).material_override as ShaderMaterial
			if m == null or m.shader == null or not m.shader.resource_path.ends_with("water.gdshader"):
				continue
			seen += 1
			var gain: Variant = m.get_shader_parameter("light_gain")
			var sky: Variant = m.get_shader_parameter("sky_up")
			if gain == null or absf(float(gain) - want) > 0.001 or sky != view.look.sky_on_ground:
				wrong.append([at, n.name, gain, want, sky, view.look.sky_on_ground])
	view.set_sky_hour(was)
	check.call("the water takes the ground's share of the lift and its sky, as the meadow "
			+ "round it does, so no bank corner draws lighter than the grass (M109 (3))",
		seen >= 2 and wrong.is_empty(), "seen %d, %s" % [seen, wrong.slice(0, 4)])


## The sculpted world models (the vault, the kit's props, the buildings)
## draw with their own shader, which bakes its light into the paint and
## lights it by the sun through its tints: left at the whole lift, the
## Heart's canopies blew to white and its rocks and bushes glowed pale beside
## main's (the M118 blind pick of heist_play). Each takes the models' share
## of the lift through its sun tints, at each hour, from its own colours.
func _models_eased(view: WorldView) -> void:
	# The tints sit in world_model.gdshaderinc, which the single and the
	# batched models both include (3D1-WM1-buildings).
	for shader: Shader in [WORLD_MODEL, WORLD_MODEL_BATCH]:
		var own := []
		for tint: String in MODEL_TINTS:
			own.append(WorldLook.shader_colour(shader, tint))
		check.call("WorldLook reads %s's own sun tints, the colours it eases from"
				% shader.resource_path.get_file(),
			own[0].is_equal_approx(MODEL_TINTS["shadow_tint"]) and own[1].is_equal_approx(MODEL_TINTS["lit_tint"])
					and own[2].is_equal_approx(MODEL_TINTS["rim_colour"]), str(own))
	var wrong := []
	var seen := 0
	var was := view.hour
	for at: int in [12, 19, 12]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.MODEL_EASE)
		for n: Node in view.find_children("*", "GeometryInstance3D", true, false):
			var m := (n as GeometryInstance3D).material_override as ShaderMaterial
			if m == null or m.shader == null or not m.shader.resource_path.ends_with("world_model.gdshader"):
				continue
			seen += 1
			for tint: String in MODEL_TINTS:
				var base := (MODEL_TINTS[tint] as Color).srgb_to_linear()
				var got: Variant = m.get_shader_parameter(tint)
				var lin := (got as Color).srgb_to_linear() if got is Color else Color(-1, -1, -1)
				if absf(lin.r - base.r * want) > 0.004 or absf(lin.g - base.g * want) > 0.004 \
						or absf(lin.b - base.b * want) > 0.004:
					wrong.append([at, n.name, tint, got, want])
	view.set_sky_hour(was)
	check.call("the sculpted world models take the models' share of the lift through their sun "
			+ "tints at each hour, so no canopy or rock washes out beside main's (M118)",
		seen >= 4 and wrong.is_empty(), "seen %d, %s" % [seen, wrong.slice(0, 4)])


## A sculpted model built after the realm's pieces were eased, as the vault
## is when a heist's replay builds its realm, takes the models' share of the
## lift at once, not only at the next change of hour: eased before the vault
## was added, the live heist's vault kept the whole lift (M118, review I1).
func _models_eased_at_build(view: WorldView) -> void:
	var was := view.hour
	var other := 19 if view.look.hour != 19 else 12
	# The look moves to another hour without the view's easing pass, then the
	# realm is built again from the same replay.
	view.look.set_hour(other)
	view._static_key = ""
	view.show_replay(view.replay)
	var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.MODEL_EASE)
	var wrong := []
	var seen := 0
	var vault: Node = view._vault
	var found: Array = vault.find_children("*", "GeometryInstance3D", true, false) if vault != null else []
	if vault is GeometryInstance3D:
		found.append(vault)
	for n: Node in found:
		var m := (n as GeometryInstance3D).material_override as ShaderMaterial
		if m == null or m.shader == null or not m.shader.resource_path.ends_with("world_model.gdshader"):
			continue
		seen += 1
		for tint: String in MODEL_TINTS:
			var base := (MODEL_TINTS[tint] as Color).srgb_to_linear()
			var got: Variant = m.get_shader_parameter(tint)
			var lin := (got as Color).srgb_to_linear() if got is Color else Color(-1, -1, -1)
			if absf(lin.r - base.r * want) > 0.004 or absf(lin.g - base.g * want) > 0.004 \
					or absf(lin.b - base.b * want) > 0.004:
				wrong.append([n.name, tint, got, want])
	view.set_sky_hour(was)
	check.call("the vault, built after the realm's pieces were eased, takes the models' share "
			+ "of the lift at once, with no change of hour (M118, review I1)",
		seen >= 1 and wrong.is_empty(), "seen %d, %s" % [seen, wrong.slice(0, 4)])


## A place's batch of sculpted models (WorldModel.batch, joined once the
## frame is over) takes the models' share of the lift as it joins the world
## and at each change of hour, as the single models do: left out, a town's
## batched buildings kept the whole lift (3D1-WM1-buildings, M118).
func _batch_eased(view: WorldView) -> void:
	var batch := MeshInstance3D.new()
	batch.name = "TestModelBatch"
	var mat := ShaderMaterial.new()
	mat.shader = WORLD_MODEL_BATCH
	batch.material_override = mat
	var was := view.hour
	var wrong := []
	view.world.add_child(batch)
	for at: int in [-1, 19, 12]:
		if at >= 0:
			view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.MODEL_EASE)
		for tint: String in MODEL_TINTS:
			var base := (MODEL_TINTS[tint] as Color).srgb_to_linear()
			var got: Variant = mat.get_shader_parameter(tint)
			var lin := (got as Color).srgb_to_linear() if got is Color else Color(-1, -1, -1)
			if absf(lin.r - base.r * want) > 0.004 or absf(lin.g - base.g * want) > 0.004 \
					or absf(lin.b - base.b * want) > 0.004:
				wrong.append([at, tint, got, want])
	view.set_sky_hour(was)
	view.world.remove_child(batch)
	batch.free()
	check.call("a batch of sculpted models takes the models' share of the lift as it joins the "
			+ "world and at each hour (3D1-WM1-buildings, M118)", wrong.is_empty(), "%s" % [wrong.slice(0, 4)])


## The see-through marks on the ground (the realm view's zones, rings,
## sight, a figure's shadow blob) take the ground's share of the lift, as the
## meadow under them does: left at the whole lift, the Heart's vault zone and
## fallow plot glowed pink and the blobs paled, and realm_home read hazier
## than main (M101, the blind pick). A mark made before a change of hour
## follows the hour as the ground does; the see-through walls keep the lift,
## as the kit's pieces do.
func _marks_eased(view: WorldView) -> void:
	var wrong := []
	var was := view.hour
	var before := WorldView.clear_material(0.4)
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.GROUND_EASE)
		var made := WorldView.clear_material(0.4)
		for m: ShaderMaterial in [before, made]:
			var gain: Variant = m.get_shader_parameter("light_gain")
			var up: Variant = m.get_shader_parameter("sky_up")
			if gain == null or absf(float(gain) - want) > 0.001 \
					or not (up is Vector3 and (up as Vector3).is_equal_approx(view.look.sky_on_ground)):
				wrong.append([at, m == made, gain, want, up])
	view.set_sky_hour(was)
	check.call("the see-through marks on the ground take the ground's share of the lift at "
			+ "each hour, made before or after it changes (3D1-LL1-light, M101)",
		wrong.is_empty() and pow(WorldLook.lift_at(12, view.look.realm), -WorldLook.GROUND_EASE) < 0.9,
		str(wrong.slice(0, 4)))
	_marks_bounded()


## A mark made and dropped (a shock's ring, a figure's blob) leaves no entry
## behind in the look's list of marks: within one hour a long heist makes
## hundreds, and the list was pruned only at a change of hour (review, M101).
func _marks_bounded() -> void:
	for i in 500:
		WorldView.clear_material(0.8)
	var kept := WorldLook._marks.size()
	check.call("the look's list of see-through marks keeps no dropped mark beyond a small "
			+ "slack, within one hour (3D1-LL1-light, M101)", kept < 100, str(kept))


## The eased ground takes back the sky's own upward light, not the fill the
## toon light gets: that fill (the hemisphere's top times the ambient energy)
## stood under half the sky the meadow sees, so the ease left most of the
## lifted sky on it and grayed main's green meadow (M101). The look hands each
## eased material what the hemisphere gives an upward face (its colour five
## sixths of the way from below to above, at its strength), and the lifted rim
## is eased by the same share. The meadow's tufts, flowers and pebbles are
## MultiMeshes, and they are eased as the meadow is.
func _sky_up(view: WorldView) -> void:
	var grounds := [KIT_GROUND, LOOK_GROUND]
	var wrong := []
	var multi := 0
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var look := view.look
		var lift := WorldLook.lift_at(look.hour, look.realm)
		var hemi := RealmPalette.hemisphere_at(look.hour, look.realm)
		var up := (hemi[1] as Color).srgb_to_linear().lerp((hemi[0] as Color).srgb_to_linear(), 5.0 / 6.0) \
			* WorldLook.HEMI_STRENGTH * lift
		var want := Vector3(up.r, up.g, up.b)
		var gain := pow(lift, -WorldLook.GROUND_EASE)
		for g: GeometryInstance3D in view.statics.find_children("*", "GeometryInstance3D", true, false):
			var m := g.material_override as ShaderMaterial
			if m == null or m.shader not in grounds:
				continue
			if g is MultiMeshInstance3D:
				multi += 1
			var sky: Variant = m.get_shader_parameter("sky_up")
			var has: Variant = m.get_shader_parameter("light_gain")
			if not (sky is Vector3 and (sky as Vector3).distance_to(want) < 0.001) \
					or has == null or absf(float(has) - gain) > 0.001:
				wrong.append([at, g.name, sky, want, has, gain])
	view.set_sky_hour(was)
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var eases_sky := code.find("vec3 sky = sky_up.r < 0.0 ? look_fill : sky_up;") >= 0 \
		and code.find("(max(given - taken, least) + sky * up)") >= 0
	# The rim takes the lesser of the piece's share and the look's rim share
	# (M107): the ground's own share is the lesser, so it keeps it.
	var rim_rule := "SPECULAR_LIGHT \\+= [^;]*rim_strength \\* min\\(light_gain, look_rim_gain\\);"
	var eases_rim := RegEx.create_from_string(rim_rule).search(code) != null \
		and WorldLook.RIM_EASE <= WorldLook.GROUND_EASE
	check.call("an eased ground takes back the sky's own upward light (its hemisphere, at its strength and "
			+ "the lift) and the same share of the rim, its tufts and flowers too (M101)",
		wrong.is_empty() and multi > 0 and eases_sky and eases_rim,
		"%s multimeshes %d sky %s rim %s" % [wrong.slice(0, 4), multi, eases_sky, eases_rim])


## A second island on the same look (the planner's outer isles, StagePlan.
## outer) follows the hour as the first does: its meadow takes the ground
## ease and its light cards the hour's strength, not only the last island's.
func _second_isle(view: WorldView) -> void:
	var was := view.hour
	var isle := Node3D.new()
	view.statics.get_parent().add_child(isle)
	view.look.island(isle, Vector2i(10, 10), 4242, RealmPalette.of(view.look.realm))
	view.set_sky_hour(12)
	view.set_sky_hour(19)
	var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.GROUND_EASE)
	var meadow := isle.get_node_or_null("Meadow") as MeshInstance3D
	var gain: Variant = null
	if meadow != null and meadow.material_override is ShaderMaterial:
		gain = (meadow.material_override as ShaderMaterial).get_shader_parameter("light_gain")
	var first := view.statics.get_node_or_null(LookLightCards.NAME) as LookLightCards
	var second := isle.get_node_or_null(LookLightCards.NAME) as LookLightCards
	var ok := gain != null and absf(float(gain) - want) < 0.001 and first != null and second != null \
		and first.strength > 0.0 and is_equal_approx(first.strength, second.strength)
	check.call("a second island on the same look follows the hour: its meadow is eased and the first "
			+ "island's light cards keep the hour's strength (StagePlan's outer isles)", ok,
		"gain %s want %.3f cards %s %s" % [gain, want, str(first.strength) if first else "none",
			str(second.strength) if second else "none"])
	view.set_sky_hour(was)
	isle.free()


## The crew and the guards (creature models, creature_look.gdshaderinc) take
## a share of the realm's lift too, sun and sky alike: at its whole lift the
## Heart's noon bloomed their lit sides white in heist_close (M107). The look
## publishes the share while its world is drawn (lift^-FIGURE_EASE) and hands
## back 1 when it leaves. The share scales the sun itself, before a dim sun's
## eye boost reads its value, so a dusk figure gets main's boost and not the
## lifted sun's smaller one (the M107 review); the sky's share goes through AO,
## at its own share (look_figure_sky_gain, WorldLook.figure_sky_gain): the
## renderer's sky light grows faster than the lift, and taken back at the
## sun's share it still bloomed the figures' shade sides (M109 (2)).
## Only a figure standing in the lifted world takes it (the instance flag
## look_lifted, set by the look): a portrait or a bust drawn in its own
## viewport while a world is up keeps its full light.
func _figure_ease(view: WorldView) -> void:
	var declared := ProjectSettings.has_setting("shader_globals/look_figure_gain") \
		and ProjectSettings.has_setting("shader_globals/look_figure_sky_gain")
	var inc := FileAccess.get_file_as_string("res://world/creature_look.gdshaderinc")
	var start := inc.find("void light()")
	var body := inc.substr(start) if start >= 0 else ""
	var sun_at := body.find("float sun_l")
	var scaled := RegEx.create_from_string("vec3 sun = mix\\(LIGHT_COLOR[^;]*\\) \\* figure_gain\\(\\);").search(body)
	var uses := inc.find("global uniform float look_figure_gain;") >= 0 \
		and inc.find("instance uniform float look_lifted = 0.0;") >= 0 \
		and inc.find("return mix(1.0, look_figure_gain, look_lifted);") >= 0 \
		and inc.find("global uniform float look_figure_sky_gain;") >= 0 \
		and inc.find("return mix(1.0, look_figure_sky_gain, look_lifted);") >= 0 \
		and scaled != null and sun_at > scaled.get_start() and body.find("look_figure_gain") < 0
	var sky := []
	for f: String in ["creature", "creature_fur", "creature_glass"]:
		if FileAccess.get_file_as_string("res://world/%s.gdshader" % f).find("AO = figure_sky_gain();") < 0:
			sky.append(f)
	var wrong := []
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.FIGURE_EASE)
		var has := WorldLook.published_figure_gain
		if absf(has - want) > 0.001 or want >= 1.0:
			wrong.append([at, has, want])
		var hemi := RealmPalette.hemisphere_at(view.look.hour, view.look.realm)
		var sky_want := pow(WorldLook.figure_sky_gain(hemi[0], hemi[1],
			WorldLook.lift_at(view.look.hour, view.look.realm)), WorldLook.FIGURE_EASE)
		var sky_has := WorldLook.published_figure_sky_gain
		if absf(sky_has - sky_want) > 0.001 or sky_want >= 1.0:
			wrong.append([at, "sky", sky_has, sky_want])
	view.set_sky_hour(was)
	# The headless renderer reads no global back: the look's own code sets it.
	var look_code := FileAccess.get_file_as_string("res://world/world_look.gd")
	uses = uses and look_code.count("RenderingServer.global_shader_parameter_set(\"look_figure_gain\"") == 2 \
		and look_code.count("RenderingServer.global_shader_parameter_set(\"look_figure_sky_gain\"") == 2
	check.call("the crew and the guards take a share of the realm's lift, sun, sheen and sky alike, the "
			+ "share on the sun before its dusk boost (M107's white bloom in heist_close)",
		declared and uses and sky.is_empty() and wrong.is_empty(),
		"declared %s light %s unlit sky %s wrong %s" % [declared, uses, sky, wrong])
	_figure_flag(view)


## Who takes the figures' share: a figure added to the lifted world, one
## already in it, but not a portrait's figure in its own viewport inside it,
## nor a figure outside the world (the M107 review: the global dimmed the
## studio's portraits and busts while a world was up, and their caches kept
## them dim).
func _figure_flag(view: WorldView) -> void:
	var walker := CreatureModel.make(&"archivist")
	view.world.add_child(walker)
	var portrait := SubViewport.new()
	portrait.own_world_3d = true
	view.world.add_child(portrait)
	var sitter := CreatureModel.make(&"archivist")
	portrait.add_child(sitter)
	var outside := CreatureModel.make(&"archivist")
	tree.root.add_child(outside)
	var late := CreatureModel.make(&"archivist")
	walker.add_child(late)
	var got := {"walker": _flags(walker), "sitter": _flags(sitter), "outside": _flags(outside)}
	var all_lit: bool = not got.walker.is_empty() and got.walker.all(func(v: float) -> bool: return v == 1.0)
	var none_lit := true
	for k: String in ["sitter", "outside"]:
		none_lit = none_lit and not got[k].is_empty() and got[k].all(func(v: float) -> bool: return v == 0.0)
	check.call("only the figures standing in a lifted world take its share of the lift; a portrait's "
			+ "figure in its own viewport and a figure outside keep their full light (the M107 review)",
		all_lit and none_lit, "flags %s" % [got])
	walker.free()
	portrait.free()
	outside.free()


## Each drawn piece's look_lifted flag under a figure (0 when unset).
static func _flags(of: Node) -> Array[float]:
	var out: Array[float] = []
	for n: Node in of.find_children("*", "GeometryInstance3D", true, false):
		var v: Variant = (n as GeometryInstance3D).get_instance_shader_parameter("look_lifted")
		out.append(0.0 if v == null else float(v))
	return out


## The toon light's rim (the pink edge light on the kit's sunlit sides and
## roofs) takes the realm's lift back in full, as the figures do: scaled by
## the kit's own share (lift^-KIT_EASE, about 0.85 at the Heart) under the
## whole lift, it read about 1.5 times main's and sheened the roofs pink in
## heist_close (M107). The look publishes lift^-RIM_EASE while its world is
## drawn and hands back 1 when it leaves; the rim takes the lesser of it and
## the piece's light_gain, so the eased ground keeps its own lower share.
func _rim_ease(view: WorldView) -> void:
	var declared := ProjectSettings.has_setting("shader_globals/look_rim_gain")
	var inc := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var uses := inc.find("global uniform float look_rim_gain;") >= 0 \
		and RegEx.create_from_string(
			"SPECULAR_LIGHT \\+= [^;]*rim_strength \\* min\\(light_gain, look_rim_gain\\);").search(inc) != null
	var wrong := []
	var was := view.hour
	for at: int in [12, 19]:
		view.set_sky_hour(at)
		var lift := WorldLook.lift_at(view.look.hour, view.look.realm)
		var want := pow(lift, -WorldLook.RIM_EASE)
		var has := WorldLook.published_rim_gain
		if absf(has - want) > 0.001 or want >= 1.0 or want > pow(lift, -WorldLook.KIT_EASE):
			wrong.append([at, has, want])
	view.set_sky_hour(was)
	var look_code := FileAccess.get_file_as_string("res://world/world_look.gd")
	uses = uses and look_code.count("RenderingServer.global_shader_parameter_set(\"look_rim_gain\"") == 2
	check.call("the toon light's rim takes the realm's lift back, no more than the kit's own share (M107's "
			+ "pink sheen on the roofs in heist_close)", declared and uses and wrong.is_empty(),
		"declared %s rim %s wrong %s" % [declared, uses, wrong])

## The home's buildings (StageTown, under the view's layers, not its
## statics) take the kit's share of the lift too, when built and at each
## change of hour: missed, the realm view's pale barn and house kept the
## whole lift and read washed out beside main's (M101).
func town_eased(view: StageView, town: StageTown) -> void:
	var wrong := []
	var was := view.hour
	for at: int in [-1, 12, 19]:
		if at >= 0:
			view.set_sky_hour(at)
		var want := pow(WorldLook.lift_at(view.look.hour, view.look.realm), -WorldLook.KIT_EASE)
		for mi: MeshInstance3D in [town.houses, town.trim]:
			var m := mi.material_override as ShaderMaterial
			var gain: Variant = m.get_shader_parameter("light_gain") if m != null else null
			if gain == null or absf(float(gain) - want) > 0.001:
				wrong.append([at, mi.name, gain, want])
	view.set_sky_hour(was)
	check.call("the home's buildings take the kit's share of the lift when built and at each hour "
			+ "(KIT_EASE, 3D1-LL1-light, M101)", wrong.is_empty(), "wrong %s" % [wrong])
