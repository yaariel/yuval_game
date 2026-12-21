class_name CavernStormHat
extends Node2D
## Skylight-blocking Storm Hat of Cavern 4 (REQ-11, REQ-11-F1, REQ-13, INV-1).
## Zero HP / zero combat. Cycle: COOLDOWN -> 1.0s WINDUP glow -> STRIKE (downward lightning onto the Pegasus altar
## plus two floor GroundRipples) -> COOLDOWN. Frozen whenever Player.is_frozen_in_tree().
## A bolt or ripple that touches Lily triggers only a non-punishing dizzy_poof.

signal windup_started
signal bolt_struck(ripples: Array)
signal dismissed

enum Phase { COOLDOWN, WINDUP, STRIKE, DISMISSED }

@export var windup_duration: float = 1.0
@export var strike_duration: float = 0.35
@export var cooldown_duration: float = 2.8
@export var initial_delay: float = 1.4
@export var active: bool = true
## World-space Y where the bolt ends (top of the Pegasus altar).
@export var bolt_end_y: float = 124.0
## World-space Y at which floor ripples travel (bottom edge of Lily's torso on the main floor).
@export var ripple_y: float = 216.0
@export var ripple_speed: float = 70.0
@export var bolt_half_width: float = 8.0

var phase: Phase = Phase.COOLDOWN
var is_dismissed: bool = false
var strike_count: int = 0
var _timer: float = 0.0
var _bob_time: float = 0.0

@onready var hat_visual: Node2D = get_node_or_null("HatVisual") as Node2D
## Purple storm cloud drawn behind the hat (REQ-24); shown while the hat is present.
@onready var storm_cloud: StormCloud = get_node_or_null("StormCloud") as StormCloud
@onready var windup_glow: Polygon2D = get_node_or_null("HatVisual/WindupGlow") as Polygon2D
@onready var bolt_visual: Node2D = get_node_or_null("BoltVisual") as Node2D
@onready var bolt_glow: Line2D = get_node_or_null("BoltVisual/BoltGlow") as Line2D
@onready var bolt_core: Line2D = get_node_or_null("BoltVisual/BoltCore") as Line2D
@onready var smoke_puff: CPUParticles2D = get_node_or_null("SmokePuff") as CPUParticles2D


func _ready() -> void:
	add_to_group("cavern_storm_hat")
	_timer = initial_delay
	if windup_glow != null:
		windup_glow.visible = false
	if bolt_visual != null:
		bolt_visual.visible = false
	_sync_bolt_geometry()


func _sync_bolt_geometry() -> void:
	var local_end := to_local(Vector2(global_position.x, bolt_end_y))
	var pts := PackedVector2Array([Vector2(0.0, 6.0), Vector2(-3.0, local_end.y * 0.33), Vector2(3.0, local_end.y * 0.66), local_end])
	if bolt_core != null:
		bolt_core.points = pts
	if bolt_glow != null:
		bolt_glow.points = pts


func is_bolt_active() -> bool:
	return phase == Phase.STRIKE


func get_bolt_rect() -> Rect2:
	var top := global_position.y + 6.0
	return Rect2(Vector2(global_position.x - bolt_half_width, top), Vector2(bolt_half_width * 2.0, maxf(bolt_end_y - top, 1.0)))


func _physics_process(delta: float) -> void:
	if is_dismissed:
		return
	if not active or Player.is_frozen_in_tree(get_tree()) or World.is_paused_in_tree(get_tree()):
		if phase == Phase.WINDUP or phase == Phase.STRIKE:
			phase = Phase.COOLDOWN
			_timer = cooldown_duration
		_hide_hazard_visuals()
		return

	_bob_time += delta
	if hat_visual != null:
		hat_visual.position.y = sin(_bob_time * 3.0) * 1.5

	_timer -= delta
	match phase:
		Phase.COOLDOWN:
			_hide_hazard_visuals()
			if _timer <= 0.0:
				phase = Phase.WINDUP
				_timer = windup_duration
				if windup_glow != null:
					windup_glow.visible = true
				windup_started.emit()
		Phase.WINDUP:
			var progress := 1.0 - clampf(_timer / maxf(windup_duration, 0.001), 0.0, 1.0)
			if hat_visual != null:
				hat_visual.rotation = sin(progress * PI * 8.0) * 0.16
			if windup_glow != null:
				windup_glow.visible = true
				var s := 0.8 + 0.55 * progress
				windup_glow.scale = Vector2(s, s)
				windup_glow.modulate.a = 0.45 + 0.55 * progress
			if _timer <= 0.0:
				_do_strike()
		Phase.STRIKE:
			_check_bolt_hit()
			if _timer <= 0.0:
				phase = Phase.COOLDOWN
				_timer = cooldown_duration
				_hide_hazard_visuals()


## Fires one lightning strike now (also used by tests): bolt + floor ripples.
func _do_strike() -> void:
	phase = Phase.STRIKE
	_timer = strike_duration
	strike_count += 1
	if windup_glow != null:
		windup_glow.visible = false
	if hat_visual != null:
		hat_visual.rotation = 0.0
	if bolt_visual != null:
		bolt_visual.visible = true
	SfxPlayer.play("zap")
	var ripples: Array = []
	var parent_node := get_parent()
	if parent_node != null:
		for dir in [-1, 1]:
			var ripple := GroundRipple.new()
			ripple.direction = dir
			ripple.speed = ripple_speed
			parent_node.add_child(ripple)
			ripple.global_position = Vector2(global_position.x + float(dir) * 12.0, ripple_y)
			ripples.append(ripple)
	bolt_struck.emit(ripples)
	_check_bolt_hit()


func _check_bolt_hit() -> void:
	var p := Player.find_in_tree(get_tree())
	if p == null:
		return
	if p.get_world_bounds().intersects(get_bolt_rect()):
		p.on_hit_by_zap()


func _hide_hazard_visuals() -> void:
	if windup_glow != null:
		windup_glow.visible = false
	if bolt_visual != null:
		bolt_visual.visible = false
	if hat_visual != null and phase != Phase.WINDUP:
		hat_visual.rotation = 0.0


## Cartoon blast out through the skylight when all three beams converge (REQ-13, INV-1).
func dismiss(immediate: bool = false) -> void:
	if is_dismissed:
		return
	is_dismissed = true
	active = false
	phase = Phase.DISMISSED
	MagicZap.dissipate_all(get_tree(), "dismissed")
	_hide_hazard_visuals()
	if immediate:
		visible = false
		dismissed.emit()
		return
	if smoke_puff != null:
		smoke_puff.emitting = false
		smoke_puff.restart()
		smoke_puff.emitting = true
	if hat_visual != null:
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(hat_visual, "position:y", -140.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(hat_visual, "rotation", TAU * 3.0, 0.8)
		tw.tween_property(hat_visual, "scale", Vector2(0.2, 0.2), 0.8)
		if storm_cloud != null:
			tw.tween_property(storm_cloud, "modulate:a", 0.0, 0.8)
		tw.chain().tween_callback(func() -> void:
			hat_visual.visible = false
			if storm_cloud != null:
				storm_cloud.visible = false
		)
	elif storm_cloud != null:
		storm_cloud.visible = false
	dismissed.emit()
