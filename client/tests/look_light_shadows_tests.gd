class_name LookLightShadowsTests
extends RefCounted
## The sun's shadows in the heist (world/world_look.gd, 3D1-LL1-shadows, F1):
## every building, tree and figure casts one that shows at the play camera.
## Headless, so checked from the settings and the geometry that decide it:
## split shadow maps, a shadow distance that
## reaches all the ground the camera sees, a sun that stands to the camera's
## side (behind it, each shadow hides behind its own caster), and casters
## that cast.

## How far round from the camera's back the sun must stand, seen from above.
const SIDE_DEGREES := 60.0
## And no farther: past it the sun stands beyond the scene, and each shadow
## falls over its caster's camera-facing front.
const FRONT_DEGREES := 80.0
const REALMS := ["heart", "skyfield", "crystalline", "tidehold", "emberreach", "verdant", "lanternvale"]

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, WorldTests.island())
	var view := WorldView.new()
	view.size = Vector2(540, 1170)
	tree.root.add_child(view)
	view.show_replay(replay)
	await tree.process_frame
	# The patches draw on their first look (their _process): look now, so the
	# checks below do not hang on which frame that falls in.
	var patches := view.statics.get_node_or_null("Patches")
	if patches != null and patches.has_method("follow"):
		patches.call("follow")
	_mode(view)
	_reach(view)
	_side(view)
	_casters(view)
	_depth()
	_dusk()
	_halo()
	_night()
	_fill(view)
	_fill_owner()
	_drift()
	_patches(view)
	_vault_shape(view)
	_strip_fade(view)
	_ground_reading()
	_tufts_and_bushes()
	_ink(view)
	_soft()
	_cards(view)
	_bare_cards()
	_undersides()
	view.queue_free()
	await tree.process_frame
	await _follow()


## Over the long reach the heist needs, one orthogonal map grows too coarse
## for a figure's shadow; the split modes keep the near shadows sharp.
func _mode(view: WorldView) -> void:
	var mode := view.sun.directional_shadow_mode
	check.call("the sun casts split shadows, sharp near the camera over the long reach (not one orthogonal map)",
		view.sun.shadow_enabled and mode != DirectionalLight3D.SHADOW_ORTHOGONAL, "mode %d" % mode)


## The shadow distance is measured from the camera, so it must reach the
## farthest ground in the frame at every heist zoom (the perspective heist
## camera stands far back: about 75 m at the play zoom).
func _reach(view: WorldView) -> void:
	view.heist = true
	view.follow = [0]
	var far := 0.0
	for zoom: int in [0, 1, 2]:
		view.set_zoom(zoom)
		view._aimed = false
		view._frame_camera()
		far = maxf(far, _farthest_ground(view.camera))
	view.follow = []
	view.set_zoom(1)
	# Shadows fade out over the last part of their distance.
	var reach := view.sun.directional_shadow_max_distance * view.sun.directional_shadow_fade_start
	check.call("the sun's shadows reach the farthest ground the heist camera shows at every zoom, before they fade",
		far > 0.0 and far <= reach, "farthest %.1f m, shadows full to %.1f m" % [far, reach])


## The farthest point of the ground (y = 0) that the frame's corners and
## edge middles look at, from the camera.
func _farthest_ground(camera: Camera3D) -> float:
	var rect := camera.get_viewport().get_visible_rect()
	var far := 0.0
	for fx: float in [0.0, 0.5, 1.0]:
		for fy: float in [0.0, 0.5, 1.0]:
			var p := rect.position + rect.size * Vector2(fx, fy)
			var from := camera.project_ray_origin(p)
			var dir := camera.project_ray_normal(p)
			if dir.y >= -0.01:
				return INF
			var t := -from.y / dir.y
			far = maxf(far, (from + dir * t).distance_to(camera.global_position))
	return far


## Seen from above, the sun stands well to the side of the default camera's
## back in every realm at every hour, so a caster's shadow falls beside it.
func _side(view: WorldView) -> void:
	var look := view.look
	var keep := [look.realm, look.hour]
	var back := Vector2(sin(deg_to_rad(45.0)), cos(deg_to_rad(45.0)))
	var worst := 180.0
	var where := ""
	var farthest := 0.0
	var far_where := ""
	for realm: String in REALMS:
		look.realm = realm
		for hour in 24:
			look.set_hour(hour)
			# The direction toward the sun: the light shines along -Z.
			var toward := view.sun.global_transform.basis.z
			var flat := Vector2(toward.x, toward.z)
			if flat.length() < 0.05:
				continue
			var angle := rad_to_deg(absf(back.angle_to(flat)))
			if angle < worst:
				worst = angle
				where = "%s at %d" % [realm, hour]
			if angle > farthest:
				farthest = angle
				far_where = "%s at %d" % [realm, hour]
	look.realm = keep[0]
	look.set_hour(keep[1])
	check.call("the sun stands to the heist camera's side, not behind it, in every realm at every hour, so shadows "
			+ "fall beside their casters", worst >= SIDE_DEGREES,
		"nearest %.0f degrees from the camera's back (%s)" % [worst, where])
	check.call("the sun stands toward the heist camera, not beyond the scene, in every realm at every hour, so "
			+ "shadows fall away from the fronts the camera sees", farthest <= FRONT_DEGREES,
		"farthest %.0f degrees from the camera's back (%s)" % [farthest, far_where])


## Figures (the character models and the stand-ins), the Vault and the kit's
## standing pieces (its buildings and trees) cast.
func _casters(view: WorldView) -> void:
	var model := CreatureModel.make(&"archivist")
	var skins: Array[String] = []
	for mi: Node in model.find_children("*", "MeshInstance3D", true, false):
		# The blob is the figure's painted contact disc: it lies on the ground.
		if (mi as MeshInstance3D).mesh != null and mi.name != &"blob":
			skins.append("%s %d" % [mi.name, (mi as GeometryInstance3D).cast_shadow])
	var model_casts := not skins.is_empty()
	for s: String in skins:
		model_casts = model_casts and not s.ends_with(" 0")
	model.free()
	# Every figure in the heist: a character model or the stand-in, whichever
	# the view was given (`figure_maker`). Its body casts; the gear hung on it
	# (a guard's sash and lantern and the lantern's glow, CreatureGear's
	# "parts") is left out.
	var stand_in := true
	var bodies := 0
	var dark: Array[String] = []
	for root: Node in view.actors.get_children():
		var figure := root.get_node_or_null("Rig/Figure")
		if figure == null:
			continue
		bodies += 1
		var gear := _gear(figure)
		for mi: Node in figure.find_children("*", "MeshInstance3D", true, false):
			if (mi as MeshInstance3D).mesh == null or mi.name == &"blob" or gear.has(mi):
				continue
			if (mi as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				stand_in = false
				dark.append(str(figure.get_path_to(mi)))
	var vault := _vault_grounded(view)
	var standing := 0
	for mi: MeshInstance3D in view.statics.find_children("*", "MeshInstance3D", false, false):
		if mi.mesh != null and mi.mesh.get_aabb().size.y > 1.0 \
				and mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			standing += 1
	check.call("every figure and the kit's buildings and trees cast the sun's shadow, and the sculpted Vault"
		+ " lies on its painted contact with a patch thrown away from the sun (F1)",
		model_casts and bodies > 0 and stand_in and vault.begins_with("grounded") and standing >= 2,
		"model %s, figures %d %s %s, vault %s, standing casters %d" % [skins, bodies, stand_in, dark, vault, standing])


## How the Vault is grounded: "grounded, ..." if it is, else what it lacks. The sculpted vault
## (WorldModel.vault, D4) casts no shadow map: it carries its own painted
## contact patch (its "Ground" piece), and the look lays a soft patch under
## it and one thrown away from the sun, as its cast shadow would fall. A
## vault that casts the sun's shadow itself is grounded too.
func _vault_grounded(view: WorldView) -> String:
	var v := view._vault
	if v.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return "grounded, casts"
	var ground := v.get_node_or_null("Ground") as MeshInstance3D
	var painted := ground != null and ground.material_override is ShaderMaterial \
		and (ground.material_override as ShaderMaterial).shader.resource_path.contains("ground")
	var node := view.statics.get_node_or_null("Patches")
	var laid: PackedVector3Array = node.get("laid") if node != null and "laid" in node else PackedVector3Array()
	var at := view.statics.global_transform.affine_inverse() * v.global_position
	# The light shines along its -Z: toward the sun is its +Z, seen from above.
	var to_sun := Vector2(view.look.sun.global_basis.z.x, view.look.sun.global_basis.z.z).normalized()
	# The painted contact leans away from the sun the world is lit by, not
	# from the realm's table sun (WorldLook turns it round by SUN_ROUND).
	var turned := false
	if painted:
		var s: Variant = (ground.material_override as ShaderMaterial).get_shader_parameter("sun")
		turned = s is Vector3 and Vector2(s.x, s.z).length() > 0.01 \
			and Vector2(s.x, s.z).normalized().dot(to_sun) > 0.95
	painted = painted and turned
	var under := false
	var thrown := false
	for o: Vector3 in laid:
		var d := Vector2(o.x - at.x, o.z - at.z)
		if d.length() < 0.35:
			under = true
		elif d.length() < 3.0 and d.normalized().dot(-to_sun) > 0.8:
			thrown = true
	return "%s, painted contact %s (to the sun %s), patch under it %s, thrown %s" % [
		"grounded" if painted and under and thrown else "not grounded", painted, turned, under, thrown]



## The gear hung on a figure: every node a holder's "parts" lists, and all
## under it.
func _gear(figure: Node) -> Array[Node]:
	var out: Array[Node] = []
	for holder: Node in figure.find_children("*", "Node3D", true, false):
		for part: Variant in holder.get_meta("parts", []):
			if part is Node:
				out.append(part)
				out.append_array((part as Node).find_children("*", "", true, false))
	return out

## The sun is a small share of the light beside the sky's fill, so a cast
## shadow that only took the sun away read as nothing at the play camera:
## the toon light takes back part of the fill in the shadow too.
func _depth() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var found := RegEx.create_from_string("uniform float shadow_depth[^=]*=\\s*([0-9.]+)").search(code)
	var depth := found.get_string(1).to_float() if found != null else 0.0
	check.call("a cast shadow reads at the play camera: the toon light darkens it past the sun's own small share (F1)",
		depth >= 1.0 and code.contains("shadow_depth *"), "shadow_depth %.2f" % depth)


## Dusk's shadows lie as tinted shade, never as black blocks: its warm sun
## is read as a low one, whatever its height (the heart's dusk sun stands at
## about 0.6), so its shadow is eased, softened and leans to the ground's
## warmth (send-back of 1 December 2026, 17:36Z: heist_dusk near-black).
func _dusk() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var warm := code.find("LIGHT_COLOR.b / max(LIGHT_COLOR.r")
	var eased := warm >= 0 and code.find("low = max(low,", warm) > warm \
		and code.find("float shade = smoothstep(", warm) > warm
	check.call("a warm dusk sun's shadows are eased and softened as a low sun's, so they read as tinted shade",
		eased, "warmth read %s, eased before the shade %s" % [warm >= 0, eased])
	# Lifted well past a third of the way back: at 0.45 the dusk guard's
	# own shade and the box's patch behind him still sank toward the
	# ground's gray (Q3 +0.043 against main, resync 3).
	var lift_at := RegEx.create_from_string(
		"lit = mix\\(lit, toon_ramp\\(ndl\\), (?:max\\()?([0-9.]+) \\* (?:low|ease)[,)]").search(code)
	var lift := lift_at.get_string(1).to_float() if lift_at != null else 0.0
	check.call("under a low or warm sun the shadowed step is lifted most of the way back (dusk's soft pools)",
		lift >= 0.6 and lift <= 0.8, "lift %.2f" % lift)
	# The cast take-back eased to an eighth, not a quarter, near the horizon:
	# at a quarter the dusk guard's own shadow, under his lantern's clear
	# halo, still sank toward the ground's gray (Q3 +0.04 against main).
	var ease_at := RegEx.create_from_string("cast \\*= mix\\(1\\.0, ([0-9.]+), low\\)").search(code)
	var take_back := ease_at.get_string(1).to_float() if ease_at != null else 1.0
	check.call("under a low or warm sun a cast shadow takes back at most an eighth of the light (soft dusk pools)",
		take_back > 0.0 and take_back <= 0.15, "cast ease %.2f" % take_back)
	# A figure casts its own shadow now, and under a dusk sun its spikes and
	# lantern speckled its head with it, down to the ground's gray (Q3): a
	# figure's shadow is eased there as the world's is.
	var body := FileAccess.get_file_as_string("res://world/creature_look.gdshaderinc")
	var bwarm := body.find("LIGHT_COLOR.b / max(LIGHT_COLOR.r")
	var lit := body.find("float lit = creature_ramp(")
	var figure := bwarm >= 0 and lit > bwarm and body.find("mix(mix(0.62,", lit) > lit
	check.call("under a low or warm sun a figure's own shadow on it is eased, not speckled to the ground's gray",
		figure, "warmth read %s, eased in the figure's shade %s" % [bwarm >= 0, figure])
	_warm_hours(code, "world")
	_warm_hours(body, "figure")


## A lantern's halo is light: it lifts what lies under it by its own share
## and keeps the rest of it, not a blend toward its colour. Blended, it lay
## over its bearer's own dusk shadow and came out as dark as the ground the
## frame shows without him (heist_dusk's guard g0, Q3, send-back of
## 1 December 2026, 21:05Z). The soft blob under a figure stays a plain blend.
func _halo() -> void:
	var code := FileAccess.get_file_as_string("res://world/creature_blob.gdshader")
	var premul := code.contains("blend_premul_alpha")
	var frag := code.find("void fragment()")
	var halo := code.find("if (face_camera)", frag)
	var adds := frag >= 0 and halo > frag and code.find("halo_adds", halo) > halo
	# The renderer blends in display (sRGB) space, so a colour premultiplied
	# in linear came out lighter than the plain blend: about a third at the
	# blob's centre, and more violet (code review of resync 4). The blob's
	# colour is premultiplied in display space, so it lays as dark as before.
	var shown := frag >= 0 and code.find("to_linear(to_srgb(shade.rgb) * a)", frag) > frag
	var helpers := RegEx.create_from_string("vec3 to_srgb\\(vec3 c\\)[^}]*12\\.92[^}]*2\\.4").search(code) != null \
		and RegEx.create_from_string("vec3 to_linear\\(vec3 c\\)[^}]*12\\.92[^}]*2\\.4").search(code) != null
	var blob := shown and helpers
	check.call("a lantern's halo adds its light over what lies under it, and the blob under a figure stays a plain blend",
		premul and adds and blob, "premultiplied %s, halo adds %s, blob blended in display space %s (helpers %s)"
			% [premul, adds, shown, helpers])


## Night's shadows lie as soft shade under the moon, never as black pools:
## the moon is a dim light on a dim fill, and taking back as much of the fill
## under it as under the sun crushed a tree's shadow and its own far side to
## black (verdant at 23, send-back of 1 December 2026, 21:05Z). A dim light
## is eased as a low one is: its edge softened, its shadowed step lifted and
## its cast take-back cut. Every realm's moon is read as dim, and no realm's
## day or dusk sun (Lantern Vale, twilight at every hour, is dim at all).
func _night() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var at := RegEx.create_from_string("float dim = 1\\.0 - smoothstep\\(([0-9.]+), ([0-9.]+), strength\\)").search(code)
	if at == null:
		check.call("a dim light (the moon) is read as dim by the toon light", false, "no dim smoothstep found")
		return
	var from := at.get_string(1).to_float()
	var to := at.get_string(2).to_float()
	var wrong: Array[String] = []
	for realm: String in REALMS:
		for hour: int in [4, 12, 16, 19, 23]:
			var l: Array = RealmPalette.light_at(hour, realm)
			var sun := (l[0] as Color).srgb_to_linear() * float(l[1])
			var dim := 1.0 - smoothstep(from, to, maxf(sun.r, maxf(sun.g, sun.b)))
			var night := RealmPalette.hour_key(hour) == "night"
			if night and dim < 0.99 or not night and realm != "lanternvale" and dim > 0.01:
				wrong.append("%s at %d: %.2f" % [realm, hour, dim])
	check.call("every realm's moon is read as a dim light, and no realm's day or dusk sun",
		wrong.is_empty(), "edges %.2f to %.2f; wrong: %s" % [from, to, ", ".join(wrong) if wrong else "none"])
	var eased := code.find("float ease = max(low, dim)")
	var soft := eased >= 0 \
		and code.find("float shade = smoothstep(mix(0.2, 0.0, ease), mix(0.8, 1.0, ease)", eased) > eased
	# Lifted less than dusk's, and its take-back cut only to about half: at a
	# third and lifted as dusk is, a tree's shadow under the moon read
	# fainter than main's and lost the blind pick (heart and verdant at 23,
	# resync 4 round 5).
	var lift_at := RegEx.create_from_string(
		"lit = mix\\(lit, toon_ramp\\(ndl\\), max\\(([0-9.]+) \\* low, ([0-9.]+) \\* dim\\)\\)").search(code)
	var dusk_lift := lift_at.get_string(1).to_float() if lift_at != null else 0.0
	var moon_lift := lift_at.get_string(2).to_float() if lift_at != null else 0.0
	var lifted := lift_at != null and moon_lift >= 0.3 and moon_lift < dusk_lift
	var cut_at := RegEx.create_from_string("cast \\*= mix\\(1\\.0, ([0-9.]+), dim\\)").search(code)
	var cut := cut_at.get_string(1).to_float() if cut_at != null else 1.0
	check.call("under the moon a shadow's edge is softened, its step lifted less than dusk's and its take-back cut to"
		+ " about half", soft and lifted and cut >= 0.4 and cut <= 0.6,
		"softened %s, lifted %.2f (dusk %.2f), cast under a dim light %.2f" % [soft, moon_lift, dusk_lift, cut])
	# A light's own sum never takes back more than its share: a face both
	# self-shadowed and in the cast lost more than the light gave it, and
	# under the moon read black on its whole side (verdant's trees at 23).
	var floor_at := RegEx.create_from_string("vec3 least = -([0-9.]+) \\* LIGHT_COLOR / PI;").search(code)
	if code.find("DIFFUSE_LIGHT += max(given - taken, least)") < 0:
		floor_at = null
	var floor_v := floor_at.get_string(1).to_float() if floor_at != null else 9.0
	check.call("a light's shadow never takes back more than a set share of that light (no black under the moon)",
		floor_at != null and floor_v <= 0.4, "floor %s" % (("-%.2f of the light" % floor_v) if floor_at != null else "none"))



## A sun's cast shadow never takes a face below a set share of what the sun
## and the sky give it (send-back of 1 December 2026, 21:05Z: heist_close's
## shadows read near black). The take-back was set where the sky's fill is
## strong (Verdant at noon, about half the sun); where the fill is weak (the
## Heart at noon about a fifth, Emberreach at dusk a twentieth, Lantern Vale
## at every hour) taking back the fill left nothing under the shadow. The
## look hands the toon light the sky's fill, which the light cannot read.
func _fill(view: WorldView) -> void:
	var declared := ProjectSettings.has_setting("shader_globals/look_fill")
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var uses := code.find("global uniform vec3 look_fill;") >= 0
	# The share is `shade_floor` (D26 raised it from 0.22: every thrown shadow
	# at least 60% of the lit ground in gray, look_light_colour_tests.gd's
	# rendered check); kept under 0.7 so a shadow still reads as one.
	var wired_floor := code.find(
			"least = max(least, shade_floor * (look_fill + LIGHT_COLOR / PI * toon_ramp(ndl)) - look_fill)") >= 0
	var at := RegEx.create_from_string("uniform float shade_floor[^=]*= ([0-9.]+);").search(code)
	if not wired_floor:
		at = null
	var share := at.get_string(1).to_float() if at != null else 0.0
	check.call("a sun's shadow keeps a set share of the sun and sky a face gets (never near black where the sky is dim)",
		declared and uses and share >= 0.45 and share <= 0.7,
		"declared %s, read %s, share %s" % [declared, uses, ("%.2f" % share) if at != null else "none"])
	var look := view.look
	var keep := look.realm
	var wrong: Array[String] = []
	for realm: String in REALMS:
		look.realm = realm
		for hour: int in [12, 19, 23]:
			look.set_hour(hour)
			var hemi: Array = RealmPalette.hemisphere_at(hour, realm)
			var light: Array = RealmPalette.light_at(hour, realm)
			var want := (hemi[0] as Color).srgb_to_linear() * float(light[3]) * WorldLook.lift_at(hour, realm)
			var got := look.fill
			if absf(got.x - want.r) > 0.002 or absf(got.y - want.g) > 0.002 or absf(got.z - want.b) > 0.002:
				wrong.append("%s at %d: %s, not %s" % [realm, hour, got, Vector3(want.r, want.g, want.b)])
	look.realm = keep
	look.set_hour(12)
	var wired := FileAccess.get_file_as_string("res://world/world_look.gd").find(
			"RenderingServer.global_shader_parameter_set(\"look_fill\", fill)") >= 0
	check.call("the look hands the toon light each realm's and hour's sky fill (linear, times its energy)",
		wired and wrong.is_empty(), "set %s; wrong: %s" % [wired, ", ".join(wrong) if wrong else "none"])

## The sky's fill is handed to the toon light only by a look whose world is
## drawn, and taken back when that world leaves: the universe map draws with
## the same toon light, and the stand-in look its realm close-up builds (never
## drawn) left the map's shadows floored by that realm's fill, which changed
## with the island opened last (code review of resync 4).
func _fill_owner() -> void:
	var start := WorldLook.published_fill
	var stand_in := Node3D.new()
	var unseen := WorldLook.new(stand_in)
	unseen.realm = "emberreach"
	unseen.set_hour(19)
	var kept := WorldLook.published_fill == start
	stand_in.free()
	var first := Node3D.new()
	tree.root.add_child(first)
	var shown := WorldLook.new(first)
	shown.realm = "emberreach"
	shown.set_hour(19)
	var handed := WorldLook.published_fill == shown.fill and shown.fill != Vector3.ONE
	# A second drawn world takes over; the first leaving does not undo it.
	var second := Node3D.new()
	tree.root.add_child(second)
	var next := WorldLook.new(second)
	next.realm = "verdant"
	next.set_hour(12)
	tree.root.remove_child(first)
	var held := WorldLook.published_fill == next.fill
	tree.root.remove_child(second)
	var cleared := WorldLook.published_fill == Vector3.ONE
	first.free()
	second.free()
	check.call("only a drawn world's look hands the toon light its sky fill, and it is taken back when that world leaves",
		kept and handed and held and cleared,
		"stand-in kept it %s, drawn handed %s, next held %s, cleared %s" % [kept, handed, held, cleared])


## The Vault's patches have the shape of its cast shadow (send-back of 1
## December 2026, 21:05Z: at Emberreach's dusk they read as soft dark-red
## smudges): the one under it no wider than its footprint, the thrown one a
## rounded strip no wider than its dome (under three quarters of its plinth),
## both dense out to most of their radius and softening only in one band at
## the edge (round 3 of resync 4: a core of a half, squared, still read as a
## blob beside main's cast streak). The thrown strip's edge band is narrow,
## and the strip no wider than six tenths of the plinth: at the disc's core
## and width it still read as a smudge beside the dome (round 7).
func _vault_shape(view: WorldView) -> void:
	var node := view.statics.get_node_or_null("Patches") as LookShadowPatches
	var v := view._vault
	if node == null or v == null:
		check.call("the vault's patches have its shadow's shape", false, "no patches or no vault")
		return
	var box := LookShadowPatches._box(v, view.statics)
	var wide := maxf(box.size.x, box.size.z)
	var at := Vector2(box.get_center().x, box.get_center().z)
	var under := ""
	var thrown := ""
	for i in node.laid.size():
		var d := Vector2(node.laid[i].x, node.laid[i].z) - at
		if d.length() > 3.0 or i >= node.cut.size():
			continue
		var c := node.cut[i]
		if d.length() < 0.05:
			under = "%.2f wide (vault %.2f), core %.2f" % [maxf(c.x, c.y), wide, c.w]
			if maxf(c.x, c.y) > wide * 1.1 or c.w < 0.7:
				under = "too soft or wide: " + under
		elif c.z >= 1.2:
			thrown = "strip %.2f long by %.2f across (vault %.2f), core %.2f" % [c.x, c.y, wide, c.w]
			if c.y > wide * 0.62 or c.w < 0.88 or c.x / c.y < 1.2 or not is_equal_approx(c.z, c.x / c.y):
				thrown = "too soft or wide: " + thrown
	var mat := node.material_override as ShaderMaterial
	var code: String = mat.shader.code if mat != null else ""
	# A shaped patch's edge is one soft band, not squared into a smudge.
	var shaped: bool = code.contains("INSTANCE_CUSTOM.zw") and code.contains("max(abs(q.x) - (shape.x - 1.0), 0.0)") \
		and code.contains("if (plain")
	check.call("the vault's patches have its shadow's shape: a footprint under it and a rounded strip thrown away,"
		+ " each with a defined core",
		under != "" and not under.begins_with("too") and thrown != "" and not thrown.begins_with("too") and shaped,
		"under: %s; thrown: %s; strip drawn in the shader %s"
			% [under if under else "none", thrown if thrown else "none", shaped])


## A thrown strip reads as a shadow, not a blob, by fading away from its
## caster: under Emberreach's dusk sun (0.42 high) the Vault's strip thinned
## evenly to a half (round 5) and then to a quarter (round 6), and main still
## won the vault crop's blind pick both times, the strip a smudge beside the
## dome. It is dense at its caster under every sun, and the shader thins it
## along its length to under a third at its far cap, from no later than
## halfway out.
func _strip_fade(view: WorldView) -> void:
	var node := view.statics.get_node_or_null("Patches") as LookShadowPatches
	if node == null or view._vault == null:
		check.call("a thrown strip fades away from its caster", false, "no patches or no vault")
		return
	var was := node.sun
	var dense: Array[float] = []
	for s: Vector3 in [Vector3(-0.85, 0.42, 0.32), Vector3(-0.75, 0.61, 0.26)]:
		node.sun = s
		node.follow()
		var most := 0.0
		for i in node.cut.size():
			if node.cut[i].z >= 1.2:
				most = maxf(most, node.drawn[i].a)
		dense.append(most)
	node.sun = was
	node.follow()
	var code := LookShadowPatches.shader().code
	var fade := RegEx.create_from_string("const float THROWN_FADE = ([0-9.]+);").search(code)
	var from := RegEx.create_from_string("const float THROWN_FADE_FROM = ([0-9.]+);").search(code)
	var used := code.contains("a *= 1.0 - THROWN_FADE * smoothstep(THROWN_FADE_FROM, 1.0, UV.x);")
	var amount := fade.get_string(1).to_float() if fade != null else 0.0
	var start := from.get_string(1).to_float() if from != null else 1.0
	check.call("a thrown strip is dense at its caster under a low sun and the heist's dusk sun, and fades along"
		+ " its length to under a third at its far cap",
		dense[0] >= 0.85 and dense[1] >= 0.85 and used and amount >= 0.7 and start > 0.0 and start <= 0.5,
		"densest strip %.2f at 0.42 high, %.2f at 0.61; fade %.2f from %.2f of its length, in the shader %s"
			% [dense[0], dense[1], amount, start, used])


## Only dusk's sun is read as warm. The renderer hands a light's colour to the
## shader in linear, where Emberreach's day sun (sRGB 1, 0.89, 0.80) has
## blue at 0.60 of red: an edge set for sRGB took its noon and its night for
## dusk and eased their shadows to a third (review of resync 3). Every realm's
## sun is run through the shader's own sum, with its own edges.
func _warm_hours(code: String, what: String) -> void:
	var at := RegEx.create_from_string("0\\.7 \\* smoothstep\\(([0-9.]+), ([0-9.]+), warm\\)").search(code)
	if at == null:
		check.call("the %s shader reads a warm sun with its own edges" % what, false, "no warm smoothstep found")
		return
	var from := at.get_string(1).to_float()
	var to := at.get_string(2).to_float()
	var wrong: Array[String] = []
	for realm: String in REALMS:
		for hour: int in [12, 19, 23]:
			var sun := (RealmPalette.light_at(hour, realm)[0] as Color).srgb_to_linear()
			var weight := smoothstep(from, to, 1.0 - sun.b / maxf(sun.r, 0.001))
			# The four realms whose dusk sun is amber kept their full dusk ease
			# in the looks the verifier passed (heist_dusk, Emberreach at 19).
			var dusk := hour == 19 and realm in ["heart", "skyfield", "emberreach", "verdant"]
			if (dusk and weight < 0.99) or (not dusk and hour != 19 and weight > 0.01):
				wrong.append("%s at %d: %.2f" % [realm, hour, weight])
	check.call("the %s shader reads only dusk's amber sun as warm, never a realm's day or night sun" % what,
		wrong.is_empty(), "edges %.2f to %.2f; wrong: %s" % [from, to, ", ".join(wrong) if wrong else "none"])


## Smoke, sparks and drops (Geo.Anim's rise and fall) hang in the air: a
## shadow of theirs lay on the grass as a loose dark blob under nothing, so
## they cast none (the kit's motion folds them away in the shadow pass), and
## nor do grass, reeds and flower heads (the shiver).
func _drift() -> void:
	var code := FileAccess.get_file_as_string("res://world/kit_anim.gdshaderinc")
	var at := code.find("kind == 9 || kind == 10")
	var folds := at >= 0 and code.find("IN_SHADOW_PASS", at) > at
	check.call("rising and falling pieces (smoke, sparks, drops) throw no shadow on the ground beneath them",
		folds, "shadow pass handled %s" % folds)
	# Grass, reeds and flower heads (the shiver) stand a hand high: under the
	# deeper cast shadow theirs speckled a meadow with dark grit.
	var low := code.find("IN_SHADOW_PASS && kind == 8")
	check.call("grass, reeds and flower heads throw no speckled shadow on the meadow",
		low >= 0, "shiver folded in the shadow pass %s" % (low >= 0))


## The bar's grounding: a soft dark patch where each building, tree and prop
## meets the ground, beside its thrown shadow. One MultiMesh of soft discs,
## at least one over every tile where something stands.
func _patches(view: WorldView) -> void:
	# Reached by name, so the check fails (not breaks) where the look has none.
	var spots: Array = view.look.call("tile_patches", view.statics) if view.look.has_method("tile_patches") else []
	var node := view.statics.get_node_or_null("Patches")
	var count := 0
	var dark := false
	if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
		var mm := (node as MultiMeshInstance3D).multimesh
		count = mm.instance_count
		# Dark as the realm's own cast shade, not a fixed colour: the patch
		# is the ground lit in full shade by the one toon light (a navy disc
		# read wrong beside Emberreach's maroon shade, send-back of 1
		# December 2026, 17:36Z).
		var m := (node as GeometryInstance3D).material_override as ShaderMaterial
		var code := m.shader.code if m != null and m.shader != null else ""
		dark = count > 0 and code.contains("#define TOON_FULL_SHADE") and code.contains("toon_light.gdshaderinc") \
			and not code.contains("unshaded") \
			and (node as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check.call("a soft dark patch lies where every building, tree and prop meets the ground (the bar's grounding)",
		spots.size() >= 5 and count >= spots.size() and dark,
		"%d standing tiles, %d patches, lit as the cast shade %s" % [spots.size(), count, dark])
	# Drawn before the other clear ground pieces: laid after the home lamp's
	# warm pool (kit_features' clear ring), a patch dimmed its light from
	# [119, 95, 52] to [80, 55, 34] (resync 3).
	var first := node is GeometryInstance3D and (node as GeometryInstance3D).material_override != null \
		and (node as GeometryInstance3D).material_override.render_priority < 0
	check.call("the patches are drawn before the clear pools on the ground, so a lamp's warm pool lies over them",
		first, "patch render priority below the clear pieces' %s" % first)
	_patch_colours(view, spots, node)
	# A figure's own blob lies 2 cm over its tile (WorldView._blob): a patch
	# laid over it covered the figure's own contact shadow.
	var laid: PackedVector3Array = node.get("laid") if node != null and "laid" in node else PackedVector3Array()
	var over := 0.0
	for spot: Vector4 in spots:
		for o: Vector3 in laid:
			if is_equal_approx(o.x, spot.x) and is_equal_approx(o.z, spot.z):
				over = maxf(over, o.y - spot.y)
	check.call("the patches lie under a figure's own contact shadow, not over it",
		not spots.is_empty() and not laid.is_empty() and over < 0.02, "highest patch %.3f m over its ground" % over)
	_low_spots(node, spots.size())


## Under a low sun the long cast shadow grounds what stands, and a full-size
## disc under it read as a dark halo round Emberreach's dusk pillars, joined
## to the Vault's thrown strip (round 3 of resync 4): the discs under what
## stands draw smaller as the sun nears the horizon. The heist's dusk sun
## (0.61 high) keeps them whole: a few hundredths less round the dusk guard's
## feet left him nearer the ground's gray.
func _low_spots(node: Node, n: int) -> void:
	var p := node as LookShadowPatches
	if p == null or n == 0:
		check.call("under a low sun the discs under what stands draw smaller", false, "no patches")
		return
	var was := p.sun
	var widths: Array[float] = []
	for s: Vector3 in [Vector3(-0.3, 0.9, 0.3), Vector3(-0.9, 0.25, 0.35), Vector3(-0.75, 0.61, 0.26)]:
		p.sun = s
		p.follow()
		var sum := 0.0
		for i in range(p.cut.size() - n, p.cut.size()):
			sum += p.cut[i].x
		widths.append(sum / n)
	p.sun = was
	p.follow()
	check.call("under a low sun the discs under what stands draw smaller",
		widths[1] <= widths[0] * 0.8 and widths[1] >= widths[0] * 0.6,
		"mean width %.2f at a high sun, %.2f at a low one" % [widths[0], widths[1]])
	check.call("the heist's dusk sun keeps the discs under what stands whole",
		widths[2] >= widths[0] * 0.995, "mean width %.2f at a high sun, %.2f at dusk's" % [widths[0], widths[2]])


## How a patch reads its ground (code review of resync 3): the ground's
## height on a tile is its highest point, a ground mesh with a plain surface
## beside its coloured one reads without breaking, and a tile with no ground
## read takes its neighbours' colour, not one fixed green on every realm.
func _ground_reading() -> void:
	var holder := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.name = "Meadow"
	holder.add_child(mi)
	var mesh := ArrayMesh.new()
	# A plain surface (no colours) a little over the coloured one, then the
	# coloured one rising 4 cm across the tile.
	var plain := []
	plain.resize(Mesh.ARRAY_MAX)
	plain[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(3.2, 1.0, 0.2), Vector3(3.8, 1.0, 0.2),
		Vector3(3.5, 1.0, 0.8)])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plain)
	var tinted := []
	tinted.resize(Mesh.ARRAY_MAX)
	tinted[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0.2, 0.0, 0.2), Vector3(0.8, 0.02, 0.2),
		Vector3(0.5, 0.04, 0.8), Vector3(3.2, 0.98, 0.2), Vector3(3.8, 0.98, 0.2), Vector3(3.5, 0.98, 0.8)])
	tinted[Mesh.ARRAY_COLOR] = PackedColorArray([Color.RED, Color.RED, Color.RED, Color.RED, Color.RED, Color.RED])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tinted)
	mi.mesh = mesh
	var part: Dictionary = LookShadowPatches._read(mi, holder)
	var top: float = part["ground"].get(Vector2i(0, 0), -1.0)
	check.call("a patch stands on its tile's highest ground, so it never sinks under a slope's top",
		is_equal_approx(top, 0.04), "ground on the tile at %.3f m, highest 0.040" % top)
	var mixed: float = part["ground"].get(Vector2i(3, 0), -1.0)
	var read: Array = part["colour"].get(Vector2i(3, 0), [Vector3.ZERO, 0])
	check.call("a ground with a plain surface beside its coloured one is read whole, its colour kept",
		is_equal_approx(mixed, 1.0) and read[1] == 3,
		"ground at %.3f m (highest 1.000), %d coloured points read" % [mixed, read[1]])
	holder.free()
	# Between the meadow's rings a tile can hold no ground point: its patch
	# takes the colour of the nearest tile read, never a fixed green.
	var maroon := Color(0.45, 0.16, 0.12)
	var ground := {Vector2i(0, 0): [maroon, 0.4], Vector2i(1, 0): [maroon, 0.4]}
	# Reached by name, so the check fails (not breaks) where the patches have none.
	var script: GDScript = load("res://world/look_shadow_patches.gd")
	var named := script.get_script_method_list().any(func(f: Dictionary) -> bool: return f["name"] == "colour_at")
	var got: Array = script.call("colour_at", ground, Vector2i(2, 1)) if named else [Color(0.47, 0.62, 0.34), 0.0]
	var c: Color = got[0]
	var off := maxf(absf(c.r - maroon.r), maxf(absf(c.g - maroon.g), absf(c.b - maroon.b)))
	check.call("a tile with no ground read takes its nearest ground's colour, never one green for every realm",
		off < 0.02 and is_equal_approx(float(got[1]), 0.4), "worst channel off by %.3f" % off)


## Each tile's patch takes the colour of the ground it lies on (its vertex
## colour and the material's tint), so lit in full shade it is that ground's
## own shade: maroon on Emberreach, green-violet on a meadow, never one
## navy for every realm.
func _patch_colours(view: WorldView, spots: Array, node: Node) -> void:
	var laid: PackedVector3Array = node.get("laid") if node != null and "laid" in node else PackedVector3Array()
	# As drawn: the headless renderer hands no MultiMesh colour back.
	var drawn: PackedColorArray = node.get("drawn") if node != null and "drawn" in node else PackedColorArray()
	var ground := _ground_colours(view.statics)
	var compared := 0
	var worst := 0.0
	for spot: Vector4 in spots:
		var key := Vector2i(floori(spot.x), floori(spot.z))
		if not ground.has(key):
			continue
		for i in laid.size():
			if is_equal_approx(laid[i].x, spot.x) and is_equal_approx(laid[i].z, spot.z) and i < drawn.size():
				var c := drawn[i]
				var g: Color = ground[key]
				worst = maxf(worst, maxf(absf(c.r - g.r), maxf(absf(c.g - g.g), absf(c.b - g.b))))
				compared += 1
	check.call("each patch takes the colour of the ground under it, so it reads as that realm's own shade",
		compared >= 5 and worst < 0.06, "%d patches against their ground, worst channel off by %.3f" % [compared, worst])


## The top ground's mean colour on each tile: its vertex colour times its
## material's tint, over the ground pieces (the meadow, the grid's ground).
func _ground_colours(statics: Node3D) -> Dictionary:
	var top := {}
	var sums := {}
	for mi: MeshInstance3D in LookShadowPatches.pieces_of(statics):
		if LookShadowPatches.kind_of(mi) != "ground":
			continue
		var into := statics.global_transform.affine_inverse() * mi.global_transform
		var tint := Color.WHITE
		var m := mi.material_override as ShaderMaterial
		if m != null and m.get_shader_parameter("tint") is Color:
			tint = m.get_shader_parameter("tint")
		for s in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(s)
			var colours: Variant = arrays[Mesh.ARRAY_COLOR]
			if not colours is PackedColorArray or (colours as PackedColorArray).is_empty():
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for j in verts.size():
				var v := into * verts[j]
				var key := Vector2i(floori(v.x), floori(v.z))
				var c: Color = colours[j] * tint
				if not top.has(key) or v.y > top[key] + 0.05:
					top[key] = v.y
					sums[key] = [Vector3(c.r, c.g, c.b), 1]
				elif v.y > top[key] - 0.05:
					sums[key][0] += Vector3(c.r, c.g, c.b)
					sums[key][1] += 1
	var out := {}
	for key: Vector2i in sums:
		var mean: Vector3 = sums[key][0] / float(sums[key][1])
		out[key] = Color(mean.x, mean.y, mean.z)
	return out


## The patches follow what stands after the island is laid: the home's
## buildings (StageTown, drawn under the view's layers and redrawn without
## the island being rebuilt) placed, moved and taken away, and a piece added
## to the statics later.
func _follow() -> void:
	var view := StageView.new()
	view.size = Vector2(540, 960)
	tree.root.add_child(view)
	var bytes := StageRealm.blank(3)
	view.show_replay(StageRealm.replay_of(StageRealm.without_buildings(_island(bytes))))
	var town := StageTown.new(view)
	var colours := RealmPalette.of(view.realm_type)
	check.call("the town's houses draw soft, with no ink outline (3D1-LL1-light)",
		town.houses.material_override != null and town.houses.material_override.next_pass == null,
		"%s" % [str(town.houses.material_override.next_pass) if town.houses.material_override != null else "none"])
	await _settle()
	var bare := _patch_count(view)
	var one: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(3, 3), "side": 2, "level": 2}]
	town.build(one, colours, [], {})
	await _settle()
	var first := _footprint(town)
	var placed := _patched(view, first)
	var moved_to: Array[Dictionary] = [{"kind": "hearth", "at": Vector2i(7, 6), "side": 2, "level": 2}]
	town.build(moved_to, colours, [], {})
	await _settle()
	var second := _footprint(town)
	var moved := _patched(view, second)
	var left := _patched(view, first)
	town.build([] as Array[Dictionary], colours, [], {})
	await _settle()
	var gone := _patched(view, second)
	var after := _patch_count(view)
	# A standing piece added to the statics once the island is up.
	var post := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.6, 2.0, 0.6)
	post.mesh = box
	post.material_override = RealmKit.material("toon", true)
	post.position = view.tile_point(Vector2i(1, 7), 1.0)
	view.statics.add_child(post)
	await _settle()
	var at_post := _patched(view, Rect2(post.position.x - 0.6, post.position.z - 0.6, 1.2, 1.2))
	# What casts no shadow (the home's pulsing selection ring, smoke) gets no
	# patch, and its moving never redraws the patches.
	var ghost := post.duplicate() as MeshInstance3D
	ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ghost.position = view.tile_point(Vector2i(8, 2), 1.0)
	view.statics.add_child(ghost)
	await _settle()
	var patches := view.statics.get_node(LookShadowPatches.NAME) as LookShadowPatches
	var seen := patches._seen
	ghost.scale = Vector3.ONE * 1.04
	await _settle()
	var at_ghost := _patched(view, Rect2(ghost.position.x - 0.6, ghost.position.z - 0.6, 1.2, 1.2))
	var still := patches._seen == seen
	check.call("the contact patches follow the home's buildings placed, moved and taken away, and a piece added to the "
			+ "statics later, but not what casts no shadow", placed > 0 and moved > 0 and left == 0 and gone == 0
			and after == bare and at_post > 0 and at_ghost == 0 and still,
		"bare %d; placed %d; moved %d, left behind %d; removed %d (count %d); added piece %d; non-caster %d, redrawn %s"
			% [bare, placed, moved, left, gone, after, at_post, at_ghost, not still])
	view.queue_free()
	await tree.process_frame


func _island(bytes: PackedByteArray) -> RulebornIsland:
	var island := RulebornIsland.new()
	island.read(bytes)
	return island


## Long enough for the patches to notice a change and redraw.
func _settle() -> void:
	await tree.create_timer(0.6).timeout
	await tree.process_frame


func _patches_node(view: WorldView) -> MultiMeshInstance3D:
	return view.statics.get_node_or_null("Patches") as MultiMeshInstance3D


func _patch_count(view: WorldView) -> int:
	var node := _patches_node(view)
	if node == null or node.multimesh == null or not node.visible:
		return 0
	return node.multimesh.visible_instance_count if node.multimesh.visible_instance_count >= 0 \
		else node.multimesh.instance_count


## How many patches lie inside `rect` (x and z, in the statics' space).
func _patched(view: WorldView, rect: Rect2) -> int:
	var node := _patches_node(view)
	var laid: PackedVector3Array = node.get("laid") if node != null and "laid" in node else PackedVector3Array()
	var n := 0
	for i in mini(_patch_count(view), laid.size()):
		var o := laid[i]
		if rect.has_point(Vector2(o.x, o.z)):
			n += 1
	return n


## The town's houses as drawn, seen from above, a little inside their edges.
func _footprint(town: StageTown) -> Rect2:
	if town.houses.mesh == null:
		return Rect2()
	var box := town.houses.global_transform * town.houses.mesh.get_aabb()
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(-0.1)


## Grass, flowers and petals cast no patch, and a bush or hedge keeps one
## small soft contact under it, not a dark disc wider than its tile beside
## its own cast shadow (D26; the owner's R3: "random shadows ... close to the
## bushes"). A building keeps its full patch.
func _tufts_and_bushes() -> void:
	var holder := Node3D.new()
	var parts: Array[Dictionary] = []
	# A tuft of grass (Geo.Anim.SHIVER), a hand of rising smoke
	# (Geo.Anim.RISE) and a falling drop (Geo.Anim.FALL), each 0.8 m tall.
	for i in 3:
		parts.append(LookShadowPatches._read(_standing(holder, Vector3(i * 2, 0, 0), 0.8, [8, 9, 10][i]), holder))
	# A bush (swaying, 0.7 m), a hedge (still, 0.9 m) and a house (3 m).
	parts.append(LookShadowPatches._read(_standing(holder, Vector3(0, 0, 4), 0.7, Geo.Anim.SWAY), holder))
	parts.append(LookShadowPatches._read(_standing(holder, Vector3(2, 0, 4), 0.9, Geo.Anim.NONE), holder))
	parts.append(LookShadowPatches._read(_standing(holder, Vector3(4, 0, 4), 3.0, Geo.Anim.NONE), holder))
	holder.free()
	var tiles := {}
	for spot: Vector4 in LookShadowPatches._spots(parts):
		tiles[Vector2i(floori(spot.x), floori(spot.z))] = spot.w
	var tufts := [Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0)].filter(func(k: Vector2i) -> bool: return tiles.has(k))
	check.call("grass, flowers, smoke and drops lay no patch on the ground", tufts.is_empty(),
		"patched under %s" % [tufts])
	var script: GDScript = load("res://world/look_shadow_patches.gd")
	var named := script.get_script_method_list().any(func(f: Dictionary) -> bool: return f["name"] == "disc")
	var worst := ""
	for key: Vector2i in [Vector2i(0, 4), Vector2i(2, 4)]:
		var d: Vector2 = script.call("disc", float(tiles.get(key, 0.0)), 1.0) if named else Vector2(1.3, 0.66)
		if not tiles.has(key) or d.x > 0.8 or d.y > 0.6:
			worst += " %s: %s" % [key, str(d) if tiles.has(key) else "none"]
	check.call("a bush or hedge keeps one small soft contact patch", worst == "", "too big or dense:%s" % worst)
	var house: Vector2 = script.call("disc", float(tiles.get(Vector2i(4, 4), 0.0)), 1.0) if named else Vector2.ZERO
	check.call("a building keeps its full patch", tiles.has(Vector2i(4, 4)) and house.x >= 1.6 and house.y >= 0.9,
		"house patch %s" % house)


## The kit's buildings, props and ground draw soft three-tone shading with
## no ink outline; the figures keep theirs, so they stand out from the set
## (3D1-LL1-light's card).
func _ink(view: WorldView) -> void:
	var kit := load("res://world/kit_toon.gdshader")
	var figure := load("res://world/toon.gdshader")
	var inked := []
	var figures := 0
	for mi: MeshInstance3D in view.find_children("*", "MeshInstance3D", true, false):
		var m := mi.material_override as ShaderMaterial
		if m == null:
			continue
		if m.shader == kit and m.next_pass != null:
			inked.append(String(mi.get_path()).get_file())
		elif m.shader == figure and m.next_pass != null:
			figures += 1
	check.call("the kit's buildings, props and ground carry no ink outline; the figures keep theirs (3D1-LL1-light)",
		inked.is_empty() and figures > 0, "inked %s, figures inked %d" % [inked, figures])


## A standing box `tall` metres high on the tile at `at`, every vertex of the
## kit's motion `kind` (CUSTOM0.w), as the kit's pieces carry it.
func _standing(holder: Node3D, at: Vector3, tall: float, kind: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	holder.add_child(mi)
	var box := BoxMesh.new()
	box.size = Vector3(0.6, tall, 0.6)
	var arrays := box.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for j in verts.size():
		verts[j] += at + Vector3(0.5, tall / 2.0, 0.5)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var custom := PackedFloat32Array()
	for j in verts.size():
		custom.append_array([at.x + 0.5, at.y, at.z + 0.5, float(kind)])
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
		Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mi.mesh = mesh
	return mi


## The kit's buildings, props and ground are shaded softly, in three tones
## from one key light: a lit top, a middle side and a dark side, blended at
## their edges (3D1-LL1-light). The figures keep the diorama's four hard
## steps until 3D1-AC1-actors decides. A cast shadow still reads as the
## dark tone: the soft ramp gives the same value where the shadow takes a
## face (N·L at -0.12), so D26's shade measures hold.
func _soft() -> void:
	var code := FileAccess.get_file_as_string("res://world/toon_light.gdshaderinc")
	var start := code.find("float toon_ramp(")
	var body := code.substr(start, code.find("\n}", start) - start) if start >= 0 else ""
	var pairs: Array = []
	for found: RegExMatch in RegEx.create_from_string("smoothstep\\(([0-9.]+), ([0-9.]+), x\\)").search_all(body):
		pairs.append([found.get_string(1).to_float(), found.get_string(2).to_float()])
	pairs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var edges: Array[float] = []
	if pairs.size() == 2:
		edges = [pairs[0][0], pairs[0][1], pairs[1][0], pairs[1][1]]
	var ramp := func(ndl: float) -> float:
		if edges.size() < 4:
			return -1.0
		var x := ndl * 0.5 + 0.5
		var mid := lerpf(215.0, 255.0, smoothstep(edges[2], edges[3], x))
		return lerpf(140.0, mid, smoothstep(edges[0], edges[1], x))
	var dark: float = ramp.call(-1.0)
	var shadowed: float = ramp.call(-0.12)
	var side: float = ramp.call(0.2)
	var top: float = ramp.call(0.8)
	var soft := code.contains("#ifdef TOON_STEPPED") or code.contains("#ifndef TOON_STEPPED")
	check.call("kit and ground shade in three soft tones (dark side, middle side, lit top) and a cast shadow keeps the dark tone",
		soft and absf(dark - 140.0) < 1.0 and absf(shadowed - 140.0) < 2.0 and absf(side - 215.0) < 2.0 \
			and absf(top - 255.0) < 1.0 and edges.size() == 4 and edges[1] > edges[0] and edges[3] > edges[2],
		"soft branch %s, dark %.0f, shadowed %.0f, side %.0f, top %.0f" % [soft, dark, shadowed, side, top])
	var figure := FileAccess.get_file_as_string("res://world/toon.gdshader")
	var stepped := figure.find("#define TOON_STEPPED")
	var kit_soft := true
	for path: String in ["res://world/kit_toon.gdshader", "res://world/kit_ground.gdshader", "res://world/look_ground.gdshader"]:
		kit_soft = kit_soft and not FileAccess.get_file_as_string(path).contains("TOON_STEPPED")
	check.call("the figures keep the four hard steps; the kit, its ground and the look ground take the soft ramp",
		stepped >= 0 and stepped < figure.find("toon_light.gdshaderinc") and kit_soft,
		"figures stepped %s, kit soft %s" % [stepped >= 0, kit_soft])


## Where nothing glows (a bare island), the cards make no MultiMesh at all,
## so the island's share of §21.3's draw calls is unchanged.
func _bare_cards() -> void:
	var world := Node3D.new()
	tree.root.add_child(world)
	var look := WorldLook.new(world)
	var statics := Node3D.new()
	world.add_child(statics)
	look.island(statics, Vector2i(14, 14), 5, RealmPalette.of("skyfield"), "skyfield")
	look.set_hour(23)
	var node := statics.get_node_or_null(LookLightCards.NAME)
	var drawers := node.find_children("*", "MultiMeshInstance3D", true, false).size() if node != null else -1
	check.call("light cards: an island where nothing glows makes no cards and costs no draw call (21.3)",
		node != null and drawers == 0, "cards node %s, %d MultiMesh drawers" % [node != null, drawers])
	world.free()


## Windows and lamps are lit at dusk and night, their glow drawn by light
## cards (camera-facing soft discs added over the scene, one draw call),
## with no full-screen pass; by day the cards are hidden and cost nothing
## (3D1-LL1-light).
func _cards(view: WorldView) -> void:
	var was := view.hour
	var strengths := {}
	var shown := {}
	var count := 0
	var near := true
	var node: LookLightCards = null
	for at_hour: int in [12, 19, 23]:
		view.set_sky_hour(at_hour)
		node = view.statics.get_node_or_null("LightCards") as LookLightCards
		if node == null or not node.has_method("follow"):
			break
		node.call("follow")
		shown[at_hour] = node.visible and node.multimesh != null and node.multimesh.instance_count > 0
		strengths[at_hour] = float(node.get("strength"))
		if at_hour == 23:
			count = node.multimesh.instance_count
			# Each card stands on a glowing part: a window, a lamp, a crystal.
			var glows: PackedVector3Array = node.call("glows_of", view.statics)
			var laid: PackedVector3Array = node.get("laid")
			for c: Vector3 in laid:
				var best := INF
				for g: Vector3 in glows:
					best = minf(best, c.distance_to(g))
				near = near and best < 0.9
	# At dawn the kit's windows still glow a little, so their cards do too.
	var dawn := -1.0
	if node != null:
		view.set_sky_hour(7)
		dawn = float(node.get("strength"))
	view.set_sky_hour(was)
	# A toon piece whose material does not glow (toon.gdshader's glow_from_alpha
	# left at 0) gets no card, however low its vertex alpha.
	var dull_cells := -1
	if node != null:
		var dull := MeshInstance3D.new()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector3 in [Vector3(0, 1, 0), Vector3(0.2, 1, 0), Vector3(0, 1.2, 0)]:
			st.set_color(Color(1, 0.8, 0.4, 0.2))
			st.add_vertex(v)
		dull.mesh = st.commit()
		var dm := ShaderMaterial.new()
		dm.shader = preload("res://world/toon.gdshader")
		dull.material_override = dm
		var lone: Array[MeshInstance3D] = [dull]
		dull_cells = (node.get_script() as GDScript).call("_cells", lone, view.statics).size()
		dull.free()
	check.call("light cards: a little at dawn, none on a toon piece that does not glow",
		dawn > 0.0 and dawn < float(strengths.get(19, 0.0)) and dull_cells == 0,
		"dawn strength %.2f (dusk %s), cards on a dull piece %d" % [dawn, strengths.get(19, 0.0), dull_cells])
	var m := node.material_override as ShaderMaterial if node != null else null
	var code := m.shader.code if m != null and m.shader != null else ""
	var drawers: Array[Node] = node.find_children("*", "MultiMeshInstance3D", false, false) if node != null else []
	var card := code.contains("blend_add") and code.contains("unshaded") and not code.contains("screen_texture") \
		and drawers.size() == 1 \
		and (drawers[0] as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check.call("windows and lamps glow at dusk and night through light cards on their glowing parts, hidden by day",
		node != null and card and count >= 3 and near and not shown.get(12, true) and shown.get(19, false) \
			and shown.get(23, false) and float(strengths.get(23, 0.0)) > float(strengths.get(19, 0.0)) \
			and float(strengths.get(19, 0.0)) > 0.0,
		"cards %s, additive card %s, at 23 %d cards on glows %s, shown %s, strength %s" \
			% [node != null, card, count, near, shown, strengths])


## Undersides and wall feet (3D1-LL1-light): the kit's faces turned down
## (eaves, overhangs, a bridge's belly) sit in a soft shade, and a wall's foot
## in a deeper, taller contact shade than the shadows task left it.
func _undersides() -> void:
	var code: String = (load("res://world/kit_toon.gdshader") as Shader).code
	var under := code.contains("varying float under") and code.contains("contact) * under")
	var foot := RegEx.create_from_string("smoothstep\\(0\\.0, ([0-9.]+), VERTEX\\.y - CUSTOM0\\.y\\)").search(code)
	var shade := RegEx.create_from_string("mix\\(([0-9.]+), 1\\.0, contact\\)").search(code)
	var tall := float(foot.get_string(1)) if foot != null else 0.0
	var deep := float(shade.get_string(1)) if shade != null else 1.0
	check.call("the kit's undersides sit in soft shade and its wall feet in a contact shade at least 0.4 m tall",
		under and tall >= 0.4 and deep <= 0.74 and deep >= 0.6,
		"under %s, foot %.2f m, foot shade %.2f" % [under, tall, deep])
