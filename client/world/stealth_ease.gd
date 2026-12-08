class_name StealthEase
extends RefCounted
## The zones' ease when another guard is chosen (3D3-SM1-finish, D30): the
## new guard's zones fade in on the overlay and the sight edge while the last
## guard's stay on a ghost that fades out, over ZONES seconds. Under reduced
## motion the change is at once. It only fades what StealthZones drew.

## How long the zones take to swap, in seconds.
const ZONES := 0.25

## The last guard's zones while they fade out: the overlay's and the edge's.
var ghost: MeshInstance3D
var ghost_edge: MeshInstance3D
## The guard whose zones were drawn last, and the replay they were read from.
var _guard := -2
var _for := 0
## This ease's clock, and when the last change of guard began.
var _now := 0.0
var _since := -INF


## Called by StealthZones.sight before it replaces the meshes: on a change of
## shown guard within one replay, the old meshes go on the ghosts and the
## fade begins. A new replay, a first drawing or reduced motion fades nothing.
func change(view: WorldView, shown: int) -> void:
	var id := view.replay.get_instance_id() if view.replay != null else 0
	if id != _for:
		_for = id
		_guard = shown
		_since = -INF
		return
	if shown == _guard:
		return
	_guard = shown
	if Settings.reduced_motion or view.overlay.mesh == null:
		_since = -INF
		_apply(view, 1.0)
		return
	if ghost == null:
		ghost = _ghost(view, StealthZones.OPACITY)
		ghost_edge = _ghost(view, StealthZones.EDGE_OPACITY)
	ghost.mesh = view.overlay.mesh
	ghost.transform = view.overlay.transform
	ghost_edge.mesh = view.sight_edge.mesh
	ghost_edge.transform = view.sight_edge.transform
	_since = _now
	_apply(view, 0.0)


## Advances the clock and sets each mesh's opacity for where the fade stands.
func tick(view: WorldView, delta: float) -> void:
	_now += delta
	_apply(view, share())


## How far the fade has come, 0 at the change and 1 once it is over.
func share() -> float:
	if Settings.reduced_motion:
		return 1.0
	return smoothstep(0.0, ZONES, _now - _since)


func _apply(view: WorldView, k: float) -> void:
	if view.overlay.has_meta("stealth"):
		_opacity(view.overlay, StealthZones.OPACITY * k)
		_opacity(view.sight_edge, StealthZones.EDGE_OPACITY * k)
	for mi: MeshInstance3D in [ghost, ghost_edge]:
		if mi != null:
			mi.visible = k < 1.0
			_opacity(mi, (StealthZones.OPACITY if mi == ghost else StealthZones.EDGE_OPACITY) * (1.0 - k))


static func _opacity(mi: MeshInstance3D, value: float) -> void:
	var mat := mi.material_override as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("opacity", value)


static func _ghost(view: WorldView, opacity: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = WorldView.clear_material(opacity)
	mi.visible = false
	view.world.add_child(mi)
	return mi
