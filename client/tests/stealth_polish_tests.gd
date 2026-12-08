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
