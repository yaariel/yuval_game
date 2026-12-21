class_name MoonButton
extends Area2D
## Permanent Moon Button floor switch (REQ-05, arch seam contract 2 & 4).
## Detects StarBlock on layer 3 (mask 4), locks permanently in GameState.locked_moon_buttons,
## snaps/pins the StarBlock, and restores locked state on room re-entry.

signal button_locked(button_key: String)

@export var button_key: String = ""
@export var linked_block_path: NodePath = NodePath("")
## Largest allowed vertical gap between a block's pedestal and this button. Rooms keep 24 so a
## block dropped to a lower floor never locks; Cavern 6's lower-floor button raises it.
@export var max_home_offset_y: float = 24.0

var is_locked: bool = false

@onready var base_poly: Polygon2D = $BasePoly
@onready var moon_gem: Polygon2D = $MoonGem
@onready var star_emblem: Polygon2D = $StarEmblem
@onready var glow_poly: Polygon2D = $GlowPoly
@onready var lock_sparkles: CPUParticles2D = $LockSparkles


func _ready() -> void:
	add_to_group("moon_button")
	body_entered.connect(_on_body_entered)
	if GameState.is_moon_button_locked(button_key):
		is_locked = true
		_apply_locked_visuals()
		_snap_linked_block_if_present.call_deferred()
	else:
		_apply_unlocked_visuals()


func _physics_process(_delta: float) -> void:
	if is_locked or World.is_paused_in_tree(get_tree()):
		return
	for body in get_overlapping_bodies():
		if body is StarBlock:
			_try_lock_with_block(body as StarBlock)
			if is_locked:
				return


func _on_body_entered(body: Node2D) -> void:
	if is_locked or World.is_paused_in_tree(get_tree()):
		return
	if body is StarBlock:
		_try_lock_with_block(body as StarBlock)


func _try_lock_with_block(block: StarBlock) -> void:
	if is_locked or block == null or block.is_locked_on_button:
		return
	if absf(block.home_position.y - global_position.y) > max_home_offset_y:
		return
	if button_key.is_empty() or GameState.is_moon_button_locked(button_key):
		return
	is_locked = true
	block.lock_to_button(global_position)
	_apply_locked_visuals()
	if lock_sparkles != null:
		lock_sparkles.emitting = false
		lock_sparkles.restart()
		lock_sparkles.emitting = true
	SfxPlayer.play("chime")
	GameState.lock_moon_button(button_key)
	button_locked.emit(button_key)


func _snap_linked_block_if_present() -> void:
	if linked_block_path.is_empty():
		return
	var block := get_node_or_null(linked_block_path) as StarBlock
	if block != null and not block.is_locked_on_button:
		block.lock_to_button(global_position)


func _apply_unlocked_visuals() -> void:
	if base_poly != null:
		base_poly.color = Color(0.32, 0.28, 0.48, 1.0)
	if moon_gem != null:
		moon_gem.color = Color(0.68, 0.72, 0.92, 1.0)
	if star_emblem != null:
		star_emblem.color = Color(0.86, 0.88, 1.0, 0.9)
	if glow_poly != null:
		glow_poly.visible = false


func _apply_locked_visuals() -> void:
	if base_poly != null:
		base_poly.color = Color(0.55, 0.45, 0.18, 1.0)
	if moon_gem != null:
		moon_gem.color = Color(1.0, 0.95, 0.52, 1.0)
	if star_emblem != null:
		star_emblem.color = Color(1.0, 0.96, 0.56, 1.0)
	if glow_poly != null:
		glow_poly.visible = true
