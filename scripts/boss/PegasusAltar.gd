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
var feeder: CreatureFeeder = null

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
	feeder = CreatureFeeder.attach_feeder(self, interact_area, feed_prompt_root, _can_feed,
		pegasus_sprite, free_sparkles)
	feeder.fed.connect(pegasus_fed.emit)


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
	feeder.refresh()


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
