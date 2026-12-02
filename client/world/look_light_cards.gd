class_name LookLightCards
extends MultiMeshInstance3D
## Windows and lamps lit at dusk and night (3D1-LL1-light): a light card, a
## soft camera-facing disc added over the scene, stands on each glowing part
## of the kit (a window, a lantern, a crystal: the vertex colour's alpha
## under 1, which kit_toon turns to emission). One MultiMesh, one draw call,
## and no full-screen pass; by day the node is hidden and costs nothing.
##
## What stands changes after the island is laid (the view adds its kit, the
## home redraws its town), so the cards follow the statics as the shadow
## patches do (LookShadowPatches.pieces_of), and read each mesh's glows once.

const NAME := "LightCards"
## A vertex glows when its colour's alpha is under this (kit_toon's emission
## is the colour times one minus the alpha).
const GLOW_BELOW := 0.6
## The glowing vertices are gathered into cells this wide (metres): one card
## per cell, at their middle.
const CELL := 0.6
## A card's width (metres), from a lone vertex's to a lit window wall's.
const SIZE_MIN := 0.55
const SIZE_MAX := 1.6
## How strong the cards are at dawn, dusk and night (0 by day: hidden).
const DAWN := 0.2
const DUSK := 0.55
const NIGHT := 1.0
## How often what stands is looked over, in seconds.
const EVERY := 0.25

## The cards' middles, in the statics' space (read by the tests).
var laid := PackedVector3Array()
## 0 by day, DAWN at dawn, DUSK at dusk, NIGHT at night.
var strength := 0.0:
	set(value):
		strength = value
		visible = strength > 0.0 and multimesh.instance_count > 0
		(material_override as ShaderMaterial).set_shader_parameter("strength", strength)

var _statics: Node3D
var _seen := 0
var _drawn := false
var _wait := 0.0
## A mesh's glows in its own space, by its RID: [middle, colour, count] per cell.
static var _by_mesh := {}
## A shader's default glow_from_alpha, by its path.
static var _glow_default := {}


func _init(statics: Node3D) -> void:
	name = NAME
	_statics = statics
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/look_light_card.gdshader")
	m.render_priority = 2
	material_override = m
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	var arrays := plane.get_mesh_arrays()
	var white := PackedColorArray()
	white.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	white.fill(Color.WHITE)
	arrays[Mesh.ARRAY_COLOR] = white
	var quad := ArrayMesh.new()
	quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	multimesh.mesh = quad
	# Cards stand anywhere over the island, and are spread in view space.
	extra_cull_margin = 4.0
	visible = false


func _process(delta: float) -> void:
	if not visible and strength <= 0.0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = EVERY
	follow()


## Redraws the cards if what stands has changed since the last look.
func follow() -> void:
	if not is_instance_valid(_statics):
		return
	var pieces := LookShadowPatches.pieces_of(_statics)
	var seen := LookShadowPatches._signature(pieces)
	if _drawn and seen == _seen:
		return
	_seen = seen
	_drawn = true
	var cells := _cells(pieces, _statics)
	multimesh.instance_count = cells.size()
	laid.resize(cells.size())
	for i in cells.size():
		var cell: Array = cells[i]
		var count: int = cell[2]
		var size := clampf(SIZE_MIN + 0.08 * float(count), SIZE_MIN, SIZE_MAX)
		laid[i] = cell[0]
		multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), cell[0]))
		multimesh.set_instance_color(i, cell[1])
	strength = strength


## Where the glowing parts of `statics` are, one point per glowing vertex,
## in its space (the tests check the cards stand on them).
func glows_of(statics: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	for mi in LookShadowPatches.pieces_of(statics):
		var into := _into(mi, statics)
		for cell: Array in _mesh_glows(mi.mesh):
			out.append(into * (cell[0] as Vector3))
	return out


static func _into(mi: MeshInstance3D, statics: Node3D) -> Transform3D:
	return statics.global_transform.affine_inverse() * mi.global_transform \
		if mi.is_inside_tree() and statics.is_inside_tree() else mi.transform


## The pieces' glows gathered into CELL-wide cells in the statics' space.
static func _cells(pieces: Array[MeshInstance3D], statics: Node3D) -> Array:
	var sums := {}
	for mi in pieces:
		if LookShadowPatches.kind_of(mi) != "stand":
			continue
		var glow := glow_of(mi)
		if glow <= 0.0:
			continue
		var into := _into(mi, statics)
		for g: Array in _mesh_glows(mi.mesh):
			var p := into * (g[0] as Vector3)
			var key := Vector3i((p / CELL).floor())
			var n: int = g[2]
			if not sums.has(key):
				sums[key] = [Vector3.ZERO, Vector3.ZERO, 0]
			sums[key][0] += p * n
			var c: Color = g[1]
			sums[key][1] += Vector3(c.r, c.g, c.b) * n * glow
			sums[key][2] += n
	var out := []
	for key: Vector3i in sums:
		var s: Array = sums[key]
		var n: int = s[2]
		var c: Vector3 = s[1] / n
		out.append([s[0] / n, Color(c.x, c.y, c.z), n])
	return out


## How much a piece's material turns low vertex alpha into light: its
## `glow_from_alpha`, or the shader's default when the material leaves it
## (1 in kit_toon, 0 in toon.gdshader).
static func glow_of(mi: MeshInstance3D) -> float:
	var m := mi.material_override as ShaderMaterial
	if m == null or m.shader == null:
		return 0.0
	var v: Variant = m.get_shader_parameter("glow_from_alpha")
	if v != null:
		return float(v)
	# The renderer's own default reads null on the headless renderer, so the
	# default is read from the shader's source, once per shader.
	var path := m.shader.resource_path
	if not _glow_default.has(path):
		var found := RegEx.create_from_string("uniform\\s+float\\s+glow_from_alpha\\s*=\\s*([0-9.]+)") \
			.search(m.shader.code)
		_glow_default[path] = float(found.get_string(1)) if found != null else 0.0
	return _glow_default[path]


## Forgets the meshes read so far (a new island lays new ones).
static func forget() -> void:
	_by_mesh.clear()


## A mesh's glowing vertices gathered into cells in its own space, read once
## per mesh: [middle, glow colour (its colour times one minus its alpha), count].
static func _mesh_glows(mesh: Mesh) -> Array:
	var id := mesh.get_rid().get_id()
	if _by_mesh.has(id):
		return _by_mesh[id]
	var sums := {}
	for s in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(s)
		if arrays[Mesh.ARRAY_COLOR] == null:
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		if colours.size() != verts.size():
			continue
		for j in verts.size():
			var c := colours[j]
			if c.a >= GLOW_BELOW:
				continue
			var key := Vector3i((verts[j] / CELL).floor())
			if not sums.has(key):
				sums[key] = [Vector3.ZERO, Vector3.ZERO, 0]
			sums[key][0] += verts[j]
			sums[key][1] += Vector3(c.r, c.g, c.b) * (1.0 - c.a)
			sums[key][2] += 1
	var out := []
	for key: Vector3i in sums:
		var s: Array = sums[key]
		var n: int = s[2]
		var c: Vector3 = s[1] / n
		out.append([s[0] / n, Color(c.x, c.y, c.z), n])
	_by_mesh[id] = out
	return out
