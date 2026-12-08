extends SceneTree
## The stealth proof stills (3D3-SM1-stealth, Q7), from a real rehearsal on
## WorldTests' island: nothing is staged, every state is one the simulation
## reached. Run through tools/render/shoot.sh with OUT a directory:
##
##   states   (default) the first tick each of the six states shows on a
##            guard, that guard chosen so its zones are drawn:
##            OUT/state-<Name>.png
##   clip     CLIP=1: one frame each EVERY ticks from FROM to TO, for the
##            Unaware to Alerted and back clip: OUT/clip-<n>.png
##   see      SEE="x,y": the first tick a guard on its feet sees tile (x, y),
##            that guard shown, for the zones across a height change (the
##            latter with RAISED=1) or on flat ground: OUT/see-<x>-<y>.png
##
## BELL=1 stands a bell post on the first free tile beside the landing, lands
## the crew there and walks Pip onto it at tick BELL_AT (default 60), before
## the clock's first rise: the step rings at the bell, for the alarm's placed
## ping (3D3-SM1-finish, send-back M108). Use it with CLIP.
##
## Each change of a crew member's standing is printed ("crew <i> <standing>
## tick <t>"), to find a capture's tick for a clip.
##
## RAISED=1 lifts the first guard's post onto raised ground with stairs, so its
## zones run from the height down onto the flat: on WorldTests' island no
## guard ever sees the raised ground at (9, 9).
##
## The crew lands, Pip walks to tile (6, 7) and on toward the first guard
## (PLAN, or WALK), the rest stay. HOUR, ZOOM, TEXT and CONTRAST as screen_heist.

## Pip's walk: (tick, tile). Tile (6, 7) brings a guard from Suspicious to
## Alerted; the rest of the heist plays on until the guards stand down.
const PLAN := [[30, Vector2i(6, 7)], [200, Vector2i(2, 10)]]
## How long the states run looks, in ticks.
const LONG := 1800


func _initialize() -> void:
	_go()


func _go() -> void:
	WorldView.heist_perspective = true
	var frame := SubViewport.new()
	frame.size = Vector2i(1080, 2340)
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	App.services = Fixtures.answered(Services.build(frame, "", null, "user://outbox-shot.json"))
	UI.root_theme()
	Settings.high_contrast = OS.get_environment("CONTRAST") != ""
	Settings.text_scale = int(OS.get_environment("TEXT")) if OS.get_environment("TEXT") != "" else 100
	Settings.apply()
	var island := _raised() if OS.get_environment("RAISED") != "" else WorldTests.island()
	var bell := Vector2i(-1, -1)
	var landing := Vector2i(-1, -1)
	if OS.get_environment("BELL") != "":
		var belled := _belled(island)
		island = belled[0]
		landing = belled[1]
		bell = belled[2]
	App.services.store.dispatch(&"heist_started", {"island": island, "testing": true})
	var screen: HeistScreen = load("res://scenes/heist_screen.tscn").instantiate()
	frame.add_child(screen)
	await process_frame
	var view := screen.view
	view.set_sky_hour(int(OS.get_environment("HOUR")) if OS.get_environment("HOUR") != "" else 12)
	if landing.x >= 0:
		screen.controller.land(landing)
	else:
		screen.controller.land_here()
	view.set_zoom(int(OS.get_environment("ZOOM")) if OS.get_environment("ZOOM") != "" else 1)
	screen.set_process(false)
	for i in 10:
		view._process(0.5)
	var out := OS.get_environment("OUT")
	var clip := OS.get_environment("CLIP") != ""
	var every := int(OS.get_environment("EVERY")) if OS.get_environment("EVERY") != "" else 15
	var from := int(OS.get_environment("FROM")) if OS.get_environment("FROM") != "" else 0
	var to := int(OS.get_environment("TO")) if OS.get_environment("TO") != "" else LONG
	var guard := int(OS.get_environment("GUARD")) if OS.get_environment("GUARD") != "" else -1
	# A clip runs at the real rate: the view moves one tick's time a tick and
	# not again on each frame the renderer takes to draw it.
	view.set_process(not clip)
	var see := OS.get_environment("SEE").split(",")
	var spot := Vector2i(int(see[0]), int(see[1])) if see.size() == 2 else Vector2i(-1, -1)
	var world := screen.controller.world
	# WALK="tick:x,y;tick:x,y" sends Pip another way than PLAN.
	var walk: Array = PLAN
	if OS.get_environment("WALK") != "":
		walk = []
		for part in OS.get_environment("WALK").split(";"):
			var bits := part.split(":")
			var xy := bits[1].split(",")
			walk.append([int(bits[0]), Vector2i(int(xy[0]), int(xy[1]))])
	if bell.x >= 0:
		var at := int(OS.get_environment("BELL_AT")) if OS.get_environment("BELL_AT") != "" else 60
		walk = [[at, bell]]
		print("bell at ", bell, " landing ", landing)
	var seen := {}
	var standing := {}
	var n := 0
	for t in to:
		for step: Array in walk:
			if world.tick() == int(step[0]):
				var tile: Vector2i = step[1]
				world.give(0, HeistController.Kind.MOVE_TO, tile.x * 256 + 128, tile.y * 256 + 128)
		screen.controller.advance(1)
		# The view follows each tick, so the landing's drop from the whole
		# realm is over and the camera stands at ZOOM, as the player sees it.
		view._process(1.0 / 30.0)
		var keep := ""
		var guards := world.guards()
		# Each change of a member's standing, for finding a capture's tick.
		var crew: Array = world.crew()
		for ci in crew.size():
			var now_standing := str(crew[ci].get("standing", ""))
			if standing.get(ci, "") != now_standing:
				standing[ci] = now_standing
				print("crew %d %s tick %d" % [ci, now_standing, world.tick()])
		if clip:
			if world.tick() >= from and (world.tick() - from) % every == 0:
				view.selected_guard = guard
				keep = "clip-%03d" % n
				n += 1
		elif spot.x >= 0:
			var at := spot.y * view._size.x + spot.x
			for gi in guards.size():
				var z := world.zones(gi)
				if not guards[gi]["down"] and at < z.size() and z[at] & 3 != 0:
					view.selected_guard = gi
					keep = "see-%d-%d" % [spot.x, spot.y]
					break
		else:
			for gi in guards.size():
				var state := str(guards[gi]["state"])
				if not guards[gi]["down"] and not seen.has(state):
					seen[state] = world.tick()
					view.selected_guard = gi
					keep = "state-" + state
					break
		if keep == "":
			continue
		screen._refresh()
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		frame.get_texture().get_image().save_png(out.path_join(keep + ".png"))
		var g: Dictionary = guards[view.shown_guard()] if view.shown_guard() >= 0 else {}
		print("%s tick %d guard %d %s %s alarm %d" % [keep, world.tick(), view.shown_guard(), g.get("state", ""),
			g.get("suspicion", ""), world.alarm()])
		if spot.x >= 0 or (not clip and seen.size() == StealthAnchors.STATES.size()):
			break
	print("wrote")
	quit()


## The island with a bell post on the first free tile beside the landing a
## replay of it reaches first: [island bytes, landing, bell].
func _belled(bytes: PackedByteArray) -> Array:
	var base := RulebornReplay.new()
	base.start("7", RulebornReplay.ticks_per_second() * 90, 3, bytes)
	var reach: Array = base.reaching()
	if reach.is_empty():
		push_error("BELL: the replay reaches no landing tile")
		return [bytes, Vector2i(-1, -1), Vector2i(-1, -1)]
	var s: Vector2i = reach[0]
	var isle := RulebornIsland.new()
	isle.read(bytes)
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var t := s + d
		if t.x >= 0 and t.y >= 0 and t.x < isle.side() and t.y < isle.side() and isle.ground(t.x, t.y) == "":
			isle.set_ground(t.x, t.y, "bell_post")
			return [isle.bytes(), s, t]
	return [bytes, Vector2i(-1, -1), Vector2i(-1, -1)]


## WorldTests' island with the first guard's post on raised ground.
func _raised() -> PackedByteArray:
	var i := RulebornIsland.new()
	i.reset(3)
	var put := {"tree": [[1, 1], [9, 2]], "hedge": [[4, 3], [5, 3]], "rock_pillar": [[8, 8]],
		"tall_grass": [[2, 8], [3, 8]], "pond": [[10, 6]], "fog_bank": [[7, 1]],
		"raised_ground": [[5, 4], [6, 4], [7, 4], [6, 3]], "fence": [[3, 1]], "lantern_post": [[5, 9]],
		"lava_crack": [[6, 11]], "stairs": [[8, 4]]}
	for id: String in put:
		for xy: Array in put[id]:
			i.set_ground(xy[0], xy[1], id)
	i.post_guard(0, 6, 4)
	i.post_guard(1, 3, 7)
	i.place_ward("static_coil", 8, 5)
	i.place_ward("lantern_glare", 2, 3)
	i.weave("bloom", 9, 4)
	i.place_building("hearth", 1, 6)
	return i.bytes()
