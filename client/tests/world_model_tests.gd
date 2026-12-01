class_name WorldModelTests
extends RefCounted
## 3D1-WM1-hero-piece (docs/art/3d-quality/plan.md, task H): the Vault is the
## sculpted, painted model exported by tools/art/world/export_world.mjs to
## client/art/world/, loaded in place of the assembled one, in the heist and
## at home, with its foot on the ground at its tile.

const SOURCE := "res://art/world/vault.glb"
const LOADER := "res://world/world_model.gd"

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _heist()
	await _home()
	_open_and_looks()


## The loaded scene under a view's vault, or null.
static func loaded(vault: Node3D) -> Node3D:
	if vault == null:
		return null
	if vault.scene_file_path == SOURCE:
		return vault
	for n: Node in vault.find_children("*", "Node3D", true, false):
		if (n as Node3D).scene_file_path == SOURCE:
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


## What the test reads off a view: loaded or not, and the foot against the
## ground at the vault's tile.
func _read(view: WorldView) -> Dictionary:
	var v: Dictionary = view.replay.vault() if view.replay != null else {}
	var ground := view.world_at(v["at"]).y if v.has("at") else 0.0
	var model := loaded(view._vault)
	var b := box(view._vault) if view._vault != null else AABB()
	return {"model": model != null, "foot": b.position.y - ground, "size": b.size,
		"meshes": model.find_children("*", "MeshInstance3D", true, false).size() if model != null else 0}


func _ok(r: Dictionary) -> bool:
	return r["model"] and int(r["meshes"]) > 0 and absf(float(r["foot"])) < 0.03 and (r["size"] as Vector3).y > 0.8


func _heist() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	var r := _read(view)
	check.call("the heist's Vault is the sculpted, painted model loaded from client/art/world/vault.glb, its foot on the "
			+ "ground at its tile (3D1-WM1-hero-piece)", _ok(r), "%s" % [r])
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
	check.call("the realm at home shows the same loaded Vault model, its foot on the ground at its tile "
			+ "(3D1-WM1-hero-piece)", _ok(r), "%s" % [r])
	screen.queue_free()
	await tree.process_frame


## The open Vault swings its lid back and shows its hoard; both looks (D16)
## are offered, toon with its outline and soft without.
func _open_and_looks() -> void:
	# Loaded by path, so the suite still parses before the model's loader exists.
	var wm: Script = load(LOADER) if ResourceLoader.exists(LOADER) else null
	var shut: Node3D = wm.call(&"vault", false) if wm != null else null
	var open: Node3D = wm.call(&"vault", true) if wm != null else null
	var ok := shut != null and open != null
	var detail := "missing"
	if ok:
		var lid_s := shut.find_child("Lid", true, false) as Node3D
		var lid_o := open.find_child("Lid", true, false) as Node3D
		var hoard_s := shut.find_child("Hoard", true, false) as Node3D
		var hoard_o := open.find_child("Hoard", true, false) as Node3D
		ok = lid_s != null and lid_o != null and hoard_s != null and hoard_o != null \
			and absf(lid_o.rotation.x) > 1.0 and absf(lid_s.rotation.x) < 0.01 \
			and hoard_o.visible and not hoard_s.visible
		var toon: ShaderMaterial = wm.call(&"surface_material", shut)
		var soft_v: Node3D = wm.call(&"vault", false, "heart", "soft")
		var soft: ShaderMaterial = wm.call(&"surface_material", soft_v)
		ok = ok and toon != null and toon.next_pass != null and soft != null and soft.next_pass == null
		detail = "lid %s/%s hoard %s/%s, outline %s/%s" % [_rot(lid_s), _rot(lid_o), _shown(hoard_s), _shown(hoard_o),
			toon != null and toon.next_pass != null, soft != null and soft.next_pass != null]
		soft_v.free()
	check.call("the open Vault swings its lid back and shows its hoard, and the model offers both looks of D16: toon "
			+ "with its outline, soft without (3D1-WM1-hero-piece)", ok, detail)
	if shut != null:
		shut.free()
	if open != null:
		open.free()


static func _rot(n: Node3D) -> String:
	return str(n.rotation) if n != null else "missing"


static func _shown(n: Node3D) -> String:
	return str(n.visible) if n != null else "missing"
