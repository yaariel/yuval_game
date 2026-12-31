class_name SteamVent
extends Node2D
## A vent whose steam lifts Lily while she glides, i.e. while `jump` is held (Phase 3 greybox).
## Each plugged SteamLeak on its pipe sends it more steam and makes the updraft taller.
## Walking over it without holding `jump` does nothing. Origin: the opening, on the floor line.

## Updraft height in px by number of plugged leaks: [none plugged, one plugged, ...].
@export var heights: PackedFloat32Array = PackedFloat32Array([200.0])
@export var column_width: float = 32.0
@export var rise_speed: float = 95.0
## No steam at all until open() (a crust elsewhere on the pipe is still whole).
@export var is_crusted: bool = false

## The leaks on this vent's pipe.
var leaks: Array[SteamLeak] = []
var current_height: float = 0.0
var _time: float = 0.0
var _lifted_player: Player = null


func _ready() -> void:
	current_height = get_target_height()


func _exit_tree() -> void:
	_set_lifted_player(null)


func open() -> void:
	is_crusted = false


func get_target_height() -> float:
	if is_crusted or heights.is_empty() or SteamLeak.is_covered(self, global_position, 12.0):
		return 0.0
	var plugged := 0
	for leak in leaks:
		if leak.is_plugged:
			plugged += 1
	return heights[mini(plugged, heights.size() - 1)]


func _physics_process(delta: float) -> void:
	current_height = move_toward(current_height, get_target_height(), 260.0 * delta)
	var p := Player.find_in_tree(get_tree())
	_set_lifted_player(p if p != null and _is_inside(p.global_position) else null)


func _is_inside(feet: Vector2) -> bool:
	var rel := feet - global_position
	return absf(rel.x) <= column_width * 0.5 and rel.y <= 1.0 and rel.y >= -current_height


func _set_lifted_player(p: Player) -> void:
	if is_instance_valid(_lifted_player) and _lifted_player != p:
		_lifted_player.set_updraft_source(get_instance_id(), 0.0)
	_lifted_player = p
	if p != null:
		p.set_updraft_source(get_instance_id(), rise_speed)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var half := column_width * 0.5
	if current_height > 1.0:
		draw_rect(Rect2(-half, -current_height, column_width, current_height), Color(1, 0.95, 0.97, 0.16))
		var count := maxi(int(current_height / 10.0), 3)
		for i in range(count):
			var t := fposmod(_time * rise_speed / current_height + float(i) / float(count), 1.0)
			var x := sin(float(i) * 2.4 + _time * 1.5) * half * 0.7
			draw_circle(Vector2(x, -current_height * t), 4.0 + 3.0 * t, Color(1, 1, 1, 0.55 * (1.0 - t * 0.7)))
	draw_colored_polygon(PackedVector2Array([Vector2(-half, 4), Vector2(-half + 4, 0), Vector2(half - 4, 0), Vector2(half, 4)]), Color(0.2, 0.08, 0.14))
	if is_crusted:
		draw_rect(Rect2(-half, -3, column_width, 5), Color(0.55, 0.42, 0.45))
