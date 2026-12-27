class_name PlayerDash
extends RefCounted
## Unicorn Dash helper (REQ-09): timing, the one-air-dash-per-floor-touch cap, movement, and what a dash
## hits (shatters CrackedWalls, bounce-stops on and flips CrystalMirrors). Player owns the DASH state.

var speed: float = 280.0
var duration: float = 0.22
var cooldown: float = 0.35

## Seconds until the next dash may start (counts from the dash's start).
var cooldown_timer: float = 0.0
var direction: int = 1
## Counts dashes, so one dash flips a given mirror at most once.
var dash_id: int = 0

var _timer: float = 0.0
var _can_air_dash: bool = true


## Teleport / spawn: ready to dash again at once.
func reset() -> void:
	_timer = 0.0
	cooldown_timer = 0.0
	_can_air_dash = true


## Floor touch / Star-Ride: refills the single air dash.
func refill_air_dash() -> void:
	_can_air_dash = true


func tick_cooldown(delta: float) -> void:
	cooldown_timer = maxf(cooldown_timer - delta, 0.0)


func can_start(in_jump_state: bool) -> bool:
	return cooldown_timer <= 0.0 and (not in_jump_state or _can_air_dash)


## Starts a dash toward the held direction, or `facing` when none is held. Returns the dash velocity.
func start(on_floor: bool, facing: int) -> Vector2:
	if not on_floor:
		_can_air_dash = false
	var axis := Input.get_axis("move_left", "move_right")
	direction = facing if is_zero_approx(axis) else (1 if axis > 0.0 else -1)
	dash_id += 1
	_timer = duration
	cooldown_timer = duration + cooldown
	return _velocity()


## Moves Lily one dash frame. Returns true while the dash goes on; when it returns false, Lily's
## velocity is already the one she leaves the dash with.
func step(p: Player, delta: float) -> bool:
	_timer -= delta
	p.velocity = _velocity()
	p.move_and_slide()
	if _hit_things(p):
		p.velocity = Vector2.ZERO
		return false
	if _timer <= 0.0:
		p.velocity = Vector2(direction * p.walk_speed * 0.6, p.velocity.y)
		return false
	return true


func _velocity() -> Vector2:
	return Vector2(direction * speed, 0.0)


## Shatters walls and flips mirrors Lily ran into. Returns true if a mirror stopped her.
func _hit_things(p: Player) -> bool:
	var hit_mirror := false
	for i in range(p.get_slide_collision_count()):
		var col := p.get_slide_collision(i)
		var collider := col.get_collider()
		if collider is CrackedWall:
			(collider as CrackedWall).shatter()
		elif collider is CrystalMirror and col.get_normal().x * float(direction) < -0.5:
			(collider as CrystalMirror).try_flip_from_dash(dash_id)
			hit_mirror = true
	# A mirror set flush into a wall can share its edge with the tile beside it; resting a fraction of a
	# pixel off the grid, Lily may be stopped by that tile first. Still flip the mirror she is touching.
	if not hit_mirror and p.is_on_wall():
		var mirror := _find_mirror_ahead(p)
		if mirror != null:
			mirror.try_flip_from_dash(dash_id)
			hit_mirror = true
	return hit_mirror


## The CrystalMirror within 1px ahead of Lily in the dash direction, or null.
func _find_mirror_ahead(p: Player) -> CrystalMirror:
	var shape_query := PhysicsShapeQueryParameters2D.new()
	shape_query.shape = p.collision_shape.shape
	shape_query.transform = p.collision_shape.global_transform.translated(Vector2(float(direction), 0.0))
	shape_query.collision_mask = 128
	shape_query.collide_with_areas = false
	for hit in p.get_world_2d().direct_space_state.intersect_shape(shape_query, 4):
		if hit["collider"] is CrystalMirror:
			return hit["collider"] as CrystalMirror
	return null
