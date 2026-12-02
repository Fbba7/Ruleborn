extends SceneTree
## The order preview's proof stills (3D3-SM1-orders, Q8), from the heist
## screen as a player holds the ground: the crew lands on WorldTests' island,
## 30 ticks run (as StealthOrdersTests.landed()), crew member 0 is chosen,
## takes gait GAIT (0 walk, 1 crouch, 2 run; default walk) by the order a
## player gives, and the ground is held. Run through tools/render/shoot.sh
## with OUT a directory:
##
##   AIM="x,y"        one still of the preview at tile (x, y): OUT/aim-x-y.png
##   MENU=0           the gait menu hidden in the stills, so the marks under
##                    it show (by default it stays, as the player sees it)
##   DRAG="x,y;x,y"   the held finger dragged through those tiles, one still
##                    each: OUT/drag-<n>.png
##
## HOUR, ZOOM, TEXT and CONTRAST as screen_heist. Each still prints what the
## preview read: the path's length, safe or seen, by whom, and who hears.


func _initialize() -> void:
	_go()


func _env(key: String, fallback: String) -> String:
	return OS.get_environment(key) if OS.get_environment(key) != "" else fallback


func _go() -> void:
	WorldView.heist_perspective = true
	var frame := SubViewport.new()
	frame.size = Vector2i(1080, 2340)
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	App.services = Fixtures.answered(Services.build(frame, "", null, "user://outbox-shot.json"))
	UI.root_theme()
	Settings.high_contrast = OS.get_environment("CONTRAST") != ""
	Settings.text_scale = int(_env("TEXT", "100"))
	Settings.apply()
	App.services.store.dispatch(&"heist_started", {"island": WorldTests.island(), "testing": true})
	var screen: HeistScreen = load("res://scenes/heist_screen.tscn").instantiate()
	frame.add_child(screen)
	await process_frame
	var view := screen.view
	view.set_sky_hour(int(_env("HOUR", "12")))
	screen.controller.land_here()
	view.set_zoom(int(_env("ZOOM", "1")))
	screen.set_process(false)
	var world := screen.controller.world
	var gait := int(_env("GAIT", "0"))
	for t in 30:
		if t == 1 and gait != 0:
			world.give(0, HeistController.Kind.GAIT, gait, 0)
		screen.controller.advance(1)
		view._process(1.0 / 30.0)
	# The landing's drop from the whole realm is a tween in real time: end it,
	# so the camera stands at ZOOM, as the player sees it while aiming.
	if view._intro != null:
		view._intro.kill()
	view._zoom_f = float(int(_env("ZOOM", "1")))
	for i in 30:
		view._process(1.0 / 30.0)
	screen.controller.selected = 0
	screen._refresh()
	var out := OS.get_environment("OUT")
	var tiles: Array[Vector2i] = []
	var drag := OS.get_environment("DRAG") != ""
	for part in _env("DRAG", _env("AIM", "6,7")).split(";"):
		var xy := part.split(",")
		tiles.append(Vector2i(int(xy[0]), int(xy[1])))
	var p := StealthPreview.of(view)
	for k in tiles.size():
		var at := view.screen_at(tiles[k])
		if k == 0:
			view.held.emit(at)
		else:
			view.aimed.emit(at)
		# MENU="" keeps the gait menu in the still, as the player sees it;
		# MENU=0 hides it, so the marks under it show.
		if OS.get_environment("MENU") == "0" and screen.gait_menu != null:
			screen.gait_menu.modulate.a = 0.0
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var name := "drag-%02d" % k if drag else "aim-%d-%d" % [tiles[k].x, tiles[k].y]
		frame.get_texture().get_image().save_png(out.path_join(name + ".png"))
		var l := p.last
		print("%s tile %s gait %s path %d none %s crossing %d safe %s sure %s seen_at %s by %s heard_by %s noise %d" % [
			name, l.get("tile"), l.get("gait"), (l.get("path", []) as Array).size(), l.get("none"),
			(l.get("crossing", []) as Array).size(), l.get("safe"), l.get("sure"), l.get("seen_at", "-"),
			l.get("seen_by", "-"), l.get("heard_by", []), (l.get("noise", []) as Array).size()])
	print("wrote")
	quit()
