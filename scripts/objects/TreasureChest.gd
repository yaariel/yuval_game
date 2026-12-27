class_name TreasureChest
extends Area2D
## Interactive treasure chest that unlocks an outfit reward on `interact` (REQ-11, AD-1).
## Persists opened state in GameState.opened_chests across room transitions.

signal chest_opened(dialogue_key: String)

@export var chest_id: String = "room_1:crown_chest"
@export var reward_outfit_id: String = "crown_gold"
@export var reward_texture: Texture2D = null
@export var dialogue_key: String = "CHEST_CROWN_FOUND"

var interact_zone: InteractZone = null
var _opened: bool = false

@onready var closed_visual: Node2D = $ClosedVisual
@onready var open_visual: Node2D = $OpenVisual
@onready var reward_sprite: Sprite2D = $OpenVisual/RewardSprite
@onready var burst: GPUParticles2D = $SparkleBurst
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, "CHEST_PROMPT", false)
	if reward_texture != null:
		reward_sprite.texture = reward_texture
	_setup_burst()
	_opened = GameState.is_chest_opened(chest_id)
	_sync_visuals(false)
	interact_zone = InteractZone.attach(self, self, prompt_root, func() -> bool: return not _opened)
	interact_zone.used.connect(open_chest)


func is_opened() -> bool:
	return _opened


func open_chest() -> void:
	if _opened:
		return
	_opened = true
	GameState.open_chest(chest_id)
	if not reward_outfit_id.is_empty():
		if not GameState.outfit_slots.has(reward_outfit_id):
			push_warning("TreasureChest '%s': unknown reward_outfit_id '%s'" % [chest_id, reward_outfit_id])
		else:
			GameState.unlock_outfit(reward_outfit_id)
	interact_zone.refresh()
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
	burst.texture = OutfitCatalog.make_star_atlas_texture()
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
	m.color_ramp = OutfitCatalog.make_fade_ramp(Color(1, 0.96, 0.65, 1), Color(1, 0.96, 0.65, 0))
	burst.process_material = m
	burst.emitting = false
