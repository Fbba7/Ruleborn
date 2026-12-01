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
##
## The crew lands, Pip walks to tile (6, 7) and on toward the first guard
## (PLAN), the rest stay. HOUR, ZOOM, TEXT and CONTRAST as screen_heist.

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
	App.services.store.dispatch(&"heist_started", {"island": WorldTests.island(), "testing": true})
	var screen: HeistScreen = load("res://scenes/heist_screen.tscn").instantiate()
	frame.add_child(screen)
	await process_frame
	var view := screen.view
	view.set_sky_hour(int(OS.get_environment("HOUR")) if OS.get_environment("HOUR") != "" else 12)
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
	var world := screen.controller.world
	var seen := {}
	var n := 0
	for t in to:
		for step: Array in PLAN:
			if world.tick() == int(step[0]):
				var tile: Vector2i = step[1]
				world.give(0, HeistController.Kind.MOVE_TO, tile.x * 256 + 128, tile.y * 256 + 128)
		screen.controller.advance(1)
		# The view follows each tick, so the landing's drop from the whole
		# realm is over and the camera stands at ZOOM, as the player sees it.
		view._process(1.0 / 30.0)
		var keep := ""
		var guards := world.guards()
		if clip:
			if world.tick() >= from and (world.tick() - from) % every == 0:
				view.selected_guard = guard
				keep = "clip-%03d" % n
				n += 1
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
		print("%s tick %d guard %d %s %s" % [keep, world.tick(), view.shown_guard(), g.get("state", ""),
			g.get("suspicion", "")])
		if not clip and seen.size() == StealthAnchors.STATES.size():
			break
	print("wrote")
	quit()

