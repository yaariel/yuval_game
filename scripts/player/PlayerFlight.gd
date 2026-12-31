class_name PlayerFlight
extends RefCounted
## Pegasus Double Jump & Glide helper (REQ-14, REQ-14-F1, INV-2).
## Plain RefCounted helper mirroring PlayerAnimator / PlayerVfx. Shares the existing `jump` action only.
## When `has_flight` is false every method is a no-op, so Phase 1 jump behavior is untouched.
## Never touches PlayerDash: Air-Dash stays capped at 1 per floor touch.

var double_jump_velocity: float = -310.0
var glide_fall_speed: float = 55.0
## How fast a steam updraft turns a glide into a rise (px/s^2). Must beat Player's falling gravity (1125).
var updraft_accel: float = 2200.0

var can_double_jump: bool = true
var is_gliding: bool = false


## Floor touch / teleport / Star-Ride: refills the single mid-air Double Jump.
func reset_ground() -> void:
	can_double_jump = true
	is_gliding = false


func cancel_glide() -> void:
	is_gliding = false


## Returns the upward velocity of a fresh Double Jump, or 0.0 when none is available.
## Only fires mid-air (not on the floor and past coyote time) and at most once per floor touch.
func try_double_jump(has_flight: bool, is_on_floor: bool, coyote_timer: float) -> float:
	if not has_flight or is_on_floor or coyote_timer > 0.0 or not can_double_jump:
		return 0.0
	can_double_jump = false
	is_gliding = false
	return double_jump_velocity


## Clamps held descent to the glide fall speed. Returns the (possibly clamped) vertical velocity.
## Inside a steam updraft (`updraft_speed` > 0) a held glide rises toward that speed instead.
func apply_glide(
	has_flight: bool, jump_held: bool, velocity_y: float, updraft_speed: float = 0.0, delta: float = 0.0
) -> float:
	if has_flight and jump_held and updraft_speed > 0.0 and velocity_y > -updraft_speed:
		is_gliding = true
		return move_toward(velocity_y, -updraft_speed, updraft_accel * delta)
	if has_flight and jump_held and velocity_y > glide_fall_speed:
		is_gliding = true
		return glide_fall_speed
	is_gliding = has_flight and jump_held and velocity_y > 0.0 and is_gliding
	return velocity_y
