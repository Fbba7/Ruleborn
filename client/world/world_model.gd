class_name WorldModel
## The world's sculpted buildings (3D quality plan, task H): models sculpted,
## painted and baked in advance by tools/art/world/export_world.mjs, loaded
## from res://art/world/ in place of PieceKit's assembled pieces. The vault
## is the first; every other kind keeps its assembled version.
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
const GROUND := preload("res://world/world_ground.gdshader")
const DIR := "res://art/world/"
## The paint was painted in the heart realm's colours: the tint's reference.
const PAINTED_REALM := "heart"
## The ground piece's side (metres): room for the longest thrown shadow.
const GROUND_SIDE := 4.4
## The vault's height (metres), for its thrown shadow's length.
const VAULT_HEIGHT := 1.6

static var _meshes: Dictionary = {}
static var _maps: Dictionary = {}


## The model's files at a level: "vault" -> res://art/world/vault.glb (FULL)
## or vault_mid.glb (MID).
static func source(kind: String, detail: int) -> String:
	return DIR + kind + ("" if detail == BuildingKit.FULL else "_mid") + ".glb"


## The vault, shut or open, in `realm_type`'s colours, at `detail`
## (BuildingKit.FULL or MID).
static func vault(open: bool, realm_type := "heart", detail := BuildingKit.FULL) -> Node3D:
	var src := source("vault", detail)
	var v := Node3D.new()
	v.name = "Vault"
	v.set_meta("model", src)
	v.set_meta("detail", detail)
	v.set_meta("realm", realm_type)
	var body := MeshInstance3D.new()
	body.name = "Body"
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.material_override = _body_material(src, realm_type)
	v.add_child(body)
	var ground := MeshInstance3D.new()
	ground.name = "Ground"
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * GROUND_SIDE
	ground.mesh = quad
	ground.position.y = 0.015
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gm := ShaderMaterial.new()
	gm.shader = GROUND
	gm.set_shader_parameter("height", VAULT_HEIGHT)
	ground.material_override = gm
	v.add_child(ground)
	set_open(v, open)
	by_hour(v, 12)
	return v


## Opens or shuts the vault: the body becomes the open model (the lid swung
## back on its hinge, the hoard showing) or the shut one.
static func set_open(v: Node3D, open: bool) -> void:
	var body := v.get_node_or_null("Body") as MeshInstance3D
	if body != null:
		body.mesh = _mesh(str(v.get_meta("model")), "Open" if open else "Shut")
	v.set_meta("open", open)


## The model's body material.
static func surface_material(v: Node3D) -> ShaderMaterial:
	var body := v.get_node_or_null("Body") as MeshInstance3D
	return body.material_override as ShaderMaterial if body != null else null


## The hour's light, as RealmKit.by_hour does for the kit: what glows shines
## brighter at dusk and at night, and the thrown shadow falls away from the
## realm's sun.
static func by_hour(v: Node3D, hour: int) -> void:
	var m := surface_material(v)
	if m != null:
		m.set_shader_parameter("night", {"day": 0.0, "dusk": 0.5, "night": 1.0}[RealmPalette.hour_key(hour)])
	var ground := v.get_node_or_null("Ground") as MeshInstance3D
	if ground != null:
		var sun := RealmPalette.sun_from(hour, str(v.get_meta("realm", PAINTED_REALM)))
		(ground.material_override as ShaderMaterial).set_shader_parameter("sun", sun)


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
		var scene := (load(src) as PackedScene).instantiate()
		var found := {}
		for n: Node in scene.find_children("*", "MeshInstance3D", true, false):
			found[str(n.name)] = (n as MeshInstance3D).mesh
		scene.free()
		_meshes[src] = found
	return (_meshes[src] as Dictionary).get(which)


static func _map(file: String) -> Texture2D:
	if not _maps.has(file):
		_maps[file] = load(file)
	return _maps[file]
