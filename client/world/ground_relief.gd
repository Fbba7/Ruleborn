class_name GroundRelief
extends RefCounted
## 3D1-GR1-relief (docs/art/3d-quality/phase1-tasks.md, D40): the island's
## relief as modelled form, not paint. Past the play grid the meadow climbs
## in chunky terraces, each a steep riser between a rounded lip and a
## filleted foot, and slopes down in a bank to the shore; the meadow's rings
## crowd onto the risers so their form is in the mesh. Round the rim sit
## chunky bevelled rocks. The paint only colours the form: the feet of the
## risers darker, their lips lighter. The play grid's own heights never move.

## The first terrace's rise above the grid's level, in metres.
const STEP := 0.6
## The second terrace's rise above the first.
const STEP2 := 0.45
## Half the width of a riser, in metres.
const RISER := 0.22
## The rounded lip's swell above its shelf, as a share of the step.
const LIP := 0.04
## How much height counts against run when the meadow's rings are spread:
## the larger, the more rings on the risers and the bank.
const CROWD := 4.0
## The bank's width down to the shore shelf, in metres.
const BANK := 0.8


## A terrace's rise, 0 below its riser and 1 on its shelf: a steep face
## (smootherstep) whose top swells into a rounded lip before it settles.
static func step(off: float, at: float, half: float) -> float:
	var u := (off - at + half) / (2.0 * half)
	if u <= 0.0:
		return 0.0
	u = minf(u, 1.0)
	var s := u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
	var d := (off - at - half * 0.8) / (half * 0.8)
	return s + LIP * exp(-d * d)


## The bank from the shelves down to the low shore shelf round the rim:
## 0 inland, 1 on the shore.
static func bank(r: float, e: float) -> float:
	return smoothstep(e - IslandBuilder.SHORE - BANK, e - IslandBuilder.SHORE - 0.05, r)


## How far the play grid reaches along the spoke at angle `a`.
static func grid_edge(b: IslandBuilder, a: float) -> float:
	var half := Vector2(b.size) / 2.0
	return minf(half.x / maxf(absf(cos(a)), 0.001), half.y / maxf(absf(sin(a)), 0.001))


## The meadow's height (IslandBuilder.height): flat on and beside the grid,
## then along each spoke two terraces up, their risers wandering, laid in
## the room between the grid's edge and the bank (a terrace fades where the
## room runs out, at the grid's corners), then the bank down to the shore.
static func height(b: IslandBuilder, x: float, z: float) -> float:
	var base := IslandBuilder.TOP - 0.02
	var r := Vector2(x, z).length()
	var a := atan2(z, x)
	var g := grid_edge(b, a)
	if r <= g + 0.2:
		return base
	var e := b.edge(a)
	var foot := e - IslandBuilder.SHORE - BANK
	var p1 := g + 0.6 + 0.3 * (b.n2(x * 0.3 + 4.0, z * 0.3) - 0.5)
	var s1 := clampf((foot - g - 0.5) / 0.6, 0.0, 1.0)
	var p2 := p1 + 2.0 * RISER + 0.95 + 0.3 * (b.n2(x * 0.4, z * 0.4 - 6.0) - 0.5)
	var s2 := clampf((foot - p2 - RISER + 0.3) / 0.5, 0.0, 1.0)
	var up := step(r, p1, RISER) * STEP * s1 + step(r, p2, RISER * 0.9) * STEP2 * s2
	up *= 1.0 - channel(b, x, z)
	var swell := minf(up / STEP, 1.0) * 0.015 * b.n2(x * 0.9, z * 0.9)
	return base + (up + swell) * (1.0 - bank(r, e))


## 1 in the flat channel the terraces part for round each waterfall, where
## its pool and its stream lie, fading to 0 beside it.
static func channel(b: IslandBuilder, x: float, z: float) -> float:
	var cut := 0.0
	for fa: float in b.falls:
		var dir := Vector2(cos(fa), sin(fa))
		if dir.x * x + dir.y * z > 0.0:
			cut = maxf(cut, 1.0 - smoothstep(1.05, 1.6, absf(dir.x * z - dir.y * x)))
	return cut


## The radii of the meadow's rings along the spoke at angle `a`, from `g`
## (just inside the grid's edge) to the rim `e`: spread by run plus rise, so
## the rings crowd onto the risers and the bank and the form is modelled.
static func rings(b: IslandBuilder, a: float, g: float, e: float, n: int) -> PackedFloat32Array:
	var k := 64
	var dir := Vector2(cos(a), sin(a))
	var cum := PackedFloat32Array([0.0])
	var last := b.height(dir.x * g, dir.y * g)
	for i in range(1, k + 1):
		var r := g + (e - g) * i / k
		var h := b.height(dir.x * r, dir.y * r)
		cum.append(cum[i - 1] + (e - g) / k + CROWD * absf(h - last))
		last = h
	var out := PackedFloat32Array()
	var s := 0
	for i in n:
		var want := cum[k] * i / (n - 1)
		while s < k - 1 and cum[s + 1] < want:
			s += 1
		var f := clampf((want - cum[s]) / maxf(cum[s + 1] - cum[s], 1e-6), 0.0, 1.0)
		out.append(g + (e - g) * (s + f) / k)
	return out


## The meadow's colour shaded by its form: the foot of a riser, where the
## ground turns up, darker; its lip, where it turns down, lighter.
static func shade(b: IslandBuilder, x: float, z: float, c: Color) -> Color:
	var d := 0.1
	var lap := (b.height(x + d, z) + b.height(x - d, z) + b.height(x, z + d) + b.height(x, z - d)
		- 4.0 * b.height(x, z)) / (d * d)
	if lap > 0.0:
		return c.darkened(minf(0.4, lap * 0.022))
	return c.lightened(minf(0.2, -lap * 0.014))


## Chunky bevelled rocks round the rim, set into the lip and leaning out
## over the earth, in `m` (the cliffs' mesh, so no new draw call): each an
## irregular six-sided block, its top bevelled, lit on top and darker down
## its sides. None where a waterfall leaves the rim.
static func rim_stones(b: IslandBuilder, m: LookMesh) -> void:
	var rock: Color = b.palette.get("rock", b.palette["cliff"])
	var cliff: Color = b.palette["cliff"]
	var falls := b.falls
	var rng := RandomNumberGenerator.new()
	rng.seed = b.island_seed * 7919 + 13
	var n := roundi(b.radius() * (2.5 if not b.light else 1.5))
	for i in n:
		var a := TAU * (i + 0.7 * (rng.randf() - 0.5)) / n
		var skip := rng.randf() < 0.28  # WM1-R28: thins the rim by a few stones (vault budget, D41)
		for fa: float in falls:
			skip = skip or absf(angle_difference(a, fa)) < 0.22
		if skip:
			continue
		var w := 0.38 + 0.24 * rng.randf()
		var dpt := 0.24 + 0.16 * rng.randf()
		var top := IslandBuilder.TOP + 0.05 + 0.16 * rng.randf()
		var r := b.edge(a) - 0.1
		var tint := 0.9 + 0.2 * rng.randf()
		_block(m, Vector3(cos(a) * r, top, sin(a) * r), a + 0.35 * (rng.randf() - 0.5), Vector2(w, dpt), rng,
			[_dim(rock.lightened(0.14), tint), _dim(rock, tint), _dim(rock.lerp(cliff, 0.4).darkened(0.12), tint)])


## One rim rock: a six-sided block centred under `c` (its top's height),
## facing out along angle `a`, `size` its tangential and radial half-sizes,
## its top bevelled; colours [top, bevel, sides]. 28 faces.
static func _block(m: LookMesh, c: Vector3, a: float, size: Vector2, rng: RandomNumberGenerator,
		cols: Array) -> void:
	var out := Vector3(cos(a), 0.0, sin(a))
	var side := Vector3(-sin(a), 0.0, cos(a))
	var bev := 0.07 + 0.05 * rng.randf()
	var tilt := 0.06 + 0.08 * rng.randf()
	var foot := -0.55
	var rim := PackedVector3Array()
	var cap := PackedVector3Array()
	var low := PackedVector3Array()
	for k in 6:
		var t := TAU * (k + 0.3 * (rng.randf() - 0.5)) / 6.0
		var f := 0.85 + 0.3 * rng.randf()
		var flat := side * cos(t) * size.x * f + out * sin(t) * size.y * f
		var drop := tilt * sin(t)
		rim.append(Vector3(c.x, c.y - bev - drop, c.z) + flat)
		cap.append(Vector3(c.x, c.y - drop * 0.6, c.z) + flat * 0.7)
		low.append(Vector3(c.x, foot, c.z) + flat * 1.12)
	var mid := Vector3(c.x, (c.y + foot) / 2.0, c.z)
	for k in range(1, 5):
		m.tri(cap[0], cap[k], cap[k + 1], cols[0], Vector3.UP, _uv(cap[0], a), _uv(cap[k], a), _uv(cap[k + 1], a))
	for k in 6:
		var k1 := (k + 1) % 6
		_quad(m, cap[k], cap[k1], rim[k1], rim[k], cols[1], mid, a)
		_quad(m, rim[k], rim[k1], low[k1], low[k], cols[2], mid, a)


static func _quad(m: LookMesh, p: Vector3, q: Vector3, r: Vector3, s: Vector3, col: Color, mid: Vector3,
		a: float) -> void:
	var away := (p + q + r + s) / 4.0 - mid
	m.tri(p, q, r, col, away, _uv(p, a), _uv(q, a), _uv(r, a))
	m.tri(p, r, s, col, away, _uv(p, a), _uv(r, a), _uv(s, a))


## The rock's strata UV, as the cliffs' bands have it (IslandBuilder._lathe).
static func _uv(p: Vector3, a: float) -> Vector2:
	return Vector2(10.0 * a / TAU + 0.3 * p.x, -p.y * 2.2)


static func _dim(c: Color, f: float) -> Color:
	return Color(c.r * f, c.g * f, c.b * f, 1.0)
