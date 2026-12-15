class_name GroundReliefGridTests
extends RefCounted
## 3D1-GR1-relief (docs/art/3d-quality/phase1-tasks.md, D40) on the play
## grid: the lanes' stones are raised, bevelled geometry under the painted
## ones, and low rocks grow out of the ground at the vault's corners, past
## WM1's foot. The tiles' tops never move and nothing stands tall enough to
## hide a unit. Headless, from the mesh GroundReliefGrid writes.

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var kg := _ground()
	var vault := Vector2(6.5, 6.5)
	var stones := GroundReliefGrid.stones_of(kg, vault)
	var rocks := GroundReliefGrid.rocks_of(kg, vault)
	var tops := _tops(kg)
	var laid := GroundReliefGrid.build(kg, vault)
	_laid(kg, stones, rocks, laid)
	_on_the_lanes(kg, stones, vault)
	_rocks_at_corners(kg, rocks, vault)
	var mesh := kg.terrain.st.commit()
	_low_and_level(kg, mesh, tops)
	_faces_out(mesh)
	_feet_dark(kg, mesh)


## A 12 x 12 open, dry grid; the east third one level up; two lanes run to
## the vault at (6.5, 6.5), one from the west, one from the south across the
## step.
static func _ground() -> KitGround:
	var size := Vector2i(12, 12)
	var heights := PackedByteArray()
	var zeros := PackedByteArray()
	heights.resize(size.x * size.y)
	zeros.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			heights[y * size.x + x] = 1 if x >= 9 else 0
	var kg := KitGround.new(size, heights, zeros, zeros, {}, RealmKit.WET, RealmPalette.of("verdant"))
	kg.trails = [[Vector2(0.5, 6.5), Vector2(6.5, 6.5)], [Vector2(10.5, 11.5), Vector2(6.5, 6.5)]]
	return kg


static func _tops(kg: KitGround) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for y in kg.size.y:
		for x in kg.size.x:
			out.append(kg.top_y(Vector2i(x, y)))
	return out


## The lanes carry raised stones and the vault's corners rocks, and every one
## of them is in the ground's own mesh: 16 triangles a stone, 40 a rock.
func _laid(kg: KitGround, stones: Array, rocks: Array, laid: Vector2i) -> void:
	check.call("the lanes carry raised stones in the mesh (3D1-GR1-relief)",
		stones.size() >= 30 and laid.x == stones.size(), "%d stones" % stones.size())
	check.call("rocks grow out of the ground round the vault (3D1-GR1-relief)",
		rocks.size() >= 6 and laid.y == rocks.size(), "%d rocks" % rocks.size())
	check.call("the stones and rocks are geometry, not paint (3D1-GR1-relief, D40)",
		kg.terrain.triangles == 16 * stones.size() + 40 * rocks.size(),
		"%d triangles" % kg.terrain.triangles)


## Each stone sits where the shader paints a whole stone: within the lane's
## three rows, off the paths, on one level, and clear of the vault's foot.
func _on_the_lanes(kg: KitGround, stones: Array, vault: Vector2) -> void:
	var worst_side := 0.0
	var nearest := 9.0
	var level := true
	for s: Array in stones:
		var c: Vector2 = s[0]
		var d := 9.0
		for seg: Array in kg.trails:
			d = minf(d, KitGround._segment(c, seg[0], seg[1]))
		worst_side = maxf(worst_side, d)
		nearest = minf(nearest, c.distance_to(vault))
		for o: Vector2 in [Vector2(0.125, 0), Vector2(-0.125, 0), Vector2(0, 0.125), Vector2(0, -0.125)]:
			var t := Vector2i(floori(c.x + o.x), floori(c.y + o.y))
			if absf(kg.top_y(t) - float(s[3])) > 0.001:
				level = false
	check.call("the raised stones lie in the lanes' painted rows (3D1-GR1-relief)",
		worst_side <= 0.21, "worst %.3f m off the lane's line" % worst_side)
	check.call("no stone straddles a step in the ground (3D1-GR1-relief)", level)
	check.call("no stone comes inside the vault's own foot (WM1's seam, 3D1-GR1-relief)",
		nearest >= GroundReliefGrid.VAULT_FOOT + GroundReliefGrid.FOOT.x,
		"nearest %.2f m from the vault's centre" % nearest)


## The rocks stand at the vault's diagonal corners, touching WM1's foot but
## never inside it, off the lanes that reach it, low, and clear of the feet
## of a unit standing at any tile's centre.
func _rocks_at_corners(kg: KitGround, rocks: Array, vault: Vector2) -> void:
	var ok := true
	var info := ""
	var room := 9.0
	for r: Array in rocks:
		var c: Vector2 = r[0]
		var radius: float = r[1]
		var d := c - vault
		var diagonal := absf(absf(d.x) - absf(d.y)) < 0.75 * d.length()
		var lane := kg.trail_at(c.x, c.y)
		if d.length() - radius < GroundReliefGrid.VAULT_FOOT - 1e-4 or not diagonal or lane > 0.3 \
				or float(r[2]) > GroundReliefGrid.ROCK_TALL:
			ok = false
			info = "rock at %s, %.2f m tall, lane %.2f" % [c, r[2], lane]
		for y in kg.size.y:
			for x in kg.size.x:
				var t := Vector2(x + 0.5, y + 0.5)
				if t.distance_to(vault) > 0.01:
					room = minf(room, t.distance_to(c) - radius)
	check.call("the vault's rocks stand at its corners, past its foot, off the lanes, low (3D1-GR1-relief)",
		ok, info)
	check.call("no rock comes within a unit's feet of a tile's centre (3D1-GR1-relief, D40)",
		room >= GroundReliefGrid.UNIT_ROOM, "%.2f m at the nearest" % room)


## Every vertex lies between a stone's sunk foot and a rock's crown over its
## own tile's top: the tops themselves never move.
func _low_and_level(kg: KitGround, mesh: ArrayMesh, tops: PackedFloat32Array) -> void:
	var verts: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var lo := 9.0
	var hi := -9.0
	for v in verts:
		var u := v.x + kg.size.x / 2.0
		var w := v.z + kg.size.y / 2.0
		var y := kg.top_y(Vector2i(clampi(floori(u), 0, kg.size.x - 1), clampi(floori(w), 0, kg.size.y - 1)))
		lo = minf(lo, v.y - y)
		hi = maxf(hi, v.y - y)
	check.call("the relief rises at most a rock's height and sinks only a stone's foot (3D1-GR1-relief)",
		lo >= -GroundReliefGrid.SINK - 1e-4 and hi <= GroundReliefGrid.ROCK_TALL + 1e-4,
		"%.3f .. %.3f m" % [lo, hi])
	check.call("the tiles' tops, and so the walkable heights, do not move (3D1-GR1-relief)",
		_tops(kg) == tops)


## Every triangle faces the way its normals point (none is culled from above
## or from the camera's side).
func _faces_out(mesh: ArrayMesh) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var wrong := 0
	for i in range(0, verts.size(), 3):
		var face := (verts[i + 2] - verts[i]).cross(verts[i + 1] - verts[i])
		if face.length() > 1e-9 and face.dot(norms[i] + norms[i + 1] + norms[i + 2]) <= 0.0:
			wrong += 1
	check.call("every stone and rock face points out (3D1-GR1-relief)", wrong == 0,
		"%d of %d face in" % [wrong, verts.size() / 3])


## The feet are darkened in the mesh: the lowest vertices are the darkest.
func _feet_dark(kg: KitGround, mesh: ArrayMesh) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var low := 0.0
	var high := 0.0
	var nl := 0
	var nh := 0
	for i in verts.size():
		var v := verts[i]
		var t := Vector2i(clampi(floori(v.x + kg.size.x / 2.0), 0, kg.size.x - 1),
			clampi(floori(v.z + kg.size.y / 2.0), 0, kg.size.y - 1))
		var up := v.y - kg.top_y(t)
		if up < 0.0:
			low += cols[i].get_luminance()
			nl += 1
		elif up > 0.025:
			high += cols[i].get_luminance()
			nh += 1
	low /= maxf(nl, 1)
	high /= maxf(nh, 1)
	check.call("the stones' and rocks' feet are darkened in the mesh (3D1-GR1-relief)",
		nl > 0 and nh > 0 and low < high * 0.75, "feet %.2f, tops %.2f" % [low, high])
