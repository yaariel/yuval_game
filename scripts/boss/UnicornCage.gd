class_name UnicornCage
extends Node2D
## Enchanted Unicorn Cage in Room 4 (REQ-08).
## Holds the Unicorn until all 3 Room 4 MoonButtons lock; opens with sparkles and a happy bow.

signal unicorn_freed
signal unicorn_fed

@export var plea_key: String = "UNICORN_PLEA"
@export var feed_prompt_key: String = "UNICORN_FEED_PROMPT"

var is_freed: bool = false
var _player_near: Player = null

@onready var unicorn_visual: Node2D = $UnicornVisual
@onready var cage_bars: Node2D = $CageBars
@onready var plea_root: Control = $PleaRoot
@onready var plea_panel: PanelContainer = $PleaRoot/PleaPanel
@onready var plea_label: Label = $PleaRoot/PleaPanel/PleaLabel
@onready var free_sparkles: CPUParticles2D = $FreeSparkles
@onready var interact_area: Area2D = $InteractArea
@onready var feed_prompt_root: Control = $FeedPromptRoot
@onready var feed_prompt_panel: PanelContainer = $FeedPromptRoot/FeedPromptPanel
@onready var feed_prompt_label: Label = $FeedPromptRoot/FeedPromptPanel/FeedPromptLabel


func _ready() -> void:
	if plea_root != null:
		# Keep PleaRoot LTR so its world offsets stay inside Room 4's right edge;
		# apply RTL to the inner panel & label for Hebrew Nikud reading order.
		plea_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if plea_panel != null:
			plea_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		plea_label.text = Loc.tr_safe(plea_key)
		plea_root.visible = not is_freed
	if feed_prompt_root != null:
		feed_prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if feed_prompt_panel != null:
			feed_prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if feed_prompt_label != null:
			feed_prompt_label.text = Loc.tr_safe(feed_prompt_key)
		feed_prompt_root.visible = false
	if interact_area != null:
		interact_area.body_entered.connect(_on_interact_body_entered)
		interact_area.body_exited.connect(_on_interact_body_exited)


func _process(_delta: float) -> void:
	if feed_prompt_root != null:
		feed_prompt_root.visible = is_freed and _player_near != null and _player_near.input_enabled


func _unhandled_input(event: InputEvent) -> void:
	if not is_freed or _player_near == null or not _player_near.input_enabled:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		feed_unicorn()


func _on_interact_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player


func _on_interact_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null


## Feeds the freed Unicorn: plays a crunchy bite SFX, happy hop + sparkles, and emits unicorn_fed.
func feed_unicorn() -> void:
	if not is_freed:
		return
	SfxPlayer.play("crunch_bite")
	if free_sparkles != null:
		free_sparkles.emitting = false
		free_sparkles.restart()
		free_sparkles.emitting = true
	if unicorn_visual != null:
		var tw := create_tween()
		tw.tween_property(unicorn_visual, "position:y", -5.0, 0.12)
		tw.tween_property(unicorn_visual, "position:y", 0.0, 0.12)
	unicorn_fed.emit()


## Opens the cage and frees the Unicorn (REQ-08).
func free_unicorn(immediate: bool = false) -> void:
	if is_freed:
		return
	is_freed = true
	if cage_bars != null:
		cage_bars.visible = false
	if plea_root != null:
		plea_root.visible = false
	if not immediate:
		if free_sparkles != null:
			free_sparkles.emitting = false
			free_sparkles.restart()
			free_sparkles.emitting = true
		if unicorn_visual != null:
			var tw := create_tween()
			tw.tween_property(unicorn_visual, "position:y", -8.0, 0.2)
			tw.tween_property(unicorn_visual, "position:y", 0.0, 0.2)
			tw.tween_property(unicorn_visual, "rotation", -0.15, 0.18)
			tw.tween_property(unicorn_visual, "rotation", 0.0, 0.18)
	unicorn_freed.emit()
