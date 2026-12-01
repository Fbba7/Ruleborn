class_name ScreenClearTests
extends RefCounted
## The heist screen leaves the world clear (3D1-SC1-screen, plan L8): the
## band of world between the HUD's foot and the first plate under it is at
## least 55% of a phone's height at the text sizes the hand stands beside the
## crew; a guard or the Vault out of view has an edge marker; each actor has
## one marker, never under a panel. Measured headless on a 1080 by 2340 frame,
## the heist shot's (tools/render/mask.py measures the stills the same way).

const HEIST := "res://scenes/heist_screen.tscn"
## The orders that spread the crew to sneak (the heist shot's "sneak" moment).
const SNEAK := [[4, 9], [3, 10], [4, 11]]
## The clear band's share of the height (the card's Q1).
const BAND := 0.55
## Main's band at 125% text before the slimmer panels (3D1-SC1-screen's
## before figure): the layout there may not lose world.
const BAND_125 := 0.362

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _band()
	await _edges()


## A heist screen on a phone's frame, landed and its crew sent to sneak, at
## `text`% text; freed by the caller (its frame with it).
func _mount(text: int) -> HeistScreen:
	UI.root_theme()
	Settings.text_scale = text
	Settings.apply()
	var frame := SubViewport.new()
	frame.size = Vector2i(1080, 2340)
	frame.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(frame)
	App.services.store.dispatch(&"heist_started", {"island": WorldTests.island(), "testing": true})
	var screen: HeistScreen = load(HEIST).instantiate()
	frame.add_child(screen)
	await tree.process_frame
	screen.set_process(false)
	screen.controller.land_here()
	for i in SNEAK.size():
		var t: Array = SNEAK[i]
		screen.controller.world.give(i, HeistController.Kind.MOVE_TO, int(t[0]) * 256 + 128, int(t[1]) * 256 + 128)
	for k in 15:
		screen.controller.advance(10)
		screen._refresh()
		screen.view._process(1.0 / 3.0)
	screen._refresh()
	for i in 4:
		await tree.process_frame
	return screen


## The plates a phone sees over the world: the HUD's, the hint's, the foot's
## and the tray's, each a rect in the frame's pixels.
static func plates(screen: HeistScreen) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var nodes: Array = [screen.hud.clock_panel, screen.hud.alarm_panel, screen.hud.loot_panel, screen.pause_button,
			screen.hint_panel, screen.gait_button, screen.actions_band, screen.hud.find_child("Laws", true, false)]
	for c: Variant in nodes:
		var node := c as Control
		if node != null and node.is_visible_in_tree() and node.size.y > 0.0:
			out.append(node.get_global_rect())
	return out


## The longest run of the frame's rows that plates cover less than a fifth of
## (tools/render/measure.py's Q1 rule), as its first row and its length.
static func span(screen: HeistScreen) -> Vector2i:
	var rects := plates(screen)
	var best := Vector2i.ZERO
	var start := -1
	for y in 2341:
		var clear := false
		if y < 2340:
			var spans: Array = []
			for r: Rect2 in rects:
				if float(y) + 0.5 >= r.position.y and float(y) + 0.5 < r.end.y:
					spans.append(Vector2(maxf(r.position.x, 0.0), minf(r.end.x, 1080.0)))
			spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var covered := 0.0
			var reach := 0.0
			for sp: Vector2 in spans:
				var from := maxf(sp.x, reach)
				if sp.y > from:
					covered += sp.y - from
				reach = maxf(reach, sp.y)
			clear = covered < 1080.0 * 0.20
		if clear and start < 0:
			start = y
		elif not clear and start >= 0:
			if y - start > best.y:
				best = Vector2i(start, y - start)
			start = -1
	return best


func _band() -> void:
	var scale := Settings.text_scale
	var ok := true
	var seen: Array[String] = []
	for text: int in [100, 125]:
		var screen := await _mount(text)
		var s := span(screen)
		var share := float(s.y) / 2340.0
		ok = ok and share >= (BAND if text == 100 else BAND_125)
		seen.append("%d%%: rows %d..%d, %.3f" % [text, s.x, s.x + s.y, share])
		screen.get_parent().queue_free()
		await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("the heist's clear world band (rows under a fifth covered by plates) is at least 55% of a "
			+ "1080 by 2340 phone at 100% text, and no less than before at 125% (3D1-SC1-screen, Q1)", ok, "; ".join(seen))


## Edge markers (Q11): none while every guard and the Vault stand clear in
## the frame; a guard carried off the frame gets one; with the camera turned
## away, every standing guard and the Vault get one each. Each sits inside
## the frame and off the plates, and points at its target.
func _edges() -> void:
	var scale := Settings.text_scale
	var screen := await _mount(100)
	var anchors: FxAnchors = screen.view.anchors
	var calm: bool = anchors.edge_items().size() == 0
	var guard: Node3D = screen.view._guards[0]
	var was := guard.position
	guard.position += Vector3(30, 0, 0)
	var one: Array[Dictionary] = anchors.edge_items()
	guard.position = was
	var cam: Camera3D = screen.view.camera
	cam.global_position += Vector3(80, 0, 80)
	var all: Array[Dictionary] = anchors.edge_items()
	var frame := Rect2(0, 0, 1080, 2340)
	var placed := true
	for it: Dictionary in one + all:
		var box := Rect2(Vector2(it["at"]) - Vector2.ONE * float(it["r"]), Vector2.ONE * float(it["r"]) * 2.0)
		placed = placed and frame.encloses(box)
		for r: Rect2 in plates(screen):
			placed = placed and not r.intersects(box)
	var whos: Array = all.map(func(it: Dictionary) -> String: return str(it["who"]))
	var standing := 0
	for g: Dictionary in screen.view.replay.guards():
		standing += 0 if g["down"] else 1
	screen.get_parent().queue_free()
	await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("a guard or the Vault out of view has one edge marker, inside the frame and off the plates, and "
			+ "none shows while they stand in view (3D1-SC1-screen, Q11)",
			calm and one.size() == 1 and str(one[0]["who"]) == "g0" and whos.count("vault") == 1
			and all.size() == standing + 1 and placed,
			"calm %s, one %s, all %s, placed %s" % [calm, one.map(func(it: Dictionary) -> String: return str(it["who"])),
			whos, placed])
