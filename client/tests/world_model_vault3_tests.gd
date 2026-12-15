class_name WorldModelVault3Tests
extends RefCounted
## 3D1-WM1-vault, M139: the vault's form is modelled, not painted (D40). The
## dome's gold ribs stand proud as raised bands, its tile courses step in the
## geometry, its rim is one even ring with nothing hanging from it, its door
## is a closed disc, and the drum's block joints are cut deep all round its
## front half. WorldModelTests runs these, beside WorldModelVault2Tests.

## The dome's ellipsoid in the game's metres: its middle's height, its radius
## across and its height above the middle (the lid's art, KX_LID and KY_LID).
const DOME_MID := 1.88
const DOME_RX := 1.128
const DOME_RY := 0.806
## The eight ribs' bearings (degrees from +z towards +x).
const RIB0 := 22.5
## The heights of the joints between the dome's tile courses.
const ROW_JOINTS: Array[float] = [2.122, 2.342, 2.519]
## The rim's section height, and the hinge's sector at the back (degrees).
const RIM_Y := 1.903
const HINGE := 20.0
## The door: its middle's height, its half width and half height.
const DOOR_Y := 0.995
const DOOR_W := 0.42
const DOOR_H := 0.6

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	v.free()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tri: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	_vault_ribs_proud(verts, tri)
	_vault_rows_stepped(verts, tri)
	_vault_rim_even(verts, tri)
	_vault_door_closed(verts, tri)
	_vault_joints_cut(verts, tri)
	_vault_rock_outline(verts)


## A bearing (degrees from the door) on the drum's open stone: off the
## buttress at 60 and the strap at 90.
static func _open(a: int) -> bool:
	return absi(a - 60) >= 7 and absi(a - 90) >= 7


static func _bins(verts: PackedVector3Array, tri: PackedInt32Array, y: float) -> PackedFloat32Array:
	return WorldModelVault2Tests.reach_bins(WorldModelVaultTests.section_points(verts, tri, y))


static func _median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var s := a.duplicate()
	s.sort()
	return float(s[s.size() / 2])


## How far a bearing (degrees) is from the nearest rib.
static func _off_rib(b: float) -> float:
	return absf(wrapf(b - RIB0, -22.5, 22.5))


## The ellipsoid's radius across at a height.
static func _dome_r(y: float) -> float:
	var q := (y - DOME_MID) / DOME_RY
	return DOME_RX * sqrt(maxf(0.0, 1.0 - q * q))


## M139 item 2: each gold rib stands at least 0.03 proud of the tiles beside
## it (the median of the bins more than 8 degrees off any rib), at three
## heights up the dome: a raised band, not a painted stripe.
func _vault_ribs_proud(verts: PackedVector3Array, tri: PackedInt32Array) -> void:
	var worst := 1.0
	for y: float in [2.05, 2.25, 2.45]:
		var row := _bins(verts, tri, y)
		var off := []
		for b in 360:
			if _off_rib(b + 0.5) > 8.0 and row[b] > 0.0:
				off.append(row[b])
		var tile := _median(off)
		for k in 8:
			var top := 0.0
			for d in range(-3, 3):
				top = maxf(top, row[posmod(int(RIB0 + 45.0 * k) + d, 360)])
			worst = minf(worst, top - tile)
	check.call("vault (M139 2): the dome's gold ribs stand proud as raised bands",
		worst >= 0.03, "the lowest rib stands %.3f proud of the tiles (needs 0.03)" % worst)


## M139 item 2: the dome's tile courses step in the geometry. Across each joint
## between courses the dome's surface (the median of the bins off the ribs,
## less the ellipsoid's own radius) stands at least 0.012 further out just
## above the joint than just below it: the course above laps over the one
## under it, as the paint shows.
func _vault_rows_stepped(verts: PackedVector3Array, tri: PackedInt32Array) -> void:
	var worst := 1.0
	for j: float in ROW_JOINTS:
		var out := []
		for y: float in [j - 0.014, j + 0.014]:
			var row := _bins(verts, tri, y)
			var off := []
			for b in 360:
				if _off_rib(b + 0.5) > 8.0 and row[b] > 0.0:
					off.append(row[b])
			out.append(_median(off) - _dome_r(y))
		worst = minf(worst, float(out[1]) - float(out[0]))
	check.call("vault (M139 2): the dome's tile courses step in the geometry",
		worst >= 0.012, "the smallest step is %.3f (needs 0.012)" % worst)


## M139 item 1: the dome's rim is one solid, even ring: just above the drum's
## top every bin round it (but the hinge's, at the back) reaches within 0.02
## of the others (its 10th to 90th percentile), with no gap and no fin.
func _vault_rim_even(verts: PackedVector3Array, tri: PackedInt32Array) -> void:
	var row := _bins(verts, tri, RIM_Y)
	var vals := []
	var empty := 0
	for b in 360:
		if absf(wrapf(b + 0.5 - 180.0, -180.0, 180.0)) < HINGE:
			continue
		if row[b] <= 0.0:
			empty += 1
		vals.append(row[b])
	vals.sort()
	var spread := float(vals[int(vals.size() * 0.9)]) - float(vals[int(vals.size() * 0.1)])
	check.call("vault (M139 1): the dome's rim is one solid, even ring",
		empty == 0 and spread <= 0.02, "%d empty bins, spread %.3f (needs 0 and 0.02)" % [empty, spread])


## The farthest-forward point of the mesh on the line through (x, y) along z,
## or -INF where nothing is there.
static func _front_z(verts: PackedVector3Array, tri: PackedInt32Array, faces: Array, x: float, y: float) -> float:
	var best := -INF
	for t: int in faces:
		var a := verts[tri[t]]
		var b := verts[tri[t + 1]]
		var c := verts[tri[t + 2]]
		var d := (b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)
		if absf(d) < 1e-12:
			continue
		var u := ((x - a.x) * (c.y - a.y) - (c.x - a.x) * (y - a.y)) / d
		var w := ((b.x - a.x) * (y - a.y) - (x - a.x) * (b.y - a.y)) / d
		if u < 0.0 or w < 0.0 or u + w > 1.0:
			continue
		best = maxf(best, a.z + u * (b.z - a.z) + w * (c.z - a.z))
	return best


## M139 item 1: the door is a closed disc. Looked at straight from the front,
## over the door's middle (within 0.8 of its ellipse), every line meets the
## door, and no line goes more than 0.08 further in than the door's median
## face: no holes and no crumpled pits. Between neighbouring lines 0.03 apart
## the face moves less than 0.05 in, but at the frame's and the lock's edges:
## at most one pair in twenty.
func _vault_door_closed(verts: PackedVector3Array, tri: PackedInt32Array) -> void:
	var faces := []
	for t in range(0, tri.size(), 3):
		var m := (verts[tri[t]] + verts[tri[t + 1]] + verts[tri[t + 2]]) / 3.0
		if m.z > 0.6 and absf(m.x) < DOOR_W + 0.1 and absf(m.y - DOOR_Y) < DOOR_H + 0.1:
			faces.append(t)
	var grid := {}
	var zs := []
	var step := 0.03
	for i in range(-12, 13):
		for j in range(-17, 18):
			var x := i * step
			var y := DOOR_Y + j * step
			if pow(x / (DOOR_W * 0.8), 2.0) + pow((y - DOOR_Y) / (DOOR_H * 0.8), 2.0) > 1.0:
				continue
			var z := _front_z(verts, tri, faces, x, y)
			grid[Vector2i(i, j)] = z
			if z > -INF:
				zs.append(z)
	var mid := _median(zs)
	var holes := 0
	var rough := 0
	var pairs := 0
	for k: Vector2i in grid:
		var z: float = grid[k]
		if z == -INF or z < mid - 0.08:
			holes += 1
		for n: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if grid.has(k + n) and z > -INF and grid[k + n] > -INF:
				pairs += 1
				if absf(z - float(grid[k + n])) > 0.05:
					rough += 1
	check.call("vault (M139 1): the door is a closed disc, no holes, no pits",
		holes == 0 and rough * 20 <= pairs,
		"%d holes of %d lines, %d rough pairs of %d" % [holes, grid.size(), rough, pairs])


## M139 item 3: the drum's block joints are modelled all round its front half.
## At each course's middle (y 0.7, 1.1, 1.5), on each side between 33 and 100
## degrees from the door, on the open stone (off the buttress at 60 and the
## strap at 90), the stone dips at least 0.025 in at a vertical joint, in
## each course: no course hides all its front joints under them.
func _vault_joints_cut(verts: PackedVector3Array, tri: PackedInt32Array) -> void:
	var worst := 1.0
	for y: float in [0.7, 1.1, 1.5]:
		var row := _bins(verts, tri, y)
		for side: int in [1, -1]:
			var deep := 0.0
			for a in range(33, 100):
				if not _open(a):
					continue
				var b := posmod(side * a, 360)
				var top := 0.0
				for d in range(-5, 6):
					var a2 := a + d
					if _open(a2) and a2 >= 33:
						top = maxf(top, row[posmod(side * a2, 360)])
				deep = maxf(deep, top - row[b])
			worst = minf(worst, deep)
	check.call("vault (M139 3): the drum's block joints are cut round its front half",
		worst >= 0.025, "the shallowest side's deepest joint is %.3f (needs 0.025)" % worst)


## The skirt's apothem at height y: it flares out above y 0.2 to the ledge.
static func _skirt_a(y: float) -> float:
	return 0.79 + 1.2 * maxf(y - 0.2, 0.0)


## M139 item 4 (D40, line 3): the foot reads as rock, not as a dressed slab
## with a straight top. On the seen faces (bearings 30 to 130 degrees from
## the door, both sides), the highest point of the stone on the foot's tile
## band (0.87 to 0.96 out on the square) that stands proud of the skirt's
## octagon varies from bin to bin, and boulders rise well above the course
## top (0.2) in several of them.
func _vault_rock_outline(verts: PackedVector3Array) -> void:
	var tops := PackedFloat32Array()
	tops.resize(20)
	for q: Vector3 in verts:
		if q.y > 0.6:
			continue
		var cheb := maxf(absf(q.x), absf(q.z))
		var o := maxf(cheb, (absf(q.x) + absf(q.z)) * 0.7071)
		if cheb > 0.96 or cheb < 0.87 or o < _skirt_a(q.y) + 0.02:
			continue
		var a := rad_to_deg(atan2(q.x, q.z))
		var b := int(floor((absf(a) - 30.0) / 10.0))
		if b < 0 or b > 9:
			continue
		var i := b + (10 if a < 0.0 else 0)
		tops[i] = maxf(tops[i], q.y)
	var lo := 1.0
	var hi := 0.0
	var high := 0
	for t: float in tops:
		lo = minf(lo, t)
		hi = maxf(hi, t)
		if t >= 0.27:
			high += 1
	check.call("vault (M139 4): the rock foot's outline is broken by boulders",
		hi - lo >= 0.1 and high >= 6,
		"tops %.3f to %.3f, %d of 20 bins at 0.27 or more (needs spread 0.1, 6 bins)" % [lo, hi, high])
