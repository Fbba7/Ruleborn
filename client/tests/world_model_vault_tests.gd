class_name WorldModelVaultTests
extends RefCounted
## 3D1-WM1-vault (D38, D39): the vault's footing and plinth, its dress clear
## of the stone, and the lamp posts the owner called weird on R7 (the kit's
## house lamp, the law pylon and the lantern ward). WorldModelTests runs
## these, beside its own; the helpers and budgets are its.

const VAULT_MID_SHUT := WorldModelTests.VAULT_MID_SHUT

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	_vault_footing()
	_vault_relief()
	_vault_rock_foot()
	_vault_contact()
	_vault_lamp_clear()
	_kit_lamp()
	_lamp_posts()


static func section_reach(mesh: Mesh, y: float, zmax: float) -> float:
	return WorldModelTests.section_reach(mesh, y, zmax)


static func body_tris(model: Node3D) -> int:
	return WorldModelTests.body_tris(model)


## 3D1-WM1-vault (the verifier's lines 1 and 3): the drum shows below its
## dome and the vault stands on a footing. Seen from the side, the dome is at
## most 1.15 times as wide as the drum's own stone just above its skirt (its
## buttresses and sconces, off the side's line, not counted); a square,
## stepped plinth reaches its tile's corners, past the round skirt, so its
## lit corners show under the drum; and the MID level, the one home draws,
## keeps the realm at home within its budget (R18).
func _vault_footing() -> void:
	var ok := true
	var detail := []
	for level: int in [BuildingKit.FULL, BuildingKit.MID]:
		var v := WorldModel.vault(false, "heart", level)
		var dome := 0.0
		var corner := 0.0
		# The drum's wall is cut to tall faces, so it is measured where the
		# faces cross its height, not at its corners.
		var drum := minf(section_reach(v.mesh, 0.7, 0.3), section_reach(v.mesh, 0.9, 0.3))
		for p: Vector3 in v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if p.y > 0.95:
				dome = maxf(dome, absf(p.x))
			if p.y > 0.06 and p.y < 0.22:
				corner = maxf(corner, minf(absf(p.x), absf(p.z)))
		var ratio := dome / drum if drum > 0.0 else 99.0
		var good := ratio <= 1.15 and corner >= 0.84
		if level == BuildingKit.MID:
			good = good and body_tris(v) <= VAULT_MID_SHUT
		ok = ok and good
		detail.append("level %d: dome %.2f, low drum %.2f, ratio %.2f, plinth corner %.2f, tris %d" % [level, dome,
			drum, ratio, corner, body_tris(v)])
		v.free()
	check.call("the Vault's drum shows under its dome (the dome at most 1.15 times the drum's stone above its "
			+ "skirt), it stands on a square stepped plinth whose corners reach past the skirt, and its shut MID "
			+ "level keeps within %d triangles (3D1-WM1-vault, R18)" % VAULT_MID_SHUT, ok, ", ".join(detail))


## Groups of points recessed behind a face of the mesh (D40: joints cut in
## the game mesh, not painted). `axis` is 0 for a face that looks along x,
## 2 for one along z; `side` its sign. Points in the band y0..y1 within
## `along` of the face's middle. The face, at each height (rows 0.02 tall),
## is the farthest point of that row, so a bevel or a battered face is not
## read as a recess; a point counts as recessed when it lies `depth` to
## `deepest` behind its row's face. Returns how many separate runs of
## recessed points the face carries, binned every 0.04 along it.
static func recess_runs(verts: PackedVector3Array, axis: int, side: float, y0: float, y1: float,
		along: float, depth: float, deepest: float) -> int:
	var rows := {}
	var pts: Array[Vector3] = []
	for p: Vector3 in verts:
		var out := (p.x if axis == 0 else p.z) * side
		var t := p.z if axis == 0 else p.x
		if p.y > y0 and p.y < y1 and absf(t) < along and out > 0.4:
			var row := floori(p.y / 0.02)
			pts.append(Vector3(t, out, row))
			rows[row] = maxf(rows.get(row, -1e9), out)
	var bins := {}
	for q: Vector3 in pts:
		var face: float = rows[int(q.z)]
		if q.y < face - depth and q.y > face - deepest:
			bins[floori(q.x / 0.04)] = true
	var runs := 0
	var prev := false
	for b in range(floori(-along / 0.04), floori(along / 0.04) + 1):
		var cur := bins.has(b)
		if cur and not prev:
			runs += 1
		prev = cur
	return runs


## The mesh cut by the plane at height y: points every 0.01 along each
## triangle's cut, as (x, z). A measure on the cut sees the faces, not only
## the vertices the decimation left.
static func section_points(verts: PackedVector3Array, idx: Variant, y: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var tri: PackedInt32Array = idx if idx != null else PackedInt32Array(range(verts.size()))
	for t in range(0, tri.size(), 3):
		var cut: Array[Vector2] = []
		for e in 3:
			var a := verts[tri[t + e]]
			var b := verts[tri[t + (e + 1) % 3]]
			if (a.y - y) * (b.y - y) < 0.0:
				var p := a.lerp(b, (y - a.y) / (b.y - a.y))
				cut.append(Vector2(p.x, p.z))
		if cut.size() == 2:
			var n := maxi(1, ceili(cut[0].distance_to(cut[1]) / 0.01))
			for i in n + 1:
				out.append(cut[0].lerp(cut[1], float(i) / n))
	return out


## How far a section's four faces stand from the vault's axis: on each face
## (points more than 0.6 out, within 0.6 of its middle) the median of its
## points' distance, so a crevice or a corner does not move it; the four
## faces' mean.
static func face_reach(pts: PackedVector2Array) -> float:
	var total := 0.0
	for f in 4:
		var out := []
		for q: Vector2 in pts:
			var a := [q.y, -q.y, q.x, -q.x][f] as float
			var b := q.x if f < 2 else q.y
			if a > 0.6 and absf(b) < 0.6:
				out.append(a)
		out.sort()
		total += float(out[out.size() / 2]) if out.size() > 0 else 0.0
	return total / 4.0


## The farthest a section's points in the angle band a0..a1 (from +z, either
## side) stand from the vault's axis.
static func sector_reach(pts: PackedVector2Array, a0: float, a1: float) -> float:
	var best := 0.0
	for q: Vector2 in pts:
		var a := absf(atan2(q.x, q.y))
		if a > a0 and a < a1:
			best = maxf(best, q.length())
	return best


## 3D1-WM1-vault (D40): no relief is only painted. In the FULL game mesh,
## seen untextured, the plinth's dressed course carries its block joints cut
## into its front and side faces; the drum's stone carries its course joint
## cut into it; and stones stand proud round the door's frame.
func _vault_relief() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var front := recess_runs(verts, 2, 1.0, 0.125, 0.185, 0.6, 0.015, 0.045)
	var side := recess_runs(verts, 0, 1.0, 0.125, 0.185, 0.6, 0.015, 0.045)
	# The drum's upper course joint, at the side between the front buttress
	# and the strap: the stone just above and below it stands farther out.
	# Measured on the mesh's cuts, so a flat face counts where it stands.
	var idx: Variant = arrays[Mesh.ARRAY_INDEX]
	var at_joint := sector_reach(section_points(verts, idx, 1.30), 1.22, 1.42)
	var off_joint := 0.0
	for dy: float in [-0.18, -0.12, 0.12, 0.18]:
		off_joint = maxf(off_joint, sector_reach(section_points(verts, idx, 1.30 + dy), 1.22, 1.42))
	# Above the door's brass frame, inside the top band's gap.
	var keystone := 0.0
	for y: float in [1.79, 1.82, 1.85, 1.87]:
		for q: Vector2 in section_points(verts, idx, y):
			if absf(q.x) < 0.15:
				keystone = maxf(keystone, q.y)
	var drum_cut := off_joint - at_joint
	v.free()
	var ok := front >= 3 and side >= 3 and drum_cut >= 0.015 and keystone >= 1.19
	check.call("the Vault's relief is modelled, not only painted (D40): its plinth's block joints cut at least "
			+ "0.015 deep into its front and side faces, its drum's course joint cut at least 0.015 deep, and "
			+ "stones proud round its door's frame (3D1-WM1-vault)", ok,
			"plinth joints front %d, side %d; drum joint %.3f deep; door-frame stone out to %.3f" % [front, side,
			drum_cut, keystone])


## 3D1-WM1-vault (D40): the vault's foot is modelled, not painted. Its rock
## foot meets the ground at its footprint's edge (GR1-relief meets it there),
## rises into the plinth with a real slope, and is broken by crevices: its
## front face, between the ground and the dressed course, carries several
## recessed runs. The slope is measured on the mesh's cut: its faces stand at
## least 0.02 further in at y 0.09 than at the ground (y 0.01), where a
## straight-walled pad or slab stands no further in.
func _vault_rock_foot() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var verts: PackedVector3Array = v.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var reach := 0.0
	var low := 1e9
	var outer := []
	var inner := []
	for p: Vector3 in verts:
		var ring := maxf(absf(p.x), absf(p.z))
		if p.y < 0.13:
			reach = maxf(reach, ring)
			if ring > 0.9:
				low = minf(low, p.y)
				if ring > 0.91:
					outer.append(p.y)
			elif ring > 0.85:
				inner.append(p.y)
	var rise := _mean(inner) - _mean(outer)
	var crevices := recess_runs(verts, 2, 1.0, 0.01, 0.09, 0.7, 0.012, 0.05)
	var idx: Variant = v.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var batter := face_reach(section_points(verts, idx, 0.01)) - face_reach(section_points(verts, idx, 0.09))
	v.free()
	var ok := (reach >= 0.9 and reach <= 0.95 and low <= 0.005 and rise >= 0.03 and batter >= 0.02
			and crevices >= 4)
	check.call("the Vault stands on a modelled rock foot (D40): it reaches its footprint's edge (0.9 to 0.95) at the "
			+ "ground, rises at least 0.03 into the plinth, its faces sloping at least 0.02 in from the ground to "
			+ "0.09 up, and its front is broken by at least four crevices (3D1-WM1-vault)", ok,
			"reach %.3f, lowest %.3f, rise %.3f, batter %.3f, crevices %d" % [reach, low, rise, batter, crevices])


## Line 3 at close (M131): the Vault sits on the ground, not on it. Its
## ground piece's contact patch is fully dark just past the rock foot on each
## side and still dark past its corners, and the foot's paint darkens where
## the rock meets the ground: the lowest band of the rock foot is darker than
## the dressed course above it, not lifted by the ground's warm bounce.
func _vault_contact() -> void:
	var v := WorldModel.vault(false, "heart", BuildingKit.FULL)
	var ground := v.get_node("Ground") as MeshInstance3D
	var r := float((ground.material_override as ShaderMaterial).get_shader_parameter("radius"))
	var side := WorldModel.ground_contact(Vector2(0.96, 0.0), r)
	var corner := WorldModel.ground_contact(Vector2(0.95, 0.95), r)
	var arrays := v.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var paint := (WorldModel.surface_material(v).get_shader_parameter("paint") as Texture2D).get_image()
	if paint.is_compressed():
		paint.decompress()
	var foot := []
	var course := []
	for i in verts.size():
		var p := verts[i]
		var ring := maxf(absf(p.x), absf(p.z))
		var px := Vector2i(clampi(int(uvs[i].x * paint.get_width()), 0, paint.get_width() - 1),
				clampi(int(uvs[i].y * paint.get_height()), 0, paint.get_height() - 1))
		var luma := paint.get_pixelv(px).get_luminance()
		if p.y < 0.02 and ring > 0.9:
			foot.append(luma)
		elif p.y > 0.1 and p.y < 0.18 and ring > 0.83 and ring < 0.88:
			course.append(luma)
	v.free()
	var ratio := _mean(foot) / maxf(_mean(course), 1e-4)
	var ok := side >= 0.95 and corner >= 0.6 and ratio <= 0.7
	check.call("the Vault's foot meets the ground in shade (line 3, M131): its contact patch is fully dark just past "
			+ "the rock foot (0.96, at least 0.95) and dark past its corner (at least 0.6), and the rock's lowest band "
			+ "is painted at most 0.7 of the dressed course's light (3D1-WM1-vault)", ok,
			"radius %.2f, side %.2f, corner %.2f, foot %.3f, course %.3f, ratio %.2f (%d, %d)" % [r, side, corner,
			_mean(foot), _mean(course), ratio, foot.size(), course.size()])


static func _mean(a: Array) -> float:
	var s := 0.0
	for x: float in a:
		s += x
	return s / a.size() if a.size() > 0 else 0.0


## 3D1-WM1-vault: the vault's footing and plinth now fill its tile to D20's
## edge, so the kit's corner lamp (0.48, 0.46) stood buried in them, its
## post lost and its head poking from the stone. The vault carries its own
## lights (its sconces), so its dress stands nothing above the grass: only
## the door's spill of light stays, flat on the ground.
func _vault_lamp_clear() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var g := Geo.new()
	var d := Geo.new()
	var p := Geo.new()
	BuildingKit._dress_model(g, "vault", Vector3.ZERO, 2, 1, colours, d, p, 0.0, BuildingKit.MID)
	var high := 0.0
	for layer: Geo in [g, d, p]:
		var m := layer.mesh()
		if m == null:
			continue
		for v: Vector3 in m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			high = maxf(high, v.y / unit)
	check.call("the vault's dress stands nothing in its footing (its own sconces light it); "
			+ "only the door's spill lies on the grass (3D1-WM1-vault)", high < 0.03, "highest %.3f" % high)


## D39 (the owner on R7, "the lamp posts are weird"): the kit's lamp by a
## house's door was a stick (0.036 across) with a box on it. It stands as a
## lamp post now: a stone foot at least 0.09 across, an oak post at least
## 0.045 across (found by its colour: the foot's top face and the head's
## bottom share its end heights), its lit head where it was (0.44 up, so
## the light and the well's pad test still find it) and a gold cap, its one
## accent; at both details, at most 40 vertex-thirds near its spot, the
## door's dress included (36 measured; the stick read 61 and 29).
func _kit_lamp() -> void:
	var colours := RealmPalette.of("heart")
	var unit := 2 * 0.92
	var spot := Vector2(0.48, 0.46) * unit
	var wood := Vector3(KitStyle.WOOD_DARK.r, KitStyle.WOOD_DARK.g, KitStyle.WOOD_DARK.b)
	var r: Dictionary = {}
	for detail: int in [BuildingKit.FULL, BuildingKit.MID]:
		var g := Geo.new()
		var d := Geo.new()
		var p := Geo.new()
		for layer: Geo in [g, d, p]:
			# As the game's layers: a face turned down is never seen.
			layer.skip_down = true
		BuildingKit._dress_model(g, "hearth", Vector3.ZERO, 2, 1, colours, d, p, 0.0, detail)
		var foot := [INF, -INF]
		var post := [INF, -INF]
		var gold := false
		var head := false
		var count := 0
		for layer: Geo in [g, d]:
			var m := layer.mesh()
			if m == null:
				continue
			var a := m.surface_get_arrays(0)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var cs: PackedColorArray = a[Mesh.ARRAY_COLOR]
			var near := 0
			for i in vs.size():
				var v := vs[i]
				if Vector2(v.x, v.z).distance_to(spot) > 0.12 * unit:
					continue
				near += 1
				var y := v.y / unit
				if y < 0.05:
					foot = [minf(foot[0], v.x), maxf(foot[1], v.x)]
				elif cs.size() > i and Vector3(cs[i].r, cs[i].g, cs[i].b).distance_to(wood) < 0.06:
					# The post by its oak, not by a height band: the foot's top
					# face and the head's bottom share the post's end heights.
					post = [minf(post[0], v.x), maxf(post[1], v.x)]
				if y > 0.46 and cs.size() > i:
					var c := cs[i]
					gold = gold or Vector3(c.r, c.g, c.b).distance_to(Vector3(0.914, 0.714, 0.361)) < 0.06
				head = head or (absf(y - 0.44) < 0.05)
			count += near / 3
		var fw: float = (foot[1] - foot[0]) / unit
		var pw: float = (post[1] - post[0]) / unit
		r[detail] = [snappedf(fw, 0.001), snappedf(pw, 0.001), gold, head, count]
	var ok := true
	for k: int in r:
		var e: Array = r[k]
		ok = ok and float(e[0]) >= 0.09 and float(e[1]) >= 0.045 and e[2] and e[3] and int(e[4]) <= 40
	check.call("the kit's house lamp stands as a lamp post: a stone foot, a stout post, its lit head where it was "
			+ "and a gold cap, within a few triangles of the old stick (3D1-WM1-vault, D39)", ok, str(r))


## D39 (the owner on R7, "the lamp posts are weird"; asks A9, A11): the
## pieces that carry a light, the law pylon and the lantern ward, stand as
## lamp posts: a chunky base (at a hand's height, 0.12, within 0.3 of its
## middle, it is at least 0.17 across), a lamp head that reads (its moving
## part at least 0.24 across) and that head carried, not floating (some of
## the standing piece within 0.02 of it). In the game's units.
func _lamp_posts() -> void:
	var detail := []
	var ok := true
	for name: String in ["pylon_life", "ward_lantern_glare"]:
		var b := WorldModel.piece(name, Color.RED, BuildingKit.FULL)
		var a := (b as MeshInstance3D).mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var head: Array[Vector3] = []
		var still: Array[Vector3] = []
		for i in verts.size():
			var v: Vector3 = b.transform * verts[i]
			if cols.size() == verts.size() and cols[i].r > 0.5:
				head.append(v)
			else:
				still.append(v)
		var hb := AABB(head[0], Vector3.ZERO) if not head.is_empty() else AABB()
		for v: Vector3 in head:
			hb = hb.expand(v)
		# The base: where the standing faces cross a hand's height (0.12),
		# within the post's reach of the foot, how far across they spread.
		var lo := INF
		var hi := -INF
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for t in range(0, idx.size(), 3):
			for e in 3:
				var i0 := idx[t + e]
				var i1 := idx[t + (e + 1) % 3]
				if cols.size() == verts.size() and (cols[i0].r > 0.5 or cols[i1].r > 0.5):
					continue
				var p0: Vector3 = b.transform * verts[i0]
				var p1: Vector3 = b.transform * verts[i1]
				if (p0.y - 0.12) * (p1.y - 0.12) > 0.0 or is_equal_approx(p0.y, p1.y):
					continue
				var c := p0.lerp(p1, (0.12 - p0.y) / (p1.y - p0.y))
				if Vector2(c.x, c.z).length() < 0.3:
					lo = minf(lo, c.x)
					hi = maxf(hi, c.x)
		var gap := INF
		for h: Vector3 in head:
			for s: Vector3 in still:
				if absf(s.y - h.y) < 0.03:
					gap = minf(gap, s.distance_to(h))
			if gap < 0.02:
				break
		var base := hi - lo
		var wide := maxf(hb.size.x, hb.size.z)
		var good := base >= 0.17 and wide >= 0.24 and gap < 0.02
		ok = ok and good
		detail.append("%s: base %.3f, head %.3f, gap %.3f" % [name, base, wide, gap])
		b.free()
	check.call("the law pylon and the lantern ward stand as lamp posts: a chunky base, a lamp head "
			+ "that reads, carried, not floating (3D1-WM1-vault, D39)", ok, ", ".join(detail))
