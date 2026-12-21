class_name CeilingSpotlight
extends Node2D
## Beam-3-only ceiling spotlight for Cavern 4 (REQ-11-F1, REQ-12, REQ-12-F1, INV-1).
## Cycle: IDLE (inactive) -> TELEGRAPH (1.0s thin warning column) -> STRIKE (short bright column) -> COOLDOWN.
## A strike that touches Lily only triggers a non-punishing dizzy_poof. Frozen whenever
## Player.is_frozen_in_tree(); `demo_strike()` plays one harmless text-free demo even while frozen.
## Visuals (REQ-24-F1..F5): a purple StormCloud hangs over the lamp once armed (or rolled in by the Beam-2
## rage pan) and darkens while a strike is telegraphed; a zigzag Bolt shows for every strike, hit or miss.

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
var _cloud: StormCloud = null
var _bolt: Line2D = null
var _cloud_shown: bool = false
var _cloud_tween: Tween = null

const CLOUD_REST_Y := 4.0
## The light column starts at the cloud's flat base so it and the bolt come out from under the cloud.
const COLUMN_TOP_Y := CLOUD_REST_Y + StormCloud.BOTTOM_Y
## Starts just inside the top of the clamped rage-pan view (ceiling y -96 - 12 = -108 vs view top -111).
const CLOUD_ROLL_START_Y := -12.0


func _ready() -> void:
	add_to_group("ceiling_spotlight")
	_build_visuals()
	_apply_visuals()


func _build_visuals() -> void:
	if _column != null:
		return
	_cloud = StormCloud.new()
	_cloud.name = "Cloud"
	_cloud.position = Vector2(0.0, CLOUD_REST_Y)
	_cloud.z_index = 4
	_cloud.visible = false
	add_child(_cloud)
	_lamp = Polygon2D.new()
	_lamp.name = "Lamp"
	_lamp.z_index = 5
	_lamp.color = Color(1.0, 0.95, 0.7, 1.0)
	_lamp.polygon = PackedVector2Array([
		Vector2(-8.0, 0.0), Vector2(8.0, 0.0), Vector2(5.0, 8.0), Vector2(-5.0, 8.0),
	])
	add_child(_lamp)
	_column = Polygon2D.new()
	_column.name = "Column"
	_column.z_index = 5
	_column.polygon = PackedVector2Array([
		Vector2(-column_half_width, COLUMN_TOP_Y),
		Vector2(column_half_width, COLUMN_TOP_Y),
		Vector2(column_half_width, column_height),
		Vector2(-column_half_width, column_height),
	])
	add_child(_column)
	_bolt = Line2D.new()
	_bolt.name = "Bolt"
	_bolt.z_index = 6
	_bolt.width = 2.0
	_bolt.default_color = Color(1.0, 0.97, 0.62, 1.0)
	_bolt.joint_mode = Line2D.LINE_JOINT_SHARP
	_bolt.points = _build_bolt_points()
	_bolt.visible = false
	add_child(_bolt)


## Zigzag from just under the cloud's base down to the column floor, staying inside the column's width.
func _build_bolt_points() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var top := COLUMN_TOP_Y + 1.0
	var bottom := maxf(column_height, top + 1.0)
	var steps := 8
	var swing := maxf(column_half_width - 3.0, 1.0)
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var x := 0.0
		if i > 0 and i < steps:
			x = swing if i % 2 == 1 else -swing * 0.6
		pts.append(Vector2(roundf(x), roundf(lerpf(top, bottom, t))))
	return pts


func get_cloud() -> StormCloud:
	return _cloud


func get_bolt() -> Line2D:
	return _bolt


## Rage-pan roll-in (REQ-24-F1, REQ-24-F4): shows the cloud, fading it in while it slides down to the lamp.
func roll_in_cloud(duration: float) -> void:
	if _cloud == null:
		return
	_cloud_shown = true
	if _cloud_tween != null and _cloud_tween.is_valid():
		_cloud_tween.kill()
	_cloud.modulate.a = 0.0
	_cloud.position.y = CLOUD_ROLL_START_Y
	_apply_visuals()
	_cloud_tween = create_tween()
	_cloud_tween.set_parallel(true)
	_cloud_tween.tween_property(_cloud, "modulate:a", 1.0, maxf(duration, 0.01))
	_cloud_tween.tween_property(_cloud, "position:y", CLOUD_REST_Y, maxf(duration, 0.01)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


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
	_cloud_shown = false
	if _cloud_tween != null and _cloud_tween.is_valid():
		_cloud_tween.kill()
	_cloud_tween = null
	if _cloud != null:
		_cloud.modulate.a = 1.0
		_cloud.position.y = CLOUD_REST_Y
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
		global_position + Vector2(-column_half_width, COLUMN_TOP_Y),
		Vector2(column_half_width * 2.0, column_height - COLUMN_TOP_Y)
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
	var p := Player.find_in_tree(get_tree())
	if p == null:
		return
	if p.get_world_bounds().intersects(get_column_rect()):
		p.on_hit_by_zap()


func _apply_visuals() -> void:
	if _column == null:
		return
	var shown := phase == Phase.TELEGRAPH or phase == Phase.STRIKE
	_column.visible = shown
	if _bolt != null:
		_bolt.visible = phase == Phase.STRIKE
	if _cloud != null:
		_cloud.visible = active or _demo or _cloud_shown
		_cloud.darkness = StormCloud.TELEGRAPH_DARKNESS if shown else StormCloud.IDLE_DARKNESS
	if _lamp != null:
		# The cloud replaces the lamp once it is showing.
		_lamp.visible = (active or _demo) and not (_cloud != null and _cloud.visible)
		_lamp.color = Color(1.0, 0.95, 0.7, 1.0) if shown else Color(0.78, 0.74, 0.9, 1.0)
	if phase == Phase.TELEGRAPH:
		var progress := 1.0 - clampf(_timer / maxf(telegraph_duration, 0.001), 0.0, 1.0)
		_column.color = Color(1.0, 0.9, 0.45, 0.08 + 0.2 * progress)
	elif phase == Phase.STRIKE:
		_column.color = Color(1.0, 0.98, 0.78, 0.62)
