class_name StealthAlarm
extends RefCounted
## Each rise of the alarm with a visible cause (3D3-SM1-finish, audit
## L-D4-S31-05). Read from the extension, never worked out: a step is the
## level `alarm()` rising since the last tick read. Where the extension says
## why and where (`alarm_steps()`, plan D33: a found body, a bell post rung)
## the step pings at that tile in the world, a ring on the ground and one on
## screen. A step with no place (the clock's, or any step while the extension
## has no `alarm_steps()`) rings down from the alarm panel into the playfield.
## The panel pulses with every step. Under reduced motion the rings stand still
## and fade.

## How long a step's ping runs. The panel's rim holds at full for HOLD
## seconds after a step (M108: a swell that stays long enough to read at play
## size), then fades over PULSE. A step's cause badge stands for BADGE
## seconds, popping in over POP and fading over its last FADE.
const PING := 2.0
## A placed ping's widest ring in metres, when its echo starts in its span,
## and how long its flash at the spot lasts (D36).
const WIDE := 2.4
const ECHO := 0.2
const FLASH := 0.4
const HOLD := 0.8
const PULSE := 0.8
const BADGE := 1.8
const POP := 0.15
const FADE := 0.4

## The steps still shown: {level, cause, t, at: Vector3 (only with a place),
## body: Vector3 (a found step's body, where `at` is its finder)}.
var steps: Array[Dictionary] = []
## Where the alarm panel stands, in the anchors' pixels: a Callable returning
## a Rect2, or none to find it from the screen holding the view (its
## `hud.alarm_panel`).
var panel := Callable()
## The steps' causes: a Callable taking the replay and returning
## `alarm_steps()`'s list, or none to call the extension's own when it has it.
var causes := Callable()
var _level := -1
var _tick := -1
var _for := 0


## Reads the heist at `now` (the anchors' clock): forgets everything on a new
## replay or a tick going back, drops steps past their ping, and adds one step
## for each level reached since the last tick read.
func read(view: WorldView, replay: RulebornReplay, now: float) -> void:
	steps = steps.filter(func(k: Dictionary) -> bool: return now - float(k["t"]) < PING)
	if replay == null:
		return
	var id := replay.get_instance_id()
	var tick := replay.tick()
	var level := replay.alarm()
	if id != _for or tick < _tick:
		_for = id
		_tick = tick
		_level = level
		steps.clear()
		return
	if tick == _tick:
		return
	_tick = tick
	if level > _level:
		var why := _causes(replay)
		for l in range(_level + 1, level + 1):
			var k := {"level": l, "cause": "Clock", "t": now}
			var c: Dictionary = why.get(l, {})
			if not c.is_empty():
				k["cause"] = str(c.get("cause", "Clock"))
				if c.has("at"):
					k["at"] = view.world_at(_tile_middle(c["at"]))
					if k["cause"] == "Found":
						k["body"] = k["at"]
						k["at"] = view.world_at(_finder(replay, _tile_middle(c["at"]), int(c.get("guard", -1))))
					if view.events != null:
						view.events.ring(k["at"], FxSkin.ALARM, 2.4)
			steps.append(k)
	_level = level


## The panel's pulse now, 1 at a fresh step, held for HOLD seconds, then
## falling to 0 over PULSE seconds.
func pulse(now: float) -> float:
	var out := 0.0
	for k in steps:
		out = maxf(out, 1.0 - clampf((now - float(k["t"]) - HOLD) / PULSE, 0.0, 1.0))
	return out


## The alarm panel's rect in the anchors' pixels, or an empty Rect2.
func panel_rect(anchors: StealthAnchors) -> Rect2:
	if panel.is_valid():
		return panel.call()
	var host := anchors.view.get_parent() if anchors.view != null else null
	var hud := host.get("hud") as HeistHud if host != null else null
	if hud == null:
		return Rect2()
	var rects: Array = FxAnchors.rects_of([hud.alarm_panel], anchors)
	return rects[0] if not rects.is_empty() else Rect2()


## The panel's glow now: {rect, grow (pixels past its edge), alpha}, or {}
## with no step on show or no panel. Under reduced motion it does not grow.
func glow(anchors: StealthAnchors, calm: bool) -> Dictionary:
	var p := pulse(anchors._time)
	var rect := panel_rect(anchors)
	if p <= 0.0 or rect.size.x <= 0.0:
		return {}
	var m := anchors._metre()
	# A rim that hugs the panel (look round 6): it swells a little as it
	# fades, never into a frame standing off the panel.
	var grow := m * 0.12 if calm else lerpf(m * 0.15, m * 0.12, p)
	return {"rect": rect, "grow": grow, "alpha": p}


## Each step's ring now: {level, cause, at (its centre on screen), r, ry (its
## height below and above its centre, flat for a step from the panel), w (its
## stroke), from, to (the arc drawn, in degrees, clockwise from the right),
## alpha, from_panel}. A placed step rings whole at its source, stepped onto
## the playfield, its ring clear of the panels, when it is off the frame or
## under a panel; a step with no place, or whose
## source is behind the camera, rings down from below the alarm panel (the
## playfield's top middle with no panel) in a half ring that stays in the
## playfield, clear of the panels beside it (audit D4-S23-02).
func marks(anchors: StealthAnchors, m: float, calm: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rect := panel_rect(anchors)
	var room := anchors._room()
	var foot := Vector2(rect.get_center().x, maxf(rect.end.y, room.position.y)) if rect.size.x > 0.0 \
		else Vector2(anchors.size.x * 0.5, room.position.y)
	var cam := anchors._cam()
	for k in steps:
		var age := anchors._time - float(k["t"])
		var u := clampf(age / PING, 0.0, 1.0)
		# Eased out (D36): it leaps from its spot, then settles as it fades.
		var e := 1.0 - pow(1.0 - u, 3.0)
		var w := maxf(5.0, m * 0.13)
		var at := foot
		var from_panel := true
		if k.has("at") and cam != null and not cam.is_position_behind(k["at"]):
			# Stepped in from the playfield's edges by its widest ring (its dark
			# edge counted), so it rings whole there; a source that far inside
			# stands where it is.
			var reach := (m * 1.0 if calm else m * WIDE) + maxf(5.0, m * 0.18) * 1.6
			var lo := room.position + Vector2.ONE * reach
			var hi := room.end - Vector2.ONE * reach
			var p := cam.unproject_position(k["at"])
			at = Vector2(clampf(p.x, lo.x, hi.x) if lo.x <= hi.x else room.get_center().x,
				clampf(p.y, lo.y, hi.y) if lo.y <= hi.y else room.get_center().y)
			from_panel = false
		var r := 0.0
		var echo := 0.0
		var flash := 0.0
		if from_panel:
			var half := maxf(rect.size.x * 0.5, m)
			# Grouped with the panel (look round 4): it opens a little over a
			# metre past the panel's half width, not out across the sky.
			r = half + m * 0.6 if calm else lerpf(half, half + m * 1.2, u)
		else:
			r = m * 1.0 if calm else lerpf(m * 0.4, m * WIDE, e)
			if not calm:
				# Thick as it leaps, thinner as it spreads; a second ripple a beat
				# behind and a flash at the spot as it starts (D36).
				w = maxf(5.0, m * lerpf(0.18, 0.1, u))
				var v := (u - ECHO) / (1.0 - ECHO)
				if v > 0.0:
					echo = m * lerpf(0.3, WIDE * 0.7, 1.0 - pow(1.0 - v, 3.0))
				flash = clampf(1.0 - age / FLASH, 0.0, 1.0)
		# A step with no place ripples flat under its panel (look round 5): its
		# depth below the panel's foot stays well under a metre, while a placed
		# step rings round.
		var ry := r
		if from_panel:
			ry = m * 0.45 if calm else lerpf(m * 0.25, m * 0.6, u)
		var from := 0.0
		var to := 360.0
		if from_panel:
			# The half ring hangs below its centre; where it would reach past the
			# playfield's side, its ends are cut there (its dark edge counted).
			var side := minf(at.x - room.position.x, room.end.x - at.x)
			from = rad_to_deg(acos(clampf(side / (r + w * 1.6), 0.0, 1.0)))
			to = 180.0 - from
		var mk := {"level": int(k["level"]), "cause": str(k["cause"]), "at": at, "r": r, "ry": ry, "w": w,
			"from": from, "to": to, "alpha": 1.0 - u, "from_panel": from_panel, "echo": echo, "flash": flash}
		# A found step pinged at its finder also points at the body it found.
		if not from_panel and k.has("body") and not cam.is_position_behind(k["body"]):
			mk["body"] = cam.unproject_position(k["body"])
		out.append(mk)
	return out


## Each step's cause badge now (M108: what raised the alarm reads at play
## size): {cause, box (in the anchors' pixels), alpha, scale, n, t,
## from_panel, place}. A step from the panel hangs its badge under its ripple,
## below the panel; a placed step stands its badge above its ring. Steps at
## the same moment with the same cause (and place) share one badge, n counting
## them; different causes keep a badge each, side by side under the panel.
## Each badge stands BADGE seconds, pops in
## over POP (not under reduced motion) and fades over its last FADE, and stays
## in the playfield, clear of the panels.
func badges(anchors: StealthAnchors, m: float, calm: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var mks := marks(anchors, m, calm)
	var px := clampf(m * 0.75, 24.0, 64.0)
	var size := Vector2(px * 2.3, px * 1.25)
	var gap := px * 0.25
	for i in mini(mks.size(), steps.size()):
		var age := anchors._time - float(steps[i]["t"])
		if age >= BADGE:
			continue
		var mk: Dictionary = mks[i]
		var t := float(steps[i]["t"])
		var cause := str(mk["cause"])
		var from_panel := bool(mk["from_panel"])
		var place: Variant = null if from_panel else steps[i].get("at")
		# Steps at the same moment share a badge only with the same cause and,
		# for placed steps, the same place: two causes at once keep a badge each.
		var same := out.filter(func(b: Dictionary) -> bool:
			return is_equal_approx(t, float(b["t"])) and str(b["cause"]) == cause \
				and bool(b["from_panel"]) == from_panel and b["place"] == place)
		if not same.is_empty():
			same[0]["n"] = int(same[0]["n"]) + 1
			continue
		var at: Vector2 = mk["at"]
		var top := at.y + m * 0.75 if from_panel else at.y - m * 0.9 - size.y
		out.append({"cause": cause, "box": Rect2(Vector2(at.x - size.x * 0.5, top), size),
			"alpha": clampf((BADGE - age) / FADE, 0.0, 1.0),
			"scale": 1.0 if calm else 1.0 + 0.3 * (1.0 - clampf(age / POP, 0.0, 1.0)),
			"n": 1, "t": t, "from_panel": from_panel, "place": place})
	# Badges under the panel from the same moment stand side by side, as a row
	# centred under it.
	var rows := {}
	for b in out:
		if bool(b["from_panel"]):
			var key := snappedf(float(b["t"]), 0.001)
			if not rows.has(key):
				rows[key] = []
			rows[key].append(b)
	for key: float in rows:
		var row: Array = rows[key]
		for k in row.size():
			var box: Rect2 = row[k]["box"]
			box.position.x += (k - (row.size() - 1) * 0.5) * (size.x + gap)
			row[k]["box"] = box
	for b in out:
		var box: Rect2 = b["box"]
		box.position += anchors.into_playfield(box)
		b["box"] = box
	return out


## A cause's icon in `box`, as filled polygons: a clock face with its hands
## (Clock), an eye (Found), a bell (Bell). Rings are drawn as quads, so each
## polygon fills without holes.
static func icon(cause: String, box: Rect2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var c := box.get_center()
	var r := minf(box.size.x, box.size.y) * 0.42
	match cause:
		"Found":
			# The eye's almond outline, then its pupil.
			var n := 16
			var lid := r * 0.14
			for side: float in [-1.0, 1.0]:
				for k in n:
					var a0 := lerpf(-1.0, 1.0, float(k) / n)
					var a1 := lerpf(-1.0, 1.0, float(k + 1) / n)
					var p0 := Vector2(a0 * r, side * r * 0.62 * (1.0 - a0 * a0))
					var p1 := Vector2(a1 * r, side * r * 0.62 * (1.0 - a1 * a1))
					var nrm := (p1 - p0).orthogonal().normalized() * lid
					out.append(PackedVector2Array([c + p0 - nrm, c + p1 - nrm, c + p1 + nrm, c + p0 + nrm]))
			out.append(_disc(c, r * 0.3, 12))
		"Bell":
			# The bell's dome and flare, then its clapper.
			var body := PackedVector2Array()
			var top := c + Vector2(0, -r * 0.95)
			for k in 9:
				var a := PI + PI * float(k) / 8.0
				body.append(top + Vector2(cos(a) * r * 0.5, (sin(a) + 1.0) * r * 0.5))
			body.append(c + Vector2(r * 0.55, r * 0.4))
			body.append(c + Vector2(r * 0.9, r * 0.62))
			body.append(c + Vector2(-r * 0.9, r * 0.62))
			body.append(c + Vector2(-r * 0.55, r * 0.4))
			out.append(body)
			out.append(_disc(c + Vector2(0, r * 0.82), r * 0.2, 10))
		_:
			# The clock's face as a ring of quads, then its two hands.
			var n := 20
			var t := r * 0.17
			for k in n:
				var d0 := Vector2.from_angle(TAU * float(k) / n)
				var d1 := Vector2.from_angle(TAU * float(k + 1) / n)
				out.append(PackedVector2Array([c + d0 * (r - t), c + d1 * (r - t), c + d1 * r, c + d0 * r]))
			var hw := r * 0.09
			out.append(PackedVector2Array([c + Vector2(-hw, hw), c + Vector2(-hw, -r * 0.62),
				c + Vector2(hw, -r * 0.62), c + Vector2(hw, hw)]))
			out.append(PackedVector2Array([c + Vector2(-hw, -hw), c + Vector2(r * 0.5, -hw),
				c + Vector2(r * 0.5, hw), c + Vector2(-hw, hw)]))
	return out


static func _disc(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		out.append(c + Vector2.from_angle(TAU * float(k) / n) * r)
	return out


## The band a mark of marks() is drawn as, in the anchors' pixels: its ring
## (`edge` false) or its dark edge under it (`edge` true). A step's ripple from
## the panel tapers to nothing at both ends of its arc (look round 7), so it
## reads as a crescent under the panels, not a line running on behind them.
static func band_of(mk: Dictionary, edge: bool) -> PackedVector2Array:
	var w0 := float(mk["w"]) * (1.6 if edge else 1.0)
	var taper := bool(mk.get("from_panel", false))
	var c: Vector2 = mk["at"]
	var r := float(mk["r"])
	var ry := float(mk.get("ry", r))
	var from := float(mk["from"])
	var to := float(mk["to"])
	var n := maxi(3, int(absf(to - from) / 6.0))
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for k in n + 1:
		var d := Vector2.from_angle(deg_to_rad(lerpf(from, to, float(k) / n)))
		var p := c + Vector2(d.x * r, d.y * ry)
		var w := w0 * sin(PI * float(k) / n) if taper else w0
		outer.append(p + d * w)
		inner.append(p - d * w)
	inner.reverse()
	return outer + inner


func _causes(replay: RulebornReplay) -> Dictionary:
	var out := {}
	var list: Array = []
	if causes.is_valid():
		list = causes.call(replay)
	elif replay.has_method("alarm_steps"):
		list = replay.call("alarm_steps")
	for s: Variant in list:
		var d := s as Dictionary
		if d != null and d.has("level"):
			out[int(d["level"])] = d
	return out


## Where a found body was found from: the extension does not name the finder
## (alarm_steps() gives the body's tile), so the step stands at the guard
## nearest the body, awake, when the level rises (SM1-R10's default), or at
## the body when none stands.
static func _finder(replay: RulebornReplay, body: Vector2, found: int) -> Vector2:
	var best := body
	var near := INF
	var guards := replay.guards()
	for i in guards.size():
		var g: Dictionary = guards[i]
		var d := (g["at"] as Vector2).distance_to(body)
		if not g["down"] and d < near:
			near = d
			best = g["at"]
	return best


## A tile's middle, for a cause given as a tile (Vector2i); a point (Vector2)
## stands as it is.
static func _tile_middle(at: Variant) -> Vector2:
	if at is Vector2i:
		return Vector2(at) + Vector2(0.5, 0.5)
	return at
