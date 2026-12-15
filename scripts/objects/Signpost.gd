class_name Signpost
extends Area2D
## Reusable interactive Hebrew-RTL signpost (INV-3).
## Displays a localized world prompt when Lily stands nearby and opens a dialogue line on `interact`.

signal interacted

@export var prompt_key: String = ""
@export var dialogue_key: String = ""
@export var post_color: Color = Color(0.52, 0.34, 0.2, 1.0)
@export var board_color: Color = Color(0.76, 0.56, 0.34, 1.0)
@export var emblem_color: Color = Color(0.62, 0.86, 1.0, 1.0)

var _world: Node = null
var _player_near: Player = null

@onready var post_poly: Polygon2D = $Post
@onready var board_poly: Polygon2D = $Board
@onready var emblem_poly: Polygon2D = $Emblem
@onready var prompt_root: Control = $PromptRoot
@onready var prompt_panel: PanelContainer = $PromptRoot/PromptPanel
@onready var prompt_label: Label = $PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	add_to_group("signpost")
	if post_poly != null:
		post_poly.color = post_color
	if board_poly != null:
		board_poly.color = board_color
	if emblem_poly != null:
		emblem_poly.color = emblem_color
	if not prompt_key.is_empty():
		Loc.configure_world_prompt(prompt_root, prompt_panel, prompt_label, prompt_key, false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func bind_world(world: Node) -> void:
	_world = world


func _process(_delta: float) -> void:
	if _player_near != null and not is_instance_valid(_player_near):
		_player_near = null
	if prompt_root != null:
		prompt_root.visible = _is_player_ready()


func _unhandled_input(event: InputEvent) -> void:
	if _player_near != null and not is_instance_valid(_player_near):
		_player_near = null
	if not _is_player_ready():
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		trigger_read()


func trigger_read() -> void:
	interacted.emit()
	if _world != null and _world.has_method("show_dialogue") and not dialogue_key.is_empty():
		var lines: Array[String] = [dialogue_key]
		_world.show_dialogue(lines)


func _is_player_ready() -> bool:
	return (
		_player_near != null
		and is_instance_valid(_player_near)
		and _player_near.input_enabled
		and _player_near.state == Player.State.IDLE_RUN
		and not World.is_paused_in_tree(get_tree())
	)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player


func _on_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null
