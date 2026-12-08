class_name LookShadowPatches
extends MultiMeshInstance3D
## The soft dark patches where what stands meets the ground (3D1-LL1-shadows,
## the bar's grounding): one MultiMesh of soft discs under the statics, a
## disc under each of the island's own trees and rocks and one over every
## tile where a building, tree or prop stands.
##
## What stands changes after the island is laid: the view adds its kit
## pieces after it, the heist's pylons fall, and the home redraws its town
## (StageTown, under the view's "Layers") without rebuilding the island. So
## the patches watch what stands, a few times a second, and redraw when any
## of it is placed, moved, swapped or taken away. Each piece's tiles are kept
## by what it is and where it stands, so a redraw reads only what changed.
##
## A sculpted model (WorldModel: the vault) casts no shadow map (D4): it
## carries its own painted contact. The patches lay a soft disc under it and
## a long one thrown away from the sun, as its cast shadow would fall, so it
## sits on the ground as the kit's buildings do.
##
## Each patch is the ground under it lit in full shade by the one toon light
## (toon_light.gdshaderinc, TOON_FULL_SHADE): its colour is that tile's
## ground colour, painted and brushed as the meadow is. So it is the shade a
## cast shadow would leave there, in the realm's and the hour's own hue
## (Emberreach's maroon, a meadow's green-violet), never one navy for every
## realm. Where a real cast shadow lies it keeps that shade's tone, but it is
## a flat disc of the tile's mean colour, so at its middle it smooths the
## ground's own detail (cobbles, flecks) under what stands.
## A building's tile patch also takes back some of the fill in a ring at its
## walls (OCCLUSION, CONTACT_*), darkest there and fading outward, as the
## ground round a building's foot does; a model's footprint patch takes it
## at its middle.

const NAME := "Patches"
## How dense a tile's patch is at most: 1 lays the full cast shade.
const DENSITY := 0.95
## How much of the light a footprint takes back, over the cast shade (the
## ground's own occlusion round what stands): a building's tile patch at its
## walls, a model's footprint patch at its middle. Kept to what leaves the
## ground at least 60% of the lit ground's gray (D26): at 0.22 over the whole
## middle a patch read under half of it, a dark hole.
const OCCLUSION := 0.03
## A building's tile patch is laid in full at its walls, whatever its own
## fade there: from CONTACT_IN metres out from its tile's middle it rises to
## full at CONTACT_WALL (a tile's half-width, where its wall stands), and
## fades out from CONTACT_FADE_FROM to nothing at CONTACT_OUT, past the
## patch's own rim (its quad is drawn that wide, its own disc kept to its
## width). At its middle, hidden under the building, it keeps its own fade.
## M107: with the middle's occlusion cut to 0.06 the buildings in heist_close
## stood on lit ground, the patch only a fifth dense at the walls; a ring out
## to 0.85 m hid under the plinths, a thin line at play zoom.
const CONTACT_IN := 0.3
const CONTACT_WALL := 0.5
const CONTACT_FADE_FROM := 0.55
const CONTACT_OUT := 1.1
## What stands under this height (metres) is a bush, a hedge or a low prop:
## its patch is LOW_WIDTH wide and LOW_DENSITY dense.
const LOW := 1.0
const LOW_WIDTH := 0.75
const LOW_DENSITY := 0.5
## The kit's motions (Geo.Anim, CUSTOM0.w) whose pieces lay no patch: grass,
## reeds, flowers and petals shiver; smoke rises and drops fall. A hand-high
## tuft read as a dark spot on the meadow under its patch (D26).
const NO_PATCH := [8, 9, 10]
## How far, in tiles, a tile with no ground read looks for the nearest one
## that was (the meadow is a radial mesh, so a tile between its rings can
## hold no point of it).
const REACH := 3
## How often what stands is looked over, in seconds.
const EVERY := 0.25
## How high a tile's patch lies over its ground, in metres.
const LIFT := 0.012
## The island's own pieces: drawn with it, never under a patch of their own.
const ISLAND_PIECES := ["Cliffs", "Roots", "Vines", "Scatter", "Falls", "Pools", "PoolStones", "Islets", "Clouds",
	"Mists", NAME]
## What the patches lie on, by name.
const GROUND_PIECES := ["Meadow"]
## A sculpted model's thrown patch: how long it reaches per metre of height
## under the sun's slope, kept between these lengths (metres), and how dense.
## It keeps one density at every hour: thinned under a low sun (to a quarter,
## round 6 of resync 4) it still read as a smudge beside the Vault at
## Emberreach's dusk, since what reads as a thrown shadow is its fade along
## its length (THROWN_FADE), not a thinner pool.
const THROWN_MIN := 0.9
const THROWN_MAX := 2.2
const THROWN_ALPHA := 1.0
## A sculpted model's patches have its cast shadow's shape, not a smudge's
## (send-back of 1 December 2026, 21:05Z: the Vault at Emberreach's dusk):
## the one under it as wide as its footprint and dense out to MODEL_CORE of
## its radius before it softens in one band (a core of a half, squared, still
## read as a blob beside a cast streak).
const MODEL_UNDER := 1.05
const MODEL_CORE := 0.74
## The thrown one is a rounded strip THROWN_ACROSS of the model's width
## across (its dome's, not its plinth's), with a defined edge: dense out to
## THROWN_CORE of its half-width, then soft in a narrow band (at the disc's
## 0.74 it read as a smudge, round 7 of resync 4).
const THROWN_ACROSS := 0.6
const THROWN_CORE := 0.92
## A thrown strip is densest at its caster and thins toward its far end, as
## a shadow fades away from what throws it: from THROWN_FADE_FROM of its
## length out to its far cap it loses THROWN_FADE of its density. An even
## strip read as a blob, not a shadow (round 7 of resync 4).
const THROWN_FADE := 0.85
const THROWN_FADE_FROM := 0.3
## Under a low sun the long cast shadow grounds what stands: the disc under
## it draws down to SPOT_LOW of its size as the sun nears the horizon, or it
## read as a dark halo round Emberreach's dusk pillars (sun at 0.42 high),
## joined to the Vault's thrown strip (round 3 of resync 4). A sun from
## SPOT_HIGH up keeps the full disc: the heist's dusk sun stands at 0.61, and
## even a few hundredths less round the dusk guard's feet left him nearer the
## ground's gray.
const SPOT_LOW := 0.65
const SPOT_HIGH := 0.6

static var _shader: Shader

## The island's own standing scatter: per piece, its foot and then (radius,
## height, 0).
var scatter: Array[Vector3] = []
## Where each patch lies, in the statics' space, as last drawn (the headless
## renderer does not hand a MultiMesh's transforms back).
var laid := PackedVector3Array()
## Each patch's ground colour and density, as last drawn (for the same reason).
var drawn := PackedColorArray()
## Each patch's (length, width, length over width, core), as last drawn: 0
## for the last two is the plain soft disc.
var cut := PackedVector4Array()
## The direction toward the sun (WorldLook.set_hour sets it): a model's
## thrown patch falls away from it.
var sun := Vector3(-0.4, 0.8, 0.45):
	set(v):
		if not v.is_equal_approx(sun):
			sun = v
			_drawn = false
var _statics: Node3D
var _seen := 0
var _drawn := false
var _wait := 0.0
## Per piece as it stands: {"ground": {tile: highest height}, "band": {tile:
## the coloured top's height}, "low": {...}, "high": {...},
## "colour": {tile: [summed rgb, count]}, "paint": {tile: [summed weight, count]}}.
var _tiles := {}


func _init(statics: Node3D, standing: Array[Vector3]) -> void:
	name = NAME
	_statics = statics
	scatter = standing.duplicate()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = shader()
	# Before the other clear ground pieces (a lamp's warm pool, a figure's
	# blob), so they lie over a patch and keep their light; still after the
	# law marks laid under everything (LawFx.UNDER).
	m.render_priority = -1
	material_override = m
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	# An ArrayMesh, not the PlaneMesh itself, so the budget's count can read
	# its length (LookTests.count).
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var quad := ArrayMesh.new()
	quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plane.get_mesh_arrays())
	multimesh.mesh = quad


func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = EVERY
	follow()


## Redraws the patches if what stands has changed since the last look.
func follow() -> void:
	if not is_instance_valid(_statics):
		return
	var pieces := pieces_of(_statics)
	var seen := _signature(pieces)
	if _drawn and seen == _seen:
		return
	_seen = seen
	_drawn = true
	_draw(pieces)


func _draw(pieces: Array[MeshInstance3D]) -> void:
	var kept := {}
	var parts: Array[Dictionary] = []
	for mi in pieces:
		if kind_of(mi) == "model":
			continue
		var key := _key(mi)
		if not _tiles.has(key):
			_tiles[key] = _read(mi, _statics)
		kept[key] = _tiles[key]
		parts.append(_tiles[key])
	# Only what still stands is kept for the next redraw.
	_tiles = kept
	var ground := _ground_of(parts)
	_match(pieces)
	var at: Array[Transform3D] = []
	var alpha: Array[float] = []
	var held: Array[float] = []
	# Per patch, (length over width, core): a disc with the old soft core
	# unless a model's patch sets them.
	var shape: Array[Vector2] = []
	for i in range(0, scatter.size(), 2):
		var r := scatter[i + 1].x * 1.5 + 0.2
		at.append(Transform3D(Basis().scaled(Vector3(r * 2.0, 1, r * 2.0)), scatter[i] + Vector3(0, 0.04, 0)))
		alpha.append(clampf(scatter[i + 1].y / 1.5, 0.45, 1.0))
		held.append(0.0)
		shape.append(Vector2.ZERO)
	for mi in pieces:
		if kind_of(mi) == "model":
			_model(mi, at, alpha, held, shape)
	var size := lerpf(SPOT_LOW, 1.0, smoothstep(0.2, SPOT_HIGH, sun.normalized().y))
	for spot: Vector4 in _spots(parts):
		var d := disc(spot.w, size)
		# Under a figure's own blob, 2 cm up (WorldView._blob), so the
		# figure's contact shadow lies over the patch, not under it.
		# A building's quad is drawn wide enough for its contact ring; its own
		# disc keeps its width (its half-width, negative, in the custom data).
		# A bush's soft contact takes no ring (D26).
		var ringed := spot.w >= LOW
		var quad := maxf(d.x, CONTACT_OUT * 2.0) if ringed else d.x
		at.append(Transform3D(Basis().scaled(Vector3(quad, 1, quad)), Vector3(spot.x, spot.y + LIFT, spot.z)))
		alpha.append(d.y)
		held.append(OCCLUSION if ringed else 0.0)
		shape.append(Vector2(-d.x * 0.5, 0.0) if ringed else Vector2.ZERO)
	multimesh.instance_count = at.size()
	laid.resize(at.size())
	drawn.resize(at.size())
	cut.resize(at.size())
	for i in at.size():
		multimesh.set_instance_transform(i, at[i])
		laid[i] = at[i].origin
		var key := Vector2i(floori(at[i].origin.x), floori(at[i].origin.z))
		var g: Array = colour_at(ground, key)
		var c: Color = g[0]
		c.a = clampf(alpha[i], 0.0, 1.0)
		multimesh.set_instance_color(i, c)
		drawn[i] = c
		multimesh.set_instance_custom_data(i, Color(g[1], held[i], shape[i].x, shape[i].y))
		# A ringed building's disc: its own width, not its wider quad's.
		var own := -shape[i].x * 2.0 if shape[i].x < 0.0 else 0.0
		cut[i] = Vector4(own if own > 0.0 else at[i].basis.x.length(), own if own > 0.0 else at[i].basis.z.length(),
			maxf(shape[i].x, 0.0), shape[i].y)
	visible = not at.is_empty()


## A tile's patch, (width in metres, density), for what stands `tall`
## metres there, at `size` of its full width (a low sun's). A bush or hedge
## (under LOW metres) keeps a small soft contact: it throws its own shadow
## in the bush's shape, and a dark disc wider than its tile beside that read
## as a second, random shadow (D26; the owner's R3: "the shadows in big
## buildings are okay but in bushes are weird").
static func disc(tall: float, size: float) -> Vector2:
	if tall < LOW:
		return Vector2(LOW_WIDTH * size, LOW_DENSITY)
	return Vector2((1.3 + 0.45 * clampf(tall / 3.0, 0.0, 1.0)) * size, DENSITY * clampf(0.55 + tall / 3.0, 0.7, 1.0))


## Each tile's top ground: its mean colour and how much of the meadow's
## painted texture shows there, as [Color, weight].
func _ground_of(parts: Array[Dictionary]) -> Dictionary:
	var top := {}
	var sums := {}
	for part in parts:
		for key: Vector2i in part["colour"]:
			var h: float = part["band"][key]
			var c: Array = part["colour"][key]
			var p: Array = part["paint"][key]
			# Two grounds meeting on a tile (the meadow at the grid's edge) both
			# show there; a lower one, under the other, does not.
			if not top.has(key) or h > top[key] + 0.05:
				top[key] = h
				sums[key] = [c[0], c[1], p[0]]
			elif h > top[key] - 0.05:
				sums[key][0] += c[0]
				sums[key][1] += c[1]
				sums[key][2] += p[0]
	var out := {}
	for key: Vector2i in sums:
		var mean: Vector3 = sums[key][0] / float(sums[key][1])
		out[key] = [Color(mean.x, mean.y, mean.z), sums[key][2] / float(sums[key][1])]
	return out


## A tile's ground as [Color, weight]: its own, or else the nearest tile's
## read within REACH, or else the mean of all the ground read. Never one
## fixed colour, which read as a green disc on Emberreach's maroon.
static func colour_at(ground: Dictionary, key: Vector2i) -> Array:
	if ground.has(key):
		return ground[key]
	for r in range(1, REACH + 1):
		var best: Array = []
		var nearest := INF
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var at := key + Vector2i(dx, dz)
				var d := float(dx * dx + dz * dz)
				if ground.has(at) and d < nearest:
					nearest = d
					best = ground[at]
		if not best.is_empty():
			return best
	if ground.is_empty():
		return [Color(0.5, 0.5, 0.5), 0.0]
	var sum := Vector3.ZERO
	var weight := 0.0
	for g: Array in ground.values():
		var c: Color = g[0]
		sum += Vector3(c.r, c.g, c.b)
		weight += float(g[1])
	sum /= float(ground.size())
	return [Color(sum.x, sum.y, sum.z), weight / float(ground.size())]


## The patch material takes the meadow's paint, brush and shade, so a patch
## on it is the meadow's own ground in shade.
func _match(pieces: Array[MeshInstance3D]) -> void:
	var m := material_override as ShaderMaterial
	for mi in pieces:
		if str(mi.name) != "Meadow" or not mi.material_override is ShaderMaterial:
			continue
		var from := mi.material_override as ShaderMaterial
		for uniform: String in ["paint", "world_scale", "brush", "shadow_tint", "shadow_depth"]:
			var v: Variant = from.get_shader_parameter(uniform)
			if v != null:
				m.set_shader_parameter(uniform, v)
		return


## A sculpted model's two patches: a disc under its footprint, and a rounded
## strip from under it away from the sun, as long as the sun is low.
func _model(mi: MeshInstance3D, at: Array[Transform3D], alpha: Array[float], held: Array[float],
		shape: Array[Vector2]) -> void:
	var box := _box(mi, _statics)
	var foot := Vector3(box.get_center().x, box.position.y + LIFT, box.get_center().z)
	var wide := maxf(box.size.x, box.size.z)
	var under := wide * MODEL_UNDER
	at.append(Transform3D(Basis().scaled(Vector3(under, 1, under)), foot))
	alpha.append(1.0)
	held.append(OCCLUSION)
	shape.append(Vector2(1.0, MODEL_CORE))
	var flat := Vector2(sun.x, sun.z)
	if flat.length() < 0.05:
		return
	var away := -flat.normalized()
	var reach := clampf(box.size.y * flat.length() / maxf(sun.y, 0.15), THROWN_MIN, THROWN_MAX)
	var across := wide * THROWN_ACROSS
	# From the model's middle out past its far side by the reach.
	var long := reach + across * 1.1
	# The strip's x along `away`, its z across it; its near cap's middle at
	# the foot, so it starts under the model.
	var x := Vector3(away.x, 0, away.y)
	var b := Basis(x * long, Vector3.UP, Vector3(-away.y, 0, away.x) * across)
	at.append(Transform3D(b, foot + x * (long - across) * 0.5))
	alpha.append(THROWN_ALPHA)
	held.append(0.0)
	shape.append(Vector2(long / across, THROWN_CORE))
	# The model's own painted contact (WorldModel's "Ground") leans away from
	# the realm's table sun; turn it to the sun the world is lit by, as this
	# thrown patch is. Redrawn whenever the sun changes, so it stays turned.
	var ground := mi.get_node_or_null("Ground") as MeshInstance3D
	if ground != null and ground.material_override is ShaderMaterial:
		(ground.material_override as ShaderMaterial).set_shader_parameter("sun", sun.normalized())


## A piece's box in the statics' space.
static func _box(mi: MeshInstance3D, statics: Node3D) -> AABB:
	var into := statics.global_transform.affine_inverse() * mi.global_transform \
		if mi.is_inside_tree() and statics.is_inside_tree() else mi.transform
	return into * mi.get_aabb()


## What the patches lie on or under: the statics' own meshes, and the meshes
## of the view's layers (each layer's, and each of its parts', not deeper:
## the figures standing in a layer move, and carry their own blob).
static func pieces_of(statics: Node3D) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	_keep(statics, out)
	var layers := statics.get_parent().get_node_or_null("Layers") if statics.get_parent() != null else null
	if layers != null:
		_keep(layers, out)
		for layer: Node in layers.get_children():
			_keep(layer, out)
	return out


static func _keep(parent: Node, out: Array[MeshInstance3D]) -> void:
	for node: Node in parent.get_children():
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.is_visible_in_tree() or str(mi.name) in ISLAND_PIECES:
			continue
		var kind := kind_of(mi)
		# What casts no shadow (the home's pulsing selection ring, smoke) is
		# not grounded, and its moving never redraws the patches.
		if kind == "stand" and mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		if kind != "":
			out.append(mi)


## Where `pieces` meet the ground, a tile at a time: (x, ground height, z,
## how tall what stands there is), in the statics' space.
static func spots_of(statics: Node3D, pieces: Array[MeshInstance3D]) -> Array[Vector4]:
	var parts: Array[Dictionary] = []
	for mi in pieces:
		if kind_of(mi) != "model":
			parts.append(_read(mi, statics))
	return _spots(parts)


## A tile counts when something reaches half a metre over its ground and
## starts at it, so a canopy over a tile it does not stand on gets none.
static func _spots(parts: Array[Dictionary]) -> Array[Vector4]:
	var ground := {}
	var low := {}
	var high := {}
	for part in parts:
		for key: Vector2i in part["ground"]:
			ground[key] = maxf(ground.get(key, -INF), part["ground"][key])
		for key: Vector2i in part["low"]:
			low[key] = minf(low.get(key, INF), part["low"][key])
			high[key] = maxf(high.get(key, -INF), part["high"][key])
	var out: Array[Vector4] = []
	for key: Vector2i in high:
		var g: float = ground.get(key, low[key])
		var tall: float = high[key] - g
		if tall > 0.5 and low[key] < g + 0.6:
			out.append(Vector4(key.x + 0.5, g, key.y + 0.5, tall))
	return out


## One piece's tiles: the ground's height on each, or how low and high what
## stands reaches there.
static func _read(mi: MeshInstance3D, statics: Node3D) -> Dictionary:
	var ground := {}
	var low := {}
	var high := {}
	var into := statics.global_transform.affine_inverse() * mi.global_transform \
		if mi.is_inside_tree() and statics.is_inside_tree() else mi.transform
	var colour := {}
	var paint := {}
	var band := {}
	var is_ground := kind_of(mi) == "ground"
	var tint := Color.WHITE
	var painted := 0.0
	var blend := 0.0
	var m := mi.material_override as ShaderMaterial
	if is_ground and m != null:
		if m.get_shader_parameter("tint") is Color:
			tint = m.get_shader_parameter("tint")
		if m.get_shader_parameter("paint") != null:
			var strength: Variant = m.get_shader_parameter("paint_strength")
			painted = strength if strength is float else 1.0
			var b: Variant = m.get_shader_parameter("grid_blend")
			blend = b if b is float else 0.0
	for s in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if is_ground and arrays[Mesh.ARRAY_COLOR] != null \
			else PackedColorArray()
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if is_ground and arrays[Mesh.ARRAY_TEX_UV] != null \
			else PackedVector2Array()
		var motion := PackedFloat32Array()
		if not is_ground and arrays[Mesh.ARRAY_CUSTOM0] is PackedFloat32Array:
			motion = arrays[Mesh.ARRAY_CUSTOM0]
		var moving := motion.size() == verts.size() * 4
		for j in verts.size():
			var v := into * verts[j]
			var key := Vector2i(floori(v.x), floori(v.z))
			if not is_ground:
				if moving and int(motion[j * 4 + 3] + 0.5) in NO_PATCH:
					continue
				low[key] = minf(low.get(key, INF), v.y)
				high[key] = maxf(high.get(key, -INF), v.y)
				continue
			# The ground's height on a tile is its highest point, coloured or not.
			ground[key] = maxf(ground.get(key, -INF), v.y)
			if colours.size() != verts.size():
				continue
			# The top ground's colour: its coloured vertices on the tile within
			# 5 cm of the band's height (`band`), so a lower one (the meadow
			# under the grid) is not what shows.
			var c: Color = colours[j] * tint
			var near := 1.0 - smoothstep(0.0, blend, uvs[j].x) if blend > 0.0 and j < uvs.size() else 0.0
			var w := painted * (1.0 - near)
			if not band.has(key) or v.y > band[key] + 0.05:
				band[key] = v.y
				colour[key] = [Vector3(c.r, c.g, c.b), 1]
				paint[key] = [w, 1]
			elif v.y > band[key] - 0.05:
				colour[key][0] += Vector3(c.r, c.g, c.b)
				colour[key][1] += 1
				paint[key][0] += w
				paint[key][1] += 1
	return {"ground": ground, "band": band, "low": low, "high": high, "colour": colour, "paint": paint}


## "ground" for what the patches lie on, "stand" for what they lie under,
## "model" for a sculpted model (its own patches), "" for neither (water,
## see-through pieces, the island's own pieces).
static func kind_of(mi: MeshInstance3D) -> String:
	if str(mi.name) in GROUND_PIECES:
		return "ground"
	if mi.has_meta("model"):
		return "model"
	var m := mi.material_override as ShaderMaterial
	if m == null or m.shader == null:
		return ""
	var path := m.shader.resource_path
	if path.contains("ground"):
		return "ground"
	if path.contains("toon") and not path.contains("clear"):
		return "stand"
	return ""


## A piece as it stands now: which node, which mesh, where, and how it reads
## (a hash, not a formatted string: it is read for every piece at each look).
## Before the island joins the tree a piece's own transform stands in for its
## global one (which would read as the identity, with an error).
static func _key(mi: MeshInstance3D) -> int:
	var at := mi.global_transform if mi.is_inside_tree() else mi.transform
	return hash([mi.get_instance_id(), mi.mesh.get_rid().get_id(), at, kind_of(mi)])


static func _signature(pieces: Array[MeshInstance3D]) -> int:
	var keys := PackedInt64Array()
	keys.resize(pieces.size())
	for i in pieces.size():
		keys[i] = _key(pieces[i])
	return hash(keys)


static func shader() -> Shader:
	if _shader != null:
		return _shader
	_shader = Shader.new()
	_shader.code = """shader_type spatial;
render_mode blend_mix, specular_disabled, cull_disabled, depth_draw_never, shadows_disabled;
// LookShadowPatches.THROWN_FADE and THROWN_FADE_FROM.
const float THROWN_FADE = {fade};
const float THROWN_FADE_FROM = {fade_from};
// LookShadowPatches.CONTACT_*.
const float CONTACT_IN = {contact_in};
const float CONTACT_WALL = {contact_wall};
const float CONTACT_FADE_FROM = {contact_fade_from};
const float CONTACT_OUT = {contact_out};
// A soft disc of the ground under it, lit in full shade by the one toon
// light: densest at the middle, gone at the rim, so over open ground it lays
// the shade a cast shadow would, and over a cast shadow it keeps that
// shade's tone (as a flat disc of the tile's mean colour). (Multiplied
// blending draws nothing under the Compatibility renderer, so the disc is
// mixed in by its alpha.)
#define TOON_FULL_SHADE
#include "res://world/toon_light.gdshaderinc"
#include "res://world/look_brush.gdshaderinc"

// The meadow's paint and brush (LookShadowPatches._match), so a patch on it
// is the meadow's own painted ground.
uniform sampler2D paint : source_color, filter_linear_mipmap, repeat_enable;
uniform float world_scale = 4.2;
uniform float brush = 0.0;

varying vec3 world_pos;
// x: how much of the paint shows on this tile; y: how much light the
// ground under what stands takes back at the middle.
varying vec2 ground;
// x: the patch's length over its width (a rounded strip; 1 is a disc);
// y: how far out it stays dense before it softens (a model's cast shape).
varying vec2 shape;
// 1 for the plain soft disc, whose fade is squared so it has no rim; a
// model's shaped patch keeps one soft band at its edge.
varying float plain;
// A plain disc's quad's half-width, and its own disc's, in metres (a
// building's quad is wider, for its contact ring).
varying float half_wide;
varying float own_half;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ground = INSTANCE_CUSTOM.xy;
	vec2 zw = INSTANCE_CUSTOM.zw;
	shape = vec2(max(zw.x, 1.0), zw.y > 0.0 ? zw.y : 0.15);
	plain = zw.y > 0.0 ? 0.0 : 1.0;
	half_wide = length(MODEL_MATRIX[0].xyz) * 0.5;
	own_half = INSTANCE_CUSTOM.z < 0.0 ? -INSTANCE_CUSTOM.z : half_wide;
}

void fragment() {
	// The distance out from the strip's middle line, in half-widths.
	vec2 q = (UV - vec2(0.5)) * 2.0 * vec2(shape.x, 1.0);
	float r = length(vec2(max(abs(q.x) - (shape.x - 1.0), 0.0), q.y));
	float a = (1.0 - smoothstep(shape.y, 1.0, r));
	if (plain > 0.5) {
		// Its own disc, inside its quad.
		a = 1.0 - smoothstep(shape.y, 1.0, r * half_wide / own_half);
		a *= a;
	}
	// A thrown strip (longer than wide) fades along its length away from its
	// caster: its UV.x runs from its near cap (0) to its far one (1).
	if (shape.x > 1.01) {
		a *= 1.0 - THROWN_FADE * smoothstep(THROWN_FADE_FROM, 1.0, UV.x);
	}
	float p = texture(paint, world_pos.xz / world_scale).r;
	vec3 albedo = COLOR.rgb * mix(1.0, p * 1.25, ground.x);
	if (brush > 0.0) {
		albedo = look_brush(albedo, world_pos.xz, brush);
	}
	if (plain > 0.5) {
		// A building's tile patch: a ring at its walls, in metres.
		float d = r * half_wide;
		float ring = smoothstep(CONTACT_IN, CONTACT_WALL, d) * (1.0 - smoothstep(CONTACT_FADE_FROM, CONTACT_OUT, d));
		ring *= step(0.001, ground.y);
		albedo *= 1.0 - ground.y * ring;
		a = max(a, ring);
	} else {
		albedo *= 1.0 - ground.y * (1.0 - smoothstep(0.0, 0.7, r));
	}
	ALBEDO = saturated(albedo);
	ALPHA = COLOR.a * a;
}
""".format({"fade": "%.3f" % THROWN_FADE, "fade_from": "%.3f" % THROWN_FADE_FROM,
		"contact_in": "%.3f" % CONTACT_IN, "contact_wall": "%.3f" % CONTACT_WALL,
		"contact_fade_from": "%.3f" % CONTACT_FADE_FROM, "contact_out": "%.3f" % CONTACT_OUT})
	return _shader
