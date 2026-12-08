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

## How long a step's ping runs, and how long the panel pulses.
const PING := 1.2
const PULSE := 0.6

## The steps still shown: {level, cause, t, at: Vector3 (only with a place)}.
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
					if view.events != null:
						view.events.ring(k["at"], FxSkin.ALARM, 2.4)
			steps.append(k)
	_level = level


## The panel's pulse now, 1 at a fresh step falling to 0 over PULSE seconds.
func pulse(now: float) -> float:
	var out := 0.0
	for k in steps:
		out = maxf(out, 1.0 - clampf((now - float(k["t"])) / PULSE, 0.0, 1.0))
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
	var grow := m * 0.12 if calm else lerpf(m * 0.14, m * 0.06, p)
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
	var w := maxf(4.0, m * 0.09)
	var cam := anchors._cam()
	for k in steps:
		var u := clampf((anchors._time - float(k["t"])) / PING, 0.0, 1.0)
		var at := foot
		var from_panel := true
		if k.has("at") and cam != null and not cam.is_position_behind(k["at"]):
			# Stepped in from the playfield's edges by its widest ring (its dark
			# edge counted), so it rings whole there; a source that far inside
			# stands where it is.
			var reach := (m * 1.0 if calm else m * 1.8) + w * 1.6
			var lo := room.position + Vector2.ONE * reach
			var hi := room.end - Vector2.ONE * reach
			var p := cam.unproject_position(k["at"])
			at = Vector2(clampf(p.x, lo.x, hi.x) if lo.x <= hi.x else room.get_center().x,
				clampf(p.y, lo.y, hi.y) if lo.y <= hi.y else room.get_center().y)
			from_panel = false
		var r := 0.0
		if from_panel:
			var half := maxf(rect.size.x * 0.5, m)
			# Grouped with the panel (look round 4): it opens a little over a
			# metre past the panel's half width, not out across the sky.
			r = half + m * 0.6 if calm else lerpf(half, half + m * 1.2, u)
		else:
			r = m * 1.0 if calm else lerpf(m * 0.4, m * 1.8, u)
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
		out.append({"level": int(k["level"]), "cause": str(k["cause"]), "at": at, "r": r, "ry": ry, "w": w,
			"from": from, "to": to, "alpha": 1.0 - u, "from_panel": from_panel})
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


## A tile's middle, for a cause given as a tile (Vector2i); a point (Vector2)
## stands as it is.
static func _tile_middle(at: Variant) -> Vector2:
	if at is Vector2i:
		return Vector2(at) + Vector2(0.5, 0.5)
	return at
