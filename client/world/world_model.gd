class_name WorldModel
## The world's sculpted buildings (3D quality plan, task H): models sculpted,
## painted and baked in advance by tools/art/world/export_world.mjs, loaded
## from res://art/world/ in place of PieceKit's and BuildingKit's assembled
## pieces. The vault came first (task H); task 5 adds the slice's other kinds
## (KINDS), at the first look; every other kind and look keeps its assembled
## version.
##
## Each model is two draws: its body, in one soft painted look (D16: no
## steps, no outline), and its ground piece (a contact patch, a worn patch
## and its thrown shadow, painted on the ground: D4, no shadow map). One
## bake serves every realm: the mask's wall, roof, trim and glow channels
## take the realm's colours in the game.
##
## Two levels: FULL (BuildingKit.FULL, the heist) and MID (the realm at home
## and any lower level).

const SHADER := preload("res://world/world_model.gdshader")
const GROUND := preload("res://world/world_model_ground.gdshader")
const BATCH_SHADER := preload("res://world/world_model_batch.gdshader")
const GROUND_BATCH_SHADER := preload("res://world/world_model_ground_batch.gdshader")
const GROUND_BATCH := preload("res://world/world_model_ground_batch.gd")
## The ground piece's contact patch (both ground shaders): a rounded square,
## turned with the world's tiles, whose half side is CONTACT_BOX times the
## footprint radius, its corners rounded by CONTACT_ROUND times it. It is
## fully dark out to CONTACT_FADE.x past that square and fades out by
## CONTACT_FADE.y (times the radius), so the ground just past a footprint's
## corner, in front of the building, is shaded as a kit building's was
## (M121's second item, Q12) and the sides take no halo.
const CONTACT_BOX := 0.8
const CONTACT_ROUND := 0.1
const CONTACT_FADE := Vector2(0.08, 0.38)
## The most models one batch joins (world_model_batch.gdshader's arrays).
const BATCH_MAX := 32
## The meta a batch carries (`batch`), in place of "model".
const BATCH := "model_batch"
## The meta a batch keeps of what it joined (WorldModel.batch), and the one a
## root carries while a batch is due (rebatch) and a model once it calls for
## one when shown or hidden.
const BATCH_KEY := "model_batch_key"
const BATCH_DUE := "model_batch_due"
## The meta a show-through material keeps its pass in (show_through).
const THROUGH := "show_through"
## The stencil value a sculpted body writes (world_model.gdshader): the
## markers' show-through pass draws only where it is set.
const STENCIL_REF := 1
const DIR := "res://art/world/"
## The paint was painted in the heart realm's colours: the tint's reference.
const PAINTED_REALM := "heart"
## The ground piece's side (metres): room for the longest thrown shadow.
const GROUND_SIDE := 4.4
## The vault's height (metres), for its thrown shadow's length.
const VAULT_HEIGHT := 3.53
## The vault's footprint radius (metres) for its ground piece: its rock foot
## reaches 0.93, so the contact patch is fully dark just past it (line 3 at
## close, M131).
const VAULT_RADIUS := 1.0

## The sculpted kinds besides the vault, built in the building kit's units at
## side 2 (so the game scales each by side / 2), with each one's height and
## footprint radius in the model's metres (its ground piece's shadow).
const KINDS := {
	"hearth": {"height": 1.9, "radius": 1.0},
	"star_well": {"height": 3.7, "radius": 1.0},
	"garden": {"height": 1.46, "radius": 1.0},
	"storehouse": {"height": 1.78, "radius": 1.0},
	"guardian_post": {"height": 3.75, "radius": 1.0},
}
## The kit's looks a sculpted kind stands for: the first (levels 1 to 3, the
## thatch); the later looks are other buildings and stay the kit's.
const LAST_LEVEL := 3
## BuildingKit.build hands a sculpted kind's placement to a list held in this
## meta of its layer, instead of assembling it, when the view asks for it.
const SCULPT := "world_model_sculpt"

## The slice's pieces (fx_ground.gd's pieces()) that load from sculpted
## models: a standing pylon of a school and a live ward of a kind, each built
## at PIECE_SCALE times its metres (so the bake's fixed widths suit it). Each
## has its height and footprint radius in the model's units (its ground
## piece), the colour its glow was painted in, and its moving part's motion:
## a pivot in the model's units and Geo.Anim's kind.
const PIECES := {
	"pylon_life": {"height": 2.92, "radius": 0.6, "glow": Color("#5CC46A"),
		"motion": Vector4(0, 3.12, 0, Geo.Anim.SPIN_Y)},
	"ward_static_coil": {"height": 1.52, "radius": 0.84, "glow": Color("#F2C640"),
		"motion": Vector4(0, 1.37, 0, Geo.Anim.BOB)},
	"ward_lantern_glare": {"height": 1.46, "radius": 0.84, "glow": Color("#E05CB4"),
		"motion": Vector4(-0.2, 1.12, 0, Geo.Anim.SWING)},
}
## How much larger than in the game a piece is built.
const PIECE_SCALE := 2.0

static var _meshes: Dictionary = {}
static var _maps: Dictionary = {}
static var _tops: Dictionary = {}
static var _arrays: Dictionary = {}


## The model's files at a level: "vault" -> res://art/world/vault.glb (FULL)
## or vault_mid.glb (MID).
static func source(kind: String, detail: int) -> String:
	return DIR + kind + ("" if detail == BuildingKit.FULL else "_mid") + ".glb"


## The vault, shut or open, in `realm_type`'s colours, at `detail`
## (BuildingKit.FULL or MID).
static func vault(open: bool, realm_type := "heart", detail := BuildingKit.FULL) -> MeshInstance3D:
	var src := source("vault", detail)
	# The node is the body itself, so its box is the building's (the audit's
	# mask tool reads it), with the ground piece under it as its child.
	var v := MeshInstance3D.new()
	v.name = "Vault"
	v.set_meta("model", src)
	v.set_meta("detail", detail)
	v.set_meta("realm", realm_type)
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.material_override = _body_material(src, realm_type)
	v.add_child(_ground(VAULT_HEIGHT, VAULT_RADIUS))
	set_open(v, open)
	by_hour(v, 12)
	return v


## The crew's rings and the chosen crew's route, shown through what stands in
## front of them (the card: markers by the vault at least 80% visible): `m`
## gets a fainter second pass, drawn only where the ring is hidden (its depth
## test inverted) and writing no depth, and only where a sculpted body set
## the stencil, so a figure's own body still hides its ring. Returns `m`.
static func show_through(m: Material, opacity := 0.55) -> Material:
	var t := StandardMaterial3D.new()
	t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	t.vertex_color_use_as_albedo = true
	t.albedo_color = Color(1.0, 1.0, 1.0, opacity)
	t.cull_mode = BaseMaterial3D.CULL_DISABLED
	t.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	t.depth_test = BaseMaterial3D.DEPTH_TEST_INVERTED
	t.stencil_mode = BaseMaterial3D.STENCIL_MODE_CUSTOM
	t.stencil_flags = BaseMaterial3D.STENCIL_FLAG_READ
	t.stencil_compare = BaseMaterial3D.STENCIL_COMPARE_EQUAL
	t.stencil_reference = STENCIL_REF
	m.next_pass = t
	m.set_meta(THROUGH, t)  # kept, for a screen that drops the pass and takes it back
	return m


## Whether `n` is a sculpted model's body (a worker's or a figure's root
## carries "model" too, as a flag, not a file).
static func is_model(n: Node) -> bool:
	return n is MeshInstance3D and n.has_meta("model") and n.get_meta("model") is String


## Whether `kind` at `lvl` is drawn as a sculpted model.
static func sculpted(kind: String, lvl: int) -> bool:
	return KINDS.has(kind) and lvl <= LAST_LEVEL


## Asks the kit to hand the sculpted kinds over instead of assembling them:
## call before RealmKit.build (or BuildingKit.build) on its layer, then
## `placed` after it.
static func ask(layer: Geo) -> void:
	layer.set_meta(SCULPT, [])


## Records a sculpted building's placement on its layer, if the layer asked
## for them (`ask`): true when it did, and the kit draws nothing for it.
static func take(layer: Geo, kind: String, mid: Vector3, side: int, lvl: int, colours: Dictionary,
		yaw: float) -> bool:
	if not layer.has_meta(SCULPT) or not sculpted(kind, lvl):
		return false
	(layer.get_meta(SCULPT) as Array).append({"kind": kind, "mid": mid, "side": side, "level": lvl,
		"realm": KitStyle.realm_of(colours), "yaw": yaw})
	return true


## How high sculpted `kind` (one of KINDS) stands over (x, z), in the
## building kit's units at the origin, door toward +Z: the top of its FULL
## body's surface there (the highest of its faces over that point, and of
## those `reach` round it), or 0 where nothing of it stands. The kit's dress
## (BuildingKit) sets its chimney smoke and roof flag on it.
static func height_at(kind: String, x: float, z: float, reach := 0.0) -> float:
	if not _tops.has(kind):
		var body := _mesh(source(kind, BuildingKit.FULL), "Body")
		var tris := PackedVector3Array()
		if body != null:
			var arrays := body.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var index: Variant = arrays[Mesh.ARRAY_INDEX]
			if index is PackedInt32Array and not (index as PackedInt32Array).is_empty():
				for i: int in index as PackedInt32Array:
					tris.append(verts[i])
			else:
				tris = verts
		_tops[kind] = tris
	# The models are built at side 2, so a kit unit is 2 * 0.92 of their metres.
	var unit := 2 * 0.92
	var top := 0.0
	var spots: Array[Vector2] = [Vector2(x, z)]
	if reach > 0.0:
		for k in 8:
			spots.append(Vector2(x, z) + Vector2.from_angle(TAU * k / 8.0) * reach)
	var faces: PackedVector3Array = _tops[kind]
	for spot: Vector2 in spots:
		var p := spot * unit
		for i in range(0, faces.size() - 2, 3):
			var a := faces[i]
			var b := faces[i + 1]
			var c := faces[i + 2]
			var v0 := Vector2(b.x - a.x, b.z - a.z)
			var v1 := Vector2(c.x - a.x, c.z - a.z)
			var v2 := Vector2(p.x - a.x, p.y - a.z)
			var den := v0.x * v1.y - v1.x * v0.y
			if absf(den) < 1e-9:
				continue
			var u := (v2.x * v1.y - v1.x * v2.y) / den
			var w := (v0.x * v2.y - v2.x * v0.y) / den
			if u < 0.0 or w < 0.0 or u + w > 1.0:
				continue
			top = maxf(top, (a.y + u * (b.y - a.y) + w * (c.y - a.y)) / unit)
	return top


## Builds `kit` with the slice's sculpted buildings left to WorldModel (the
## 3D quality plan, task 5); `stand` then adds them.
static func build(kit: RealmKit) -> void:
	ask(kit.hero)
	kit.build()


## Adds under `root` the sculpted buildings `kit` left out (`build`), at
## `detail`, lit for `hour`.
static func stand(root: Node, kit: RealmKit, detail: int, hour: int) -> void:
	for b: MeshInstance3D in placed(kit.hero, detail):
		by_hour(b, hour)
		root.add_child(b)


## Gives `hour` to the kit's pieces under `view` (RealmKit.by_hour) and to
## every sculpted model under it, on its statics and its layers alike (the
## home screen's town; WorldView.set_sky_hour, §21.2).
static func relight(view: WorldView, hour: int) -> void:
	if view == null:
		return
	RealmKit.by_hour(view, hour)
	var sun := sun_of(view)
	for n: Node in view.find_children("*", "MeshInstance3D", true, false):
		if is_model(n):
			by_hour(n as MeshInstance3D, hour, sun)
		elif n.has_meta(BATCH):
			by_hour(n as MeshInstance3D, hour)


## The sun the view's shadow patches throw from (WorldLook.set_hour turns
## it), or zero when the view has none: a model's ground piece leans away
## from the same sun, so the two never disagree.
static func sun_of(view: WorldView) -> Vector3:
	var patches: LookShadowPatches = null
	if view != null and view.statics != null:
		patches = view.statics.get_node_or_null(LookShadowPatches.NAME) as LookShadowPatches
	return patches.sun if patches != null else Vector3.ZERO


## The sculpted buildings the kit handed over on `layer` (`ask`), placed, at
## `detail`.
static func placed(layer: Geo, detail := BuildingKit.FULL) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for p: Dictionary in layer.get_meta(SCULPT, []):
		var b := building(str(p["kind"]), str(p["realm"]), detail, int(p["level"]))
		b.transform = Transform3D(Basis(Vector3.UP, float(p["yaw"])).scaled(Vector3.ONE * int(p["side"]) / 2.0),
			p["mid"])
		out.append(b)
	return out


## Building `kind` (one of KINDS) in `realm_type`'s colours at `lvl`'s look,
## at `detail`, standing at the origin, door toward +Z, at side 2.
static func building(kind: String, realm_type := "heart", detail := BuildingKit.FULL, lvl := 1) -> MeshInstance3D:
	var src := source(kind, detail)
	var b := MeshInstance3D.new()
	b.name = kind.to_pascal_case()
	b.set_meta("model", src)
	b.set_meta("detail", detail)
	b.set_meta("realm", realm_type)
	b.set_meta("kind", kind)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.mesh = _mesh(src, "Body")
	var m := _body_material(src, realm_type)
	# Tinted from the look it was painted in (heart's first) to the realm's
	# at this level, as BuildingKit.look colours the kit's.
	var to := BuildingKit.look(lvl, RealmPalette.of(realm_type))
	var ref := BuildingKit.look(1, RealmPalette.of(PAINTED_REALM))
	m.set_shader_parameter("wall", to[0])
	m.set_shader_parameter("roof", to[1])
	m.set_shader_parameter("wall_ref", ref[0])
	m.set_shader_parameter("roof_ref", ref[1])
	b.material_override = m
	var spec: Dictionary = KINDS[kind]
	b.add_child(_ground(float(spec["height"]), float(spec["radius"])))
	by_hour(b, 12)
	return b


## Joins the sculpted models under `root` (a view's world) at the mid level
## into one draw: every shown one, the town's, the pieces' and the vault's
## alike, one mesh in the root's space, each model's paint and mask a layer of
## two texture arrays, its tint and motion carried along (world_model_batch.
## gdshader). The models stay, each with its ground piece, for what reads
## them (the shadow patches, the audit's tools), but the camera no longer
## draws them (layers 0): the batch draws them all, and one more draw under
## it, its "GroundBatch", draws their ground pieces (_grounds). A root with
## none keeps no batch; one whose models are as they were keeps its batch.
## Returns the batch, or null.
static func batch(root: Node3D) -> MeshInstance3D:
	var models: Array[MeshInstance3D] = []
	var places: Array[Transform3D] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		if is_model(n) and int(n.get_meta("detail")) == BuildingKit.MID \
				and not _going(n, root) and (n as MeshInstance3D).mesh != null:
			models.append(n as MeshInstance3D)
			places.append(_in(n as Node3D, root))
			if not n.has_meta(BATCH_DUE):
				n.set_meta(BATCH_DUE, true)
				n.visibility_changed.connect(rebatch.bind(root))
	var old: MeshInstance3D = null
	for c: Node in root.get_children():
		if c.has_meta(BATCH) and not c.is_queued_for_deletion():
			old = c as MeshInstance3D
	var shown: Array[MeshInstance3D] = []
	var key := []
	# Only the first BATCH_MAX shown models are held; a hidden one takes no
	# place, and every model the batch does not hold is drawn on its own.
	for i in models.size():
		if shown.size() < BATCH_MAX and models[i].is_visible_in_tree():
			shown.append(models[i])
			key.append_array([models[i], models[i].mesh.get_rid(), places[i]])
	if old != null and old.get_meta(BATCH_KEY, []) == key:
		for b: MeshInstance3D in models:
			if not b in shown:
				_drawn(b, 1)
		return old
	if old != null:
		root.remove_child(old)
		old.queue_free()
	for b: MeshInstance3D in models:
		_drawn(b, 1)
	if shown.is_empty():
		return null
	models = shown
	var sources: Array[String] = []
	for b: MeshInstance3D in models:
		if not str(b.get_meta("model")) in sources:
			sources.append(str(b.get_meta("model")))
	var maps := _layers(sources)
	if maps.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var colours := PackedColorArray()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var origins := PackedFloat32Array()
	var motions := PackedFloat32Array()
	var index := PackedInt32Array()
	var wall_k := PackedColorArray()
	var roof_k := PackedColorArray()
	var glow_k := PackedColorArray()
	for i in models.size():
		var b := models[i]
		var src: Array = b.mesh.surface_get_arrays(0)
		var at := _in(b, root)
		var turn := at.basis.inverse().transposed()
		var start := verts.size()
		var s := at.basis.get_scale().x
		var m := surface_material(b)
		var motion: Vector4 = m.get_shader_parameter("motion") if m.get_shader_parameter("motion") != null \
			else Vector4.ZERO
		var pos: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
		var nor: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
		var uv: PackedVector2Array = src[Mesh.ARRAY_TEX_UV]
		var col: Variant = src[Mesh.ARRAY_COLOR]
		var src_tan: Variant = src[Mesh.ARRAY_TANGENT]
		for k in pos.size():
			verts.append(at * pos[k])
			normals.append((turn * nor[k]).normalized())
			uvs.append(uv[k])
			uv2s.append(Vector2(sources.find(str(b.get_meta("model"))), i))
			colours.append((col as PackedColorArray)[k] if col is PackedColorArray else Color.BLACK)
			if src_tan is PackedFloat32Array:
				var t := at.basis * Vector3(src_tan[k * 4], src_tan[k * 4 + 1], src_tan[k * 4 + 2])
				t = t.normalized()
				tangents.append_array([t.x, t.y, t.z, src_tan[k * 4 + 3]])
			else:
				tangents.append_array([1.0, 0.0, 0.0, 1.0])
			origins.append_array([at.origin.x, at.origin.y, at.origin.z, s])
			motions.append_array([motion.x, motion.y, motion.z, motion.w])
		var idx: Variant = src[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			for k: int in idx as PackedInt32Array:
				index.append(start + k)
		else:
			for k in pos.size():
				index.append(start + k)
		wall_k.append(_ratio(m, "wall"))
		roof_k.append(_ratio(m, "roof"))
		glow_k.append(_ratio(m, "glow_colour", "glow_ref"))
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_CUSTOM0] = origins
	arrays[Mesh.ARRAY_CUSTOM1] = motions
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
		(Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	var mat := ShaderMaterial.new()
	mat.shader = BATCH_SHADER
	mat.set_shader_parameter("paint", maps[0])
	mat.set_shader_parameter("mask", maps[1])
	mat.set_shader_parameter("wall_k", wall_k)
	mat.set_shader_parameter("roof_k", roof_k)
	mat.set_shader_parameter("glow_k", glow_k)
	mat.set_shader_parameter("night", surface_material(models[0]).get_shader_parameter("night"))
	var out := MeshInstance3D.new()
	out.name = "ModelBatch"
	out.set_meta(BATCH, models)
	out.set_meta(BATCH_KEY, key)
	out.mesh = mesh
	out.material_override = mat
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var grounds := _grounds(models, root)
	if grounds != null:
		out.add_child(grounds)
	root.add_child(out)
	for b: MeshInstance3D in models:
		_drawn(b, 0)
	return out


## The ground pieces of `models` (each one's "Ground"), joined into one more
## draw under their batch (world_model_ground_batch.gdshader), lit by the
## first one's sun and following it (M121: the feet stay shadowed as they
## were with each piece drawn). Null when none has a ground piece.
static func _grounds(models: Array[MeshInstance3D], root: Node3D) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var index := PackedInt32Array()
	var first: ShaderMaterial = null
	var h := GROUND_SIDE * 0.5
	var corners: Array[Vector3] = [Vector3(-h, 0, -h), Vector3(h, 0, -h), Vector3(h, 0, h), Vector3(-h, 0, h)]
	for b: MeshInstance3D in models:
		var g := b.get_node_or_null("Ground") as MeshInstance3D
		if g == null or not (g.material_override is ShaderMaterial):
			continue
		var gm := g.material_override as ShaderMaterial
		if first == null:
			first = gm
		var at := _in(b, root) * g.transform
		var s := maxf(at.basis.x.length(), 1e-4)
		var size := Vector2(float(gm.get_shader_parameter("height")), float(gm.get_shader_parameter("radius")))
		var start := verts.size()
		for c: Vector3 in corners:
			verts.append(at * c)
			normals.append(Vector3.UP)
			var turned := at.basis * c
			uvs.append(Vector2(turned.x, turned.z) / s)
			uv2s.append(size)
		index.append_array([start, start + 1, start + 2, start, start + 2, start + 3])
	if first == null:
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := ShaderMaterial.new()
	mat.shader = GROUND_BATCH_SHADER
	mat.set_shader_parameter("sun", first.get_shader_parameter("sun"))
	_contact_shape(mat)
	var out := GROUND_BATCH.new()
	out.name = "GroundBatch"
	out.mesh = mesh
	out.material_override = mat
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out.source = first
	return out


## Joins `root`'s models again once this frame is over (batch), however many
## times it is asked: when a place's models change, or one is shown or hidden.
static func rebatch(root: Node3D) -> void:
	if not is_instance_valid(root) or root.has_meta(BATCH_DUE):
		return
	root.set_meta(BATCH_DUE, true)
	(func() -> void:
		if is_instance_valid(root):
			root.remove_meta(BATCH_DUE)
			batch(root)).call_deferred()


## Whether the camera draws model `b` and its ground piece (`layers` 1) or
## only its batch does (0).
static func _drawn(b: MeshInstance3D, layers: int) -> void:
	b.layers = layers
	var ground := b.get_node_or_null("Ground") as MeshInstance3D
	if ground != null:
		ground.layers = layers


## Whether `n`, or what holds it under `root`, is on its way out.
static func _going(n: Node, root: Node) -> bool:
	while n != null and n != root:
		if n.is_queued_for_deletion():
			return true
		n = n.get_parent()
	return false


## Where `n` stands in `root`'s space, whether or not the two are in a tree.
static func _in(n: Node3D, root: Node3D) -> Transform3D:
	var at := n.transform
	var p := n.get_parent() as Node3D
	while p != null and p != root:
		at = p.transform * at
		p = p.get_parent() as Node3D
	return at


## The ratio of material `m`'s colour `to` to its painted colour (`from`,
## `to` + "_ref" by default), in linear light, as world_model.gdshader's
## retint takes it.
static func _ratio(m: ShaderMaterial, to: String, from := "") -> Color:
	var a := Color(m.get_shader_parameter(to)).srgb_to_linear()
	var b := Color(m.get_shader_parameter(from if from != "" else to + "_ref")).srgb_to_linear()
	return Color(a.r / maxf(b.r, 0.02), a.g / maxf(b.g, 0.02), a.b / maxf(b.b, 0.02), 1.0)


## The paint and mask texture arrays of `sources` (model files), a layer
## each in that order, made once; empty when their maps do not match in size
## and format (the batch then is not made).
static func _layers(sources: Array[String]) -> Array:
	var key := ",".join(sources)
	if _arrays.has(key):
		return _arrays[key]
	var out := []
	for suffix: String in ["_paint.jpg", "_mask.png"]:
		var images: Array[Image] = []
		for src: String in sources:
			var tex := _map(src.get_basename() + suffix)
			var img := tex.get_image() if tex != null else null
			if img == null or (not images.is_empty() and (img.get_size() != images[0].get_size()
					or img.get_format() != images[0].get_format())):
				push_warning("WorldModel: the maps of %s do not join into one batch" % key)
				_arrays[key] = []
				return []
			images.append(img)
		# The vault's maps carry mipmaps and the others' do not: the layers go without (get_image is a copy).
		if images.any(func(i: Image) -> bool: return not i.has_mipmaps()):
			for img: Image in images:
				img.clear_mipmaps()
		var arr := Texture2DArray.new()
		if arr.create_from_images(images) != OK:
			_arrays[key] = []
			return []
		out.append(arr)
	_arrays[key] = out
	return out


## The model file of a standing pylon of `school` ("pylon_life"), or "" when
## that school's pylon is still the kit's.
static func pylon_model(school: String) -> String:
	var name := "pylon_" + school
	return name if PIECES.has(name) else ""


## The model file of a live ward of `kind` (the game's "StaticCoil" gives
## "ward_static_coil"), or "" when that ward is still the kit's.
static func ward_model(kind: String) -> String:
	var name := "ward_" + kind.to_snake_case()
	return name if PIECES.has(name) else ""


## Piece `name` (one of PIECES) at `detail`, standing at the origin at the
## game's size, its glow in `colour` (its school's or its ward's), its moving
## part moving.
static func piece(name: String, colour: Color, detail := BuildingKit.FULL) -> MeshInstance3D:
	var src := source(name, detail)
	var spec: Dictionary = PIECES[name]
	var b := MeshInstance3D.new()
	b.name = name.to_pascal_case()
	b.set_meta("model", src)
	b.set_meta("detail", detail)
	b.set_meta("realm", PAINTED_REALM)
	b.set_meta("kind", name)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.mesh = _mesh(src, "Body")
	var m := _body_material(src, PAINTED_REALM)
	m.set_shader_parameter("glow_ref", spec["glow"])
	m.set_shader_parameter("glow_colour", colour)
	m.set_shader_parameter("motion", spec["motion"])
	b.material_override = m
	b.scale = Vector3.ONE / PIECE_SCALE
	b.add_child(_ground(float(spec["height"]), float(spec["radius"])))
	by_hour(b, 12)
	return b


static func _ground(height: float, radius := 0.92) -> MeshInstance3D:
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * GROUND_SIDE
	ground.mesh = quad
	ground.position.y = 0.015
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gm := ShaderMaterial.new()
	gm.shader = GROUND
	gm.set_shader_parameter("height", height)
	gm.set_shader_parameter("radius", radius)
	_contact_shape(gm)
	ground.material_override = gm
	return ground


static func _contact_shape(m: ShaderMaterial) -> void:
	m.set_shader_parameter("contact_box", CONTACT_BOX)
	m.set_shader_parameter("contact_round", CONTACT_ROUND)
	m.set_shader_parameter("contact_fade", CONTACT_FADE)


## How dark the ground piece's contact patch is at `p` (from the model's foot,
## in the world's turning) for a footprint `radius`: 1 under the building, 0
## where it has faded. The ground shaders' `contact_at`, in GDScript.
static func ground_contact(p: Vector2, radius: float) -> float:
	var q := p.abs() - Vector2.ONE * radius * CONTACT_BOX
	var d := q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - radius * CONTACT_ROUND
	return 1.0 - smoothstep(radius * CONTACT_FADE.x, radius * CONTACT_FADE.y, d)


## Opens or shuts the vault: the body becomes the open model (the lid swung
## back on its hinge, the hoard showing) or the shut one.
static func set_open(v: MeshInstance3D, open: bool) -> void:
	v.mesh = _mesh(str(v.get_meta("model")), "Open" if open else "Shut")
	v.set_meta("open", open)


## The model's body material.
static func surface_material(v: MeshInstance3D) -> ShaderMaterial:
	return v.material_override as ShaderMaterial


## The hour's light, as RealmKit.by_hour does for the kit: what glows shines
## brighter at dusk and at night, and the thrown shadow falls away from the
## realm's sun, or from `sun` when given (the shadow patches' sun, sun_of).
static func by_hour(v: MeshInstance3D, hour: int, sun := Vector3.ZERO) -> void:
	var m := surface_material(v)
	if m != null:
		m.set_shader_parameter("night", {"day": 0.0, "dusk": 0.5, "night": 1.0}[RealmPalette.hour_key(hour)])
	var ground := v.get_node_or_null("Ground") as MeshInstance3D
	if ground != null:
		var to := sun.normalized()
		if sun == Vector3.ZERO:
			to = RealmPalette.sun_from(hour, str(v.get_meta("realm", PAINTED_REALM)))
		(ground.material_override as ShaderMaterial).set_shader_parameter("sun", to)


static func _body_material(src: String, realm_type: String) -> ShaderMaterial:
	var base := src.get_basename()
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("paint", _map(base + "_paint.jpg"))
	m.set_shader_parameter("mask", _map(base + "_mask.png"))
	var to := KitStyle.of(realm_type)
	var ref := KitStyle.of(PAINTED_REALM)
	m.set_shader_parameter("wall", to["wall"])
	m.set_shader_parameter("roof", to["roof"])
	m.set_shader_parameter("trim", KitStyle.GOLD)
	m.set_shader_parameter("glow_colour", to["accent"])
	m.set_shader_parameter("wall_ref", ref["wall"])
	m.set_shader_parameter("roof_ref", ref["roof"])
	m.set_shader_parameter("trim_ref", KitStyle.GOLD)
	m.set_shader_parameter("glow_ref", ref["accent"])
	return m


## One of a model's two meshes ("Shut" or "Open"), loaded once.
static func _mesh(src: String, which: String) -> Mesh:
	if not _meshes.has(src):
		var found := {}
		var packed := load(src) as PackedScene
		if packed == null:
			push_error("WorldModel: no model at %s" % src)
		else:
			var scene := packed.instantiate()
			for n: Node in scene.find_children("*", "MeshInstance3D", true, false):
				found[str(n.name)] = (n as MeshInstance3D).mesh
			scene.free()
		_meshes[src] = found
	return (_meshes[src] as Dictionary).get(which)


static func _map(file: String) -> Texture2D:
	if not _maps.has(file):
		_maps[file] = load(file)
	return _maps[file]
