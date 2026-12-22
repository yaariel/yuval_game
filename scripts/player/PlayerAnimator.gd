class_name PlayerAnimator
extends RefCounted
## Handles Lily's sprite-sheet frame stepping, horizontal flip, and accessory socket bobbing.

## Sprite-sheet regions (20x19 cells, feet on the cell's bottom row) on Ye_Oldy_Girl_02_0.png.
## `head_offsets` track per-frame head bob measured from each frame's top-of-head pixel row.
const ANIMATIONS := {
	"idle": {
		"fps": 3.0,
		"frames": [
			Rect2(26, 18, 20, 19), Rect2(47, 18, 20, 19), Rect2(68, 18, 20, 19), Rect2(87, 18, 20, 19),
		],
		"head_offsets": [Vector2(0, 0), Vector2(0, -1), Vector2(0, -1), Vector2(0, 0)],
	},
	"run": {
		"fps": 9.0,
		"frames": [
			Rect2(26, 37, 20, 19), Rect2(47, 37, 20, 19), Rect2(68, 37, 20, 19), Rect2(87, 37, 20, 19),
		],
		"head_offsets": [Vector2(0, 0), Vector2(0, -1), Vector2(0, 0), Vector2(0, 0)],
	},
	"jump": {
		"fps": 1.0,
		"frames": [Rect2(108, 37, 20, 19)],
		"head_offsets": [Vector2(0, -1)],
	},
	"fall": {
		"fps": 1.0,
		"frames": [Rect2(128, 37, 20, 19)],
		"head_offsets": [Vector2(0, 0)],
	},
}

var _anim_name: String = ""
var _anim_time: float = 0.0
var _head_base_pos: Vector2 = Vector2.ZERO
var _back_base_pos: Vector2 = Vector2.ZERO

var _sprite: Sprite2D = null
var _head_socket: Marker2D = null
var _head_accessory: Sprite2D = null
var _back_socket: Marker2D = null
var _back_accessory: Sprite2D = null


func setup(
	sprite: Sprite2D,
	head_socket: Marker2D,
	head_accessory: Sprite2D,
	back_socket: Marker2D,
	back_accessory: Sprite2D
) -> void:
	_sprite = sprite
	_head_socket = head_socket
	_head_accessory = head_accessory
	_back_socket = back_socket
	_back_accessory = back_accessory
	_head_base_pos = head_socket.position
	_back_base_pos = back_socket.position
	play("idle")


func update(delta: float, state: Player.State, velocity: Vector2, facing: int, gliding: bool = false) -> void:
	var flip := facing < 0
	_sprite.flip_h = flip
	_head_accessory.flip_h = flip
	_back_accessory.flip_h = flip
	match state:
		Player.State.IDLE_RUN:
			play("run" if absf(velocity.x) > 10.0 else "idle")
		Player.State.JUMP:
			play("jump" if velocity.y < 0.0 else "fall")
		Player.State.PUSH_PULL:
			play("run" if absf(velocity.x) > 5.0 else "idle")
		Player.State.DIZZY_POOF:
			play("idle")
		Player.State.DASH:
			play("jump")
	_anim_time += delta
	var anim: Dictionary = ANIMATIONS[_anim_name]
	var frames: Array = anim["frames"]
	var index := int(_anim_time * float(anim["fps"])) % frames.size()
	_sprite.region_rect = frames[index]
	var offsets: Array = anim["head_offsets"]
	var bob_offset: Vector2 = offsets[index] as Vector2
	_head_socket.position = _head_base_pos + bob_offset
	_back_socket.position = _back_base_pos + bob_offset
	if gliding:
		# Subtle Pegasus glide wing-bob on the back socket (REQ-14).
		_back_socket.position.y += sin(_anim_time * 12.0) * 1.0
	_follow_sprite_rotation()


## Accessories pivot with the body sprite (rotated about Lily's feet, e.g. the dizzy wobble).
func _follow_sprite_rotation() -> void:
	var r := _sprite.rotation
	_head_socket.rotation = r
	_back_socket.rotation = r
	if not is_zero_approx(r):
		_head_socket.position = _head_socket.position.rotated(r)
		_back_socket.position = _back_socket.position.rotated(r)


func play(anim_name: String) -> void:
	if anim_name == _anim_name:
		return
	_anim_name = anim_name
	_anim_time = 0.0
	var anim: Dictionary = ANIMATIONS[anim_name]
	_sprite.region_rect = anim["frames"][0]
	var bob_offset: Vector2 = anim["head_offsets"][0] as Vector2
	_head_socket.position = _head_base_pos + bob_offset
	_back_socket.position = _back_base_pos + bob_offset
