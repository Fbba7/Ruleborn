class_name StealthAlarmTests
extends RefCounted
## The alarm's visible cause (3D3-SM1-finish, audit L-D4-S31-05): each rise of
## `alarm()` pings where it came from and the alarm panel pulses with it. The
## level is read from the extension, never worked out; the cause and its place
## come from the extension's `alarm_steps()` (plan D33), and a
## step with no place rings down from the alarm panel into the playfield.

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	_real_steps()
	await _no_red_frame()
	await _clock_step()
	await _ring_in_playfield()
	await _ring_flat_under_panel()
	await _glow_hollow()
	await _glow_hugs_panel()
	await _ripple_tapers()
	await _placed_step()
	await _found_at_finder()
	await _bell_rung()
	await _placed_in_playfield()
	await _calm_and_restart()
	await _panel_found()
	await _glow_held()
	await _cause_badge()
	await _badge_per_cause()
	await _badges_keep_causes()


## A heist with its crew landed, stepped to the tick before the alarm's first
## rise (the clock's, at 30 s).
func _heist() -> RulebornReplay:
	var replay := RulebornReplay.new()
	replay.start("7", RulebornReplay.ticks_per_second() * 90, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	while replay.alarm() == 0 and replay.tick() < RulebornReplay.ticks_per_second() * 30 - 2:
		replay.step()
	return replay


func _view(replay: RulebornReplay) -> WorldView:
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	view.follow = [0]
	return view


## Steps the replay until `alarm()` rises, ticking the anchors with the view.
func _to_step(view: WorldView, replay: RulebornReplay) -> void:
	var was := replay.alarm()
	while replay.alarm() == was and replay.tick() < RulebornReplay.ticks_per_second() * 40:
		replay.step()
		view.describe()
		view.anchors.tick(1.0 / RulebornReplay.ticks_per_second())


## 3D3-SM1-polish (D36): an alarm step no longer tints the whole screen's edge
## red; the step shows at the alarm panel and at its cause's spot.
func _no_red_frame() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	a.tick(0.0)
	await _to_step(view, replay)
	a.flash = 1.0
	a.alarm_share = 0.5
	# The old frame would draw here: the crew is followed and the edge's
	# strength is past its floor, so an empty edge is the change, not the set-up.
	var would := not a.view.follow.is_empty() and a.edge_alpha(false) > 0.01
	FxPen.begin(a)
	a._draw_edge(false)
	var edge := FxPen.gathered(a)
	FxPen._pen(a).indices = PackedInt32Array()
	FxPen.end(a)
	check.call("an alarm step draws no red frame round the screen's edge; it shows at the panel and the cause "
			+ "(D36)", would and edge == 0 and a.alarm.glow(a, false).size() > 0,
			"frame due %s, edge triangles %d" % [would, edge])
	view.queue_free()
	await tree.process_frame


## The extension's own `alarm_steps()` (plan D33) names each level's cause:
## this heist's first rise is the clock's, at the tick that raised it (the one
## just stepped), with no place; reading
## it every tick changes nothing the heist does.
func _real_steps() -> void:
	var replay := _heist()
	var none: Array = replay.alarm_steps()
	while replay.alarm() == 0 and replay.tick() < RulebornReplay.ticks_per_second() * 40:
		replay.step()
		replay.alarm_steps()
	var steps: Array = replay.alarm_steps()
	var first: Dictionary = steps[0] if steps.size() == 1 else {}
	check.call("the extension's alarm_steps() gives each alarm level its tick and cause, the clock's with no "
			+ "place (plan D33)",
		none.is_empty() and replay.alarm() == 1 and int(first.get("level", 0)) == 1
			and str(first.get("cause", "")) == "Clock" and int(first.get("tick", -1)) == replay.tick() - 1
			and not first.has("at") and not first.has("guard"),
		"before %s, after %s at tick %d, alarm %d" % [none, steps, replay.tick(), replay.alarm()])
	var empty := RulebornReplay.new()
	check.call("alarm_steps() is empty with no heist loaded (plan D33)", empty.alarm_steps().is_empty(), "")


## A step of the clock has no place in the world: the alarm panel pulses and a
## ring runs down from it into the playfield; both fade within the ping, and the
## same reading again adds nothing.
func _clock_step() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	var quiet := a.alarm.steps.is_empty() and a.alarm.pulse(a._time) == 0.0
	await _to_step(view, replay)
	var m := a._metre()
	var marks := a.alarm.marks(a, m, false)
	var one := a.alarm.steps.size() == 1 and marks.size() == 1
	var down := one and bool(marks[0]["from_panel"]) and str(a.alarm.steps[0]["cause"]) == "Clock" \
		and (marks[0]["at"] as Vector2).distance_to(Vector2(panel.get_center().x, panel.end.y)) < 1.0
	var pulse := a.alarm.pulse(a._time)
	var glow := a.alarm.glow(a, false)
	check.call("an alarm step of the clock pulses the alarm panel and rings down from it into the playfield, "
			+ "read from alarm() (audit L-D4-S31-05)",
		quiet and down and pulse > 0.8 and glow.get("rect", Rect2()) == panel and replay.alarm() == 1,
		"quiet %s, steps %s, marks %s, pulse %.2f, glow %s, alarm %d" % [quiet, a.alarm.steps, marks, pulse, glow,
			replay.alarm()])
	var r0 := float(marks[0]["r"]) if one else 0.0
	a.tick(StealthAlarm.PING * 0.5)
	var mid := a.alarm.marks(a, m, false)
	var grows := mid.size() == 1 and float(mid[0]["r"]) > r0 + 4.0 and float(mid[0]["alpha"]) < 1.0
	var calmer := a.alarm.pulse(a._time) < pulse
	a.tick(StealthAlarm.PING)
	var gone := a.alarm.marks(a, m, false).is_empty() and a.alarm.pulse(a._time) == 0.0
	check.call("an alarm step's ring widens and fades as it runs, and the panel's pulse with it, in real time "
			+ "(L-D4-S31-05)", grows and calmer and gone, "%s -> %s, gone %s" % [r0, mid, gone])
	view.queue_free()
	await tree.process_frame


## A step with no place rings from the alarm panel into the playfield and
## never behind the panels beside it (audit D4-S23-02): with the timer and the
## hint reaching lower than the alarm panel, every point of the drawn ring, its
## dark edge included, stays in the room between the panels and on the screen,
## all through the ping, and the ring still shows.
func _ring_in_playfield() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.keep_off = func() -> Array: return [panel, Rect2(16, 40, 170, 120), Rect2(354, 40, 170, 96)]
	a.tick(0.0)
	await _to_step(view, replay)
	var room := a._room()
	var m := a._metre()
	var bad: Array = []
	var shown := 0
	var deepest := 0.0
	for u: float in [0.0, 0.25, 0.5, 0.75, 0.95]:
		for calm: bool in [false, true]:
			for mk in a.alarm.marks(a, m, calm):
				var reach := float(mk["r"]) + float(mk.get("w", 0.0)) * 1.6
				var from := float(mk.get("from", 0.0))
				var to := float(mk.get("to", 360.0))
				if to - from >= 60.0:
					shown += 1
				for k in 31:
					var p := Vector2(mk["at"]) + Vector2.from_angle(deg_to_rad(lerpf(from, to, k / 30.0))) * reach
					deepest = maxf(deepest, p.y - room.position.y)
					if p.y < room.position.y - 0.5 or p.x < -0.5 or p.x > a.size.x + 0.5:
						bad.append([u, calm, p])
						break
		a.tick(StealthAlarm.PING * 0.2)
	check.call("an alarm step's ring from the panel stays in the playfield, clear of the panels beside it "
			+ "(audit D4-S23-02)", room.position.y > panel.end.y and bad.is_empty() and shown >= 6,
		"room %s, outside %s, shown %d" % [room, bad, shown])
	# Look round 4: the ring groups with its panel, never reaching more than a
	# metre and a half past the panel's half width into the open sky.
	var most := maxf(panel.size.x * 0.5, m) + m * 1.5
	check.call("an alarm step's ring from the panel stays grouped with the panel (look round 4, line 9)",
		deepest > 0.0 and deepest <= most, "deepest %.1f, most %.1f, metre %.1f" % [deepest, most, m])
	view.queue_free()
	await tree.process_frame


## Look round 5: a step with no place ripples flat under the alarm panel, as
## drawn, rather than hanging a loop over the sky. All through the ping, no
## point of its drawn band (its dark edge included) reaches more than a metre
## below the panel's foot, and the band still spans the panel's width.
func _ring_flat_under_panel() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var deepest := 0.0
	var narrowest := INF
	var shown := 0
	for u: float in [0.0, 0.25, 0.5, 0.75, 0.95]:
		for calm: bool in [false, true]:
			for mk in a.alarm.marks(a, m, calm):
				if not bool(mk["from_panel"]):
					continue
				shown += 1
				var band := StealthAlarm.band_of(mk, true)
				var lo := INF
				var hi := -INF
				for p in band:
					deepest = maxf(deepest, p.y - panel.end.y)
					lo = minf(lo, p.x)
					hi = maxf(hi, p.x)
				narrowest = minf(narrowest, hi - lo)
		a.tick(StealthAlarm.PING * 0.2)
	check.call("an alarm step with no place ripples flat under the alarm panel, as drawn, not as a loop over "
			+ "the sky (look round 5, line 9)", shown == 10 and deepest > 0.0 and deepest <= m
			and narrowest >= panel.size.x,
		"shown %d, deepest %.1f, narrowest %.1f, metre %.1f" % [shown, deepest, narrowest, m])
	view.queue_free()
	await tree.process_frame


## Look round 5: the alarm panel's glow is a ring round the panel, hollow in
## the middle. No triangle it gathers to draw covers the panel's middle with
## any colour showing (FxPen fills a style box's
## middle with its background colour, even with no centre drawn).
func _glow_hollow() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var inside := 0
	var drawn := 0
	for calm: bool in [false, true]:
		FxPen.begin(a)
		a._draw_alarm(m, calm)
		var pen := FxPen._pen(a)
		drawn += pen.indices.size() / 3
		var mid := panel.get_center()
		for t in range(0, pen.indices.size(), 3):
			var i := pen.indices[t]
			var j := pen.indices[t + 1]
			var k := pen.indices[t + 2]
			var seen := maxf(pen.colours[i].a, maxf(pen.colours[j].a, pen.colours[k].a)) > 0.02
			if seen and Geometry2D.point_is_inside_triangle(mid, pen.points[i], pen.points[j], pen.points[k]):
				inside += 1
		pen.indices = PackedInt32Array()
		FxPen.end(a)
	check.call("the alarm panel's glow is a ring round the panel, hollow in the middle, not a grey box under "
			+ "it (look round 5)", drawn > 0 and inside == 0, "drawn %d triangles, %d over the middle" % [drawn, inside])
	view.queue_free()
	await tree.process_frame


## Look round 6: the alarm panel's glow is a rim that hugs the panel, not a
## frame standing off it. Over the pulse, calm or not, nothing it draws beside
## or above the panel reaches more than 0.3 m past the panel's edge (both
## blind judges of round 5 read the wider frame as broken, half hidden behind
## the panels beside it).
func _glow_hugs_panel() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var farthest := 0.0
	var seen := 0
	for k in 3:
		for calm: bool in [false, true]:
			FxPen.begin(a)
			a._draw_alarm(m, calm)
			var pen := FxPen._pen(a)
			for i in pen.points.size():
				var q := pen.points[i]
				# The step's ripple hangs below the panel's foot; only the glow
				# is drawn above it.
				if pen.colours[i].a <= 0.02 or q.y >= panel.end.y - 1.0:
					continue
				seen += 1
				var out := maxf(maxf(panel.position.x - q.x, q.x - panel.end.x), panel.position.y - q.y)
				farthest = maxf(farthest, out)
			pen.indices = PackedInt32Array()
			FxPen.end(a)
		a.tick(StealthAlarm.PULSE * 0.3)
	check.call("the alarm panel's glow is a rim that hugs the panel, reaching no more than 0.3 m past its edge "
			+ "over the pulse (look round 6, line 9)", seen > 0 and farthest <= m * 0.3,
		"%d points, farthest %.1f px past the panel, most allowed %.1f" % [seen, farthest, m * 0.3])
	view.queue_free()
	await tree.process_frame


## A step's ripple from the panel tapers to nothing at its ends, so it reads
## as a crescent under the panels rather than a line running on behind them; a
## placed step's ring keeps one width all round (look round 7, line 9).
func _ripple_tapers() -> void:
	var widths := func(mk: Dictionary) -> Vector2:
		var band := StealthAlarm.band_of(mk, false)
		var n := band.size() / 2
		var at_end := band[0].distance_to(band[band.size() - 1])
		var mid := n / 2
		return Vector2(at_end, band[mid].distance_to(band[band.size() - 1 - mid]))
	var flat := {"at": Vector2(300, 100), "r": 120.0, "ry": 20.0, "w": 6.0, "from": 0.0, "to": 180.0,
		"from_panel": true}
	var cut := flat.duplicate()
	cut["from"] = 30.0
	cut["to"] = 150.0
	var round_ring := {"at": Vector2(300, 400), "r": 60.0, "ry": 60.0, "w": 6.0, "from": 0.0, "to": 360.0,
		"from_panel": false}
	var f: Vector2 = widths.call(flat)
	var c: Vector2 = widths.call(cut)
	var o: Vector2 = widths.call(round_ring)
	check.call("an alarm step's ripple from the panel tapers to nothing at its ends, cut or whole, while a placed "
			+ "step's ring keeps its width (look round 7, line 9)",
		f.x <= f.y * 0.2 and c.x <= c.y * 0.2 and f.y >= 10.0 and absf(o.x - o.y) <= 0.5,
		"whole ripple %.1f px at its end, %.1f at its middle; cut %.1f, %.1f; placed ring %.1f, %.1f"
			% [f.x, f.y, c.x, c.y, o.x, o.y])


## A step the extension gives a place (a found body, a bumped bell post) pings
## at that tile in the world, and the panel still pulses.
func _placed_step() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	var tile := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Bell", "at": tile}]
	a.tick(0.0)
	await _to_step(view, replay)
	var marks := a.alarm.marks(a, a._metre(), false)
	var spot := a._on_screen(view.world_at(Vector2(tile) + Vector2(0.5, 0.5)))
	var placed := marks.size() == 1 and not bool(marks[0]["from_panel"]) \
		and (marks[0]["at"] as Vector2).distance_to(spot) < 2.0 and str(a.alarm.steps[0]["cause"]) == "Bell"
	check.call("an alarm step with a place pings at its source in the world, the bell post or the found body "
			+ "(alarm_steps(), plan D33)", placed and a.alarm.pulse(a._time) > 0.8,
		"%s at %s" % [marks, spot])
	view.queue_free()
	await tree.process_frame


## 3D3-SM1-polish (card: a "found" step is placed where the guard found the
## body): a Found step pings at the guard standing nearest the body when the
## level rises (SM1-R10's default), not at the knocked-out guard's own tile.
func _found_at_finder() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	var g0: Vector2 = replay.guards()[0]["at"]
	var body := Vector2i(g0.floor()) + Vector2i(2, 0)
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Found", "at": body, "guard": 99}]
	a.tick(0.0)
	await _to_step(view, replay)
	var mid := Vector2(body) + Vector2(0.5, 0.5)
	var best := Vector2.INF
	for g: Dictionary in replay.guards():
		if not g["down"] and (g["at"] as Vector2).distance_to(mid) < best.distance_to(mid):
			best = g["at"]
	var step: Dictionary = a.alarm.steps[0] if a.alarm.steps.size() == 1 else {}
	var at: Vector3 = step.get("at", Vector3.INF)
	var finder := view.world_at(best)
	var lying := view.world_at(mid)
	check.call("a found step pings where the guard found the body (the guard standing nearest it), not at the "
			+ "knocked-out guard's tile (3D3-SM1-polish, SM1-R10)",
		at.distance_to(finder) < 0.05 and at.distance_to(lying) > 0.5 and step.get("body", Vector3.INF) == lying,
		"step %s, finder %s, body %s" % [step, finder, lying])
	view.queue_free()
	await tree.process_frame


## End to end, with the extension's own causes (code review of
## 3D3-SM1-finish): a crew member walks onto a real bell post before the
## clock's first rise; alarm_steps() names the bell at its tile, and the step
## pings there, not from the panel.
func _bell_rung() -> void:
	var base := RulebornReplay.new()
	base.start("7", RulebornReplay.ticks_per_second() * 90, 3, WorldTests.island())
	var s: Vector2i = base.reaching()[0]
	var isle := RulebornIsland.new()
	isle.read(WorldTests.island())
	var bell := Vector2i(-1, -1)
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var t := s + d
		if t.x >= 0 and t.y >= 0 and t.x < isle.side() and t.y < isle.side() and isle.ground(t.x, t.y) == "":
			bell = t
			break
	isle.set_ground(bell.x, bell.y, "bell_post")
	var replay := RulebornReplay.new()
	replay.start("7", RulebornReplay.ticks_per_second() * 90, 3, isle.bytes())
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in RulebornReplay.ticks_per_second() * 2:
		replay.step()
	replay.give(0, HeistController.Kind.MOVE_TO, bell.x * 256 + 128, bell.y * 256 + 128)
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	a.tick(0.0)
	await _to_step(view, replay)
	var steps: Array = replay.alarm_steps()
	var first: Dictionary = steps[0] if not steps.is_empty() else {}
	var marks := a.alarm.marks(a, a._metre(), false)
	var spot := a._on_screen(view.world_at(Vector2(bell) + Vector2(0.5, 0.5)))
	var rung: bool = bell.x >= 0 and replay.tick() < RulebornReplay.ticks_per_second() * 30 \
		and str(first.get("cause", "")) == "Bell" and first.get("at") == bell \
		and not a.alarm.steps.is_empty() and str(a.alarm.steps[0]["cause"]) == "Bell" \
		and marks.size() == 1 and not bool(marks[0]["from_panel"]) \
		and (marks[0]["at"] as Vector2).distance_to(spot) < 2.0
	check.call("a crew member bumping a real bell post raises the alarm with the bell's cause at its tile, and "
			+ "the step pings there (alarm_steps(), plan D33, code review)", rung,
		"bell %s, tick %d, steps %s, marks %s at %s" % [bell, replay.tick(), steps, marks, spot])
	view.queue_free()
	await tree.process_frame


## A placed step whose source stands under a panel, or off the frame, rings
## whole on the playfield: no part of its ring, its dark edge counted, reaches
## behind the panels, at any moment of its ping (audit D4-S23-02).
func _placed_in_playfield() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	# A top panel down to below the screen's middle, where the followed crew
	# member (the bell post's tile) stands.
	a.keep_off = func() -> Array: return [Rect2(0, 0, 540, 700), Rect2(0, 1080, 540, 90)]
	var tile := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Bell", "at": tile}]
	a.tick(0.0)
	await _to_step(view, replay)
	var room := a._room()
	var spot := a._on_screen(view.world_at(Vector2(tile) + Vector2(0.5, 0.5)))
	var bad: Array = []
	var shown := 0
	for u: float in [0.0, 0.25, 0.5, 0.75, 0.95]:
		for calm: bool in [false, true]:
			for mk in a.alarm.marks(a, a._metre(), calm):
				if bool(mk["from_panel"]):
					continue
				shown += 1
				var reach := float(mk["r"]) + float(mk["w"]) * 1.6
				var inside := Rect2(room.position - Vector2.ONE * 0.5, room.size + Vector2.ONE)
				for k in 36:
					var p := Vector2(mk["at"]) + Vector2.from_angle(deg_to_rad(lerpf(mk["from"], mk["to"], k / 36.0))) * reach
					if not inside.has_point(p):
						bad.append([u, calm, p])
						break
		a.tick(StealthAlarm.PING * 0.2)
	check.call("an alarm step placed under a panel or off the frame rings whole on the playfield, clear of the "
			+ "panels (audit D4-S23-02)", spot.y < room.position.y and bad.is_empty() and shown == 10,
		"room %s, source %s, outside %s, shown %d" % [room, spot, bad, shown])
	view.queue_free()
	await tree.process_frame


## Under reduced motion a step still shows, without the ring growing; a new
## replay or a tick going back forgets the steps and pings for nothing it
## never saw rise.
func _calm_and_restart() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var was := Settings.reduced_motion
	Settings.reduced_motion = true
	var r0 := a.alarm.marks(a, m, true)
	a.tick(StealthAlarm.PING * 0.5)
	var r1 := a.alarm.marks(a, m, true)
	Settings.reduced_motion = was
	var still := r0.size() == 1 and r1.size() == 1 and is_equal_approx(float(r0[0]["r"]), float(r1[0]["r"]))
	check.call("under reduced motion an alarm step still shows, its ring still (L-D4-S31-05)", still,
		"%s -> %s" % [r0, r1])
	var other := _heist()
	while other.alarm() < 1:
		other.step()
	view.show_replay(other)
	a.tick(0.0)
	a.tick(0.01)
	check.call("a new replay forgets the alarm's steps and pings for no rise it never saw", a.alarm.steps.is_empty(),
		str(a.alarm.steps))
	view.queue_free()
	await tree.process_frame


## The panel is the screen's own: the alarm panel of the HUD of the screen
## holding the view, found without a hook in the screen.
func _panel_found() -> void:
	var replay := _heist()
	var holder := GDScript.new()
	holder.source_code = "extends Control\nvar hud: HeistHud\n"
	holder.reload()
	var screen := Control.new()
	screen.set_script(holder)
	screen.size = Vector2(540, 1170)
	tree.root.add_child(screen)
	var hud := HeistHud.new()
	screen.add_child(hud)
	hud.show_state(replay)
	screen.set("hud", hud)
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	screen.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var want: Array = FxAnchors.rects_of([hud.alarm_panel], a)
	var got := a.alarm.panel_rect(a)
	check.call("the alarm's pulse finds the HUD's alarm panel of the screen holding the view",
		want.size() == 1 and got == want[0] and got.size.x > 0.0, "%s vs %s" % [got, want])
	screen.queue_free()
	await tree.process_frame


## Send-back M108: the step's cue reads at play size. The panel's rim holds at
## full for most of a second before it fades, with a light core inside its red
## (not only a thin red line), and the ripple's stroke is a good tenth of a
## metre wide.
func _glow_held() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var w := float(a.alarm.marks(a, m, false)[0]["w"]) if a.alarm.marks(a, m, false).size() == 1 else 0.0
	a.tick(0.5)
	var held := a.alarm.pulse(a._time)
	FxPen.begin(a)
	a._draw_alarm(m, false)
	var pen := FxPen._pen(a)
	var core := 0
	for i in pen.points.size():
		var c := pen.colours[i]
		var q := pen.points[i]
		var near := q.x > panel.position.x - m * 0.3 and q.x < panel.end.x + m * 0.3 \
			and q.y > panel.position.y - m * 0.3 and q.y < panel.end.y + m * 0.3
		if near and c.a > 0.6 and minf(c.r, minf(c.g, c.b)) > 0.75:
			core += 1
	pen.indices = PackedInt32Array()
	FxPen.end(a)
	check.call("an alarm step's panel rim holds at full for half a second, with a light core, and its ripple's "
			+ "stroke reads at play size (send-back M108)", held >= 0.95 and core > 0 and w >= m * 0.12,
		"pulse %.2f at 0.5 s, %d core points, ripple %.1f px, metre %.1f" % [held, core, w, m])
	view.queue_free()
	await tree.process_frame


## Send-back M108: the step names its cause at play size. A step of the clock
## hangs a badge (the clock's icon and the rise) just under the alarm panel, in
## the playfield, off every panel and on the screen; it holds, then fades, and
## under reduced motion it does not pop.
func _cause_badge() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	var panels := [panel, Rect2(16, 40, 170, 120), Rect2(354, 40, 170, 96), Rect2(16, 170, 508, 40)]
	a.alarm.panel = func() -> Rect2: return panel
	a.keep_off = func() -> Array: return panels
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var room := a._room()
	var got := a.alarm.badges(a, m, false)
	var b: Dictionary = got[0] if got.size() == 1 else {}
	var box: Rect2 = b.get("box", Rect2())
	var clear := panels.all(func(r: Rect2) -> bool: return not box.intersects(r))
	var placed := str(b.get("cause", "")) == "Clock" and box.size.y >= m * 0.5 and box.position.y >= room.position.y \
		and Rect2(Vector2.ZERO, a.size).encloses(box) and clear \
		and absf(box.get_center().x - panel.get_center().x) <= panel.size.x * 0.5 \
		and box.position.y - room.position.y <= m * 2.0
	# Fresh, it pops in larger, but not under reduced motion.
	var calm := a.alarm.badges(a, m, true)
	var popped: float = float(b.get("scale", 0.0))
	var still := calm.size() == 1 and is_equal_approx(float(calm[0]["scale"]), 1.0) and popped > 1.1
	a.tick(0.7)
	var holds: bool = a.alarm.badges(a, m, false).size() == 1 and float(a.alarm.badges(a, m, false)[0]["alpha"]) >= 0.95
	# At a phone's metre (about 72 px on a 1080 px wide screen) the badge stands
	# at least 0.7 m tall, so its icon reads at play size (heist_play, M108).
	var phone := a.alarm.badges(a, 72.0, true)
	var tall: float = (phone[0]["box"] as Rect2).size.y if phone.size() == 1 else 0.0
	still = still and tall >= 72.0 * 0.7
	# Halfway through its last FADE it is half faded; just past BADGE, while
	# the step's ping still runs, it is gone.
	a.tick(StealthAlarm.BADGE - StealthAlarm.FADE * 0.5 - 0.7)
	var late := a.alarm.badges(a, m, false)
	var faded: float = float(late[0]["alpha"]) if late.size() == 1 else -1.0
	var fades := faded > 0.2 and faded < 0.8
	a.tick(StealthAlarm.FADE * 0.5 + 0.05)
	var gone := a.alarm.badges(a, m, false).is_empty() and a.alarm.steps.size() == 1
	check.call("an alarm step of the clock hangs a badge naming its cause just under the alarm panel, in the "
			+ "playfield and off the panels; it pops in (not under reduced motion), holds, fades over its last "
			+ "FADE and is gone at BADGE (send-back M108)",
		placed and holds and still and fades and gone,
		("badge %s, room %s, holds %s, calm %s, popped %.2f, faded %.2f, gone %s, metre %.1f, "
			+ "%.1f px tall at a phone's metre") % [b, room, holds, calm, popped, faded, gone, m, tall])
	view.queue_free()
	await tree.process_frame


## Send-back M108: a placed step's badge stands over its source in the world,
## and each cause draws its own icon (the clock, the found body's eye, the
## bell), so the badge says why the alarm rose.
func _badge_per_cause() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	var tile := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Bell", "at": tile}]
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var mk := a.alarm.marks(a, m, false)
	var ring_at: Vector2 = mk[0]["at"] if mk.size() == 1 else Vector2(-1, -1)
	var got := a.alarm.badges(a, m, false)
	var b: Dictionary = got[0] if got.size() == 1 else {}
	var box: Rect2 = b.get("box", Rect2())
	var over := str(b.get("cause", "")) == "Bell" and box.end.y <= ring_at.y \
		and absf(box.get_center().x - ring_at.x) <= m * 1.5
	var sq := Rect2(0, 0, 40, 40)
	var shapes := {}
	for cause: String in ["Clock", "Found", "Bell"]:
		var key := ""
		for poly: PackedVector2Array in StealthAlarm.icon(cause, sq):
			key += str(poly.size()) + ":" + str(poly[0].round()) + ";"
		shapes[cause] = key
	var differ: bool = shapes["Clock"] != shapes["Found"] and shapes["Found"] != shapes["Bell"] \
		and shapes["Clock"] != shapes["Bell"] and not str(shapes["Bell"]).is_empty()
	check.call("an alarm step with a place hangs its badge over its source, and each cause draws its own icon "
			+ "(send-back M108)", over and differ, "badge %s, ring at %s, icons %s" % [b, ring_at, shapes])
	view.queue_free()
	await tree.process_frame


## Send-back M108 review: steps at the same moment share a badge only when
## they have the same cause (and, for placed steps, the same place); two causes
## at once each keep their own badge, so neither cause is hidden.
func _badges_keep_causes() -> void:
	var replay := _heist()
	var view := _view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	a.tick(0.0)
	await _to_step(view, replay)
	var m := a._metre()
	var t := a._time
	var spot: Vector3 = view.world_at(replay.crew()[0]["at"])
	var there: Vector3 = view.world_at((replay.crew()[0]["at"] as Vector2) + Vector2(3, 0))
	a.alarm.steps.assign([{"level": 1, "cause": "Clock", "t": t}, {"level": 2, "cause": "Found", "t": t}])
	var two := a.alarm.badges(a, m, false)
	var causes := two.map(func(d: Dictionary) -> String: return str(d["cause"]))
	var apart := two.size() == 2 and causes.has("Clock") and causes.has("Found")
	a.alarm.steps.assign([{"level": 1, "cause": "Clock", "t": t}, {"level": 2, "cause": "Clock", "t": t}])
	var same := a.alarm.badges(a, m, false)
	var shared := same.size() == 1 and int(same[0]["n"]) == 2
	a.alarm.steps.assign([{"level": 1, "cause": "Bell", "t": t, "at": spot},
		{"level": 2, "cause": "Bell", "t": t, "at": spot}, {"level": 3, "cause": "Bell", "t": t, "at": there}])
	var rung := a.alarm.badges(a, m, false)
	var ns := rung.map(func(d: Dictionary) -> int: return int(d["n"]))
	var placed := rung.size() == 2 and ns.has(2) and ns.has(1)
	check.call("alarm steps at the same moment share a badge only with the same cause and place; two causes at "
			+ "once keep a badge each (send-back M108 review)", apart and shared and placed,
		"two causes %s, same cause %s, placed %s" % [causes, same.map(func(d: Dictionary) -> int: return int(d["n"])), ns])
	view.queue_free()
	await tree.process_frame
