class_name WorldModel
## The world's sculpted buildings (3D quality plan, task H): models sculpted,
## painted and baked in advance by tools/art/world/export_world.mjs, loaded
## from res://art/world/ in place of PieceKit's assembled pieces. The vault
## is the first; every other kind keeps its assembled version.
##
## Each model carries one material: its painted colour, its relief normals
## and its masks, lit in one of D16's two looks: "toon" (the four-step ramp
## and the ink outline, the default) or "soft" (a smooth painted light, no
## outline).

const SHADER := preload("res://world/world_model.gdshader")
const OUTLINE := preload("res://world/outline.gdshader")
const VAULT := "res://art/world/vault.glb"
## The lid turns on its hinge to this angle (radians, about x) when open:
## tools/art/world/vault.mjs's OPEN_ANGLE.
const VAULT_OPEN_ANGLE := -1.95
## The roof colour the paint was painted in: the heart realm's (KitStyle).
const PAINTED_ROOF := Color("#9C3380")

## The look a model takes when its caller names none: "toon" in the game.
## The D16 shot (tests/shots/hero_look.gd) sets "soft" to show the other.
static var default_look := "toon"
static var _maps: Dictionary = {}


## The vault, shut or open, its roof in `realm_type`'s colour, in `look`
## (default_look when empty).
static func vault(open: bool, realm_type := "heart", look := "") -> Node3D:
	if look == "":
		look = default_look
	var v := (load(VAULT) as PackedScene).instantiate() as Node3D
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("paint", _map("vault_paint.jpg"))
	m.set_shader_parameter("relief", _map("vault_relief.jpg"))
	m.set_shader_parameter("mask", _map("vault_mask.png"))
	m.set_shader_parameter("roof", KitStyle.of(realm_type)["roof"])
	m.set_shader_parameter("roof_painted", PAINTED_ROOF)
	m.set_shader_parameter("soft", 1.0 if look == "soft" else 0.0)
	if look != "soft":
		var o := ShaderMaterial.new()
		o.shader = OUTLINE
		m.next_pass = o
	for n in v.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	set_open(v, open)
	return v


## Opens or shuts the vault: the lid turns on its hinge, the hoard shows.
static func set_open(v: Node3D, open: bool) -> void:
	var lid := v.find_child("Lid", true, false) as Node3D
	if lid != null:
		lid.rotation.x = VAULT_OPEN_ANGLE if open else 0.0
	var hoard := v.find_child("Hoard", true, false) as Node3D
	if hoard != null:
		hoard.visible = open
	v.set_meta("open", open)


## The model's one material.
static func surface_material(v: Node3D) -> ShaderMaterial:
	for n in v.find_children("*", "MeshInstance3D", true, false):
		var m := (n as MeshInstance3D).material_override as ShaderMaterial
		if m != null:
			return m
	return null


## The glow by the hour, as RealmKit.by_hour does for the kit: what glows
## shines brighter at dusk and at night.
static func by_hour(v: Node3D, hour: int) -> void:
	var m := surface_material(v)
	if m != null:
		m.set_shader_parameter("night", {"day": 0.0, "dusk": 0.5, "night": 1.0}[RealmPalette.hour_key(hour)])


static func _map(file: String) -> Texture2D:
	if not _maps.has(file):
		_maps[file] = load("res://art/world/" + file)
	return _maps[file]
