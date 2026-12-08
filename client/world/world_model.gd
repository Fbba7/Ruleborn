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
## The stencil value a sculpted body writes (world_model.gdshader): the
## markers' show-through pass draws only where it is set.
const STENCIL_REF := 1
const DIR := "res://art/world/"
## The paint was painted in the heart realm's colours: the tint's reference.
const PAINTED_REALM := "heart"
## The ground piece's side (metres): room for the longest thrown shadow.
const GROUND_SIDE := 4.4
## The vault's height (metres), for its thrown shadow's length.
const VAULT_HEIGHT := 3.45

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
		"motion": Vector4(0, 3.36, 0, Geo.Anim.SPIN_Y)},
	"ward_static_coil": {"height": 1.52, "radius": 0.84, "glow": Color("#F2C640"),
		"motion": Vector4(0, 1.37, 0, Geo.Anim.BOB)},
	"ward_lantern_glare": {"height": 1.5, "radius": 0.84, "glow": Color("#E05CB4"),
		"motion": Vector4(-0.12, 1.27, 0, Geo.Anim.SWING)},
}
## How much larger than in the game a piece is built.
const PIECE_SCALE := 2.0

static var _meshes: Dictionary = {}
static var _maps: Dictionary = {}
static var _tops: Dictionary = {}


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
	v.add_child(_ground(VAULT_HEIGHT))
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
	ground.material_override = gm
	return ground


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
