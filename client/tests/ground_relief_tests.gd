class_name GroundReliefTests
extends RefCounted
## 3D1-GR1-relief (docs/art/3d-quality/phase1-tasks.md, D40): the ground's
## relief is modelled form, not paint. Past the grid the meadow climbs in
## chunky terraces whose risers are in the mesh, their feet darker and their
## lips lighter; chunky rocks stand round the rim; the play grid's heights
## never move. Headless, from the meshes the builder writes.

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var isl := IslandBuilder.new(Vector2i(12, 12), 7, RealmPalette.of("heart"))
	isl.kind = "heart"
	_flat_grid(isl)
	_chunky(isl)
	_risers_meshed(isl)
	_shaded_by_form(isl)
	_rim_rocks(isl)
	_falls_flat(isl)
	var vale := IslandBuilder.new(Vector2i(16, 20), 11, RealmPalette.of("lanternvale"))
	_falls_flat(vale)
	GroundReliefGridTests.new(check).run()


## The play grid and the ring just outside it stay at the grid's level: the
## relief never lifts a walkable tile.
func _flat_grid(isl: IslandBuilder) -> void:
	var worst := 0.0
	for i in 41:
		for j in 41:
			var x := -6.2 + 12.4 * i / 40.0
			var z := -6.2 + 12.4 * j / 40.0
			worst = maxf(worst, absf(isl.height(x, z) - (IslandBuilder.TOP - 0.02)))
	check.call("the relief leaves the play grid and its edge flat at the grid's level (3D1-GR1-relief)",
		worst < 1e-5, "worst %.5f m off" % worst)


## Chunky terraces: along most rays the ground climbs at least 0.36 m from
## the grid to its highest shelf, and at least one riser climbs 0.3 m within
## 0.6 m of run (a step, not a slope).
func _chunky(isl: IslandBuilder) -> void:
	var rays := 24
	var tall := 0
	var steep := 0
	for k in rays:
		var a := TAU * k / rays
		var dir := Vector2(cos(a), sin(a))
		var top := -1.0
		var best := 0.0
		var d := 6.0
		while d < isl.edge(a) - 0.6:
			var y := isl.height(dir.x * d, dir.y * d)
			top = maxf(top, y)
			best = maxf(best, isl.height(dir.x * (d + 0.6), dir.y * (d + 0.6)) - y)
			d += 0.05
		if top - (IslandBuilder.TOP - 0.02) >= 0.36:
			tall += 1
		if best >= 0.3:
			steep += 1
	check.call("past the grid the ground climbs in chunky terraces: most rays rise 0.36 m, "
		+ "with 0.3 m risers (3D1-GR1-relief)",
		tall >= rays * 2 / 3 and steep >= rays * 2 / 3, "%d of %d rays tall, %d steep" % [tall, rays, steep])


## The risers are in the mesh: the meadow's vertices crowd onto them, so
## most risers carry at least two rings between their foot and their lip.
func _risers_meshed(isl: IslandBuilder) -> void:
	var arrays := isl.meadow().surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var on_riser := 0
	var past := 0
	for i in verts.size():
		var p := verts[i]
		if isl.off_grid(p.x, p.z) > 0.2 and Vector2(p.x, p.z).length() < isl.edge(atan2(p.z, p.x)) - 1.8:
			past += 1
			if normals[i].y < 0.8:
				on_riser += 1
	var share := float(on_riser) / maxf(1.0, past)
	check.call("the terraces' risers are modelled: a fifth of the meadow's vertices past the grid "
		+ "lie on them (3D1-GR1-relief)",
		share >= 0.2, "%d of %d vertices on a riser (%.2f)" % [on_riser, past, share])


## Painted only to follow the form: where the ground turns up at a riser's
## foot the meadow is darker than on the shelf, where it turns down at the
## lip it is lighter.
func _shaded_by_form(isl: IslandBuilder) -> void:
	var base := Color(0.5, 0.5, 0.5)
	var feet := 0
	var lips := 0
	var found := 0
	var rays := 24
	for k in rays:
		var a := TAU * k / rays
		var dir := Vector2(cos(a), sin(a))
		var foot := Vector2.ZERO
		var lip := Vector2.ZERO
		var lo := 0.0
		var hi := 0.0
		var d := 6.5
		while d < isl.edge(a) - 1.8:
			var p := dir * d
			var c := 2.0 * isl.height(p.x, p.y) - isl.height(p.x - dir.x * 0.1, p.y - dir.y * 0.1) \
				- isl.height(p.x + dir.x * 0.1, p.y + dir.y * 0.1)
			if c < lo:
				lo = c
				foot = p
			if c > hi:
				hi = c
				lip = p
			d += 0.02
		if lo < -0.005 and hi > 0.005:
			found += 1
			if GroundRelief.shade(isl, foot.x, foot.y, base).v < base.v - 0.05:
				feet += 1
			if GroundRelief.shade(isl, lip.x, lip.y, base).v > base.v + 0.02:
				lips += 1
	check.call("the risers' feet are painted darker and their lips lighter, following the form (3D1-GR1-relief)",
		found >= rays * 2 / 3 and feet >= found * 3 / 4 and lips >= found * 3 / 4,
		"%d rays with a riser, %d dark feet, %d light lips" % [found, feet, lips])


## Chunky rocks round the rim: the cliffs' mesh rises above the meadow at
## its rim in blocks (most of the rim's arcs have a rock top above the grid's
## level), with gaps between them and none across a waterfall.
func _rim_rocks(isl: IslandBuilder) -> void:
	var arrays := isl.cliffs().surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var arcs := 72
	var high := PackedFloat32Array()
	high.resize(arcs)
	high.fill(-9.0)
	for p in verts:
		var a := atan2(p.z, p.x)
		var r := Vector2(p.x, p.z).length()
		if absf(r - isl.edge(a)) < 0.7:
			var k := posmod(floori(fposmod(a, TAU) / TAU * arcs), arcs)
			high[k] = maxf(high[k], p.y)
	var rocky := 0
	for h in high:
		if h > IslandBuilder.TOP + 0.04:
			rocky += 1
	var falls := 0
	for fa: float in isl.fall_angles():
		var k := posmod(floori(fposmod(fa, TAU) / TAU * arcs), arcs)
		if high[k] > IslandBuilder.TOP + 0.04:
			falls += 1
	check.call("chunky rocks stand round the rim, in clusters with gaps and clear of the falls (3D1-GR1-relief)",
		rocky >= arcs * 2 / 5 and rocky <= arcs * 9 / 10 and falls == 0,
		"%d of %d arcs rocky, %d falls blocked" % [rocky, arcs, falls])


## Each waterfall's pool lies on flat ground: the terraces part round it, so
## no riser buries the pool's disc or the stones round it. Every realm's
## falls are known before the meadow is built, without drawing on the
## builder's shared random stream.
func _falls_flat(isl: IslandBuilder) -> void:
	var worst := 0.0
	var seen := isl.falls.size()
	for fa: float in isl.fall_angles():
		var e := isl.edge(fa)
		var c := Vector2(cos(fa), sin(fa)) * (e - 1.2)
		var y0 := isl.height(c.x, c.y)
		for k in 16:
			for ring: float in [0.4, 0.8, 0.95]:
				var p := c + Vector2(cos(TAU * k / 16.0), sin(TAU * k / 16.0)) * ring
				worst = maxf(worst, absf(isl.height(p.x, p.y) - y0))
	check.call("each waterfall's pool lies on flat ground, the terraces parted round it (3D1-GR1-relief, %s)"
		% isl.kind, seen > 0 and seen == isl.fall_angles().size() and worst < 0.03,
		"%d falls, worst %.3f m off the pool's level" % [seen, worst])
