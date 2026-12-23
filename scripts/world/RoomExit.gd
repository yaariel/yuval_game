class_name RoomExit
extends Area2D
## Transition trigger placed at room doorways (arch seam contract 4 & 5).

signal transition_requested(target_room_path: String, target_spawn_name: String)

@export_file("*.tscn") var target_room_path: String = ""
@export var target_spawn_name: String = "start"
@export var ignore_height: bool = false
## Spawn used instead of target_spawn_name when Lily crosses above SKY_ABOVE_Y (room-local), so a glade
## side warp taken in the sky lands her on the next room's edge cloud (REQ-15-F2). Empty = ground spawn only.
@export var sky_spawn_name: String = ""
## When set, walking, landing or gliding through the exit does nothing: Lily must stand in it and press
## `interact` (like every archway). Room scripts show their own prompt from can_interact() (REQ-30).
@export var requires_interact: bool = false

## Room-local height above which a warp counts as a sky crossing (glade ground play never rises above it).
const SKY_ABOVE_Y := 0.0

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
	if requires_interact or _triggered or target_room_path.is_empty():
		return
	for body in get_overlapping_bodies():
		if body is Player and body.input_enabled and body.state != Player.State.DIZZY_POOF:
			_on_body_entered(body)
			return


func _on_body_entered(body: Node2D) -> void:
	if requires_interact or _triggered or target_room_path.is_empty():
		return
	if body is Player and body.input_enabled and body.state != Player.State.DIZZY_POOF:
		_triggered = true
		transition_requested.emit(target_room_path, _spawn_for(body))


## True while Lily stands in a button exit and could take it with `interact`.
func can_interact() -> bool:
	if not requires_interact or _triggered or target_room_path.is_empty() or not is_inside_tree():
		return false
	if World.is_paused_in_tree(get_tree()):
		return false
	return _get_overlapping_player() != null


func _get_overlapping_player() -> Player:
	for body in get_overlapping_bodies():
		if body is Player:
			var p := body as Player
			if p.input_enabled and p.state == Player.State.IDLE_RUN:
				return p
	return null


func _unhandled_input(event: InputEvent) -> void:
	if not requires_interact or not event.is_action_pressed("interact") or event.is_echo():
		return
	if not can_interact():
		return
	var p := _get_overlapping_player()
	get_viewport().set_input_as_handled()
	_triggered = true
	transition_requested.emit(target_room_path, _spawn_for(p))


func _spawn_for(body: Node2D) -> String:
	if sky_spawn_name.is_empty():
		return target_spawn_name
	var room := get_parent() as Node2D
	var local_y := room.to_local(body.global_position).y if room != null else body.global_position.y
	return sky_spawn_name if local_y < SKY_ABOVE_Y else target_spawn_name


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_triggered = false


func reset_trigger() -> void:
	_triggered = false
