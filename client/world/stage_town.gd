class_name StageTown
extends Node3D
## A realm's buildings at their levels and the workers at its producers
## (§23.2's realm view: "buildings, workers, pylons"): each building from the
## kit's §21.5 look for its level on the island's footprint, all of them one
## inked mesh (§21.3), and each worker a figure at its producer's door,
## working — a hop and a lean, each on its own beat (§21.1: "gentle physical
## humour"). Where a building stands is the island's; its level is the
## universe view's; who works there is the home's.

## The kinds whose look has a chimney (`BuildingKit`'s house), which smoke.
const CHIMNEYS := ["hearth", "storehouse", "library", "keeper_s_spire"]

static var _toon: Shader = load("res://world/toon.gdshader")

var view: StageView
var houses: MeshInstance3D
## The buildings' fine parts (windows, frames, flags), drawn without ink.
var trim: MeshInstance3D
## Each building as drawn: {kind, at, side, level, mid}, for taps and pins.
var placed: Array[Dictionary] = []
## Smoke from the chimneys and the ring under a chosen building.
var smoke: MeshInstance3D
var ring: MeshInstance3D
var _workers: Array[Node3D] = []
## Residents strolling between the doors: {node, share of the round}, and
## the doors.
var _strollers: Array[Dictionary] = []
var _doors: Array[Vector3] = []
var _puffs: Array[Vector3] = []
var _chosen := {}
var _clock := 0.0


func _init(on: StageView) -> void:
	view = on
	name = "Town"
	houses = MeshInstance3D.new()
	# The kit's own toon: it reads each part's foot and motion from the
	# kit's vertex data (kit_toon.gdshader), which the plain toon does not.
	houses.material_override = RealmKit.material("toon", true)
	add_child(houses)
	trim = MeshInstance3D.new()
	trim.material_override = RealmKit.material("toon")
	add_child(trim)
	smoke = MeshInstance3D.new()
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	smoke.material_override = m
	add_child(smoke)
	ring = MeshInstance3D.new()
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.material_override = WorldView.material(_toon)
	add_child(ring)
	on.layers.add_child(self)


## Draws `buildings` ({kind, at, side, level}, as `StageRealm.buildings`
## gives them) and, for each `producers` entry {kind, workers}, a figure per
## worker by its building; `who` gives each worker's {kind, role} by id.
func build(buildings: Array[Dictionary], colours: Dictionary, producers: Array, who: Dictionary) -> void:
	for w: Node3D in _workers:
		w.queue_free()
	_workers.clear()
	placed.clear()
	_puffs.clear()
	choose({})
	var g := Geo.new()
	var fine := Geo.new()
	for c: Node in get_children():
		if WorldModel.is_model(c):
			remove_child(c)
			c.queue_free()
	WorldModel.ask(g)
	for b: Dictionary in buildings:
		var at: Vector2i = b["at"]
		var side: int = b["side"]
		var corner := view.tile_point(at)
		var mid := corner + Vector3((side - 1) / 2.0, 0, (side - 1) / 2.0)
		# The kit's mid level at the home camera (§21.3), its fine parts
		# without the ink line.
		BuildingKit.build(g, str(b["kind"]), mid, side, int(b["level"]), colours, fine, null, 0.0, BuildingKit.MID)
		# A doorstep of flagstones, so a building sits on the realm.
		g.box(Geo.place(mid + Vector3(0, 0.02, side * 0.5)), Vector3(0.5, 0.04, 0.3), colours["stone"])
		var shown := b.duplicate()
		shown["mid"] = mid
		placed.append(shown)
		if str(b["kind"]) in CHIMNEYS:
			var w := side - 0.32
			_puffs.append(mid + Vector3(w * 0.25, 1.75, 0))
	houses.mesh = g.mesh()
	trim.mesh = fine.mesh()
	for m: MeshInstance3D in WorldModel.placed(g, BuildingKit.MID):
		WorldModel.by_hour(m, view.look.hour, WorldModel.sun_of(view))
		add_child(m)
	# The kit's share of the lift (WorldLook.KIT_EASE): the town sits under the
	# view's layers, outside the statics the look eases at each hour (M101).
	view.look.ease_ground(self)
	# The town's sculpted buildings join the view's one batch (M119: no more
	# draws than main).
	WorldModel.rebatch(view.world)
	for p: Dictionary in producers:
		var home := _find(str(p["kind"]))
		if home.is_empty():
			continue
		var ids: Array = p.get("workers", [])
		for k in ids.size():
			_worker(home, k, ids.size(), who.get(int(ids[k]), {}))


func _find(kind: String) -> Dictionary:
	for b: Dictionary in placed:
		if str(b["kind"]) == kind:
			return b
	return {}


## The building on tile `t`, or {}.
func at_tile(t: Vector2i) -> Dictionary:
	for b: Dictionary in placed:
		var a: Vector2i = b["at"]
		var s: int = b["side"]
		if t.x >= a.x and t.y >= a.y and t.x < a.x + s and t.y < a.y + s:
			return b
	return {}


## Worker `k` of `n` before the building's door, turned toward the camera:
## its own kind's model (§21.6) playing the design's `work` clip, or the
## stand-in figure of its role where the model is not exported.
func _worker(home: Dictionary, k: int, n: int, who: Dictionary) -> void:
	var side: int = home["side"]
	var mid: Vector3 = home["mid"]
	var along := (k - (n - 1) / 2.0) * 0.55
	var root := Node3D.new()
	root.position = mid + Vector3(along, 0, side * 0.5 + 0.45)
	root.rotation.y = PI - 0.45 + 0.3 * k
	var kind := str(who.get("kind", ""))
	var role := str(who.get("role", ""))
	var body: Node3D = null
	if kind != "" and CreatureModel.manifest().has(kind):
		var model := CreatureModel.make(StringName(kind))
		if model != null:
			model.play(&"work")
			# At the realm's zoom a worker stands a few dozen pixels tall:
			# its ink pass would double its triangles for a line no one
			# sees (§21.3's budget), so it goes; the buildings keep theirs.
			if model.material() != null:
				model.material().next_pass = null
			root.set_meta("model", true)
			body = model
	if body == null:
		body = WorldView._instance(ActorBuilder.mesh(role if role != "" else "Carrier"), WorldView.material(_toon, true))
		body.scale = Vector3.ONE * 0.9
	body.name = "Body"
	root.add_child(body)
	root.set_meta("beat", float(k) * 0.9 + mid.x * 0.37)
	add_child(root)
	_workers.append(root)


## A chosen building ringed in gold at its foot, and lifted a hop; {} for
## none.
func choose(b: Dictionary) -> void:
	_chosen = b
	if b.is_empty():
		ring.mesh = null
		return
	var g := Geo.new()
	var side: int = b["side"]
	g.ring(Geo.place((b["mid"] as Vector3) + Vector3(0, 0.04, 0)), side * 0.62, side * 0.62 + 0.14, Palette.MOTION, 28)
	ring.mesh = g.mesh()


## The realm's residents not at work (the home view's characters who live
## here: §10's homes): each idle one strolls the round of the buildings'
## doors, each resting one naps by the Hearth (or the first building), with
## the design's `walk` and `nap` clips. `who` is [{kind, state}].
func residents(who: Array) -> void:
	for d: Dictionary in _strollers:
		(d["node"] as Node3D).queue_free()
	_strollers.clear()
	_doors.clear()
	for b: Dictionary in placed:
		_doors.append((b["mid"] as Vector3) + Vector3(0, 0, int(b["side"]) * 0.5 + 0.9))
	if _doors.is_empty():
		return
	var bed: Dictionary = _find("hearth") if not _find("hearth").is_empty() else placed[0]
	var napping := 0
	for i in who.size():
		var c: Dictionary = who[i]
		var kind := str(c.get("kind", ""))
		if kind == "" or not CreatureModel.manifest().has(kind):
			continue
		var model := CreatureModel.make(StringName(kind))
		if model == null:
			continue
		if model.material() != null:
			model.material().next_pass = null
		add_child(model)
		if str(c.get("state", "")) == "resting":
			model.play(&"nap")
			var side: int = bed["side"]
			model.position = (bed["mid"] as Vector3) + Vector3(side * 0.5 + 0.35, 0, 0.3 + 0.6 * napping)
			model.rotation.y = PI * 0.75
			napping += 1
		elif _doors.size() > 1:
			model.play(&"walk")
			_strollers.append({"node": model, "share": 0.0})
	# Spread evenly round the doors, each its share of the round.
	for k in _strollers.size():
		_strollers[k]["share"] = (k + 0.5) / float(_strollers.size())
	_stroll(0.0)


## Each stroller `t` seconds round the doors, at a walking pace.
func _stroll(t: float) -> void:
	if _doors.size() < 2:
		return
	var legs: Array[float] = []
	var round_trip := 0.0
	for k in _doors.size():
		var leg := _doors[k].distance_to(_doors[(k + 1) % _doors.size()])
		legs.append(leg)
		round_trip += leg
	for d: Dictionary in _strollers:
		var along := fposmod(t * 0.55 + float(d["share"]) * round_trip, maxf(0.01, round_trip))
		var k := 0
		while along > legs[k] and k < legs.size() - 1:
			along -= legs[k]
			k += 1
		var a := _doors[k]
		var b := _doors[(k + 1) % _doors.size()]
		var node := d["node"] as Node3D
		node.position = a.lerp(b, clampf(along / maxf(0.01, legs[k]), 0.0, 1.0))
		var dir := b - a
		node.rotation.y = atan2(-dir.x, -dir.z)


func worker_count() -> int:
	return _workers.size()


func _process(delta: float) -> void:
	_clock += delta
	if Settings.reduced_motion:
		return
	_smoke()
	_stroll(_clock)
	if not _chosen.is_empty():
		ring.scale = Vector3.ONE * (1.0 + 0.04 * sin(_clock * 4.0))
		var mid: Vector3 = _chosen["mid"]
		ring.position = mid - mid * ring.scale
	for w: Node3D in _workers:
		if w.get_meta("model", false):
			continue
		var t: float = _clock * 2.4 + float(w.get_meta("beat"))
		var body := w.get_node("Body") as Node3D
		# A worker's hop and lean into the work, then a breath.
		var hop := maxf(0.0, sin(t * 2.0))
		body.position.y = hop * 0.08
		body.rotation.x = -0.18 * maxf(0.0, sin(t * 2.0 + 0.6))
		body.scale = Vector3.ONE * 0.9 * Vector3(1.0 + 0.04 * (1.0 - hop), 0.95 + 0.07 * hop, 1.0)


## Each chimney's smoke: three puffs rising, swelling and thinning, each on
## its own beat; one mesh for all of them.
func _smoke() -> void:
	if _puffs.is_empty():
		smoke.mesh = null
		return
	var g := Geo.new()
	for i in _puffs.size():
		for k in 3:
			var t := fmod(_clock * 0.35 + k / 3.0 + i * 0.27, 1.0)
			var at: Vector3 = _puffs[i] + Vector3(0.25 * t + 0.05 * sin(t * 9.0 + i), 1.4 * t, -0.1 * t)
			g.ball(Geo.place(at), 0.1 + 0.2 * t, Color(0.96, 0.95, 1.0, 0.75 * (1.0 - t)), 3, 7)
	smoke.mesh = g.mesh()
