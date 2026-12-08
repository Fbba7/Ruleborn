class_name PropModels
## The realm's sculpted trees, rocks and bushes (3D1-KT1-props): modelled,
## painted and baked in advance by tools/art/world/props/export_props.mjs,
## loaded from res://art/world/props/. The kit places them
## (RealmKit.props) and this merges every placed one into a single mesh, so
## all the props of a realm are one draw (21.3).
##
## One bake serves every realm: the mask's first channel is foliage (it takes
## the realm's plant colour), its second is rock (the realm's rock colour);
## bark, blossom and bloom keep their paint. The look is world_model's (D16:
## soft, no steps, no outline).

const DIR := "res://art/world/props/"
const SHADER := preload("res://world/world_model.gdshader")
## The paint was painted in the heart realm's colours: the tint's reference.
const PAINTED_REALM := "heart"

static var _parts: Dictionary = {}
static var _maps: Dictionary = {}


## The parts the file holds: "tree_a", "boulder", "bush", ...
static func parts() -> Array:
	return _load().keys()


static func paint() -> Texture2D:
	return _map(DIR + "props_paint.jpg")


static func mask() -> Texture2D:
	return _map(DIR + "props_mask.png")


## How many triangles one part takes.
static func triangles(part: String) -> int:
	var a: Array = _load().get(part, [])
	return 0 if a.is_empty() else (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3


## The material in `palette`'s colours (a RealmPalette).
static func material(palette: Dictionary) -> ShaderMaterial:
	var ref := RealmPalette.of(PAINTED_REALM)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("paint", paint())
	m.set_shader_parameter("mask", mask())
	m.set_shader_parameter("wall", palette["plant"])
	m.set_shader_parameter("wall_ref", ref["plant"])
	m.set_shader_parameter("roof", palette["rock"])
	m.set_shader_parameter("roof_ref", ref["rock"])
	m.set_shader_parameter("glow", 0.0)
	# The props stand in the meadow, not on a wall: a softer rim.
	m.set_shader_parameter("rim_strength", 0.12)
	return m


## One mesh of every placed prop: `placed` holds {part, pos, yaw, scale}.
## Null when there are none.
static func merged(placed: Array) -> ArrayMesh:
	var src := _load()
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for p: Dictionary in placed:
		var a: Array = src.get(str(p["part"]), [])
		if a.is_empty():
			continue
		var rot := Basis(Vector3.UP, float(p["yaw"]))
		var xf := Transform3D(rot.scaled(Vector3.ONE * float(p["scale"])), p["pos"])
		var base := verts.size()
		for v: Vector3 in a[Mesh.ARRAY_VERTEX]:
			verts.append(xf * v)
		for n: Vector3 in a[Mesh.ARRAY_NORMAL]:
			normals.append(rot * n)
		uvs.append_array(a[Mesh.ARRAY_TEX_UV])
		for i: int in a[Mesh.ARRAY_INDEX]:
			idx.append(base + i)
	if idx.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Each part's arrays (vertex, normal, uv, index), loaded once.
static func _load() -> Dictionary:
	if _parts.is_empty():
		var scene := (load(DIR + "props.glb") as PackedScene).instantiate()
		for n: Node in scene.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			var a := mi.mesh.surface_get_arrays(0)
			var keep := []
			keep.resize(Mesh.ARRAY_MAX)
			# The node's own offset, if the exporter gave one, is baked in.
			var xf := mi.transform
			var vs := PackedVector3Array()
			for v: Vector3 in a[Mesh.ARRAY_VERTEX]:
				vs.append(xf * v)
			keep[Mesh.ARRAY_VERTEX] = vs
			keep[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]
			keep[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]
			keep[Mesh.ARRAY_INDEX] = PackedInt32Array(a[Mesh.ARRAY_INDEX])
			_parts[str(mi.name)] = keep
		scene.free()
	return _parts


static func _map(file: String) -> Texture2D:
	if not _maps.has(file):
		_maps[file] = load(file)
	return _maps[file]
