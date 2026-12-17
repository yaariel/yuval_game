class_name RoomExit
extends Area2D
## Transition trigger placed at room doorways (arch seam contract 4 & 5).

signal transition_requested(target_room_path: String, target_spawn_name: String)

@export_file("*.tscn") var target_room_path: String = ""
@export var target_spawn_name: String = "start"
@export var ignore_height: bool = false

var _triggered: bool = false


func _ready() -> void:
	if ignore_height:
		_apply_ignore_height()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _apply_ignore_height() -> void:
	var col_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col_shape == null or not (col_shape.shape is RectangleShape2D):
		return
	var rect := (col_shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
	rect.size = Vector2(rect.size.x, 2048.0)
	col_shape.shape = rect
	col_shape.position.y = 0.0


func _physics_process(_delta: float) -> void:
	if _triggered or target_room_path.is_empty():
		return
	for body in get_overlapping_bodies():
		if body is Player and body.input_enabled and body.state != Player.State.DIZZY_POOF:
			_on_body_entered(body)
			return


func _on_body_entered(body: Node2D) -> void:
	if _triggered or target_room_path.is_empty():
		return
	if body is Player and body.input_enabled and body.state != Player.State.DIZZY_POOF:
		_triggered = true
		transition_requested.emit(target_room_path, target_spawn_name)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_triggered = false


func reset_trigger() -> void:
	_triggered = false
