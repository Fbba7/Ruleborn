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


## Runs HeistFxTests first: run.gd is at gdlint's 1000 lines, so this suite
## took HeistFxTests' line there (the lead's M72) and runs it in its place.
func run() -> void:
	await HeistFxTests.new(tree, check).run()
	await _band()
	await _edges()
	await _ring()
	await _picker()
	await _small()
	await _hint_clear()
	await _realm()


## A heist screen on a phone's frame, landed and its crew sent to sneak, at
## `text`% text; freed by the caller (its frame with it).
func _mount(text: int, land := true) -> HeistScreen:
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
	if not land:
		screen._refresh()
		await tree.process_frame
		return screen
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
		# Above 100% the hand keeps its orders one over the other, as on main.
		ok = ok and (text == 100 or screen.hand.vertical)
		# The slimmer panels shrink no words under §21.8's 13 points.
		for l: Label in screen.find_children("*", "Label", true, false):
			if l.get_theme_font_size("font_size") < 13 * UI.PX_PER_POINT:
				ok = false
				seen.append("%s at %d px" % [l.name, l.get_theme_font_size("font_size")])
		seen.append("%d%%: rows %d..%d, %.3f, hand %s" % [text, s.x, s.x + s.y, share,
				"vertical" if screen.hand.vertical else "side by side"])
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
	var each := true
	var guards: Array = screen.view.replay.guards()
	for i in guards.size():
		standing += 0 if guards[i]["down"] else 1
		each = each and whos.count("g%d" % i) == (0 if guards[i]["down"] else 1)
	screen.get_parent().queue_free()
	await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("a guard or the Vault out of view has one edge marker, inside the frame and off the plates, and "
			+ "none shows while they stand in view (3D1-SC1-screen, Q11)",
			calm and one.size() == 1 and str(one[0]["who"]) == "g0" and whos.count("vault") == 1
			and all.size() == standing + 1 and each and placed,
			"calm %s, one %s, all %s, placed %s" % [calm, one.map(func(it: Dictionary) -> String: return str(it["who"])),
			whos, placed])


## Wherever a guard goes off the frame, its edge marker stays off every plate,
## the narrow gait and pause column at the left edge too (Q4): the guard is
## carried round the camera's target in sixteen directions.
func _ring() -> void:
	var scale := Settings.text_scale
	var screen := await _mount(100)
	var anchors: FxAnchors = screen.view.anchors
	var guard: Node3D = screen.view._guards[0]
	var was := guard.position
	var rects := plates(screen)
	var bad: Array[String] = []
	var shown := 0
	for k in 16:
		var a := TAU * float(k) / 16.0
		for far: float in [12.0, 30.0]:
			guard.position = was + Vector3(cos(a), 0, sin(a)) * far
			for it: Dictionary in anchors.edge_items():
				if str(it["who"]) != "g0":
					continue
				shown += 1
				var box := Rect2(Vector2(it["at"]) - Vector2.ONE * float(it["r"]), Vector2.ONE * float(it["r"]) * 2.0)
				var off := Rect2(0, 0, 1080, 2340).encloses(box)
				for r: Rect2 in rects:
					off = off and not r.intersects(box)
				if not off:
					bad.append("%d/%d at %s" % [k, int(far), Vector2(it["at"]).round()])
	guard.position = was
	screen.get_parent().queue_free()
	await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("a guard's edge marker stays inside the frame and off every plate, the gait's and pause's "
			+ "column too, in every direction it leaves the frame (3D1-SC1-screen, Q4 and Q11)",
			shown > 0 and bad.is_empty(), "%d markers, on a plate: %s" % [shown, bad])


## While the crew chooses where to land, nothing of the heist's own panels
## stands over the picker: the gait's pill hides with the hint (as on main).
func _picker() -> void:
	var scale := Settings.text_scale
	var screen := await _mount(100, false)
	var choosing: bool = screen.controller.choosing
	var gait := screen.gait_button.is_visible_in_tree()
	var pause := screen.pause_button != null and screen.pause_button.is_visible_in_tree()
	screen.get_parent().queue_free()
	await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("while the crew chooses where to land, the gait's and pause's buttons are hidden (3D1-SC1-screen)",
			choosing and not gait and not pause, "choosing %s, gait %s, pause %s" % [choosing, gait, pause])


## The slimmer panels shrink no words under §21.8's 13 points, mounted as
## run.gd's check mounts it: in the longer language, on the 9:16 window.
func _small() -> void:
	var scale := Settings.text_scale
	var was := tree.root.size
	Settings.text_scale = 100
	Settings.apply()
	Strings.set_locale(Strings.LOCALES[-1])
	tree.root.size = Vector2i(540, 960)
	var screen: Control = load(HEIST).instantiate()
	tree.root.add_child(screen)
	await tree.process_frame
	screen.set_process(false)
	await tree.process_frame
	var small: Array[String] = []
	for l: Label in screen.find_children("*", "Label", true, false):
		if l.get_theme_font_size("font_size") < 13 * UI.PX_PER_POINT:
			small.append("%s at %d px" % [l.name, l.get_theme_font_size("font_size")])
	screen.queue_free()
	await tree.process_frame
	tree.root.size = was
	Strings.set_locale("en")
	Settings.text_scale = scale
	Settings.apply()
	check.call("the heist's slimmer panels shrink no text under 13 points, in the longer language on a narrow phone "
			+ "(3D1-SC1-screen, §21.8)", small.is_empty(), ", ".join(small))


## The hint under the law banner stays off the HUD's other plates: with
## three laws standing, the banner reaching below the alarm, it stands under
## the laws; and when the Vault opens and the loot is built a row shorter, it
## stays where it was, under the alarm (the resync's review).
func _hint_clear() -> void:
	var scale := Settings.text_scale
	var screen := await _mount(100)
	var hud := screen.hud
	var hint := screen.hint_panel
	var laws := hud.find_child("Laws", true, false) as Control
	while hud.laws_box.get_child_count() < 3:
		hud.laws_box.add_child(KitCards.law_chip_fit("", Strings.term("LAW", "tithe")))
	laws.visible = true
	for i in 4:
		await tree.process_frame
	var seen: Array[String] = []
	var clear := func(when: String) -> bool:
		var ok := hint.is_visible_in_tree()
		for c: Control in [laws, hud.clock_panel, hud.alarm_panel, hud.loot_panel]:
			if c.is_visible_in_tree() and c.get_global_rect().grow(-1.0).intersects(hint.get_global_rect()):
				ok = false
				seen.append("%s: over %s" % [when, c.name])
		seen.append("%s: hint %s" % [when, hint.get_global_rect()])
		return ok
	var three: bool = clear.call("three laws")
	hud._loot_key = ""
	hud._build_loot(hud._loot_rows("1", "2"), 0.0, "", [])
	for i in 4:
		await tree.process_frame
	var opened: bool = clear.call("vault open")
	screen.get_parent().queue_free()
	await tree.process_frame
	Settings.text_scale = scale
	Settings.apply()
	check.call("the hint stands clear of the laws, the clock, the alarm and the loot, with three laws standing and "
			+ "after the Vault opens (3D1-SC1-screen)", three and opened, "; ".join(seen))


## The realm at home (the audit's realm_home): its island, ground, rock and
## falls, fills the frame between the header and the bottom keys with
## nothing cut. Every vertex of the island's pieces is drawn inside the
## frame's width and the open band, and the island spans most of one or the
## other (the card's Q11, tools/render/measure.py's island rule).
func _realm() -> void:
	UI.root_theme()
	var frame := SubViewport.new()
	frame.size = Vector2i(1080, 2340)
	frame.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(frame)
	StageFixtures.realm(App.services)
	var screen: RealmScreen = load("res://scenes/realm.tscn").instantiate()
	frame.add_child(screen)
	await tree.process_frame
	StageFixtures.realm(App.services)
	for i in 4:
		await tree.process_frame
	var view := screen.view
	var pieces := StageView.outline_pieces(view.statics)
	var open := 1.0 - view.cover_top - view.cover_bottom
	var ok := pieces.size() >= 6
	var seen: Array[String] = ["%d pieces, band %.3f..%.3f" % [pieces.size(), view.cover_top, 1.0 - view.cover_bottom]]
	# At each of the four quarter turns (§21.1).
	for turn in 4:
		view.turn(1 if turn > 0 else 0)
		view.fit()
		var lo := Vector2(INF, INF)
		var hi := -lo
		for mi: MeshInstance3D in pieces:
			for s in mi.mesh.get_surface_count():
				for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					var at := view.project(mi.global_transform * v) / view.size
					lo = lo.min(at)
					hi = hi.max(at)
		ok = ok and lo.x >= 0.0 and hi.x <= 1.0 and lo.y >= view.cover_top and hi.y <= 1.0 - view.cover_bottom
		ok = ok and maxf(hi.x - lo.x, (hi.y - lo.y) / maxf(0.01, open)) >= 0.85
		seen.append("turn %d: x %.3f..%.3f, y %.3f..%.3f" % [view.turns, lo.x, hi.x, lo.y, hi.y])
	frame.queue_free()
	await tree.process_frame
	check.call("the realm at home fills the frame between the header and the bottom keys, its rock and falls with "
			+ "nothing cut, at each quarter turn (3D1-SC1-screen, realm_home's Q11)", ok, "; ".join(seen))
