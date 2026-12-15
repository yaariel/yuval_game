class_name MoonWall
extends StaticBody2D
## Magical barrier etched with a crescent moon emblem.
## Blocks passage until its linked MoonButton key locks in GameState, then vanishes in a sparkle burst.

signal wall_opened(button_key: String)

@export var button_key: String = "room_2:moon_1"

var is_open: bool = false

@onready var wall_visual: Node2D = $WallVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var open_sparkles: CPUParticles2D = $OpenSparkles


func _ready() -> void:
	if not button_key.is_empty() and GameState.is_moon_button_locked(button_key):
		is_open = true
		queue_free()
		return
	GameState.moon_button_locked.connect(_on_moon_button_locked)


func _on_moon_button_locked(key: String) -> void:
	if key == button_key:
		open_wall()


func open_wall() -> void:
	if is_open:
		return
	is_open = true
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if wall_visual != null:
		wall_visual.visible = false
	if open_sparkles != null:
		open_sparkles.emitting = false
		open_sparkles.restart()
		open_sparkles.emitting = true
	wall_opened.emit(button_key)
	get_tree().create_timer(0.55).timeout.connect(queue_free)
