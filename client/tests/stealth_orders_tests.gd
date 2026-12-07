class_name StealthOrdersTests
extends RefCounted
## The order preview while aiming (3D3-SM1-orders, Q8): the path from
## `route()`, the first point a guard would see the crew member from
## `foresee()`, how far the chosen gait carries from `noise()`, all read from
## the extension when the aim's crew member, its tile or the target tile
## changes (never per tick), and drawn in the same soft, painted finish as the
## stealth zones (D27, OV-R10). The reading is the one taken when the aim last
## moved: guards that move since are drawn where they stand, and the verdict
## stays the dry run's.

## The tile the probe found seen on the way (guard 0 sees crew 0 at (6, 2)),
## and one found safe, from WorldTests.island() 30 ticks after the landing.
const SEEN_TO := Vector2i(6, 7)
const SAFE_TO := Vector2i(2, 2)
## One aim's worst cost while dragging, in milliseconds: well inside a frame
## at 60 fps with the rest of the screen (§21.3).
const AIM_MS := 8.0

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _screen()
	await _preview()
	await _budget()
	_soft_zones_and_shapes()
	_eyes()
	await StealthFinishTests.new(tree, check).run()


## On the heist screen: holding the ground aims the chosen crew member there
## and the preview shows at once; dragging the held finger moves the aim (one
## dry run a tile, the menu rebuilt there); the menu gone, the preview goes
## (request SM1-R4).
func _screen() -> void:
	var maker := WorldView.figure_maker
	App.services.store.dispatch(&"heist_started", {})
	var screen: HeistScreen = load("res://scenes/heist_screen.tscn").instantiate()
	tree.root.add_child(screen)
	await tree.process_frame
	screen.set_process(false)
	screen.controller.land_here()
	screen.view.show_replay(screen.controller.world)
	var p := StealthPreview.of(screen.view)
	screen.view.held.emit(screen.view.screen_at(Vector2i(6, 6)))
	var aimed: bool = p.mesh.visible and p.last.get("tile", Vector2i(-1, -1)) == Vector2i(6, 6)
	var before := StealthPreview.foresee_calls
	screen.view.aimed.emit(screen.view.screen_at(Vector2i(6, 6)))
	screen.view.aimed.emit(screen.view.screen_at(Vector2i(7, 6)))
	var dragged: bool = p.last.get("tile", Vector2i(-1, -1)) == Vector2i(7, 6) \
		and StealthPreview.foresee_calls - before == 1 and screen.gait_menu != null
	# The heist runs on under the open menu for 60 ticks (two seconds) on one
	# tile: the reading stays the one the aim took, with no new dry run (the
	# card's Cost line), and only the drawing is redone each tick, from where
	# the guards stand now.
	var world := screen.controller.world
	var aim_tick := int(p.last.get("at_tick", -1))
	var calls := StealthPreview.foresee_calls
	for i in 60:
		screen.controller.advance(1)
		screen.view._process(1.0 / 30.0)
	var still: bool = p.mesh.visible and StealthPreview.foresee_calls == calls \
		and int(p.last.get("at_tick", -1)) == aim_tick and p.drawn_tick == world.tick()
	var still_got := "%d dry runs in 60 ticks, read at %d, drawn at %d of %d" % [
		StealthPreview.foresee_calls - calls, int(p.last.get("at_tick", -1)), p.drawn_tick, world.tick()]
	# The crew member walks on under its last order while the menu stays open:
	# the order would now start from where it stands, so each tile it crosses
	# with a path to the target takes one new reading (never one a tick), the
	# reading starts at its tile,
	# and the line runs from its feet to the next tile, not back to the old one.
	world.give(0, HeistController.Kind.MOVE_TO, 2 * 256 + 128, 2 * 256 + 128)
	calls = StealthPreview.foresee_calls
	var crossed := 0
	var due := 0
	var was := Vector2i((world.crew()[0]["at"] as Vector2).floor())
	var starts := true
	for i in 60:
		screen.controller.advance(1)
		screen.view._process(1.0 / 30.0)
		var now := Vector2i((world.crew()[0]["at"] as Vector2).floor())
		if now != was:
			crossed += 1
			was = now
			# On the target tile itself there is no path, so no dry run.
			if not (p.last.get("path", []) as Array).is_empty():
				due += 1
		var first: Array = p.last.get("path", [])
		starts = starts and p.last.get("from", Vector2i(-1, -1)) == now \
			and (first.is_empty() or (Vector2i(first[0]) - now).abs().x <= 1 and (Vector2i(first[0]) - now).abs().y <= 1)
	var walks: bool = due > 0 and crossed < 60 and StealthPreview.foresee_calls - calls == due and starts
	var walks_got := "crossed %d tiles (%d with a path), %d dry runs, starts %s" % [
		crossed, due, StealthPreview.foresee_calls - calls, starts]
	# The same replay restarted in place (as a universe heist moves to its next
	# realm): the open preview reads the new heist, not the old one's tiles.
	world.start("7", 4500, 3, WorldTests.island())
	screen.controller.land_here()
	screen.view.show_replay(world)
	calls = StealthPreview.foresee_calls
	screen.controller.advance(1)
	screen.view._process(1.0 / 30.0)
	var restarted: bool = StealthPreview.foresee_calls - calls == 1 and int(p.last.get("at_tick", -1)) == world.tick()
	var restarted_got := "%d dry runs, read at %d of %d" % [
		StealthPreview.foresee_calls - calls, int(p.last.get("at_tick", -1)), world.tick()]
	# A finger pressed on a gait's button, before it lets go, aims that gait.
	var run_button: Button = null
	for b: Button in screen.gait_menu.find_children("*", "Button", true, false):
		if b.text == Strings.term("GAIT", HeistController.GAITS[2]):
			run_button = b
	if run_button != null:
		run_button.button_down.emit()
	var pressed: bool = run_button != null and int(p.last.get("gait", -1)) == 2
	screen.close_gait_menu()
	await tree.process_frame
	var cleared := not p.mesh.visible
	# Holding a crew member opens its own menu (Stop, Drop): nothing is aimed.
	var mine := Vector2i((world.crew()[0]["at"] as Vector2).floor())
	screen.view.held.emit(screen.view.screen_at(mine))
	var crew_menu := screen.gait_menu != null and not p.mesh.visible
	screen.close_gait_menu()
	await tree.process_frame
	screen.queue_free()
	await tree.process_frame
	WorldView.figure_maker = maker
	check.call("on the heist screen, holding the ground shows the order preview, dragging the held finger moves it "
			+ "a tile at a time, and closing the menu clears it (Q8, SM1-R4)", aimed and dragged and cleared,
		"%s %s %s %s" % [aimed, dragged, cleared, p.last.get("tile")])
	check.call("on the heist screen, the open preview reads foresee() no more over 60 ticks on one tile, and is "
			+ "drawn again each tick (Q8, the card's Cost line)", still, still_got)
	check.call("on the heist screen, a crew member walking under the open preview takes one new reading a tile it "
			+ "crosses, never one a tick, and the line starts at its feet (Q8, the card's Cost line)", walks, walks_got)
	check.call("on the heist screen, the open preview reads the heist again when its replay restarts in place, as "
			+ "at a new realm (Q8)", restarted, restarted_got)
	check.call("on the heist screen, a finger pressed on a gait's button aims that gait, and holding a crew member "
			+ "aims nothing (Q8)", pressed and crew_menu, "%s %s" % [pressed, crew_menu])


## A replay with crew 0 landed and 30 ticks on, as the probe ran it.
static func landed() -> RulebornReplay:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 30:
		replay.step()
	return replay


func _view(replay: RulebornReplay) -> WorldView:
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	return view


func _preview() -> void:
	var replay := landed()
	var view := _view(replay)
	await tree.process_frame
	var p := StealthPreview.of(view)
	var before := StealthPreview.foresee_calls
	p.aim(0, SEEN_TO, 0)
	p.aim(0, SEEN_TO, 0)
	var once := StealthPreview.foresee_calls == before + 1
	p.aim(0, SEEN_TO + Vector2i(0, -1), 0)
	var moved := StealthPreview.foresee_calls == before + 2
	p.aim(0, SEEN_TO + Vector2i(0, -1), 2)
	var gait := StealthPreview.foresee_calls == before + 2 and int(p.last["gait"]) == 2
	check.call("the preview reads foresee() once per crew member and target tile, never again on the same tile, "
			+ "and a change of gait reads noise() alone, with no new dry run (Q8, spec section 7)",
		once and moved and gait, "%d -> %d" % [before, StealthPreview.foresee_calls])
	# The run's noise field reads on lit grass: at its source it is near opaque,
	# not a pale wash (the proof's loud still showed none at 0.4).
	var sheet := StealthPaint.Sheet.new()
	p._draw_noise(sheet)
	var peak := 0.0
	var alphas: Array[float] = []
	for c: Color in sheet.cols:
		if c.r == StealthPreview.NOISE.r and c.g == StealthPreview.NOISE.g and c.b == StealthPreview.NOISE.b:
			peak = maxf(peak, c.a)
			if c.a > 0.0:
				alphas.append(c.a)
	alphas.sort()
	var middle := alphas[alphas.size() / 2] if not alphas.is_empty() else 0.0
	# And it stays strong out to its reach, not only at the runner's feet: half
	# its painted corners keep 0.5 or more, though the rim's corners share the
	# quiet ground beyond it (the verifier found it weak on lit grass, where
	# the old fall to 0.45 left the middle corner at 0.37).
	check.call("a loud order's noise field is strong at its source and through most of its reach, so it shows "
			+ "on lit ground (Q8)", peak >= 0.6 and middle >= 0.5, "peak %.2f middle %.2f" % [peak, middle])
	p.aim(0, SEEN_TO, 0)
	var shown := p.last.duplicate()
	var drawn := p.mesh.visible and p.mesh.mesh != null
	var path: Array = shown["path"]
	var ok_path: bool = not path.is_empty() and path[-1] == SEEN_TO and shown["crossing"].is_empty() \
		and not shown["safe"] and shown["seen_at"] == path[path.find(shown["seen_at"])]
	check.call("aiming draws the path route() gives with a seen point on it and the guard that sees it, and the "
			+ "path reads unsafe (Q8)", ok_path and drawn and int(shown["seen_by"]) >= 0, str(shown))
	# Honest: give the order and run the heist on; the crew stands on the seen
	# point at seen_tick and that guard's meter rises on the next tick.
	replay.give(0, HeistController.Kind.MOVE_TO, SEEN_TO.x * 256 + 128, SEEN_TO.y * 256 + 128)
	for i in int(shown["seen_tick"]):
		replay.step()
	var crew_at := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	var by := int(shown["seen_by"])
	var sus0 := int(replay.guards()[by]["suspicion"])
	replay.step()
	var rose := int(replay.guards()[by]["suspicion"]) > sus0
	check.call("the preview is honest: the order given after it has the crew seen where the mark said, by the "
			+ "guard it named (Q8)", crew_at == shown["seen_at"] and rose,
		"%s vs %s, %d -> %d" % [crew_at, shown["seen_at"], sus0, int(replay.guards()[by]["suspicion"])])
	view.queue_free()
	await tree.process_frame
	await _safe()


func _safe() -> void:
	var replay := landed()
	var view := _view(replay)
	await tree.process_frame
	var p := StealthPreview.of(view)
	p.aim(0, SAFE_TO, 0)
	var shown := p.last.duplicate()
	var sus := []
	for g: Dictionary in replay.guards():
		sus.append(int(g["suspicion"]))
	replay.give(0, HeistController.Kind.MOVE_TO, SAFE_TO.x * 256 + 128, SAFE_TO.y * 256 + 128)
	var rose := []
	for i in StealthPreview.TICKS:
		replay.step()
		var guards := replay.guards()
		for gi in guards.size():
			if int(guards[gi]["suspicion"]) > int(sus[gi]):
				rose.append([replay.tick(), gi])
			sus[gi] = int(guards[gi]["suspicion"])
	var crew_at := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	check.call("a path the preview marks safe is safe: given, the crew arrives and no guard's meter rises on the "
			+ "way (Q8)", shown["safe"] and not shown.has("seen_at") and crew_at == SAFE_TO and rose.is_empty(),
		"%s %s %s" % [shown, crew_at, rose.slice(0, 4)])
	# The dry run walks at the gait the crew member has now: aimed at another
	# gait, the preview never claims the path safe.
	var now := HeistController.GAITS.find(str(replay.crew()[0]["gait"]))
	p.aim(0, SAFE_TO + Vector2i(1, 0), (now + 2) % 3)
	check.call("aimed at a gait other than the one the dry run walks at, the preview does not claim the path safe (Q8)",
		now >= 0 and not p.last["safe"] and not p.last["sure"], str(p.last))
	# No way there: the preview says so, and draws no path.
	p.aim(0, Vector2i(-3, -3), 0)
	check.call("a target with no way to it shows no path, marked as such (Q8)",
		p.last["path"].is_empty() and p.last["none"] and p.mesh.visible, str(p.last))
	# A path over a crystal wall (only a returned echo with its wall pass
	# walks one: the sim's own tests set that up, see route_for's): fed such
	# a reading, the stretch on the wall takes the wall's tone, and only it.
	p.aim(0, SEEN_TO, now)
	var plain := StealthPaint.Sheet.new()
	p._draw_path(plain, p.last["path"])
	var walled: Array = p.last["path"]
	var on_wall: Vector2i = walled[walled.size() / 2]
	p.last["crossing"] = [on_wall] as Array[Vector2i]
	var sheet := StealthPaint.Sheet.new()
	p._draw_path(sheet, walled)
	var purple := func(cols: PackedColorArray) -> int:
		var n := 0
		for c: Color in cols:
			n += 1 if c.b - c.g > 0.12 else 0
		return n
	check.call("a path over a crystal wall draws the stretch on the wall in the wall's own tone, and a path over "
			+ "none has no such stretch (Q8)", purple.call(sheet.cols) > 0 and purple.call(plain.cols) == 0,
		"%d wall-toned vertices over %s, %d with no wall" % [purple.call(sheet.cols), on_wall, purple.call(plain.cols)])
	p.clear()
	check.call("letting go of the aim clears the preview from the ground (Q8)", not p.mesh.visible)
	view.queue_free()
	await tree.process_frame


## The level-5 island (14 × 14, the pilot realm's largest): dragging the aim
## across twenty tiles keeps each aim inside AIM_MS (§21.3).
func _budget() -> void:
	var i := RulebornIsland.new()
	i.reset(5)
	for gi in 3:
		i.post_guard(gi, 3 + gi * 4, 9 - gi * 2)
	for xy: Array in [[2, 2], [7, 7], [11, 3]]:
		i.set_ground(xy[0], xy[1], "tall_grass")
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, i.bytes())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for k in 30:
		replay.step()
	var view := _view(replay)
	await tree.process_frame
	var p := StealthPreview.of(view)
	var worst := 0.0
	var size := replay.size()
	for k in 20:
		var t := Vector2i((k * 5) % size.x, (k * 3 + 1) % size.y)
		var t0 := Time.get_ticks_usec()
		p.aim(0, t, k % 3)
		worst = maxf(worst, (Time.get_ticks_usec() - t0) / 1000.0)
	check.call("dragging the aim across the level-5 island (14 × 14) keeps each aim's reads and drawing under "
			+ "%.0f ms (§21.3, Q8)" % AIM_MS, size == Vector2i(14, 14) and worst < AIM_MS,
		"%s worst %.2f ms" % [size, worst])
	view.queue_free()
	await tree.process_frame


## D27: the ground marks have one painted finish with soft edges and no hard
## tile outlines; the hide mark is a shape of its own, apart from the heard
## ripples.
func _soft_zones_and_shapes() -> void:
	var replay := landed()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	StealthZones.sight(view)
	var faded := 0
	var hard := 0
	var m: ArrayMesh = view.sight_edge.mesh
	if m != null and m.get_surface_count() > 0:
		var cols: PackedColorArray = m.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var line := Palette.ALARM.darkened(0.35)
		for c in cols:
			if c.a < 0.02:
				faded += 1
			if is_equal_approx(c.r, line.r) and is_equal_approx(c.g, line.g) and is_equal_approx(c.b, line.b):
				hard += 1
	check.call("the stealth zones end in a soft painted fade on the ground, with no hard outline round the tiles "
			+ "(D27, OV-R10)", not StealthZones.drawn.is_empty() and faded > 8 and hard == 0,
		"%d faded, %d hard" % [faded, hard])
	view.free()
	var tests := StealthTests.new(tree, check)
	var hide := tests._raster(StealthZones.shape("hide"))
	var heard := tests._raster(StealthZones.shape("heard"))
	var dark := tests._raster(StealthZones.shape("dark"))
	var centre := StealthTests.GRID / 2 * StealthTests.GRID + StealthTests.GRID / 2
	check.call("the hide mark is a shape of its own, told apart from the heard ripples and the unlit dot in gray "
			+ "(D27, OV-R10)", tests._apart(hide, heard) >= 0.6 and tests._apart(hide, dark) >= StealthTests.APART,
		"%.2f %.2f %d" % [tests._apart(hide, heard), tests._apart(hide, dark), heard[centre]])


## The closed and the open eye, the weakest pair in gray at play size (M84):
## seen as a smudge at a third of the size, they still differ in more than a
## third of the cells, and only the open eye is inked at its centre.
func _eyes() -> void:
	var tests := StealthTests.new(tree, check)
	var shut := tests._raster(StealthAnchors.icon("Unaware"))
	var open := tests._raster(StealthAnchors.icon("Searching"))
	var a := _smudge(shut)
	var b := _smudge(open)
	var differ := 0
	for k in a.size():
		if absf(a[k] - b[k]) > 0.35:
			differ += 1
	var g := StealthTests.GRID
	var centre := g / 2 * g + g / 2
	check.call("the closed and the open eye are told apart in gray at play size, even blurred: the open eye's "
			+ "centre inked, the closed eye's not (M84, OV-R10)",
		differ * 3 > a.size() and open[centre] == 1 and shut[centre] == 0,
		"%d of %d cells" % [differ, a.size()])


## A raster seen at a third of its size: the share of each 3 × 3 block inked.
func _smudge(r: PackedByteArray) -> PackedFloat32Array:
	var g := StealthTests.GRID
	var n := g / 3
	var out := PackedFloat32Array()
	for by in n:
		for bx in n:
			var s := 0
			for y in 3:
				for x in 3:
					s += r[(by * 3 + y) * g + bx * 3 + x]
			out.append(s / 9.0)
	return out
