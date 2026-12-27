class_name PlayerBlockGrab
extends RefCounted
## StarBlock push/pull helper (REQ-03): finds the block beside Lily, holds it, and moves the two together.
## Player owns the PUSH_PULL state.

## Lily lets go once the block is farther away than this.
const MAX_REACH := Vector2(22.0, 8.0)

var speed: float = 65.0

## The held block (null when not grabbing) and the side of Lily it is on (1 right, -1 left).
var block: StarBlock = null
var side: int = 0
## Set after a forced release: `interact` must be let go before it can grab again.
var needs_interact_release: bool = false


func clear() -> void:
	block = null
	side = 0


## Returns [StarBlock, side] for an unpinned block immediately beside Lily, or [null, 0].
func find_adjacent(p: Player) -> Array:
	p.push_ray_right.force_raycast_update()
	p.push_ray_left.force_raycast_update()
	var checks: Array = [
		[p.push_ray_right, 1],
		[p.push_ray_left, -1],
	]
	if p.facing < 0:
		checks.reverse()
	for pair in checks:
		var ray: RayCast2D = pair[0]
		if ray.is_colliding():
			var collider := ray.get_collider()
			if collider is StarBlock and not (collider as StarBlock).is_locked_on_button:
				return [collider, pair[1]]
	return [null, 0]


## Grabs the block beside Lily while `interact` is held. Returns true if she now holds one.
func try_grab(p: Player) -> bool:
	if needs_interact_release or not Input.is_action_pressed("interact"):
		return false
	var found := find_adjacent(p)
	block = found[0] as StarBlock
	side = found[1] as int
	return block != null


## Moves Lily and the block one frame. Returns false when she must let go.
func step(p: Player, delta: float) -> bool:
	if not Input.is_action_pressed("interact") or not _can_hold(p) or not _is_in_reach(p):
		return false
	var moved_dx := _move(p, Input.get_axis("move_left", "move_right") * speed * delta, delta)

	# Keep floor detection fresh without introducing horizontal drift.
	p.velocity = Vector2(0.0, p.gravity * delta)
	p.move_and_slide()
	p.velocity.x = moved_dx / maxf(delta, 0.0001)
	return _can_hold(p)


func _can_hold(p: Player) -> bool:
	return p.is_on_floor() and block != null and is_instance_valid(block) and not block.is_locked_on_button


func _is_in_reach(p: Player) -> bool:
	var gap := (block.global_position - p.global_position).abs()
	return gap.x <= MAX_REACH.x and gap.y <= MAX_REACH.y


## Returns how far the pair actually moved.
func _move(p: Player, desired_dx: float, delta: float) -> float:
	if is_zero_approx(desired_dx):
		return 0.0
	var before_x := p.global_position.x
	if (1 if desired_dx > 0.0 else -1) == side:
		# Pushing toward the block: move block first, then follow by the same actual distance.
		var pushed_dx := block.slide_by(desired_dx, delta)
		if is_zero_approx(pushed_dx):
			return 0.0
		p.move_and_collide(Vector2(pushed_dx, 0.0))
		return p.global_position.x - before_x

	# Pulling away from the block: move Lily first, then pull the block and reconcile if obstructed.
	p.move_and_collide(Vector2(desired_dx, 0.0))
	var player_dx := p.global_position.x - before_x
	# Pressed against a wall, Lily only shuffles by her collision margin each frame. That shuffle
	# must not drag the block: it would creep into her, leave a gap exactly her width, and wedge her.
	if absf(player_dx) < StarBlock.BLOCKED_SLIDE_EPSILON:
		return 0.0
	var pulled_dx := block.slide_by(player_dx, delta)
	var excess_dx := player_dx - pulled_dx
	if absf(excess_dx) > 0.01:
		p.move_and_collide(Vector2(-excess_dx, 0.0))
	return pulled_dx
