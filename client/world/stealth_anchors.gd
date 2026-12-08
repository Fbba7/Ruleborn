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
## How fast the meter's shown suspicion closes on the read one, per second:
## most of a rise shows in a quarter second (D30).
const FILL_RATE := 12.0
## The marker's size, in shares of a metre on screen, and its least size in
## pixels at play zoom.
const MARK := 0.7
const MARK_MIN := 38.0
## The gap a mark keeps from a panel it is pushed off.
const PAD := 3.0
## The capture's ring, in metres: still under reduced motion, widest at the
## burst's end; the echo starts this far into the burst; the callout pops in
## and the flash fades over these seconds (D36).
const RING_CALM := 0.9
const RING_WIDE := 2.2
const ECHO := 0.25
const POP_IN := 0.25
const FLASH := 0.35
## The callout's plate at its pop's peak, and its halo, in metres (D36).
const POP_PEAK := 1.1
const HALO := 0.22
## How long a cause badge's ring takes to swell and fade (D36, round 4).
const BADGE_RING := 0.9

## The heist's moments shown where they happen: the captures (D7-S31-08).
var events := StealthEvents.new()
## The zones' ease on a change of shown guard (D30).
var zone_ease := StealthEase.new()
## Each rise of the alarm, pinged at its cause (L-D4-S31-05).
var alarm := StealthAlarm.new()
## Each mark drawn this frame and where it stands on screen, pushed into the
## playfield (D4-S23-02): {i, bounds}, the guards' and the crew's.
var guard_marks: Array[Dictionary] = []
var crew_marks: Array[Dictionary] = []
## How many times into_playfield searched for a move (the tests' measure of
## its cost, §21.3).
var searches := 0
## Each guard's last state and when it changed: index -> {state, t}.
var _seen_state := {}
## The replay `_seen_state` belongs to.
var _seen_for := 0
## Each guard's meter as shown, easing toward its suspicion: {v, t}.
var _filled := {}
## Whether `_on_screen` is placing a crew member's chip (FxAnchors' `_draw_crew`
## asks it once a member, for the point over the head).
var _crew_at := false
## The screen's panels while a paint runs, read once for all its marks.
var _panels: Variant = null


## Forgets the last states when the view shows another replay, so no guard
## swells on a new replay's first frame for a change it never made.
func follow(replay: RulebornReplay) -> void:
	var id := replay.get_instance_id() if replay != null else 0
	if id != _seen_for:
		_seen_state.clear()
		_filled.clear()
		_seen_for = id


func tick(delta: float) -> void:
	super.tick(delta)
	if view != null:
		events.read(view, view.replay, _time)
		alarm.read(view, view.replay, _time)
		zone_ease.tick(view, delta)


## The alarm shows at its panel and at its cause's spot, never as a red frame
## round the whole screen (3D3-SM1-polish, D36).
func _draw_edge(_calm: bool) -> void:
	pass


## Each capture still shown, worked out without drawing it: the member `i`,
## where it was caught on screen `at`, the red ring's radius `ring` (0 once
## its burst is over), its centre `ring_at` and widest `reach` (kept off the
## panels), the callout's `words`, `box` (at rest), `drawn` (its pop's peak and halo, which
## is what is placed) and `alpha`. The camera
## is never moved for it, and a capture off screen shows nothing.
func capture_marks(m: float, calm: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var font := FxSkin.words()
	var px := int(clampf(m * 0.46, 32.0, 52.0))
	for k in events.captures:
		var at := _on_screen(k["at"])
		if at == OFF:
			continue
		var age := _time - float(k["t"])
		var u := clampf(age / StealthEvents.BURST, 0.0, 1.0)
		var ring := 0.0
		var echo := 0.0
		var width := 0.0
		if age < StealthEvents.BURST:
			# Eased out (D36): it leaps out from the figure, then settles.
			ring = m * (RING_CALM if calm else lerpf(0.4, RING_WIDE, _ease_out(u)))
			width = maxf(5.0, m * (0.16 - 0.05 * u))
			# A second, fainter ring a beat behind, so the burst reads as a
			# spreading shock, not one line.
			var v := (u - ECHO) / (1.0 - ECHO)
			if not calm and v > 0.0:
				echo = m * lerpf(0.3, RING_WIDE * 0.72, _ease_out(v))
		var words := Strings.t("RESULT_MOMENT_CAUGHT", Strings.term("ROLE", str(k["role"])))
		var w := font.get_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, -1, px).x + px
		# Below the feet, so the member's own chip above its head stays clear;
		# kept on screen and off the panels.
		# Placed by what it draws at its largest, the plate at its pop's peak
		# and its halo round that (D36), so neither spills over a figure, a chip
		# or a panel as it pops in.
		var rest := Vector2(w, px * 1.35)
		var pad := rest * (POP_PEAK - 1.0) * 0.5 + Vector2.ONE * m * HALO * POP_PEAK
		var drawn := Rect2(at + Vector2(-w * 0.5, m * 0.45) - pad, rest + pad * 2.0)
		drawn.position = drawn.position.clamp(Vector2(8, 8), size - drawn.size - Vector2(8, 8))
		# Its halo is the gap the plate keeps from what it clears.
		drawn = _clear_of_figures(drawn, px, 2.0)
		drawn = _off_panels(drawn, px)
		drawn.position += into_playfield(drawn)
		var box := Rect2(drawn.position + pad, rest)
		# The ring at its widest, stepped clear of the panels (D4-S23-02).
		var reach := m * (RING_CALM if calm else RING_WIDE) + maxf(5.0, m * 0.16)
		var ring_at := at + into_playfield(Rect2(at - Vector2(reach, reach), Vector2(reach, reach) * 2.0))
		var fade := StealthEvents.CALLOUT - age
		# The callout pops in, a little past full and back (not under reduced
		# motion), and a white flash marks the spot as the burst starts.
		var pop := 1.0 if calm else _pop_in(clampf(age / POP_IN, 0.0, 1.0))
		var flash := 0.0 if calm else clampf(1.0 - age / FLASH, 0.0, 1.0)
		out.append({"i": int(k["i"]), "at": at, "ring_at": ring_at, "reach": reach, "ring": ring, "echo": echo,
			"width": width, "flash": flash, "pop": pop, "words": words, "box": box, "drawn": drawn, "px": px,
			"alpha": clampf(fade / 0.4, 0.0, 1.0), "burst": 1.0 - u})
	return out


static func _ease_out(u: float) -> float:
	return 1.0 - pow(1.0 - u, 3.0)


## 0.6 to 1.1 and back to 1 over `u` 0 to 1.
static func _pop_in(u: float) -> float:
	if u < 0.6:
		return lerpf(0.6, POP_PEAK, _ease_out(u / 0.6))
	return lerpf(POP_PEAK, 1.0, (u - 0.6) / 0.4)


## `box` stepped clear of every figure standing on screen (feet to head) and
## every chip drawn this frame, so the play area keeps its figures readable
## (look round 3, scoring-sheet line 9): below all it covers, or above them
## where below leaves the screen or covers a panel, `gap` pixels from what it
## clears (a quarter of `px` when not given). A few steps at most.
func _clear_of_figures(box: Rect2, px: float, gap := -1.0) -> Rect2:
	var shapes := figure_bounds()
	for mk: Dictionary in guard_marks + crew_marks:
		shapes.append(mk["bounds"])
	if gap < 0.0:
		gap = px * 0.25
	var fits := func(b: Rect2) -> bool:
		return b.position.y >= 8.0 and b.end.y <= size.y - 8.0 and not _covers_panel(b, px)
	for step in 4:
		var hit := Rect2()
		for r in shapes:
			if box.intersects(r):
				hit = r if hit.size == Vector2.ZERO else hit.merge(r)
		if hit.size == Vector2.ZERO:
			break
		var down := Rect2(Vector2(box.position.x, hit.end.y + gap), box.size)
		var up := Rect2(Vector2(box.position.x, hit.position.y - gap - box.size.y), box.size)
		box = down if fits.call(down) or not fits.call(up) else up
	return box


## Each figure shown, guard or crew, as its box on screen from its feet to its
## head, a little wider than the body and a little below the feet.
func figure_bounds() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var cam := _cam()
	if view == null or cam == null:
		return out
	var nodes: Array[Node3D] = []
	nodes.append_array(view._guards)
	nodes.append_array(view._crew)
	for n in nodes:
		if not n.visible or cam.is_position_behind(n.position):
			continue
		var feet := cam.unproject_position(n.position)
		var head := cam.unproject_position(n.position + Vector3(0, float(n.get_meta("head", 1.2)), 0))
		var tall := feet.y - head.y
		if tall <= 0.0:
			continue
		out.append(Rect2(Vector2(feet.x - tall * 0.35, head.y), Vector2(tall * 0.7, tall * 1.15)))
	return out


## The share of each of the meter's three steps that `suspicion` fills.
static func meter(suspicion: float) -> Array[float]:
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
	var out := {"state": state, "meter": meter(_fill(index, float(g.get("suspicion", 0)))), "grow": grow, "at": centre,
		"radius": reach}
	if g.has("heard") and heard_at != FxAnchors.OFF and heard_at.distance_to(centre) > 1.0:
		var a := (heard_at - centre).angle()
		out["heard"] = a
		for p in _pointer(centre, a, s * grow):
			bounds = bounds.expand(p)
	out["bounds"] = bounds
	return out


## The suspicion guard `index`'s meter shows: it closes on `read` at
## FILL_RATE on the anchors' clock, and is `read` itself on the first frame
## and under reduced motion.
func _fill(index: int, read: float) -> float:
	var was: Dictionary = _filled.get(index, {})
	var v := read
	if not was.is_empty() and not Settings.reduced_motion:
		v = lerpf(float(was["v"]), read, 1.0 - exp(-(_time - float(was["t"])) * FILL_RATE))
		if absf(v - read) < 1.0:
			v = read
	_filled[index] = {"v": v, "t": _time}
	return v


func _draw_guards(replay: RulebornReplay, m: float, calm: bool) -> void:
	follow(replay)
	guard_marks = []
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
			_filled.erase(i)
			var zz := Rect2(at + Vector2(-s * 0.6, -s * 0.9), Vector2(s * 1.5, s * 1.1))
			var off := into_playfield(zz)
			at += off
			guard_marks.append({"i": i, "bounds": Rect2(zz.position + off, zz.size)})
			_stars(at, s, calm)
			FxIcons.bubble(self, at + Vector2(s * 0.5, -s * 0.5), s * 0.7, "z", Color("#DDE3F2"))
			continue
		var heard_at := OFF
		var tile := StealthZones.held(view, i)
		if tile.x >= 0:
			g = g.duplicate()
			g["heard"] = tile
			heard_at = _cam().unproject_position(view.world_at(Vector2(tile) + Vector2(0.5, 0.5)))
		var mk := marker(g, at, s, i, heard_at)
		var push := into_playfield(mk["bounds"])
		if push != Vector2.ZERO:
			mk = marker(g, at + push, s, i, heard_at)
		guard_marks.append({"i": i, "bounds": mk["bounds"]})
		_paint_marker(mk, s)


## FxAnchors' crew chips, each pushed into the playfield with its eye and
## name tag (D4-S23-02): `_on_screen` moves the point over each head.
func _draw_crew(replay: RulebornReplay, m: float, calm: bool) -> void:
	crew_marks = []
	_crew_at = true
	super._draw_crew(replay, m, calm)
	_crew_at = false


## A point on screen; while the crew's chips are placed, the point over a
## member's head, moved so its whole chip (FxAnchors' caret, bars, pip, eye,
## name tag and its step aside from a guard on its spot) clears the panels.
func _on_screen(at: Vector3) -> Vector2:
	var p := super._on_screen(at)
	if not _crew_at or p == OFF:
		return p
	var w := clampf(clampf(_metre(), 18.0, 120.0) * 0.8, 40.0, 110.0)
	var step := Vector2.ZERO
	for gn: Node3D in view._guards:
		if Vector2(gn.position.x - at.x, gn.position.z - at.z).length() < 0.7:
			step = Vector2(-w * 1.05, w * 0.3)
	var top := -w * 0.3 - (w * 0.6 if names_for > 0.0 else 0.0)
	var box := Rect2(p + step + Vector2(-w * 0.6, top), Vector2(w * 1.2, w * 0.45 - top))
	var i := -1
	for k in view._crew.size():
		var n := view._crew[k].position
		if Vector2(n.x - at.x, n.z - at.z).length() < 0.01:
			i = k
			break
	if view.in_sight.has(i):
		box = box.expand(p + step + Vector2(w * (-1.15 if step.x < 0.0 else 1.15), w * 0.15))
	var push := into_playfield(box)
	crew_marks.append({"i": i, "bounds": Rect2(box.position + push, box.size)})
	return p + push


## A paint reads the screen's panels once, for every mark it keeps off them
## (§21.3's frame budget on a phone).
func _paint() -> void:
	_panels = null
	_panels = _all_panels()
	super._paint()
	_panels = null


## The screen's panels (keep_off, keep_soft), each once: while a paint runs,
## as read at its start.
func _all_panels() -> Array:
	if _panels != null:
		return _panels
	var out: Array = []
	for r: Variant in super._all_panels():
		if not out.has(r):
			out.append(r)
	return out


## The least move that takes `box` inside the screen and off every panel
## (keep_off, keep_soft): first onto the screen where it hangs past an edge,
## then aside, up or down past one panel or two (stacked panels at once), the
## shortest move that clears them all, toward the middle where it can. Zero where it needs none; where no move
## clears them all, the one that leaves the least of it over a panel.
func into_playfield(box: Rect2) -> Vector2:
	var screen := Rect2(Vector2.ZERO, size)
	var onto := Vector2.ZERO
	if box.size.x <= size.x and box.size.y <= size.y:
		onto = box.position.clamp(Vector2.ZERO, size - box.size) - box.position
	var b := Rect2(box.position + onto, box.size)
	var panels := _all_panels()
	# A box on screen and clear of every panel needs no move: the search's
	# first try, the zero move, costs nothing, and no other costs less.
	if screen.encloses(b) and not panels.any(func(r: Rect2) -> bool: return b.intersects(r)):
		return onto
	searches += 1
	var xs: Array[float] = [0.0]
	var ys: Array[float] = [0.0]
	for r: Rect2 in panels:
		xs.append_array([r.position.x - b.end.x - PAD, r.end.x + PAD - b.position.x])
		ys.append_array([r.position.y - b.end.y - PAD, r.end.y + PAD - b.position.y])
	var best := Vector2.ZERO
	var least := INF
	for x in xs:
		for y in ys:
			var mv := Vector2(x, y)
			var c := Rect2(b.position + mv, b.size)
			var over := 0.0
			for r: Rect2 in panels:
				if c.intersects(r):
					over += c.intersection(r).get_area()
			# On screen and clear first, then the least covered, then the
			# shortest, a step toward the screen's edge counted twice: a mark
			# under the bottom controls rises into the playfield, not below them.
			var out := (c.get_center() - b.get_center()) * (b.get_center() - screen.get_center()).sign()
			var cost := over * 1e6 + mv.length() + maxf(out.x, 0.0) + maxf(out.y, 0.0) \
				+ (0.0 if screen.encloses(c) else 1e12)
			if cost < least:
				least = cost
				best = mv
	return onto + best


## FxAnchors' bubbles, each stepped clear of every guard's chip drawn this
## frame (D4-S23-02: the words never cover the pips): above the chip, or
## below it where above leaves the screen or covers a panel; the tail's root
## moves with the bubble, its point stays at the head.
func _speech_items(replay: RulebornReplay, m: float, calm: bool) -> Array[Dictionary]:
	var items := super._speech_items(replay, m, calm)
	var placed: Array[Rect2] = []
	for it in items:
		var box: Rect2 = it["box"]
		var px: float = it["px"]
		var was := box.position
		for mk: Dictionary in guard_marks:
			var chip: Rect2 = mk["bounds"]
			if not box.intersects(chip):
				continue
			var up := Rect2(Vector2(box.position.x, chip.position.y - box.size.y - px * 0.2), box.size)
			var down := Rect2(Vector2(box.position.x, chip.end.y + px * 0.2), box.size)
			var fits := func(b: Rect2) -> bool:
				return b.position.y >= px * 0.2 and b.end.y <= size.y - px * 0.2 and not _covers_panel(b, px)
			box = up if fits.call(up) or not fits.call(down) else down
		if box.position != was:
			var tail: PackedVector2Array = it["tail"]
			if tail.size() == 3:
				tail[0] += box.position - was
				tail[1] += box.position - was
			it["box"] = box
			it["tail"] = tail
			it["over"] = tail.is_empty() or _covers_panel(box, px)
		placed.append(box)
	speech_boxes = placed
	return items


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
		var at: Vector2 = mk["ring_at"]
		var r: float = mk["ring"]
		var flash: float = mk["flash"]
		if flash > 0.0:
			var fr := m * lerpf(0.5, 0.9, 1.0 - flash)
			FxPen.polygon(self, _disc(at, fr * 1.5), Color(FxSkin.ALARM, flash * 0.35))
			FxPen.polygon(self, _disc(at, fr), Color(1.0, 0.92, 0.9, flash * 0.85))
		if r > 0.0:
			var a: float = 0.3 + 0.7 * float(mk["burst"])
			var w: float = mk["width"]
			var echo: float = mk["echo"]
			if echo > 0.0:
				FxPen.polygon(self, _band(at, echo, 0.0, 360.0, w * 0.6, true), Color(FxSkin.ALARM, a * 0.55))
			FxPen.polygon(self, _band(at, r, 0.0, 360.0, w * 1.7, true), Color(FxSkin.ALARM_DEEP, a * 0.6))
			FxPen.polygon(self, _band(at, r, 0.0, 360.0, w, true), Color(FxSkin.ALARM, a))
			FxPen.polygon(self, _band(at, r, 0.0, 360.0, w * 0.35, true), Color(1.0, 0.85, 0.85, a * 0.8))
		var px: int = mk["px"]
		var alpha: float = mk["alpha"]
		var s: float = mk["pop"]
		var box: Rect2 = mk["box"]
		box = Rect2(box.get_center() - box.size * s * 0.5, box.size * s)
		# A soft red halo behind it, as the alarm's badges have, so it stands off
		# the ground at the play camera (D36).
		var halo := m * HALO * s
		FxPen.polygon(self, FxPen.rounded(box.grow(halo), px * 0.6 * s + halo), Color(FxSkin.ALARM, 0.35 * alpha))
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color(FxSkin.ALARM_DEEP, 0.92 * alpha)
		plate.border_color = Color(FxSkin.INK_LINE, alpha)
		plate.set_border_width_all(3)
		plate.set_corner_radius_all(int(px * 0.6 * s))
		FxPen.style_box(self, plate, box)
		var tpx := int(px * s)
		FxPen.string(self, font, Vector2(box.position.x, box.get_center().y + tpx * 0.36), str(mk["words"]),
			HORIZONTAL_ALIGNMENT_CENTER, box.size.x, tpx, Color(Color.WHITE, alpha))
	_draw_alarm(m, calm)
	_draw_badge_rings(m, calm)
	_draw_badges(m, calm)


## Each alarm step (L-D4-S31-05): the alarm panel's glow, and a ring at the
## step's cause, a full ring at a place in the world or a half ring hanging
## from the panel's foot into the playfield.
func _draw_alarm(m: float, calm: bool) -> void:
	var g := alarm.glow(self, calm)
	if not g.is_empty():
		var a: float = g["alpha"]
		var box: Rect2 = (g["rect"] as Rect2).grow(float(g["grow"]))
		# Two closed strokes round the panel, its soft halo and its bright edge,
		# so the middle stays hollow (a style box through FxPen fills it).
		var ring := FxPen.rounded(box, m * 0.25)
		ring.append(ring[0])
		# The bright band runs from close against the panel to a fifth of a
		# metre out (D36: the HUD panel stands over the marks, so the glow at
		# the panel is its rim, and it must be wide enough to read at play size).
		var bw := maxf(6.0, m * 0.2)
		FxPen.polyline(self, ring, Color(FxSkin.ALARM_DEEP, a * 0.55), bw + m * 0.08)
		FxPen.polyline(self, ring, Color(FxSkin.ALARM, a), bw)
		# A hot, saturated core along the rim (M108; D36 round 4: a pale core
		# read as a thin pink line), so the swell reads at play size.
		FxPen.polyline(self, ring, Color(1.0, 0.32, 0.22, a), maxf(2.0, m * 0.06))
		# A fine light filament just inside it, on the panel's side (M108's
		# light core), so the rim keeps its heat without turning pink.
		var inner := FxPen.rounded(box.grow(-m * 0.06), maxf(1.0, m * 0.25 - m * 0.06))
		inner.append(inner[0])
		FxPen.polyline(self, inner, Color(1.0, 0.9, 0.85, a), maxf(1.5, m * 0.025))
	for mk in alarm.marks(self, m, calm):
		var a: float = mk["alpha"]
		var at: Vector2 = mk["at"]
		var flash: float = mk["flash"]
		if flash > 0.0:
			var fr := m * lerpf(0.4, 0.8, 1.0 - flash)
			FxPen.polygon(self, _disc(at, fr * 1.5), Color(FxSkin.ALARM, flash * 0.35))
			FxPen.polygon(self, _disc(at, fr), Color(1.0, 0.92, 0.9, flash * 0.8))
		var echo: float = mk["echo"]
		if echo > 0.0:
			FxPen.polygon(self, _band(at, echo, 0.0, 360.0, float(mk["w"]) * 0.6, true), Color(FxSkin.ALARM, a * 0.5))
		if mk.has("body"):
			# From the finder's ring to the body it found, with a dot there.
			var to: Vector2 = mk["body"]
			var off := at.direction_to(to) * float(mk["r"])
			var line := PackedVector2Array([at + off, to])
			var lw := maxf(3.0, m * 0.07)
			FxPen.polyline(self, line, Color(FxSkin.ALARM_DEEP, a * 0.6), lw + m * 0.05)
			FxPen.polyline(self, line, Color(FxSkin.ALARM, a), lw)
			FxPen.polygon(self, _disc(to, m * 0.12), Color(FxSkin.ALARM, a))
		FxPen.polygon(self, StealthAlarm.band_of(mk, true), Color(FxSkin.ALARM_DEEP, a * 0.6))
		FxPen.polygon(self, StealthAlarm.band_of(mk, false), Color(FxSkin.ALARM, a))


## The ring round a cause badge (D36, round 4): it swells once from the
## badge's halo out to most of a metre and fades, so the step's ping lands on
## its cause. Calm keeps it still and faint. Empty for a badge with no ring.
func _badge_ring(b: Dictionary, m: float, calm: bool) -> Dictionary:
	var box: Rect2 = b["box"]
	var s: float = b["scale"]
	box = Rect2(box.get_center() - box.size * s * 0.5, box.size * s)
	var u := 0.4 if calm else clampf((_time - float(b["t"])) / BADGE_RING, 0.0, 1.0)
	var e := 1.0 - (1.0 - u) * (1.0 - u)
	var g := m * lerpf(0.3, 0.75, e)
	var alpha: float = float(b["alpha"]) * (0.5 if calm else 1.0 - u * u)
	return {"rect": box.grow(g), "radius": box.size.y * 0.5 + g, "alpha": alpha,
		"width": maxf(4.0, m * 0.12)}


func _draw_badge_rings(m: float, calm: bool) -> void:
	for b in alarm.badges(self, m, calm):
		var r := _badge_ring(b, m, calm)
		var a: float = r["alpha"]
		if a <= 0.0:
			continue
		var ring := FxPen.rounded(r["rect"], r["radius"])
		ring.append(ring[0])
		var w: float = r["width"]
		FxPen.polyline(self, ring, Color(FxSkin.ALARM_DEEP, a * 0.6), w + m * 0.06)
		FxPen.polyline(self, ring, Color(FxSkin.ALARM, a), w)
		FxPen.polyline(self, ring, Color(1.0, 0.75, 0.6, a), maxf(2.0, w * 0.35))


## Each step's cause badge (M108): a red pill with the cause's icon and the
## levels it added, under the panel's ripple or above a placed ring.
func _draw_badges(m: float, calm: bool) -> void:
	var font := FxSkin.words()
	for b in alarm.badges(self, m, calm):
		var a: float = b["alpha"]
		var box: Rect2 = b["box"]
		var s: float = b["scale"]
		box = Rect2(box.get_center() - box.size * s * 0.5, box.size * s)
		var h := box.size.y
		var pill := FxPen.rounded(box, h * 0.5)
		# A soft red glow behind it, so it stands off the sky and the ground.
		var halo := m * 0.22
		FxPen.polygon(self, FxPen.rounded(box.grow(halo), h * 0.5 + halo), Color(FxSkin.ALARM, a * 0.35))
		FxPen.polygon(self, FxPen.rounded(box.grow(maxf(2.0, m * 0.04)), h * 0.5 + m * 0.04),
			Color(FxSkin.INK_LINE, a * 0.85))
		FxPen.polygon(self, pill, Color(FxSkin.ALARM_DEEP, a))
		var edge := pill.duplicate()
		edge.append(edge[0])
		FxPen.polyline(self, edge, Color(FxSkin.ALARM, a), maxf(2.0, m * 0.04))
		var square := Rect2(box.position + Vector2(h * 0.12, h * 0.1), Vector2(h * 0.8, h * 0.8))
		for poly in StealthAlarm.icon(str(b["cause"]), square):
			FxPen.polygon(self, poly, Color(Color.WHITE, a))
		var px := int(h * 0.62)
		var left := square.end.x
		FxPen.string(self, font, Vector2(left, box.position.y + h * 0.5 + px * 0.36), "+%d" % int(b["n"]),
			HORIZONTAL_ALIGNMENT_CENTER, box.end.x - left - h * 0.15, px, Color(Color.WHITE, a))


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
