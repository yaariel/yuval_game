class_name WizardHat
extends Node2D
## Playful Wizard's Enchanted Hat (REQ-06, REQ-08, INV-1).
## Zero HP / zero combat. Plays a 1.0-second visual wind-up glow before spawning a slow MagicZap,
## and spins away in a cartoon puff of smoke when dismiss() is called.

signal windup_started
signal zap_fired(zap: MagicZap)
signal dismissed

const MAGIC_ZAP_SCENE := preload("res://scenes/boss/MagicZap.tscn")

enum Phase { COOLDOWN, WINDUP, DISMISSED }

@export var fire_direction: int = -1
@export var windup_duration: float = 1.0
@export var cooldown_duration: float = 1.8
@export var initial_delay: float = 0.8
@export var zap_speed: float = 95.0
@export var active: bool = true

var phase: Phase = Phase.COOLDOWN
var is_dismissed: bool = false
var _timer: float = 0.0
var _bob_time: float = 0.0

@onready var hat_visual: Node2D = $HatVisual
@onready var windup_glow: Polygon2D = $HatVisual/WindupGlow
@onready var muzzle: Marker2D = $Muzzle
@onready var smoke_puff: CPUParticles2D = $SmokePuff


func _ready() -> void:
	_timer = initial_delay
	if windup_glow != null:
		windup_glow.visible = false
	if hat_visual != null:
		hat_visual.scale.x = 1.0 if fire_direction <= 0 else -1.0
	if muzzle != null:
		muzzle.position.x = absf(muzzle.position.x) * (1.0 if fire_direction > 0 else -1.0)


func _physics_process(delta: float) -> void:
	if is_dismissed:
		return
	if not active or _is_player_frozen():
		if phase == Phase.WINDUP:
			phase = Phase.COOLDOWN
			_timer = cooldown_duration
		if windup_glow != null:
			windup_glow.visible = false
		if hat_visual != null:
			hat_visual.rotation = 0.0
		return

	_bob_time += delta
	if hat_visual != null:
		hat_visual.position.y = sin(_bob_time * 3.5) * 2.0

	_timer -= delta
	match phase:
		Phase.COOLDOWN:
			if hat_visual != null:
				hat_visual.rotation = 0.0
			if windup_glow != null:
				windup_glow.visible = false
			if _timer <= 0.0:
				phase = Phase.WINDUP
				_timer = windup_duration
				if windup_glow != null:
					windup_glow.visible = true
				windup_started.emit()
		Phase.WINDUP:
			var progress := 1.0 - clampf(_timer / maxf(windup_duration, 0.001), 0.0, 1.0)
			if hat_visual != null:
				hat_visual.rotation = sin(progress * PI * 8.0) * 0.18
			if windup_glow != null:
				windup_glow.visible = true
				var glow_scale := 0.8 + 0.55 * progress
				windup_glow.scale = Vector2(glow_scale, glow_scale)
				windup_glow.modulate.a = 0.45 + 0.55 * progress
			if _timer <= 0.0:
				_spawn_zap()
				phase = Phase.COOLDOWN
				_timer = cooldown_duration
				if windup_glow != null:
					windup_glow.visible = false
				if hat_visual != null:
					hat_visual.rotation = 0.0


func _is_player_frozen() -> bool:
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is Player:
		return not (players[0] as Player).input_enabled
	return false


func _spawn_zap() -> void:
	var zap := MAGIC_ZAP_SCENE.instantiate() as MagicZap
	if zap == null:
		return
	zap.direction = -1 if fire_direction <= 0 else 1
	zap.speed = zap_speed
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child(zap)
	else:
		add_child(zap)
	zap.global_position = muzzle.global_position if muzzle != null else global_position
	SfxPlayer.play("zap")
	zap_fired.emit(zap)


## Cartoon puff-of-smoke dismissal when all Moon Buttons lock (REQ-08, INV-1).
func dismiss(immediate: bool = false) -> void:
	if is_dismissed:
		return
	is_dismissed = true
	active = false
	phase = Phase.DISMISSED
	if windup_glow != null:
		windup_glow.visible = false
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
		tw.tween_property(hat_visual, "rotation", TAU * 2.0, 0.45)
		tw.tween_property(hat_visual, "scale", Vector2.ZERO, 0.45)
		tw.chain().tween_callback(func() -> void:
			hat_visual.visible = false
		)
	dismissed.emit()
