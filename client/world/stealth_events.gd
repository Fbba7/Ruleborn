class_name StealthEvents
extends RefCounted
## The heist's moments the stealth marks show where they happen
## (3D3-SM1-finish): a crew member caught (audit D7-S31-08). Read from the
## extension's `crew()` once a tick, never worked out: a capture is a
## member whose `standing` turned "Caught" since the last tick read.

## How long a capture's red ring bursts, and how long its callout stays. The
## burst is long enough to read at the play camera (3D3-SM1-polish, D36).
const BURST := 0.7
const CALLOUT := 2.0

## The captures still shown: {i, at: Vector3 where it stood, t: when, role}.
var captures: Array[Dictionary] = []
## Each member's standing at the last tick read, and that tick and replay.
var _standing := {}
var _tick := -1
var _for := 0


## Reads the heist at `now` (the anchors' clock): forgets everything on a new
## replay or a tick going back, drops captures past their callout, and adds
## a capture for each member caught since the last tick read.
func read(view: WorldView, replay: RulebornReplay, now: float) -> void:
	captures = captures.filter(func(k: Dictionary) -> bool: return now - float(k["t"]) < CALLOUT)
	if replay == null:
		return
	var id := replay.get_instance_id()
	var tick := replay.tick()
	if id != _for or tick < _tick:
		_for = id
		_standing.clear()
		captures.clear()
		_tick = -1
	if tick == _tick:
		return
	_tick = tick
	var crew := replay.crew()
	for i in crew.size():
		var now_standing := str(crew[i]["standing"])
		var was: String = _standing.get(i, "")
		if was != "" and was != "Caught" and now_standing == "Caught":
			captures.append({"i": i, "at": view.world_at(crew[i]["at"]), "t": now, "role": str(crew[i]["role"])})
		_standing[i] = now_standing
