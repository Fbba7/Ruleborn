class_name WorldModelVault2Tests
extends RefCounted
## 3D1-WM1-vault, M138: the vault's drum is laid in regular block courses
## (even height, straight horizontal joints, staggered verticals), its drum
## and dome carry no knife-edged fins, and its rock foot is broken and dark.
## WorldModelTests runs these, beside WorldModelVaultTests.

## The heights the drum's courses are measured at: each course's middle and
## the two joints between them (world metres, the FULL game mesh).
const COURSE_MIDS: Array[float] = [0.7, 1.1, 1.5]
const COURSE_JOINTS: Array[float] = [0.9, 1.3]

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	_vault_courses()
	_vault_no_fins()
	_vault_rock_broken()
	_vault_course_rock()
	_vault_mid_drum_whole()


## The farthest point of a section (from WorldModelVaultTests.section_points)
## from the axis in each one-degree bin round it, from +z towards +x.
static func reach_bins(pts: PackedVector2Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(360)
	for q: Vector2 in pts:
		var b := posmod(int(floor(rad_to_deg(atan2(q.x, q.y)))), 360)
		out[b] = maxf(out[b], q.length())
	return out


## The bins where the drum's stone is in the open: not the door's front, and
## nothing (a buttress, a strap, a sconce) standing proud of the stone, in the
## bin or either side of it: a bin a proud thing's rounded flank crosses is
## not open stone.
static func open_bins(rows: Dictionary) -> Array[int]:
	var mid: PackedFloat32Array = rows[1.1]
	var sorted := Array(mid)
	sorted.sort()
	var stone := float(sorted[sorted.size() / 2])
	var out: Array[int] = []
	for b in 360:
		var a := absf(wrapf(float(b) + 0.5, -180.0, 180.0))
		if a < 45.0:
			continue
		var clear := true
		for y: float in rows:
			for k: int in [-1, 0, 1]:
				var r: float = rows[y][posmod(b + k, 360)]
				if r < stone - 0.1 or r > stone + 0.035:
					clear = false
		if clear:
			out.append(b)
	return out


## The one-degree bins at height y where the stone dips at least 0.015 under
## the highest stone within 8 degrees: a vertical joint. Only open stone counts
## as that stone: a buttress or strap beside a bin is not stone it dips under.
static func dips(row: PackedFloat32Array, bins: Array[int]) -> Dictionary:
	var open := {}
	for b in bins:
		open[b] = true
	var out := {}
	for b in bins:
		var top := 0.0
		for k in range(-8, 9):
			if open.has(posmod(b + k, 360)):
				top = maxf(top, row[posmod(b + k, 360)])
		if row[b] < top - 0.015:
			out[b] = true
	return out


## M138 item 1: the drum's courses are even and its joints straight and
## staggered. On the open stone round the drum (off the door's front, clear
## of the buttresses and straps), the stone at each course joint (y 0.9 and
## 1.3) stands at least 0.02 further in than the middle of the courses it
## parts (0.2 above and below), at nine bins in ten: a joint that runs level
## all round, at an even course height of 0.4. The middle course's vertical
## joints fall where the courses above and below are whole: at most one bin
## in five of its joints is a joint in the course under or over it too.
func _vault_courses() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: Variant = arrays[Mesh.ARRAY_INDEX]
	v.free()
	var rows := {}
	for y: float in COURSE_MIDS + COURSE_JOINTS:
		rows[y] = reach_bins(WorldModelVaultTests.section_points(verts, idx, y))
	var bins := open_bins(rows)
	var level := 0
	for b in bins:
		var good := float(rows[0.9][b]) <= maxf(float(rows[0.7][b]), float(rows[1.1][b])) - 0.02 \
				and float(rows[1.3][b]) <= maxf(float(rows[1.1][b]), float(rows[1.5][b])) - 0.02
		if good:
			level += 1
	var share := float(level) / maxf(bins.size(), 1.0)
	var mid := dips(rows[1.1], bins)
	var below := dips(rows[0.7], bins)
	var above := dips(rows[1.5], bins)
	var shared := 0
	for b: int in mid:
		if below.has(b) or above.has(b):
			shared += 1
	var stagger := float(shared) / maxf(mid.size(), 1.0)
	var ok := bins.size() >= 60 and share >= 0.9 and mid.size() >= 8 and stagger <= 0.2
	check.call("the Vault's drum is laid in even, staggered courses (M138): on its open stone the course joints at "
			+ "0.9 and 1.3 run level, at least 0.02 in from the courses' middles, at nine bins in ten, and "
			+ "the middle course's vertical joints fall on whole stone above and below (3D1-WM1-vault)", ok,
			"open bins %d, level joints %.2f, middle-course joint bins %d, shared with a neighbour %.2f" % [
			bins.size(), share, mid.size(), stagger])


## M138 item 2: no knife-edged shards or thin fins on the drum and the dome.
## On the FULL game mesh, the edges of the drum's stone and the dome's tiles
## (outside the axis' hardware: 0.5 out or more, from the drum's foot to the
## crown) fold by at most 100 degrees: a block's bevel or a tile's step, never
## a crest folded back on itself. At most 2 edges in 100 fold sharper.
func _vault_no_fins() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tri: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	v.free()
	var normal := {}
	var edges := {}
	for t in range(0, tri.size(), 3):
		var a := verts[tri[t]]
		var b := verts[tri[t + 1]]
		var c := verts[tri[t + 2]]
		var n := (b - a).cross(c - a)
		if n.length() < 1e-9:
			continue
		var mid := (a + b + c) / 3.0
		if mid.y < 0.5 or Vector2(mid.x, mid.z).length() < 0.5:
			continue
		normal[t] = n.normalized()
		for e in 3:
			var p := verts[tri[t + e]]
			var q := verts[tri[t + (e + 1) % 3]]
			var key := _edge_key(p, q)
			if not edges.has(key):
				edges[key] = []
			edges[key].append(t)
	# A fin is a ridge: two faces folded more than 100 degrees, standing out
	# (the second face's far corner lies behind the first face). An inside
	# corner folded as hard (where a strap or a block meets the drum's core,
	# mostly hidden behind the block shell) is no fin and is not counted.
	var total := 0
	var sharp := 0
	var corners := 0
	for key: String in edges:
		var ts: Array = edges[key]
		if ts.size() != 2:
			continue
		total += 1
		var na: Vector3 = normal[ts[0]]
		var nb: Vector3 = normal[ts[1]]
		if rad_to_deg(na.angle_to(nb)) <= 100.0:
			continue
		var t0: int = ts[0]
		var t1: int = ts[1]
		var far := _far_corner(verts, tri, t0, t1)
		if na.dot(far - verts[tri[t0]]) < 0.0:
			sharp += 1
		else:
			corners += 1
	var share := float(sharp) / maxf(total, 1.0)
	var ok := total >= 500 and share <= 0.02
	check.call("the Vault's drum and dome carry no knife-edged fins (M138): at most 2 of their edges in 100 are "
			+ "ridges sharper than 100 degrees (3D1-WM1-vault)", ok,
			"edges %d, ridges sharper than 100 degrees %d (%.3f), inside corners %d" % [total, sharp, share, corners])


## The corner of triangle `t1` that is not on the edge it shares with `t0`.
static func _far_corner(verts: PackedVector3Array, tri: PackedInt32Array, t0: int, t1: int) -> Vector3:
	var shared := {}
	for e in 3:
		var p := verts[tri[t0 + e]]
		shared[_edge_key(p, p)] = true
	for e in 3:
		var w := verts[tri[t1 + e]]
		if not shared.has(_edge_key(w, w)):
			return w
	return verts[tri[t1]]


## Two vertices' positions as one key, either order, to the tenth of a
## millimetre: the mesh's split vertices (seams, normals) share it.
static func _edge_key(p: Vector3, q: Vector3) -> String:
	var a := "%d,%d,%d" % [roundi(p.x * 1e4), roundi(p.y * 1e4), roundi(p.z * 1e4)]
	var b := "%d,%d,%d" % [roundi(q.x * 1e4), roundi(q.y * 1e4), roundi(q.z * 1e4)]
	return a + "|" + b if a < b else b + "|" + a


## M138 item 3 (line 3, D40): the rock foot is broken rock, not a pale flat
## stepped slab. Cut at 0.04 above the ground, each face of its outline the
## heist camera sees (the front and both sides; the back keeps its forms
## plain, vault.mjs frontFade) wanders: the points on a face (its middle 1.2)
## stand at least 0.03 further out at the 90th centile than at the 10th, on
## those faces' mean. Its
## face, from 0.02 to 0.09 up, is painted dark: its mean light is at most
## 0.36, near the ground's rock, not the dressed course's pale stone.
func _vault_rock_broken() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var pts := WorldModelVaultTests.section_points(verts, arrays[Mesh.ARRAY_INDEX], 0.04)
	var paint := (WorldModel.surface_material(v).get_shader_parameter("paint") as Texture2D).get_image()
	v.free()
	if paint.is_compressed():
		paint.decompress()
	var wander := 0.0
	# Faces: +z (the door's), +x and -x; -z is the back.
	for f: int in [0, 2, 3]:
		var out := []
		for q: Vector2 in pts:
			var a := [q.y, -q.y, q.x, -q.x][f] as float
			var b := q.x if f < 2 else q.y
			if a > 0.6 and absf(b) < 0.6:
				out.append(a)
		out.sort()
		if out.size() > 10:
			wander += float(out[out.size() * 9 / 10]) - float(out[out.size() / 10])
	wander /= 3.0
	var light := []
	for i in verts.size():
		var p := verts[i]
		if p.y > 0.02 and p.y < 0.09 and maxf(absf(p.x), absf(p.z)) > 0.86:
			var px := Vector2i(clampi(int(uvs[i].x * paint.get_width()), 0, paint.get_width() - 1),
					clampi(int(uvs[i].y * paint.get_height()), 0, paint.get_height() - 1))
			light.append(paint.get_pixelv(px).get_luminance())
	var tone := WorldModelVaultTests._mean(light)
	var ok := wander >= 0.03 and tone <= 0.36 and light.size() >= 20
	check.call("the Vault's rock foot is broken, dark rock (M138, D40): its outline 0.04 up wanders at least 0.03 "
			+ "along each face the camera sees, and its face from 0.02 to 0.09 up is painted at most 0.36 light (3D1-WM1-vault)",
			ok, "outline wander %.3f, rock light %.3f (%d points)" % [wander, tone, light.size()])


## M138 item 3 (D40): the dressed course on the rock foot read as a pale,
## flat, lavender slab. It is GR1's rock now, dressed: its paint (from 0.1 to
## 0.18 up, on its outer face) is a warm grey, its green at least its blue,
## and at most 0.34 light (the contact test keeps it lighter than the rock's
## lowest band), and its blocks stand proud and sunk, so its face 0.14 up on
## the +x side (no door, no steps) wanders at least 0.04.
func _vault_course_rock() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var pts := WorldModelVaultTests.section_points(verts, arrays[Mesh.ARRAY_INDEX], 0.14)
	var paint := (WorldModel.surface_material(v).get_shader_parameter("paint") as Texture2D).get_image()
	v.free()
	if paint.is_compressed():
		paint.decompress()
	var out := []
	for q: Vector2 in pts:
		if q.x > 0.6 and absf(q.y) < 0.6:
			out.append(q.x)
	out.sort()
	var wander := float(out[out.size() * 9 / 10]) - float(out[out.size() / 10]) if out.size() > 10 else 0.0
	var sum := Color(0, 0, 0)
	var light := []
	for i in verts.size():
		var p := verts[i]
		var ring := maxf(absf(p.x), absf(p.z))
		if p.y > 0.1 and p.y < 0.18 and ring > 0.83 and ring < 0.88:
			var c := paint.get_pixelv(Vector2i(clampi(int(uvs[i].x * paint.get_width()), 0, paint.get_width() - 1),
					clampi(int(uvs[i].y * paint.get_height()), 0, paint.get_height() - 1)))
			sum += c
			light.append(c.get_luminance())
	var tone := WorldModelVaultTests._mean(light)
	var ok := wander >= 0.04 and tone <= 0.34 and sum.g >= sum.b and light.size() >= 20
	check.call("the Vault's dressed course is GR1's rock, broken (M138 item 3, D40): its face is a warm grey (green at "
			+ "least blue) at most 0.34 light, and its blocks stand proud and sunk, its face 0.14 up wandering at least "
			+ "0.04 (3D1-WM1-vault)", ok, "course wander %.3f, light %.3f, rgb %.3f %.3f %.3f (%d points)" % [wander,
			tone, sum.r / maxf(light.size(), 1), sum.g / maxf(light.size(), 1), sum.b / maxf(light.size(), 1),
			light.size()])


## Review of round 11: MID, the level the game draws, has no block shell, so
## its drum is the base's own stone and must stand whole: the core cut behind
## FULL's blocks is FULL's alone. Off the door's front (45 degrees or more from
## +z), every 30-degree bin round the MID drum at its courses' middles (y 1.1
## and 1.5) reaches at least 1.0 from the axis: no bin folded in or empty.
func _vault_mid_drum_whole() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.MID)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: Variant = arrays[Mesh.ARRAY_INDEX]
	v.free()
	var ok := true
	var detail: Array[String] = []
	for y: float in [1.1, 1.5]:
		var row := reach_bins(WorldModelVaultTests.section_points(verts, idx, y))
		var low := 9.0
		for w in 12:
			var a := absf(wrapf(float(w) * 30.0 + 15.0, -180.0, 180.0))
			if a < 45.0:
				continue
			var r := 0.0
			for b in range(w * 30, w * 30 + 30):
				r = maxf(r, row[b])
			low = minf(low, r)
		ok = ok and low >= 1.0
		detail.append("y %.1f least %.3f" % [y, low])
	check.call("the Vault's drum stands whole at MID, the level the game draws: off the door's front every "
			+ "30-degree bin at y 1.1 and 1.5 reaches 1.0 from the axis (3D1-WM1-vault, review)", ok,
			", ".join(detail))
