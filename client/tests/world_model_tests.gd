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
## The shut vault's MID triangles: home draws this level, and R18 holds the
## realm at home to its triangles before 3D1-WM1-buildings (3D1-WM1-vault).
const VAULT_MID_SHUT := 340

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
	_vault_lamp_clear()
	_kit_lamp()
	_form_shade()
	_sky_rim()
	_shadow_turns_not()
	_pieces()
	_lamp_posts()
	await _heist_pieces()
	await _heist_buildings()
	await _home_town()
	await _sky_hour()
	await _home_sky_hour()
	await _rings_show_through()
	await WorldModelBatchTests.new(tree, check).run()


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


## How far along x the mesh's faces reach where they cross the height `y`,
## within `zmax` of the x axis: the side's outline at that height.
static func section_reach(mesh: Mesh, y: float, zmax: float) -> float:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null \
		else PackedInt32Array(range(verts.size()))
	var reach := 0.0
	for t in range(0, idx.size(), 3):
		var cut: Array[Vector3] = []
		for e in 3:
			var a := verts[idx[t + e]]
			var b := verts[idx[t + (e + 1) % 3]]
			if (a.y - y) * (b.y - y) < 0.0:
				cut.append(a.lerp(b, (y - a.y) / (b.y - a.y)))
		if cut.size() == 2:
			for k in 9:
				var q := cut[0].lerp(cut[1], k / 8.0)
				if absf(q.z) < zmax:
					reach = maxf(reach, absf(q.x))
	return reach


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
	_vault_footing()


## 3D1-WM1-vault (the verifier's lines 1 and 3): the drum shows below its
## dome and the vault stands on a footing. Seen from the side, the dome is at
## most 1.15 times as wide as the drum's own stone just above its skirt (its
## buttresses and sconces, off the side's line, not counted); a square,
## stepped plinth reaches its tile's corners, past the round skirt, so its
## lit corners show under the drum; and the MID level, the one home draws,
## keeps the realm at home within its budget (R18).
func _vault_footing() -> void:
	var ok := true
	var detail := []
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		var v := WorldModel.vault(false, "heart", level)
		var dome := 0.0
		var corner := 0.0
		# The drum's wall is cut to tall faces, so it is measured where the
		# faces cross its height, not at its corners.
		var drum := minf(section_reach(v.mesh, 0.7, 0.3), section_reach(v.mesh, 0.9, 0.3))
		for p: Vector3 in v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y > 0.95:
				dome = maxf(dome, absf(p.x))
			if p.y > 0.06 and p.y < 0.22:
				corner = maxf(corner, minf(absf(p.x), absf(p.z)))
		var ratio := dome / drum if drum > 0.0 else 99.0
		var good := ratio <= 1.15 and corner >= 0.84
		if level == BuildingKit.MID:
			good = good and body_tris(v) <= VAULT_MID_SHUT
		ok = ok and good
		detail.append("level %d: dome %.2f, low drum %.2f, ratio %.2f, plinth corner %.2f, tris %d" % [level, dome,
			drum, ratio, corner, body_tris(v)])
		v.free()
	check.call("the Vault's drum shows under its dome (the dome at most 1.15 times the drum's stone above its "
			+ "skirt), it stands on a square stepped plinth whose corners reach past the skirt, and its shut MID "
			+ "level keeps within %d triangles (3D1-WM1-vault, R18)" % VAULT_MID_SHUT, ok, ", ".join(detail))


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
		var low := Vector2(INF, INF)
		var high := Vector2(-INF, -INF)
		for layer: Geo in [g, d, p]:
			var m := layer.mesh()
			if m == null:
				continue
			for v: Vector3 in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				# The lamp's head (its lit box and its cap, 0.4 to 0.54 units
				# up), measured at its centre, whatever its size.
				if v.y > 0.4 * unit and v.y < 0.6 * unit and absf(v.x) > 0.2 * unit and v.z > 0.2 * unit:
					low = Vector2(minf(low.x, v.x), minf(low.y, v.z))
					high = Vector2(maxf(high.x, v.x), maxf(high.y, v.z))
		var at := (low + high) / 2.0 / unit
		# Its distance out along the octagon's diagonal face.
		r[kind] = [snappedf(at.x, 0.01), snappedf(at.y, 0.01), snappedf((at.x + at.y) / sqrt(2.0), 0.01)]
	var well: Array = r["star_well"]
	var hearth: Array = r["hearth"]
	var ok := float(well[2]) < 0.56 and maxf(well[0], well[1]) < 0.56
	ok = ok and absf(float(hearth[0]) - 0.48) < 0.02 and absf(float(hearth[1]) - 0.46) < 0.02
	check.call("the star well's lamp post stands on its octagonal pad, inside its edge; "
			+ "other kinds keep the kit's corner (3D1-WM1-buildings, M121)", ok, str(r))


## 3D1-WM1-vault: the vault's footing and plinth now fill its tile to D20's
## edge, so the kit's corner lamp (0.48, 0.46) stood buried in them, its
## post lost and its head poking from the stone. The vault carries its own
## lights (its sconces), so its dress stands nothing above the grass: only
## the door's spill of light stays, flat on the ground.
func _vault_lamp_clear() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var g := Geo.new()
	var d := Geo.new()
	var p := Geo.new()
	BuildingKit._dress_model(g, "vault", Vector3.ZERO, 2, 1, colours, d, p, 0.0, BuildingKit.MID)
	var high := 0.0
	for layer: Geo in [g, d, p]:
		var m := layer.mesh()
		if m == null:
			continue
		for v: Vector3 in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			high = maxf(high, v.y / unit)
	check.call("the vault's dress stands nothing in its footing (its own sconces light it); "
			+ "only the door's spill lies on the grass (3D1-WM1-vault)", high < 0.03, "highest %.3f" % high)

## D39 (the owner on R7, "the lamp posts are weird"): the kit's lamp by a
## house's door was a stick (0.036 across) with a box on it. It stands as a
## lamp post now: a stone foot at least 0.09 across, a post at least 0.045
## across along its height, its lit head where it was (0.44 up, so the light
## and the well's pad test still find it) and a gold cap, its one accent;
## at both details, within a few triangles of the stick it replaces (61
## and 29 near its spot, the door's dress included).
func _kit_lamp() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var spot := Vector2(0.48, 0.46) * unit
	var r: Dictionary = {}
	for detail: int in [BuildingKit.FULL, BuildingKit.MID]:
		var g := Geo.new()
		var d := Geo.new()
		var p := Geo.new()
		for layer: Geo in [g, d, p]:
			# As the game's layers: a face turned down is never seen.
			layer.skip_down = true
		BuildingKit._dress_model(g, "hearth", Vector3.ZERO, 2, 1, colours, d, p, 0.0, detail)
		var foot := [INF, -INF]
		var post := [INF, -INF]
		var gold := false
		var head := false
		var count := 0
		for layer: Geo in [g, d]:
			var m := layer.mesh()
			if m == null:
				continue
			var a := m.surface_get_arrays(0)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var cs: PackedColorArray = a[Mesh.ARRAY_COLOR]
			var near := 0
			for i in vs.size():
				var v := vs[i]
				if Vector2(v.x, v.z).distance_to(spot) > 0.12 * unit:
					continue
				near += 1
				var y := v.y / unit
				if y < 0.05:
					foot = [minf(foot[0], v.x), maxf(foot[1], v.x)]
				elif y > 0.055 and y < 0.39:
					post = [minf(post[0], v.x), maxf(post[1], v.x)]
				if y > 0.46 and cs.size() > i:
					var c := cs[i]
					gold = gold or Vector3(c.r, c.g, c.b).distance_to(Vector3(0.914, 0.714, 0.361)) < 0.06
				head = head or (absf(y - 0.44) < 0.05)
			count += near / 3
		var fw: float = (foot[1] - foot[0]) / unit
		var pw: float = (post[1] - post[0]) / unit
		r[detail] = [snappedf(fw, 0.001), snappedf(pw, 0.001), gold, head, count]
	var ok := true
	for k: int in r:
		var e: Array = r[k]
		ok = ok and float(e[0]) >= 0.09 and float(e[1]) >= 0.045 and e[2] and e[3] and int(e[4]) <= (78 if k == BuildingKit.FULL else 46)
	check.call("the kit's house lamp stands as a lamp post: a stone foot, a stout post, its lit head where it was "
			+ "and a gold cap, within a few triangles of the old stick (3D1-WM1-vault, D39)", ok, str(r))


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


## D39 (the owner on R7, "the lamp posts are weird"; asks A9, A11): the
## pieces that carry a light, the law pylon and the lantern ward, stand as
## lamp posts: a chunky base (at a hand's height, 0.12, within 0.3 of its
## middle, it is at least 0.17 across), a lamp head that reads (its moving
## part at least 0.24 across) and that head carried, not floating (some of
## the standing piece within 0.02 of it). In the game's units.
func _lamp_posts() -> void:
	var detail := []
	var ok := true
	for name: String in ["pylon_life", "ward_lantern_glare"]:
		var b := WorldModel.piece(name, Color.RED, BuildingKit.FULL)
		var a := (b as MeshInstance3D).mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var head: Array[Vector3] = []
		var still: Array[Vector3] = []
		for i in verts.size():
			var v: Vector3 = b.transform * verts[i]
			if cols.size() == verts.size() and cols[i].r > 0.5:
				head.append(v)
			else:
				still.append(v)
		var hb := AABB(head[0], Vector3.ZERO) if not head.is_empty() else AABB()
		for v: Vector3 in head:
			hb = hb.expand(v)
		# The base: where the standing faces cross a hand's height (0.12),
		# within the post's reach of the foot, how far across they spread.
		var lo := INF
		var hi := -INF
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for t in range(0, idx.size(), 3):
			for e in 3:
				var i0 := idx[t + e]
				var i1 := idx[t + (e + 1) % 3]
				if cols.size() == verts.size() and (cols[i0].r > 0.5 or cols[i1].r > 0.5):
					continue
				var p0: Vector3 = b.transform * verts[i0]
				var p1: Vector3 = b.transform * verts[i1]
				if (p0.y - 0.12) * (p1.y - 0.12) > 0.0 or is_equal_approx(p0.y, p1.y):
					continue
				var c := p0.lerp(p1, (0.12 - p0.y) / (p1.y - p0.y))
				if Vector2(c.x, c.z).length() < 0.3:
					lo = minf(lo, c.x)
					hi = maxf(hi, c.x)
		var gap := INF
		for h: Vector3 in head:
			for s: Vector3 in still:
				if absf(s.y - h.y) < 0.03:
					gap = minf(gap, s.distance_to(h))
			if gap < 0.02:
				break
		var base := hi - lo
		var wide := maxf(hb.size.x, hb.size.z)
		var good := base >= 0.17 and wide >= 0.24 and gap < 0.02
		ok = ok and good
		detail.append("%s: base %.3f, head %.3f, gap %.3f" % [name, base, wide, gap])
		b.free()
	check.call("the law pylon and the lantern ward stand as lamp posts: a chunky base, a lamp head "
			+ "that reads, carried, not floating (3D1-WM1-vault, D39)", ok, ", ".join(detail))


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
	var first := town_models(town)
	var mid: Vector3 = town.placed[0]["mid"] if town.placed.size() == 1 else Vector3.INF
	town.build(one, colours, [], {})
	var again := town_models(town)
	town.build([] as Array[Dictionary], colours, [], {})
	var none := town_models(town)
	var ok := first.size() == 1 and str(first[0].get_meta("kind")) == "hearth" \
		and str(first[0].get_meta("model", "")) == WorldModel.source("hearth", BuildingKit.MID) \
		and first[0].position.is_equal_approx(mid) and again.size() == 1 and none.is_empty()
	check.call("the home screen's town shows a level 2 hearth as its sculpted model at MID at the building's mid, "
			+ "once after a rebuild and none once it is gone (3D1-WM1-buildings, WM1-R8)", ok,
			"first %d at %s (mid %s) again %d none %d" % [first.size(),
				first[0].position if first.size() > 0 else Vector3.ZERO, mid, again.size(), none.size()])
	view.queue_free()
	await tree.process_frame


static func town_models(town: StageTown) -> Array[MeshInstance3D]:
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
	var n := town_models(town).size()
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
