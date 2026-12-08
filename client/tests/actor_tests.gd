class_name ActorTests
extends RefCounted
## The characters in the heist's scene (3D1-AC1-actors, phase1-tasks.md task 7):
## a crew member wears a scarf in its role's colour, so it is told from a guard
## by its accent; under an actor's rig a model takes the scene's paint (its
## kind's own colour, not washed pale by the far lifts); and figures that share
## a tile are drawn a little apart, sideways on the screen, so neither hides the
## other's head (the mask's Q4), while the rules' positions stay as they are.

const SCOUT := Color("#F2B43C")

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	await _crew_kit()
	await _scene_look()
	await _scene_scope()
	await _halo()
	_spread_helper()
	await _spread_in_scene()
	_sneak_clip()


# A model under a world-view actor's "Rig", the way world_view.gd's `_actor` holds it.
func _actor(host: Node3D, kind: StringName, at: Vector3, guard := false) -> CreatureModel:
	var root := Node3D.new()
	root.position = at
	host.add_child(root)
	var rig := Node3D.new()
	rig.name = "Rig"
	root.add_child(rig)
	var c := CreatureModel.make(kind)
	if guard:
		c.set_guard(true)
	c.name = "Figure"
	rig.add_child(c)
	return c


func _crew_kit() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var side := SCOUT.lightened(0.35)
	var crew := _actor(host, &"featherkin", Vector3(1.5, 0, 1.5))
	crew.set_night(false, side)
	await tree.process_frame
	var kit := crew.get_node_or_null("crew_kit")
	var coloured := kit != null and (kit.get_meta("colour", Color.BLACK) as Color).is_equal_approx(SCOUT)
	# M113: the scarf is part of the body's own mesh, skinned to the chest bone
	# alone, so it costs no draw of its own (a mesh of its own was one more draw
	# per crew member) and the body's ink outline edges it.
	var merged: Dictionary = kit.get_meta("merged", {}) if kit != null else {}
	var body := crew.body
	var arrays := body.mesh.surface_get_arrays(0)
	var skin := body.skin
	var chest_bone := crew.skeleton().find_bone(str(crew.info["sockets"].filter(
			func(d: Dictionary) -> bool: return str(d.get("name", "")) == "chest")[0].get("bone", "")))
	var joint := int(merged.get("joint", -1))
	var from := int(merged.get("from", 0))
	var count := int(merged.get("count", 0))
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / maxi(1, verts.size())
	var rigid := joint >= 0 and count > 0 and from + count == verts.size() \
		and (skin.get_bind_bone(joint) == chest_bone or crew.skeleton().find_bone(skin.get_bind_name(joint)) == chest_bone)
	var span := AABB()
	for k in range(from, from + count):
		rigid = rigid and bones[k * per] == joint and is_equal_approx(weights[k * per], 1.0)
		var b := skin.get_bind_pose(joint) * verts[k]
		span = AABB(b, Vector3.ZERO) if k == from else span.expand(b)
	var bare := _actor(host, &"featherkin", Vector3(3.0, 0, 3.0))
	await tree.process_frame
	var bare_verts: int = (bare.body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var draws := crew.find_children("*", "MeshInstance3D", true, false).size()
	var bare_draws := bare.find_children("*", "MeshInstance3D", true, false).size()
	check.call("actors: a crew member wears a scarf in its role's colour, on its own chest bone, in the body's own "
		+ "mesh: no draw of its own (the accent, line 6; M113's budget)",
		coloured and rigid and draws == bare_draws and count == verts.size() - bare_verts
		and body.mesh.get_surface_count() == bare.body.mesh.get_surface_count(),
		"kit %s, joint %d (chest %d), %d verts from %d of %d (bare %d), rigid %s, meshes %d against %d" % [kit != null,
		joint, chest_bone, count, from, verts.size(), bare_verts, rigid, draws, bare_draws])
	# Round 4: from the heist's high camera the chest band hides under the head,
	# so the scarf spreads into a collar over the shoulders, wider than the
	# chest, that the camera sees from above whichever way the figure faces.
	var rad := float(crew.info.get("chest_radius", 0.0)) * 1.12
	var wide := rad > 0.0 and span.size.x >= rad * 2.8 and span.size.z >= rad * 2.8
	check.call("actors: the scarf spreads into a collar wider than the chest, seen from the heist's high camera",
		wide, "span %s, chest %.2f" % [span, rad])
	# M122 (rule 6): the scarf costs no triangles in the body, ink or shadow
	# passes. The body's triangles the scarf's tube hides (the neck and chest
	# inside it) are not drawn, so the merged body draws no more indices than
	# the bare one; every vertex is kept, so the weld's ranges stand.
	var tris: int = (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	var bare_tris: int = (bare.body.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	check.call("actors: the scarf costs no triangles: the body's triangles inside its tube are not drawn (M122, "
		+ "rule 6)", tris <= bare_tris and int(merged.get("culled", 0)) > 0,
		"%d triangles against the bare body's %d (%d culled)" % [tris, bare_tris, int(merged.get("culled", 0))])
	# M122 (Q3): the scarf is the role's colour throughout, with no shade down
	# to the ground's gray along its lower edge.
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var low := INF
	for k in range(from, from + count):
		low = minf(low, _luma(cols[k].linear_to_srgb()))
	check.call("actors: the scarf is the role's colour throughout, not shaded down to the ground's gray (Q3)",
		count > 0 and low >= _luma(SCOUT) - 0.01, "darkest %.2f against the role's %.2f" % [low, _luma(SCOUT)])
	crew.set_night(true, side)
	await tree.process_frame
	var once := crew.find_children("crew_kit", "", false, false).size() == 1 \
		and (crew.body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == verts.size()
	var guard := _actor(host, &"glassgolem", Vector3(4.5, 0, 1.5), true)
	guard.set_night(false, side)
	await tree.process_frame
	var guard_bare := guard.get_node_or_null("crew_kit") == null
	crew.set_guard(true)
	await tree.process_frame
	var dropped := crew.get_node_or_null("crew_kit") == null \
		and (crew.body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == bare_verts
	check.call("actors: the scarf is made once, a guard never wears it, and turning guard takes it off",
		once and guard_bare and dropped, "once %s, guard bare %s, dropped %s" % [once, guard_bare, dropped])
	host.queue_free()
	await tree.process_frame


func _scene_look() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var loose := CreatureModel.make(&"featherkin")
	host.add_child(loose)
	var crew := _actor(host, &"featherkin", Vector3(1.5, 0, 1.5))
	var dark := _actor(host, &"emberling", Vector3(3.5, 0, 1.5))
	await tree.process_frame
	var m := crew.material()
	var tint: Vector3 = m.get_shader_parameter("paint_tint")
	var kept := is_equal_approx(float(loose.material().get_shader_parameter("tone")), 0.15) \
		and (loose.material().get_shader_parameter("paint_tint") as Vector3).is_equal_approx(Vector3(0.94, 1.03, 1.12))
	check.call("actors: under an actor's rig a kind keeps its paint's colour (no lift toward white, a warm gold "
		+ "featherkin), and elsewhere its portrait look is kept", crew.in_scene and not loose.in_scene and kept
		and float(m.get_shader_parameter("tone")) < 0.05 and tint.x > tint.z,
		"tone %s, tint %s, kept %s" % [m.get_shader_parameter("tone"), tint, kept])
	var floor_default := _default(&"far_floor")
	var ember_floor := float(dark.material().get_shader_parameter("far_floor"))
	check.call("actors: small on screen a dark kind stays dark (a lower far floor), so its three tones hold",
		ember_floor < floor_default - 0.15, "far_floor %.2f against %.2f" % [ember_floor, floor_default])
	# Round 2: a light kind keeps the far lifts (at least the shader's own), so it
	# stands off the ground at 40 px (the mask's Q3); a guard is lifted more than
	# the crew, and a dark kind is drawn darker than a light one.
	var guard := _actor(host, &"glassgolem", Vector3(5.5, 0, 1.5), true)
	await tree.process_frame
	var far_default := _default(&"far_value")
	var crew_far := float(m.get_shader_parameter("far_value"))
	var lifted := crew_far >= far_default and float(m.get_shader_parameter("far_floor")) >= floor_default \
		and float(guard.material().get_shader_parameter("far_value")) > crew_far
	var ember_exp := float(dark.material().get_shader_parameter("exposure"))
	check.call("actors: in the scene a light kind keeps the far lifts and the guards' kind (the glass golem) is "
		+ "lifted more than the crew, while a dark kind is exposed lower (the mask's Q3 at 40 px)",
		lifted and ember_exp < float(m.get_shader_parameter("exposure")),
		"crew far %.2f (default %.2f), guard far %s, exposure %.2f against %s" % [crew_far, far_default,
			guard.material().get_shader_parameter("far_value"), ember_exp, m.get_shader_parameter("exposure")])
	# Round 3: at 40 px no part of a figure sits on the ground's mid gray (the
	# mask's Q3 under 5%): a light kind's shaded side is held well up, a dark
	# kind is drawn darker still, and a guard's sash sits under a gold trim, off
	# the grass's value and off the vault's red carpet (round 5; since round 20 a
	# saturated magenta, its hue well off the carpet's, checked below).
	# Round 18: the shade is held higher still (0.8), so a light kind's shaded
	# side clears the carpet's and the grass's value. Round 19: the Emberling's
	# glass is solid, so its flames' rim does not let the ground through, and a
	# light kind is a step brighter, its paint's mid tones above the ground (Q3).
	var held := float(m.get_shader_parameter("far_floor")) >= 0.8 and ember_exp <= 0.5 \
		and float(CreatureModel.SCENE_GLASS[&"emberling"]) >= 0.99 \
		and float(m.get_shader_parameter("exposure")) >= 1.1
	# M122: the sash stays a saturated accent (a near-black one lost the guard's
	# mark); it moves off the carpet's red-orange (hue about 20 degrees) by hue,
	# not by saturation. Round 20: the heist draws it at about half its value,
	# and round 19's magenta (luma 0.34) came out at 43 to 50 on a carpet of 57
	# to 107, so its value sits a step lower (luma 0.22 to 0.27): it clears the
	# carpet by more than the gray band and stays above near black.
	var sash := CreatureGear.HEIST_SASH
	var off_carpet := absf(wrapf(sash.h * 360.0 - 20.0, -180.0, 180.0))
	var sash_luma := _luma(sash)
	check.call("actors: no part of a figure sits on the ground's mid gray at 40 px: a light kind's shade held up, "
		+ "a dark kind darker, a guard's sash saturated, off the carpet's hue and below its value, under its gold "
		+ "trim (the mask's Q3)",
		held and sash.s >= 0.75 and sash.v >= 0.6 and off_carpet >= 40.0 and _luma(CreatureGear.SASH_TRIM) > 0.6 \
			and sash_luma >= 0.22 and sash_luma <= 0.27,
		"far_floor %s, ember exposure %.2f, sash s %.2f v %.2f luma %.3f, %.0f degrees off the carpet" % [
			m.get_shader_parameter("far_floor"), ember_exp, sash.s, sash.v, sash_luma, off_carpet])
	host.queue_free()
	await tree.process_frame


# The heist's look stays the heist's (round 15's review). Off the rig (the
# scout's and the hero's stages, the portraits) a figure keeps main's pure ink
# and a guard main's red sash, crimson ink and far lift; under the rig they take
# D29's tinted rim and the guard its heist sash. A kind with a glass floor gets
# it whichever comes first, the scarf or the rig, and a figure taken off the
# rig goes back to its portrait look, its scarf kept.
func _scene_scope() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var loose := CreatureModel.make(&"featherkin")
	host.add_child(loose)
	var loose_guard := CreatureModel.make(&"glassgolem")
	loose_guard.set_guard(true)
	host.add_child(loose_guard)
	var crew := _actor(host, &"featherkin", Vector3(1.5, 0, 1.5))
	var guard := _actor(host, &"glassgolem", Vector3(3.5, 0, 1.5), true)
	await tree.process_frame
	var portrait: bool = _ink_of(loose) is Color and (_ink_of(loose) as Color).is_equal_approx(CreatureGear.INK) \
		and _ink_of(loose_guard) is Color and (_ink_of(loose_guard) as Color).is_equal_approx(Color("#4A0A14")) \
		and _has_colour(loose_guard, CreatureGear.SASH) and _gear_far(loose_guard) == null
	var scene: bool = _ink_of(crew).a < 1.0 and _ink_of(guard).a < 1.0 and _has_colour(guard, CreatureGear.HEIST_SASH) \
		and not _has_colour(guard, CreatureGear.SASH) and is_equal_approx(float(_gear_far(guard)), 0.0)
	check.call("actors: off the rig a figure keeps main's pure ink and a guard main's red sash and far lift; under "
		+ "the rig the tinted rim (D29) and the heist sash", portrait and scene,
		"loose ink %s, loose guard ink %s, red sash %s, far %s; crew ink %s, guard ink %s, heist sash %s, far %s" % [
			_ink_of(loose), _ink_of(loose_guard), _has_colour(loose_guard, CreatureGear.SASH), _gear_far(loose_guard),
			_ink_of(crew), _ink_of(guard), _has_colour(guard, CreatureGear.HEIST_SASH), _gear_far(guard)])
	# The scarf first, then the rig: the glass floor still comes on, the scarf kept.
	var ember := CreatureModel.make(&"emberling")
	ember.set_night(false, SCOUT.lightened(0.35))
	var root := Node3D.new()
	host.add_child(root)
	var rig := Node3D.new()
	rig.name = "Rig"
	root.add_child(rig)
	rig.add_child(ember)
	await tree.process_frame
	var floor_a := float(CreatureModel.SCENE_GLASS[&"emberling"])
	var floored := _glass_alpha(ember) >= floor_a - 0.01 and _scarfed(ember)
	rig.remove_child(ember)
	host.add_child(ember)
	await tree.process_frame
	var back: bool = not ember.in_scene and _glass_alpha(ember) < floor_a - 0.01 and _scarfed(ember) \
		and is_equal_approx(_ink_of(ember).a, 1.0)
	check.call("actors: a glass kind takes its floor whether the scarf or the rig comes first, and off the rig it "
		+ "goes back to its portrait look with its scarf", floored and back,
		"floored %s (alpha %.2f), back %s (alpha %.2f, in scene %s)" % [floored, _glass_alpha(ember), back,
			_glass_alpha(ember), ember.in_scene])
	# A guard taken off the rig goes back to main's red sash, crimson ink and far lift.
	guard.get_parent().remove_child(guard)
	host.add_child(guard)
	await tree.process_frame
	var guard_back: bool = not guard.in_scene and _ink_of(guard) is Color \
		and (_ink_of(guard) as Color).is_equal_approx(Color("#4A0A14")) and _has_colour(guard, CreatureGear.SASH) \
		and not _has_colour(guard, CreatureGear.HEIST_SASH) and _gear_far(guard) == null
	check.call("actors: a guard taken off the rig goes back to main's red sash, crimson ink and far lift", guard_back,
		"in scene %s, ink %s, red sash %s, heist sash %s, far %s" % [guard.in_scene, _ink_of(guard),
			_has_colour(guard, CreatureGear.SASH), _has_colour(guard, CreatureGear.HEIST_SASH), _gear_far(guard)])
	host.queue_free()
	await tree.process_frame


# Round 18 (M122's Q3): a guard's lantern halo is a disc no wider than its
# light. A square quad's clear corners and faint rim showed the ground and
# counted as the guard (the mask draws a figure's every surface), about half of
# the guard's lost pixels; the glow's look inside the disc is kept. Round 19:
# the disc ends where the glow still lifts the ground clear of the figure's
# gray band, so its rim no longer reads as lost (about two lantern radii).
func _halo() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var guard := _actor(host, &"glassgolem", Vector3(1.5, 0, 1.5), true)
	await tree.process_frame
	var halo := guard.find_child("Halo", true, false) as MeshInstance3D
	var corners := -1.0
	var edge := 99.0
	var reach := 0.0
	if halo != null and halo.mesh != null:
		var verts: PackedVector3Array = halo.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var uvs: PackedVector2Array = halo.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
		corners = 0.0
		for k: int in uvs.size():
			var r := (uvs[k] - Vector2(0.5, 0.5)).length() * 2.0
			corners = maxf(corners, r)
			if r > 0.01:
				edge = minf(edge, r)
			reach = maxf(reach, Vector2(verts[k].x, verts[k].y).length())
	var lr := 0.085 * guard.height() / CreatureGear._scale(guard)
	check.call("actors: a guard's lantern halo is a disc no wider than its light, not a square with clear corners "
		+ "(the mask's Q3)", halo != null and corners <= 0.84 and edge >= 0.8 and reach <= lr * 2.2,
		"halo %s, outer uv radius %.2f, inner rim %.2f, reach %.3f against %.3f" % [halo != null, corners, edge,
			reach, lr * 2.2])
	host.queue_free()
	await tree.process_frame


# The outline's ink as set on the figure, or null when it was never set (the
# shader's default would then hide a figure whose ink was never chosen).
func _ink_of(c: CreatureModel) -> Variant:
	var outline: ShaderMaterial = c.get("_outline")
	return outline.get_shader_parameter("ink") if outline != null else null


func _gear_mesh(c: CreatureModel) -> MeshInstance3D:
	return c.find_child("guard_gear", true, false) as MeshInstance3D


func _gear_far(c: CreatureModel) -> Variant:
	var gear := _gear_mesh(c)
	return (gear.material_override as ShaderMaterial).get_shader_parameter("far_value") if gear != null else -1.0


func _has_colour(c: CreatureModel, want: Color) -> bool:
	var gear := _gear_mesh(c)
	if gear == null:
		return false
	# The gear's vertex colours are stored linear (CreatureGear._vertex).
	var w := want.srgb_to_linear()
	var cols: PackedColorArray = gear.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	for col in cols:
		if absf(col.r - w.r) < 0.01 and absf(col.g - w.g) < 0.01 and absf(col.b - w.b) < 0.01:
			return true
	return false


# The lowest vertex alpha of the body's glass surfaces (the glass shader's opacity).
func _glass_alpha(c: CreatureModel) -> float:
	var lowest := 2.0
	var mesh := c.body.mesh
	for i in mesh.get_surface_count():
		var mat := mesh.surface_get_material(i)
		if mat != null and mat.resource_name == "creature_glass":
			var arrays := mesh.surface_get_arrays(i)
			if arrays[Mesh.ARRAY_COLOR] != null:
				for col: Color in arrays[Mesh.ARRAY_COLOR]:
					lowest = minf(lowest, col.a)
	return lowest


# Whether the scarf is welded into the body's first surface.
func _scarfed(c: CreatureModel) -> bool:
	var kit := c.get_node_or_null("crew_kit")
	var merged: Dictionary = kit.get_meta("merged", {}) if kit != null else {}
	return not merged.is_empty() and c.body.mesh.surface_get_array_len(0) == int(merged.from) + int(merged.count)


func _luma(c: Color) -> float:
	return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b


# A uniform's default as the shared include writes it (the rendering server
# gives none for an include's uniform headless; a missing one fails loudly).
func _default(uniform: StringName) -> float:
	var src := FileAccess.get_file_as_string("res://world/creature_look.gdshaderinc")
	var re := RegEx.create_from_string("uniform float %s\\b[^=;]*=\\s*([0-9.]+)" % uniform)
	var hit := re.search(src)
	check.call("actors: the shader's default for %s is read" % uniform, hit != null)
	return float(hit.get_string(1)) if hit != null else NAN


func _spread_helper() -> void:
	var a := Vector3(3.5, 0, 10.5)
	var out: Array = ActorBuilder.spread([a, a, Vector3(9.5, 0, 2.5)], Vector3.RIGHT)
	var gap := ((a + out[1]) - (a + out[0])) as Vector3
	# M122 (Q4): two on one tile stand far enough apart that the guard's eye
	# ring (the HUD's, over its head) clears the crew member's head at play.
	var ok := out.size() == 3 and gap.x >= 0.8 and absf(gap.z) < 0.001 \
		and absf(gap.y) < 0.001 and (out[2] as Vector3).is_zero_approx()
	check.call("actors: two figures on one tile are drawn apart along the screen's sideways axis; a figure "
		+ "alone is not moved", ok, "offsets %s" % [out])
	var diag := Vector3(1, 0, -1).normalized()
	var o2: Array = ActorBuilder.spread([a, a + diag * 0.2], diag)
	var capped := (o2[0] as Vector3).length() <= ActorBuilder.SPREAD_PUSH + 0.001 \
		and (o2[1] - o2[0] as Vector3).dot(diag) > 0.0
	var same: Array = ActorBuilder.spread([a, a + diag * 0.2], diag)
	check.call("actors: the spread keeps their order on screen, is capped and is the same every run",
		capped and same == o2, "offsets %s" % [o2])


func _spread_in_scene() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var at := Vector3(3.5, 0, 10.5)
	var crew := _actor(host, &"emberling", at)
	var guard := _actor(host, &"glassgolem", at, true)
	var alone := _actor(host, &"tidewalker", Vector3(9.5, 0, 2.5))
	await tree.process_frame
	await tree.process_frame
	var apart := crew.global_position.distance_to(guard.global_position)
	var roots_kept := (crew.get_parent().get_parent() as Node3D).position.is_equal_approx(at) \
		and (guard.get_parent().get_parent() as Node3D).position.is_equal_approx(at)
	check.call("actors: in the scene, a crew member and a guard on one tile stand apart on screen while the rules' "
		+ "places are kept; a figure alone stays on its place", apart >= 0.8
		and roots_kept and alone.position.is_zero_approx(), "apart %.2f, alone %s" % [apart, alone.position])
	host.queue_free()
	await tree.process_frame


# The slice's cast sneaks (L6): a clip of its own, slower than the walk, low on
# its legs and leaning in, so a sneaking figure is told from a walking or a
# running one at a glance.
func _sneak_clip() -> void:
	var bad: PackedStringArray = []
	for kind: StringName in Cast.KIND.values():
		var c := CreatureModel.make(kind)
		var p := c.player()
		if not c.clip_names().has("sneak"):
			bad.append("%s: no sneak" % kind)
			c.free()
			continue
		var sneak := p.get_animation(&"sneak")
		var walk := p.get_animation(&"walk")
		var bones := String(c.skeleton().get_parent().name) + "/Skeleton3D:"
		var squat := sneak.find_track(NodePath(bones + "rig"), Animation.TYPE_SCALE_3D)
		var low := squat >= 0 and (sneak.track_get_key_value(squat, 0) as Vector3).y < 0.9
		var lean_s := sneak.find_track(NodePath(bones + "lean"), Animation.TYPE_ROTATION_3D)
		var lean_w := walk.find_track(NodePath(bones + "lean"), Animation.TYPE_ROTATION_3D)
		var leans := lean_s >= 0 and lean_w >= 0 and (sneak.track_get_key_value(lean_s, 0) as Quaternion).get_euler().x \
			> (walk.track_get_key_value(lean_w, 0) as Quaternion).get_euler().x + 0.15
		var paced := sneak.length > walk.length and walk.length > p.get_animation(&"run").length \
			and sneak.loop_mode == Animation.LOOP_LINEAR and sneak != walk
		if not (low and leans and paced):
			bad.append("%s: low %s, leans %s, paced %s" % [kind, low, leans, paced])
		c.free()
	check.call("actors: each of the slice's cast has a sneak clip, slower than its walk, low on its legs and "
		+ "leaning in, told from the walk and the run (L6)", bad.is_empty(), ", ".join(bad))
	# The heist plays "sneak" for a crouching actor (FxMotion.model_clip); a
	# model without one walks, it does not stand still.
	var bare := CreatureModel.make(&"featherkin")
	var lib := bare.player().get_animation_library(&"")
	var kept: Animation = null
	if lib != null and lib.has_animation(&"sneak"):
		# The library is the kind's, shared by its models: put the clip back after.
		kept = lib.get_animation(&"sneak")
		lib.remove_animation(&"sneak")
	bare.play(&"sneak")
	var walks := bare.clip == &"walk"
	if kept != null:
		lib.add_animation(&"sneak", kept)
	bare.free()
	check.call("actors: a crouching actor plays the sneak, and a model without one walks rather than stands",
		FxMotion.model_clip(false, true, "Crouch", false, false) == "sneak" and walks,
		"crouch %s, bare plays %s" % [FxMotion.model_clip(false, true, "Crouch", false, false), walks])
