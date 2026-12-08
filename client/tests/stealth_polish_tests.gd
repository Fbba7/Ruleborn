class_name StealthPolishTests
extends RefCounted
## The polish of the stealth marks (3D3-SM1-polish, D36): the capture's burst
## and callout, and the alarm step's ping, read at the play camera and move
## smoothly in real time. Each reads the extension; the screen computes no
## state.

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _capture_at_play_size()
	await _ping_at_play_size()
	await _glow_on_panel()
	await _found_line()


## A heist whose clock runs out at tick 200 with the crew landed: every
## member is caught at the clock, where it stands.
func _clock_heist() -> RulebornReplay:
	var replay := RulebornReplay.new()
	replay.start("7", 200, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 190:
		replay.step()
	return replay


func _caught_view() -> WorldView:
	var replay := _clock_heist()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	view.follow = [0]
	await tree.process_frame
	await tree.process_frame
	while str(replay.crew()[0]["standing"]) != "Caught" and replay.tick() < 260:
		replay.step()
	view.describe()
	await tree.process_frame
	await tree.process_frame
	return view


static func _mine(a: StealthAnchors) -> Dictionary:
	for k in a.capture_marks(a._metre(), false):
		if int(k["i"]) == 0:
			return k
	return {}


## D36: the capture reads at the play camera. Its ring spreads well past the
## figure (two metres) with a stroke a good tenth of a metre wide, eased out
## (fast, then settling), a flash at the spot as it starts, and its callout's
## words at least a third of a metre tall, popping in rather than appearing.
func _capture_at_play_size() -> void:
	var view: WorldView = await _caught_view()
	var a := view.anchors as StealthAnchors
	var m := a._metre()
	var start := _mine(a)
	var steps := 12
	var radii: Array[float] = []
	var widest := 0.0
	var stroke := 0.0
	var flash := float(start.get("flash", 0.0))
	var pop := float(start.get("pop", 1.0))
	for i in steps:
		a.tick(StealthEvents.BURST / steps)
		var k := _mine(a)
		radii.append(float(k.get("ring", 0.0)))
		widest = maxf(widest, float(k.get("ring", 0.0)))
		stroke = maxf(stroke, float(k.get("width", 0.0)))
	var half := radii[steps / 2 - 1]
	var eased := half > lerpf(radii[0], widest, 0.6)
	var px := int(start.get("px", 0))
	check.call("a capture's burst reads at the play camera: its ring spreads two metres with a stroke a tenth of "
			+ "a metre, eased out, flashing at the spot, its callout a third of a metre tall and popping in (D36)",
		widest >= m * 1.8 and stroke >= m * 0.11 and eased and flash > 0.5 and px >= m * 0.33 and pop < 0.9,
		"metre %.1f, widest %.1f, stroke %.1f, radii %s, flash %.2f, px %d, pop %.2f" % [m, widest, stroke, radii,
			flash, px, pop])
	view.queue_free()
	await tree.process_frame


## D36: an alarm step's ping at its cause's spot reads at the play camera. It
## spreads over two metres with a stroke a sixth of a metre wide, eased out,
## with a flash at the spot as it starts and a second ripple behind the first.
func _ping_at_play_size() -> void:
	var alarm_tests := StealthAlarmTests.new(tree, check)
	var replay := alarm_tests._heist()
	var view := alarm_tests._view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	var tile := Vector2i((replay.crew()[0]["at"] as Vector2).floor())
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Bell", "at": tile}]
	a.tick(0.0)
	await alarm_tests._to_step(view, replay)
	var m := a._metre()
	var radii: Array[float] = []
	var first: Dictionary = {}
	var echo := 0.0
	var width := 0.0
	for i in 13:
		var marks := a.alarm.marks(a, m, false)
		var mk: Dictionary = marks[0] if marks.size() == 1 else {}
		if i == 0:
			first = mk
		radii.append(float(mk.get("r", 0.0)))
		echo = maxf(echo, float(mk.get("echo", 0.0)))
		width = maxf(width, float(mk.get("w", 0.0)))
		a.tick(StealthAlarm.PING / 12.0)
	var widest: float = radii.max()
	var eased := radii.size() == 13 and radii[6] > lerpf(radii[0], widest, 0.6)
	check.call("an alarm step's ping reads at the play camera: it spreads over two metres with a stroke a "
			+ "sixth of a metre wide, eased out, flashing at its spot, with a second ripple (D36)",
		widest >= m * 2.2 and width >= m * 0.16 and eased and float(first.get("flash", 0.0)) > 0.5
			and echo > m * 0.5,
		"metre %.1f, widest %.1f, stroke %.1f, radii %s, flash %.2f, echo %.1f"
			% [m, widest, width, radii, float(first.get("flash", 0.0)), echo])
	view.queue_free()
	await tree.process_frame


## D36: an alarm step glows at the alarm panel. The HUD panel stands over the
## marks, so the glow is its rim: at a fresh step a bright red band runs from
## close against the panel's edge to a fifth of a metre out, on all four sides,
## wide enough to read at the play camera, and still within the 0.3 m the
## alarm suite's look round 6 allows.
func _glow_on_panel() -> void:
	var alarm_tests := StealthAlarmTests.new(tree, check)
	var replay := alarm_tests._heist()
	var view := alarm_tests._view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	var panel := Rect2(200, 40, 140, 70)
	a.alarm.panel = func() -> Rect2: return panel
	a.tick(0.0)
	await alarm_tests._to_step(view, replay)
	var m := a._metre()
	var c := panel.get_center()
	var spots: Array[Vector2] = []
	for out: float in [m * 0.05, m * 0.21]:
		spots.append_array([Vector2(panel.position.x - out, c.y), Vector2(panel.end.x + out, c.y),
			Vector2(c.x, panel.position.y - out), Vector2(c.x, panel.end.y + out)])
	var lit: Array[bool] = []
	lit.resize(spots.size())
	FxPen.begin(a)
	a._draw_alarm(m, false)
	var pen := FxPen._pen(a)
	for t in range(0, pen.indices.size(), 3):
		var i := pen.indices[t]
		var j := pen.indices[t + 1]
		var k := pen.indices[t + 2]
		var col := pen.colours[i]
		if col.a < 0.8:
			continue
		for n in spots.size():
			if Geometry2D.point_is_inside_triangle(spots[n], pen.points[i], pen.points[j], pen.points[k]):
				lit[n] = true
	pen.indices = PackedInt32Array()
	FxPen.end(a)
	check.call("an alarm step glows at the alarm panel: a bright rim from close against its edge to a fifth of "
			+ "a metre out, on all four sides (D36)", not lit.has(false), "metre %.1f, lit %s" % [m, lit])
	view.queue_free()
	await tree.process_frame


## The code review's ask (SM1-R10's default): a Found step pings at its
## finder and draws a short line from there to the body it found, so the
## step reads as "this guard found that body", not a ping on a guard alone.
func _found_line() -> void:
	var alarm_tests := StealthAlarmTests.new(tree, check)
	var replay := alarm_tests._heist()
	var view := alarm_tests._view(replay)
	await tree.process_frame
	await tree.process_frame
	var a := view.anchors as StealthAnchors
	a.alarm.panel = func() -> Rect2: return Rect2(200, 40, 140, 70)
	var g0: Vector2 = replay.guards()[0]["at"]
	var body := Vector2i(g0.floor()) + Vector2i(2, 0)
	a.alarm.causes = func(_r: RulebornReplay) -> Array:
		return [{"level": 1, "tick": replay.tick(), "cause": "Found", "at": body, "guard": 99}]
	a.tick(0.0)
	await alarm_tests._to_step(view, replay)
	var m := a._metre()
	var marks := a.alarm.marks(a, m, false)
	var mk: Dictionary = marks[0] if marks.size() == 1 else {}
	var lying := a._cam().unproject_position(view.world_at(Vector2(body) + Vector2(0.5, 0.5)))
	var ends := mk.has("body") and (mk["body"] as Vector2).distance_to(lying) < 1.0
	# Spots along the line, past the ring and its edge at the finder.
	var spots: Array[Vector2] = []
	if ends:
		var from: Vector2 = mk["at"]
		var clear := float(mk["r"]) + float(mk["w"]) * 2.0
		for f: float in [0.5, 0.65, 0.8, 0.95]:
			var p := from.lerp(mk["body"], f)
			if p.distance_to(from) > clear:
				spots.append(p)
	var lit: Array[bool] = []
	lit.resize(spots.size())
	FxPen.begin(a)
	a._draw_alarm(m, false)
	var pen := FxPen._pen(a)
	for t in range(0, pen.indices.size(), 3):
		var i := pen.indices[t]
		if pen.colours[i].a < 0.5:
			continue
		for n in spots.size():
			if Geometry2D.point_is_inside_triangle(spots[n], pen.points[i], pen.points[pen.indices[t + 1]],
					pen.points[pen.indices[t + 2]]):
				lit[n] = true
	pen.indices = PackedInt32Array()
	FxPen.end(a)
	check.call("a found step draws a short line from its finder to the body it found (SM1-R10, code review)",
		ends and spots.size() >= 2 and not lit.has(false),
		"mark %s, body on screen %s, spots %s, lit %s" % [mk, lying, spots, lit])
	view.queue_free()
	await tree.process_frame
