class_name WorldModelBatchTests
extends RefCounted
## 3D1-WM1-buildings: the sculpted models' one batch (M119's draw calls) and
## its ground pieces (M121's second item), and how the mask pass
## (tools/render/mask_pass.gd) classes them. WorldModelTests runs these, on
## run.gd's one line for the world's buildings.

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _mask_classes()
	await _one_batch()
	await _batch_cap()
	await _sync_rebatch()
	await _batch_grounds()
	await _mask_unhide_freed()
	_mask_ground_batch()
	_ground_contact_square()


## The mask pass (tools/render/mask_pass.gd) classes the sculpted models as
## what they are (the review of c37dbc48, M119's third item): a building on
## the statics as a kit piece (mode 2: BUILDING on its tile), a ward or pylon
## under the pieces as PIECE, the vault and its parts as VAULT, a model's
## ground patch as ground (mode 1), and the home town's models as BUILDING,
## not hidden as a screen's layer.
func _mask_classes() -> void:
	var mp: RefCounted = load(ProjectSettings.globalize_path("res://").path_join("../tools/render/mask_pass.gd")).new()
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	_mask_ready(mp, view)
	var building: MeshInstance3D = null
	var piece: MeshInstance3D = null
	for n: Node in view.statics.find_children("*", "MeshInstance3D", true, false):
		if not WorldModel.is_model(n) or n == view._vault:
			continue
		if view._pieces.is_ancestor_of(n):
			piece = n if piece == null else piece
		elif building == null:
			building = n
	var got := {}
	var want := {
		"building": [2, -1], "building ground": [1, -1], "piece": [0, mp.PIECE],
		"piece ground": [1, -1], "vault": [0, mp.VAULT], "vault ground": [1, -1],
	}
	var nodes := {
		"building": building, "piece": piece, "vault": view._vault,
		"building ground": building.get_node_or_null("Ground") if building != null else null,
		"piece ground": piece.get_node_or_null("Ground") if piece != null else null,
		"vault ground": view._vault.get_node_or_null("Ground") if view._vault != null else null,
	}
	for k: String in nodes:
		got[k] = _mask_of(mp, nodes[k])
	view.queue_free()
	await tree.process_frame
	var stage := StageView.new()
	stage.size = Vector2(540, 960)
	tree.root.add_child(stage)
	stage.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	var town := StageTown.new(stage)
	var one: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2}]
	town.build(one, RealmPalette.of(stage.realm_type), [], {})
	await tree.process_frame
	_mask_ready(mp, stage)
	var models := WorldModelTests.town_models(town)
	var house: MeshInstance3D = models[0] if models.size() > 0 else null
	want["town house"] = [0, mp.BUILDING]
	want["town ground"] = [1, -1]
	got["town house"] = _mask_of(mp, house)
	got["town ground"] = _mask_of(mp, house.get_node_or_null("Ground") if house != null else null)
	stage.queue_free()
	await tree.process_frame
	var ok := true
	for k: String in want:
		ok = ok and got[k].size() == 2 and got[k][0] == want[k][0] and (want[k][1] < 0 or got[k][1] == want[k][1])
	check.call("the mask pass classes the sculpted models as what they are: a building as a kit piece, a ward "
			+ "or pylon as PIECE, the vault as VAULT, their ground patches as ground, the home town's houses as "
			+ "BUILDING (3D1-WM1-buildings, the review of c37dbc48)", ok,
			"want [mode, class] %s got %s" % [want, got])


## The home screen draws its sculpted models in one batch (M119's draw calls):
## the town's buildings and the vault in one draw under the world, its models
## kept for what reads them but not drawn (layers 0); a hidden vault leaves
## the batch; the mask pass draws the models again, each its own class.
func _one_batch() -> void:
	var stage := StageView.new()
	stage.size = Vector2(540, 960)
	tree.root.add_child(stage)
	stage.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	var town := StageTown.new(stage)
	var one: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2}]
	town.build(one, RealmPalette.of(stage.realm_type), [], {})
	await tree.process_frame
	var models := WorldModelTests.town_models(town)
	var house: MeshInstance3D = models[0] if models.size() > 0 else null
	var batches := _batches(stage)
	var held: Array = batches[0].get_meta(WorldModel.BATCH) if batches.size() == 1 else []
	var ok := batches.size() == 1 and batches[0].get_parent() == stage.world and house in held \
		and stage._vault in held and house.layers == 0 and stage._vault.layers == 0
	var detail := "batches %d, holds house %s vault %s, layers %s %s" % [batches.size(), house in held,
		stage._vault in held, house.layers if house else -1, stage._vault.layers]
	stage.show_vault(false)
	await tree.process_frame
	batches = _batches(stage)
	held = batches[0].get_meta(WorldModel.BATCH) if batches.size() == 1 else []
	ok = ok and batches.size() == 1 and house in held and not stage._vault in held
	detail += "; vault hidden: batches %d, holds vault %s" % [batches.size(), stage._vault in held]
	stage.show_vault(true)
	await tree.process_frame
	var mp: RefCounted = load(ProjectSettings.globalize_path("res://").path_join("../tools/render/mask_pass.gd")).new()
	_mask_ready(mp, stage)
	mp.call("_unbatch")
	batches = _batches(stage)
	ok = ok and batches.size() == 1 and not batches[0].visible and house.layers == 1 and stage._vault.layers == 1
	detail += "; mask pass: batch shown %s, layers %s %s" % [str(batches[0].visible) if batches.size() == 1 else "none",
		house.layers if house else -1, stage._vault.layers]
	check.call("the home screen draws its town's sculpted buildings and its vault in one batch under the world, "
			+ "a hidden vault left out, and the mask pass draws each model again (3D1-WM1-buildings, M119's "
			+ "draw calls)", ok, detail)
	stage.queue_free()
	await tree.process_frame


## Review of 3D1-WM1-buildings: the batch holds at most BATCH_MAX shown
## models. A hidden one takes no place in it, and a model the batch no longer
## holds (pushed past the cap) is drawn by the camera again, never left
## unseen at layers 0.
func _batch_cap() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var all: Array[MeshInstance3D] = []
	for i in WorldModel.BATCH_MAX + 1:
		var b := WorldModel.building("hearth", "heart", BuildingKit.MID)
		b.position = Vector3(i * 2.0, 0, 0)
		root.add_child(b)
		all.append(b)
	all[0].visible = false
	var out := WorldModel.batch(root)
	var held: Array = out.get_meta(WorldModel.BATCH) if out != null else []
	var ok := held.size() == WorldModel.BATCH_MAX and not all[0] in held
	var detail := "hidden first: holds %d, holds the hidden one %s" % [held.size(), all[0] in held]
	all[0].visible = true
	var extra := WorldModel.building("hearth", "heart", BuildingKit.MID)
	root.add_child(extra)
	root.move_child(extra, 0)
	all.append(extra)
	out = WorldModel.batch(root)
	held = out.get_meta(WorldModel.BATCH) if out != null else []
	var lost := 0
	for b: MeshInstance3D in all:
		if not b in held and b.layers == 0:
			lost += 1
	ok = ok and lost == 0 and held.size() == WorldModel.BATCH_MAX
	detail += "; %d shown: holds %d, unseen outside the batch %d" % [all.size(), held.size(), lost]
	check.call("a batch holds at most %d shown models, a hidden one takes no place in it, and a model it lets go "
			% WorldModel.BATCH_MAX + "is drawn again, never left unseen (review of 3D1-WM1-buildings)", ok, detail)
	root.queue_free()
	await tree.process_frame


## Review of 3D1-WM1-buildings: a sync asks for no new batch while the
## pylons, the wards and the vault stand as they were; a vault that moves or
## opens asks for one.
func _sync_rebatch() -> void:
	var stage := StageView.new()
	stage.size = Vector2(540, 960)
	tree.root.add_child(stage)
	stage.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	await tree.process_frame
	await tree.process_frame
	FxGround.pieces(stage)
	var idle := stage.world.has_meta(WorldModel.BATCH_DUE)
	var detail := "unchanged sync asks %s" % idle
	stage._vault.position += Vector3(1, 0, 0)
	FxGround.pieces(stage)
	var moved := stage.world.has_meta(WorldModel.BATCH_DUE)
	await tree.process_frame
	WorldModel.set_open(stage._vault, not stage._vault.get_meta("open", false))
	FxGround.pieces(stage)
	var opened := stage.world.has_meta(WorldModel.BATCH_DUE)
	detail += "; moved vault asks %s; opened vault asks %s" % [moved, opened]
	check.call("a sync asks for no new batch while the pylons, wards and vault are as they were, and asks for "
			+ "one when the vault moves or opens (review of 3D1-WM1-buildings)", not idle and moved and opened, detail)
	stage.queue_free()
	await tree.process_frame


## M121's second item: the batch keeps its models' ground pieces drawn (the
## contact, worn and thrown patches main draws under each sculpted building,
## Q12's shadowed feet), all of them in one more draw under the batch, lit
## by the models' own sun; the mask pass hides it with the batch and draws
## each ground piece again.
func _batch_grounds() -> void:
	var stage := StageView.new()
	stage.size = Vector2(540, 960)
	tree.root.add_child(stage)
	stage.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	var town := StageTown.new(stage)
	var two: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2},
		{"kind": "storehouse", "at": Vector2i(6, 3), "side": 2, "level": 1}]
	town.build(two, RealmPalette.of(stage.realm_type), [], {})
	await tree.process_frame
	var batches := _batches(stage)
	var held: Array = batches[0].get_meta(WorldModel.BATCH) if batches.size() == 1 else []
	var ground: MeshInstance3D = null
	if batches.size() == 1:
		for c: Node in batches[0].get_children():
			if c is MeshInstance3D and c.name == "GroundBatch":
				ground = c
	var quads := 0
	if ground != null and ground.mesh != null:
		quads = (ground.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 4
	var sun: Variant = null
	var want_sun: Variant = null
	if ground != null and held.size() > 0:
		sun = (ground.material_override as ShaderMaterial).get_shader_parameter("sun")
		var g0 := (held[0] as Node).get_node_or_null("Ground") as MeshInstance3D
		want_sun = (g0.material_override as ShaderMaterial).get_shader_parameter("sun") if g0 else null
	var ok: bool = ground != null and ground.layers == 1 and ground.is_visible_in_tree() and held.size() >= 3 \
		and quads == held.size() and sun != null and sun == want_sun
	var detail := "ground batch %s, layers %s, quads %d for %d held, sun %s want %s" % [ground != null,
		ground.layers if ground else -1, quads, held.size(), sun, want_sun]
	var mp: RefCounted = load(ProjectSettings.globalize_path("res://").path_join("../tools/render/mask_pass.gd")).new()
	_mask_ready(mp, stage)
	mp.call("_unbatch")
	var each := 0
	for b: MeshInstance3D in held:
		var g := b.get_node_or_null("Ground") as MeshInstance3D
		if g != null and g.layers == 1:
			each += 1
	ok = ok and ground != null and not ground.is_visible_in_tree() and each == held.size()
	detail += "; mask pass: ground batch shown %s, ground pieces drawn %d" % [ground.is_visible_in_tree() if ground \
		else false, each]
	check.call("the batch keeps its models' ground pieces drawn, in one more draw lit by their sun, and the mask "
			+ "pass draws each ground piece again (3D1-WM1-buildings, M121's second item)", ok, detail)
	stage.queue_free()
	await tree.process_frame


## M121's third item: the mask pass shows again what it hid, though a node of
## them was freed meanwhile (the batch, rebuilt while the world was hidden),
## and goes on to the rest, with no error.
func _mask_unhide_freed() -> void:
	var mp: RefCounted = load(ProjectSettings.globalize_path("res://").path_join("../tools/render/mask_pass.gd")).new()
	var root := Node3D.new()
	tree.root.add_child(root)
	var nodes: Array = []
	for i in 3:
		var n := MeshInstance3D.new()
		n.visible = false
		root.add_child(n)
		nodes.append(n)
	(nodes[1] as Node).free()
	mp.call("_unhide", nodes)
	var ok: bool = (nodes[0] as Node3D).visible and (nodes[2] as Node3D).visible
	check.call("the mask pass shows again what it hid though one of them was freed meanwhile (3D1-WM1-buildings, "
			+ "M121's third item)", ok, "first shown %s, last shown %s" % [(nodes[0] as Node3D).visible,
			(nodes[2] as Node3D).visible])
	root.queue_free()
	await tree.process_frame


func _batches(view: WorldView) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for n: Node in view.world.find_children("*", "MeshInstance3D", true, false):
		if n.has_meta(WorldModel.BATCH) and not n.is_queued_for_deletion():
			out.append(n as MeshInstance3D)
	return out


func _mask_ready(mp: RefCounted, view: WorldView) -> void:
	mp.set("tree", tree)
	mp.set("view", view)
	mp.set("holder", view)
	var sh := Shader.new()
	sh.code = mp.SHADER
	mp.set("_shader", sh)
	mp.call("_tile_texture")


## The [mode, class] the mask pass gives `g`, or [] when it hid `g` or left
## its material as it was.
func _mask_of(mp: RefCounted, g: GeometryInstance3D) -> Array:
	if g == null:
		return []
	mp.call("_classify", g)
	var m := g.material_override as ShaderMaterial
	if not g.visible or m == null or m.shader != mp.get("_shader"):
		return []
	return [int(m.get_shader_parameter("mode")), int(Vector3(m.get_shader_parameter("code")).x)]


## M121 (2): the mask pass takes the batch's ground pieces as ground, as it
## takes each model's own ground piece, not as the building above them, so
## Q12 measures the ground under a building's foot and finds its shadow.
func _mask_ground_batch() -> void:
	var mp: RefCounted = load(ProjectSettings.globalize_path("res://").path_join("../tools/render/mask_pass.gd")).new()
	var paths := [WorldModel.GROUND_BATCH_SHADER.resource_path, "res://world/world_model_ground.gdshader"]
	var got := []
	for p: String in paths:
		got.append(mp.has_method("_ground_piece") and bool(mp.call("_ground_piece", p)))
	var other: bool = mp.has_method("_ground_piece") and bool(mp.call("_ground_piece", "res://world/world_model.gdshader"))
	check.call("the mask pass takes the batch's ground pieces as ground, as each model's own, and not the model "
			+ "itself (3D1-WM1-buildings, M121's second item)", got == [true, true] and not other,
			"batch %s, single %s, model %s" % [got[0], got[1], other])


## M121's second item (Q12): a sculpted building's contact patch follows its
## square footprint, so the ground just past the footprint's corner, which
## the camera sees in front of the building, is darkened as a kit building's
## was; it does not spread along the sides into a halo. Both ground shaders
## take the patch's shape from WorldModel, the single piece and the batch.
func _ground_contact_square() -> void:
	var corner := WorldModel.ground_contact(Vector2(1.0, 1.0), 1.0)
	var side := WorldModel.ground_contact(Vector2(1.5, 0.0), 1.0)
	var inside := WorldModel.ground_contact(Vector2(0.5, 0.7), 1.0)
	var single := WorldModel._ground(1.6, 1.0)
	var gm := single.material_override as ShaderMaterial
	var shaders := true
	for sh: Shader in [WorldModel.GROUND, WorldModel.GROUND_BATCH_SHADER]:
		shaders = shaders and sh.code.contains("uniform float contact_box") \
				and sh.code.contains("uniform float contact_round") and sh.code.contains("uniform vec2 contact_fade")
	var set_ok: bool = is_equal_approx(float(gm.get_shader_parameter("contact_box")), WorldModel.CONTACT_BOX) \
			and is_equal_approx(float(gm.get_shader_parameter("contact_round")), WorldModel.CONTACT_ROUND) \
			and gm.get_shader_parameter("contact_fade") == WorldModel.CONTACT_FADE
	single.free()
	check.call("a sculpted building's contact patch follows its square footprint: dark just past the corner, "
			+ "none along the side (3D1-WM1-buildings, M121's second item, Q12)",
			corner >= 0.5 and side == 0.0 and inside == 1.0 and shaders and set_ok,
			"corner %.2f, side %.2f, inside %.2f, shaders %s, material %s" % [corner, side, inside, shaders, set_ok])
