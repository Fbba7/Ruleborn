class_name KitPropsTests
extends RefCounted
## 3D1-KT1-props (docs/art/3d-quality/phase1-tasks.md, task 6): the realm's
## trees, rocks and bushes are sculpted, painted models
## (tools/art/world/props/, exported to client/art/world/props/), placed by
## the kit (RealmKit.props): in groups beside the buildings, never spread
## evenly; round the island's edge, so no border is bare; never on the lanes
## the crew walk. All of them draw as one mesh, softly shaded with no ink
## (D16), so the draw calls hold.

## The lanes' stones reach this far from a lane's middle
## (kit_ground.gdshader's `step(best, 0.42)`); a prop keeps clear of that.
const LANE_HALF := 0.42
## A group prop stands at most this far (in tiles) from its building's
## footprint.
const NEAR := 2.2
## The island's edge, cut into this many sectors: every one is dressed.
const SECTORS := 16
## The models' triangle budget, all props of a lived-in realm together, so
## the heist stays inside §21.3's 60,000 (it stands at about 57,000).
const PROP_TRIS := 9000

var check: Callable


func _init(c: Callable) -> void:
	check = c


func run() -> void:
	var kit := KitTests.lived_in(10, BuildingKit.FULL)
	_features(kit)
	_lanes(kit)
	_groups(kit)
	_accent(kit)
	_edge(kit)
	_draws(kit)
	_models()


static func _of(kit: RealmKit, kind: String) -> Array:
	return kit.props.filter(func(p: Dictionary) -> bool: return p["kind"] == kind)


## Tile space (the lanes') to the kit's world.
static func _world(kit: RealmKit, p: Vector2) -> Vector2:
	return p - Vector2(kit.size) / 2.0


static func _seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := 0.0 if ab.length_squared() < 1e-9 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## How far a world point stands from the nearest lane.
static func lane_gap(kit: RealmKit, p: Vector2) -> float:
	var best := INF
	for seg: Array in kit._lanes:
		best = minf(best, _seg(p, _world(kit, seg[0]), _world(kit, seg[1])))
	return best


## How far (in tiles) a world point stands from the nearest building's
## footprint, 0 inside one.
static func footprint_gap(kit: RealmKit, p: Vector2) -> float:
	var best := INF
	for fp: Array in kit._footprints():
		var lo := _world(kit, Vector2(fp[1], fp[2]))
		var hi := lo + Vector2(fp[3], fp[3])
		var d := Vector2(maxf(maxf(lo.x - p.x, 0.0), p.x - hi.x), maxf(maxf(lo.y - p.y, 0.0), p.y - hi.y))
		best = minf(best, d.length())
	return best


## Every tree, boulder and bush the realm's grid holds is a model at its
## tile, and the grid's own pieces for it are gone from the kit's meshes.
func _features(kit: RealmKit) -> void:
	var want := {RealmKit.F.TREE: "tree", RealmKit.F.BOULDER: "boulder", RealmKit.F.BUSH: "bush"}
	var missing := []
	var feats := _of(kit, "feature")
	for y in kit.size.y:
		for x in kit.size.x:
			var t := Vector2i(x, y)
			if not want.has(kit.code(t)):
				continue
			var c := kit.centre(t)
			var found := feats.any(func(p: Dictionary) -> bool:
				return str(p["part"]).begins_with(want[kit.code(t)]) \
					and Vector2(p["pos"].x, p["pos"].z).distance_to(Vector2(c.x, c.z)) < 0.5)
			if not found:
				missing.append([want[kit.code(t)], t])
	check.call("every tree, boulder and bush on the realm's grid is drawn as a sculpted model at its tile "
			+ "(3D1-KT1-props)", missing.is_empty() and feats.size() >= 12, "%d models, missing %s" % [feats.size(), missing])


## The lanes the crew walk stay open: no group or edge prop stands on one,
## nor on a building or a feature's tile.
func _lanes(kit: RealmKit) -> void:
	var on_lane := []
	var on_tile := []
	for p: Dictionary in kit.props:
		if p["kind"] == "feature":
			continue
		var at := Vector2(p["pos"].x, p["pos"].z)
		var gap := lane_gap(kit, at)
		if gap < LANE_HALF + float(p["radius"]):
			on_lane.append([p["part"], at, snappedf(gap, 0.01)])
		var t := Vector2i(floori(at.x + kit.size.x / 2.0), floori(at.y + kit.size.y / 2.0))
		if kit.inside(t) and (kit.code(t) != RealmKit.F.OPEN or footprint_gap(kit, at) <= 0.0):
			on_tile.append([p["part"], t, kit.code(t)])
	check.call("the lanes the crew walk stay open: no prop stands on a lane's stones, a building or another "
			+ "feature's tile (3D1-KT1-props)", on_lane.is_empty() and on_tile.is_empty(),
		"on lanes %s, on tiles %s" % [on_lane, on_tile])


## Props stand in groups beside the buildings: each group prop is near a
## footprint and has a neighbour, several buildings have a group, and the
## open ground away from the buildings is left open (not spread evenly).
func _groups(kit: RealmKit) -> void:
	var groups := _of(kit, "group")
	var far := []
	var alone := []
	var beside := {}
	for p: Dictionary in groups:
		var at := Vector2(p["pos"].x, p["pos"].z)
		if footprint_gap(kit, at) > NEAR:
			far.append([p["part"], at])
		var near_one := groups.any(func(q: Dictionary) -> bool:
			return q != p and Vector2(q["pos"].x, q["pos"].z).distance_to(at) < 1.0)
		if not near_one:
			alone.append([p["part"], at])
		var best := INF
		var which := -1
		var fps := kit._footprints()
		for i in fps.size():
			var lo := _world(kit, Vector2(fps[i][1], fps[i][2]))
			var mid := lo + Vector2(fps[i][3], fps[i][3]) / 2.0
			if mid.distance_to(at) < best:
				best = mid.distance_to(at)
				which = i
		beside[which] = true
	check.call("props stand in groups beside the buildings, each near a footprint with a neighbour, by at least "
			+ "five buildings, and none spread evenly over the open ground (3D1-KT1-props)",
		groups.size() >= 12 and far.is_empty() and alone.is_empty() and beside.size() >= 5,
		"%d props by %d buildings; far %s; alone %s" % [groups.size(), beside.size(), far, alone])


## In the Heart every garden by a building holds a bush in flower, the
## realm's warm accent, whatever the hash gives its other bushes.
func _accent(kit: RealmKit) -> void:
	var groups := _of(kit, "group")
	var blooms := groups.filter(func(p: Dictionary) -> bool: return p["part"] == "bush_bloom")
	var bare := []
	for p: Dictionary in groups:
		if p["part"] != "bush":
			continue
		var at := Vector2(p["pos"].x, p["pos"].z)
		if not blooms.any(func(q: Dictionary) -> bool: return Vector2(q["pos"].x, q["pos"].z).distance_to(at) < 1.0):
			bare.append(at)
	check.call("in the Heart each garden with a bush has a bush in flower beside the buildings (3D1-KT1-props)",
		kit.realm != "heart" or (blooms.size() >= 3 and bare.is_empty()),
		"realm %s; %d in flower; gardens without one at %s" % [kit.realm, blooms.size(), bare])


## The island's edge is dressed with trees and rocks all the way round: no
## sector of its rim is bare, and every edge prop stands on the land.
func _edge(kit: RealmKit) -> void:
	var edge := _of(kit, "edge")
	var isl := IslandBuilder.new(kit.size, kit.island_seed, kit.palette)
	var hit := {}
	var off := []
	var kinds := {}
	for p: Dictionary in edge:
		var at := Vector2(p["pos"].x, p["pos"].z)
		var a := atan2(at.y, at.x)
		var rim := isl.edge(a)
		var r := at.length()
		if r > rim - 0.15 or r < rim - 2.4:
			off.append([p["part"], snappedf(r, 0.01), snappedf(rim, 0.01)])
		hit[posmod(floori((a + PI) / TAU * SECTORS), SECTORS)] = true
		kinds[str(p["part"]).rstrip("0123456789_")] = true
	check.call("the island's edge is dressed with trees and rocks all round, on the land, with no bare sector "
			+ "(3D1-KT1-props)", hit.size() == SECTORS and off.is_empty() and kinds.size() >= 2,
		"%d of %d sectors, %d props, kinds %s, off the rim %s" % [hit.size(), SECTORS, edge.size(), kinds.keys(), off])


## All the props draw as one mesh, softly shaded with no ink pass, so the
## realm keeps its handful of draw calls; within their triangle budget.
func _draws(kit: RealmKit) -> void:
	var nodes := kit.instances()
	var props: Array[MeshInstance3D] = []
	for mi: MeshInstance3D in nodes:
		if mi.get_meta("props", false):
			props.append(mi)
	var one := props.size() == 1
	var tris := 0
	var inked := true
	var surfaces := 0
	if one:
		var mi := props[0]
		surfaces = mi.mesh.get_surface_count()
		for s in surfaces:
			tris += mi.mesh.surface_get_array_len(s) / 3 if mi.mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_INDEX == 0 \
				else mi.mesh.surface_get_array_index_len(s) / 3
		var mat := mi.material_override as ShaderMaterial
		inked = mat == null or mat.next_pass != null
	check.call("the props draw as one mesh, softly shaded with no ink pass, the realm still in at most seven meshes, "
			+ "inside the props' triangle budget (D16, 21.3)",
		one and surfaces == 1 and not inked and nodes.size() <= 7 and tris > 0 and tris <= PROP_TRIS,
		"%d props meshes, %d surfaces, inked %s, %d meshes, %d triangles" % [props.size(), surfaces, inked,
			nodes.size(), tris])


## The models are the exported ones: each part is in the props' file, with
## its paint and its tint mask, and every placed part is one of them.
func _models() -> void:
	var names := PropModels.parts()
	var kit := KitTests.lived_in(10, BuildingKit.FULL)
	var unknown := []
	for p: Dictionary in kit.props:
		if not str(p["part"]) in names:
			unknown.append(p["part"])
	var textured := PropModels.paint() != null and PropModels.mask() != null
	check.call("the props are the sculpted models exported to client/art/world/props/, with their paint and tint "
			+ "mask (3D1-KT1-props)", names.size() >= 4 and unknown.is_empty() and textured,
		"%s; unknown %s; textured %s" % [names, unknown, textured])
