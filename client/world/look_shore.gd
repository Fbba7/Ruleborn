class_name LookShore
extends RefCounted
## The island's edge, for IslandBuilder: boulders breaking the rim and white
## water where the falls leave their pools. Split out of IslandBuilder to keep
## that file under the linter's length.

## Every foam corner's UV: 0.045, a hair from the shore, where the water
## shader paints its broken bank foam (at 0 it would paint the bank's wall).
const FOAM := Vector2(0.045, 0.0)


## Rocks on the rim, in small clusters, each led by a boulder big enough
## to break the island's outline, seated on the ground: [transforms, colours].
static func rim_rocks(b: IslandBuilder, rng: RandomNumberGenerator, clusters: int) -> Array:
	var rocks: Array[Transform3D] = []
	var rock_cols: Array[Color] = []
	var rock: Color = (b.palette["cliff"] as Color).lerp(b.palette["dirt"], 0.3)
	var mixed := rock.lerp(b.palette["dirt"], 0.5)
	# The boulders are weathered stone, grayer than the earthy rocks around them.
	var boulder: Color = (b.palette["stone"] as Color).lerp(b.palette["cliff"], 0.35)
	for i in clusters:
		var q := rng.randf() * TAU
		var e := b.edge(q) - 0.1
		var n := 2 + rng.randi() % 3
		for kk in n:
			var f := rng.randf()
			var sz := 0.18 + f * 0.26 if kk > 0 else 0.5 + f * 0.16
			var p := Vector3(cos(q) * e + (rng.randf() - 0.5) * 0.5, -0.06 + rng.randf() * 0.16,
				sin(q) * e + (rng.randf() - 0.5) * 0.5)
			if kk == 0:
				p = Vector3(cos(q) * (e - 0.45), 0.0, sin(q) * (e - 0.45))
				p.y = b.height(p.x, p.z) - 0.22 * sz
			else:
				# Kept inside the lip, so no rock widens the island's outline
				# past the rim (realm_home frames the island edge to edge).
				var lim := b.edge(atan2(p.z, p.x)) - 0.1 - sz * 0.5
				var r := Vector2(p.x, p.z).length()
				if r > lim:
					p.x *= lim / r
					p.z *= lim / r
			rocks.append(Transform3D(Basis(Vector3(rng.randf(), 1, rng.randf()).normalized(), rng.randf() * TAU)
				.scaled(Vector3(1.0, 0.62 if kk == 0 else 0.75, 1.0) * sz), p))
			rock_cols.append(boulder.darkened(0.12 * (i % 3)) if kk == 0 else rock if kk % 2 == 1 else mixed)
	return [rocks, rock_cols]


## White water where a fall leaves its pool: a few broad blobs of foam along
## both sides of the outflow, from inside the pool out to the lip, kept to
## 12 triangles a fall so the island's budget is no worse than before. No
## random draws, so the rest of the island keeps its seeds.
static func churn(b: IslandBuilder, pools: LookMesh, pool_c: Vector3, out: Vector3, side: Vector3) -> void:
	for k in 2:
		for sgn: float in [-1.0, 1.0]:
			var j := sin(k * 12.9898 + sgn * 4.1) * 0.5 + 0.5
			var d := 0.35 + 0.6 * k
			var w := 0.32 + 0.14 * j + 0.1 * d
			var c := pool_c + out * d + side * sgn * w
			c.y = maxf(pool_c.y + 0.012, b.height(c.x, c.z) + 0.035)
			var r := 0.17 + 0.06 * (1.0 - j) + 0.04 * (1.0 - d)
			# A flat pentagon, fanned from its first corner: 3 triangles.
			var p0 := c + Vector3(cos(j), 0, sin(j)) * r
			for i in range(1, 4):
				var a0 := TAU * i / 5.0 + j
				var a1 := TAU * (i + 1) / 5.0 + j
				pools.tri(p0, c + Vector3(cos(a0), 0, sin(a0)) * r, c + Vector3(cos(a1), 0, sin(a1)) * r,
					Color.WHITE, Vector3.UP, FOAM, FOAM, FOAM)
