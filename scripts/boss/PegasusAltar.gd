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

const FACET_COUNT: int = 3

var _lit_count: int = 0
var _escalation_emitted: bool = false
var _converged_emitted: bool = false
var _rescued: bool = false

@onready var left_facet: SunCrystal = $LeftFacet
@onready var right_facet: SunCrystal = $RightFacet
@onready var bottom_facet: SunCrystal = $BottomFacet
@onready var rescued_aura: Node2D = get_node_or_null("RescuedAura") as Node2D
@onready var pegasus_sprite: Sprite2D = get_node_or_null("PegasusSprite") as Sprite2D


func _ready() -> void:
	add_to_group("pegasus_altar")
	for facet in get_facets():
		facet.lit_changed.connect(_on_facet_lit_changed)
	if rescued_aura != null:
		rescued_aura.visible = false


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


func set_rescued(rescued: bool) -> void:
	_rescued = rescued
	if rescued_aura != null:
		rescued_aura.visible = rescued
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
