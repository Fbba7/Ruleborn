class_name StealthZones
extends RefCounted
## What a guard sees, drawn flat on the ground (3D3-SM1-stealth, Q7). It
## takes FxGround.sight's place in WorldView.sync:
##
##   zones     the shown guard's near, mid and far zone from `zones()`, one
##             tone each: the alarm's red, strongest near, a step lighter
##             and fainter for mid and far, the corner of the eye fainter
##             still. Told apart in gray too, not by hue.
##   cover     on a tile of a shown zone only (Q5): an ink dot where the
##             tile is unlit, a pale ring where a crew member would be
##             hidden now (bit 4, D23), from `cover()`. A lantern-lit tile hides nothing and has no mark.
##   heard     rings on the tile a guard heard a sound from, from guards()'
##             `heard`, held for HEARD_SECONDS after the tick it was heard.
##   cones     every other guard on its feet keeps FxGround's thin cone.
##
## All of it is read from RulebornReplay as the data spec gives it; nothing
## here decides what a guard sees or how aware it is.

## Each zone's strength (bits 0 and 1 of a `zones()` byte: 1 near, 2 mid, 3
## far), the vertex alpha the overlay's material multiplies.
const TONE := [0.0, 1.0, 0.66, 0.44]
## How much each zone lightens the alarm's red, so the zones step in gray.
const LIGHTEN := [0.0, 0.0, 0.22, 0.45]
## The corner of the eye (bit 2) draws its zone at this share of the tone.
const CORNER := 0.45
## The overlay's own opacity, under the vertex alpha.
const OPACITY := 0.62
## The sight edge's own opacity (WorldView makes it clear_material(0.9)).
const EDGE_OPACITY := 0.9
## How long a heard sound's rings stay, in seconds of the heist.
const HEARD_SECONDS := 1.5

## How many times `zones()` has been read, for the tests (spec section 8:
## once on a change of guard or tick, never every frame).
static var zone_calls := 0
## The tiles last drawn: tile -> its `zones()` byte.
static var drawn := {}
## The cover marks last drawn: tile -> "dark" or "hide".
static var marks := {}

## The last read: its key, the zone bytes and the cover bytes.
static var _key := []
static var _zones := PackedByteArray()
static var _cover := PackedByteArray()
## The sounds heard and still shown, per view: view id -> {replay: replay id,
## guards: {guard index -> {tile: Vector2i, tick: int}}}. A new replay on the
## view clears them, and each view keeps its own.
static var _held := {}


## The vertex alpha a zone byte is drawn at: 0 for a tile not seen.
static func tone(z: int) -> float:
	var t: float = TONE[z & 3]
	return t * CORNER if z & 4 else t


## A zone's colour, its tone in the alpha.
static func colour(z: int) -> Color:
	var c: Color = Palette.ALARM.lightened(LIGHTEN[z & 3])
	c.a = tone(z)
	return c


## The mark a tile carries: "" outside a shown zone (bits 0 and 1 clear), on
## a lantern-lit tile (cover bit 1), or where nothing hides; "hide" where a
## crew member standing still would be hidden now (bit 4, "hides now", D23:
## the bush rule applied by the simulation, never counted here); else "dark"
## on an unlit tile (bit 0). The feature bits 2 and 3 alone mark nothing.
static func cover_mark(z: int, c: int) -> String:
	if z & 3 == 0 or c & 2:
		return ""
	if c & 16:
		return "hide"
	if c & 1:
		return "dark"
	return ""


## The tiles a guard's heard sound rings on: the `heard` key's tile, none
## when the key is absent or the guard is down.
static func ripples(g: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if g.has("heard") and not g.get("down", false):
		out.append(g["heard"])
	return out


## The tile guard `index` heard a sound from and still shows, or (-1, -1).
static func held(view: WorldView, index: int) -> Vector2i:
	var mine := _mine(view)
	if not mine.has(index):
		return Vector2i(-1, -1)
	return mine[index]["tile"]


## For the tests: holds a sound guard `index` heard at `tile` on `tick`.
static func hold_for_tests(view: WorldView, index: int, tile: Vector2i, tick: int) -> void:
	_mine(view)[index] = {"tile": tile, "tick": tick}


## The view's held sounds, emptied when its replay is not the one they were
## heard in; views gone are dropped.
static func _mine(view: WorldView) -> Dictionary:
	var id := view.get_instance_id()
	var rid := view.replay.get_instance_id() if view.replay != null else 0
	var entry: Dictionary = _held.get(id, {})
	if entry.get("replay", -1) != rid:
		for k: int in _held.keys():
			if not is_instance_id_valid(k):
				_held.erase(k)
		entry = {"replay": rid, "guards": {}}
		_held[id] = entry
	return entry["guards"]


## The shown guard's zones and the tick's cover, read once for a view, a
## replay, a guard and a tick.
static func _read(view: WorldView, shown: int) -> void:
	var key := [view.get_instance_id(), view.replay.get_instance_id(), shown, view.replay.tick()]
	if key == _key:
		return
	_key = key
	_zones = view.replay.zones(shown) if shown >= 0 else PackedByteArray()
	_cover = view.replay.cover()
	if shown >= 0:
		zone_calls += 1


## Holds each heard sound for HEARD_SECONDS; a scrub back clears them.
static func _hold(view: WorldView, guards: Array) -> void:
	var now := view.replay.tick()
	var mine := _mine(view)
	for i: int in mine.keys():
		var age: int = now - int(mine[i]["tick"])
		if age < 0 or age > int(HEARD_SECONDS * WorldView.TPS) or i >= guards.size() or guards[i]["down"]:
			mine.erase(i)
	for i in guards.size():
		for tile in ripples(guards[i]):
			mine[i] = {"tile": tile, "tick": now}


static func sight(view: WorldView) -> void:
	var g := Geo.new()
	var edge := Geo.new()
	var shown := view.shown_guard()
	var guards := view.replay.guards()
	_read(view, shown)
	_hold(view, guards)
	drawn = {}
	marks = {}
	var size := view._size
	for t in _zones.size():
		if _zones[t] & 3 != 0:
			drawn[t] = _zones[t]
	for t: int in drawn:
		var z: int = drawn[t]
		var p := Vector2i(t % size.x, t / size.x)
		var c := view.world_at(Vector2(p) + Vector2(0.5, 0.5))
		if z & 4:
			# The corner of the eye goes on the edge mesh, so the overlay keeps
			# exactly the tiles the guard sees (world_tests' 21.12 check); its
			# alpha is rescaled to the overlay's opacity under the edge's.
			var col := colour(z)
			col.a *= OPACITY / EDGE_OPACITY
			edge.box(Geo.place(c + Vector3(0, 0.03, 0)), Vector3(0.98, 0.02, 0.98), col)
		else:
			g.box(Geo.place(c + Vector3(0, 0.03, 0)), Vector3(0.98, 0.02, 0.98), colour(z))
		_edges(edge, c, p, z, size)
		var mark := cover_mark(z, _cover[t] if t < _cover.size() else 0)
		if mark != "":
			marks[t] = mark
			_cover_at(edge, c, mark)
	var mine := _mine(view)
	for i: int in mine:
		_rings_at(edge, view, mine[i]["tile"], view.replay.tick() - int(mine[i]["tick"]))
	for i in guards.size():
		var gd: Dictionary = guards[i]
		if i == shown or gd["down"] or i >= view._guards.size():
			continue
		FxGround.cone_outline(edge, view._guards[i].position + Vector3(0, 0.05, 0), float(gd["facing"]),
			float(gd["cone"]), float(gd["far"]))
	view.overlay.mesh = g.mesh()
	view.sight_edge.mesh = edge.mesh()
	if not view.overlay.has_meta("stealth"):
		view.overlay.set_meta("stealth", true)
		view.overlay.material_override = WorldView.clear_material(OPACITY)


## The lines round a zone tile: a dark red line where the sight ends, a thin
## pale line where one zone meets the next, so the steps read as bands.
static func _edges(edge: Geo, c: Vector3, p: Vector2i, z: int, size: Vector2i) -> void:
	for side: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q := p + side
		var other := 0
		if q.x >= 0 and q.y >= 0 and q.x < size.x and q.y < size.y:
			other = int(drawn.get(q.y * size.x + q.x, 0))
		var col: Color
		var w := 0.07
		if other & 3 == 0:
			col = Palette.ALARM.darkened(0.35)
		elif other & 3 > z & 3:
			# Drawn once, by the nearer zone's tile.
			col = Color(Palette.PAPER, 0.85)
			w = 0.035
		else:
			continue
		var mid := c + Vector3(side.x * 0.47, 0.045, side.y * 0.47)
		var along := Vector3(absf(side.y), 0, absf(side.x))
		edge.box(Geo.place(mid), along + Vector3(absf(side.x), 0, absf(side.y)) * w + Vector3(0, 0.02, 0), col)


## A cover mark on a zone tile: an ink dot on an unlit tile, a pale green
## ring where the crew could hide. Shape tells them apart, not colour.
static func _cover_at(edge: Geo, c: Vector3, mark: String) -> void:
	var at := Geo.place(c + Vector3(0, 0.06, 0))
	if mark == "dark":
		edge.ring(at, 0.0, 0.17, Color(Palette.INK, 0.85), 12)
	else:
		edge.ring(at, 0.15, 0.25, Color("#C9F2C2", 0.95), 14)


## A heard sound's rings, spreading from its tile while it is held.
static func _rings_at(edge: Geo, view: WorldView, tile: Vector2i, age: int) -> void:
	var c := view.world_at(Vector2(tile) + Vector2(0.5, 0.5)) + Vector3(0, 0.07, 0)
	var share := clampf(float(age) / (HEARD_SECONDS * WorldView.TPS), 0.0, 1.0)
	edge.ring(Geo.place(c), 0.0, 0.12, Color(Palette.PAPER, 0.95), 10)
	for k in 2:
		var r := 0.22 + 0.2 * k + 0.12 * share
		edge.ring(Geo.place(c), r, r + 0.05, Color(Palette.PAPER, 0.9 - 0.3 * k), 20)
