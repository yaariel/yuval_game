class_name UnicornCage
extends Node2D
## Enchanted Unicorn Cage in Room 4 (REQ-08).
## Holds the Unicorn until all 3 Room 4 MoonButtons lock; opens with sparkles and a happy bow.
## Her plea is a dialogue page after Room 4's intro pan (Room4._show_intro_line).

signal unicorn_freed
signal unicorn_fed

@export var feed_prompt_key: String = "UNICORN_FEED_PROMPT"

var is_freed: bool = false
var feeder: CreatureFeeder = null

@onready var unicorn_visual: Node2D = $UnicornVisual
@onready var cage_bars: Node2D = $CageBars
@onready var free_sparkles: CPUParticles2D = $FreeSparkles
@onready var interact_area: Area2D = $InteractArea
@onready var feed_prompt_root: Control = $FeedPromptRoot
@onready var feed_prompt_panel: PanelContainer = $FeedPromptRoot/FeedPromptPanel
@onready var feed_prompt_label: Label = $FeedPromptRoot/FeedPromptPanel/FeedPromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(feed_prompt_root, feed_prompt_panel, feed_prompt_label, feed_prompt_key, false)
	feeder = CreatureFeeder.attach_feeder(self, interact_area, feed_prompt_root,
		func() -> bool: return is_freed, unicorn_visual, free_sparkles)
	feeder.fed.connect(unicorn_fed.emit)


## Opens the cage and frees the Unicorn (REQ-08).
func free_unicorn(immediate: bool = false) -> void:
	if is_freed:
		return
	is_freed = true
	if cage_bars != null:
		cage_bars.visible = false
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
