class_name CeilingSpotlight
extends Node2D
## Beam-3-only ceiling spotlight for Cavern 4 (REQ-11-F1, REQ-12, REQ-12-F1, INV-1).
## Cycle: IDLE (inactive) -> TELEGRAPH (1.0s thin warning column) -> STRIKE (short bright column) -> COOLDOWN.
## A strike that touches Lily only triggers a non-punishing dizzy_poof. Frozen whenever
## Player.is_frozen_in_tree(); `demo_strike()` plays one harmless text-free demo even while frozen.

signal telegraph_started
signal strike_started
signal strike_ended

enum Phase { IDLE, TELEGRAPH, STRIKE, COOLDOWN }

@export var telegraph_duration: float = 1.0
@export var strike_duration: float = 0.45
@export var cooldown_duration: float = 2.4
@export var initial_delay: float = 0.4
@export var column_half_width: float = 12.0
## Column height below this node's origin (the ceiling).
@export var column_height: float = 320.0

var phase: Phase = Phase.IDLE
var active: bool = false
var _timer: float = 0.0
var _demo: bool = false

var _column: Polygon2D = null
var _lamp: Polygon2D = null


func _ready() -> void:
	add_to_group("ceiling_spotlight")
	_build_visuals()
	_apply_visuals()


func _build_visuals() -> void:
	if _column != null:
		return
	_lamp = Polygon2D.new()
	_lamp.name = "Lamp"
	_lamp.color = Color(1.0, 0.95, 0.7, 1.0)
	_lamp.polygon = PackedVector2Array([
		Vector2(-8.0, 0.0), Vector2(8.0, 0.0), Vector2(5.0, 8.0), Vector2(-5.0, 8.0),
	])
	add_child(_lamp)
	_column = Polygon2D.new()
	_column.name = "Column"
	_column.z_index = 5
	_column.polygon = PackedVector2Array([
		Vector2(-column_half_width, 8.0),
		Vector2(column_half_width, 8.0),
		Vector2(column_half_width, column_height),
		Vector2(-column_half_width, column_height),
	])
	add_child(_column)


func is_strike_active() -> bool:
	return phase == Phase.STRIKE


func activate() -> void:
	if active:
		return
	active = true
	phase = Phase.COOLDOWN
	_timer = initial_delay
	_apply_visuals()


func deactivate() -> void:
	active = false
	_demo = false
	phase = Phase.IDLE
	_apply_visuals()


## Plays one harmless telegraph + strike even while Lily is frozen (text-free rage-pan demo).
func demo_strike() -> void:
	_demo = true
	phase = Phase.TELEGRAPH
	_timer = telegraph_duration
	telegraph_started.emit()
	_apply_visuals()


func get_column_rect() -> Rect2:
	return Rect2(
		global_position + Vector2(-column_half_width, 8.0),
		Vector2(column_half_width * 2.0, column_height - 8.0)
	)


func _physics_process(delta: float) -> void:
	if _demo:
		_step(delta)
		return
	if not active:
		return
	if Player.is_frozen_in_tree(get_tree()) or World.is_paused_in_tree(get_tree()):
		if phase == Phase.TELEGRAPH or phase == Phase.STRIKE:
			phase = Phase.COOLDOWN
			_timer = cooldown_duration
			_apply_visuals()
		return
	_step(delta)


func _step(delta: float) -> void:
	_timer -= delta
	match phase:
		Phase.COOLDOWN:
			if _timer <= 0.0:
				phase = Phase.TELEGRAPH
				_timer = telegraph_duration
				telegraph_started.emit()
				_apply_visuals()
		Phase.TELEGRAPH:
			_apply_visuals()
			if _timer <= 0.0:
				phase = Phase.STRIKE
				_timer = strike_duration
				strike_started.emit()
				_apply_visuals()
		Phase.STRIKE:
			if not _demo:
				_check_player_hit()
			if _timer <= 0.0:
				strike_ended.emit()
				if _demo:
					_demo = false
					phase = Phase.COOLDOWN if active else Phase.IDLE
				else:
					phase = Phase.COOLDOWN
				_timer = cooldown_duration
				_apply_visuals()


func _check_player_hit() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty() or not (players[0] is Player):
		return
	var p := players[0] as Player
	if p.get_world_bounds().intersects(get_column_rect()):
		p.on_hit_by_zap()


func _apply_visuals() -> void:
	if _column == null:
		return
	var shown := phase == Phase.TELEGRAPH or phase == Phase.STRIKE
	_column.visible = shown
	if _lamp != null:
		_lamp.visible = active or _demo
		_lamp.color = Color(1.0, 0.95, 0.7, 1.0) if shown else Color(0.78, 0.74, 0.9, 1.0)
	if phase == Phase.TELEGRAPH:
		var progress := 1.0 - clampf(_timer / maxf(telegraph_duration, 0.001), 0.0, 1.0)
		_column.color = Color(1.0, 0.9, 0.45, 0.08 + 0.2 * progress)
	elif phase == Phase.STRIKE:
		_column.color = Color(1.0, 0.98, 0.78, 0.62)
