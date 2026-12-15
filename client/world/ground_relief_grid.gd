class_name GroundReliefGrid
extends RefCounted
## 3D1-GR1-relief (docs/art/3d-quality/phase1-tasks.md, D40) on the play
## grid: the lanes' stones and the gravel paths' cobbles stand a few cm
## proud of the trodden earth, with bevelled tops and dark feet, and rock
## outcrops grow out of the blocked ground at the vault's corners. All of it
## is mesh in the ground's own geo (no new draw call); the tiles' tops, and
## so the grid's walkable heights, never move.

## The lanes' layout, as kit_ground.gdshader paints it: three rows abreast,
## 0.2 m apart, one stone every 0.3 m in each row, the rows staggered.
const STEP := 0.3
const ROW := 0.2
## How far a stone stands proud of the earth, and how far it sinks into it.
const RISE := 0.035
const SINK := 0.006
## A stone's top and foot, as half-axes along and across its lane. The top
## sits inside the painted stone wherever the shader nudges it (±0.02 m), so
## the slab paint covers it all.
const TOP := Vector2(0.095, 0.06)
const FOOT := Vector2(0.125, 0.09)
## WM1's vault models its own foot within this reach of the vault's centre
## (the seam agreed in cycle 297); nothing here comes nearer.
const VAULT_FOOT := 0.96
## The vault's rocks: how tall at most (a unit's feet stay in view at the
## play camera), and how much room a unit standing at a tile's centre keeps
## round its feet.
const ROCK_TALL := 0.2
const UNIT_ROOM := 0.22
## WM1's vault is a rounded square (WM1-R24): no part of a rock comes within
## this Chebyshev distance of the vault tile's centre (its edge at 0.925).
const SQUARE := 0.9
## The gravel paths' cobbles: two rows abreast, PAVE_ROW either side of
## the path's middle line, one every PAVE_STEP along each row, staggered;
## how far each stands proud; its top and foot as half-axes along and
## across the path.
const PAVE_STEP := 0.25
const PAVE_ROW := 0.14
const PAVE_RISE := 0.03
const PAVE_TOP := Vector2(0.1, 0.09)
const PAVE_FOOT := Vector2(0.125, 0.115)


## The layer the relief is written into while `build` runs.
static var _into: Geo


## Adds the stones, cobbles and rocks to `layer` (the realm's props, so the
## ground's own mesh keeps the play grid's heights and its detail levels);
## `vault` is the vault's tile-space centre, or (-1, -1) when the map has
## none. Returns how many stones, cobbles and rocks it laid.
static func build(kg: KitGround, layer: Geo, vault := Vector2(-1, -1)) -> Vector3i:
	_into = layer
	# Still pieces, with no contact shade of the toon shader: the mesh
	# darkens their feet itself.
	var was := [layer.anim, layer.rest]
	layer.standing(-1000.0)
	layer.anim = layer.rest
	var stones := stones_of(kg, vault)
	var colours := _stone_colours(kg)
	for s: Array in stones:
		_stone(kg, s, colours)
	var cobbles := cobbles_of(kg, vault)
	var paving := _cobble_colours(kg)
	for s: Array in cobbles:
		_cobble(kg, s, paving)
	var rocks := rocks_of(kg, vault)
	for r: Array in rocks:
		_rock(kg, r)
	layer.anim = was[0]
	layer.rest = was[1]
	_into = null
	return Vector3i(stones.size(), cobbles.size(), rocks.size())


## The lanes' stones: [tile-space centre, unit vector along the lane, rise,
## the tile's top y], only where the shader paints a whole stone on flat,
## dry, open ground off the paths.
static func stones_of(kg: KitGround, vault := Vector2(-1, -1)) -> Array:
	var out: Array = []
	var segs: Array = kg.trails.slice(0, KitGround.LANES)
	for i in segs.size():
		var a: Vector2 = segs[i][0]
		var b: Vector2 = segs[i][1]
		var ab := b - a
		var length := ab.length()
		if length < 0.3:
			continue
		var dir := ab / length
		var nrm := Vector2(-ab.y, ab.x).normalized()
		for row in 3:
			var k := 0
			while true:
				var along := (k + 0.5 - 0.5 * row) * STEP
				k += 1
				if along < FOOT.x + 0.02:
					continue
				if along > length - FOOT.x - 0.02:
					break
				var c := a + dir * along + nrm * ((row - 1) * ROW)
				if _laid(kg, segs, i, c, dir, nrm, vault):
					var rise := RISE * (0.85 + 0.3 * _hash(c))
					out.append([c, dir, rise, kg.top_y(Vector2i(floori(c.x), floori(c.y)))])
	return out


## Whether a stone at `c` on segment `i` is whole: each point of its foot is
## nearest this segment (the shader's own choice), off the paths, on a dry,
## level tile with no edge falling away within a third of a tile, and clear
## of the vault's foot.
static func _laid(kg: KitGround, segs: Array, i: int, c: Vector2, dir: Vector2, nrm: Vector2,
		vault: Vector2) -> bool:
	if vault.x >= 0.0 and c.distance_to(vault) < VAULT_FOOT + FOOT.x:
		return false
	var y := kg.top_y(Vector2i(floori(c.x), floori(c.y)))
	for o: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var p := c + dir * o.x * FOOT.x + nrm * o.y * FOOT.y
		if _nearest(segs, p) != i or kg.path_at(p.x, p.y) > 0.38:
			return false
		for e: Vector2 in [Vector2.ZERO, Vector2(0.35, 0), Vector2(-0.35, 0), Vector2(0, 0.35), Vector2(0, -0.35)]:
			var t := Vector2i(floori(p.x + e.x), floori(p.y + e.y))
			if not kg.inside(t) or kg.is_wet(t) or absf(kg.top_y(t) - y) > 0.001:
				return false
	return true


## The index of the lane segment nearest `p`, the first on a tie, as the
## shader picks it.
static func _nearest(segs: Array, p: Vector2) -> int:
	var best := 9.0
	var which := -1
	for i in segs.size():
		var d := KitGround._segment(p, segs[i][0], segs[i][1])
		if d < best:
			best = d
			which = i
	return which


## A steady hash of a point, 0..1.
static func _hash(p: Vector2) -> float:
	return fposmod(sin(p.x * 12.9898 + p.y * 78.233) * 43758.5453, 1.0)


## The stone's colours: its sides as the shader's slab (cobble toward the
## lane's earth), a shade darker, and its sunk foot darker still.
static func _stone_colours(kg: KitGround) -> Array[Color]:
	var cobble := _cobble_tint(kg)
	var lane: Color = KitGround.earth(kg.palette).lerp(kg.palette["soil"], 0.2)
	var slab := cobble.lerp(lane, 0.3)
	return [slab, slab.darkened(0.16), slab.darkened(0.45)]


## One stone: a bevelled hexagonal slab, its top a little domed, its sides
## steep and shaded down to a dark, sunk foot. 16 triangles.
static func _stone(kg: KitGround, s: Array, colours: Array[Color]) -> void:
	var c: Vector2 = s[0]
	var dir: Vector2 = s[1]
	var rise: float = s[2]
	var y: float = s[3]
	var nrm := Vector2(-dir.y, dir.x)
	var spin := (_hash(c + Vector2(3.1, 7.7)) - 0.5) * 0.5
	var top: Array[Vector3] = []
	var foot: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for k in 6:
		var a := TAU * k / 6.0 + spin
		var w := 0.9 + 0.2 * _hash(c + Vector2(k, 1.3 * k))
		var tp := c + (dir * cos(a) * TOP.x + nrm * sin(a) * TOP.y) * w
		var fp := c + (dir * cos(a) * FOOT.x + nrm * sin(a) * FOOT.y) * w
		top.append(kg.world(tp.x, tp.y, y + rise))
		foot.append(kg.world(fp.x, fp.y, y - SINK))
		var o := fp - c
		outs.append(Vector3(o.x, 0.0, o.y).normalized())
	var flat := Vector4(0, 0, 0, 0)
	var steep := Vector4(0, 0, 1, 0)
	var crown := colours[0]
	for f: Array in [[0, 1, 2], [0, 2, 3], [0, 3, 5], [3, 4, 5]]:
		var p: Array[Vector3] = [top[f[0]], top[f[1]], top[f[2]]]
		var n: Array[Vector3] = [_dome(outs[f[0]]), _dome(outs[f[1]]), _dome(outs[f[2]])]
		_face(kg, p, n, [crown, crown, crown], [flat, flat, flat])
	for k in 6:
		var j := (k + 1) % 6
		var na := (outs[k] + Vector3.UP * 0.45).normalized()
		var nb := (outs[j] + Vector3.UP * 0.45).normalized()
		var side := colours[1]
		var low := colours[2]
		_face(kg, [top[k], foot[k], foot[j]], [na, na, nb], [side, low, low], [steep, steep, steep])
		_face(kg, [top[k], foot[j], top[j]], [na, nb, nb], [side, low, side], [steep, steep, steep])


## The paths' cobbles: [tile-space centre, unit vector along the path,
## rise, the tile's top y]. Two staggered rows run down each stretch of the
## path network (tile centre to path neighbour's centre, as kit_ground.gd
## joins it), packed so the painted cobbles show only as mortar between
## them; none where its foot would leave a dry, level tile or near the
## vault's foot.
static func cobbles_of(kg: KitGround, vault := Vector2(-1, -1)) -> Array:
	var out: Array = []
	var at: Array[Vector2] = []
	for y in kg.size.y:
		for x in kg.size.x:
			var t := Vector2i(x, y)
			if not _on_path(kg, t):
				continue
			var a := Vector2(t) + Vector2(0.5, 0.5)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				if not _on_path(kg, t + d):
					continue
				var dir := Vector2(d)
				var nrm := Vector2(-dir.y, dir.x)
				for row in 2:
					for k in 5:
						var along := (k + 0.5 * row) * PAVE_STEP
						if along > 1.0 + 1e-4:
							continue
						var c := a + dir * along + nrm * (row - 0.5) * 2.0 * PAVE_ROW
						if _near_any(at, c, PAVE_STEP * 0.7) or not _paved(kg, c, dir, nrm, vault):
							continue
						at.append(c)
						var rise := PAVE_RISE * (0.8 + 0.4 * _hash(c + Vector2(5.3, 1.9)))
						out.append([c, dir, rise, kg.top_y(Vector2i(floori(c.x), floori(c.y)))])
	return out


static func _on_path(kg: KitGround, t: Vector2i) -> bool:
	return kg.inside(t) and kg.path_at(t.x + 0.5, t.y + 0.5) > 0.95


static func _near_any(at: Array[Vector2], c: Vector2, reach: float) -> bool:
	for p: Vector2 in at:
		if p.distance_to(c) < reach:
			return true
	return false


## Whether a cobble at `c` lies whole on one dry, level tile's top, inside
## the painted ribbon and clear of the vault's foot.
static func _paved(kg: KitGround, c: Vector2, dir: Vector2, nrm: Vector2, vault: Vector2) -> bool:
	if vault.x >= 0.0 and c.distance_to(vault) < VAULT_FOOT + PAVE_FOOT.x:
		return false
	var y := kg.top_y(Vector2i(floori(c.x), floori(c.y)))
	for o: Vector2 in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var p := c + dir * o.x * PAVE_FOOT.x + nrm * o.y * PAVE_FOOT.y
		if kg.path_at(p.x, p.y) < 0.5:
			return false
		var t := Vector2i(floori(p.x), floori(p.y))
		if not kg.inside(t) or kg.is_wet(t) or absf(kg.top_y(t) - y) > 0.001:
			return false
	return true


## One cobble: a rounded five-sided stone, its top a little domed and
## lighter, its steep sides shaded down to a dark, sunk foot. 13 triangles.
static func _cobble(kg: KitGround, s: Array, colours: Array[Color]) -> void:
	var c: Vector2 = s[0]
	var dir: Vector2 = s[1]
	var rise: float = s[2]
	var y: float = s[3]
	var nrm := Vector2(-dir.y, dir.x)
	var spin := _hash(c + Vector2(8.3, 2.1)) * TAU
	var top: Array[Vector3] = []
	var foot: Array[Vector3] = []
	var outs: Array[Vector3] = []
	for k in 5:
		var a := TAU * k / 5.0 + spin
		var w := 0.88 + 0.24 * _hash(c + Vector2(2.0 * k, 0.7 * k + 4.0))
		var tp := c + (dir * cos(a) * PAVE_TOP.x + nrm * sin(a) * PAVE_TOP.y) * w
		var fp := c + (dir * cos(a) * PAVE_FOOT.x + nrm * sin(a) * PAVE_FOOT.y) * w
		top.append(kg.world(tp.x, tp.y, y + rise))
		foot.append(kg.world(fp.x, fp.y, y - SINK))
		var o := fp - c
		outs.append(Vector3(o.x, 0.0, o.y).normalized())
	var flat := Vector4(0, 0, 0, 0)
	var steep := Vector4(0, 0, 1, 0)
	var crown := colours[0].lightened(0.05 + 0.1 * _hash(c + Vector2(1.1, 9.4)))
	for f: Array in [[0, 1, 2], [0, 2, 3], [0, 3, 4]]:
		var p: Array[Vector3] = [top[f[0]], top[f[1]], top[f[2]]]
		var n: Array[Vector3] = [_dome(outs[f[0]]), _dome(outs[f[1]]), _dome(outs[f[2]])]
		_face(kg, p, n, [crown, crown, crown], [flat, flat, flat])
	for k in 5:
		var j := (k + 1) % 5
		var na := (outs[k] + Vector3.UP * 0.45).normalized()
		var nb := (outs[j] + Vector3.UP * 0.45).normalized()
		_face(kg, [top[k], foot[k], foot[j]], [na, na, nb], [colours[1], colours[2], colours[2]], [steep, steep, steep])
		_face(kg, [top[k], foot[j], top[j]], [na, nb, nb], [colours[1], colours[2], colours[1]], [steep, steep, steep])

## The cobbles' colours, as the shader paints a path's stones: its cobble,
## a shade darker on the sides, and its mortar at the sunk foot.
static func _cobble_colours(kg: KitGround) -> Array[Color]:
	var cobble := _cobble_tint(kg)
	return [cobble.darkened(0.04), cobble.darkened(0.2), cobble.darkened(0.5)]


## A path's cobble, as kit_ground.gd tints it for the shader.
static func _cobble_tint(kg: KitGround) -> Color:
	if kg.realm == "heart":
		return Color("#F0B8B2")
	return KitGround.earth(kg.palette).lightened(0.18).lerp(Color("#F0DCC0"), 0.4)


static func _dome(out: Vector3) -> Vector3:
	return (Vector3.UP + out * 0.3).normalized()


## The vault's rocks: [tile-space centre, radius, height, the tile's top
## y]. At each of the vault's corners an outcrop of up to four boulders
## stands just outside WM1's rounded square (Chebyshev SQUARE from the
## vault's centre, WM1-R24): a big one either side of the corner, in the gap
## between the side and corner tiles' centres where units stand, and a small
## one past each. Every part of a rock, its flared skirt too, lies outside
## the square and on blocked ground (buildings' footprints and aprons, never
## a tile a unit walks onto, M133); none stands on a lane that reaches the
## vault, on a step or in water.
static func rocks_of(kg: KitGround, vault: Vector2) -> Array:
	var out: Array = []
	if vault.x < 0.0:
		return out
	var ways: Array[Vector2] = []
	for seg: Array in kg.trails:
		for e in 2:
			var here: Vector2 = seg[e]
			if here.distance_to(vault) < 0.05:
				ways.append(((seg[1 - e] as Vector2) - vault).normalized())
	var y := kg.top_y(Vector2i(floori(vault.x), floori(vault.y)))
	# [out along the axis, across it, radius, height] in a corner's own
	# frame; an `out` of 0 puts the rock's skirt just past the square.
	var outcrop := [[0.0, 0.46, 0.14, 0.19], [1.35, 0.75, 0.08, 0.1]]
	for corner in 4:
		var diagonal := TAU * (corner + 0.5) / 4.0
		var sx := signf(cos(diagonal))
		var sz := signf(sin(diagonal))
		for o: Array in outcrop:
			for side in 2:
				var h := _hash(vault + Vector2(corner * 5.1 + side * 2.3, float(o[1])))
				var radius: float = float(o[2]) * (0.92 + 0.16 * h)
				var reach := 1.45 * radius
				var along: float = o[0] if float(o[0]) > 0.0 else SQUARE + reach + 0.01
				var across: float = float(o[1]) + (h - 0.5) * 0.06
				var off := Vector2(along, across) if side == 0 else Vector2(across, along)
				var c := vault + Vector2(sx * off.x, sz * off.y)
				var d := (c - vault).normalized()
				var clear := maxf(absf(c.x - vault.x), absf(c.y - vault.y)) - reach >= SQUARE \
					and kg.trail_at(c.x, c.y) <= 0.3 and kg.path_at(c.x, c.y) <= 0.3
				for w: Vector2 in ways:
					if absf(w.angle_to(d)) < 0.6:
						clear = false
				for k in 4:
					var p := c + Vector2(reach if k % 2 else -reach, reach if k / 2 else -reach)
					var t := Vector2i(floori(p.x), floori(p.y))
					if not kg.inside(t) or kg.is_wet(t) or absf(kg.top_y(t) - y) > 0.001 \
							or kg.field("apron", t.x + 0.5, t.y + 0.5) < 0.5:
						clear = false
				for dz in range(-2, 3):
					for dx in range(-2, 3):
						var at := vault + Vector2(dx, dz)
						if (dx != 0 or dz != 0) and at.distance_to(c) < UNIT_ROOM + radius:
							clear = false
				if clear:
					out.append([c, radius, float(o[3]) * (0.92 + 0.08 * h), y])
	return out


## One boulder: a faceted crown with a bevelled shoulder, lit on top, its
## flanks falling steeply into a dark crevice where it sinks into the
## ground, and a flared skirt of darkened earth the ground rises over to
## meet it. 40 triangles.
static func _rock(kg: KitGround, r: Array) -> void:
	var c: Vector2 = r[0]
	var radius: float = r[1]
	var tall: float = r[2]
	var y: float = r[3]
	var rock: Color = kg.palette["rock"]
	var crown := rock.lightened(0.16)
	var shoulder := rock.darkened(0.04)
	var crevice := rock.darkened(0.55)
	var skirt := KitGround.earth(kg.palette).darkened(0.25)
	var top: Array[Vector3] = []
	var mid: Array[Vector3] = []
	var foot: Array[Vector3] = []
	var flare: Array[Vector3] = []
	var outs: Array[Vector3] = []
	var spin := _hash(c) * TAU
	var lean := Vector2(cos(spin * 1.7), sin(spin * 1.7)) * radius * 0.12
	for k in 6:
		var a := TAU * k / 6.0 + spin
		var d := Vector2(cos(a), sin(a)) * radius
		var w := 0.9 + 0.1 * _hash(c + Vector2(k * 1.7, 0.4))
		var t := c + lean + d * (0.42 + 0.14 * _hash(c + Vector2(0.6, k * 2.9)))
		var m := c + d * (0.78 + 0.12 * _hash(c + Vector2(k * 3.3, 5.2))) * w
		top.append(kg.world(t.x, t.y, y + tall * (0.9 + 0.1 * _hash(c + Vector2(k, 9)))))
		mid.append(kg.world(m.x, m.y, y + tall * (0.62 + 0.12 * _hash(c + Vector2(9, k)))))
		foot.append(kg.world(c.x + d.x * w, c.y + d.y * w, y - SINK))
		flare.append(kg.world(c.x + d.x * 1.45, c.y + d.y * 1.45, y + 0.002))
		outs.append(Vector3(d.x, 0.0, d.y).normalized())
	var stone := Vector4(0, 0, 1, 1)
	var earth := Vector4(0, 0, 0, 1)
	var up := Vector3.UP
	for f: Array in [[0, 1, 2], [0, 2, 3], [0, 3, 5], [3, 4, 5]]:
		_face(kg, [top[f[0]], top[f[1]], top[f[2]]], [up, up, up], [crown, crown, crown],
			[stone, stone, stone])
	for k in 6:
		var j := (k + 1) % 6
		var ba := (outs[k] * 0.7 + up).normalized()
		var bb := (outs[j] * 0.7 + up).normalized()
		_face(kg, [top[k], mid[k], mid[j]], [ba, ba, bb], [crown, shoulder, shoulder],
			[stone, stone, stone])
		_face(kg, [top[k], mid[j], top[j]], [ba, bb, bb], [crown, shoulder, crown],
			[stone, stone, stone])
		var sa := (outs[k] + up * 0.25).normalized()
		var sb := (outs[j] + up * 0.25).normalized()
		_face(kg, [mid[k], foot[k], foot[j]], [sa, sa, sb], [shoulder, crevice, crevice],
			[stone, stone, stone])
		_face(kg, [mid[k], foot[j], mid[j]], [sa, sb, sb], [shoulder, crevice, shoulder],
			[stone, stone, stone])
		# The ground rising to the rock: darkest at its foot, out to the
		# ground's own colour at the flare's edge (the earth there is painted
		# by the shader over it).
		var ga := (outs[k] * 0.25 + up).normalized()
		var gb := (outs[j] * 0.25 + up).normalized()
		var lift := Vector3(0, 0.012, 0)
		_face(kg, [foot[k] + lift, flare[k], flare[j]], [ga, up, up],
			[skirt.darkened(0.3), skirt, skirt], [earth, earth, earth])
		_face(kg, [foot[k] + lift, flare[j], foot[j] + lift], [ga, up, gb],
			[skirt.darkened(0.3), skirt, skirt.darkened(0.3)], [earth, earth, earth])


## A triangle as this file lists its corners (turning with the angle, from
## u toward v), written in the ground's winding so it faces out.
static func _face(_kg: KitGround, p: Array[Vector3], n: Array[Vector3], c: Array[Color],
		paint: Array[Vector4]) -> void:
	_into.tri_painted([p[0], p[2], p[1]], [n[0], n[2], n[1]], [c[0], c[2], c[1]],
		[paint[0], paint[2], paint[1]])

