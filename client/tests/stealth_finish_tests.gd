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
	# The burst is short; the callout stays a little, then both are gone.
	a.tick(StealthEvents.BURST + 0.05)
	var after := a.capture_marks(a._metre(), false).filter(func(k: Dictionary) -> bool: return int(k["i"]) == 0)
	var ring_done := after.size() == 1 and float(after[0]["ring"]) == 0.0
	a.tick(StealthEvents.CALLOUT)
	var gone := a.capture_marks(a._metre(), false).is_empty()
	check.call("the capture's ring lasts about 300 ms and its callout about two seconds, then both are gone",
		ring_done and gone and StealthEvents.BURST >= 0.25 and StealthEvents.BURST <= 0.35, str(after))
	view.queue_free()
	await tree.process_frame
