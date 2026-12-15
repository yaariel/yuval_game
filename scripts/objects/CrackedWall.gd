class_name CrackedWall
extends StaticBody2D
## Cracked Crystal Wall (arch seam contract 4 & 5).
## Placed in Room 2 with wall_id = "room_2:crystal_wall".
## Frees itself on _ready() if already shattered in GameState.
## Touching without Dash plays a shimmer visual + Hebrew hint; Unicorn Dash shatters it permanently.

signal shimmer_played
signal shattered(wall_id: String)

@export var wall_id: String = "room_2:crystal_wall"
@export var hint_key: String = "CRACKED_WALL_HINT"

var is_shimmering: bool = false
var is_shattered: bool = false
var _player_near: Player = null
var _shimmer_timer: float = 0.0

@onready var crystal_body: Polygon2D = $CrystalBody
@onready var crystal_facet: Polygon2D = $CrystalFacet
@onready var crack_line_1: Polygon2D = $CrackLine1
@onready var crack_line_2: Polygon2D = $CrackLine2
@onready var shimmer_overlay: Polygon2D = $ShimmerOverlay
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var touch_area: Area2D = $TouchArea
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel
@onready var shatter_particles: CPUParticles2D = $ShatterParticles


func _ready() -> void:
	if GameState.shattered_walls.get(wall_id, false):
		queue_free()
		return
	prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
	if prompt_panel != null:
		prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	if not hint_key.is_empty():
		prompt_label.text = Loc.tr_safe(hint_key)
	prompt_root.visible = false
	shimmer_overlay.visible = false
	touch_area.body_entered.connect(_on_touch_entered)
	touch_area.body_exited.connect(_on_touch_exited)


func _is_player_dashing_toward_wall(p: Player) -> bool:
	if p == null or p.state != Player.State.DASH:
		return false
	var dx := global_position.x - p.global_position.x
	return is_zero_approx(dx) or signf(dx) == float(p.facing)


func _process(delta: float) -> void:
	if is_shattered:
		return
	if _player_near != null and is_instance_valid(_player_near) and _is_player_dashing_toward_wall(_player_near):
		shatter()
		return
	prompt_root.visible = (not hint_key.is_empty()) and _player_near != null and _player_near.input_enabled
	if is_shimmering:
		_shimmer_timer -= delta
		shimmer_overlay.visible = true
		shimmer_overlay.modulate.a = 0.35 + 0.45 * absf(sin(_shimmer_timer * 14.0))
		if _shimmer_timer <= 0.0:
			is_shimmering = false
			shimmer_overlay.visible = false


func play_shimmer() -> void:
	if is_shattered or is_shimmering:
		return
	is_shimmering = true
	_shimmer_timer = 0.8
	shimmer_overlay.visible = true
	SfxPlayer.play("wall_shimmer")
	shimmer_played.emit()


## Shatters the wall permanently in GameState with a rainbow sparkle burst (REQ-09).
func shatter() -> void:
	if is_shattered:
		return
	is_shattered = true
	if not wall_id.is_empty():
		GameState.shattered_walls[wall_id] = true
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)
	if touch_area != null:
		touch_area.set_deferred("monitoring", false)
	crystal_body.visible = false
	crystal_facet.visible = false
	crack_line_1.visible = false
	crack_line_2.visible = false
	shimmer_overlay.visible = false
	prompt_root.visible = false
	if shatter_particles != null:
		shatter_particles.emitting = false
		shatter_particles.restart()
		shatter_particles.emitting = true
	SfxPlayer.play("wall_shatter")
	shattered.emit(wall_id)
	get_tree().create_timer(0.6).timeout.connect(queue_free)


func _on_touch_entered(body: Node2D) -> void:
	if is_shattered:
		return
	if body is Player:
		_player_near = body as Player
		if _is_player_dashing_toward_wall(_player_near):
			shatter()
			return
		if not hint_key.is_empty():
			prompt_label.text = Loc.tr_safe(hint_key)
			prompt_root.visible = _player_near.input_enabled
		else:
			prompt_root.visible = false
		play_shimmer()


func _on_touch_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
		prompt_root.visible = false
