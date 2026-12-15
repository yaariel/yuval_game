class_name DressUpMirror
extends Area2D
## Interactive Dress-Up Mirror in Room 1 (REQ-11, arch seam contract 4).
## Detects Player on layer 2 and emits mirror_interacted on `interact` tap.

signal mirror_interacted

var _player_inside: Player = null

@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, "MIRROR_PROMPT", false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	prompt_root.visible = _player_inside != null and _player_inside.input_enabled and _player_inside.state == Player.State.IDLE_RUN


func _unhandled_input(event: InputEvent) -> void:
	if _player_inside == null or not _player_inside.input_enabled or _player_inside.state != Player.State.IDLE_RUN:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		mirror_interacted.emit()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = body
		prompt_label.text = Loc.tr_safe("MIRROR_PROMPT")


func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
