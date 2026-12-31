class_name SteamLeak
extends Node2D
## A crack in the floor that lets steam escape before it reaches its SteamVents (Phase 3 greybox).
## A StarBlock resting on it plugs it. The block is never locked: pull it off or press ר and it leaks again.
## Origin: the crack, on the floor line.

## How far the block's middle may be from the crack and still cover it.
@export var plug_tolerance: float = 8.0

var is_plugged: bool = false
var _time: float = 0.0


func _physics_process(_delta: float) -> void:
	is_plugged = is_covered(self, global_position, plug_tolerance)


## True while a StarBlock rests on the opening at `pos`.
static func is_covered(node: Node, pos: Vector2, tolerance: float) -> bool:
	for block: StarBlock in node.get_tree().get_nodes_in_group("star_block"):
		var gap := (block.global_position - pos).abs()
		if gap.x <= tolerance and gap.y <= 2.0:
			return true
	return false


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_polyline(PackedVector2Array([Vector2(-7, 0), Vector2(-3, 4), Vector2(1, 1), Vector2(7, 5)]), Color(0.2, 0.08, 0.14), 2.0)
	if is_plugged:
		return
	for i in range(5):
		var t := fposmod(_time * 1.3 + float(i) / 5.0, 1.0)
		var sway := sin(t * 9.0 + float(i) * 2.0) * 5.0
		draw_circle(Vector2(sway, -30.0 * t), 2.0 + 3.0 * t, Color(1, 1, 1, 0.75 * (1.0 - t)))
