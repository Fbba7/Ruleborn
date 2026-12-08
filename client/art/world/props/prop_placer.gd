class_name PropPlacer
extends RefCounted
## The sculpted props' placement (3D1-KT1-props): trees, rocks and bushes are
## models (PropModels, beside this file), listed in `kit.props` and drawn as
## one mesh (RealmKit.instances). KitFeatures puts the grid's own trees,
## boulders and bushes here; RealmKit then dresses the island's edge and the
## gardens by the buildings. What the kit's own layers keep of a grid prop is
## a small footing, so a route-changing feature is still inked where it
## stands (21.10).

## How far each sculpted part reaches from its foot, at scale 1, in metres.
const PROP_REACH := {"tree": 0.45, "boulder": 0.36, "stones": 0.22, "bush": 0.3}
## The lanes' stones reach this far from a lane's middle
## (kit_ground.gdshader's `step(best, 0.42)`); props keep clear of them.
const LANE_HALF := 0.42
## The props' triangle budget for a whole realm (21.3: the heist stays under
## 60,000), one cap filled in turn: the grid's own features first, then the
## edge, then the groups by the buildings.
const PROP_TRIS := 9000
## The island's edge, in sectors: each one gets a clump.
const EDGE_SECTORS := 16

var kit: RealmKit
var kf: KitFeatures
var _prop_tris := 0


func _init(features: KitFeatures) -> void:
	kf = features
	kit = features.kit


## How far part `part` at `scale` reaches from its foot.
static func reach_of(part: String, scale: float) -> float:
	for k: String in PROP_REACH:
		if part.begins_with(k):
			return PROP_REACH[k] * scale
	return 0.3 * scale


func _add(part: String, pos: Vector3, yaw: float, scale: float, kind: String) -> void:
	kit.props.append({"part": part, "pos": pos, "yaw": yaw, "scale": scale, "radius": reach_of(part, scale),
		"kind": kind})
	_prop_tris += PropModels.triangles(part)


## A round tree as a model: in the Heart most are in blossom, as the design's
## heist draws them (02-heist), the rest green; two shapes, chosen by the
## tile, so a grove never repeats.
func tree(t: Vector2i, c: Vector3, j: float) -> void:
	var shape := "a" if RealmKit.jitter(t, 22) < 0.55 else "b"
	var bloom := kit.realm == "heart" and RealmKit.jitter(t, 23) > 0.25
	var tall := (1.18 + 0.22 * RealmKit.jitter(t, 21)) * (1.25 if kit.realm == "verdant" else 1.0)
	_add(("tree_blossom_" if bloom else "tree_") + shape, c, j * TAU, tall, "feature")
	# The footing: the trunk's flare, inside the model's trunk, inked.
	kit.hero.cyl(Geo.place(c), 0.085, 0.07, 0.07, KitStyle.WOOD.darkened(0.1), 6)
	if bloom:
		kf._petals(t, c, 8, 0.7)


## A boulder as a model, with its moss in the realms green grows in (the
## rock tints by realm through the bake's mask).
func boulder(t: Vector2i, c: Vector3, j: float, rock: Color) -> void:
	_add("boulder", c, j * TAU, 1.25 + 0.2 * RealmKit.jitter(t, 21), "feature")
	# The footing: a stone at its foot, inked; and loose stones beside it.
	kit.hero.rock(Geo.place(c + Vector3(0.0, 0.02, 0.0), j * 3.0, Vector3(1.0, 0.6, 1.0)), 0.12, rock, t.x + 5)
	var a := j * TAU + 2.2
	kit.props.append({"part": "stones", "pos": c + Vector3(cos(a), 0, sin(a)) * 0.42, "yaw": a, "scale": 0.8,
		"radius": reach_of("stones", 0.8), "kind": "feature"})
	_prop_tris += PropModels.triangles("stones")


## A bush as a model; in the Heart most are in bloom.
func bush(t: Vector2i, c: Vector3, j: float) -> void:
	var bloom := kit.realm == "heart" and RealmKit.jitter(t, 24) > 0.3
	_add("bush_bloom" if bloom else "bush", c, j * TAU, 1.2 + 0.2 * RealmKit.jitter(t, 21), "feature")
	if bloom:
		kf._petals(t, c, 4, 0.45)
	else:
		# Its footing: a darker patch of grass in its shade.
		kit.prop.ring(Geo.place(c + Vector3(0, 0.008, 0), j, Vector3(1.0, 1.0, 0.8)), 0.0, 0.3,
			(kit.palette["grass"] as Color).darkened(0.18), 10)


## How far world point `p` (xz) stands from the nearest lane's middle.
func _lane_gap(p: Vector2) -> float:
	var half := Vector2(kit.size) / 2.0
	var best := INF
	for seg: Array in kit._lanes:
		var a: Vector2 = (seg[0] as Vector2) - half
		var b: Vector2 = (seg[1] as Vector2) - half
		var ab := b - a
		var u := 0.0 if ab.length_squared() < 1e-9 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * u))
	return best


## The grid tile under world point `p` (xz).
func _tile_at(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x + kit.size.x / 2.0), floori(p.y + kit.size.y / 2.0))


## Whether a prop reaching `r` can stand at `p`: clear of the lanes, of every
## other prop, of the Heart's clock dial, and, on the grid, on open ground
## that no building or feature holds, all round its foot.
func _free(p: Vector2, r: float, blocked: Dictionary) -> bool:
	if _lane_gap(p) < LANE_HALF + r + 0.04:
		return false
	for q: Dictionary in kit.props:
		if Vector2(q["pos"].x, q["pos"].z).distance_to(p) < (float(q["radius"]) + r) * 0.75:
			return false
	if kit._dial.w > 0.0 and p.distance_to(Vector2(kit._dial.x, kit._dial.y)) < kit._dial.z + r + 0.1:
		return false
	for o: Vector2 in [Vector2.ZERO, Vector2(r, 0) * 0.7, Vector2(-r, 0) * 0.7, Vector2(0, r) * 0.7, Vector2(0, -r) * 0.7]:
		var t := _tile_at(p + o)
		if not kit.inside(t):
			if o == Vector2.ZERO:
				return false
			continue
		if kit.code(t) != RealmKit.F.OPEN or blocked.has(t):
			return false
	return true


## The groups by the buildings: a cluster or two at each building's side
## (not its door, where the lane runs), a bush with stones, a small tree, a
## boulder; the open ground between buildings stays open (the design's
## houses are each set in their own garden, never in a field of props).
func place_groups(footprints: Array, blocked: Dictionary) -> void:
	var sets := [["bush", "stones", "bush"], ["tree", "bush", "stones"], ["boulder", "stones", "bush"],
		["bush", "tree", "stones"]]
	var half := Vector2(kit.size) / 2.0
	# A realm of one or two buildings (the heist's house) sets each in a
	# fuller garden: three clusters instead of two.
	var most := 3 if footprints.size() <= 2 else 2
	for i in footprints.size():
		var fp: Array = footprints[i]
		if fp[0] == "keeper_s_spire":
			continue
		var side: int = fp[3]
		var mid := Vector2(fp[1], fp[2]) - half + Vector2(side, side) / 2.0
		var anchors: Array[Vector2] = []
		var hs := int(fp[1]) * 31 + int(fp[2]) * 17
		for k in 16:
			if anchors.size() >= most:
				break
			var a := TAU * (k * 7 % 16) / 16.0 + 0.4 * RealmKit.jitter(Vector2i(hs, k), 2)
			var dir := Vector2(cos(a), sin(a))
			var d := 0.55 + 0.6 * RealmKit.jitter(Vector2i(hs, k), 3)
			var p := mid + dir / maxf(absf(dir.x), absf(dir.y)) * (side / 2.0 + d)
			if anchors.any(func(q: Vector2) -> bool: return q.distance_to(p) < 1.9):
				continue
			if not _free(p, 0.3, blocked):
				continue
			var members: Array = sets[(hs + k) % sets.size()]
			var placed: Array[Dictionary] = []
			var bloomed := false
			for m in members.size():
				var part := _variant(str(members[m]), Vector2i(hs, k * 5 + m))
				# Each garden in the Heart has a bush in flower, the realm's warm
				# accent by its buildings, whatever the hash gives.
				if part == "bush" and kit.realm == "heart" and not bloomed:
					part = "bush_bloom"
				if part == "bush_bloom":
					bloomed = true
				var scale := (0.95 if part.begins_with("tree") else 1.0) + 0.25 * RealmKit.jitter(Vector2i(hs, k), 10 + m)
				var r := reach_of(part, scale)
				var q := p
				if m > 0:
					var b := a + PI / 2.0 + TAU * m / members.size() + 0.5 * RealmKit.jitter(Vector2i(hs, k), 20 + m)
					q = p + Vector2(cos(b), sin(b)) * (0.42 + 0.18 * RealmKit.jitter(Vector2i(hs, k), 30 + m))
				if _prop_tris + PropModels.triangles(part) > PROP_TRIS or not _free(q, r, blocked):
					continue
				var y := kit.centre(_tile_at(q)).y
				_add(part, Vector3(q.x, y, q.y), TAU * RealmKit.jitter(Vector2i(hs, k), 40 + m), scale, "group")
				placed.append(kit.props.back())
			if placed.size() < 2:
				for d2: Dictionary in placed:
					kit.props.erase(d2)
					_prop_tris -= PropModels.triangles(str(d2["part"]))
				continue
			anchors.append(p)


## A part's look for this realm: in the Heart trees and bushes are mostly in
## blossom; two tree shapes.
func _variant(part: String, h: Vector2i) -> String:
	match part:
		"tree":
			var shape := "a" if RealmKit.jitter(h, 1) < 0.5 else "b"
			return ("tree_blossom_" if kit.realm == "heart" and RealmKit.jitter(h, 2) > 0.3 else "tree_") + shape
		"bush":
			return "bush_bloom" if kit.realm == "heart" and RealmKit.jitter(h, 3) > 0.4 else "bush"
	return part


## Whether `p` on the island's edge keeps clear of the realm's signature
## round its home (the Heart's walls and towers, Skyfield's windmills, ...).
func _clear_of_signature(p: Vector2, r: float, tall: bool) -> bool:
	if not kit._footprints().any(func(fp: Array) -> bool: return fp[0] == "keeper_s_spire"):
		return true
	var ring := Vector2(kit.size).length() / 2.0 + 0.5
	if kit.realm == "heart":
		var a := atan2(p.y, p.x)
		# The gate keeps its way open; a low bush may flank it, a tree
		# stands back.
		if absf(angle_difference(a, PI / 2.0)) < (0.34 if tall else 0.2):
			return false
		if absf(p.length() - ring) < 0.16 + r:
			return false
		for k in KitCitadel.TOWERS:
			var ta := PI / 2.0 + PI / KitCitadel.TOWERS + TAU * k / KitCitadel.TOWERS
			if p.distance_to(Vector2(cos(ta), sin(ta)) * ring) < 0.32 + r:
				return false
		return true
	for a: float in KitSignature.CORNERS:
		if p.distance_to(Vector2(cos(a), sin(a)) * ring) < 1.2 + r:
			return false
	if kit.realm == "lanternvale":
		for k in 8:
			var a := TAU * k / 8.0 + 0.2
			if p.distance_to(Vector2(cos(a), sin(a)) * ring) < 0.3 + r:
				return false
	return true


## The island's edge, dressed all round: in each sector a clump of trees,
## boulders, stones and bushes on the meadow's bank inside the rim, off the
## grid, so the border never reads bare. Trees stand back from the very rim
## (they would hang over the cliff); the stones sit nearest it.
func place_edge(isl: IslandBuilder) -> void:
	var clumps := [["tree", "bush"], ["boulder", "stones"], ["tree", "stones"], ["bush", "boulder"]]
	for s in EDGE_SECTORS:
		var placed := 0
		var members: Array = clumps[(s * 5 + isl.island_seed) % clumps.size()]
		for tryk in 14:
			if placed >= members.size():
				break
			var h := Vector2i(s, tryk)
			var want := str(members[placed])
			# A tree that finds no room (by the Heart's gate, say) gives way
			# to a bush, low enough to stand there.
			if tryk >= 7 and want == "tree":
				want = "bush"
			var part := _variant(want, Vector2i(s * 7 + isl.island_seed, tryk))
			var scale := (1.1 if part.begins_with("tree") else 1.05) + 0.3 * RealmKit.jitter(h, 1)
			var r := reach_of(part, scale)
			var a := -PI + (s + 0.06 + 0.88 * RealmKit.jitter(h, 2)) * TAU / EDGE_SECTORS
			var rim := isl.edge(a)
			var lo := rim - 2.3
			var hi := rim - 0.3 - (0.5 * r if not part.begins_with("tree") else r)
			var rr := lerpf(lo, hi, RealmKit.jitter(h, 3))
			var p := Vector2(cos(a), sin(a)) * rr
			var is_tree := part.begins_with("tree")
			if isl.off_grid(p.x, p.y) < 0.3 + r * 0.6 or not _clear_of_signature(p, 0.12 if is_tree else r, is_tree):
				continue
			if _prop_tris + PropModels.triangles(part) > PROP_TRIS:
				continue
			var crowded := false
			for q: Dictionary in kit.props:
				if Vector2(q["pos"].x, q["pos"].z).distance_to(p) < (float(q["radius"]) + r) * 0.7:
					crowded = true
					break
			if crowded:
				continue
			_add(part, Vector3(p.x, isl.height(p.x, p.y), p.y), TAU * RealmKit.jitter(h, 4), scale, "edge")
			placed += 1
