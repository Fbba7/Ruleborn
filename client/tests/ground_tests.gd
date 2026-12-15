class_name GroundTests
extends RefCounted
## 3D1-GR1-ground (docs/art/3d-quality/phase1-tasks.md, task 4): the realm's
## ground with form. The play grid's heights are the game's and never move;
## the ground over them is a soft middle tone in broad patches, worn under
## every building and prop, darker toward the rim, its grass in clumps; past
## the grid the island steps down in banks to a shore. Headless, from the
## meshes and colours the kit writes.

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var kit := KitTests.lived_in(4, BuildingKit.FULL)
	var hilly := _hilly()
	_heights(kit, "lived-in")
	_heights(hilly, "terraced")
	_tone(kit)
	_patches(kit)
	_worn(kit)
	_grounded(kit)
	_lifted_feet()
	_rim(kit)
	_clumps(kit)
	_banks(kit)
	_drifts(kit)
	_breakers(kit)
	_foam(kit)
	_resolution(kit)
	GroundReliefTests.new(check).run()


## A realm whose grid has three levels, a pond and a path, so its tops,
## sides and beds are all drawn.
static func _hilly() -> RealmKit:
	var size := Vector2i(10, 10)
	var codes := PackedByteArray()
	var levels := PackedByteArray()
	var kinds := PackedByteArray()
	codes.resize(100)
	levels.resize(100)
	kinds.resize(100)
	for y in 10:
		for x in 10:
			var i := y * 10 + x
			levels[i] = 2 if x >= 6 else (1 if x >= 3 and y < 6 else 0)
			if x == 1 and y in [2, 3]:
				codes[i] = RealmKit.F.POND
			if y == 7:
				kinds[i] = KitGround.GRAVEL
			if (x == 8 and y == 1) or (x == 4 and y == 4):
				codes[i] = RealmKit.F.TREE
	var kit := RealmKit.of_grid(size, codes, levels, kinds, RealmPalette.of("heart"))
	kit.island_seed = 7
	kit.build()
	return kit


static func _arrays(kit: RealmKit) -> Array:
	return kit.ground.st.commit_to_arrays()


## Tile under the world point `p`, and how far inside it (0 at an edge,
## 0.5 in the middle).
static func _tile(kit: RealmKit, p: Vector3) -> Array:
	var u := p.x + kit.size.x / 2.0
	var v := p.z + kit.size.y / 2.0
	var t := Vector2i(floori(u), floori(v))
	var inset := minf(minf(u - t.x, t.x + 1 - u), minf(v - t.y, t.y + 1 - v))
	return [t, inset]


## The game's own height of tile `t`: its level, or its bed if it is water.
static func _game_y(kit: RealmKit, t: Vector2i) -> float:
	var y := kit.height(t)
	return y - KitGround.BED if kit.code(t) in RealmKit.WET else y


## The play grid's heights do not move: every point of the ground drawn
## well inside a tile, facing up, sits at that tile's level (or its bed),
## and the island under the grid is flat at the island's top.
func _heights(kit: RealmKit, name: String) -> void:
	var a := _arrays(kit)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var wrong := 0
	var seen := 0
	var first := ""
	for i in verts.size():
		var p := verts[i]
		var ti: Array = _tile(kit, p)
		var t: Vector2i = ti[0]
		if not kit.inside(t) or float(ti[1]) < 0.1 or nrms[i].y < 0.9:
			continue
		seen += 1
		if absf(p.y - _game_y(kit, t)) > 0.001:
			wrong += 1
			if first == "":
				first = "%s at %.3f, not %.3f" % [t, p.y, _game_y(kit, t)]
	var flat := true
	if kit.island_seed != 0:
		var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
		for y in kit.size.y + 1:
			for x in kit.size.x + 1:
				var w := Vector2(x - kit.size.x / 2.0, y - kit.size.y / 2.0)
				if absf(isl.height(w.x, w.y)) > 0.03:
					flat = false
	check.call("the %s realm's play grid keeps the game's heights: every tile's ground at its level or bed, " % name
			+ "the island flat beneath the grid (3D1-GR1-ground)", seen > 100 and wrong == 0 and flat,
		"%d of %d off; %s; island flat %s" % [wrong, seen, first, flat])


## The colours painted on open grass tiles' tops, away from paths and
## trails, with each one's tile.
static func _open_grass(kit: RealmKit) -> Array:
	var a := _arrays(kit)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var nrms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var out := []
	for i in verts.size():
		var ti: Array = _tile(kit, verts[i])
		var t: Vector2i = ti[0]
		if not kit.inside(t) or nrms[i].y < 0.99 or float(ti[1]) < 0.1:
			continue
		if kit.code(t) != RealmKit.F.OPEN or uv[i].x > 0.05 or _near_building(kit, t, 1):
			continue
		var s := kit.surfaces[t.y * kit.size.x + t.x] if t.y * kit.size.x + t.x < kit.surfaces.size() else 0
		if s != 0:
			continue
		out.append([t, cols[i], verts[i]])
	return out


static func _near_building(kit: RealmKit, t: Vector2i, reach: int) -> bool:
	for b: Array in kit.buildings:
		var side := 3 if str(b[0]) == "keeper_s_spire" else int(b[3])
		if t.x >= int(b[1]) - reach and t.y >= int(b[2]) - reach and t.x < int(b[1]) + side + reach \
				and t.y < int(b[2]) + side + reach:
			return true
	return false


## A middle tone: the open grass is light and soft, lighter and less
## saturated than the realm's plants, so the buildings stand off it in gray.
func _tone(kit: RealmKit) -> void:
	var g := _open_grass(kit)
	var s := 0.0
	var v := 0.0
	for e: Array in g:
		s += (e[1] as Color).s
		v += (e[1] as Color).v
	s /= maxf(1.0, g.size())
	v /= maxf(1.0, g.size())
	check.call("the open grass is a soft middle tone: value 0.6 to 0.8, saturation under 0.34 (3D1-GR1-ground)",
		g.size() > 50 and v >= 0.6 and v <= 0.8 and s < 0.34, "%d points, value %.3f, saturation %.3f" % [g.size(), v, s])


## Broad patches of tone: the open grass is not one flat colour, and its
## light and dark lie in patches a few tiles wide, not in speckle.
func _patches(kit: RealmKit) -> void:
	var g := _open_grass(kit)
	var vals := []
	for e: Array in g:
		vals.append((e[1] as Color).get_luminance())
	var mean := 0.0
	for x: float in vals:
		mean += x
	mean /= maxf(1.0, vals.size())
	var sd := 0.0
	for x: float in vals:
		sd += (x - mean) * (x - mean)
	sd = sqrt(sd / maxf(1.0, vals.size()))
	# Broad, not speckled: points close together differ far less than the spread.
	var near := 0.0
	var n := 0
	for i in g.size():
		for j in range(i + 1, mini(i + 40, g.size())):
			var d := (g[i][2] as Vector3).distance_to(g[j][2])
			if d < 0.4:
				near += absf(float(vals[i]) - float(vals[j]))
				n += 1
	near /= maxf(1.0, n)
	check.call("the open grass lies in broad patches of tone, a few tiles wide (3D1-GR1-ground)",
		sd > 0.025 and near < sd * 0.8, "spread %.4f, neighbours differ %.4f" % [sd, near])


## A worn patch under every building and every standing prop: the ground at
## its foot is earthier than the open grass round it.
func _worn(kit: RealmKit) -> void:
	var a := _arrays(kit)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var nrms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var feet := {}
	for b: Array in kit.buildings:
		var side := 3 if str(b[0]) == "keeper_s_spire" else int(b[3])
		feet["%s" % b[0] + str(b[1]) + "," + str(b[2])] = [Vector2(int(b[1]), int(b[2])), side]
	for y in kit.size.y:
		for x in kit.size.x:
			var c := kit.code(Vector2i(x, y))
			if c in RealmKit.HERO and c != RealmKit.F.BUILDING and c not in [RealmKit.F.HEDGE, RealmKit.F.FENCE]:
				feet["p%d,%d" % [x, y]] = [Vector2(x, y), 1]
	var grass := _mean_earthiness(_open_grass(kit).map(func(e: Array) -> Color: return e[1]))
	var bare := []
	for key: String in feet:
		var o: Vector2 = feet[key][0]
		var side: int = feet[key][1]
		var ring := []
		for i in verts.size():
			if nrms[i].y < 0.99:
				continue
			var u := verts[i].x + kit.size.x / 2.0
			var v := verts[i].z + kit.size.y / 2.0
			# Just outside the footprint, where the foot meets the grass.
			var dx := maxf(maxf(o.x - u, u - (o.x + side)), 0.0)
			var dy := maxf(maxf(o.y - v, v - (o.y + side)), 0.0)
			var d := maxf(dx, dy)
			var inside_fp := u > o.x and u < o.x + side and v > o.y and v < o.y + side
			if (side == 1 and inside_fp) or (d > 0.0 and d < 0.35):
				ring.append(cols[i])
		if ring.is_empty() or _mean_earthiness(ring) < grass + 0.05:
			bare.append(key)
	check.call("a worn patch of earth lies under every building and standing prop (3D1-GR1-ground)",
		feet.size() > 15 and bare.is_empty(), "%d feet; bare: %s" % [feet.size(), bare])


## Grounded (scoring line 3): every building stands in a soft dark patch.
## The ground just outside each footprint is darker than the open grass,
## so the foot reads at play size and nothing floats. It reads the heart
## palette's lived-in realm, as tests 3 and 5 do. The band d < 0.35 holds
## the first ring of vertices past the footprint (KitGround.SUB = 3, so
## d = 1/3); if SUB changes the band empties and the test fails (k == 0).
## The bar, 0.85 of the open grass, is the audit's own shadowed-building
## bar (Q12, M120 and M123), and at least one building must meet it; before
## this test the feet read 1.01 to 1.08.
func _grounded(kit: RealmKit) -> void:
	var feet := []
	for b: Array in kit.buildings:
		feet.append([b[0], int(b[1]), int(b[2]), 3 if str(b[0]) == "keeper_s_spire" else int(b[3])])
	var r := _foot_ratios(kit, feet)
	check.call("every building stands in a soft dark patch: its foot is darker than the open grass (3D1-GR1-ground)",
		kit.buildings.size() > 3 and int(r[0]) >= 1 and (r[1] as Array).is_empty(),
		"%d buildings, %d shaded; too light: %s" % [kit.buildings.size(), r[0], r[1]])


## A screen that draws its own buildings lifts them off the replay
## (`StageRealm.without_buildings`) and passes their footprints as
## `RealmKit.aprons`: the ground must still wear dark earth at their feet,
## by the same band and bar as `_grounded`.
func _lifted_feet() -> void:
	var ex := RulebornIsland.new()
	ex.reset(9)
	for b: Array in [["keeper_s_spire", 5, 4], ["hearth", 1, 1], ["star_well", 9, 1], ["library", 10, 9],
			["storehouse", 5, 10], ["garden", 1, 9]]:
		ex.place_building(b[0], b[1], b[2])
	var replay := RulebornReplay.new()
	replay.start("7", 4500, 3, StageRealm.without_buildings(ex))
	var kit := RealmKit.new(replay, RealmPalette.of("heart"))
	var feet := []
	for b: Array in ex.buildings():
		kit.aprons.append([int(b[1]), int(b[2]), int(b[3])])
		feet.append([b[0], int(b[1]), int(b[2]), int(b[3])])
	kit.island_seed = 7
	kit.detail = BuildingKit.FULL
	kit.build()
	var r := _foot_ratios(kit, feet)
	check.call("buildings a screen lifts off the replay still stand in dark earth, from RealmKit.aprons (3D1-GR1-ground)",
		feet.size() > 3 and kit.buildings.is_empty() and int(r[0]) >= 1 and (r[1] as Array).is_empty(),
		"%d footprints, %d shaded; too light: %s" % [feet.size(), r[0], r[1]])


## Each foot's ground luma over the open grass's, in the band 0 < d < 0.35
## just outside its square (`feet` holds [name, x, y, side]). Returns how
## many read at or under 0.85, and the names and ratios of those that do not.
func _foot_ratios(kit: RealmKit, feet: Array) -> Array:
	var a := _arrays(kit)
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var nrms: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var grass := 0.0
	var g := _open_grass(kit)
	for e: Array in g:
		grass += (e[1] as Color).get_luminance()
	grass /= maxf(1.0, g.size())
	var light := []
	var shaded := 0
	for f: Array in feet:
		var o := Vector2(int(f[1]), int(f[2]))
		var side := int(f[3])
		var lum := 0.0
		var k := 0
		for i in verts.size():
			if nrms[i].y < 0.99:
				continue
			var u := verts[i].x + kit.size.x / 2.0
			var v := verts[i].z + kit.size.y / 2.0
			var d := maxf(maxf(maxf(o.x - u, u - (o.x + side)), 0.0), maxf(maxf(o.y - v, v - (o.y + side)), 0.0))
			if d > 0.0 and d < 0.35:
				lum += cols[i].get_luminance()
				k += 1
		var ratio := lum / maxf(1, k) / maxf(0.001, grass)
		if k == 0 or ratio > 0.85:
			light.append("%s %.2f" % [f[0], ratio])
		else:
			shaded += 1
	return [shaded, light]


## How far toward bare earth a set of colours leans: red over green, and
## less saturated, averaged.
static func _mean_earthiness(cs: Array) -> float:
	var e := 0.0
	for c: Color in cs:
		e += (c.r - c.g) + (0.4 - c.s) * 0.3
	return e / maxf(1.0, cs.size())


## Darker grass toward the rim: the open grass by the grid's edge is darker
## than in its middle.
func _rim(kit: RealmKit) -> void:
	var rim := 0.0
	var mid := 0.0
	var nr := 0
	var nm := 0
	for e: Array in _open_grass(kit):
		var t: Vector2i = e[0]
		var edge := mini(mini(t.x, t.y), mini(kit.size.x - 1 - t.x, kit.size.y - 1 - t.y))
		var l := (e[1] as Color).get_luminance()
		if edge == 0:
			rim += l
			nr += 1
		elif edge >= 3:
			mid += l
			nm += 1
	rim /= maxf(1.0, nr)
	mid /= maxf(1.0, nm)
	check.call("the grass darkens toward the grid's rim (3D1-GR1-ground)", nr > 10 and nm > 10 and rim < mid - 0.03,
		"rim %.3f (%d), middle %.3f (%d)" % [rim, nr, mid, nm])


## Grass in clumps: tufts gather on some open tiles and leave others bare,
## and a clumped tile's neighbours are likelier to be clumped too.
func _clumps(kit: RealmKit) -> void:
	var counts := {}
	var open := []
	for y in kit.size.y:
		for x in kit.size.x:
			var t := Vector2i(x, y)
			if kit.code(t) == RealmKit.F.OPEN and not _near_building(kit, t, 0):
				open.append(t)
	if not (KitGround as Script).get_script_method_list().any(func(m: Dictionary) -> bool: return m["name"] == "tufts_on"):
		check.call("the grass grows in clumps, thick on some tiles and bare on others (3D1-GR1-ground)", false,
			"KitGround.tufts_on is missing")
		return
	var kg: Object = KitGround
	for t: Vector2i in open:
		counts[t] = int(kg.call("tufts_on", t))
	var bare := 0
	var thick := 0
	var together := 0
	var thick_n := 0
	for t: Vector2i in open:
		var k: int = counts[t]
		if k == 0:
			bare += 1
		if k >= 4:
			thick += 1
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if counts.has(t + d):
					thick_n += 1
					if int(counts[t + d]) >= 2:
						together += 1
	var share := float(together) / maxf(1.0, thick_n)
	check.call("the grass grows in clumps, thick on some tiles and bare on others (3D1-GR1-ground)",
		bare > open.size() * 0.3 and thick > open.size() * 0.1 and share > 0.5,
		"%d open, %d bare, %d thick, %.2f of a thick tile's neighbours grassy" % [open.size(), bare, thick, share])


## Banks, terraces and a shore past the grid: the island's top steps up
## from the grid in terraces (at least two flat shelves at different
## heights on the island), then comes down to a low flat shore shelf round
## its rim, well below its highest shelf. (The island floats: its shore is
## the shelf at the rim, where the falls spill off it.)
func _banks(kit: RealmKit) -> void:
	var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
	var half := maxf(kit.size.x, kit.size.y) / 2.0
	var shelves := 0
	var shore := 0
	var rays := 16
	for r in rays:
		var ang := TAU * r / rays
		var dir := Vector2(cos(ang), sin(ang))
		var rim := isl.edge(ang) - 0.05
		var last := isl.height(dir.x * half, dir.y * half)
		var flat_run := 0
		var levels_seen := {}
		var top := last
		var d := half + 0.25
		while d < rim:
			var y := isl.height(dir.x * d, dir.y * d)
			top = maxf(top, y)
			if absf(y - last) < 0.02:
				flat_run += 1
				if flat_run == 3:
					levels_seen[snappedf(y, 0.1)] = true
			else:
				flat_run = 0
			last = y
			d += 0.25
		if levels_seen.size() >= 2:
			shelves += 1
		if flat_run >= 2 and last < top - 0.12:
			shore += 1
	check.call("past the grid the island steps down in banks and terraces to a shore (3D1-GR1-ground)",
		shelves >= rays / 2 and shore >= rays / 2, "%d of %d rays terraced, %d reach the shore" % [shelves, rays, shore])


## Flowers in drifts at the edges: the flowering bushes past the grid
## gather in drifts, most of them with another close by, not spread evenly.
func _drifts(kit: RealmKit) -> void:
	var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
	var parts := LookFlora.parts(isl)
	var at: Array = parts[1][1] if parts.size() > 1 else []
	var close := 0
	for i in at.size():
		for j in at.size():
			if i != j and ((at[i] as Transform3D).origin - (at[j] as Transform3D).origin).length() < 0.9:
				close += 1
				break
	var share := float(close) / maxf(1.0, at.size())
	check.call("the flowers past the grid lie in drifts: most bushes have another within 0.9 m (3D1-GR1-ground)",
		at.size() >= 8 and share >= 0.7, "%d bushes, %.2f with a neighbour" % [at.size(), share])


## Rocks breaking the rim: each cluster of rim rocks has a boulder big
## enough to break the island's outline, seated on the ground, not sunk.
func _breakers(kit: RealmKit) -> void:
	var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
	var big := 0
	var seated := 0
	var rocks: Array = isl.rim_rocks()[0]
	for t: Transform3D in rocks:
		var r := Vector2(t.origin.x, t.origin.z).length()
		if r < isl.edge(atan2(t.origin.z, t.origin.x)) - 0.6 or t.basis.get_scale().x < 0.45:
			continue
		big += 1
		if t.origin.y + t.basis.get_scale().y * 0.5 > isl.height(t.origin.x, t.origin.z):
			seated += 1
	check.call("boulders break the rim, seated on the ground (3D1-GR1-ground)",
		big >= 5 and seated == big, "%d boulders, %d seated" % [big, seated])


## A shore with foam: where each waterfall leaves its pool, the water churns
## white (faces the water shader paints as bank foam, UV.x near the shore
## at every corner)
## out toward the lip.
func _foam(kit: RealmKit) -> void:
	var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
	var falls := isl.waterfalls()
	var angles := isl.fall_angles()
	var arrays := (falls[1] as ArrayMesh).surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var lips := 0
	for a in angles:
		var dir := Vector2(cos(a), sin(a))
		var e := isl.edge(a)
		var churn := 0
		for i in range(0, verts.size(), 3):
			if uvs[i].x > 0.1 or uvs[i + 1].x > 0.1 or uvs[i + 2].x > 0.1:
				continue
			var c := (verts[i] + verts[i + 1] + verts[i + 2]) / 3.0
			var along := Vector2(c.x, c.z).dot(dir)
			if along > e - 1.2 and along < e and absf(Vector2(c.x, c.z).dot(dir.orthogonal())) < 0.9:
				churn += 1
		if churn >= 12:
			lips += 1
	check.call("foam churns where each waterfall leaves its pool (3D1-GR1-ground)",
		angles.size() > 0 and lips == angles.size(), "%d of %d falls churn" % [lips, angles.size()])
	# The pool's ring of stones opens where the water leaves it, over the lip.
	var stones: Array[Transform3D] = falls[3]
	var dammed := 0
	for a in angles:
		var pool_r := isl.edge(a) - 1.2
		var centre := Vector2(cos(a), sin(a)) * pool_r
		for st: Transform3D in stones:
			var off := Vector2(st.origin.x, st.origin.z) - centre
			if off.length() < 1.0 and absf(angle_difference(off.angle(), a)) < 0.35:
				dammed += 1
	check.call("no stone dams a pool's outflow (3D1-GR1-ground)", angles.size() > 0 and dammed == 0,
		"%d stones in the outflows" % dammed)


## The realm view builds at `BuildingKit.MID` and its ground at 2 x 2 quads
## a tile, against 3 x 3 at FULL for the heist's close camera, so the painted
## ground stays within the realm's triangle budget (3D1-GR1-ground, D39).
func _resolution(full: RealmKit) -> void:
	var mid := KitTests.lived_in(4, BuildingKit.MID)
	var nf := (_arrays(full)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var nm := (_arrays(mid)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	check.call("the realm's ground is built at 2 x 2 quads a tile at MID, 3 x 3 at FULL (3D1-GR1-ground)",
		nm > 0 and nm < nf * 0.6, "%d vertices at MID against %d at FULL" % [nm, nf])
