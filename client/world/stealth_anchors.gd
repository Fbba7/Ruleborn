class_name StealthAnchors
extends FxAnchors
## FxAnchors with each guard's one marker for stealth (3D3-SM1-stealth, Q7,
## Q6). Over the head of a guard on its feet stands one chip:
##
##   the meter  a ring of three steps round the chip, filling toward 200,
##              600 and 1000 (the spec's section 3) as its suspicion rises
##   the icon   the state the extension gives, one shape each, read in gray:
##              a closed eye (Unaware), "?" (Suspicious), a magnifier
##              (Investigating), "!" on red (Alerted), an open eye
##              (Searching), a U-turn (Returning)
##   heard      a pointer on the ring toward where a sound came from
##
## A change of state swells the chip for STATE_POP seconds, none under
## reduced motion. The state and the meter are read, never worked out: the
## icon follows `state` whatever `suspicion` says (spec section 3: the state
## is not a function of the meter). A down guard keeps FxAnchors' stars.

const STATES: Array[String] = ["Unaware", "Suspicious", "Investigating", "Alerted", "Searching", "Returning"]
## The thresholds each step of the meter fills toward.
const STEPS := [0.0, 200.0, 600.0, 1000.0]
## Each step's colour when filled: Suspicious, Investigating, Alerted.
const STEP_FILL := [Color("#FFD34A"), Color("#FF9A3A"), Color("#E2536B")]
## Each step's share of the ring, in degrees, and the gap between steps.
const STEP_SWEEP := [72.0, 144.0, 144.0]
const GAP := 7.0
## The chip's radii, in shares of the marker's size: the disc, the ring's
## inner and outer edge, and the heard pointer's reach.
const DISC := 0.37
const RING_IN := 0.38
const RING_OUT := 0.52
const POINT := 0.7
## How long a change of state swells the chip, and by how much.
const STATE_POP := 0.3
const SWELL := 0.22
## The marker's size, in shares of a metre on screen, and its least size in
## pixels at play zoom.
const MARK := 0.7
const MARK_MIN := 38.0

## The heist's moments shown where they happen: the captures (D7-S31-08).
var events := StealthEvents.new()
## Each guard's last state and when it changed: index -> {state, t}.
var _seen_state := {}
## The replay `_seen_state` belongs to.
var _seen_for := 0


## Forgets the last states when the view shows another replay, so no guard
## swells on a new replay's first frame for a change it never made.
func follow(replay: RulebornReplay) -> void:
	var id := replay.get_instance_id() if replay != null else 0
	if id != _seen_for:
		_seen_state.clear()
		_seen_for = id


func tick(delta: float) -> void:
	super.tick(delta)
	if view != null:
		events.read(view, view.replay, _time)


## Each capture still shown, worked out without drawing it: the member `i`,
## where it was caught on screen `at`, the red ring's radius `ring` (0 once
## its burst is over), the callout's `words`, `box` and `alpha`. The camera
## is never moved for it, and a capture off screen shows nothing.
func capture_marks(m: float, calm: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var font := FxSkin.words()
	var px := int(clampf(m * 0.3, 24.0, 36.0))
	for k in events.captures:
		var at := _on_screen(k["at"])
		if at == OFF:
			continue
		var age := _time - float(k["t"])
		var ring := 0.0
		if age < StealthEvents.BURST:
			ring = m * (0.7 if calm else lerpf(0.35, 1.15, age / StealthEvents.BURST))
		var words := Strings.t("RESULT_MOMENT_CAUGHT", Strings.term("ROLE", str(k["role"])))
		var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, -1, px).x + px
		# Below the feet, so the member's own chip above its head stays clear;
		# kept on screen and off the panels.
		var box := Rect2(at + Vector2(-w * 0.5, m * 0.45), Vector2(w, px * 1.35))
		box.position = box.position.clamp(Vector2(8, 8), size - box.size - Vector2(8, 8))
		box = _off_panels(box, px)
		var fade := StealthEvents.CALLOUT - age
		out.append({"i": int(k["i"]), "at": at, "ring": ring, "words": words, "box": box, "px": px,
			"alpha": clampf(fade / 0.4, 0.0, 1.0), "burst": 1.0 - clampf(age / StealthEvents.BURST, 0.0, 1.0)})
	return out


## The share of each of the meter's three steps that `suspicion` fills.
static func meter(suspicion: int) -> Array[float]:
	var out: Array[float] = []
	for k in 3:
		out.append(clampf((float(suspicion) - STEPS[k]) / (STEPS[k + 1] - STEPS[k]), 0.0, 1.0))
	return out


## A state's icon as filled polygons in [-1, 1]², y down.
static func icon(state: String) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	match state:
		"Unaware":
			# A heavy shut lid low in the icon, its lashes hanging below it, the
			# middle left empty: told from the open eye even blurred (M84).
			out.append(_band(Vector2(0, -0.3), 0.82, 22.0, 158.0, 0.3))
			for a: float in [52.0, 76.0, 104.0, 128.0]:
				var d := Vector2.from_angle(deg_to_rad(a))
				var p := Vector2(0, -0.3) + d * 0.9
				out.append(_stroke(p, p + d * 0.36, 0.2))
		"Suspicious":
			out.append(_band(Vector2(0, -0.33), 0.38, 180.0, 330.0, 0.22))
			out.append(_band(Vector2(0, -0.33), 0.38, -30.0, 70.0, 0.22))
			out.append(_stroke(Vector2(0.13, 0.02), Vector2(0.0, 0.32), 0.22))
			out.append(_disc(Vector2(0, 0.66), 0.15))
		"Investigating":
			var c := Vector2(-0.2, -0.2)
			out.append(_band(c, 0.42, 0.0, 180.0, 0.17))
			out.append(_band(c, 0.42, 180.0, 360.0, 0.17))
			out.append(_stroke(c + Vector2(0.36, 0.36), Vector2(0.72, 0.72), 0.28))
		"Alerted":
			out.append(PackedVector2Array([Vector2(-0.18, -0.82), Vector2(0.18, -0.82), Vector2(0.1, 0.32),
				Vector2(-0.1, 0.32)]))
			out.append(_disc(Vector2(0, 0.64), 0.16))
		"Searching":
			# Wide open: a full almond outline and a large pupil filling its middle.
			out.append(_band(Vector2(0, 0.62), 0.98, 216.0, 324.0, 0.18))
			out.append(_band(Vector2(0, -0.62), 0.98, 36.0, 144.0, 0.18))
			out.append(_disc(Vector2.ZERO, 0.4))
		"Returning":
			var c := Vector2(0.0, -0.15)
			out.append(_band(c, 0.42, 180.0, 360.0, 0.2))
			out.append(_stroke(c + Vector2(-0.42, 0.0), Vector2(-0.42, 0.7), 0.2))
			out.append(PackedVector2Array([Vector2(0.12, 0.05), Vector2(0.72, 0.05), Vector2(0.42, 0.5)]))
	return out


## A guard's marker, worked out without drawing it: the state it shows, its
## meter, its swell, where its chip stands and its bounds, and the heard
## pointer's angle when `g` has `heard` and `heard_at` is where that tile is
## drawn. `index` keys the swell's memory of the last state.
func marker(g: Dictionary, at: Vector2, s: float, index: int, heard_at := FxAnchors.OFF) -> Dictionary:
	var state := str(g["state"])
	var last: Dictionary = _seen_state.get(index, {})
	if last.get("state", "") != state:
		last = {"state": state, "t": _time if last.has("state") else -INF}
		_seen_state[index] = last
	var age := _time - float(last["t"])
	var grow := 1.0
	if age < STATE_POP and not Settings.reduced_motion:
		grow = 1.0 + SWELL * (1.0 - age / STATE_POP)
	var centre := at
	var reach := s * RING_OUT * grow * (1.12 if Settings.high_contrast else 1.0)
	var bounds := Rect2(centre - Vector2(reach, reach), Vector2(reach, reach) * 2.0)
	var out := {"state": state, "meter": meter(int(g.get("suspicion", 0))), "grow": grow, "at": centre,
		"radius": reach}
	if g.has("heard") and heard_at != FxAnchors.OFF and heard_at.distance_to(centre) > 1.0:
		var a := (heard_at - centre).angle()
		out["heard"] = a
		for p in _pointer(centre, a, s * grow):
			bounds = bounds.expand(p)
	out["bounds"] = bounds
	return out


func _draw_guards(replay: RulebornReplay, m: float, calm: bool) -> void:
	follow(replay)
	var nodes: Array[Node3D] = view._guards
	var guards := replay.guards()
	for i in mini(guards.size(), nodes.size()):
		var g: Dictionary = guards[i]
		var node := nodes[i]
		var at := _on_screen(node.position + Vector3(0, float(node.get_meta("head", 1.2)) + 0.25, 0))
		if at == OFF:
			continue
		# Big enough that the meter's three steps read at play size; lifted by
		# the swell of the chip past FxAnchors' size so it still clears the head.
		var s := clampf(m * MARK, MARK_MIN, 80.0)
		at.y -= (s - clampf(m * 0.52, 28.0, 72.0)) * RING_OUT
		if g["down"]:
			_seen_state.erase(i)
			_stars(at, s, calm)
			FxIcons.bubble(self, at + Vector2(s * 0.5, -s * 0.5), s * 0.7, "z", Color("#DDE3F2"))
			continue
		var heard_at := OFF
		var tile := StealthZones.held(view, i)
		if tile.x >= 0:
			g = g.duplicate()
			g["heard"] = tile
			heard_at = _cam().unproject_position(view.world_at(Vector2(tile) + Vector2(0.5, 0.5)))
		_paint_marker(marker(g, at, s, i, heard_at), s)


## One guard's chip: the meter's ring on its dark track, the disc in the
## state's colour, the state's icon, and the heard pointer.
func _paint_marker(mk: Dictionary, s: float) -> void:
	var c: Vector2 = mk["at"]
	var state: String = mk["state"]
	var k: float = s * float(mk["grow"])
	var out_r: float = mk["radius"]
	var in_r := k * RING_IN
	if mk.has("heard"):
		FxPen.polygon(self, _pointer(c, float(mk["heard"]), k, 1.6), FxSkin.INK_LINE)
		FxPen.polygon(self, _pointer(c, float(mk["heard"]), k), Palette.PAPER)
	FxPen.circle(self, c, out_r, FxSkin.INK_LINE)
	var shares: Array[float] = mk["meter"]
	var a := -90.0
	for step in 3:
		var sweep: float = STEP_SWEEP[step]
		var from := a + GAP * 0.5
		var to := a + sweep - GAP * 0.5
		var mid_r := (in_r + out_r) * 0.5
		var w := (out_r - in_r) * 0.5
		# The empty part of the step stays a faint groove, so the meter's
		# length reads before it fills.
		FxPen.polygon(self, _band(c, mid_r, from, to, w * 1.1, true), Color(1, 1, 1, 0.16))
		if shares[step] > 0.0:
			FxPen.polygon(self, _band(c, mid_r, from, lerpf(from, to, shares[step]), w * 1.25, true),
				STEP_FILL[step])
		a += sweep
	var fill: Color = STATE_FILL.get(state, Color.WHITE)
	FxPen.circle(self, c, k * DISC, fill)
	var ink := Color.WHITE if state == "Alerted" else FxSkin.INK_LINE
	var r := k * DISC * 0.72
	for poly in icon(state):
		var pts := PackedVector2Array()
		for p in poly:
			pts.append(c + p * r)
		FxPen.polygon(self, pts, ink)


## The heard pointer: a wedge outside the ring toward angle `a`, `by` pixels
## wider all round for its ink edge.
func _pointer(c: Vector2, a: float, k: float, by := 0.0) -> PackedVector2Array:
	var d := Vector2.from_angle(a)
	var side := Vector2(-d.y, d.x)
	var base := c + d * k * (RING_OUT - 0.04)
	var half := k * 0.13 + by
	return PackedVector2Array([c + d * (k * POINT + by), base + side * half, base - side * half])


## The pops, then each capture: a red ring bursting at the spot, and a
## callout plate naming who was caught.
func _draw_pops(m: float, calm: bool) -> void:
	super._draw_pops(m, calm)
	var font := FxSkin.words()
	for mk in capture_marks(m, calm):
		var at: Vector2 = mk["at"]
		var r: float = mk["ring"]
		if r > 0.0:
			var a: float = 0.35 + 0.65 * float(mk["burst"])
			var w := maxf(4.0, m * 0.09)
			FxPen.polygon(self, _band(at, r, 0.0, 360.0, w * 1.6, true), Color(FxSkin.ALARM_DEEP, a * 0.6))
			FxPen.polygon(self, _band(at, r, 0.0, 360.0, w, true), Color(FxSkin.ALARM, a))
		var box: Rect2 = mk["box"]
		var px: int = mk["px"]
		var alpha: float = mk["alpha"]
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color(FxSkin.ALARM_DEEP, 0.92 * alpha)
		plate.border_color = Color(FxSkin.INK_LINE, alpha)
		plate.set_border_width_all(2)
		plate.set_corner_radius_all(int(px * 0.6))
		FxPen.style_box(self, plate, box)
		FxPen.string(self, font, Vector2(box.position.x, box.position.y + px * 1.0), str(mk["words"]),
			HORIZONTAL_ALIGNMENT_CENTER, box.size.x, px, Color(Color.WHITE, alpha))


## A band along a circle's arc, from `from` to `to` degrees (y down,
## clockwise), `w` either side of radius `r`, as one polygon. In unit space
## for the icons, or in pixels when `pixels` (the number of points grows
## with the arc).
static func _band(c: Vector2, r: float, from: float, to: float, w: float, pixels := false) -> PackedVector2Array:
	var n := maxi(3, int(absf(to - from) / (6.0 if pixels else 12.0)))
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for k in n + 1:
		var d := Vector2.from_angle(deg_to_rad(lerpf(from, to, float(k) / n)))
		outer.append(c + d * (r + w * 0.5 * (1.0 if not pixels else 2.0)))
		inner.append(c + d * (r - w * 0.5 * (1.0 if not pixels else 2.0)))
	inner.reverse()
	return outer + inner


static func _stroke(a: Vector2, b: Vector2, w: float) -> PackedVector2Array:
	var side := (b - a).orthogonal().normalized() * w * 0.5
	return PackedVector2Array([a + side, b + side, b - side, a - side])


static func _disc(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 14:
		out.append(c + Vector2.from_angle(TAU * k / 14.0) * r)
	return out
