class_name WorldModelTests
extends RefCounted
## 3D1-WM1-hero-piece (docs/art/3d-quality/hero-piece.md, task H): the Vault
## is the sculpted, painted model exported by tools/art/world/export_world.mjs
## to client/art/world/, loaded in place of the assembled one, in the heist
## (its FULL level) and at home (MID), its foot on the ground at its tile.
## One soft painted look (D16), no outline; a ground piece under it; within
## the brief's budget of triangles and draw calls.

const FULL_SOURCE := "res://art/world/vault.glb"
const MID_SOURCE := "res://art/world/vault_mid.glb"
## The brief's budgets: triangles per level, and draws no more than the
## assembled vault's (its mesh and its outline pass).
const FULL_TRIS := 1800
const MID_TRIS := 700
const DRAWS := 2
## The hero piece's vault (D20 measures the growth from it): its height and
## its foot's half-width, in metres.
const OLD_HEIGHT := 1.6
const OLD_FOOT := 0.96

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


## The assembled realm kit's tests run here too, on run.gd's one line for
## the world's buildings: run.gd stands at its 1000-line limit.
func run() -> void:
	KitTests.new(check).run()
	KitPropsTests.new(check).run()
	await _heist()
	await _home()
	_open_and_levels()
	_vault_size()
	_vault_drum()
	_no_lods()
	_realm_tint()
	_sculpted_kinds()
	_hand_over()
	_dress_kept()
	_well_lamp_on_pad()
	_form_shade()
	_sky_rim()
	_shadow_turns_not()
	_pieces()
	await _heist_pieces()
	await _heist_buildings()
	await _home_town()
	await _sky_hour()
	await _home_sky_hour()
	await _rings_show_through()
	await _mask_classes()
	await _one_batch()
	await _batch_cap()
	await _sync_rebatch()
	await _batch_grounds()
	await _mask_unhide_freed()
	_mask_ground_batch()
	_ground_contact_square()


## The loaded model under a view's vault (or the vault itself), or null.
static func loaded(vault: Node3D) -> Node3D:
	if vault == null:
		return null
	if str(vault.get_meta("model", "")) != "":
		return vault
	for n: Node in vault.find_children("*", "Node3D", true, false):
		if str(n.get_meta("model", "")) != "":
			return n
	return null


## The world-space box of every visible mesh under a node.
static func box(node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var all: Array[Node] = [node]
	all.append_array(node.find_children("*", "MeshInstance3D", true, false))
	for n: Node in all:
		var mi := n as MeshInstance3D
		if mi == null:
			continue
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


## The visible meshes under a node: each is one draw (no next pass allowed).
static func visible_meshes(node: Node3D) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var all: Array[Node] = [node]
	all.append_array(node.find_children("*", "MeshInstance3D", true, false))
	for n: Node in all:
		if not n is MeshInstance3D:
			continue
		var mi := n as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			out.append(mi)
	return out


static func tris(mesh: Mesh) -> int:
	var t := 0
	var am := mesh as ArrayMesh
	if am == null:
		return 0
	for s: int in am.get_surface_count():
		var n := am.surface_get_array_index_len(s)
		t += (n if n > 0 else am.surface_get_array_len(s)) / 3
	return t


## The model's own triangles (its body, the model's node itself; the ground
## piece is one quad).
static func body_tris(model: Node3D) -> int:
	var body := model as MeshInstance3D
	return tris(body.mesh) if body != null and body.mesh != null else -1


## The body's own world box (without the ground piece's flat quad).
static func body_box(model: Node3D) -> AABB:
	var body := model as MeshInstance3D
	return body.global_transform * body.get_aabb() if body != null and body.mesh != null else AABB()


## Whether any visible mesh draws a second pass (an outline) or casts into
## the shadow map (D4: the ground piece paints the thrown shadow).
static func extra_passes(model: Node3D) -> bool:
	for mi: MeshInstance3D in visible_meshes(model):
		var m := mi.material_override
		if m == null or m.next_pass != null:
			return true
		if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			return true
	return false


## What the test reads off a view: the loaded model, its level, its foot
## against the ground at the vault's tile, its draws and triangles.
func _read(view: WorldView) -> Dictionary:
	var v: Dictionary = view.replay.vault() if view.replay != null else {}
	var ground := view.world_at(v["at"]).y if v.has("at") else 0.0
	var model := loaded(view._vault)
	var b := box(view._vault) if view._vault != null else AABB()
	var out := {"model": str(model.get_meta("model", "")) if model != null else "", "foot": b.position.y - ground,
		"size": b.size, "draws": -1, "tris": -1, "ground": false, "extra": true}
	if model != null:
		out["draws"] = visible_meshes(model).size()
		out["tris"] = body_tris(model)
		out["ground"] = model.find_child("Ground", true, false) != null
		out["extra"] = extra_passes(model)
	return out


func _ok(r: Dictionary, source: String, budget: int) -> bool:
	return r["model"] == source and absf(float(r["foot"])) < 0.03 and (r["size"] as Vector3).y > 0.8 \
		and int(r["draws"]) > 0 and int(r["draws"]) <= DRAWS and int(r["tris"]) > 0 and int(r["tris"]) <= budget \
		and r["ground"] and not r["extra"]


func _heist() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	var r := _read(view)
	# The audit's mask tool reads the vault's screen box off the view's vault
	# node (tools/render/mask_pass.gd, _bounds_of): it is the body itself.
	var vi := view._vault as VisualInstance3D
	check.call("the heist's Vault node is the model's body, a VisualInstance3D whose own box is the building's, so the "
			+ "audit's mask tool can read its bounds (3D1-WM1-hero-piece)",
			vi != null and vi.get_aabb().size.y > 0.8 and vi.get_aabb().size.x < 3.0, "%s" % [view._vault])
	check.call("the heist's Vault is the sculpted model at its FULL level (client/art/world/vault.glb), its foot on the "
			+ "ground at its tile, on its ground piece, in at most %d draws and %d triangles, soft with no outline "
			% [DRAWS, FULL_TRIS] + "(3D1-WM1-hero-piece)", _ok(r, FULL_SOURCE, FULL_TRIS), "%s" % [r])
	view.queue_free()
	await tree.process_frame


func _home() -> void:
	StageFixtures.realm(App.services)
	var screen: RealmScreen = load("res://scenes/realm.tscn").instantiate()
	tree.root.add_child(screen)
	await tree.process_frame
	StageFixtures.realm(App.services)
	await tree.process_frame
	var r := _read(screen.view)
	check.call("the realm at home shows the Vault model at its MID level (client/art/world/vault_mid.glb), its foot on "
			+ "the ground at its tile, in at most %d draws and %d triangles (3D1-WM1-hero-piece)" % [DRAWS, MID_TRIS],
			_ok(r, MID_SOURCE, MID_TRIS), "%s" % [r])
	screen.queue_free()
	await tree.process_frame


## The open Vault swings its lid back and shows its hoard, at both levels,
## each within its budget; the look is the soft one only (D16).
func _open_and_levels() -> void:
	var ok := true
	var detail := []
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		var budget := FULL_TRIS if level == BuildingKit.FULL else MID_TRIS
		var shut := WorldModel.vault(false, "heart", level)
		var open := WorldModel.vault(true, "heart", level)
		# Measured in the tree: boxes and visibility are the world's.
		tree.root.add_child(shut)
		tree.root.add_child(open)
		var ts := body_tris(shut)
		var to := body_tris(open)
		# The bodies' boxes (the ground piece is a flat quad around them).
		var bs := body_box(shut)
		var bo := body_box(open)
		# The lid swings back past the drum: the open model reaches further behind.
		var swung := bo.position.z < bs.position.z - 0.3
		var good := ts > 0 and to > ts and ts <= budget and to <= budget and swung and bool(open.get_meta("open")) \
			and not bool(shut.get_meta("open")) and not extra_passes(shut) and not extra_passes(open) \
			and visible_meshes(shut).size() <= DRAWS and visible_meshes(open).size() <= DRAWS
		WorldModel.set_open(shut, true)
		good = good and body_tris(shut) == to
		ok = ok and good
		detail.append("level %d: tris %d/%d (<= %d), back %.2f/%.2f, draws %d/%d" % [level, ts, to, budget,
			bs.position.z, bo.position.z, visible_meshes(shut).size(), visible_meshes(open).size()])
		shut.free()
		open.free()
	check.call("the open Vault swings its lid back and shows its hoard at both levels, FULL within %d triangles and MID "
			% FULL_TRIS + "within %d, in one soft look with no outline (3D1-WM1-hero-piece)" % MID_TRIS, ok,
			", ".join(detail))


## D20: the vault, the objective, is the realm's largest building. It grows
## about 1.6 times from the hero piece's (1.6 m tall, its foot 0.96 m from its
## centre) in its upper part: taller than 1.5 times that, wider than every
## other sculpted kind and taller than every broad one (the spires, the star
## well and the guardian post, are slim towers), while its foot stays on its
## tile so the crew's lanes stay open. Its thrown shadow follows its height.
func _vault_size() -> void:
	var ok := WorldModel.VAULT_HEIGHT >= 1.5 * OLD_HEIGHT
	var detail := ["shadow height %.2f" % WorldModel.VAULT_HEIGHT]
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		var v := WorldModel.vault(false, "heart", level)
		tree.root.add_child(v)
		var vb := body_box(v)
		var foot := 0.0
		for p: Vector3 in v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y < 0.25:
				foot = maxf(foot, maxf(absf(p.x), absf(p.z)))
		var good := vb.size.y >= 1.5 * OLD_HEIGHT and foot <= OLD_FOOT and absf(vb.position.y) < 0.05 \
			and absf(vb.size.y - WorldModel.VAULT_HEIGHT) < 0.3
		for kind: String in WorldModel.KINDS:
			var b := WorldModel.building(kind, "heart", level)
			tree.root.add_child(b)
			var bb := body_box(b)
			good = good and vb.size.x > bb.size.x and vb.size.z > bb.size.z
			if float(WorldModel.KINDS[kind]["height"]) < 3.0:
				good = good and vb.size.y > bb.size.y
			b.free()
		ok = ok and good
		detail.append("level %d: height %.2f, width %.2f, foot %.2f" % [level, vb.size.y, vb.size.x, foot])
		v.free()
	check.call("the Vault is the realm's largest building: over 1.5 times the hero piece's height, wider than "
			+ "every other sculpted kind and taller than every broad one, its foot still on its tile and its "
			+ "thrown shadow as tall as it (3D1-WM1-buildings, D20)", ok, ", ".join(detail))


## M121 (1): the dome sits on its drum, not over it. Seen from the front the
## dome (its rim) is at most about 1.15 times as wide as the drum at its
## middle height, so the drum carries it as a tower carries its roof.
func _vault_drum() -> void:
	var ok := true
	var detail := []
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		var v := WorldModel.vault(false, "heart", level)
		var drum := 0.0
		var dome := 0.0
		for p: Vector3 in v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y > 0.85 and p.y < 1.15:
				drum = maxf(drum, absf(p.x))
			elif p.y >= 1.15:
				dome = maxf(dome, absf(p.x))
		var ratio := dome / drum if drum > 0.0 else 99.0
		ok = ok and ratio <= 1.15
		detail.append("level %d: dome %.2f, drum %.2f, ratio %.2f" % [level, dome, drum, ratio])
		v.free()
	check.call("the Vault's dome is at most 1.15 times as wide as its drum at mid height, so the drum carries "
			+ "it (3D1-WM1-buildings, M121)", ok, ", ".join(detail))


## The models are already cut to their budgets, so the importer must not cut
## them further: its own levels of detail took the MID lid away when the
## vault stood small on the screen at home (round 3).
func _no_lods() -> void:
	var ok := true
	var detail := []
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		for open: bool in [false, true]:
			var v := WorldModel.vault(open, "heart", level)
			var mesh := v.mesh
			var lods := 0
			for s: int in mesh.get_surface_count():
				var surf: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), s)
				lods += (surf.get("lods", []) as Array).size()
			ok = ok and lods == 0
			detail.append("level %d %s: %d lods" % [level, "open" if open else "shut", lods])
			v.free()
	check.call("the sculpted Vault keeps its whole mesh at every distance: no importer levels of detail "
			+ "(3D1-WM1-hero-piece)", ok, ", ".join(detail))


## One bake, tinted in the game: the realm's wall, roof and glow colours go
## to the mask's channels.
func _realm_tint() -> void:
	var v := WorldModel.vault(false, "tidehold")
	var m := WorldModel.surface_material(v)
	var style := KitStyle.of("tidehold")
	var ok := m != null and Color(m.get_shader_parameter("roof")).is_equal_approx(style["roof"]) \
		and Color(m.get_shader_parameter("wall")).is_equal_approx(style["wall"]) \
		and Color(m.get_shader_parameter("glow_colour")).is_equal_approx(style["accent"]) \
		and m.get_shader_parameter("mask") != null
	check.call("one bake serves every realm: the Vault's wall, roof and glow take the realm's colours through its "
			+ "tint mask (3D1-WM1-hero-piece)", ok, "%s" % [m])
	v.free()


## Task 5: each of the slice's other kinds loads its sculpted model at its
## first look, at FULL and MID, within the card's budgets, tinted to the
## realm, one soft look over a ground piece; the later looks stay the kit's.
func _sculpted_kinds() -> void:
	var ok := WorldModel.KINDS.size() > 0
	var detail := []
	for kind: String in WorldModel.KINDS:
		ok = ok and WorldModel.sculpted(kind, 1) and WorldModel.sculpted(kind, WorldModel.LAST_LEVEL) \
			and not WorldModel.sculpted(kind, WorldModel.LAST_LEVEL + 1)
		for level: int in [BuildingKit.FULL, BuildingKit.MID]:
			var budget := FULL_TRIS if level == BuildingKit.FULL else MID_TRIS
			var b := WorldModel.building(kind, "tidehold", level)
			tree.root.add_child(b)
			var t := body_tris(b)
			var bb := body_box(b)
			var m := WorldModel.surface_material(b)
			var want: Array = BuildingKit.look(1, RealmPalette.of("tidehold"))
			var good := t > 0 and t <= budget and absf(bb.position.y) < 0.05 and bb.size.y > 0.5 \
				and b.find_child("Ground", true, false) != null and not extra_passes(b) \
				and visible_meshes(b).size() <= DRAWS and m != null \
				and Color(m.get_shader_parameter("wall")).is_equal_approx(want[0]) \
				and Color(m.get_shader_parameter("roof")).is_equal_approx(want[1])
			ok = ok and good
			detail.append("%s level %d: tris %d (<= %d), foot %.2f, height %.2f" % [kind, level, t, budget,
				bb.position.y, bb.size.y])
			b.free()
	check.call("the slice's sculpted kinds load at FULL and MID within the card's triangles, in the realm's "
			+ "colours over a ground piece, and their later looks stay the kit's (3D1-WM1-buildings)", ok,
			", ".join(detail))


## The kit hands a sculpted kind over to the view when its layer asks, and
## assembles everything else as before.
func _hand_over() -> void:
	var layer := Geo.new()
	WorldModel.ask(layer)
	var kind: String = WorldModel.KINDS.keys()[0]
	var colours := RealmPalette.of("heart")
	var taken := WorldModel.take(layer, kind, Vector3(3, 0, 5), 2, 1, colours, PI / 2)
	var later := WorldModel.take(layer, kind, Vector3(1, 0, 1), 2, WorldModel.LAST_LEVEL + 1, colours, 0.0)
	var other := WorldModel.take(layer, "library", Vector3(1, 0, 1), 2, 1, colours, 0.0)
	var plain := Geo.new()
	var unasked := WorldModel.take(plain, kind, Vector3(1, 0, 1), 2, 1, colours, 0.0)
	var placed := WorldModel.placed(layer)
	var ok := taken and not later and not other and not unasked and placed.size() == 1 \
		and placed[0].transform.origin.is_equal_approx(Vector3(3, 0, 5)) \
		and str(placed[0].get_meta("kind")) == kind
	check.call("a layer that asks gets the sculpted kinds handed over, placed and turned as the kit would; "
			+ "other kinds, later looks and layers that did not ask stay the kit's (3D1-WM1-buildings)", ok,
			"taken %s later %s other %s unasked %s placed %d" % [taken, later, other, unasked, placed.size()])
	for b: MeshInstance3D in placed:
		b.free()


## The kit's dress stays round a sculpted building (blind4's "life"): the
## lamp post by the door and its warm light, the hearth's chimney smoke, and
## from level 3 the flag on the roof, drawn on the kit's layers where the kit
## drew them (turned with the building), while the model draws the body.
func _dress_kept() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var r: Dictionary = {}
	for yaw: float in [0.0, PI / 2.0]:
		for lvl: int in [1, 3]:
			var g := Geo.new()
			var d := Geo.new()
			var p := Geo.new()
			WorldModel.ask(g)
			var mid := Vector3(3, 0, 5)
			BuildingKit.build(g, "hearth", mid, 2, lvl, colours, d, p, yaw)
			var pts := PackedVector3Array()
			for layer: Geo in [g, d, p]:
				var m := layer.mesh()
				if m != null:
					pts.append_array(m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
			var turn := Basis(Vector3.UP, yaw)
			var lamp := mid + turn * (Vector3(0.48, 0.44, 0.46) * unit)
			var near_lamp := false
			var top := -INF
			var flag_pole := false
			var pole := mid + turn * (Vector3(-0.32, 0.0, -0.22) * unit)
			for v: Vector3 in pts:
				near_lamp = near_lamp or v.distance_to(lamp) < 0.08
				top = maxf(top, v.y)
				flag_pole = flag_pole or (Vector2(v.x - pole.x, v.z - pole.z).length() < 0.05 and v.y > 1.2)
			var models := WorldModel.placed(g)
			r["%d/%d" % [int(yaw > 0.1), lvl]] = [near_lamp, top, flag_pole, models.size()]
			for b: MeshInstance3D in models:
				b.free()
	var ok := true
	for k: String in r:
		var e: Array = r[k]
		# The model's chimney cap tops out at 1.08 units; the smoke rises above it.
		ok = ok and e[0] and float(e[1]) > 1.12 * unit and e[3] == 1
		ok = ok and (e[2] if k.ends_with("/3") else not e[2])
	check.call("a sculpted hearth keeps the kit's lamp post and warm light by its door, its chimney's smoke and, "
			+ "from level 3, its roof flag, turned with it (3D1-WM1-buildings)", ok, str(r))


## The star well's lamp post stands on its paved pad (M121's second item,
## realm_home): the kit's corner spot (0.48, 0.46) lies past the pad's
## octagon (apothem 0.58), on the grass, so the lamp's foot, not the well's,
## set where the well stands. On the pad it stands inside its edge, its foot
## on the flagstones and its warm light on them; other kinds keep the corner.
func _well_lamp_on_pad() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var r: Dictionary = {}
	for kind: String in ["star_well", "hearth"]:
		var g := Geo.new()
		var d := Geo.new()
		var p := Geo.new()
		BuildingKit._dress_model(g, kind, Vector3.ZERO, 2, 1, colours, d, p, 0.0, BuildingKit.MID)
		var foot := Vector2(INF, INF)
		for layer: Geo in [g, d, p]:
			var m := layer.mesh()
			if m == null:
				continue
			for v: Vector3 in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				# The lamp's head: the lit box at 0.44 to 0.52 units up.
				if v.y > 0.4 * unit and v.y < 0.6 * unit and absf(v.x) > 0.2 * unit and v.z > 0.2 * unit:
					foot = Vector2(minf(foot.x, v.x), minf(foot.y, v.z))
		var at := (foot + Vector2(0.035, 0.035) * unit) / unit
		# Its distance out along the octagon's diagonal face.
		r[kind] = [snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf((at.x + at.y) / sqrt(2.0), 0.01)]
	var well: Array = r["star_well"]
	var hearth: Array = r["hearth"]
	var ok := float(well[2]) < 0.56 and maxf(well[0], well[1]) < 0.56
	ok = ok and absf(float(hearth[0]) - 0.48) < 0.02 and absf(float(hearth[1]) - 0.46) < 0.02
	check.call("the star well's lamp post stands on its octagonal pad, inside its edge; "
			+ "other kinds keep the kit's corner (3D1-WM1-buildings, M121)", ok, str(r))


## The vault's sheet line 1 (the review of c37dbc48: its outline weak
## against the grass on the shade side): a sculpted model's edge turned from
## the sun takes a cool rim of the sky's light, only at the grazing edge, so
## its outline holds against its own shadow on the grass while the middle of
## the shade side stays as dark as form_shade makes it.
func _sky_rim() -> void:
	var code := FileAccess.get_file_as_string("res://world/world_model.gdshaderinc")
	var found := -1.0
	var re := RegEx.create_from_string("uniform float sky_rim[^=;]*=\\s*([0-9.]+)")
	var hit := re.search(code)
	if hit != null:
		found = hit.get_string(1).to_float()
	# Grazing only (a fresnel power of 3 or more), on the side turned from the
	# sun only, from the sky's own fill.
	var edge := RegEx.create_from_string("sky_edge\\s*=\\s*pow\\(1\\.0 - clamp\\(dot\\(NORMAL, VIEW\\)[^;]*\\),\\s*[3-9]")
	var ok := found >= 0.1 and found <= 2.0 and edge.search(code) != null \
		and code.contains("(1.0 - smoothstep(-0.2, 0.35, ndl))") and code.contains("look_fill * sky_edge")
	check.call("a sculpted model's edge turned from the sun takes a cool rim of the sky (sky_rim %.2f), "
			% found + "grazing only, so its outline holds against its shadow on the grass "
			+ "(3D1-WM1-buildings, the review of c37dbc48)", ok, "sky_rim %.2f" % found)

## The route's first condition: a main form's side turned from the sun reads
## clearly darker than its lit side, so the sky's fill (which lights every
## side alike) is partly taken back there, as the toon light does for the
## kit (the look's global `look_fill`).
func _form_shade() -> void:
	var shader: Shader = WorldModel.SHADER
	# The sculpted look is one include, shared by a model's own shader and the batch's.
	const INC := "res://world/world_model.gdshaderinc"
	var both: bool = shader.code.contains('#include "%s"' % INC) \
		and (WorldModel.BATCH_SHADER as Shader).code.contains('#include "%s"' % INC)
	var code := shader.code + FileAccess.get_file_as_string(INC)
	# Read from the source: the headless renderer gives no uniform defaults.
	var found := -1.0
	var re := RegEx.create_from_string("uniform float form_shade[^=;]*=\\s*([0-9.]+)")
	var hit := re.search(code)
	if hit != null:
		found = hit.get_string(1).to_float()
	var ok := both and found >= 0.5 and code.contains("global uniform vec3 look_fill") \
		and code.contains("DIFFUSE_LIGHT -=")
	check.call("the sculpted buildings take part of the sky fill back on sides turned from the sun "
			+ "(form_shade %.2f), so a main form's shade side reads darker than its lit side "
			% found + "(3D1-WM1-buildings, the route's first condition)", ok, "form_shade %.2f" % found)


## A turned building's thrown shadow still falls away from the sun: the
## ground piece turns with its building (it is the building's child), but the
## sun it is given is the world's, so the shadow is drawn in the world's
## turning (the model matrix's rotation, its scale divided out), not the
## piece's own.
func _shadow_turns_not() -> void:
	var code: String = WorldModel.GROUND.code
	var ok := code.contains("mat3(MODEL_MATRIX) * VERTEX") and not code.contains("p = VERTEX.xz")
	check.call("a sculpted building's thrown shadow falls away from the world's sun however the "
			+ "building is turned (3D1-WM1-buildings, the ground piece's shadow in world turning)", ok,
			"the ground piece reads its own turning")


## The slice's pieces: the standing pylon of each school and the live ward of
## each kind that has a sculpted model load at FULL and MID within the card's
## triangles, at the game's size, over a ground piece, their glow retinted to
## the colour asked and their moving part's motion set; the game's ward kinds
## (CamelCase, as Palette.WARD names them) find their models.
func _pieces() -> void:
	var wards := {"StaticCoil": "ward_static_coil", "LanternGlare": "ward_lantern_glare"}
	var ok := WorldModel.pylon_model("life") == "pylon_life" and WorldModel.pylon_model("nope") == ""
	for kind: String in wards:
		ok = ok and WorldModel.ward_model(kind) == wards[kind]
	ok = ok and WorldModel.ward_model("NoSuchWard") == ""
	var detail := []
	for name: String in WorldModel.PIECES:
		for level: int in [BuildingKit.FULL, BuildingKit.MID]:
			var budget := FULL_TRIS if level == BuildingKit.FULL else MID_TRIS
			var b := WorldModel.piece(name, Color.RED, level)
			tree.root.add_child(b)
			var t := body_tris(b)
			var bb := body_box(b)
			var spec: Dictionary = WorldModel.PIECES[name]
			var m := b.material_override as ShaderMaterial
			var good := t > 0 and t <= budget and absf(bb.position.y) < 0.05 \
				and bb.size.y > 0.3 and bb.size.y >= float(spec["height"]) / WorldModel.PIECE_SCALE * 0.9 \
				and b.find_child("Ground", true, false) != null and not extra_passes(b) \
				and visible_meshes(b).size() <= DRAWS and m != null \
				and Color(m.get_shader_parameter("glow_colour")).is_equal_approx(Color.RED) \
				and Vector4(m.get_shader_parameter("motion")).is_equal_approx(spec["motion"])
			ok = ok and good
			detail.append("%s level %d: tris %d (<= %d), foot %.2f, height %.2f" % [name, level, t, budget,
				bb.position.y, bb.size.y])
			b.free()
	check.call("the slice's pieces (the life pylon, the static coil and lantern glare wards) load from "
			+ "their sculpted models at FULL and MID within the card's triangles, at the game's size, "
			+ "their glow and motion set; the game's ward kinds find them (3D1-WM1-buildings)", ok,
			", ".join(detail))


## In the heist, each live ward and standing pylon of a kind with a sculpted
## model is drawn as that model, standing at its tile at MID (a piece is a tile wide) and
## glowing in its ward's or school's colour; the rest stay the kit's merged
## mesh, and a ward that goes down drops its model.
func _heist_pieces() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	var want := {}
	for p: Dictionary in replay.pylons():
		var n := WorldModel.pylon_model(str(p.get("school", "matter")))
		if p["standing"] and n != "":
			want[view.world_at(p["at"])] = [n, Palette.SCHOOL.get(str(p.get("school", "")), Color.WHITE)]
	for w: Dictionary in replay.wards():
		var n := WorldModel.ward_model(str(w["kind"]))
		if w["live"] and n != "":
			want[view.world_at(w["at"])] = [n, Palette.WARD.get(str(w["kind"]), Color.WHITE)]
	var got := {}
	if view._pieces != null:
		for c: Node in view._pieces.get_children():
			var b := c as MeshInstance3D
			if b == null or str(b.get_meta("kind", "")) == "":
				continue
			var m := b.material_override as ShaderMaterial
			var glow := Color(m.get_shader_parameter("glow_colour")) if m != null else Color.BLACK
			got[b.position] = [str(b.get_meta("kind")), glow, int(b.get_meta("detail", -1))]
	var ok := want.size() > 0 and got.size() == want.size()
	for at: Vector3 in want:
		ok = ok and got.has(at) and got[at][0] == want[at][0] and Color(got[at][1]).is_equal_approx(want[at][1]) \
			and got[at][2] == BuildingKit.MID
	check.call("the heist draws each live ward and standing pylon of a sculpted kind as its model, at its tile, "
			+ "at MID (a piece stands a tile wide: the heist's triangles stay within §21.3), in its colour "
			+ "(3D1-WM1-buildings, WM1-R6)", ok,
			"want %s got %s" % [want, got])
	view.queue_free()
	await tree.process_frame


## The home screen's buildings (StageTown, the realm view's town) stand as
## their sculpted models at MID, one at each sculpted building's mid, made
## anew on each rebuild and gone when the building is (WM1-R8).
func _home_town() -> void:
	var view := StageView.new()
	view.size = Vector2(540, 960)
	tree.root.add_child(view)
	view.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	var town := StageTown.new(view)
	var colours := RealmPalette.of(view.realm_type)
	var one: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2}]
	town.build(one, colours, [], {})
	var first := _town_models(town)
	var mid: Vector3 = town.placed[0]["mid"] if town.placed.size() == 1 else Vector3.INF
	town.build(one, colours, [], {})
	var again := _town_models(town)
	town.build([] as Array[Dictionary], colours, [], {})
	var none := _town_models(town)
	var ok := first.size() == 1 and str(first[0].get_meta("kind")) == "hearth" \
		and str(first[0].get_meta("model", "")) == WorldModel.source("hearth", BuildingKit.MID) \
		and first[0].position.is_equal_approx(mid) and again.size() == 1 and none.is_empty()
	check.call("the home screen's town shows a level 2 hearth as its sculpted model at MID at the building's mid, "
			+ "once after a rebuild and none once it is gone (3D1-WM1-buildings, WM1-R8)", ok,
			"first %d at %s (mid %s) again %d none %d" % [first.size(),
				first[0].position if first.size() > 0 else Vector3.ZERO, mid, again.size(), none.size()])
	view.queue_free()
	await tree.process_frame


func _town_models(town: StageTown) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for c: Node in town.get_children():
		if WorldModel.is_model(c) and not c.is_queued_for_deletion():
			out.append(c as MeshInstance3D)
	return out


## The sky's hour reaches the sculpted models (WM1 review, its first finding):
## after set_sky_hour, every building, the vault and every piece in the heist
## take that hour's glow, and their ground pieces the sun the world is lit by
## (the shadow patches' turned sun, LL1's: the review of 8e9cab56..eb7a68e0,
## its first finding), whatever the hour the view was built at.
func _sky_hour() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	var bad: Array[String] = []
	var seen := 0
	var pieces := 0
	var patches := view.statics.get_node_or_null(LookShadowPatches.NAME) as LookShadowPatches
	for when: int in [19, 12, 12]:
		view.set_sky_hour(when)
		bad.append_array(lit_wrong(view, when, patches))
		seen += _models_under(view.statics).size()
		if view._pieces != null:
			pieces += _models_under(view._pieces).size()
	check.call("set_sky_hour lights the heist's sculpted buildings, vault and pieces for the hour asked, their glow "
			+ "and their ground pieces' sun, the sun the shadow patches throw from (3D1-WM1-buildings, its "
			+ "review's first finding; the second review's first finding)",
			patches != null and seen > 2 and pieces > 0 and bad.is_empty(),
			"patches %s, seen %d, pieces %d, wrong %s" % [patches != null, seen, pieces, bad])
	view.queue_free()
	await tree.process_frame


## The crew's rings and the chosen crew's route show through the sculpted
## buildings (the card: markers by the vault at least 80% visible): the rings'
## material draws a second, fainter pass only where something stands in front
## of them (the depth test inverted), writing no depth.
func _rings_show_through() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	var m := view._rings.material_override
	var through := m.next_pass as StandardMaterial3D if m != null else null
	var ok := through != null and through.depth_test == BaseMaterial3D.DEPTH_TEST_INVERTED \
		and through.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_DISABLED \
		and through.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
		and through.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and through.vertex_color_use_as_albedo \
		and through.albedo_color.a >= 0.4 and through.albedo_color.a < 0.85
	check.call("the crew's rings and route show through the sculpted buildings: a fainter second pass drawn only "
			+ "where something stands in front of them (3D1-WM1-buildings, the card's markers by the vault)", ok,
			"next pass %s" % [through])
	# Only through the sculpted buildings, not through the crew and guards
	# (a figure's own body hid part of its ring on main): the bodies write
	# the stencil, and the second pass draws only where it is set.
	var code := WorldModel.SHADER.code
	var marked := through != null and through.stencil_mode == BaseMaterial3D.STENCIL_MODE_CUSTOM \
		and through.stencil_flags == BaseMaterial3D.STENCIL_FLAG_READ \
		and through.stencil_compare == BaseMaterial3D.STENCIL_COMPARE_EQUAL \
		and through.stencil_reference == WorldModel.STENCIL_REF \
		and code.contains("stencil_mode write, compare_always, %d;" % WorldModel.STENCIL_REF)
	check.call("the rings show through the sculpted buildings only: the bodies mark the stencil and the second "
			+ "pass reads it, so a figure's own body still hides its ring (Q3 stays as on main)", marked,
			"stencil %s" % [str([through.stencil_mode, through.stencil_flags, through.stencil_compare,
				through.stencil_reference]) if through != null else "none"])
	view.queue_free()
	# The home screens (MID) stand no crew behind a building: no second pass,
	# one draw call fewer (M119's second item).
	var home := StageView.new()
	home.size = Vector2(540, 960)
	tree.root.add_child(home)
	home.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	await tree.process_frame
	var hm := home._rings.material_override
	check.call("the home screens' rings draw no show-through pass: no crew stands behind their buildings "
			+ "(3D1-WM1-buildings, M119's draw calls)", hm != null and hm.next_pass == null,
			"next pass %s" % [str(hm.next_pass) if hm != null else "no material"])
	# The same view built again at FULL takes its pass back (review of
	# 3D1-WM1-buildings: it was dropped for good).
	home.kit_detail = BuildingKit.FULL
	home._build_statics()
	check.call("a view built again at full detail takes the rings' show-through pass back (review of "
			+ "3D1-WM1-buildings)", hm != null and hm.next_pass == hm.get_meta(WorldModel.THROUGH, "none"),
			"next pass %s" % [str(hm.next_pass) if hm != null else "no material"])
	home.queue_free()
	await tree.process_frame


## The home screen's sculpted town takes the sky's hour too (the second
## review's second finding): StageTown stands under the view's layers, not
## its statics.
func _home_sky_hour() -> void:
	var view := StageView.new()
	view.size = Vector2(540, 960)
	tree.root.add_child(view)
	view.show_replay(StageRealm.replay_of(StageRealm.blank(3)))
	var town := StageTown.new(view)
	var one: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2}]
	town.build(one, RealmPalette.of(view.realm_type), [], {})
	await tree.process_frame
	var patches := view.statics.get_node_or_null(LookShadowPatches.NAME) as LookShadowPatches
	var bad: Array[String] = []
	for when: int in [19, 12]:
		view.set_sky_hour(when)
		bad.append_array(lit_wrong(town, when, patches))
	var n := _town_models(town).size()
	check.call("set_sky_hour lights the home screen's sculpted town for the hour asked, its glow and its ground "
			+ "pieces' sun (3D1-WM1-buildings, the second review's second finding)", n == 1 and bad.is_empty(),
			"models %d, wrong %s" % [n, bad])
	view.queue_free()
	await tree.process_frame


## The sculpted models under `root` not lit for `when`: their glow, and their
## ground piece's sun (the patches' sun when there are patches, else the
## realm's table sun).
static func lit_wrong(root: Node, when: int, patches: LookShadowPatches) -> Array[String]:
	var bad: Array[String] = []
	var night: float = {"day": 0.0, "dusk": 0.5, "night": 1.0}[RealmPalette.hour_key(when)]
	for b: MeshInstance3D in _models_under(root):
		var m := WorldModel.surface_material(b)
		var g := b.get_node_or_null("Ground") as MeshInstance3D
		var sun := patches.sun.normalized() if patches != null \
			else RealmPalette.sun_from(when, str(b.get_meta("realm", WorldModel.PAINTED_REALM)))
		var got: Variant = (g.material_override as ShaderMaterial).get_shader_parameter("sun") if g != null else null
		if m == null or not is_equal_approx(float(m.get_shader_parameter("night")), night) \
				or not (got is Vector3 and (got as Vector3).is_equal_approx(sun)):
			bad.append("%s at %d (sun %s, want %s)" % [b.name, when, got, sun])
	return bad


static func _models_under(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		if WorldModel.is_model(n) and not n.is_queued_for_deletion():
			out.append(n as MeshInstance3D)
	return out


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
	var house: MeshInstance3D = _town_models(town)[0] if _town_models(town).size() > 0 else null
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
	var house: MeshInstance3D = _town_models(town)[0] if _town_models(town).size() > 0 else null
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


## The heist's sculpted buildings stand at MID, as its pieces do, and draw in
## their one batch (M119's second item: the heist's triangles and draw calls
## no worse than main's).
func _heist_buildings() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	await tree.process_frame
	var got: Array = []
	for n: Node in view.statics.get_children():
		if WorldModel.is_model(n) and str(n.get_meta("kind", "")) in WorldModel.KINDS:
			got.append([n.name, int(n.get_meta("detail")), (n as MeshInstance3D).layers])
	var batches := view.world.find_children("ModelBatch", "MeshInstance3D", true, false)
	var ok := got.size() > 0 and batches.size() == 1
	for g: Array in got:
		ok = ok and g[1] == BuildingKit.MID and g[2] == 0
	check.call("the heist's sculpted buildings stand at MID, as its pieces do, and draw in their one batch "
			+ "(3D1-WM1-buildings, M119's triangles and draw calls)", ok, "got %s batches %d" % [got, batches.size()])
	view.queue_free()
	await tree.process_frame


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
