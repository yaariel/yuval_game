class_name GroundRipple
extends Area2D
## Slow floor spark-ripple born where Cavern 4's skylight lightning meets the altar (REQ-11, REQ-11-F1, INV-1).
## Layer 5 (16), mask 1|2|4|32 = 39 (world, player, star_block, cracked_wall).
## Dissipates harmlessly on a StarBlock / world / wall; a Player hit triggers a non-punishing DIZZY_POOF.
## Frozen whenever Player.is_frozen_in_tree() so nothing moves during camera pans or dialogue.

signal dissipated(reason: String)

@export var speed: float = 70.0
@export var direction: int = 1
@export var max_lifetime: float = 12.0

var _elapsed: float = 0.0
var _dissipated: bool = false


func _ready() -> void:
	add_to_group("magic_zap")
	add_to_group("ground_ripple")
	collision_layer = 16
	collision_mask = 39
	monitorable = false
	if get_node_or_null("CollisionShape2D") == null:
		var shape := CollisionShape2D.new()
		shape.name = "CollisionShape2D"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(8.0, 10.0)
		shape.shape = rect
		add_child(shape)
	if get_node_or_null("RippleVisual") == null:
		var visual := Node2D.new()
		visual.name = "RippleVisual"
		var glow := Polygon2D.new()
		glow.color = Color(1.0, 0.92, 0.48, 0.55)
		glow.polygon = PackedVector2Array([
			Vector2(-6.0, 4.0), Vector2(-3.0, -6.0), Vector2(3.0, -6.0), Vector2(6.0, 4.0),
		])
		visual.add_child(glow)
		var core := Polygon2D.new()
		core.color = Color(1.0, 1.0, 0.86, 0.95)
		core.polygon = PackedVector2Array([
			Vector2(-3.0, 3.0), Vector2(-1.0, -3.0), Vector2(1.0, -3.0), Vector2(3.0, 3.0),
		])
		visual.add_child(core)
		add_child(visual)
	z_index = 4
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _dissipated or Player.is_frozen_in_tree(get_tree()):
		return
	_elapsed += delta
	if _elapsed >= max_lifetime:
		dissipate("timeout")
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


func _on_body_entered(body: Node2D) -> void:
	if _dissipated:
		return
	if body is Player:
		(body as Player).on_hit_by_zap()
		dissipate("player")
	elif body is StarBlock:
		dissipate("star_block")
	else:
		dissipate("world")


func dissipate(reason: String) -> void:
	if _dissipated:
		return
	_dissipated = true
	set_deferred("monitoring", false)
	dissipated.emit(reason)
	queue_free()
