class_name StealthPreview
extends RefCounted
## The order preview while aiming (3D3-SM1-orders, Q8, Direction F): before
## a held order is confirmed, the ground shows where the chosen crew member
## would walk, the first point a guard would see it, and how far its steps
## would be heard.
##
##   path     `route()`, a soft line from the crew member to the target: the
##            calm tone while unseen, the alarm's red from the seen point on;
##            a stretch over a raised wall in a tone of its own; no way
##            there, a soft cross on the target and no line.
##   seen     `foresee()`'s seen point: a red mark on the path, tied by a
##            fading line to the guard that would see it. A path with no
##            seen point is drawn whole in the calm tone: safe at a glance.
##   noise    `noise()` for the crew member's gait at the target: the tiles
##            its steps reach, a soft field fading with the steps, and a
##            ring under each guard that would hear them.
##
## All of it is read from RulebornReplay as the data spec gives it, only
## when the aimed crew member, the tile it stands on, the target tile or the
## realm changes (spec section 7: `foresee()` is a dry run of up to TICKS
## ticks); a change of gait reads `noise()` alone. While the heist runs under
## an open preview, a crew member walking on takes one new reading a tile it
## crosses, and one standing takes none (the card's Cost line: no dry run per
## tick); between readings only the marks are drawn again each tick, from the
## guards where they stand now. Guards that move since the reading are drawn
## where they stand, but the verdict stays the dry run's.
## Nothing here decides what a guard sees or hears. The dry run walks at the
## gait the crew member has now (the spec's foresee() takes no gait), so the
## path is called safe only when the chosen gait is that one; at another gait
## it is drawn in a plain pale tone, never the calm one (request SM1-R5).

## How far ahead the dry run looks (the data spec's cap: 10 seconds).
const TICKS := 300
## The path's width, and how high the marks sit over the zones.
const WIDTH := 0.2
const LIFT := 0.09
## The mesh's own opacity, under each mark's alpha.
const OPACITY := 0.9
## The tones: calm for unseen, the alarm's red once seen, the wall's own.
const CALM := Color("#E9F5E1")
const WALL := Color("#B9A6F0")
const NOISE := Color("#FFD447")
## The path's tone when the chosen gait is not the one the dry run walks at:
## neither safe nor seen for sure, a plain pale line.
const UNSURE := Color("#D8D2C4", 0.75)

## How many times `foresee()` has been called, for the tests.
static var foresee_calls := 0

var view: WorldView
var mesh: MeshInstance3D
## The last reading: member, tile, gait, path (Array[Vector2i]), crossing
## (the path's tiles on a wall), none (no way there), sure (the chosen gait
## is the one the dry run walks at), safe (sure and never seen), seen_tick,
## seen_at and seen_by (when seen), heard_by and the noise tiles.
var last := {}
## The heist tick the marks were last drawn at.
var drawn_tick := -1

var _key := []
var _menu_tile := Vector2i(-1, -1)
## The aim the preview shows: [member, tile, gait], or empty.
var _aim := []


## The view's preview, made on first use and kept on the view.
static func of(v: WorldView) -> StealthPreview:
	if v.has_meta("stealth_preview"):
		return v.get_meta("stealth_preview")
	var p := StealthPreview.new()
	p.view = v
	p.mesh = MeshInstance3D.new()
	p.mesh.name = "OrderPreview"
	p.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.mesh.material_override = WorldView.clear_material(OPACITY)
	p.mesh.visible = false
	v.world.add_child(p.mesh)
	v.set_meta("stealth_preview", p)
	return p


## Wires the preview into the heist screen (request SM1-R4): a held press
## opens the screen's gait menu and aims the chosen crew member at the held
## tile, at its gait; the held finger dragged onto another tile moves the menu
## and the aim with it; the menu gone, the preview goes. A held crew member's
## own menu (Stop, Drop) aims nothing. A finger pressed on a gait's button,
## before it lets go and gives the order, aims that gait.
static func hook(screen: HeistScreen) -> void:
	var p := of(screen.view)
	screen.view.held.connect(func(at: Vector2) -> void: p._open(screen, at))
	screen.view.aimed.connect(func(at: Vector2) -> void:
		if screen.gait_menu != null and screen.view.tile_at(at) != p._menu_tile:
			p._open(screen, at))


func _open(screen: HeistScreen, at: Vector2) -> void:
	screen.open_gait_menu(at)
	var menu := screen.gait_menu
	if menu == null:
		clear()
		return
	_menu_tile = view.tile_at(at)
	menu.tree_exiting.connect(func() -> void:
		if screen.gait_menu == null or screen.gait_menu == menu:
			clear())
	# A crew member on the held tile: the menu is its own (Stop, Drop).
	for c: Dictionary in view.replay.crew():
		if Vector2i((c["at"] as Vector2).floor()) == _menu_tile and c["standing"] == "Active":
			clear()
			return
	var member := screen.controller.selected
	var tile := _menu_tile
	for b: Button in menu.find_children("*", "Button", true, false):
		for g in HeistController.GAITS.size():
			if b.text == Strings.term("GAIT", HeistController.GAITS[g]):
				b.button_down.connect(func() -> void: aim(member, tile, g))
	aim(member, _menu_tile, HeistController.GAITS.find(str(_member(member).get("gait", ""))))


## Follows the heist under an open preview (from StealthZones.sight, each
## sync). The order would start from where the crew member stands, so when it
## has walked onto another tile, or the replay restarted in place (a new
## realm), the aim is read again: one `foresee()` a tile crossed, never one a
## tick (the card's Cost line). Otherwise, on a new tick, the marks are only
## drawn again where the guards stand now.
static func follow(v: WorldView) -> void:
	if not v.has_meta("stealth_preview"):
		return
	var p: StealthPreview = v.get_meta("stealth_preview")
	if not p.mesh.visible or p._aim.is_empty() or v.replay == null:
		return
	if p._key_of(p._aim[0], p._aim[1]) != p._key or v.replay.tick() < int(p.last.get("at_tick", 0)):
		p._key = []
		p.aim(p._aim[0], p._aim[1], p._aim[2])
	elif p.drawn_tick != v.replay.tick():
		p._draw()


## What a reading depends on: the replay and its realm, the crew member, the
## tile it stands on and the target tile.
func _key_of(member: int, tile: Vector2i) -> Array:
	var replay := view.replay
	var c := _member(member)
	var from := Vector2i((c["at"] as Vector2).floor()) if c.has("at") else Vector2i(-1, -1)
	return [replay.get_instance_id(), replay.realm_code(), replay.size(), member, from, tile]


## Aims crew member `member` at `tile` with gait `gait` (0 walk, 1 crouch,
## 2 run): reads what the order would do when the aim moved, and draws it.
func aim(member: int, tile: Vector2i, gait: int) -> void:
	var replay := view.replay
	if replay == null or member < 0:
		return
	_aim = [member, tile, gait]
	var key := _key_of(member, tile)
	if key != _key:
		_key = key
		_read(member, tile)
		last["gait"] = -1
	if int(last["gait"]) != gait:
		last["gait"] = gait
		# The dry run walks at the gait the member has now: only at that gait
		# is its reading sure, and only a sure reading is called safe.
		last["sure"] = HeistController.GAITS.find(str(_member(member).get("gait", ""))) == gait
		last["safe"] = last["sure"] and not last["none"] and int(last.get("seen_tick", -1)) < 0
		var n: Dictionary = replay.noise(tile.x, tile.y, gait)
		last["noise"] = n.get("tiles", PackedInt32Array())
		last["steps"] = n.get("steps", PackedByteArray())
		last["heard_by"] = n.get("heard_by", PackedInt32Array())
	_draw()
	mesh.visible = true


## Lets go of the aim: the preview leaves the ground.
func clear() -> void:
	mesh.visible = false
	_key = []
	_aim = []
	_menu_tile = Vector2i(-1, -1)


func _member(member: int) -> Dictionary:
	var crew := view.replay.crew()
	return crew[member] if member < crew.size() else {}


func _read(member: int, tile: Vector2i) -> void:
	var replay := view.replay
	var path: Array = replay.route(member, tile.x, tile.y)
	var size := replay.size()
	var on_grid := tile.x >= 0 and tile.y >= 0 and tile.x < size.x and tile.y < size.y
	var here := false
	if member < replay.crew().size():
		here = Vector2i((replay.crew()[member]["at"] as Vector2).floor()) == tile
	var walls := {}
	for w: Vector2i in replay.walls():
		walls[w] = true
	var crossing: Array[Vector2i] = []
	for t: Vector2i in path:
		if walls.has(t):
			crossing.append(t)
	var from := Vector2i((replay.crew()[member]["at"] as Vector2).floor()) if member < replay.crew().size() \
		else Vector2i(-1, -1)
	last = {"member": member, "tile": tile, "from": from, "at_tick": replay.tick(), "path": path,
		"crossing": crossing,
		"none": path.is_empty() and not here, "safe": false, "sure": false, "gait": -1}
	if not on_grid or path.is_empty():
		return
	var f: Dictionary = replay.foresee(member, tile.x, tile.y, TICKS)
	foresee_calls += 1
	last["seen_tick"] = int(f.get("seen_tick", -1))
	last["arrives"] = int(f.get("arrives", -1))
	if last["seen_tick"] >= 0:
		last["seen_at"] = f["seen_at"]
		last["seen_by"] = int(f["seen_by"])


func _ground(at: Vector2) -> Vector3:
	return view.world_at(at) + Vector3(0, LIFT, 0)


func _draw() -> void:
	drawn_tick = view.replay.tick()
	var g := StealthPaint.Sheet.new()
	_draw_noise(g)
	var path: Array = last["path"]
	if last["none"]:
		StealthPaint.cross(g, _ground(Vector2(last["tile"]) + Vector2(0.5, 0.5)), 0.6, 0.14, Palette.ALARM)
	elif not path.is_empty():
		_draw_path(g, path)
	mesh.mesh = g.mesh() if g.triangles > 0 else null


## The path: a smooth soft line, calm up to the seen point, red after it.
func _draw_path(g: Geo, path: Array) -> void:
	var crew := view.replay.crew()
	var member := int(last["member"])
	var pts: Array[Vector3] = []
	var cols: Array[Color] = []
	var seen_k := path.find(last.get("seen_at", Vector2i(-9, -9)))
	var walls: Array = last["crossing"]
	# The line starts at the crew member's feet: the reading is taken again
	# on each tile it crosses (follow()), so the path starts beside it.
	if member < crew.size():
		pts.append(_ground(crew[member]["at"]))
		cols.append(Palette.ALARM if seen_k == 0 else (CALM if last["sure"] else UNSURE))
	for k in path.size():
		var t: Vector2i = path[k]
		pts.append(_ground(Vector2(t) + Vector2(0.5, 0.5)))
		if walls.has(t):
			cols.append(WALL)
		elif seen_k >= 0 and k >= seen_k:
			cols.append(Palette.ALARM)
		else:
			cols.append(CALM if last["sure"] else UNSURE)
	# Smooth the colours with the points, so the tones blend where they meet.
	var smooth_pts := StealthPaint.smooth(pts)
	var smooth_cols := _smooth_colours(cols)
	StealthPaint.ribbon(g, smooth_pts, WIDTH, smooth_cols)
	var end := pts[-1]
	StealthPaint.soft_ring(g, end, 0.16, 0.34, smooth_cols[-1], 20)
	if seen_k >= 0:
		var at := _ground(Vector2(last["seen_at"]) + Vector2(0.5, 0.5)) + Vector3(0, 0.01, 0)
		StealthPaint.blob(g, at, 0.3, Palette.ALARM, 0.5, 18)
		StealthPaint.blob(g, at, 0.11, Color(Palette.PAPER, 0.95), 0.6, 12)
		var by := int(last["seen_by"])
		var guards := view.replay.guards()
		if by >= 0 and by < guards.size():
			var gat := _ground(guards[by]["at"]) + Vector3(0, 0.01, 0)
			var tether: Array[Vector3] = [at, at.lerp(gat, 0.5), gat]
			var tc: Array[Color] = [Color(Palette.ALARM, 0.9), Color(Palette.ALARM, 0.6), Color(Palette.ALARM, 0.25)]
			StealthPaint.ribbon(g, tether, 0.08, tc)
			StealthPaint.soft_ring(g, gat, 0.3, 0.5, Color(Palette.ALARM, 0.9), 20)


## Chaikin's cut applied to the colours as StealthPaint.smooth does the points.
static func _smooth_colours(cols: Array[Color], rounds := 2) -> Array[Color]:
	var out := cols
	for r in rounds:
		if out.size() < 3:
			return out
		var next: Array[Color] = [out[0]]
		for k in out.size() - 1:
			next.append(out[k].lerp(out[k + 1], 0.25))
			next.append(out[k].lerp(out[k + 1], 0.75))
		next.append(out[-1])
		out = next
	return out


## The noise: a soft field over the tiles the steps reach, strongest at the
## target and fading with the steps; each corner of the field takes the
## share of its four tiles that are reached, so its rim is a fade, never a
## tile outline. A ring under each guard that would hear.
func _draw_noise(g: Geo) -> void:
	var tiles: PackedInt32Array = last.get("noise", PackedInt32Array())
	if tiles.is_empty():
		return
	var steps: PackedByteArray = last.get("steps", PackedByteArray())
	var size := view.replay.size()
	var reach := 1
	for s in steps:
		reach = maxi(reach, s)
	var strength := {}
	for k in tiles.size():
		var s := float(steps[k]) if k < steps.size() else 0.0
		strength[tiles[k]] = 0.95 - 0.25 * s / float(reach)
	var near := {}
	for t: int in strength:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var x := t % size.x + dx
				var y := t / size.x + dy
				if x >= 0 and y >= 0 and x < size.x and y < size.y:
					near[y * size.x + x] = true
	for t: int in near:
		var p := Vector2i(t % size.x, t / size.x)
		var c := view.world_at(Vector2(p) + Vector2(0.5, 0.5)) + Vector3(0, LIFT - 0.02, 0)
		var a := []
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			a.append(_corner(strength, p + corner, size))
		if a.max() <= 0.0:
			continue
		var v := [c + Vector3(-0.5, 0, -0.5), c + Vector3(0.5, 0, -0.5), c + Vector3(0.5, 0, 0.5),
			c + Vector3(-0.5, 0, 0.5)]
		var col: Array[Color] = []
		for k in 4:
			col.append(Color(NOISE, a[k]))
		StealthPaint.tri(g, v[0], v[1], v[2], col[0], col[1], col[2])
		StealthPaint.tri(g, v[0], v[2], v[3], col[0], col[2], col[3])
	var guards := view.replay.guards()
	for gi: int in last.get("heard_by", PackedInt32Array()):
		if gi < guards.size():
			var at := _ground(guards[gi]["at"]) + Vector3(0, 0.01, 0)
			StealthPaint.soft_ring(g, at, 0.24, 0.46, Color(NOISE.darkened(0.2), 0.95), 20)
			StealthPaint.soft_ring(g, at, 0.5, 0.64, Color(NOISE.darkened(0.2), 0.6), 20)


## A field corner's strength: the mean of the four tiles that meet at it.
static func _corner(strength: Dictionary, corner: Vector2i, size: Vector2i) -> float:
	var s := 0.0
	for d: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		var q := corner + d
		if q.x >= 0 and q.y >= 0 and q.x < size.x and q.y < size.y:
			s += float(strength.get(q.y * size.x + q.x, 0.0))
	return s / 4.0
