extends "res://tests/test_suite.gd"
## Phase 3 steam greybox: plays both rooms with real inputs, and tries to get past each gate without
## solving it. Run with:
## Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase3_greybox_test.gd

var game: Node = null
var p: Node = null


func _run_checks() -> void:
	game = load("res://scenes/greybox/SteamPlaytest.tscn").instantiate()
	root.add_child(game)
	p = game.player
	await _step_physics(10)
	await _check_first_leak()
	await _check_mastery()
	game.queue_free()
	await process_frame


func _hold(action: String, on: bool = true) -> void:
	if on:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _tap(action: String) -> void:
	_hold(action)
	await _step_physics(3)
	_hold(action, false)
	await _step_physics(2)


func _put(pos: Vector2) -> void:
	_release_all()
	p.place_at(pos)
	await _step_physics(8)


## Walks until Lily passes `x`; false if she got stuck.
func _walk_to(x: float) -> bool:
	var right: bool = x > p.global_position.x
	var action := "move_right" if right else "move_left"
	_hold(action)
	for _i in range(600):
		await physics_frame
		if (p.global_position.x >= x) == right:
			break
	_hold(action, false)
	await _step_physics(12)
	return absf(p.global_position.x - x) < 12.0


## Heads right with a jump, double jump at the top, dash and glide. Returns the floor height
## where she lands if that is beyond `past_x`, else INF.
func _best_leap(from: Vector2, past_x: float, dash_at: int, dj_at: int = 21) -> float:
	await _put(from)
	_hold("move_right")
	_hold("jump")
	for i in range(420):
		if i == dj_at:
			_hold("jump", false)
		elif i == dj_at + 1:
			_hold("jump")
		if i == dash_at:
			_hold("dash")
		elif i == dash_at + 2:
			_hold("dash", false)
		await physics_frame
		if p.is_on_floor() and i > 5:
			var y: float = p.global_position.y if p.global_position.x >= past_x else INF
			_release_all()
			return y
	_release_all()
	return INF


func _gate_holds(from: Vector2, past_x: float, floor_y: float) -> bool:
	# [double jump frame, dash frame]: dash near the apex, on the way up, and late.
	for combo: Array in [[21, 41], [18, 30], [24, 60], [21, 999]]:
		if absf(await _best_leap(from, past_x, combo[1], combo[0]) - floor_y) < 4.0:
			return false
	return true


## Holds glide in the steam at `x`, then steers right. Optionally taps jump `taps` times first,
## and double jumps at the top.
func _ride(vent: Node, frames: int, double_jump: bool = false, taps: int = 0) -> void:
	await _put(vent.global_position)
	for _i in range(taps):
		_hold("jump")
		await _step_physics(5)
		_hold("jump", false)
		await _step_physics(4)
	_hold("jump")
	await _step_physics(frames)
	if double_jump:
		_hold("jump", false)
		await _step_physics(2)
		_hold("jump")
		await _step_physics(1)
	_hold("move_right")
	await _step_physics(110)
	_release_all()
	await _step_physics(30)


## Taps jump over and over in the steam; once near its top, steers right and dashes while still tapping.
func _spam_jump(vent: Node) -> void:
	await _put(vent.global_position)
	for i in range(60):
		_hold("jump")
		if p.global_position.y <= vent.global_position.y - vent.current_height + 6.0:
			_hold("move_right")
		await _step_physics(5)
		if i % 3 == 0:
			_hold("dash")
		_hold("jump", false)
		await _step_physics(4)
		_hold("dash", false)
	_release_all()
	await _step_physics(40)


## Falls from `from` while steering to `target_x`, tapping jump if asked. True once she is back on the start ledge.
func _falls_and_returns(from: Vector2, target_x: float, tapping: bool) -> bool:
	await _put(from)
	var was_dizzy := false
	for i in range(600):
		var dx: float = target_x - p.global_position.x
		_hold("move_right", dx > 4.0 and not was_dizzy)
		_hold("move_left", dx < -4.0 and not was_dizzy)
		_hold("jump", tapping and not was_dizzy and i % 9 < 5)
		await physics_frame
		if p.state == p.State.DIZZY_POOF:
			was_dizzy = true
		elif was_dizzy and p.is_on_floor():
			break
	_release_all()
	return was_dizzy and p.global_position.distance_to(Vector2(160, 400)) < 4.0


## One jump from the start ledge, holding jump throughout: rises to the top of each plume, then steers right.
## Optionally double jumps (and dashes) off the last one. True if she lands on the far ledge.
func _rides_across(start_x: float, vents: Array, double_jump: bool, dash: bool) -> bool:
	await _put(Vector2(start_x, 400))
	_hold("jump")
	for vent: Node in vents:
		_hold("move_right")
		for _i in range(300):
			await physics_frame
			if p.global_position.x >= vent.global_position.x - 6.0:
				break
		_hold("move_right", false)
		await _step_physics(220)
	if double_jump:
		_hold("jump", false)
		await _step_physics(2)
		_hold("jump")
		_hold("move_right")
		await _step_physics(18)
	_hold("move_right")
	if dash:
		await _tap("dash")
	for _i in range(200):
		await physics_frame
		if p.is_on_floor() or p.state == p.State.DIZZY_POOF:
			break
	_release_all()
	var landed: bool = p.is_on_floor() and absf(p.global_position.y - 272.0) < 2.0 and p.global_position.x > 544.0
	await _step_physics(60)
	return landed


func _push_block_to(room: Node, x: float) -> void:
	_hold("interact")
	await _step_physics(4)
	_hold("move_right")
	for _i in range(900):
		await physics_frame
		if room.block.global_position.x >= x or p.state != p.State.PUSH_PULL:
			break
	_release_all()
	await _step_physics(10)


func _check_first_leak() -> void:
	var room: Node = game.room
	var first: Node = room.first_vent
	var second: Node = room.second_vent
	var first_heights: PackedFloat32Array = first.heights
	var second_heights: PackedFloat32Array = second.heights
	second.heights = PackedFloat32Array([0.0])
	await _step_physics(100)
	_check(await _gate_holds(Vector2(180, 400), 544.0, 272.0), "The gap must not be crossable without the second plume")
	for dash: bool in [false, true]:
		_check(not await _rides_across(180.0, [first], true, dash), "The first plume alone must not reach the far ledge")
	first.heights = PackedFloat32Array([0.0])
	await _step_physics(80)
	_check(await _gate_holds(Vector2(180, 400), 544.0, 272.0), "The gap must not be crossable without steam")
	first.heights = first_heights
	second.heights = second_heights
	await _step_physics(100)

	# Nowhere to get stuck: every part of the gap, also in the steam and past it, leads back to the start ledge.
	for x: float in [205.0, 250.0, 288.0, 360.0, 432.0, 480.0, 535.0]:
		_check(await _falls_and_returns(Vector2(x, 380), x, false), "Falling into the gap at x=%d must bring Lily back (at %s)" % [x, p.global_position])
	_check(await _falls_and_returns(Vector2(180, 400), 250.0, true), "Falling short must bring Lily back (at %s)" % p.global_position)

	# From the start ledge: one jump, then only holding glide, from plume to plume to the far ledge.
	for start_x: float in [150.0, 185.0]:
		_check(await _rides_across(start_x, [first, second], false, false),
			"Gliding from plume to plume must carry Lily across the gap (at %s)" % p.global_position)

	# A block dragged into the gap neither stops the vent nor is lost.
	room.block.global_position = Vector2(432, 300)
	await _step_physics(120)
	_check(second.current_height > 300.0, "A block lost in the clouds must not stop the vent")
	await _put(Vector2(160, 400))
	room.reset_unpinned_blocks()
	await _step_physics(10)
	_check(room.block.global_position.distance_to(Vector2(600, 272)) < 3.0, "Reset Chime must bring the block back from the gap")

	# The leak gate.
	_check(await _gate_holds(Vector2(876, 272), 896.0, 112.0), "The goal ledge must need the plugged leak")
	_check(room.bird_vent.current_height < 20.0, "The leaking vent must only dribble")
	await _put(Vector2(584, 272))
	await _push_block_to(room, 711.0)
	await _step_physics(70)
	_check(room.leak.is_plugged and not room.block.is_locked_on_button, "The block must plug the leak without locking")
	_check(room.bird_vent.current_height > 220.0 and room.bird.position.y < 90.0, "Plugging must raise the updraft and the bird")
	await _put(Vector2(576, 272))
	room.reset_unpinned_blocks()
	await _step_physics(80)
	_check(not room.leak.is_plugged and room.bird_vent.current_height < 20.0, "Reset Chime must reopen the leak")
	await _put(Vector2(584, 272))
	await _push_block_to(room, 711.0)
	await _step_physics(70)
	await _put(room.bird_vent.global_position)
	await _step_physics(20)
	_check(p.is_on_floor(), "Steam must not lift Lily unless she glides")
	await _ride(room.bird_vent, 160)
	await _step_physics(80)
	if game.room == room:
		await _walk_to(1011.0)
		await _step_physics(5)
	_check(game.room_index == 1, "Riding the bird's vent must reach the star and load the mastery room")
	if game.room_index != 1:
		game.load_room(1)
	_release_all()
	await _step_physics(10)


func _check_mastery() -> void:
	var room: Node = game.room
	_check(await _gate_holds(Vector2(395, 224), 416.0, 80.0), "The star must be out of reach before the upper vent opens")
	_check(room.upper_vent.current_height == 0.0, "The upper vent must start blocked")

	# Down the shaft after the block, then plug the leak.
	await _put(Vector2(104, 224))
	await _push_block_to(room, 230.0)
	await _step_physics(80)
	_check(absf(room.block.global_position.y - 464.0) < 1.0, "The block must fall to the lower hall (at %s)" % room.block.global_position)
	await _put(Vector2(160, 224))
	await _walk_to(180.0)
	await _step_physics(80)
	_check(absf(p.global_position.y - 464.0) < 20.0, "Lily must be able to drop after the block")
	for spot: float in [182.0, 192.0, 202.0]:
		_check(not await _climbs_shaft(Vector2(spot, 464)), "The shaft must not be climbable")

	# Half gust below: the crust stays out of reach, also with a double jump and dash.
	await _dash_at_crust(room, 60, true)
	_check(room.upper_vent.is_crusted, "The half gust must not reach the crust")
	await _spam_jump(room.lower_vent)
	_check(room.upper_vent.is_crusted, "Spamming jump in the half gust must not reach the crust either")
	await _put(Vector2(room.block.global_position.x - 14.0, 464))
	await _push_block_to(room, 271.0)
	await _step_physics(70)
	_check(room.leak.is_plugged, "The block must plug the lower leak (at %s)" % room.block.global_position)
	await _dash_at_crust(room, 130, false)
	await _step_physics(260)
	_check(not room.upper_vent.is_crusted, "The full gust and a dash must break the crust")
	_check(p.input_enabled, "Lily must get control back after the pan")

	# Star-Ride home reopens the leak: a half gust above, enough with a double jump.
	await _put(room.block.global_position + Vector2(0, -16))
	Input.parse_input_event(_action_event("reset_chime"))
	await _step_physics(80)
	Input.parse_input_event(_action_event("reset_chime", false))
	_check(p.global_position.distance_to(Vector2(120, 208)) < 3.0, "Star-Ride must carry Lily home (at %s)" % p.global_position)
	_check(not room.leak.is_plugged and absf(room.upper_vent.current_height - 128.0) < 1.0, "The ride must leave a half gust above")
	await _ride(room.upper_vent, 120)
	_check(p.global_position.y > 200.0, "The half gust alone must fall short of the star ledge")
	# Tapping jump early uses up the second jump; hovering in the steam must give it back.
	await _ride(room.upper_vent, 120, true, 6)
	if game.room == room:
		_check(absf(p.global_position.y - 80.0) < 2.0, "Half gust + double jump must reach the star ledge (at %s)" % p.global_position)
		await _walk_to(508.0)
		await _step_physics(5)
	_check(game.room_index == 0, "Touching the star must finish the mastery room")


func _climbs_shaft(from: Vector2) -> bool:
	await _put(from)
	_hold("jump")
	await _step_physics(21)
	_hold("jump", false)
	await _step_physics(1)
	_hold("jump")
	var top: float = p.global_position.y
	for _i in range(60):
		await physics_frame
		top = minf(top, p.global_position.y)
	_release_all()
	return top <= 224.0


func _dash_at_crust(room: Node, frames: int, double_jump: bool) -> void:
	await _put(room.lower_vent.global_position)
	_hold("jump")
	await _step_physics(frames)
	if double_jump:
		_hold("jump", false)
		await _step_physics(2)
		_hold("jump")
		await _step_physics(18)
	_hold("move_right")
	await _tap("dash")
	await _step_physics(20)
	_release_all()
