class_name CloudPegasus
extends Node2D
## The freed Pegasus standing on Room 5's pink clouds once he has "caught up" with Lily (REQ-31, REQ-31-F1,
## REQ-31-F5). The node origin is the cloud top. A small code-drawn rainbow (six 1px bands) arches around
## him; Lily can feed him with `interact`, as on Cavern 4's dais. The feed code is a small copy of
## PegasusAltar's (two users; extracting it would touch the tested dais scene).

signal pegasus_fed

## Rainbow bands, outermost first (the light-beam palette from RainbowBeam).
const RAINBOW_OUTER_RADIUS := 31.0
const RAINBOW_ALPHA := 0.85
## Sprite centre so his hooves (bottom opaque row 22 of the 24px sprite) touch the cloud top (node origin).
const SPRITE_REST_Y := -11.0

@export var feed_prompt_key: String = "PEGASUS_FEED_PROMPT"

var _present: bool = true
var _player_near: Player = null
var _hop_tween: Tween = null

@onready var pegasus_sprite: Sprite2D = $PegasusSprite
@onready var free_sparkles: CPUParticles2D = get_node_or_null("FreeSparkles") as CPUParticles2D
@onready var interact_area: Area2D = $InteractArea
@onready var feed_prompt_root: Control = $FeedPromptRoot
@onready var feed_prompt_panel: PanelContainer = $FeedPromptRoot/FeedPromptPanel
@onready var feed_prompt_label: Label = $FeedPromptRoot/FeedPromptPanel/FeedPromptLabel


func _ready() -> void:
	Loc.configure_world_prompt(feed_prompt_root, feed_prompt_panel, feed_prompt_label, feed_prompt_key, false)
	interact_area.body_entered.connect(_on_interact_body_entered)
	interact_area.body_exited.connect(_on_interact_body_exited)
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
	if not _present:
		_player_near = null
		feed_prompt_root.visible = false


func get_rainbow_band_count() -> int:
	return RainbowBeam.BAND_COLORS.size()


func _draw() -> void:
	var bands := RainbowBeam.BAND_COLORS
	for i in range(bands.size()):
		var c: Color = bands[i]
		c.a = RAINBOW_ALPHA
		draw_arc(Vector2.ZERO, RAINBOW_OUTER_RADIUS - float(i), PI, TAU, 48, c, 1.0, false)


func _process(_delta: float) -> void:
	if _player_near != null and not is_instance_valid(_player_near):
		_player_near = null
	feed_prompt_root.visible = _can_feed()


func _can_feed() -> bool:
	return (
		_present
		and _player_near != null
		and _player_near.input_enabled
		and _player_near.state == Player.State.IDLE_RUN
		and not World.is_paused_in_tree(get_tree())
	)


func _unhandled_input(event: InputEvent) -> void:
	if not _can_feed():
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		feed()


func _on_interact_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player


func _on_interact_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null


## Crunchy bite, a happy hop and sparkles, then `pegasus_fed` (Room 5 shows PEGASUS_FEED_THANKS).
func feed() -> void:
	if not _present:
		return
	SfxPlayer.play("crunch_bite")
	if free_sparkles != null:
		free_sparkles.emitting = false
		free_sparkles.restart()
		free_sparkles.emitting = true
	if _hop_tween != null and _hop_tween.is_valid():
		_hop_tween.kill()
	_hop_tween = create_tween()
	_hop_tween.tween_property(pegasus_sprite, "position:y", SPRITE_REST_Y - 5.0, 0.12)
	_hop_tween.tween_property(pegasus_sprite, "position:y", SPRITE_REST_Y, 0.12)
	pegasus_fed.emit()
