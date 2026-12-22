class_name StarBlock
extends CharacterBody2D
## Kinematic Star Block push/pull puzzle object (REQ-03, REQ-04, INV-4, AD-2).
## Never uses RigidBody2D. Slides horizontally via slide_by() without tumbling,
## supports standing on top, and resets to home_position on Reset Chime when unpinned.
## Level-design rule: every ResetPedestal must have >= 48px of solid vertical headroom
## above it (16px block + 16px Lily + 16px spare clearance) for safe Star-Ride landings.

signal reset_performed
signal locked_on_button

@export var pedestal_path: NodePath = NodePath("")
@export var gravity: float = 900.0
@export var max_fall_speed: float = 320.0
## Rooms where the push/pull prompt would only clutter the view turn it off.
@export var show_prompt: bool = true

const BLOCKED_SLIDE_EPSILON := 0.1

var home_position: Vector2 = Vector2.ZERO
var is_locked_on_button: bool = false
var _player_near: Player = null

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var body_poly: Polygon2D = $BodyPoly
@onready var inner_poly: Polygon2D = $InnerPoly
@onready var star_emblem: Polygon2D = $StarEmblem
@onready var reset_sparkles: CPUParticles2D = $ResetSparkles
@onready var prompt_area: Area2D = $PromptArea
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	add_to_group("star_block")
	if not pedestal_path.is_empty():
		var ped := get_node_or_null(pedestal_path) as Node2D
		if ped != null:
			home_position = ped.global_position
		else:
			home_position = global_position
	else:
		home_position = global_position
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, "BLOCK_PROMPT", false)
	if prompt_area != null:
		prompt_area.body_entered.connect(_on_prompt_entered)
		prompt_area.body_exited.connect(_on_prompt_exited)
	_update_visuals()


## Returns the StarBlock's axis-aligned world-space collision bounds from CollisionShape2D.
func get_world_bounds() -> Rect2:
	return RoomBase.get_rect_shape_bounds(
		collision_shape,
		Rect2(global_position + Vector2(-8.0, -16.0), Vector2(16.0, 16.0))
	)


func _process(_delta: float) -> void:
	if prompt_root == null:
		return
	prompt_root.visible = (
		show_prompt
		and not is_locked_on_button
		and _player_near != null
		and is_instance_valid(_player_near)
		and _player_near.input_enabled
		and _player_near.state == Player.State.IDLE_RUN
	)


func _on_prompt_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player
		if prompt_root != null:
			prompt_root.visible = (
				show_prompt
				and not is_locked_on_button
				and _player_near.input_enabled
				and _player_near.state == Player.State.IDLE_RUN
			)


func _on_prompt_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
		if prompt_root != null:
			prompt_root.visible = false


func _physics_process(delta: float) -> void:
	if is_locked_on_button or Player.is_frozen_in_tree(get_tree()):
		velocity = Vector2.ZERO
		return
	velocity.x = 0.0
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
	else:
		velocity.y = 0.0
	move_and_slide()


## Deterministic horizontal slide used by Player's PUSH_PULL state.
## Returns the actual horizontal distance moved (0.0 if locked or blocked).
## A blocked slide that only shuffles the block inside its safe_margin is undone, so a block pressed
## against a wall (or a block_stop) stops at once and Lily, who follows block_dx, never drifts.
func slide_by(dx: float, _delta: float = 0.0) -> float:
	if is_locked_on_button or is_zero_approx(dx):
		return 0.0
	var before_x := global_position.x
	var hit := move_and_collide(Vector2(dx, 0.0))
	if hit != null and absf(global_position.x - before_x) < BLOCKED_SLIDE_EPSILON:
		global_position.x = before_x
		return 0.0
	return global_position.x - before_x


## Locks and pins this StarBlock permanently onto a MoonButton (REQ-05).
func lock_to_button(target_pos: Vector2) -> void:
	if is_locked_on_button:
		return
	is_locked_on_button = true
	global_position = target_pos
	velocity = Vector2.ZERO
	_nudge_overlapping_player_above(target_pos)
	_update_visuals()
	_play_sparkle_burst()
	locked_on_button.emit()


## Teleports an unpinned StarBlock back to its pedestal with a sparkle poof (REQ-04).
## Returns true if reset occurred, false if pinned on a locked MoonButton.
func reset_to_home() -> bool:
	if is_locked_on_button:
		return false
	global_position = home_position
	velocity = Vector2.ZERO
	reset_physics_interpolation()
	_nudge_overlapping_player_above(home_position)
	_play_sparkle_burst()
	reset_performed.emit()
	return true


## Prevents teleporting/snapping a solid StarBlock onto Lily by gently lifting her onto its top.
func _nudge_overlapping_player_above(block_pos: Vector2) -> void:
	for node in get_tree().get_nodes_in_group("player"):
		if node is Player:
			var p := node as Player
			var dx := absf(p.global_position.x - block_pos.x)
			var dy := block_pos.y - p.global_position.y
			if dx < 13.0 and dy > -16.0 and dy < 16.0:
				p.global_position.y = block_pos.y - 16.0
				p.velocity.y = minf(p.velocity.y, 0.0)


func _update_visuals() -> void:
	if body_poly == null or inner_poly == null or star_emblem == null:
		return
	if is_locked_on_button:
		body_poly.color = Color(0.85, 0.68, 0.22, 1.0)
		inner_poly.color = Color(0.32, 0.25, 0.58, 1.0)
		star_emblem.color = Color(1.0, 0.96, 0.55, 1.0)
	else:
		body_poly.color = Color(0.45, 0.36, 0.68, 1.0)
		inner_poly.color = Color(0.62, 0.52, 0.84, 1.0)
		star_emblem.color = Color(1.0, 0.88, 0.42, 1.0)


func _play_sparkle_burst() -> void:
	if reset_sparkles != null:
		reset_sparkles.emitting = false
		reset_sparkles.restart()
		reset_sparkles.emitting = true
