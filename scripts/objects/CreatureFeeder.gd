class_name CreatureFeeder
extends InteractZone
## Feeding a rescued creature with `interact`: crunchy bite, sparkles, a happy hop, then `fed`.
## Shared by the Unicorn (UnicornCage) and Pegasus (PegasusAltar, CloudPegasus).

signal fed

const HOP_HEIGHT := 5.0
const HOP_TIME := 0.12

var _creature: Node2D = null
var _sparkles: CPUParticles2D = null
var _rest_y: float = 0.0
var _hop_tween: Tween = null


## `creature` hops from the height it has when attached.
static func attach_feeder(
	host: Node,
	trigger_area: Area2D,
	prompt: Control,
	condition: Callable,
	creature: Node2D,
	sparkles: CPUParticles2D
) -> CreatureFeeder:
	var feeder := CreatureFeeder.new()
	feeder._creature = creature
	feeder._sparkles = sparkles
	if creature != null:
		feeder._rest_y = creature.position.y
	feeder._setup(host, trigger_area, prompt, condition)
	feeder.used.connect(feeder.feed)
	return feeder


func feed() -> void:
	SfxPlayer.play("crunch_bite")
	if _sparkles != null:
		_sparkles.emitting = false
		_sparkles.restart()
		_sparkles.emitting = true
	if _creature != null:
		if _hop_tween != null and _hop_tween.is_valid():
			_hop_tween.kill()
		_hop_tween = create_tween()
		_hop_tween.tween_property(_creature, "position:y", _rest_y - HOP_HEIGHT, HOP_TIME)
		_hop_tween.tween_property(_creature, "position:y", _rest_y, HOP_TIME)
	fed.emit()
