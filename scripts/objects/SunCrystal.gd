class_name SunCrystal
extends Area2D
## Live light-beam receiver on layer 8 (`light_device`, REQ-09).
## Ref-counts active LightEmitter IDs so multiple emitters keep the crystal lit while >= 1 hits.
## Shows the shared SunSymbol, lit while the crystal is lit (REQ-22, REQ-22-F1).

signal lit_changed(is_lit: bool)

var is_lit: bool = false
var last_change_silent: bool = false
var _lit_emitters: Dictionary = {}

@onready var glow_aura: Polygon2D = $GlowAura
@onready var sun_symbol: SunSymbol = $SunSymbol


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
	if sun_symbol != null:
		sun_symbol.lit = is_lit
