extends SceneTree
## One world model drawn in plain gray, with no paint, so its form is judged
## alone (the scoring sheet's lines 5 and 7). Run by gray_shot.sh:
## GLB is the model's file, SHOT the png, VIEW "close" (front, 4.6 units
## across) or "low" (turned 25 degrees, low pitch, 3.4 units across), AIM_Y
## the height the camera looks at, SHOW the node drawn ("Shut" or "Open"),
## YAW the low view's turn in degrees (25 by default; 0 is the door).
func _initialize() -> void:
	_shoot()


func _shoot() -> void:
	var w := int(OS.get_environment("W")) if OS.get_environment("W") != "" else 900
	var h := int(OS.get_environment("H")) if OS.get_environment("H") != "" else 900
	root.size = Vector2i(w, h)
	var vp := SubViewport.new()
	vp.size = Vector2i(w, h)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var world := Node3D.new()
	vp.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.62, 0.62)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.62)
	env.environment.ambient_light_energy = 0.35
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	world.add_child(sun)
	sun.look_at_from_position(Vector3(-4, 6, 2.5), Vector3.ZERO)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(OS.get_environment("GLB"), state) != OK:
		push_error("cannot read " + OS.get_environment("GLB"))
		quit(1)
		return
	var model := doc.generate_scene(state)
	world.add_child(model)
	var show := OS.get_environment("SHOW") if OS.get_environment("SHOW") != "" else "Shut"
	for n in model.find_children("*", "MeshInstance3D", true, false):
		(n as Node3D).visible = n.name == show
	var gray := StandardMaterial3D.new()
	gray.albedo_color = Color(0.55, 0.55, 0.55)
	gray.roughness = 0.9
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = gray
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(12, 12)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.62, 0.62, 0.62)
	ground.material_override = gm
	world.add_child(ground)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	world.add_child(cam)
	var view := OS.get_environment("VIEW") if OS.get_environment("VIEW") != "" else "close"
	var aim_y := float(OS.get_environment("AIM_Y")) if OS.get_environment("AIM_Y") != "" else 1.0
	var aim := Vector3(0, aim_y, 0)
	if view == "low":
		cam.size = 3.4
		var yaw := deg_to_rad(float(OS.get_environment("YAW")) if OS.get_environment("YAW") != "" else 25.0)
		var pitch := deg_to_rad(12.0)
		cam.look_at_from_position(aim + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * 20.0, aim)
	else:
		cam.size = 4.6
		var pitch := deg_to_rad(35.0)
		cam.look_at_from_position(aim + Vector3(0, sin(pitch), cos(pitch)) * 20.0, aim)
	for i in 6:
		await process_frame
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT"))
	print("saved")
	quit()
