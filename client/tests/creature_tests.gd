class_name CreatureTests
extends RefCounted
## The characters (world/creature_model.gd, tools/art/export.mjs): every kind
## of §21.9's list is exported within §21.3's budget, at §21.6's height, with
## the design's clips; and CreatureModel makes, places, plays, faces, takes its
## forms and its guard form, and offers its sockets.

const RULEBORN := ["featherkin", "skyskipper", "rambler", "glassgolem", "quarryback", "prismmite", "tidewalker",
	"hourkeeper", "stillwatch", "emberling", "stormhound", "sparkwright", "mossbear", "bloomling", "rootrunner",
	"echoplate", "lanternwisp", "soulmender"]
const LAUNCH := ["archivist", "tinkerer", "gardener", "wanderer", "cartographer", "collector", "stray", "reverser",
	"twinned", "unmade"]
const SHARED_CLIPS := ["idle", "idle2", "walk", "run", "carry", "climb", "leap", "slide", "wade", "hit", "ko",
	"celebrate", "nap", "work", "ability"]
const STANDARD_SOCKETS := ["head_top", "hand_R", "hand_L", "feet"]

var tree: SceneTree
var check: Callable


func _init(t: SceneTree, c: Callable) -> void:
	tree = t
	check = c


func run() -> void:
	var m := CreatureModel.manifest()
	var missing: Array[String] = []
	for k: String in RULEBORN + LAUNCH:
		if not m.has(k):
			missing.append(k)
	check.call("characters: the 18 ruleborn, the 4 launch Sages, the 3 visitors and the 3 paradox-born are exported "
		+ "(21.9)", missing.is_empty(), "missing: %s" % [missing])
	var over: Array[String] = []
	for k: String in m:
		var tris := int((m[k] as Dictionary).get("triangles", 0))
		if tris <= 0 or tris > 6000:
			over.append("%s %d" % [k, tris])
	check.call("characters: every exported kind is within 6,000 triangles, the Character screen's model too (21.3)",
		over.is_empty() and m.size() >= 43, "%d kinds; over: %s" % [m.size(), over])
	var off: Array[String] = []
	for k: String in RULEBORN:
		var e: Dictionary = m.get(k, {})
		var h := float(e.get("body_height", 0.0))
		var want := float(e.get("design_height", 1.0))
		if absf(h - want) > want * 0.12:
			off.append("%s %.2f/%.2f" % [k, h, want])
	check.call("characters: each ruleborn stands at 21.6's height, within 12% (Prism Mite and Glass Golem scaled)",
		off.is_empty(), "off: %s" % [off])
	var no_clips: Array[String] = []
	for k: String in RULEBORN:
		var clips: Dictionary = (m.get(k, {}) as Dictionary).get("clips", {})
		for c: String in SHARED_CLIPS:
			if not clips.has(c):
				no_clips.append("%s.%s" % [k, c])
	check.call("characters: each ruleborn has the shared clips and its ability (21.6's animation set)",
		no_clips.is_empty(), "missing: %s" % [no_clips])
	var no_sockets: Array[String] = []
	for k: String in m:
		var names: Array[String] = []
		for s: Dictionary in (m[k] as Dictionary).get("sockets", []):
			names.append(str(s.get("name", "")))
		for s: String in STANDARD_SOCKETS:
			if not names.has(s):
				no_sockets.append("%s.%s" % [k, s])
	check.call("characters: every kind has the standard sockets (head, hands, feet), so a Stray's bundle or a guard's "
		+ "lantern fits any kind (21.6)", no_sockets.is_empty(), "missing: %s" % [no_sockets])
	await _model()
	# The characters in the heist's scene (3D1-AC1-actors), chained here as run.gd is at gdlint's cap.
	await ActorTests.new(tree, check).run()


func _model() -> void:
	var host := Node3D.new()
	tree.root.add_child(host)
	var c := CreatureModel.make(&"featherkin")
	host.add_child(c)
	c.place(Vector3(2.5, 0, 4.5), Vector3.RIGHT)
	var facing := -c.transform.basis.z
	check.call("characters: CreatureModel is made, placed in metres and faces where it is told (front is -Z)",
		c.position.is_equal_approx(Vector3(2.5, 0, 4.5)) and facing.dot(Vector3.RIGHT) > 0.99,
		"facing %s" % facing)
	var mesh := c.skeleton().find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var tris := 0
	for i in mesh.mesh.get_surface_count():
		tris += (mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	check.call("characters: the imported model is the exported one, triangles and bones as the manifest says",
		tris == int(c.info["triangles"]) and c.skeleton().get_bone_count() == int(c.info["bones"]),
		"%d tris, %d bones" % [tris, c.skeleton().get_bone_count()])
	c.play(&"walk")
	var walking := c.player().current_animation == "walk"
	c.play(&"no_such_clip")
	check.call("characters: play takes the design's clip names and falls back to idle",
		walking and c.clip == &"idle" and c.player().get_animation(&"walk").loop_mode == Animation.LOOP_LINEAR
		and c.player().get_animation(&"ko").loop_mode == Animation.LOOP_NONE)
	c.set_expression(&"startled")
	check.call("characters: an expression is held over a breathing stand",
		c.player().current_animation == "expr_startled")
	c.set_expression(&"")
	c.set_form(&"hush")
	var hush := float(c.material().get_shader_parameter("hush")) == 1.0 and c.socket(&"head_top").get_child_count() > 0
	c.set_form(&"spark")
	var spark := float(c.material().get_shader_parameter("spark")) == 1.0 \
		and float(c.material().get_shader_parameter("hush")) == 0.0
	c.set_form(&"echo")
	var echo := c.get_node_or_null("echo") != null
	c.set_form(&"base")
	await tree.process_frame
	check.call("characters: the forms are Hush (midnight, with a charm), Spark (lit, embers) and Echo (a twin), and "
		+ "base clears them (21.6)", hush and spark and echo and c.get_node_or_null("echo") == null)
	c.set_guard(true)
	await tree.process_frame
	var chest := c.socket(&"chest")
	var gear := chest.get_node_or_null("guard_gear") as MeshInstance3D if chest != null else null
	# The sash and the lantern are one mesh (one draw call, AC1-R5): each part is found in it by its colour.
	var cols: Array = Array(gear.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]) if gear != null else []
	var has := func(want: Color) -> bool:
		var w := want.srgb_to_linear()
		return cols.any(func(k: Color) -> bool: return absf(k.r - w.r) + absf(k.g - w.g) + absf(k.b - w.b) < 0.02)
	var lamp := gear if has.call(CreatureGear.LANTERN_GLOW) else null
	var sash: bool = has.call(CreatureGear.SASH)
	# The lantern hangs from a crook over the head, so a guard is told by its light at the heist's 40 px.
	var top := (lamp.global_transform * lamp.get_aabb()).end.y if lamp != null else 0.0
	var over_head := top > c.socket(&"head_top").global_position.y
	c.set_night(true)
	var red_at_night: bool = (c.material().get_shader_parameter("rim_colour") as Color).r > 0.9 \
		and c.material().get_shader_parameter("far_rim_colour") == CreatureModel.GUARD_RIM
	c.set_night(false, Color.GREEN)
	var guard_kept := (c.material().get_shader_parameter("rim_colour") as Color).is_equal_approx(CreatureModel.GUARD_RIM)
	c.set_night(false)
	check.call("characters: a guard's red rim holds by night and small on screen, so it is told from the crew (21.6)",
		red_at_night and guard_kept)
	c.set_guard(false)
	await tree.process_frame
	check.call("characters: as a guard a ruleborn wears a sash and carries a lantern on a crook over its head, on its "
		+ "own bones, and takes them off (21.6)", sash and over_head and chest.get_node_or_null("guard_gear") == null,
		"sash %s, lantern top %.2f over head %s" % [sash, top, over_head])
	c.set_night(false, Color.GREEN)
	var side_rim := (c.material().get_shader_parameter("rim_colour") as Color).is_equal_approx(Color.GREEN)
	c.set_night(false)
	check.call("characters: a crew member's rim takes its side's colour by day",
		side_rim)
	c.set_hero(true)
	var hero := float(c.material().get_shader_parameter("hero")) == 1.0
	c.set_hero(false)
	check.call("characters: the hero view is a switch on the same material (the Character screen's model is the "
		+ "world's, 21.3)", hero and float(c.material().get_shader_parameter("hero")) == 0.0)
	host.queue_free()
	_patterns()
	_looks()
	_busts()


# The heist's crew row and Sage disc (02-heist.png): a bust of every ruleborn
# and Sage, framed on its head and chest, cut round, kept once.
func _busts() -> void:
	var unframed: Array[String] = []
	for k: String in RULEBORN + ["archivist", "tinkerer", "gardener", "wanderer", "chronicler", "lamplighter"]:
		var names: Array[String] = []
		for s: Dictionary in (CreatureModel.manifest()[k] as Dictionary).get("sockets", []):
			names.append(str(s.get("name", "")))
		if not (names.has("head_top") and names.has("chest")):
			unframed.append(k)
	var t := CreatureBust.of("glass_golem", "guard", Color.ORANGE)
	var kept := CreatureBust.of("glassgolem", "guard", Color.ORANGE) == t and CreatureBust.of("glassgolem") != t
	check.call("characters: every ruleborn's and Sage's bust is framed on its head and chest, one texture per kind, "
		+ "form and ground", unframed.is_empty() and kept and t.get_width() == CreatureBust.SIZE,
		"unframed: %s" % [unframed])
	var schools := {}
	for r: String in ["Scout", "Breaker", "Carrier", "Warden", "Mender"]:
		schools[str((CreatureModel.manifest()[String(Cast.KIND[r])] as Dictionary).get("school", ""))] = r
	check.call("characters: a heist crew's five roles are five kinds of five schools, so no two share a colour on the "
		+ "grass or in the crew row (02-heist.png)", schools.size() == 5, "schools: %s" % [schools])
	var drawn := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	drawn.fill(Color(0.2, 0.4, 0.9, 0.0))
	drawn.fill_rect(Rect2i(24, 16, 16, 40), Color(0.9, 0.2, 0.2, 1.0))
	var studio: GDScript = load("res://world/creature_bust_studio.gd")
	var lit: Image = studio.call("round_cut", drawn.duplicate(), Color.ORANGE)
	var clear: Image = studio.call("round_cut", drawn, Color.TRANSPARENT)
	var mid := CreatureBust.SIZE / 2
	check.call("characters: a bust is cut round, the figure over its lit ground, or clear behind it",
		lit.get_pixel(0, 0).a == 0.0 and lit.get_pixel(mid, 8).a == 1.0 and lit.get_pixel(mid, 8).g > 0.5
		and clear.get_pixel(mid, 8).a == 0.0 and clear.get_pixel(mid, mid).r > 0.8)


# §21.6: a form "changes a ruleborn's pattern, glow and one accessory": each
# ruleborn's pattern is its own (shape and scale), not one shared recolour.
func _patterns() -> void:
	var seen := {}
	var missing: Array[String] = []
	for k: String in RULEBORN:
		if not CreatureModel.FORM_PATTERN.has(k):
			missing.append(k)
			continue
		seen[str(CreatureModel.FORM_PATTERN[k])] = true
	check.call("characters: each ruleborn's forms draw a pattern of its own (21.6)",
		missing.is_empty() and seen.size() == RULEBORN.size(), "missing %s, %d distinct" % [missing, seen.size()])


# Each kind's correction toward its portrait names the body material's own
# uniforms (a misspelt one would be silently ignored).
func _looks() -> void:
	var names := {}
	var shader := load("res://world/creature.gdshader") as Shader
	for u: Dictionary in RenderingServer.get_shader_parameter_list(shader.get_rid()):
		names[str(u["name"])] = true
	var unknown: Array[String] = []
	for k: String in CreatureModel.LOOK:
		if not CreatureModel.manifest().has(k):
			unknown.append(k)
		for u: String in CreatureModel.LOOK[k]:
			if not names.has(u):
				unknown.append("%s.%s" % [k, u])
	check.call("characters: each kind's portrait correction is a kind and the body material's uniforms",
		unknown.is_empty(), "unknown: %s" % [unknown])
