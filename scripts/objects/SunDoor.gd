class_name SunDoor
extends StaticBody2D
## Live light-gated crystal door linked to a SunCrystal (REQ-09, REQ-09-F1, AD-8).
## Opens immediately when lit and closes when unlit, deferring solid collider re-enable
## while Lily or a StarBlock occupies its doorway so no body is ever entombed.

signal opened
signal closed

@export var crystal_path: NodePath = NodePath("")

var is_open: bool = false
var _desired_open: bool = false
var _pending_close: bool = false
var _linked_crystal: SunCrystal = null

@onready var door_visual: Node2D = $DoorVisual
@onready var shimmer_visual: Polygon2D = $ShimmerVisual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var overlap_area: Area2D = $OverlapArea
@onready var overlap_shape: CollisionShape2D = $OverlapArea/OverlapShape


func _ready() -> void:
	add_to_group("sun_door")
	set_physics_process(false)
	if overlap_area != null:
		overlap_area.body_exited.connect(_on_overlap_body_exited)
	if not crystal_path.is_empty():
		var node := get_node_or_null(crystal_path)
		if node is SunCrystal:
			bind_crystal(node as SunCrystal)
	_sync_visuals()


func bind_crystal(crystal: SunCrystal) -> void:
	if _linked_crystal != null and is_instance_valid(_linked_crystal):
		if _linked_crystal.lit_changed.is_connected(_on_crystal_lit_changed):
			_linked_crystal.lit_changed.disconnect(_on_crystal_lit_changed)
	_linked_crystal = crystal
	if _linked_crystal != null:
		if not _linked_crystal.lit_changed.is_connected(_on_crystal_lit_changed):
			_linked_crystal.lit_changed.connect(_on_crystal_lit_changed)
		set_lit(_linked_crystal.is_lit)
	else:
		set_lit(false)


func is_pending_close() -> bool:
	return _pending_close


func is_solid_blocking() -> bool:
	return collision_shape != null and not collision_shape.disabled


func set_lit(lit: bool) -> void:
	_desired_open = lit
	if lit:
		_pending_close = false
		set_physics_process(false)
		if not is_open:
			is_open = true
			if collision_shape != null:
				collision_shape.disabled = true
			_sync_visuals()
			opened.emit()
		else:
			_sync_visuals()
	else:
		if is_open:
			if _has_blocking_overlap():
				_pending_close = true
				set_physics_process(true)
				if collision_shape != null:
					collision_shape.disabled = true
				_sync_visuals()
			else:
				_complete_close()


func _physics_process(_delta: float) -> void:
	if _pending_close and not _desired_open:
		if not _has_blocking_overlap():
			_complete_close()


func _on_crystal_lit_changed(lit: bool) -> void:
	set_lit(lit)


func _on_overlap_body_exited(_body: Node2D) -> void:
	if _pending_close and not _desired_open:
		call_deferred("_try_finish_pending_close")


func _try_finish_pending_close() -> void:
	if is_inside_tree() and _pending_close and not _desired_open and not _has_blocking_overlap():
		_complete_close()


func _complete_close() -> void:
	_pending_close = false
	set_physics_process(false)
	is_open = false
	if collision_shape != null:
		collision_shape.disabled = false
	_sync_visuals()
	closed.emit()


func _get_doorway_bounds() -> Rect2:
	if overlap_shape != null and overlap_shape.shape is RectangleShape2D:
		var size := (overlap_shape.shape as RectangleShape2D).size
		return Rect2(overlap_shape.global_position - size * 0.5, size)
	return Rect2(global_position + Vector2(-9.0, -48.0), Vector2(18.0, 48.0))


func _has_blocking_overlap() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var door_rect := _get_doorway_bounds()
	for p_node in tree.get_nodes_in_group("player"):
		if p_node is Player and door_rect.intersects((p_node as Player).get_world_bounds()):
			return true
	for b_node in tree.get_nodes_in_group("star_block"):
		if b_node is StarBlock and door_rect.intersects((b_node as StarBlock).get_world_bounds()):
			return true
	return false


func _sync_visuals() -> void:
	if door_visual != null:
		door_visual.visible = not is_open
	if shimmer_visual != null:
		shimmer_visual.visible = _pending_close
