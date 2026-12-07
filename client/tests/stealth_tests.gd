class_name StealthTests
extends RefCounted
## What a guard sees and how close it is to seeing (3D3-SM1-stealth, Q7):
## the shown guard's three zones from `zones()`, the hiding places and unlit
## tiles from `cover()` inside them only, each guard's one marker with its
## meter and its state's icon, and where a sound it heard came from. All read
## from the extension; the screen computes no state.

## The orders that spread the crew to sneak (the heist shot's "sneak" moment).
const SNEAK := [[4, 9], [3, 10], [4, 11]]
## The icon grid's side in pixels: the marker's disc at play size.
const GRID := 22
## Two icons are told apart when this share of the pixels either covers
## differs between them.
const APART := 0.25

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


## Runs ScreenClearTests first: run.gd is at gdlint's 1000 lines, so this
## suite takes ScreenClearTests' line there and runs it in its place (as that
## suite took HeistFxTests').
func run() -> void:
	await ScreenClearTests.new(tree, check).run()
	_tones()
	_cover_marks()
	_meter()
	_icons()
	_state_read()
	await _on_the_heist()
	await StealthOrdersTests.new(tree, check).run()
	await StealthFinishTests.new(tree, check).run()


## Near reads strongest, then mid, then far; the corner of the eye is fainter
## than the same zone seen straight on; a tile not seen is not drawn. Tone,
## not colour alone: the alpha falls and the red lightens with each zone.
func _tones() -> void:
	var near := StealthZones.tone(1)
	var mid := StealthZones.tone(2)
	var far := StealthZones.tone(3)
	var fainter := true
	for z: int in [1, 2, 3]:
		fainter = fainter and StealthZones.tone(z | 4) < StealthZones.tone(z) * 0.6
	var lum := [1, 2, 3].map(func(z: int) -> float: return StealthZones.colour(z).get_luminance())
	check.call("the shown guard's near, mid and far zones are told apart by tone, near strongest, each a step "
			+ "lighter in gray as well as fainter, and the corner of the eye fainter still (Q7, 3D3-SM1-stealth)",
		near > mid and mid > far and far > 0.0 and StealthZones.tone(0) == 0.0 and fainter
			and lum[0] < lum[1] and lum[1] < lum[2] and lum[2] - lum[0] > 0.15,
		"%s %s %s %s" % [near, mid, far, lum])
	# The far zone still shows on the cobble path and on lit grass: under the
	# overlay's own opacity it keeps at least a third, not a faint wash (the
	# verifier's after_heist_play and after_heist_dusk lost it at 0.27).
	check.call("the far zone is drawn at 0.35 opacity or more and the mid zone at 0.45 or more, so they show on "
			+ "lit ground and cobbles (Q7)", far * StealthZones.OPACITY >= 0.35 and mid * StealthZones.OPACITY >= 0.45,
		"far %.2f mid %.2f" % [far * StealthZones.OPACITY, mid * StealthZones.OPACITY])


## A hiding place or an unlit tile is marked only on a tile the shown guard
## sees, so the ground stays quiet (Q5); a lantern-lit tile hides nothing. A
## hiding place is cover() bit 4, "hides now" (D23): the feature bits 2 and 3
## alone mark nothing, since a bush hides only while one crew member stands
## in it, and the screen never counts the crew.
func _cover_marks() -> void:
	var right := StealthZones.cover_mark(1, 1) == "dark" and StealthZones.cover_mark(2, 16) == "hide" \
		and StealthZones.cover_mark(3 | 4, 16 | 4) == "hide" and StealthZones.cover_mark(1, 0) == ""
	var feature_alone := StealthZones.cover_mark(2, 4) == "" and StealthZones.cover_mark(3, 8) == "" \
		and StealthZones.cover_mark(1, 4 | 1) == "dark"
	var quiet := true
	for c in 32:
		quiet = quiet and StealthZones.cover_mark(0, c) == "" and StealthZones.cover_mark(4, c) == ""
	var lit := StealthZones.cover_mark(1, 2) == "" and StealthZones.cover_mark(1, 2 | 16) == "" \
		and StealthZones.cover_mark(2, 2 | 1) == ""
	check.call("unlit tiles and the tiles that hide a crew member now (cover() bit 4) are marked inside the shown "
			+ "guard's zones and nowhere else, the feature alone marks nothing, and a lantern-lit tile is marked as "
			+ "hiding nothing (Q7, Q5, D23)", right and feature_alone and quiet and lit)


## One meter of three steps, each filling toward the next state's threshold:
## 200, 600, 1000 (the data spec's section 3).
func _meter() -> void:
	var want := {0: [0.0, 0.0, 0.0], 100: [0.5, 0.0, 0.0], 200: [1.0, 0.0, 0.0], 400: [1.0, 0.5, 0.0],
		800: [1.0, 1.0, 0.5], 1000: [1.0, 1.0, 1.0], 1200: [1.0, 1.0, 1.0], -5: [0.0, 0.0, 0.0]}
	var bad := []
	for s: int in want:
		var got := StealthAnchors.meter(s)
		for k in 3:
			if absf(got[k] - float(want[s][k])) > 0.001:
				bad.append("%d: %s" % [s, got])
				break
	check.call("each guard's suspicion fills one meter of three steps, toward 200, 600 and 1000, the thresholds "
			+ "of Suspicious, Investigating and Alerted (Q7)", bad.is_empty(), ", ".join(bad))


## Each of the six states has its own icon, told apart by shape alone (gray)
## at play size: rasterised on a grid the marker's disc's size, every pair
## differs in at least a quarter of the pixels either covers.
func _icons() -> void:
	var masks := {}
	for state: String in StealthAnchors.STATES:
		masks[state] = _raster(StealthAnchors.icon(state))
	var close := []
	var states: Array = StealthAnchors.STATES
	for a in states.size():
		for b in range(a + 1, states.size()):
			var share := _apart(masks[states[a]], masks[states[b]])
			if share < APART:
				close.append("%s~%s %.2f" % [states[a], states[b], share])
	var inked := states.all(func(s: String) -> bool: return _count(masks[s]) > GRID)
	check.call("each of the six states has its own icon, told apart by its shape alone (in gray) at play size (Q7)",
		states.size() == 6 and close.is_empty() and inked, ", ".join(close))


## The marker shows the state the extension gives, whatever the meter reads,
## and nothing is held over: a new state is the next frame's icon, with a
## brief swell that peaks at once and is gone inside half a second.
func _state_read() -> void:
	var a := StealthAnchors.new()
	var right := true
	for state: String in StealthAnchors.STATES:
		var mk := a.marker(_guard(state, 950 if state == "Unaware" else 120), Vector2(200, 200), 40.0, 0)
		right = right and mk["state"] == state
	var first := a.marker(_guard("Unaware", 0), Vector2(200, 200), 40.0, 0)
	var turned := a.marker(_guard("Alerted", 1000), Vector2(200, 200), 40.0, 0)
	var swell: float = turned["grow"]
	a._time += 0.5
	var later: float = a.marker(_guard("Alerted", 1000), Vector2(200, 200), 40.0, 0)["grow"]
	a.free()
	check.call("a guard's marker shows the state the extension reads, never one worked out from its meter, and a "
			+ "change of state shows on the next frame, its swell over within half a second (Q7)",
		right and first["state"] == "Unaware" and turned["state"] == "Alerted" and swell > 1.05
			and absf(later - 1.0) < 0.001, "%s %s" % [swell, later])


## The world: a heist landed and spread to sneak, drawn by the stealth parts.
func _on_the_heist() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var s: Vector2i = replay.reaching()[0]
	replay.give(0, HeistController.Kind.LAND, s.x * 256 + 128, s.y * 256 + 128)
	for i in 60:
		replay.step()
	for k in SNEAK.size():
		replay.give(k, HeistController.Kind.MOVE_TO, SNEAK[k][0] * 256 + 128, SNEAK[k][1] * 256 + 128)
	for i in 90:
		replay.step()
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	_drawn(view, replay)
	_once(view, replay)
	_markers(view, replay)
	_heard(view)
	_fresh(view, replay)
	view.queue_free()
	await tree.process_frame


## The overlay draws every tile `zones()` gives the shown guard, and only
## those; the hiding and unlit marks fall on its tiles only.
func _drawn(view: WorldView, replay: RulebornReplay) -> void:
	var shown := view.shown_guard()
	var zones := replay.zones(shown)
	StealthZones.sight(view)
	var drawn: Dictionary = StealthZones.drawn
	var want := {}
	for t in zones.size():
		if zones[t] & 3 != 0:
			want[t] = zones[t]
	var marks: Dictionary = StealthZones.marks
	var inside := marks.keys().all(func(t: int) -> bool: return want.has(t))
	var kinds := {}
	for t: int in want:
		kinds[want[t] & 3] = true
	check.call("the shown guard (the chosen one, or the nearest when none is chosen) has every tile zones() gives "
			+ "it drawn on the ground in its zone's tone, and every cover mark falls inside them (Q7)",
		shown >= 0 and not want.is_empty() and drawn == want and inside and view.anchors is StealthAnchors
			and view.overlay.mesh != null,
		"guard %d: %d tiles, %d drawn, zones %s, %d marks" % [shown, want.size(), drawn.size(), kinds.keys(),
			marks.size()])


## `zones()` costs about a `seen()`: it is called on a change of guard or of
## tick, not every frame.
func _once(view: WorldView, replay: RulebornReplay) -> void:
	var before := StealthZones.zone_calls
	StealthZones.sight(view)
	StealthZones.sight(view)
	var same := StealthZones.zone_calls == before
	replay.step()
	StealthZones.sight(view)
	var moved := StealthZones.zone_calls == before + 1
	check.call("zones() is read once for a guard and a tick, however often the ground is drawn (Q7, spec section 8)",
		same and moved, "%d -> %d" % [before, StealthZones.zone_calls])


## One marker per guard on its feet: the meter, the icon and any heard mark
## all inside the one chip over its head (Q6).
func _markers(view: WorldView, replay: RulebornReplay) -> void:
	var a: StealthAnchors = view.anchors
	var bad := []
	var guards := replay.guards()
	for gi in guards.size():
		var g: Dictionary = guards[gi].duplicate()
		g["heard"] = Vector2i(0, 0)
		var mk := a.marker(g, Vector2(300, 300), 40.0, gi, Vector2(40, 600))
		var chip: Rect2 = mk["bounds"]
		# The heard pointer is part of the chip: its bounds take in more than
		# the same chip with nothing heard.
		var plain: Rect2 = a.marker(guards[gi], Vector2(300, 300), 40.0, gi)["bounds"]
		if chip.size.x > 40.0 * 1.4 or chip.size.y > 40.0 * 1.4 or not mk.has("heard") \
				or chip.get_area() <= plain.get_area() + 1.0:
			bad.append("%d %s" % [gi, chip])
	check.call("each guard's meter, state icon and heard mark are one marker over its head, no wider than 1.4 "
			+ "of its size (Q6)", bad.is_empty() and guards.size() > 0, ", ".join(bad))


## A guard that heard a sound shows where it came from: a pointer on its
## marker toward the tile and ripples on that tile; a guard that heard
## nothing shows neither.
func _heard(view: WorldView) -> void:
	var a: StealthAnchors = view.anchors
	var quiet := a.marker(_guard("Unaware", 0), Vector2(300, 300), 40.0, 7)
	var g := _guard("Investigating", 650)
	g["heard"] = Vector2i(3, 3)
	var heard := a.marker(g, Vector2(300, 300), 40.0, 8, Vector2(100, 300))
	var towards := heard.has("heard") and absf(angle_difference(float(heard["heard"]), PI)) < 0.01
	var ripples := StealthZones.ripples({"heard": Vector2i(3, 3), "down": false}).size() == 1 \
		and StealthZones.ripples({"down": false}).is_empty()
	check.call("a guard that heard a sound points toward the tile it came from, from guards()' heard, which also "
			+ "ripples on the ground; one that heard nothing shows neither (Q7)",
		not quiet.has("heard") and towards and ripples, str(heard.get("heard", "none")))


## A new replay starts the stealth parts afresh, even at the same tick: no
## sound heard in the last one, no swell remembered from it, and a second
## view's sight leaves this view's heard sounds alone.
func _fresh(view: WorldView, replay: RulebornReplay) -> void:
	StealthZones.sight(view)
	StealthZones.hold_for_tests(view, 0, Vector2i(2, 2), replay.tick())
	var kept := StealthZones.held(view, 0) == Vector2i(2, 2)
	var other_view := WorldView.new()
	other_view.size = Vector2(540, 1170)
	tree.root.add_child(other_view)
	other_view.show_replay(replay)
	StealthZones.sight(other_view)
	var apart := StealthZones.held(view, 0) == Vector2i(2, 2)
	other_view.free()
	var a: StealthAnchors = view.anchors
	a.follow(replay)
	a._seen_state[0] = {"state": "Alerted", "t": a._time}
	var other := RulebornReplay.new()
	other.start("7", 4500, 3, WorldTests.island())
	while other.tick() < replay.tick():
		other.step()
	view.show_replay(other)
	StealthZones.sight(view)
	a.follow(other)
	var fresh := StealthZones.held(view, 0) == Vector2i(-1, -1) and a._seen_state.is_empty()
	check.call("a new replay starts the stealth marks afresh, even at the same tick: no sound heard and no swell "
			+ "carried over, and one view's sight leaves another's heard sounds alone (Q7)",
		kept and apart and fresh, "%s %s %s" % [kept, apart, fresh])


func _guard(state: String, suspicion: int) -> Dictionary:
	return {"state": state, "suspicion": suspicion, "down": false, "at": Vector2(5, 5), "facing": 0.0}


## Which cells of a GRID × GRID image of [-1, 1]² an icon's polygons cover.
func _raster(polys: Array) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(GRID * GRID)
	for y in GRID:
		for x in GRID:
			var p := Vector2((x + 0.5) / GRID * 2.0 - 1.0, (y + 0.5) / GRID * 2.0 - 1.0)
			for poly: PackedVector2Array in polys:
				if Geometry2D.is_point_in_polygon(p, poly):
					out[y * GRID + x] = 1
					break
	return out


func _apart(a: PackedByteArray, b: PackedByteArray) -> float:
	var either := 0
	var differ := 0
	for k in a.size():
		if a[k] or b[k]:
			either += 1
			if a[k] != b[k]:
				differ += 1
	return float(differ) / maxf(1.0, float(either))


func _count(a: PackedByteArray) -> int:
	var n := 0
	for v in a:
		n += v
	return n
