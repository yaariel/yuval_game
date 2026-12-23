class_name FallenRocks
extends StaticBody2D
## Pile of rocks that the rescue rainbow knocks off Cavern 4's roof into the doorway back to Cavern 3
## (REQ-29, REQ-29-F5..F8, INV-4). A plain solid world body (layer 1): Unicorn Dash just stops against it,
## and it is no StarBlock, so Reset Chime never touches it. Stacked rounded grey-brown boulders with dark
## outlines, drawn in code at the 16x16 pixel scale, with no cracks or crystal tint so it never reads as a
## dashable CrackedWall (REQ-29-F6). A floating hint shows while Lily stands next to it (REQ-29-F7).

## Emitted when the falling pile hits the floor (Cavern 4 shakes the camera then).
signal landed

## How far above its resting place the pile starts when it falls.
const FALL_HEIGHT := 200.0

const OUTLINE_COLOR := Color(0.16, 0.12, 0.1, 1.0)
const HIGHLIGHT_COLOR := Color(0.78, 0.72, 0.64, 1.0)
## [centre, radius, fill colour] per boulder, bottom row first so upper boulders overlap lower ones.
## Every boulder's outline (radius + 1) stays inside the 28px-wide collision (local x -14..14), so Lily
## standing beside the pile never looks embedded in it.
const BOULDERS: Array = [
	[Vector2(-8, 18), 5.0, Color(0.48, 0.42, 0.36)],
	[Vector2(2, 18), 5.0, Color(0.56, 0.5, 0.42)],
	[Vector2(10, 20), 3.0, Color(0.44, 0.39, 0.34)],
	[Vector2(-6, 6), 6.0, Color(0.54, 0.48, 0.41)],
	[Vector2(7, 6), 6.0, Color(0.46, 0.41, 0.36)],
	[Vector2(-5, -7), 6.0, Color(0.5, 0.45, 0.4)],
	[Vector2(7, -8), 5.0, Color(0.58, 0.52, 0.45)],
	[Vector2(-7, -18), 5.0, Color(0.45, 0.4, 0.35)],
	[Vector2(4, -19), 5.0, Color(0.53, 0.47, 0.4)],
]

@export var hint_key: String = "CAVERN4_ROCKS_HINT"

var _blocking: bool = true
var _player_near: Player = null
var _fall_offset: float = 0.0
var _fall_tween: Tween = null

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hint_area: Area2D = $HintArea
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel
@onready var dust: CPUParticles2D = get_node_or_null("Dust") as CPUParticles2D


func _ready() -> void:
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, hint_key, false)
	hint_area.body_entered.connect(_on_hint_body_entered)
	hint_area.body_exited.connect(_on_hint_body_exited)
	_apply_blocking()


func _process(_delta: float) -> void:
	if _player_near != null and not is_instance_valid(_player_near):
		_player_near = null
	prompt_root.visible = (
		_blocking
		and not hint_key.is_empty()
		and _player_near != null
		and _player_near.input_enabled
		and not World.is_paused_in_tree(get_tree())
	)


func is_blocking() -> bool:
	return _blocking


func set_blocking(blocking: bool) -> void:
	_blocking = blocking
	if not blocking and _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
		_fall_offset = 0.0
	if is_node_ready():
		_apply_blocking()


func _apply_blocking() -> void:
	visible = _blocking
	collision_shape.set_deferred("disabled", not _blocking)
	if not _blocking:
		prompt_root.visible = false
	queue_redraw()


## Drops the pile in from FALL_HEIGHT px above over `duration` seconds; plays the rock crash and emits
## `landed` on impact. The body blocks from the start (Lily is frozen in the victory pan meanwhile).
func fall(duration: float = 0.5) -> void:
	set_blocking(true)
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	if duration <= 0.0:
		_set_fall_offset(0.0)
		_on_fall_landed()
		return
	_set_fall_offset(-FALL_HEIGHT)
	_fall_tween = create_tween()
	_fall_tween.tween_method(_set_fall_offset, -FALL_HEIGHT, 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_fall_tween.tween_callback(_on_fall_landed)


func is_falling() -> bool:
	return _fall_tween != null and _fall_tween.is_valid()


func get_fall_offset() -> float:
	return _fall_offset


func _set_fall_offset(value: float) -> void:
	_fall_offset = value
	queue_redraw()


func _on_fall_landed() -> void:
	_fall_tween = null
	SfxPlayer.play("wall_shatter", -6.0)
	if dust != null:
		dust.restart()
		dust.emitting = true
	landed.emit()


func _draw() -> void:
	if not _blocking:
		return
	var shift := Vector2(0.0, roundf(_fall_offset))
	# Outlines first, so neighbouring boulders keep a dark seam where they touch.
	for b in BOULDERS:
		draw_circle(b[0] + shift, float(b[1]) + 1.0, OUTLINE_COLOR, true, -1.0, false)
	for b in BOULDERS:
		var centre: Vector2 = b[0] + shift
		var radius: float = b[1]
		draw_circle(centre, radius, b[2], true, -1.0, false)
		# Darker underside and a 2x1 top-left highlight give each boulder a rounded, solid look.
		draw_rect(Rect2(centre + Vector2(-radius * 0.5, radius * 0.4).round(), Vector2(radius, 1.0)), (b[2] as Color).darkened(0.25))
		draw_rect(Rect2(centre + Vector2(-radius * 0.45, -radius * 0.55).round(), Vector2(2.0, 1.0)), HIGHLIGHT_COLOR)


func _on_hint_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player


func _on_hint_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
