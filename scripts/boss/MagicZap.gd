class_name MagicZap
extends Area2D
## Slow, telegraphed horizontal magic puff fired by WizardHat (REQ-06, REQ-07, AD-6).
## Layer 5 (16), mask 7 (world=1, player=2, star_block=4).
## Dissipates harmlessly on StarBlock or world; triggers Player DIZZY_POOF on hit (zero HP/damage).

signal dissipated(reason: String)

@export var speed: float = 95.0
@export var direction: int = -1
@export var max_lifetime: float = 8.0

var _elapsed: float = 0.0
var _dissipated: bool = false

@onready var bolt_visual: Node2D = $BoltVisual


func _ready() -> void:
	add_to_group("magic_zap")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _dissipated or _is_player_frozen():
		return
	_elapsed += delta
	if _elapsed >= max_lifetime:
		_dissipate("timeout")
		return
	var prev_pos := global_position
	var next_pos := Vector2(global_position.x + float(direction) * speed * delta, global_position.y)
	var query := PhysicsRayQueryParameters2D.create(
		prev_pos,
		next_pos + Vector2(float(direction) * 5.0, 0.0),
		collision_mask
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider := hit.get("collider") as Node2D
		if collider != null:
			_on_body_entered(collider)
			if _dissipated:
				return
	global_position = next_pos
	if bolt_visual != null:
		var pulse := 1.0 + 0.14 * sin(_elapsed * 18.0)
		bolt_visual.scale = Vector2(pulse, pulse)


func _is_player_frozen() -> bool:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is Player:
		return not (players[0] as Player).input_enabled
	return false


func _on_body_entered(body: Node2D) -> void:
	if _dissipated:
		return
	if body is Player:
		(body as Player).on_hit_by_zap()
		_dissipate("player")
	elif body is StarBlock:
		_dissipate("star_block")
	else:
		_dissipate("world")


func _dissipate(reason: String) -> void:
	if _dissipated:
		return
	_dissipated = true
	set_deferred("monitoring", false)
	dissipated.emit(reason)
	queue_free()
