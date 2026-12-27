class_name CloudPegasus
extends Node2D
## The freed Pegasus standing on Room 5's pink clouds once he has "caught up" with Lily (REQ-31, REQ-31-F1,
## REQ-31-F5). The node origin is the cloud top. A small code-drawn rainbow (six 1px bands) arches around
## him; Lily can feed him with `interact`, as on Cavern 4's dais (CreatureFeeder).

signal pegasus_fed

## Rainbow bands, outermost first (the light-beam palette from RainbowBeam).
const RAINBOW_OUTER_RADIUS := 31.0
const RAINBOW_ALPHA := 0.85

@export var feed_prompt_key: String = "PEGASUS_FEED_PROMPT"

var _present: bool = true
var feeder: CreatureFeeder = null

@onready var pegasus_sprite: Sprite2D = $PegasusSprite
@onready var free_sparkles: CPUParticles2D = get_node_or_null("FreeSparkles") as CPUParticles2D
@onready var interact_area: Area2D = $InteractArea
@onready var feed_prompt_root: Control = $FeedPromptRoot
@onready var feed_prompt_panel: PanelContainer = $FeedPromptRoot/FeedPromptPanel
@onready var feed_prompt_label: Label = $FeedPromptRoot/FeedPromptPanel/FeedPromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(feed_prompt_root, feed_prompt_panel, feed_prompt_label, feed_prompt_key, false)
	feeder = CreatureFeeder.attach_feeder(self, interact_area, feed_prompt_root, is_present,
		pegasus_sprite, free_sparkles)
	feeder.fed.connect(pegasus_fed.emit)
	_apply_present()


func is_present() -> bool:
	return _present


## Shows or hides Pegasus (hidden until Lily first lands above Room 5, REQ-31-F4).
func set_present(present: bool) -> void:
	_present = present
	if is_node_ready():
		_apply_present()


func _apply_present() -> void:
	visible = _present
	interact_area.set_deferred("monitoring", _present)
	feeder.refresh()


func get_rainbow_band_count() -> int:
	return RainbowBeam.BAND_COLORS.size()


func _draw() -> void:
	var bands := RainbowBeam.BAND_COLORS
	for i in range(bands.size()):
		var c: Color = bands[i]
		c.a = RAINBOW_ALPHA
		draw_arc(Vector2.ZERO, RAINBOW_OUTER_RADIUS - float(i), PI, TAU, 48, c, 1.0, false)
