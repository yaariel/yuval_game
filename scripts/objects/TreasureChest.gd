class_name TreasureChest
extends Area2D
## Interactive treasure chest that unlocks an outfit reward on `interact` (REQ-11, AD-1).
## Persists opened state in GameState.opened_chests across room transitions.

signal chest_opened(dialogue_key: String)

const GLADE_TILES := preload("res://assets/sprites/glade_tiles.png")
const STAR_REGION := Rect2(136, 115, 7, 7)

@export var chest_id: String = "room_1:crown_chest"
@export var reward_outfit_id: String = "crown_gold"
@export var reward_texture: Texture2D = null
@export var dialogue_key: String = "CHEST_CROWN_FOUND"

var _player_inside: Player = null
var _opened: bool = false

@onready var closed_visual: Node2D = $ClosedVisual
@onready var open_visual: Node2D = $OpenVisual
@onready var reward_sprite: Sprite2D = $OpenVisual/RewardSprite
@onready var burst: GPUParticles2D = $SparkleBurst
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
	prompt_label.text = Loc.tr_safe("CHEST_PROMPT")
	prompt_root.visible = false
	if reward_texture != null:
		reward_sprite.texture = reward_texture
	_setup_burst()
	_opened = bool(GameState.opened_chests.get(chest_id, false))
	_sync_visuals(false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func is_opened() -> bool:
	return _opened


func _process(_delta: float) -> void:
	prompt_root.visible = (not _opened) and _player_inside != null and _player_inside.input_enabled


func _unhandled_input(event: InputEvent) -> void:
	if _opened or _player_inside == null or not _player_inside.input_enabled:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		open_chest()


func open_chest() -> void:
	if _opened:
		return
	_opened = true
	GameState.opened_chests[chest_id] = true
	if not reward_outfit_id.is_empty():
		if not GameState.OUTFIT_SLOTS.has(reward_outfit_id):
			push_warning("TreasureChest '%s': unknown reward_outfit_id '%s'" % [chest_id, reward_outfit_id])
		else:
			GameState.unlock_outfit(reward_outfit_id)
	prompt_root.visible = false
	_sync_visuals(true)
	SfxPlayer.play("chest_open")
	if not dialogue_key.is_empty():
		chest_opened.emit(dialogue_key)


func _sync_visuals(just_opened: bool) -> void:
	closed_visual.visible = not _opened
	open_visual.visible = _opened
	if just_opened:
		reward_sprite.visible = true
		reward_sprite.position = Vector2(0, -14)
		reward_sprite.modulate = Color(1, 1, 1, 1)
		burst.restart()
		burst.emitting = true
		var tween := create_tween()
		tween.tween_property(reward_sprite, "position", Vector2(0, -24), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(reward_sprite, "modulate:a", 0.0, 0.35).set_delay(0.4)
		tween.tween_callback(func() -> void: reward_sprite.visible = false)
	else:
		reward_sprite.visible = false


func _setup_burst() -> void:
	var star := AtlasTexture.new()
	star.atlas = GLADE_TILES
	star.region = STAR_REGION
	burst.texture = star
	burst.one_shot = true
	burst.explosiveness = 0.85
	burst.amount = 16
	burst.lifetime = 0.65
	var m := ParticleProcessMaterial.new()
	m.particle_flag_disable_z = true
	m.direction = Vector3(0, -1, 0)
	m.spread = 80.0
	m.initial_velocity_min = 24.0
	m.initial_velocity_max = 52.0
	m.gravity = Vector3(0, 80, 0)
	m.scale_min = 0.7
	m.scale_max = 1.1
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 0.96, 0.65, 1))
	fade.set_color(1, Color(1, 0.96, 0.65, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	m.color_ramp = ramp
	burst.process_material = m
	burst.emitting = false


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = body
		prompt_label.text = Loc.tr_safe("CHEST_PROMPT")


func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
