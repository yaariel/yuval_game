class_name Player
extends CharacterBody2D
## Lily: forgiving kid-friendly platformer controller (REQ-02, REQ-03, REQ-07, REQ-09, AD-6).
## States: IDLE_RUN, JUMP (S1), PUSH_PULL & DIZZY_POOF (S2), DASH (Unicorn Wall-Break Dash).

signal hit_by_zap
signal dizzy_poof_started
signal dizzy_poof_finished
signal dash_started
signal star_ride_performed(from_pos: Vector2, to_pos: Vector2)

enum State { IDLE_RUN, JUMP, PUSH_PULL, DIZZY_POOF, DASH }

@export_group("Movement")
@export var walk_speed: float = 110.0
@export var ground_accel: float = 900.0
@export var ground_friction: float = 1200.0
@export var air_accel: float = 700.0
@export var push_pull_speed: float = 65.0
@export var dizzy_poof_duration: float = 0.6

@export_group("Unicorn Dash")
@export var dash_speed: float = 280.0
@export var dash_duration: float = 0.22
@export var dash_cooldown: float = 0.35

@export_group("Jump")
@export var gravity: float = 900.0
@export var fall_gravity_multiplier: float = 1.25
@export var max_fall_speed: float = 320.0
@export var jump_velocity: float = -320.0
## Releasing jump early multiplies upward speed by this (short hop).
@export var jump_cut_multiplier: float = 0.5
## Seconds after leaving a ledge during which jump still works.
@export var coyote_time: float = 0.12
## Seconds a jump press is remembered before landing.
@export var jump_buffer_time: float = 0.15

var state: State = State.IDLE_RUN
var input_enabled: bool = true
var facing: int = 1

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _grabbed_block: StarBlock = null
var _grab_side: int = 0
var _dizzy_timer: float = 0.0
var _dizzy_target_pos: Vector2 = Vector2.ZERO
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_dir: int = 1
var _dash_id: int = 0
var _can_air_dash: bool = true
var _require_interact_release: bool = false
var _beam_shimmer_sources: Dictionary = {}
var _beam_shimmer_manual: bool = false
var _animator := PlayerAnimator.new()
var _vfx := PlayerVfx.new()
var _flight := PlayerFlight.new()

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D
@onready var head_socket: Marker2D = $HeadSocket
@onready var head_accessory: Sprite2D = $HeadSocket/Accessory
@onready var back_socket: Marker2D = $BackSocket
@onready var back_accessory: Sprite2D = $BackSocket/Accessory
@onready var sparkle_trail: GPUParticles2D = $SparkleTrail
@onready var push_ray_right: RayCast2D = $PushRayRight
@onready var push_ray_left: RayCast2D = $PushRayLeft
@onready var dizzy_particles: CPUParticles2D = $DizzyPoofParticles
@onready var dash_particles: CPUParticles2D = $DashParticles


func _ready() -> void:
	add_to_group("player")
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	_animator.setup(sprite, head_socket, head_accessory, back_socket, back_accessory)


func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		_jump_buffer_timer = 0.0
		_flight.cancel_glide()
		release_grabbed_block()


func set_camera_limits(bounds: Rect2i) -> void:
	camera.limit_left = bounds.position.x
	camera.limit_top = bounds.position.y
	camera.limit_right = bounds.end.x
	camera.limit_bottom = bounds.end.y
	camera.reset_smoothing()


## Teleports Lily (used by World on spawn and at end of DIZZY_POOF).
func place_at(pos: Vector2) -> void:
	_vfx.cancel_star_ride_tween()
	global_position = pos
	velocity = Vector2.ZERO
	state = State.IDLE_RUN
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_grabbed_block = null
	_grab_side = 0
	_require_interact_release = false
	_dizzy_timer = 0.0
	_dash_timer = 0.0
	_dash_cooldown_timer = 0.0
	_can_air_dash = true
	_flight.reset_ground()
	_beam_shimmer_sources.clear()
	_beam_shimmer_manual = false
	_vfx.reset_beam_shimmer(self)
	_vfx.set_dash_particles(dash_particles, false)
	if sprite != null:
		sprite.rotation = 0.0
	if sparkle_trail.emitting:
		sparkle_trail.restart()
	reset_physics_interpolation()
	camera.reset_smoothing()


## Returns the StarBlock Lily is currently standing on (floor collider), or null.
func get_standing_star_block() -> StarBlock:
	if not is_on_floor() or state == State.DIZZY_POOF or state == State.DASH:
		return null
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		if col.get_normal().y < -0.5 and col.get_collider() is StarBlock:
			return col.get_collider() as StarBlock
	var probe := move_and_collide(Vector2(0.0, 2.0), true)
	if probe != null and probe.get_normal().y < -0.5 and probe.get_collider() is StarBlock:
		return probe.get_collider() as StarBlock
	return null


## Deterministic Star-Ride teleport: carries Lily cleanly onto a recalled StarBlock's pedestal
## with takeoff & landing sparkles, zero leftover velocity, and cleared push/coyote state.
func star_ride_to(target_pos: Vector2) -> void:
	var from_pos := global_position
	global_position = target_pos
	velocity = Vector2.ZERO
	state = State.IDLE_RUN
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_grabbed_block = null
	_grab_side = 0
	_can_air_dash = true
	_flight.reset_ground()
	reset_physics_interpolation()
	_vfx.play_star_ride_fx(self, from_pos, target_pos)
	star_ride_performed.emit(from_pos, target_pos)


## Called by MagicZap when it hits Lily. Delegates safe-ledge lookup to World via hit_by_zap.
func on_hit_by_zap() -> void:
	if state == State.DIZZY_POOF or not input_enabled:
		return
	hit_by_zap.emit()


## Enters the non-punishing 0.6s DIZZY_POOF state and teleports to safe_pos when finished (REQ-07, AD-6).
## Repeated hits while already in DIZZY_POOF are ignored (returns false).
func trigger_dizzy_poof(safe_pos: Vector2) -> bool:
	if state == State.DIZZY_POOF:
		return false
	_vfx.cancel_star_ride_tween()
	_grabbed_block = null
	_grab_side = 0
	state = State.DIZZY_POOF
	_dizzy_timer = dizzy_poof_duration
	_dizzy_target_pos = safe_pos
	velocity = Vector2.ZERO
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_flight.reset_ground()
	_vfx.play_dizzy_poof(dizzy_particles)
	SfxPlayer.play("dizzy_poof")
	dizzy_poof_started.emit()
	return true


func release_grabbed_block(require_interact_release: bool = false) -> void:
	_grabbed_block = null
	_grab_side = 0
	if state == State.PUSH_PULL:
		state = State.IDLE_RUN
		velocity.x = 0.0
	if require_interact_release and Input.is_action_pressed("interact"):
		_require_interact_release = true


## Toggles soft rainbow visual shimmer when Lily stands inside a pass-through light beam (REQ-07).
func set_beam_shimmer(active: bool) -> void:
	_beam_shimmer_manual = active
	_sync_beam_shimmer()


## Ref-counted beam shimmer setter used by LightEmitter instances so overlapping beams don't flicker.
func set_beam_shimmer_source(source_id: int, active: bool) -> void:
	if active:
		_beam_shimmer_sources[source_id] = true
	else:
		_beam_shimmer_sources.erase(source_id)
	_sync_beam_shimmer()


func is_beam_shimmering() -> bool:
	return _vfx.is_beam_shimmer_active()


func _sync_beam_shimmer() -> void:
	_vfx.set_beam_shimmer(_beam_shimmer_manual or not _beam_shimmer_sources.is_empty())


## Returns Lily's axis-aligned world-space collision bounds from CollisionShape2D (single source of truth).
func get_world_bounds() -> Rect2:
	return RoomBase.get_rect_shape_bounds(
		collision_shape,
		Rect2(global_position + Vector2(-5.0, -16.0), Vector2(10.0, 16.0))
	)


## Returns true if an unpinned StarBlock is immediately beside Lily.
func has_adjacent_star_block() -> bool:
	return _find_adjacent_star_block()[0] != null


## Returns the active Lily instance (first node in the "player" group), or null.
static func find_in_tree(tree: SceneTree) -> Player:
	if tree == null:
		return null
	return tree.get_first_node_in_group("player") as Player


## Shared check used by hazards/projectiles to pause while player input is disabled.
static func is_frozen_in_tree(tree: SceneTree) -> bool:
	var p := find_in_tree(tree)
	return p != null and not p.input_enabled


func _find_adjacent_star_block() -> Array:
	push_ray_right.force_raycast_update()
	push_ray_left.force_raycast_update()
	var checks: Array = [
		[push_ray_right, 1],
		[push_ray_left, -1],
	]
	if facing < 0:
		checks.reverse()
	for pair in checks:
		var ray: RayCast2D = pair[0]
		var side: int = pair[1]
		if ray.is_colliding():
			var collider := ray.get_collider()
			if collider is StarBlock and not (collider as StarBlock).is_locked_on_button:
				return [collider, side]
	return [null, 0]


func _physics_process(delta: float) -> void:
	_track_wedged(delta)
	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer = maxf(_dash_cooldown_timer - delta, 0.0)

	if state == State.DIZZY_POOF:
		_vfx.set_dash_particles(dash_particles, false)
		if not input_enabled:
			return
		_dizzy_timer -= delta
		sprite.rotation = sin(_dizzy_timer * 28.0) * 0.35
		modulate = Color(1.0, 0.9, 1.0, 0.85)
		if _dizzy_timer <= 0.0:
			sprite.rotation = 0.0
			modulate = Color.WHITE
			place_at(_dizzy_target_pos)
			dizzy_poof_finished.emit()
		_update_animation(delta)
		return

	if state == State.DASH:
		_process_dash(delta)
		return

	if is_on_floor():
		_can_air_dash = true

	if (
		input_enabled
		and GameState.has_unicorn_dash
		and _dash_cooldown_timer <= 0.0
		and (state == State.IDLE_RUN or (state == State.JUMP and _can_air_dash))
		and Input.is_action_just_pressed("dash")
	):
		if not is_on_floor():
			_can_air_dash = false
		_start_dash()
		return

	if _require_interact_release and not Input.is_action_pressed("interact"):
		_require_interact_release = false

	if (
		state == State.IDLE_RUN
		and input_enabled
		and not _require_interact_release
		and is_on_floor()
		and Input.is_action_pressed("interact")
	):
		var found := _find_adjacent_star_block()
		if found[0] != null:
			_grabbed_block = found[0] as StarBlock
			_grab_side = found[1] as int
			facing = _grab_side
			state = State.PUSH_PULL
			velocity = Vector2.ZERO

	if state == State.PUSH_PULL:
		_process_push_pull(delta)
		return

	var direction := 0.0
	if input_enabled:
		direction = Input.get_axis("move_left", "move_right")
		if Input.is_action_just_pressed("jump"):
			_jump_buffer_timer = jump_buffer_time

	var has_flight := GameState.has_pegasus_flight
	if is_on_floor():
		_coyote_timer = coyote_time
		_flight.reset_ground()
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		var g := gravity * (fall_gravity_multiplier if velocity.y > 0.0 else 1.0)
		velocity.y = minf(velocity.y + g * delta, max_fall_speed)
		velocity.y = _flight.apply_glide(has_flight and input_enabled, Input.is_action_pressed("jump"), velocity.y)

	var jumped := false
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		if not Input.is_action_pressed("jump"):
			velocity.y *= jump_cut_multiplier
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		state = State.JUMP
		jumped = true
		SfxPlayer.play("jump")
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)

	# Pegasus Double Jump (REQ-14): a fresh mid-air `jump` tap; cancels glide, never refills Air-Dash.
	if (
		not jumped
		and has_flight
		and input_enabled
		and Input.is_action_just_pressed("jump")
	):
		var dj_velocity := _flight.try_double_jump(has_flight, is_on_floor(), _coyote_timer)
		if dj_velocity < 0.0:
			velocity.y = dj_velocity
			_jump_buffer_timer = 0.0
			state = State.JUMP
			jumped = true
			_vfx.spawn_flutter_burst(self, global_position + Vector2(0.0, -4.0))
			SfxPlayer.play("flutter")

	if not jumped and input_enabled and Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	var target_speed := direction * walk_speed
	var rate := air_accel
	if is_on_floor():
		rate = ground_accel if not is_zero_approx(direction) else ground_friction
	velocity.x = move_toward(velocity.x, target_speed, rate * delta)

	move_and_slide()

	if is_on_floor():
		state = State.IDLE_RUN
	elif state == State.IDLE_RUN and _coyote_timer <= 0.0:
		state = State.JUMP

	if not is_zero_approx(direction):
		facing = 1 if direction > 0.0 else -1
	_update_animation(delta)


func _process_push_pull(delta: float) -> void:
	if (
		not input_enabled
		or not Input.is_action_pressed("interact")
		or not is_on_floor()
		or _grabbed_block == null
		or not is_instance_valid(_grabbed_block)
		or _grabbed_block.is_locked_on_button
		or absf(_grabbed_block.global_position.x - global_position.x) > 22.0
		or absf(_grabbed_block.global_position.y - global_position.y) > 8.0
	):
		release_grabbed_block()
		_update_animation(delta)
		return

	var direction := Input.get_axis("move_left", "move_right")
	var desired_dx := direction * push_pull_speed * delta
	var moved_dx := 0.0

	if not is_zero_approx(desired_dx):
		var move_sign := 1 if desired_dx > 0.0 else -1
		if move_sign == _grab_side:
			# Pushing toward the block: move block first, then follow by the same actual distance.
			var block_dx := _grabbed_block.slide_by(desired_dx, delta)
			if not is_zero_approx(block_dx):
				var before_x := global_position.x
				move_and_collide(Vector2(block_dx, 0.0))
				moved_dx = global_position.x - before_x
		else:
			# Pulling away from the block: move Lily first, then pull the block and reconcile if obstructed.
			var before_x := global_position.x
			move_and_collide(Vector2(desired_dx, 0.0))
			var player_dx := global_position.x - before_x
			# Pressed against a wall, Lily only shuffles by her collision margin each frame. That shuffle
			# must not drag the block: it would creep into her, leave a gap exactly her width, and wedge her.
			if absf(player_dx) >= StarBlock.BLOCKED_SLIDE_EPSILON:
				var block_dx := _grabbed_block.slide_by(player_dx, delta)
				var excess_dx := player_dx - block_dx
				if absf(excess_dx) > 0.01:
					move_and_collide(Vector2(-excess_dx, 0.0))
				moved_dx = block_dx

	# Keep floor detection fresh without introducing horizontal drift.
	velocity = Vector2(0.0, gravity * delta)
	move_and_slide()
	velocity.x = moved_dx / maxf(delta, 0.0001)

	if not is_on_floor() or _grabbed_block == null or not is_instance_valid(_grabbed_block) or _grabbed_block.is_locked_on_button:
		release_grabbed_block()
	else:
		facing = _grab_side
	_update_animation(delta)


func _start_dash() -> void:
	_vfx.cancel_star_ride_tween()
	var axis := Input.get_axis("move_left", "move_right")
	if not is_zero_approx(axis):
		_dash_dir = 1 if axis > 0.0 else -1
	else:
		_dash_dir = facing
	facing = _dash_dir
	_dash_id += 1
	_flight.cancel_glide()
	state = State.DASH
	_dash_timer = dash_duration
	_dash_cooldown_timer = dash_duration + dash_cooldown
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	velocity = Vector2(_dash_dir * dash_speed, 0.0)
	_vfx.set_dash_particles(dash_particles, true, _dash_dir)
	SfxPlayer.play("dash")
	dash_started.emit()


func _finish_dash(exit_velocity: Vector2) -> void:
	modulate = Color.WHITE
	_vfx.set_dash_particles(dash_particles, false)
	velocity = exit_velocity
	_dash_timer = 0.0
	state = State.IDLE_RUN if is_on_floor() else State.JUMP


func _process_dash(delta: float) -> void:
	if not input_enabled:
		_finish_dash(Vector2.ZERO)
		_update_animation(delta)
		return

	_dash_timer -= delta
	velocity = Vector2(_dash_dir * dash_speed, 0.0)
	modulate = Color(1.12, 1.04, 1.18, 1.0)
	move_and_slide()

	var hit_mirror := false
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		var collider := col.get_collider()
		if collider is CrackedWall:
			(collider as CrackedWall).shatter()
		elif collider is CrystalMirror and col.get_normal().x * float(_dash_dir) < -0.5:
			(collider as CrystalMirror).try_flip_from_dash(_dash_id)
			hit_mirror = true
	# A mirror set flush into a wall can share its edge with the tile beside it; resting a fraction of a
	# pixel off the grid, Lily may be stopped by that tile first. Still flip the mirror she is touching.
	if not hit_mirror and is_on_wall():
		var mirror := _find_mirror_ahead()
		if mirror != null:
			mirror.try_flip_from_dash(_dash_id)
			hit_mirror = true

	if hit_mirror:
		_finish_dash(Vector2.ZERO)
	elif _dash_timer <= 0.0:
		_finish_dash(Vector2(_dash_dir * walk_speed * 0.6, velocity.y))
	_update_animation(delta)


## Seconds Lily may hang airborne without moving before she counts as wedged.
const WEDGED_AFTER := 0.25
var _wedged_time: float = 0.0
var _wedged_last_pos: Vector2 = Vector2.INF


## True when Lily is stuck off the floor (for example jammed between a block and a wall): airborne but
## motionless for WEDGED_AFTER seconds. Grounded-only actions such as ר treat her as grounded then.
func is_wedged() -> bool:
	return _wedged_time >= WEDGED_AFTER


func _track_wedged(delta: float) -> void:
	if is_on_floor() or state == State.DASH or state == State.DIZZY_POOF or not input_enabled \
			or global_position.distance_squared_to(_wedged_last_pos) > 0.0025:
		_wedged_time = 0.0
	else:
		_wedged_time += delta
	_wedged_last_pos = global_position


## The CrystalMirror within 1px ahead of Lily in the dash direction, or null.
func _find_mirror_ahead() -> CrystalMirror:
	var shape_query := PhysicsShapeQueryParameters2D.new()
	shape_query.shape = collision_shape.shape
	shape_query.transform = collision_shape.global_transform.translated(Vector2(float(_dash_dir), 0.0))
	shape_query.collision_mask = 128
	shape_query.collide_with_areas = false
	for hit in get_world_2d().direct_space_state.intersect_shape(shape_query, 4):
		if hit["collider"] is CrystalMirror:
			return hit["collider"] as CrystalMirror
	return null


func _update_animation(delta: float) -> void:
	_vfx.apply_beam_shimmer(self, delta, state != State.DIZZY_POOF and state != State.DASH)
	_animator.update(delta, state, velocity, facing, _flight.is_gliding)
