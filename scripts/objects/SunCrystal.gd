class_name SunCrystal
extends Area2D
## Live light-beam receiver on layer 8 (`light_device`, REQ-09).
## Ref-counts active LightEmitter IDs so multiple emitters keep the crystal lit while >= 1 hits.

signal lit_changed(is_lit: bool)

var is_lit: bool = false
var last_change_silent: bool = false
var _lit_emitters: Dictionary = {}

@onready var glow_aura: Polygon2D = $GlowAura
@onready var crystal_outer: Polygon2D = $CrystalOuter
@onready var crystal_core: Polygon2D = $CrystalCore


func _ready() -> void:
	add_to_group("sun_crystal")
	_update_visuals()


## Registers or clears an emitter's beam hit on this crystal.
func set_lit_by(emitter_id: int, lit: bool, silent: bool = false) -> void:
	if lit:
		_lit_emitters[emitter_id] = true
	else:
		_lit_emitters.erase(emitter_id)
	var now_lit := not _lit_emitters.is_empty()
	if now_lit != is_lit:
		is_lit = now_lit
		last_change_silent = silent
		_update_visuals()
		if is_lit and not silent:
			SfxPlayer.play("chime", -8.0)
		lit_changed.emit(is_lit)


func get_lit_emitter_count() -> int:
	return _lit_emitters.size()


func _update_visuals() -> void:
	if glow_aura != null:
		glow_aura.visible = is_lit
	if crystal_outer != null:
		crystal_outer.color = Color(1.0, 0.88, 0.36, 1.0) if is_lit else Color(0.46, 0.42, 0.68, 1.0)
	if crystal_core != null:
		crystal_core.color = Color(1.0, 0.98, 0.78, 1.0) if is_lit else Color(0.68, 0.68, 0.88, 1.0)
