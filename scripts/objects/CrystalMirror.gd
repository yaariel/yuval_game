class_name CrystalMirror
extends StaticBody2D
## Fixed 45-degree crystal prism mirror (REQ-08, REQ-08-F1, AD-7).
## Stationary on the 16px grid (collision_layer = 1 | 128 = 129: world + light_device).
## Flipped `/` (0) <-> `\` (1) exclusively by Lily's Unicorn Dash, at most once per dash.
## Silver frame + `CRYSTAL_MIRROR_PROMPT` (ז/ל) shown while Lily stands beside or against it (REQ-19).

signal flipped(new_angle_state: int)

const ANGLE_SLASH := 0 ## `/` : Right(1,0)->Up(0,-1), Down(0,1)->Left(-1,0)
const ANGLE_BACKSLASH := 1 ## `\` : Right(1,0)->Down(0,1), Up(0,-1)->Left(-1,0)

@export_range(0, 1) var angle_state: int = ANGLE_SLASH:
	set(value):
		angle_state = ANGLE_BACKSLASH if (value % 2) != 0 else ANGLE_SLASH
		_update_visuals()

const PROMPT_KEY := "CRYSTAL_MIRROR_PROMPT"
## Rooms where the prompt would only clutter the view turn it off.
@export var show_prompt: bool = true

var _last_dash_id: int = -1
var _player_near: Player = null

@onready var mirror_blade: Node2D = $MirrorBlade
@onready var flip_sparkles: CPUParticles2D = $FlipSparkles
@onready var touch_area: Area2D = $TouchArea
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	add_to_group("crystal_mirror")
	_update_visuals()
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, PROMPT_KEY, false)
	touch_area.body_entered.connect(_on_touch_entered)
	touch_area.body_exited.connect(_on_touch_exited)


func _process(_delta: float) -> void:
	prompt_root.visible = is_prompt_wanted()


## True while Lily is in the TouchArea (beside or pressed against the mirror) with input enabled.
func is_prompt_wanted() -> bool:
	return show_prompt and _player_near != null and is_instance_valid(_player_near) and _player_near.input_enabled


func _on_touch_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player
		prompt_root.visible = is_prompt_wanted()


func _on_touch_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
		prompt_root.visible = false


## Reflects a cardinal unit direction Vector2i across this 45-degree mirror.
func reflect(dir: Vector2i) -> Vector2i:
	if angle_state == ANGLE_SLASH:
		return Vector2i(-dir.y, -dir.x)
	return Vector2i(dir.y, dir.x)


## Called by Player during State.DASH on collision. Toggles angle_state at most once per dash_id.
func try_flip_from_dash(dash_id: int) -> bool:
	if dash_id >= 0 and dash_id == _last_dash_id:
		return false
	_last_dash_id = dash_id
	angle_state = ANGLE_BACKSLASH if angle_state == ANGLE_SLASH else ANGLE_SLASH
	_play_flip_fx()
	SfxPlayer.play("chime")
	flipped.emit(angle_state)
	return true


func _update_visuals() -> void:
	if mirror_blade == null:
		return
	mirror_blade.rotation = -PI * 0.25 if angle_state == ANGLE_SLASH else PI * 0.25


func _play_flip_fx() -> void:
	if flip_sparkles != null:
		flip_sparkles.emitting = false
		flip_sparkles.restart()
		flip_sparkles.emitting = true
