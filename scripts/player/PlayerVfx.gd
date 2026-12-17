class_name PlayerVfx
extends RefCounted
## Handles Lily's transient VFX: Star-Ride bursts & flash tween, dash particles, and dizzy poof particles.

var _star_ride_tween: Tween = null
var _beam_shimmer_active: bool = false
var _beam_shimmer_phase: float = 0.0
var _shimmer_applied: bool = false


func set_beam_shimmer(active: bool) -> void:
	_beam_shimmer_active = active
	if not active:
		_beam_shimmer_phase = 0.0


func reset_beam_shimmer(owner: Node2D) -> void:
	_beam_shimmer_active = false
	_beam_shimmer_phase = 0.0
	_shimmer_applied = false
	if owner != null:
		owner.modulate = Color.WHITE


func is_beam_shimmer_active() -> bool:
	return _beam_shimmer_active


func apply_beam_shimmer(owner: Node2D, delta: float, allow_modulate: bool) -> void:
	if not allow_modulate:
		return
	if _star_ride_tween != null and is_instance_valid(_star_ride_tween) and _star_ride_tween.is_running():
		return
	if _beam_shimmer_active:
		_beam_shimmer_phase += delta * 7.0
		_shimmer_applied = true
		owner.modulate = Color(
			1.04 + 0.1 * sin(_beam_shimmer_phase),
			1.04 + 0.1 * sin(_beam_shimmer_phase + 2.094),
			1.06 + 0.1 * sin(_beam_shimmer_phase + 4.188),
			1.0
		)
	elif _shimmer_applied:
		_shimmer_applied = false
		owner.modulate = Color.WHITE


func cancel_star_ride_tween() -> void:
	if _star_ride_tween != null and is_instance_valid(_star_ride_tween):
		_star_ride_tween.kill()
	_star_ride_tween = null


func play_star_ride_fx(owner: Node2D, from_pos: Vector2, to_pos: Vector2) -> void:
	cancel_star_ride_tween()
	spawn_star_ride_burst(owner, from_pos + Vector2(0.0, -8.0))
	spawn_star_ride_burst(owner, to_pos + Vector2(0.0, -8.0))
	owner.modulate = Color(1.25, 1.15, 0.78, 1.0)
	_star_ride_tween = owner.create_tween()
	_star_ride_tween.tween_property(owner, "modulate", Color.WHITE, 0.22)


func spawn_star_ride_burst(owner: Node2D, world_pos: Vector2) -> void:
	var parent_node: Node = owner.get_parent()
	if parent_node is World and (parent_node as World).current_room != null:
		parent_node = (parent_node as World).current_room
	if parent_node == null:
		return
	var burst := CPUParticles2D.new()
	burst.z_index = 6
	burst.global_position = world_pos
	burst.emitting = false
	burst.amount = 14
	burst.lifetime = 0.45
	burst.one_shot = true
	burst.explosiveness = 0.92
	burst.direction = Vector2(0.0, -1.0)
	burst.spread = 180.0
	burst.gravity = Vector2(0.0, 45.0)
	burst.initial_velocity_min = 22.0
	burst.initial_velocity_max = 52.0
	burst.scale_amount_min = 2.0
	burst.scale_amount_max = 3.5
	burst.color = Color(1.0, 0.92, 0.48, 1.0)
	parent_node.add_child(burst)
	burst.emitting = true
	owner.get_tree().create_timer(0.55).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)


## One-shot Pegasus Double Jump flutter burst (CPUParticles2D) reusing the star-ride burst pattern.
func spawn_flutter_burst(owner: Node2D, world_pos: Vector2) -> void:
	var parent_node: Node = owner.get_parent()
	if parent_node is World and (parent_node as World).current_room != null:
		parent_node = (parent_node as World).current_room
	if parent_node == null:
		return
	var burst := CPUParticles2D.new()
	burst.z_index = 6
	burst.emitting = false
	burst.amount = 10
	burst.lifetime = 0.4
	burst.one_shot = true
	burst.explosiveness = 0.9
	burst.direction = Vector2(0.0, 1.0)
	burst.spread = 70.0
	burst.gravity = Vector2(0.0, 30.0)
	burst.initial_velocity_min = 14.0
	burst.initial_velocity_max = 34.0
	burst.scale_amount_min = 1.5
	burst.scale_amount_max = 2.5
	burst.color = Color(1.0, 0.82, 0.94, 1.0)
	parent_node.add_child(burst)
	burst.global_position = world_pos
	burst.emitting = true
	var burst_ref: WeakRef = weakref(burst)
	owner.get_tree().create_timer(0.5).timeout.connect(func() -> void:
		var node: Variant = burst_ref.get_ref()
		if node is Node and is_instance_valid(node):
			(node as Node).queue_free()
	)


func play_dizzy_poof(dizzy_particles: CPUParticles2D) -> void:
	if dizzy_particles != null:
		dizzy_particles.emitting = false
		dizzy_particles.restart()
		dizzy_particles.emitting = true


func set_dash_particles(dash_particles: CPUParticles2D, emitting: bool, dash_dir: int = 1) -> void:
	if dash_particles == null:
		return
	if emitting:
		dash_particles.direction = Vector2(-dash_dir, 0.0)
	dash_particles.emitting = emitting
