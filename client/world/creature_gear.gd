class_name CreatureGear
extends RefCounted
## What CreatureModel adds on top of the exported model, built in code
## (§21.11): the soft ground shadow, the Hush form's crescent charm, the Spark
## form's embers, and the guard form's sash and lantern (§21.6: "As guards,
## ruleborn add a sash and a small lantern"; the design draws no guard form,
## so this is ours). Gear is coloured by vertex, drawn with the character's own
## toon material, and sized by the kind's height and chest from the manifest.

## The guard's sash off the rig (the scout's and hero's stages, the portraits).
const SASH := Color("#D63A40")
## The guard's sash in the heist: a saturated magenta, its hue far from the
## carpet's orange-brown so it reads apart by colour, and light enough that the
## heist's dimming does not draw it to near black (M122). Round 20 sets its
## value a step below the carpet's, so the dimmed sash does not land on it (Q3).
const HEIST_SASH := Color("#A6008E")
const SASH_TRIM := Color("#F2C25C")
const BRASS := Color("#C8963E")
const LANTERN_GLOW := Color("#FFD68A")
## The lantern halo's width, in lantern radii, and its disc's cut and segments
## (_halo_disc). Round 17's square quad was 9 radii wide, round 18's disc 7 cut
## at 0.88; round 19 ends it where the glow still lifts the ground (Q3).
const HALO_SPAN := 5.0
const HALO_CUT := 0.82
const HALO_SEGMENTS := 20
const MOON := Color("#DCE6FF")
## The notes' colours (8.1's wheel, as law_fx_links.gd draws them).
const NOTE_HUSH := Color("#5A4A9A")
const NOTE_SPARK := Color("#F07A3C")
const NOTE_ECHO := Color("#3CC6D8")
## §21.3's ink.
const INK := Color("#1A0C14")
const EMBER := Color("#FF8A2A")
# The crew scarf's segments round the neck: at the heist's 40 px a ring of
# eight reads round, and each is drawn three times (body, ink, shadow).
const SCARF_SEGMENTS := 8

static var _blob_shader: Shader = load("res://world/creature_blob.gdshader")
static var _shader: Shader = load("res://world/creature.gdshader")
static var _white: ImageTexture


## The ground shadow under `c`, scaled to its footprint.
static func blob(c: CreatureModel) -> MeshInstance3D:
	var q := QuadMesh.new()
	var r := float(c.info.get("radius", c.height() * 0.32)) * 2.3
	q.size = Vector2(r, r)
	q.orientation = PlaneMesh.FACE_Y
	var m := ShaderMaterial.new()
	m.shader = _blob_shader
	var mi := MeshInstance3D.new()
	mi.name = "blob"
	mi.mesh = q
	mi.material_override = m
	mi.position.y = 0.012
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## A form's one accessory (§21.6: "pattern, glow and one accessory in its
## note's colour"), the note's own symbol from 8.1's wheel hovering over the
## head and turning slowly: Hush's crescent, Spark's star, Echo's ring.
static func form_charm(c: CreatureModel, form: StringName) -> Node3D:
	var at := _anchor(c, &"head_top")
	var st := _tool()
	var r := 0.085 * c.height() / _scale(c)
	match form:
		&"hush":
			_crescent(st, r, r * 0.3, MOON.lerp(NOTE_HUSH, 0.25), 1.0)
		&"spark":
			_star(st, r * 1.1, NOTE_SPARK.lerp(Color.WHITE, 0.25), 1.0)
		_:
			_ring(st, Vector3.ZERO, r * 0.8, r * 0.16, NOTE_ECHO.lerp(Color.WHITE, 0.15), 1.0)
	var mi := _instance(st, String(form) + "_charm")
	mi.position = Vector3(0, r * 1.6, 0)
	at.add_child(mi)
	var tw := mi.create_tween().set_loops()
	tw.tween_property(mi, "rotation:y", TAU, 6.0 if form != &"spark" else 3.5).from(0.0)
	return mi


## Gear hangs on sockets; the holder's "parts" meta lists the nodes to free with it.


## Spark: embers rising from the design's ember sockets (or the head).
static func embers(c: CreatureModel) -> Node3D:
	var holder := Node3D.new()
	holder.name = "spark_embers"
	var points: Array[Node3D] = []
	for s: Dictionary in c.info.get("sockets", []):
		if str(s.get("kind", "")) == "ember" and c.socket(StringName(str(s.get("name", "")))) != null:
			points.append(c.socket(StringName(str(s.get("name", "")))))
	if points.is_empty() and c.socket(&"head_top") != null:
		points.append(c.socket(&"head_top"))
	var h := c.height()
	var parts: Array = []
	for p: Node3D in points:
		var e := CPUParticles3D.new()
		e.amount = 10
		e.lifetime = 1.1
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		e.emission_sphere_radius = 0.03 * h / _scale(c)
		e.direction = Vector3.UP
		e.spread = 25.0
		e.gravity = Vector3(0, 0.35 * h, 0)
		e.initial_velocity_min = 0.05 * h
		e.initial_velocity_max = 0.18 * h
		e.local_coords = true
		e.scale_amount_min = 0.5
		e.scale_amount_max = 1.0
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1.0, 0.85, 0.45, 1.0))
		ramp.set_color(1, Color(EMBER, 0.0))
		e.color_ramp = ramp
		var q := SphereMesh.new()
		q.radius = 0.02 * h / _scale(c)
		q.height = q.radius * 2.0
		q.radial_segments = 6
		q.rings = 3
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true
		m.albedo_color = EMBER
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		q.material = m
		e.mesh = q
		p.add_child(e)
		parts.append(e)
	holder.set_meta("parts", parts)
	c.add_child(holder)
	return holder


## The guard form: a sash over the left shoulder across the chest, with a gold
## trim and a knot, and a small lantern hanging from the right hand.
static func guard_kit(c: CreatureModel) -> Node3D:
	var holder := Node3D.new()
	holder.name = "guard_kit"
	var s := _scale(c)
	var chest := _anchor(c, &"chest")
	# A little outside the chest, so fleece and fur do not swallow it.
	var rad := float(c.info.get("chest_radius", c.height() * 0.22 / s)) * 1.18
	var st := _tool()
	# The sash: a flat band round an ellipse tilted across the body, a little
	# below the chest bone (it shares one mesh with the lantern: one draw call).
	var lift := Vector3(0, -rad * 0.3, 0)
	var n := 16
	var tilt := Basis(Vector3.BACK, 0.62)
	var sash := HEIST_SASH if c.in_scene else SASH
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		for band: Array in [[-0.5, 0.5, sash, 0.0], [0.5, 0.64, SASH_TRIM, 0.4], [-0.64, -0.5, SASH_TRIM, 0.4],
				[0.64, 0.72, INK, 0.0], [-0.72, -0.64, INK, 0.0]]:
			# Never narrower than a set share of the height: on the small kinds
			# a chest-wide band is a pixel at the heist's 40 px.
			var w := maxf(rad * 0.56, 0.08 * c.height() / s)
			var p00 := lift + tilt * Vector3(cos(a0) * rad * 1.08, float(band[0]) * w, sin(a0) * rad * 1.02)
			var p01 := lift + tilt * Vector3(cos(a0) * rad * 1.08, float(band[1]) * w, sin(a0) * rad * 1.02)
			var p10 := lift + tilt * Vector3(cos(a1) * rad * 1.08, float(band[0]) * w, sin(a1) * rad * 1.02)
			var p11 := lift + tilt * Vector3(cos(a1) * rad * 1.08, float(band[1]) * w, sin(a1) * rad * 1.02)
			var n0 := (tilt * Vector3(cos(a0), 0, sin(a0))).normalized()
			var n1 := (tilt * Vector3(cos(a1), 0, sin(a1))).normalized()
			_quad(st, [p00, p10, p11, p01], [n0, n1, n1, n0], band[2] as Color, float(band[3]), 0.0)
	# A knot on the front.
	_ball(st, lift + tilt * Vector3(rad * 0.25, -rad * 0.05, rad * 1.04), rad * 0.16, sash.darkened(0.15), 0.0, 0.0,
		3, 4)
	# The lantern on a crook staff at the right hand, hung above the head (a
	# watchman's lamp): at the heist's 40 px a guard is told by its light and
	# by the staff in its silhouette, in black as in colour.
	_crook_lantern(c, st)
	var gear := _instance(st, "guard_gear")
	# No small-size lift on the gear: the far value step would raise the heist
	# sash and staff to the carpet's mid-tone (Q3), and the lantern and gold
	# trim are light enough without it. Off the rig the gear keeps main's look.
	if c.in_scene:
		(gear.material_override as ShaderMaterial).set_shader_parameter("far_value", 0.0)
	chest.add_child(gear)
	var lr := 0.085 * c.height() / s
	# A soft halo, so the lantern reads at the heist's scale (a guard is found by its light).
	var halo := MeshInstance3D.new()
	halo.name = "Halo"
	halo.mesh = _halo_disc(lr * HALO_SPAN)
	var hm := ShaderMaterial.new()
	hm.shader = _blob_shader
	hm.set_shader_parameter("face_camera", true)
	hm.set_shader_parameter("shade", Color(LANTERN_GLOW, 0.7))
	halo.material_override = hm
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position = _lamp_at(c)
	gear.add_child(halo)
	holder.set_meta("parts", [gear])
	c.add_child(holder)
	return holder


## The crew's mark (the heist's accent, scoring line 6): a scarf in the role's
## colour round the neck, spreading into a collar over the shoulders, its ends
## hanging at the front. It is part of the body's own mesh, on the chest bone
## (M113: a mesh of its own was one more draw per crew member), so the body's
## ink outline edges it on grass and stone at the heist's 40 px. A guard wears
## the sash instead; the two never meet on one figure.
static func crew_kit(c: CreatureModel, colour: Color) -> Node3D:
	var holder := Node3D.new()
	holder.name = "crew_kit"
	holder.set_meta("colour", colour)
	var s := _scale(c)
	var rad := float(c.info.get("chest_radius", c.height() * 0.22 / s)) * 1.12
	var st := _tool()
	var w := maxf(rad * 0.55, 0.09 * c.height() / s)
	# One colour on the whole band (M122): round 6 shaded its lower half down
	# to a dark edge, which the heist's light drew to the ground's gray (Q3),
	# and the body's ink outline already edges it.
	# A kind the scene draws dark (the Emberling's coal) lights its scarf a
	# little from within, so the role's colour is not drawn down to the
	# ground's gray with the body (Q3; at 0.31 and up the glow runs hot, so the
	# scarf reads as a lit cloth at the heist's size).
	var glow := float(CreatureModel.SCARF_GLOW.get(String(c.kind), 0.0))
	# and paints it lighter, against the scene's dimming, so its value clears
	# the carpet's mid-tone rather than landing on it.
	colour = colour.lightened(float(CreatureModel.SCARF_LIGHT.get(String(c.kind), 0.0)))
	var n := SCARF_SEGMENTS
	for i in n:
		var a0 := TAU * float(i) / float(n)
		var a1 := TAU * float(i + 1) / float(n)
		var p00 := Vector3(cos(a0) * rad, -0.85 * w, sin(a0) * rad)
		var p01 := Vector3(cos(a0) * rad * 0.96, 0.5 * w, sin(a0) * rad * 0.96)
		var p10 := Vector3(cos(a1) * rad, -0.85 * w, sin(a1) * rad)
		var p11 := Vector3(cos(a1) * rad * 0.96, 0.5 * w, sin(a1) * rad * 0.96)
		var n0 := Vector3(cos(a0), 0.15, sin(a0)).normalized()
		var n1 := Vector3(cos(a1), 0.15, sin(a1)).normalized()
		for k: int in [0, 1, 2, 0, 2, 3]:
			_vertex(st, [p00, p10, p11, p01][k] as Vector3, [n0, n1, n1, n0][k] as Vector3, colour, 0.15, glow)
		# The collar: from the band's top it spreads over the shoulders, so the
		# heist's high camera sees the role's colour round the neck from above,
		# whichever way the figure faces.
		var r_in := rad * 0.96
		var r_out := rad * 1.6
		var y_in := w * 0.5
		var y_out := w * -0.05
		var q00 := Vector3(cos(a0) * r_out, y_out, sin(a0) * r_out)
		var q01 := Vector3(cos(a0) * r_in, y_in, sin(a0) * r_in)
		var q10 := Vector3(cos(a1) * r_out, y_out, sin(a1) * r_out)
		var q11 := Vector3(cos(a1) * r_in, y_in, sin(a1) * r_in)
		var m0 := Vector3(cos(a0), 1.4, sin(a0)).normalized()
		var m1 := Vector3(cos(a1), 1.4, sin(a1)).normalized()
		_quad(st, [q00, q10, q11, q01], [m0, m1, m1, m0], colour.lightened(0.3), 0.15, glow)
	# The two ends, hanging at the front (+Z in the export's frame, which the
	# chest bone keeps): broad and slightly apart. Behind, the body hides them.
	for side: float in [-1.0, 1.0]:
		var top := Vector3(side * rad * 0.28, -w * 0.3, rad * 0.98)
		var tip := top + Vector3(side * rad * 0.12, -rad * 1.4, rad * 0.12)
		var x := Vector3(w * 0.5, 0.0, 0.0)
		var out := Vector3(0.0, 0.0, 1.0)
		_quad(st, [top - x, top + x, tip + x, tip - x], [out, out, out, out], colour, 0.15, glow)
	# The body under the band and the collar is not drawn, so the scarf costs
	# no triangles in any pass (M122, rule 6). A point is hidden inside the
	# band (deeper points only lower down, so the high camera looking down the
	# gap at the neck still finds the body) or under the collar's cone, each
	# with a margin so no edge of the cut can show.
	var hidden := func(p: Vector3) -> bool:
		var r := Vector2(p.x, p.z).length()
		if p.y < -0.75 * w:
			return false
		if r < rad * 0.9 and p.y < 0.42 * w - 2.0 * maxf(0.0, rad * 0.9 - r):
			return true
		var under := 0.5 * w - (r - rad * 0.96) / (rad * 0.64) * 0.55 * w
		return r >= rad * 0.97 and r < rad * 1.5 and p.y > 0.0 and p.y < under - 0.1 * w
	holder.set_meta("merged", c.merge_into_body(st.commit_to_arrays(), &"chest", Vector3(0.0, rad * 0.55, 0.0),
		hidden))
	holder.set_meta("parts", [])
	c.add_child(holder)
	return holder


# Where a socket stands at rest, in the chest socket's frame (export units).
static func _rest_from_chest(c: CreatureModel, socket_name: StringName) -> Vector3:
	var sk := c.skeleton()
	var at := {}
	for d: Dictionary in c.info.get("sockets", []):
		at[StringName(str(d.get("name", "")))] = d
	var out := Vector3.ZERO
	for pair: Array in [[socket_name, 1.0], [&"chest", -1.0]]:
		var d: Dictionary = at.get(pair[0], {})
		var idx := sk.find_bone(str(d.get("bone", "")))
		if idx < 0:
			continue
		var off: Array = d.get("offset", [0.0, 0.0, 0.0])
		var p := sk.get_bone_global_rest(idx) * Vector3(float(off[0]), float(off[1]), float(off[2]))
		out += p * float(pair[1])
	return out


# The crook's top, over the head on the lantern hand's side.
static func _crook_top(c: CreatureModel) -> Vector3:
	var s := _scale(c)
	var hand := _rest_from_chest(c, &"hand_R")
	var head := _rest_from_chest(c, &"head_top")
	var side := signf(hand.x) if absf(hand.x) > 0.001 else -1.0
	var rad := float(c.info.get("chest_radius", c.height() * 0.22 / s))
	var x := side * maxf(absf(hand.x) * 1.05, rad * 1.25)
	return Vector3(x, head.y + 0.12 * c.height() / s, hand.z + rad * 0.35)


# The lantern's glowing body, hung from the crook's hook.
static func _lamp_at(c: CreatureModel) -> Vector3:
	var h := c.height() / _scale(c)
	var top := _crook_top(c)
	return top + Vector3(signf(top.x) * 0.07 * h, 0.03 * h - 0.085 * h * 2.5, 0)


# The staff (a dark rod from below the hand to over the head, bent into a
# crook) and the lantern hung from it: brass cap and base, a glowing body.
static func _crook_lantern(c: CreatureModel, st: SurfaceTool) -> void:
	var s := _scale(c)
	var h := c.height() / s
	var top := _crook_top(c)
	var hand := _rest_from_chest(c, &"hand_R")
	var foot := Vector3(top.x, hand.y - 0.18 * h, top.z)
	var r := 0.026 * h
	var wood := Color("#3A2420")
	_rod(st, foot, top, r, wood)
	var hook := top + Vector3(signf(top.x) * 0.07 * h, 0.03 * h, 0)
	_rod(st, top, hook, r, wood)
	var lr := 0.085 * h
	var at := _lamp_at(c) + Vector3(0, lr * 1.9, 0)
	_ball(st, at + Vector3(0, -lr * 1.9, 0), lr, LANTERN_GLOW, 0.0, 1.0, 5, 8)
	_cylinder(st, at + Vector3(0, -lr * 0.95, 0), lr * 0.7, lr * 0.32, BRASS, 0.45)
	_cylinder(st, at + Vector3(0, -lr * 2.85, 0), lr * 0.75, lr * 0.25, BRASS, 0.45)
	_rod(st, hook, at + Vector3(0, -lr * 0.8, 0), r * 0.5, BRASS)


# A round rod from a to b (six sides, capped by its neighbours).
static func _rod(st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	var axis := (b - a).normalized()
	var u := axis.cross(Vector3.FORWARD if absf(axis.z) < 0.9 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var sides := 6
	for j in sides:
		var a0 := TAU * float(j) / float(sides)
		var a1 := TAU * float(j + 1) / float(sides)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		_quad(st, [a + d0 * r, b + d0 * r, b + d1 * r, a + d1 * r], [d0, d0, d1, d1], col, 0.0, 0.0)


## The lantern halo's disc: a fan whose UVs run as a quad's of side `span`
## would, cut at HALO_CUT of its radius, where the blob shader's glow still
## lifts the ground clear of the figure's gray band. A square quad's clear
## corners and faint rim counted as the guard in the mask and showed the ground
## there (M122's Q3); the glow inside is the same.
static func _halo_disc(span: float) -> ArrayMesh:
	var verts := PackedVector3Array([Vector3.ZERO])
	var uvs := PackedVector2Array([Vector2(0.5, 0.5)])
	var normals := PackedVector3Array([Vector3.BACK])
	var idx := PackedInt32Array()
	for i in HALO_SEGMENTS:
		var a := TAU * float(i) / float(HALO_SEGMENTS)
		var d := Vector2(cos(a), sin(a)) * HALO_CUT
		verts.append(Vector3(d.x, d.y, 0.0) * span * 0.5)
		uvs.append(Vector2(0.5, 0.5) + Vector2(d.x, -d.y) * 0.5)
		normals.append(Vector3.BACK)
		idx.append_array([0, 1 + i, 1 + (i + 1) % HALO_SEGMENTS])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


static func _scale(c: CreatureModel) -> float:
	return maxf(0.0001, float(c.info.get("scale", 1.0)))


static func _anchor(c: CreatureModel, socket_name: StringName) -> Node3D:
	var s := c.socket(socket_name)
	return s if s != null else c


static func _tool() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _instance(st: SurfaceTool, node_name: String) -> MeshInstance3D:
	if _white == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(img)
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("atlas", _white)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# Vertex colours are linear in the character material (as the glTF import keeps them).
static func _vertex(st: SurfaceTool, p: Vector3, n: Vector3, col: Color, gloss: float, glow: float) -> void:
	st.set_color(col.srgb_to_linear())
	st.set_normal(n)
	st.set_uv(Vector2(0.5, 0.5))
	st.set_uv2(Vector2(gloss * 0.45, glow))
	st.add_vertex(p)


static func _quad(st: SurfaceTool, p: Array, n: Array, col: Color, gloss: float, glow: float) -> void:
	for k: int in [0, 1, 2, 0, 2, 3]:
		_vertex(st, p[k] as Vector3, n[k] as Vector3, col, gloss, glow)


# A ball of rings × segs quads (fewer for the small knots: a pixel or two at the heist's 40 px).
static func _ball(st: SurfaceTool, at: Vector3, r: float, col: Color, gloss: float, glow: float, rings := 6,
		segs := 10) -> void:
	for i in rings:
		for j in segs:
			var pts: Array = []
			var nrm: Array = []
			for k: Vector2i in [Vector2i(i, j), Vector2i(i, j + 1), Vector2i(i + 1, j + 1), Vector2i(i + 1, j)]:
				var th := PI * float(k.x) / float(rings)
				var ph := TAU * float(k.y) / float(segs)
				var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				pts.append(at + d * r)
				nrm.append(d)
			_quad(st, [pts[0], pts[3], pts[2], pts[1]], [nrm[0], nrm[3], nrm[2], nrm[1]], col, gloss, glow)


# A capped cylinder; each cap is a fan of single triangles (no degenerate halves).
static func _cylinder(st: SurfaceTool, at: Vector3, r: float, h: float, col: Color, gloss: float) -> void:
	var segs := 8
	for j in segs:
		var a0 := TAU * float(j) / float(segs)
		var a1 := TAU * float(j + 1) / float(segs)
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var up := Vector3(0, h * 0.5, 0)
		_quad(st, [at + d0 * r - up, at + d0 * r + up, at + d1 * r + up, at + d1 * r - up], [d0, d0, d1, d1], col, gloss, 0.0)
		for v: Vector3 in [at + up, at + up + d1 * r, at + up + d0 * r]:
			_vertex(st, v, Vector3.UP, col, gloss, 0.0)
		for v: Vector3 in [at - up, at - up + d0 * r, at - up + d1 * r]:
			_vertex(st, v, Vector3.DOWN, col, gloss, 0.0)


static func _ring(st: SurfaceTool, at: Vector3, r: float, t: float, col: Color, glow := 0.0) -> void:
	var segs := 10
	var sides := 5
	for j in segs:
		for k in sides:
			var pts: Array = []
			var nrm: Array = []
			for q: Vector2i in [Vector2i(j, k), Vector2i(j + 1, k), Vector2i(j + 1, k + 1), Vector2i(j, k + 1)]:
				var a := TAU * float(q.x) / float(segs)
				var b := TAU * float(q.y) / float(sides)
				var centre := Vector3(cos(a) * r, sin(a) * r, 0)
				var d := (Vector3(cos(a), sin(a), 0) * cos(b) + Vector3(0, 0, sin(b))).normalized()
				pts.append(at + centre + d * t)
				nrm.append(d)
			_quad(st, pts, nrm, col, 0.45, glow)


# A crescent: a disc of radius r with a disc offset by `bite` cut out, as a thin slab.
static func _crescent(st: SurfaceTool, r: float, bite: float, col: Color, glow: float) -> void:
	var n := 18
	var depth := r * 0.18
	var outer: Array[Vector3] = []
	var inner: Array[Vector3] = []
	for i in n + 1:
		var a := lerpf(-PI * 0.42, PI * 1.42, float(i) / float(n))
		outer.append(Vector3(cos(a) * r, sin(a) * r, 0))
		var p := Vector3(cos(a) * r * 0.78 + bite, sin(a) * r * 0.78, 0)
		inner.append(p)
	for i in n:
		for side: float in [1.0, -1.0]:
			var z := Vector3(0, 0, depth * side)
			var f := Vector3(0, 0, side)
			var quad := [outer[i] + z, outer[i + 1] + z, inner[i + 1] + z, inner[i] + z]
			if side < 0.0:
				quad = [quad[0], quad[3], quad[2], quad[1]]
			_quad(st, quad, [f, f, f, f], col, 0.0, glow)
		var o0 := outer[i].normalized()
		var o1 := outer[i + 1].normalized()
		_quad(st, [outer[i] - Vector3(0, 0, depth), outer[i + 1] - Vector3(0, 0, depth), outer[i + 1] + Vector3(0, 0, depth),
			outer[i] + Vector3(0, 0, depth)], [o0, o1, o1, o0], col, 0.0, glow)


# A five-pointed star with rounded tips (§21.6: no sharp points), as a slab.
static func _star(st: SurfaceTool, r: float, col: Color, glow: float) -> void:
	var n := 30
	var depth := r * 0.22
	var rim: Array[Vector3] = []
	for i in n:
		var a := TAU * float(i) / float(n) + PI / 2.0
		# Five lobes; the cosine's power rounds each tip.
		var lobe := pow(0.5 + 0.5 * cos(a * 5.0 - PI * 2.5), 2.0)
		var rr := r * (0.48 + 0.52 * lobe)
		rim.append(Vector3(cos(a) * rr, sin(a) * rr, 0))
	for i in n:
		var p0 := rim[i]
		var p1 := rim[(i + 1) % n]
		for side: float in [1.0, -1.0]:
			var z := Vector3(0, 0, depth * side)
			var f := Vector3(0, 0, side)
			var tri := [Vector3.ZERO + z * 1.4, p0 + z, p1 + z]
			if side < 0.0:
				tri = [tri[0], tri[2], tri[1]]
			for k: int in [0, 1, 2]:
				_vertex(st, tri[k] as Vector3, f, col, 0.0, glow)
		var e := (p0 + p1).normalized()
		_quad(st, [p0 - Vector3(0, 0, depth), p1 - Vector3(0, 0, depth), p1 + Vector3(0, 0, depth),
			p0 + Vector3(0, 0, depth)], [e, e, e, e], col, 0.0, glow)
