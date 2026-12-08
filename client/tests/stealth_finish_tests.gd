class_name StealthFinishTests
extends RefCounted
## The finish of the stealth marks (3D3-SM1-finish, D27, D30, D32): a capture
## seen at its spot (audit D7-S31-08), marks kept in the playfield (D4-S23-02),
## the zones easing in and out, the meter filling smoothly, and the alarm's
## cause (L-D4-S31-05). Each reads the extension; the screen computes no state.

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _capture()
	await _playfield()
	await _replay_playfield()
	await _panels_once()
	_painted()
	await _zones_ease()
	await _meter_fill()
	await StealthAlarmTests.new(tree, check).run()
	await StealthPolishTests.new(tree, check).run()


## A heist whose clock runs out at tick 200 with the crew landed and still
## inside: every member is caught at the clock, where it stands.
func _clock_heist() -> RulebornReplay:
	var replay := RulebornReplay.new()
	replay.start("7", 200, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 190:
		replay.step()
	return replay


## A member caught is seen being caught where it stands: a red ring bursts
## there for about 300 ms and a callout names who; the member stays in the
## world and the camera does not jump (audit D7-S31-08).
func _capture() -> void:
	var replay := _clock_heist()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	view.follow = [0]
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var aim := view._follow_point()
	var none := a.capture_marks(a._metre(), false).is_empty()
	while str(replay.crew()[0]["standing"]) != "Caught" and replay.tick() < 260:
		replay.step()
	view.describe()
	await tree.process_frame
	await tree.process_frame
	var mem: Dictionary = replay.crew()[0]
	var spot := a._on_screen(view.world_at(mem["at"]))
	var words := Strings.t("RESULT_MOMENT_CAUGHT", Strings.term("ROLE", str(mem["role"])))
	var marks := a.capture_marks(a._metre(), false)
	var mine := marks.filter(func(k: Dictionary) -> bool: return int(k["i"]) == 0)
	var at_spot := mine.size() == 1 and (mine[0]["at"] as Vector2).distance_to(spot) < 2.0
	var burst := at_spot and float(mine[0]["ring"]) > 0.0 and str(mine[0]["words"]) == words
	check.call("a member caught is shown at its spot: a red ring bursts there and a callout names who was caught "
			+ "(audit D7-S31-08)", none and burst and str(mem["standing"]) == "Caught",
		"%s at %s, %s" % [str(mine), spot, words])
	check.call("a member caught stays in the world and the camera does not jump (audit D7-S31-08)",
		view._crew[0].visible and view._follow_point().distance_to(aim) < 0.05,
		"visible %s, aim %s -> %s" % [view._crew[0].visible, aim, view._follow_point()])
	_callout_clear(view, a, mine, spot, view.world_at(mem["at"]).y)
	# Under a HUD panel the burst and its callout step into the playfield
	# (audit D4-S23-02); the spot itself is still where it was caught.
	var panel := Rect2(spot - Vector2(120, 140), Vector2(240, 280))
	a.keep_off = func() -> Array: return [panel]
	var held := a.capture_marks(a._metre(), false).filter(func(k: Dictionary) -> bool: return int(k["i"]) == 0)
	a.keep_off = Callable()
	var ring_box := Rect2()
	var clear := held.size() == 1
	if clear:
		var reach := float(held[0]["reach"])
		ring_box = Rect2((held[0]["ring_at"] as Vector2) - Vector2(reach, reach), Vector2(reach, reach) * 2.0)
		clear = not ring_box.intersects(panel) and not (held[0]["box"] as Rect2).intersects(panel) \
			and (held[0]["at"] as Vector2).distance_to(spot) < 2.0 and Rect2(Vector2.ZERO, view.size).encloses(ring_box)
	check.call("a capture under a HUD panel bursts and is named inside the playfield, never over the panel "
			+ "(audit D4-S23-02)", clear, "%s, ring %s, panel %s" % [str(held), ring_box, panel])
	# The burst is short; the callout stays a little, then both are gone.
	a.tick(StealthEvents.BURST + 0.05)
	var after := a.capture_marks(a._metre(), false).filter(func(k: Dictionary) -> bool: return int(k["i"]) == 0)
	var ring_done := after.size() == 1 and float(after[0]["ring"]) == 0.0
	a.tick(StealthEvents.CALLOUT)
	var gone := a.capture_marks(a._metre(), false).is_empty()
	# D36 (3D3-SM1-polish): the burst grew from about 300 ms so it reads at the
	# play camera; it stays short beside the callout.
	check.call("the capture's ring bursts for well under a second and its callout about two seconds, then both are gone",
		ring_done and gone and StealthEvents.BURST >= 0.5 and StealthEvents.BURST <= 0.9
			and StealthEvents.BURST < StealthEvents.CALLOUT * 0.5, str(after))
	view.queue_free()
	await tree.process_frame


## The capture's callout never covers a figure or a chip (look round 3,
## scoring-sheet line 9): a guard standing where the callout would hang pushes
## it clear, still beside the spot and on screen.
func _callout_clear(view: WorldView, a: StealthAnchors, mine: Array, spot: Vector2, ground: float) -> void:
	if mine.size() != 1 or view._guards.is_empty():
		check.call("the capture's callout steps clear of a guard standing where it would hang (look round 3)",
			false, "captures %s, guards %d" % [str(mine), view._guards.size()])
		return
	var first: Rect2 = mine[0]["box"]
	var g: Node3D = view._guards[0]
	var was := g.position
	var cam := a._cam()
	var foot := Vector2(first.get_center().x, first.end.y)
	var o := cam.project_ray_origin(foot)
	var d := cam.project_ray_normal(foot)
	g.position = o + d * ((ground - o.y) / d.y)
	var moved := a.capture_marks(a._metre(), false).filter(func(k: Dictionary) -> bool: return int(k["i"]) == 0)
	var feet := cam.unproject_position(g.position)
	var head := cam.unproject_position(g.position + Vector3(0, float(g.get_meta("head", 1.2)), 0))
	g.position = was
	var tall := feet.y - head.y
	var body := Rect2(Vector2(feet.x - tall * 0.3, head.y), Vector2(tall * 0.6, tall))
	var shapes: Array[Rect2] = [body]
	for mk: Dictionary in a.guard_marks + a.crew_marks:
		shapes.append(mk["bounds"])
	var box: Rect2 = moved[0]["box"] if moved.size() == 1 else Rect2()
	# What it draws at its largest: the plate popped past full, and its halo
	# round that (D36), not only the plate at rest.
	var drawn: Rect2 = moved[0].get("drawn", box) if moved.size() == 1 else Rect2()
	var whole := drawn.encloses(box) and drawn.size.x >= box.size.x * StealthAnchors.POP_PEAK \
		+ a._metre() * StealthAnchors.HALO * 2.0
	var free := moved.size() == 1 and first.intersects(body) and whole
	for r in shapes:
		free = free and not drawn.intersects(r)
	var near := box.get_center().distance_to(spot) < a._metre() * 3.0
	check.call("the capture's callout steps clear of a guard standing where it would hang, and of every chip, "
			+ "with its pop and halo, still beside the spot and on screen (look round 3, D36)",
		free and near and Rect2(Vector2.ZERO, view.size).encloses(drawn),
		"was %s, now %s, drawn %s, body %s, chips %s, spot %s" % [first, box, drawn, body, shapes.slice(1), spot])


## No world mark draws over the HUD's panels (audit D4-S23-02): a guard's chip
## and a crew member's chip under a panel step into the visible playfield,
## none is lost (Q6: one marker per actor), and a guard's words stand clear
## of every guard's chip.
func _playfield() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 200, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 40:
		replay.step()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	view.follow = [0]
	view.describe()
	await _drawn(view)
	var a := view.anchors as StealthAnchors
	var guards := a.guard_marks.size()
	var crew := a.crew_marks.size()
	var free := guards > 0 and crew > 0
	var panels: Array = []
	if free:
		for mk: Dictionary in [a.guard_marks[0], a.crew_marks[0]]:
			panels.append(Rect2((mk["bounds"] as Rect2).get_center() - Vector2(90, 40), Vector2(180, 80)))
	a.keep_off = func() -> Array: return panels
	a.speech[int(a.guard_marks[0]["i"]) if free else 0] = {"text": Strings.t("GUARD_SAY_ALERTED"), "t": 0.0}
	await _drawn(view)
	var over: Array[String] = []
	for mk: Dictionary in a.guard_marks + a.crew_marks:
		for r: Rect2 in panels:
			if (mk["bounds"] as Rect2).intersects(r):
				over.append("%s over %s" % [mk["bounds"], r])
	check.call("a guard's and a crew member's chip under a HUD panel step into the playfield; none is lost "
			+ "(audit D4-S23-02, Q6)",
		free and over.is_empty() and a.guard_marks.size() == guards and a.crew_marks.size() == crew,
		"guards %d -> %d, crew %d -> %d, %s" % [guards, a.guard_marks.size(), crew, a.crew_marks.size(), over])
	# Under two stacked panels at the foot (the controls, the strip under
	# them) a mark rises above both, never caught between them.
	a.keep_off = func() -> Array: return [Rect2(0, 800, 540, 120), Rect2(0, 924, 540, 226)]
	var lift := a.into_playfield(Rect2(200, 950, 80, 80))
	check.call("a mark under two stacked panels rises above both into the playfield (audit D4-S23-02)",
		lift == Vector2(0, 800 - 1030 - StealthAnchors.PAD), str(lift))
	# A guard's words where another's chip stands: they step clear of it,
	# their tail still reaching the head.
	a.keep_off = Callable()
	var g := int(a.guard_marks[0]["i"]) if free else 0
	a.speech[g] = {"text": Strings.t("GUARD_SAY_ALERTED"), "t": 0.5}
	var m := clampf(a._metre(), 18.0, 120.0)
	var said := a._speech_items(replay, m, false)
	var natural: Rect2 = said[0]["box"] if said.size() == 1 else Rect2()
	a.guard_marks = [{"i": 9, "bounds": natural.grow(-4.0)}]
	said = a._speech_items(replay, m, false)
	var box: Rect2 = said[0]["box"] if said.size() == 1 else natural
	var tail: PackedVector2Array = said[0]["tail"] if said.size() == 1 else PackedVector2Array()
	var moved := box.position - natural.position
	check.call("a guard's words stand clear of every guard's chip, on screen, their tail still at the head "
			+ "(audit D4-S23-02)",
		natural.has_area() and not box.intersects(natural.grow(-4.0)) and Rect2(Vector2.ZERO, view.size).encloses(box)
			and a.speech_boxes == [box] and tail.size() == 3 and box.has_point(tail[0] - Vector2(0, 1)),
		"%s -> %s (moved %s), tail %s, boxes %s" % [natural, box, moved, tail, a.speech_boxes])
	view.queue_free()
	await tree.process_frame


## The replay keeps its marks inside the playfield too (audit D4-S23-02): the
## anchors know the HUD's panels and the playback controls, and no guard's or
## crew member's chip draws over one.
func _replay_playfield() -> void:
	var screen: ReplayScreen = load("res://scenes/replay_screen.tscn").instantiate()
	tree.root.add_child(screen)
	await tree.process_frame
	screen.open_golden("planned-clean")
	screen.advance(400)
	screen.playing = false
	await _drawn(screen.view)
	var a := screen.view.anchors as StealthAnchors
	var panels: Array = a.keep_off.call() if a.keep_off.is_valid() else []
	var alarm := FxAnchors.rects_of([screen.hud.alarm_panel], a)
	var over: Array[String] = []
	for mk: Dictionary in a.guard_marks + a.crew_marks:
		for r: Rect2 in panels:
			if (mk["bounds"] as Rect2).intersects(r):
				over.append("%s over %s" % [mk["bounds"], r])
	check.call("the replay's marks keep off its HUD panels and playback controls (audit D4-S23-02)",
		panels.size() >= 5 and alarm.size() == 1 and panels.has(alarm[0]) and over.is_empty()
			and a.guard_marks.size() > 0 and a.crew_marks.size() > 0,
		"%d panels, %d guard and %d crew marks, %s" % [panels.size(), a.guard_marks.size(), a.crew_marks.size(), over])
	screen.queue_free()
	await tree.process_frame


## The zones are painted in the game's own warm tones (D30): near in the
## alarm's red, mid in the energy orange, far in its light peach, so the
## sight reads as paint on the ground, not one red wash; each a step lighter
## in gray too (Q7).
func _painted() -> void:
	var c := [1, 2, 3].map(func(z: int) -> Color: return StealthZones.colour(z))
	var tokens := [Palette.ALARM, Palette.ENERGY, Tokens.color("energy_light")]
	var from_game := true
	for k in 3:
		from_game = from_game and Color(c[k], 1.0).is_equal_approx(Color(tokens[k], 1.0))
	var spread := absf((c[2] as Color).h - (c[0] as Color).h)
	spread = minf(spread, 1.0 - spread)
	var gray := (c[0] as Color).get_luminance() < (c[1] as Color).get_luminance() \
		and (c[1] as Color).get_luminance() < (c[2] as Color).get_luminance()
	check.call("the zones are painted in the game's warm tones, alarm red to energy orange to peach, not one red "
			+ "wash, and still step lighter in gray (D30, Q7)", from_game and spread > 0.04 and gray,
		"%s, hue spread %.3f" % [c, spread])


## Choosing another guard eases its zones in and the last guard's out over
## StealthEase.ZONES (D30): the overlay starts clear, the last zones stay on
## a ghost that fades, and both settle; under reduced motion it is at once.
func _zones_ease() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 200, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 40:
		replay.step()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await _drawn(view)
	var a := view.anchors as StealthAnchors
	var up: Array[int] = []
	for i in replay.guards().size():
		if not replay.guards()[i]["down"]:
			up.append(i)
	var two := up.size() >= 2
	var opacity := func(mi: MeshInstance3D) -> float:
		var mat := mi.material_override as ShaderMaterial if mi != null else null
		return float(mat.get_shader_parameter("opacity")) if mat != null and mi.visible else 0.0
	view.selected_guard = up[0] if two else 0
	view.describe()
	a.tick(StealthEase.ZONES + 0.1)
	var first: Mesh = view.overlay.mesh
	view.selected_guard = up[1] if two else 0
	view.describe()
	a.tick(0.0)
	var o0: float = opacity.call(view.overlay)
	var g0: float = opacity.call(a.zone_ease.ghost)
	var held := a.zone_ease.ghost != null and a.zone_ease.ghost.mesh == first and first != null
	a.tick(StealthEase.ZONES * 0.5)
	var o1: float = opacity.call(view.overlay)
	var g1: float = opacity.call(a.zone_ease.ghost)
	a.tick(StealthEase.ZONES)
	var o2: float = opacity.call(view.overlay)
	var g2: float = opacity.call(a.zone_ease.ghost)
	var full := StealthZones.OPACITY
	check.call("choosing another guard eases its zones in and the last guard's out over about a quarter second "
			+ "(D30)", two and held and o0 < full * 0.1 and g0 > full * 0.9 and o1 > o0 and o1 < full and g1 < g0
			and g1 > 0.0 and is_equal_approx(o2, full) and g2 == 0.0 and StealthEase.ZONES >= 0.2
			and StealthEase.ZONES <= 0.4,
		"%d up, held %s, overlay %.2f %.2f %.2f, ghost %.2f %.2f %.2f" % [up.size(), held, o0, o1, o2, g0, g1, g2])
	Settings.reduced_motion = true
	view.selected_guard = up[0] if two else 0
	view.describe()
	a.tick(0.0)
	var calm_o: float = opacity.call(view.overlay)
	var calm_g: float = opacity.call(a.zone_ease.ghost)
	Settings.reduced_motion = false
	check.call("under reduced motion another guard's zones show at once, with no fade (D30)",
		is_equal_approx(calm_o, full) and calm_g == 0.0, "overlay %.2f, ghost %.2f" % [calm_o, calm_g])
	view.queue_free()
	await tree.process_frame


## The meter fills smoothly toward the suspicion read (D30): a rise shows in
## part after a frame and all of it within about half a second; under
## reduced motion, and on a new replay, it shows at once.
func _meter_fill() -> void:
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var g := {"state": "Unaware", "suspicion": 0, "down": false}
	var at := Vector2(200, 300)
	a.marker(g, at, 40.0, 7)
	g["suspicion"] = 600
	var sum := func(mk: Dictionary) -> float:
		var t := 0.0
		for v: float in mk["meter"]:
			t += v
		return t
	var want: float = sum.call({"meter": StealthAnchors.meter(600)})
	var now: float = sum.call(a.marker(g, at, 40.0, 7))
	a.tick(0.05)
	var part: float = sum.call(a.marker(g, at, 40.0, 7))
	a.tick(0.5)
	var all: float = sum.call(a.marker(g, at, 40.0, 7))
	check.call("the meter fills smoothly toward a rise in suspicion: in part after a frame, all of it within half "
			+ "a second (D30)", now == 0.0 and part > 0.0 and part < want and absf(all - want) < 0.02,
		"%.2f -> %.2f -> %.2f of %.2f" % [now, part, all, want])
	Settings.reduced_motion = true
	g["suspicion"] = 1000
	var calm: float = sum.call(a.marker(g, at, 40.0, 7))
	Settings.reduced_motion = false
	check.call("under reduced motion the meter shows the suspicion read at once (D30)",
		is_equal_approx(calm, 3.0), "%.2f" % calm)
	view.queue_free()
	await tree.process_frame


## Two frames, the anchors drawn in the last.
## Keeping the marks off the panels stays cheap on a phone (§21.3's frame
## budget, code review of 3D3-SM1-finish): a paint with no guard's words reads
## the screen's panels once, however many marks it places, and a mark already clear of them, on
## screen, is not searched for a move; one under a panel still is, to the
## same place, a panel listed twice or not.
func _panels_once() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 200, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 40:
		replay.step()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	view.follow = [0]
	view.describe()
	await _drawn(view)
	var a := view.anchors as StealthAnchors
	var calls := [0]
	var strip: Array = []
	for k in 30:
		strip.append(Rect2(500, 20 + k * 30, 36, 24))
	a.keep_off = func() -> Array:
		calls[0] += 1
		return strip + strip.slice(0, 10)
	a.queue_redraw()
	await tree.process_frame
	calls[0] = 0
	await tree.process_frame
	var marks := a.guard_marks.size() + a.crew_marks.size()
	var per_paint := int(calls[0])
	a.searches = 0
	var clear := a.into_playfield(Rect2(100, 400, 80, 80))
	var clear_searches := a.searches
	var under := a.into_playfield(Rect2(470, 100, 60, 60))
	a.keep_off = func() -> Array: return strip
	var once := a.into_playfield(Rect2(470, 100, 60, 60))
	var moved := Rect2(Vector2(470, 100) + under, Vector2(60, 60))
	var off := true
	for r: Rect2 in strip:
		off = off and not moved.intersects(r)
	check.call("a paint reads the panels once for all its marks, a mark clear of them is not searched, one "
			+ "under them moves off them, a panel listed twice or not (§21.3, code review)",
		marks >= 2 and per_paint == 1 and clear == Vector2.ZERO and clear_searches == 0 and a.searches == 2
			and off and under == once,
		"marks %d, panel reads in a paint %d, clear %s (%d searches), under %s, once %s, searches %d"
			% [marks, per_paint, clear, clear_searches, under, once, a.searches])
	view.queue_free()
	await tree.process_frame


func _drawn(view: WorldView) -> void:
	view.anchors.queue_redraw()
	await tree.process_frame
	await tree.process_frame
