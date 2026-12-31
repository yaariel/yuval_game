class_name Player
extends CharacterBody2D
## Lily: forgiving kid-friendly platformer controller (REQ-02, REQ-03, REQ-07, REQ-09, AD-6).
## States: IDLE_RUN, JUMP (S1), PUSH_PULL & DIZZY_POOF (S2), DASH (Unicorn Wall-Break Dash).
## Player owns the state machine, walking and jumping. Abilities live in RefCounted helpers:
## PlayerDash, PlayerBlockGrab (push/pull) and PlayerFlight; PlayerAnimator and PlayerVfx do the visuals.

signal hit_by_zap
signal dizzy_poof_started
signal dizzy_poof_finished
signal dash_started
signal star_ride_performed(from_pos: Vector2, to_pos: Vector2)

enum State { IDLE_RUN, JUMP, PUSH_PULL, DIZZY_POOF, DASH }

## Seconds Lily may hang airborne without moving before she counts as wedged.
const WEDGED_AFTER := 0.25

@export_group("Movement")
@export var walk_speed: float = 110.0
@export var ground_accel: float = 900.0
@export var ground_friction: float = 1200.0
@export var air_accel: float = 700.0
@export var dizzy_poof_duration: float = 0.6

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
var _dizzy_timer: float = 0.0
var _dizzy_target_pos: Vector2 = Vector2.ZERO
var _wedged_time: float = 0.0
var _wedged_last_pos: Vector2 = Vector2.INF
var _beam_shimmer_sources: Dictionary = {}
var _beam_shimmer_manual: bool = false
## SteamVent instance ID -> rise speed, for every updraft Lily is inside.
var _updraft_sources: Dictionary = {}
var _animator := PlayerAnimator.new()
var _vfx := PlayerVfx.new()
var _flight := PlayerFlight.new()
var _dash := PlayerDash.new()
var _grab := PlayerBlockGrab.new()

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
	_grab.clear()
	_grab.needs_interact_release = false
	_dizzy_timer = 0.0
	_dash.reset()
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
	_grab.clear()
	_dash.refill_air_dash()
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
	_grab.clear()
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
	_grab.clear()
	if state == State.PUSH_PULL:
		state = State.IDLE_RUN
		velocity.x = 0.0
	if require_interact_release and Input.is_action_pressed("interact"):
		_grab.needs_interact_release = true


func get_grabbed_block() -> StarBlock:
	return _grab.block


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


## Called by each SteamVent: Lily is inside its updraft (`rise_speed` > 0) or has left it (0).
func set_updraft_source(source_id: int, rise_speed: float) -> void:
	if rise_speed > 0.0:
		_updraft_sources[source_id] = rise_speed
	else:
		_updraft_sources.erase(source_id)


func _get_updraft_speed() -> float:
	var speed := 0.0
	for s: float in _updraft_sources.values():
		speed = maxf(speed, s)
	return speed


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
	return _grab.find_adjacent(self)[0] != null


## Returns the active Lily instance (first node in the "player" group), or null.
static func find_in_tree(tree: SceneTree) -> Player:
	if tree == null:
		return null
	return tree.get_first_node_in_group("player") as Player


## Shared check used by hazards/projectiles to pause while player input is disabled.
static func is_frozen_in_tree(tree: SceneTree) -> bool:
	var p := find_in_tree(tree)
	return p != null and not p.input_enabled


func _physics_process(delta: float) -> void:
	_track_wedged(delta)
	_dash.tick_cooldown(delta)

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
		_dash.refill_air_dash()

	if (
		input_enabled
		and GameState.has_unicorn_dash
		and (state == State.IDLE_RUN or state == State.JUMP)
		and _dash.can_start(state == State.JUMP)
		and Input.is_action_just_pressed("dash")
	):
		_start_dash()
		return

	if not Input.is_action_pressed("interact"):
		_grab.needs_interact_release = false
	if state == State.IDLE_RUN and input_enabled and is_on_floor() and _grab.try_grab(self):
		facing = _grab.side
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
		# Falling in steam gives the second jump back, so tapping jump too often never strands her there.
		# Only while falling: a jump out of the top must not earn another one.
		if velocity.y > 0.0 and _get_updraft_speed() > 0.0:
			_flight.can_double_jump = true
		velocity.y = _flight.apply_glide(
			has_flight and input_enabled, Input.is_action_pressed("jump"), velocity.y, _get_updraft_speed(), delta
		)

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
	if input_enabled and _grab.step(self, delta):
		facing = _grab.side
	else:
		release_grabbed_block()
	_update_animation(delta)


func _start_dash() -> void:
	_vfx.cancel_star_ride_tween()
	velocity = _dash.start(is_on_floor(), facing)
	facing = _dash.direction
	_flight.cancel_glide()
	state = State.DASH
	_coyote_timer = 0.0
	_jump_buffer_timer = 0.0
	_vfx.set_dash_particles(dash_particles, true, _dash.direction)
	SfxPlayer.play("dash")
	dash_started.emit()


func _process_dash(delta: float) -> void:
	if input_enabled:
		modulate = Color(1.12, 1.04, 1.18, 1.0)
		if not _dash.step(self, delta):
			_finish_dash()
	else:
		velocity = Vector2.ZERO
		_finish_dash()
	_update_animation(delta)


func _finish_dash() -> void:
	modulate = Color.WHITE
	_vfx.set_dash_particles(dash_particles, false)
	state = State.IDLE_RUN if is_on_floor() else State.JUMP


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


func _update_animation(delta: float) -> void:
	_vfx.apply_beam_shimmer(self, delta, state != State.DIZZY_POOF and state != State.DASH)
	_animator.update(delta, state, velocity, facing, _flight.is_gliding)
