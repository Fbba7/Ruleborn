class_name StealthPaint
extends RefCounted
## The one painted finish of the stealth marks on the ground (D27, OV-R10):
## every mark is a flat shape whose colour fades to nothing at its rim, laid
## on the ground's own height, so no mark has a hard tile outline. The
## zones, the cover marks, the heard ripples and the order preview are all
## drawn with these few strokes, on a WorldView.clear_material mesh.

const UP := Vector3.UP


## A flat sheet of ground paint written straight into packed arrays: the same
## strokes as a Geo, without a SurfaceTool call per vertex, so a mark redrawn
## each time the aim moves stays inside the frame (§21.3). Normals point up.
class Sheet extends Geo:
	var verts := PackedVector3Array()
	var cols := PackedColorArray()

	func add(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
		verts.append(a)
		verts.append(c)
		verts.append(b)
		cols.append(ca)
		cols.append(cc)
		cols.append(cb)
		triangles += 1

	func tri_painted(p: Array[Vector3], _n: Array[Vector3], c: Array[Color], _paint: Array[Vector4] = []) -> void:
		add(p[0], p[1], p[2], c[0], c[1], c[2])

	func mesh() -> ArrayMesh:
		if triangles == 0:
			return null
		var normals := PackedVector3Array()
		normals.resize(verts.size())
		normals.fill(Vector3.UP)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = cols
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return m


## A colour with its alpha scaled, for a fading rim.
static func fade(c: Color, share := 0.0) -> Color:
	return Color(c, c.a * share)


## One triangle of flat ground paint, a colour at each corner.
static func tri(g: Geo, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	if g is Sheet:
		(g as Sheet).add(a, b, c, ca, cb, cc)
		return
	var p: Array[Vector3] = [a, b, c]
	var n: Array[Vector3] = [UP, UP, UP]
	var cols: Array[Color] = [ca, cb, cc]
	g.tri_painted(p, n, cols)


## A strip between two edges, each of two points with its own colour.
static func strip(g: Geo, a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3, ca: Color, cb: Color) -> void:
	tri(g, a0, a1, b1, ca, ca, cb)
	tri(g, a0, b1, b0, ca, cb, cb)


## A disc: solid to `core` of its radius, then fading to nothing at `r`.
static func blob(g: Geo, at: Vector3, r: float, col: Color, core := 0.55, segments := 16) -> void:
	var rim := fade(col)
	for k in segments:
		var a0 := TAU * k / segments
		var a1 := TAU * (k + 1) / segments
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		tri(g, at, at + d0 * r * core, at + d1 * r * core, col, col, col)
		strip(g, at + d0 * r * core, at + d1 * r * core, at + d0 * r, at + d1 * r, col, rim)


## A ring that is strongest at its middle and fades both ways.
static func soft_ring(g: Geo, at: Vector3, r_in: float, r_out: float, col: Color, segments := 24) -> void:
	var mid := (r_in + r_out) * 0.5
	var rim := fade(col)
	for k in segments:
		var a0 := TAU * k / segments
		var a1 := TAU * (k + 1) / segments
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		strip(g, at + d0 * r_in, at + d1 * r_in, at + d0 * mid, at + d1 * mid, rim, col)
		strip(g, at + d0 * mid, at + d1 * mid, at + d0 * r_out, at + d1 * r_out, col, rim)


## A filled shape (a convex polygon in metres on the ground, about `at`),
## solid inside and fading out over `soft` past its rim.
static func shape(g: Geo, at: Vector3, poly: PackedVector2Array, col: Color, soft := 0.05) -> void:
	var rim := fade(col)
	var n := poly.size()
	for k in n:
		var p0 := poly[k]
		var p1 := poly[(k + 1) % n]
		var o0 := p0 + p0.normalized() * soft
		var o1 := p1 + p1.normalized() * soft
		var v0 := at + Vector3(p0.x, 0, p0.y)
		var v1 := at + Vector3(p1.x, 0, p1.y)
		tri(g, at, v0, v1, col, col, col)
		strip(g, v0, v1, at + Vector3(o0.x, 0, o0.y), at + Vector3(o1.x, 0, o1.y), col, rim)


## A soft line through `pts` on the ground: solid down its middle half,
## fading to nothing at its sides. `cols` gives each point's colour.
static func ribbon(g: Geo, pts: Array[Vector3], width: float, cols: Array[Color]) -> void:
	if pts.size() < 2:
		return
	var half := width * 0.5
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_li := Vector3.ZERO
	var prev_ri := Vector3.ZERO
	for k in pts.size():
		var a := pts[maxi(0, k - 1)]
		var b := pts[mini(pts.size() - 1, k + 1)]
		var along := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
		var side := Vector3(-along.z, 0, along.x)
		var l := pts[k] + side * half
		var r := pts[k] - side * half
		var li := pts[k] + side * half * 0.4
		var ri := pts[k] - side * half * 0.4
		if k > 0:
			var c0 := cols[k - 1]
			var c1 := cols[k]
			_quad4(g, prev_l, l, prev_li, li, fade(c0), fade(c1), c0, c1)
			_quad4(g, prev_li, li, prev_ri, ri, c0, c1, c0, c1)
			_quad4(g, prev_ri, ri, prev_r, r, c0, c1, fade(c0), fade(c1))
		prev_l = l
		prev_r = r
		prev_li = li
		prev_ri = ri


## A soft cross: the mark of no way there.
static func cross(g: Geo, at: Vector3, size: float, width: float, col: Color) -> void:
	for d: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1)]:
		var line: Array[Vector3] = [at - d * size * 0.5, at, at + d * size * 0.5]
		var cols: Array[Color] = [fade(col, 0.6), col, fade(col, 0.6)]
		ribbon(g, line, width, cols)


## Chaikin's corner cutting, twice: a tile-by-tile path made a smooth line.
static func smooth(pts: Array[Vector3], rounds := 2) -> Array[Vector3]:
	var out := pts
	for r in rounds:
		if out.size() < 3:
			return out
		var next: Array[Vector3] = [out[0]]
		for k in out.size() - 1:
			next.append(out[k].lerp(out[k + 1], 0.25))
			next.append(out[k].lerp(out[k + 1], 0.75))
		next.append(out[-1])
		out = next
	return out


static func _quad4(g: Geo, a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3,
		ca0: Color, ca1: Color, cb0: Color, cb1: Color) -> void:
	tri(g, a0, a1, b1, ca0, ca1, cb1)
	tri(g, a0, b1, b0, ca0, cb1, cb0)
