class_name PegasusAltar
extends Node2D
## Cavern 4's raised translucent crystal dais (REQ-11, REQ-12, REQ-13).
## Three child SunCrystal facets on layer 128 -- LeftFacet (hit by `→`), RightFacet (hit by `←`),
## BottomFacet (hit by `↑`) -- are lit through the unchanged LightEmitter raycast dispatch.

signal lit_count_changed(count: int)
## Emitted once per altar when the second beam (2/3) strikes the dais.
signal escalation_reached
## Emitted once per altar when all three facets are lit simultaneously.
signal all_beams_converged
signal pegasus_fed

const FACET_COUNT: int = 3

@export var feed_prompt_key: String = "PEGASUS_FEED_PROMPT"

var _lit_count: int = 0
var _escalation_emitted: bool = false
var _converged_emitted: bool = false
var _rescued: bool = false
## True once Pegasus has "caught up" with Lily on Room 5's clouds: the dais stays empty (REQ-31-F3).
var _away: bool = false
var _player_near: Player = null

@onready var left_facet: SunCrystal = $LeftFacet
@onready var right_facet: SunCrystal = $RightFacet
@onready var bottom_facet: SunCrystal = $BottomFacet
@onready var rescued_aura: Node2D = get_node_or_null("RescuedAura") as Node2D
@onready var pegasus_sprite: Sprite2D = get_node_or_null("PegasusSprite") as Sprite2D
@onready var free_sparkles: CPUParticles2D = get_node_or_null("FreeSparkles") as CPUParticles2D
@onready var interact_area: Area2D = get_node_or_null("InteractArea") as Area2D
@onready var feed_prompt_root: Control = get_node_or_null("FeedPromptRoot") as Control
@onready var feed_prompt_panel: PanelContainer = get_node_or_null("FeedPromptRoot/FeedPromptPanel") as PanelContainer
@onready var feed_prompt_label: Label = get_node_or_null("FeedPromptRoot/FeedPromptPanel/FeedPromptLabel") as Label


func _ready() -> void:
	add_to_group("pegasus_altar")
	for facet in get_facets():
		facet.lit_changed.connect(_on_facet_lit_changed)
	if rescued_aura != null:
		rescued_aura.visible = false
	if feed_prompt_root != null:
		Loc.configure_world_prompt(feed_prompt_root, feed_prompt_panel, feed_prompt_label, feed_prompt_key, false)
	if interact_area != null:
		interact_area.body_entered.connect(_on_interact_body_entered)
		interact_area.body_exited.connect(_on_interact_body_exited)


func _process(_delta: float) -> void:
	if feed_prompt_root != null:
		feed_prompt_root.visible = _can_feed() and _player_near != null and _player_near.input_enabled and _player_near.state == Player.State.IDLE_RUN


func _unhandled_input(event: InputEvent) -> void:
	if not _can_feed() or _player_near == null or not _player_near.input_enabled or _player_near.state != Player.State.IDLE_RUN:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		feed_pegasus()


func _on_interact_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_near = body as Player


func _on_interact_body_exited(body: Node2D) -> void:
	if body == _player_near:
		_player_near = null


## Feeds the rescued Pegasus: plays a crunchy bite SFX, happy hop + sparkles, and emits pegasus_fed.
func feed_pegasus() -> void:
	if not _can_feed():
		return
	SfxPlayer.play("crunch_bite")
	if free_sparkles != null:
		free_sparkles.emitting = false
		free_sparkles.restart()
		free_sparkles.emitting = true
	if pegasus_sprite != null:
		var tw := create_tween()
		tw.tween_property(pegasus_sprite, "position:y", -25.0, 0.12)
		tw.tween_property(pegasus_sprite, "position:y", -20.0, 0.12)
	pegasus_fed.emit()


func get_facets() -> Array[SunCrystal]:
	return [left_facet, right_facet, bottom_facet]


func get_lit_count() -> int:
	var count := 0
	for facet in get_facets():
		if facet != null and facet.is_lit:
			count += 1
	return count


func is_rescued() -> bool:
	return _rescued


func _can_feed() -> bool:
	return _rescued and not _away


func is_away() -> bool:
	return _away


## Hides Pegasus, his aura and sparkles once he has moved to Room 5's clouds; feeding is blocked meanwhile.
func set_away(away: bool) -> void:
	_away = away
	if pegasus_sprite != null:
		pegasus_sprite.visible = not away
	if rescued_aura != null:
		rescued_aura.visible = _rescued and not away
	if free_sparkles != null:
		free_sparkles.visible = not away
		if away:
			free_sparkles.emitting = false
	if away and feed_prompt_root != null:
		feed_prompt_root.visible = false


func set_rescued(rescued: bool) -> void:
	_rescued = rescued
	if rescued_aura != null:
		rescued_aura.visible = rescued and not _away
	if pegasus_sprite != null:
		pegasus_sprite.modulate = Color(1.0, 0.96, 1.0, 1.0) if rescued else Color(0.78, 0.78, 0.86, 1.0)


func _on_facet_lit_changed(_is_lit: bool) -> void:
	var count := get_lit_count()
	if count == _lit_count:
		return
	_lit_count = count
	lit_count_changed.emit(count)
	if _rescued:
		return
	if count >= 2 and not _escalation_emitted and count < FACET_COUNT:
		_escalation_emitted = true
		escalation_reached.emit()
	if count >= FACET_COUNT and not _converged_emitted:
		_converged_emitted = true
		_escalation_emitted = true
		all_beams_converged.emit()
