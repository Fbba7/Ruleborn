class_name GroundReliefGridTests
extends RefCounted
## 3D1-GR1-relief (docs/art/3d-quality/phase1-tasks.md, D40) on the play
## grid: the lanes' stones and the gravel paths' cobbles are raised, bevelled
## geometry under the painted ones, and low rocks grow out of the blocked
## ground round the vault, outside WM1's rounded square. The tiles' tops never
## move and nothing stands tall enough to hide a unit. Headless, from the mesh
## GroundReliefGrid writes.

## The test ground's blocked tiles: the vault's neighbours but (6, 5).
const BLOCKED: Array[Vector2i] = [Vector2i(5, 5), Vector2i(7, 5), Vector2i(5, 6), Vector2i(7, 6),
	Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7)]
## WM1-R24's rounded square: nothing of a rock comes within this
## Chebyshev distance of the vault tile's centre (its edge 0.925).
const SQUARE := 0.9

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var kg := _ground()
	var vault := Vector2(6.5, 6.5)
	var stones := GroundReliefGrid.stones_of(kg, vault)
	var cobbles := GroundReliefGrid.cobbles_of(kg, vault)
	var rocks := GroundReliefGrid.rocks_of(kg, vault)
	var tops := _tops(kg)
	var relief := Geo.new()
	relief.skip_down = true
	var ground := kg.terrain.triangles
	var laid := GroundReliefGrid.build(kg, relief, vault)
	_laid(relief, stones, cobbles, rocks, laid)
	check.call("the relief leaves the ground's own mesh as it was (3D1-GR1-relief, the play grid)",
		kg.terrain.triangles == ground, "%d triangles, %d before" % [kg.terrain.triangles, ground])
	check.call("the relief stands still, with no contact shade (3D1-GR1-relief)",
		_still(relief), "the relief's CUSTOM0")
	_on_the_lanes(kg, stones, vault)
	_on_the_paths(kg, cobbles, stones)
	_rocks_at_corners(kg, rocks, vault)
	_rocks_outside_the_square(vault)
	var mesh := relief.st.commit()
	_low_and_level(kg, mesh, tops)
	_faces_out(mesh)
	_feet_dark(kg, mesh)


## A 12 x 12 open, dry grid; the east third one level up; two lanes run to
## the vault at (6.5, 6.5), one from the west, one from the south across the
## step. A gravel path bends from (1, 2) east to (5, 2) and south to (5, 4).
## The vault's neighbours are blocked (buildings' footprints and aprons, as
## RealmKit marks them), all but the tile north of it, which stays walkable.
## `bare` leaves out the lanes and the path, so the relief is the rocks alone.
static func _ground(bare := false) -> KitGround:
	var size := Vector2i(12, 12)
	var heights := PackedByteArray()
	var surfaces := PackedByteArray()
	var zeros := PackedByteArray()
	heights.resize(size.x * size.y)
	surfaces.resize(size.x * size.y)
	zeros.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			heights[y * size.x + x] = 1 if x >= 9 else 0
			if not bare and ((y == 2 and x >= 1 and x <= 5) or (x == 5 and y >= 2 and y <= 4)):
				surfaces[y * size.x + x] = KitGround.GRAVEL
	var blocked := {}
	for t: Vector2i in BLOCKED:
		blocked[t] = true
	var kg := KitGround.new(size, heights, surfaces, zeros, blocked, RealmKit.WET, RealmPalette.of("verdant"))
	if not bare:
		kg.trails = [[Vector2(0.5, 6.5), Vector2(6.5, 6.5)], [Vector2(10.5, 11.5), Vector2(6.5, 6.5)]]
	return kg


static func _tops(kg: KitGround) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for y in kg.size.y:
		for x in kg.size.x:
			out.append(kg.top_y(Vector2i(x, y)))
	return out


## The lanes carry raised stones, the paths cobbles and the vault's corners
## rocks, and every one of them is in the relief's mesh: 16 triangles a
## stone, 13 a cobble, 40 a rock.
func _laid(relief: Geo, stones: Array, cobbles: Array, rocks: Array, laid: Vector3i) -> void:
	check.call("the lanes carry raised stones in the mesh (3D1-GR1-relief)",
		stones.size() >= 30 and laid.x == stones.size(), "%d stones" % stones.size())
	check.call("the gravel paths carry raised cobbles in the mesh (3D1-GR1-relief, D40)",
		cobbles.size() >= 20 and laid.y == cobbles.size(), "%d cobbles" % cobbles.size())
	check.call("rocks grow out of the ground round the vault (3D1-GR1-relief)",
		rocks.size() >= 6 and laid.z == rocks.size(), "%d rocks" % rocks.size())
	check.call("the stones, cobbles and rocks are geometry, not paint (3D1-GR1-relief, D40)",
		relief.triangles == 16 * stones.size() + 13 * cobbles.size() + 40 * rocks.size(),
		"%d triangles" % relief.triangles)


## Every vertex of the relief is still (kind 0) with its foot far below, so
## the toon shader neither sways it nor shades it again at its foot.
static func _still(relief: Geo) -> bool:
	var arrays := relief.st.commit_to_arrays()
	var customs: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
	if customs.is_empty():
		return false
	for i in customs.size() / 4:
		if customs[i * 4 + 3] != 0.0 or customs[i * 4 + 1] > -100.0:
			return false
	return true


## Each cobble sits on the painted ribbon of a path tile, its whole foot on
## one level, off the vault's foot, and never on a lane's stone.
func _on_the_paths(kg: KitGround, cobbles: Array, stones: Array) -> void:
	var ok := true
	var info := ""
	var crowded := 9.0
	for c: Array in cobbles:
		var p: Vector2 = c[0]
		var t := Vector2i(floori(p.x), floori(p.y))
		if kg.path_at(p.x, p.y) < 0.5 or kg.path_at(t.x + 0.5, t.y + 0.5) < 0.95 \
				or absf(kg.top_y(t) - float(c[3])) > 0.001:
			ok = false
			info = "cobble at %s, path %.2f" % [p, kg.path_at(p.x, p.y)]
		for s: Array in stones:
			crowded = minf(crowded, p.distance_to(s[0]))
	check.call("the cobbles lie on the paths' painted ribbon, on one level (3D1-GR1-relief)", ok, info)
	check.call("no cobble lies on a lane's stone (3D1-GR1-relief)", crowded >= 0.2,
		"nearest %.2f m" % crowded)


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
## never inside it, off the lanes that reach it, low, on blocked tiles (never
## a walkable neighbour of the vault, M133), and clear of the feet of a unit
## standing at any tile's centre.
func _rocks_at_corners(kg: KitGround, rocks: Array, vault: Vector2) -> void:
	var ok := true
	var info := ""
	var room := 9.0
	var walkable := ""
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
		var on := Vector2i(floori(c.x), floori(c.y))
		if not on in BLOCKED:
			walkable = "rock at %s on walkable tile %s" % [c, on]
		for y in kg.size.y:
			for x in kg.size.x:
				var t := Vector2(x + 0.5, y + 0.5)
				if t.distance_to(vault) > 0.01:
					room = minf(room, t.distance_to(c) - radius)
	check.call("the vault's rocks stand at its corners, past its foot, off the lanes, low (3D1-GR1-relief)",
		ok, info)
	check.call("no rock comes within a unit's feet of a tile's centre (3D1-GR1-relief, D40)",
		room >= GroundReliefGrid.UNIT_ROOM, "%.2f m at the nearest" % room)
	check.call("each rock stands on a blocked tile, not a walkable neighbour of the vault (M133, M135)",
		walkable.is_empty(), walkable)


## Every vertex of every rock, its flared skirt too, keeps outside WM1-R24's
## rounded square (Chebyshev 0.90 from the vault tile's centre) and on
## blocked tiles. From the mesh of the rocks alone, on the bare ground.
func _rocks_outside_the_square(vault: Vector2) -> void:
	var kg := _ground(true)
	var relief := Geo.new()
	relief.skip_down = true
	var laid := GroundReliefGrid.build(kg, relief, vault)
	var verts: PackedVector3Array = relief.st.commit().surface_get_arrays(0)[Mesh.ARRAY_VERTEX] \
		if relief.triangles > 0 else PackedVector3Array()
	var nearest := 9.0
	var off := ""
	for v in verts:
		var u := v.x + kg.size.x / 2.0
		var w := v.z + kg.size.y / 2.0
		nearest = minf(nearest, maxf(absf(u - vault.x), absf(w - vault.y)))
		var t := Vector2i(floori(u), floori(w))
		if not t in BLOCKED:
			off = "a rock's vertex at (%.2f, %.2f) on walkable tile %s" % [u, w, t]
	check.call("the bare ground still grows rocks round the vault (3D1-GR1-relief)",
		laid.z >= 4 and laid.x == 0 and laid.y == 0, "%s laid" % laid)
	check.call("every rock and flare vertex keeps outside WM1-R24's square, Chebyshev >= 0.90 (M135)",
		nearest >= SQUARE, "nearest %.3f from the vault's centre" % nearest)
	check.call("every rock vertex lies on a blocked tile (M133, M135)", off.is_empty(), off)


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
