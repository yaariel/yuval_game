extends SceneTree
## Headless verification test for Story 2:
## Star Blocks (push/pull/stand/reset), MoonButton persistence, CrackedWall shimmer,
## WizardHat 1.0s telegraph + MagicZap shield/DIZZY_POOF, Room 1->2->3->4 chain,
## and Room 4 Unicorn rescue unlocking has_unicorn_dash.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story2_test.gd

var _failures: Array[String] = []
var _started: bool = false


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)


func _process(_delta: float) -> bool:
	if _started:
		return false
	_started = true
	_run_all()
	return false


func _run_all() -> void:
	await _run_checks()
	if _failures.is_empty():
		print("STORY2 OK")
		quit(0)
	else:
		printerr("STORY2 FAILED (%d failures)" % _failures.size())
		quit(1)


func _action_event(action_name: String, pressed: bool) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = pressed
	return ev


func _has_rigid_body(node: Node) -> bool:
	if node is RigidBody2D:
		return true
	for child in node.get_children():
		if _has_rigid_body(child):
			return true
	return false


func _run_checks() -> void:
	var gs := root.get_node_or_null("GameState")
	_check(gs != null, "GameState autoload not found")
	if gs == null:
		return

	# 1. INV-3: All new Story 2 Hebrew Nikud keys resolve to non-empty Hebrew strings.
	var s2_keys := [
		"ROOM2_HINT", "ROOM2_TUTORIAL_1", "ROOM2_TUTORIAL_2", "BLOCK_PROMPT",
		"CRACKED_WALL_HINT",
		"ROOM3_HINT", "OUTFIT_WINGS_FAIRY", "CHEST_WINGS_FOUND", "UNICORN_PLEA",
		"UNICORN_RESCUE_1", "UNICORN_RESCUE_2", "UNICORN_RESCUE_3",
	]
	for k in s2_keys:
		var val := Loc.tr_safe(k)
		_check(val != k and not val.is_empty(), "Expected Hebrew translation for key '%s', got '%s'" % [k, val])

	# 2. Boot World (mark intro_played so Room 1 doesn't freeze input during transitions).
	gs.intro_played = true
	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	_check(world_scene != null, "Failed to load World.tscn")
	if world_scene == null:
		return
	var world := world_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	var player = world.player
	var dbox = world.dialogue_box
	_check(world.current_room.room_id == "room_1", "World should start in room_1")

	# 3. Room1 -> Room2 exit check (letting transition cooldown decay naturally) + one-time Room 2 tutorial dialogue.
	var r1_exit = world.current_room.get_node_or_null("ExitToRoom2")
	_check(r1_exit != null and r1_exit.ignore_height, "Room1 ExitToRoom2 should exist with ignore_height = true")
	var room5_probe = (load("res://scenes/world/Room5.tscn") as PackedScene).instantiate()
	var r5_sky_exit = room5_probe.get_node_or_null("ExitToCavern5")
	_check(r5_sky_exit != null and not r5_sky_exit.ignore_height, "Room5 ExitToCavern5 must keep ignore_height = false")
	room5_probe.free()
	_check(world.current_room.solid_tiles.get_cell_source_id(Vector2i(39, 5)) == -1,
		"Room1 right boundary above ExitToRoom2 must have no solid doorway lintel")
	_check(world.current_room.get_node_or_null("Spawns/from_room_2") != null, "Room1 should have Spawns/from_room_2")
	for _f in range(15):
		await physics_frame
	if r1_exit != null:
		player.place_at(Vector2(632.0, 40.0))
		await physics_frame
		await physics_frame
		await process_frame
		await process_frame
	_check(world.current_room.room_id == "room_2" and gs.current_room_id == "room_2",
		"Room1 ExitToRoom2 should transition to room_2 (got '%s')" % world.current_room.room_id)
	_check(not _has_rigid_body(world.current_room), "INV-4: Room2 must contain zero RigidBody2D nodes")
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("ROOM2_TUTORIAL_1"),
		"Entering Room2 for the first time should open Star Block tutorial dialogue")
	await process_frame
	_check(not world.room_hud.is_banner_visible(), "RoomHud banner should hide while tutorial dialogue is open")
	for _line in range(2):
		dbox._unhandled_input(_action_event("interact", true))
	await process_frame
	await process_frame
	_check(not dbox.is_open() and player.input_enabled, "Closing Room2 tutorial should re-enable player input")
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == Loc.tr_safe("ROOM2_HINT"),
		"RoomHud banner should show Room2 hint during gameplay after tutorial closes")

	# Verify rapid bounce during transition cooldown is ignored cleanly and exit trigger resets.
	var r2_exit_r1 = world.current_room.get_node("ExitToRoom1")
	r2_exit_r1._on_body_entered(player)
	await process_frame
	_check(world.current_room.room_id == "room_2",
		"Immediate exit trigger during transition cooldown must not bounce player back to room_1")
	_check(not r2_exit_r1._triggered,
		"Cooldown-rejected RoomExit must reset _triggered so doorway stays usable")

	# 4. REQ-03: Push, pull, and stand on top of StarBlock1 in Room 2.
	var room2 = world.current_room
	_check(room2.solid_tiles.get_cell_source_id(Vector2i(0, 5)) == -1
		and room2.solid_tiles.get_cell_source_id(Vector2i(39, 3)) == -1,
		"Room2 left and upper-right boundaries must have no solid doorway lintels")
	var block1 = room2.get_node("StarBlock1")
	var block2 = room2.get_node("StarBlock2")
	var moon2 = room2.get_node("MoonButton1")
	_check(block1.is_class("CharacterBody2D") and not block1.is_class("RigidBody2D"), "INV-4: StarBlock1 must be CharacterBody2D")
	_check(block1.collision_layer == 4 and block1.collision_mask == 357,
		"StarBlock1 collision_layer/mask should be 4/357 (layers 1,3,6,7 + block_stop 9) (got %d/%d)" % [block1.collision_layer, block1.collision_mask])

	# Place Lily immediately left of StarBlock1, verify proximity prompt, and push right.
	var block1_home: Vector2 = block1.home_position
	player.place_at(Vector2(block1.global_position.x - 14.0, 224.0))
	for _f in range(3):
		await physics_frame
	await process_frame
	_check(block1.prompt_root.visible, "StarBlock1 proximity prompt should show when Lily stands beside it in IDLE_RUN")
	var b1_start_x: float = block1.global_position.x
	Input.action_press("interact")
	Input.action_press("move_right")
	var entered_push_pull := false
	var prompt_hidden_in_push := false
	for _f in range(14):
		await physics_frame
		if player.state == player.State.PUSH_PULL:
			entered_push_pull = true
			await process_frame
			if not block1.prompt_root.visible:
				prompt_hidden_in_push = true
	Input.action_release("move_right")
	var b1_pushed_x: float = block1.global_position.x
	_check(entered_push_pull, "Holding interact next to StarBlock should enter Player.State.PUSH_PULL")
	_check(prompt_hidden_in_push, "StarBlock1 proximity prompt should hide while in PUSH_PULL")
	_check(b1_pushed_x > b1_start_x + 4.0,
		"Pushing StarBlock1 right should slide it right (start=%.1f, pushed=%.1f)" % [b1_start_x, b1_pushed_x])

	# Pull left while still holding interact.
	Input.action_press("move_left")
	for _f in range(10):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("interact")
	await physics_frame
	_check(block1.global_position.x < b1_pushed_x - 2.0,
		"Pulling StarBlock1 left should slide it back left (pushed=%.1f, pulled=%.1f)" % [b1_pushed_x, block1.global_position.x])
	_check(player.state == player.State.IDLE_RUN,
		"Releasing interact should return Player to IDLE_RUN (got state %d)" % player.state)

	# Stand on top of StarBlock1 (REQ-03 acceptance criterion) and verify high-ledge block-platform puzzle.
	player.place_at(Vector2(block1.global_position.x, block1.global_position.y - 24.0))
	for _f in range(15):
		await physics_frame
	_check(player.is_on_floor() and absf(player.global_position.y - (block1.global_position.y - 16.0)) < 2.0,
		"Lily should land and stand cleanly on top of StarBlock1 (y=%.1f, expected ~%.1f)" % [player.global_position.y, block1.global_position.y - 16.0])

	# Verify Room 2's high ledge (y=160) cannot be reached from the floor alone, but IS reachable from StarBlock1.
	player.place_at(Vector2(368.0, 224.0))
	for _f in range(3):
		await physics_frame
	Input.action_press("jump")
	var floor_jump_reached_ledge := false
	for _f in range(45):
		await physics_frame
		if player.is_on_floor() and player.global_position.y <= 162.0:
			floor_jump_reached_ledge = true
			break
	Input.action_release("jump")
	_check(not floor_jump_reached_ledge, "Room2 high ledge (y=160) must be too tall for a floor jump alone")

	block1.global_position = Vector2(368.0, 224.0)
	player.place_at(Vector2(368.0, 208.0))
	for _f in range(5):
		await physics_frame
	Input.action_press("jump")
	var block_jump_reached_ledge := false
	for _f in range(45):
		await physics_frame
		if player.is_on_floor() and absf(player.global_position.y - 160.0) < 2.0:
			block_jump_reached_ledge = true
			break
	Input.action_release("jump")
	_check(block_jump_reached_ledge,
		"Jumping from StarBlock1 beneath Room2's high ledge must land Lily cleanly on y=160 (got y=%.1f)" % player.global_position.y)
	block1.global_position = block1_home

	# 5. REQ-05: MoonButton locks permanently, pins block, opens MoonWall, duplicate lock is no-op.
	var moon_wall = room2.get_node_or_null("MoonWall")
	_check(moon_wall != null and not moon_wall.is_open, "Room2 MoonWall should block path before MoonButton1 is locked")
	var lock_events: Array[String] = []
	var on_lock := func(k: String) -> void: lock_events.append(k)
	gs.moon_button_locked.connect(on_lock)
	block2.global_position = moon2.global_position
	for _f in range(4):
		await physics_frame
	_check(moon2.is_locked, "MoonButton1 should lock when StarBlock2 rests on it")
	_check(block2.is_locked_on_button, "StarBlock2 should be pinned on MoonButton1")
	await process_frame
	_check(not block2.prompt_root.visible, "Locked StarBlock2 must hide its proximity prompt")
	_check(moon_wall != null and moon_wall.is_open and not moon_wall.wall_visual.visible,
		"Locking MoonButton1 must open and hide Room2 MoonWall")
	_check(gs.is_moon_button_locked("room_2:moon_1"), "GameState.locked_moon_buttons should record room_2:moon_1")
	_check(lock_events.size() == 1 and lock_events[0] == "room_2:moon_1",
		"moon_button_locked should emit once for room_2:moon_1")
	# Duplicate lock attempt is a no-op.
	var dup_ok: bool = gs.lock_moon_button("room_2:moon_1")
	_check(not dup_ok and lock_events.size() == 1, "Duplicate lock_moon_button must be a no-op")
	gs.moon_button_locked.disconnect(on_lock)

	# 6. REQ-04: Reset Chime resets unpinned block, preserves locked MoonButton & pinned block,
	# and is ignored when input_enabled is false or in DIZZY_POOF.
	block1.global_position = Vector2(block1_home.x + 36.0, 224.0)
	player.place_at(Vector2(60.0, 224.0))
	for _f in range(2):
		await physics_frame
	player.set_input_enabled(false)
	room2._unhandled_input(_action_event("reset_chime", true))
	_check(block1.global_position.distance_to(block1_home) > 10.0,
		"Reset Chime must be ignored while UI overlay / input_enabled == false")
	player.set_input_enabled(true)
	player.trigger_dizzy_poof(Vector2(60.0, 224.0))
	await physics_frame
	await physics_frame
	await physics_frame
	var wobble: float = player.sprite.rotation
	_check(not is_zero_approx(wobble) and is_equal_approx(player.head_socket.rotation, wobble)
		and is_equal_approx(player.back_socket.rotation, wobble),
		"Dizzy wobble: head and back accessories must rotate with the body sprite (sprite=%.3f head=%.3f)" % [wobble, player.head_socket.rotation])
	room2._unhandled_input(_action_event("reset_chime", true))
	_check(block1.global_position.distance_to(block1_home) > 10.0,
		"Reset Chime must be ignored while Player is in DIZZY_POOF")
	player.place_at(block1_home)
	room2._unhandled_input(_action_event("reset_chime", true))
	_check(block1.global_position.distance_to(block1_home) < 0.5,
		"Reset Chime should snap unpinned StarBlock1 back to home_position")
	_check(absf(player.global_position.y - (block1_home.y - 16.0)) < 1.0,
		"Reset Chime must nudge overlapping Player onto top of StarBlock1 (y=%.1f, expected %.1f)" % [player.global_position.y, block1_home.y - 16.0])
	_check(block2.is_locked_on_button and block2.global_position.distance_to(moon2.global_position) < 0.5 and gs.is_moon_button_locked("room_2:moon_1"),
		"Reset Chime must keep locked MoonButton and pinned StarBlock2 intact")

	# 7. Seam 5: CrackedWall cave placement (bottom right under solid roof), shimmer hint, and shattered-state _ready() cleanup.
	var cw = room2.get_node_or_null("CrackedWall")
	var r2_exit_r3 = room2.get_node("ExitToRoom3")
	_check(cw != null and cw.collision_layer == 32 and cw.wall_id == "room_2:crystal_wall",
		"Room2 CrackedWall should be on layer 6 (32) with wall_id='room_2:crystal_wall'")
	_check(cw != null and is_equal_approx(cw.position.y, 224.0),
		"Room2 CrackedWall should sit at floor level (y=224) sealing the cave (got %.1f)" % (cw.position.y if cw != null else -1.0))
	_check(is_equal_approx(r2_exit_r3.position.y, 136.0),
		"Room2 ExitToRoom3 should sit at the top-right roof (y=136, got %.1f)" % r2_exit_r3.position.y)
	if cw != null:
		var shimmers: Array[bool] = []
		cw.shimmer_played.connect(func() -> void: shimmers.append(true))
		cw._on_touch_entered(player)
		await process_frame
		_check(shimmers.size() == 1 and cw.is_shimmering and cw.prompt_root.visible,
			"Touching CrackedWall without Dash should play shimmer and show Hebrew hint")
		cw._on_touch_exited(player)
	var cw_scene := load("res://scenes/objects/CrackedWall.tscn") as PackedScene
	gs.shattered_walls["test:shattered_wall"] = true
	var temp_cw = cw_scene.instantiate()
	temp_cw.wall_id = "test:shattered_wall"
	room2.add_child(temp_cw)
	await process_frame
	_check(not is_instance_valid(temp_cw), "CrackedWall should queue_free() on _ready() if shattered in GameState")
	gs.shattered_walls.erase("test:shattered_wall")

	# 8. REQ-05 persistence across room exit & re-entry, plus Room2 -> Room3 transition.
	world._transition_cooldown = 0.0
	r2_exit_r3._on_body_entered(player)
	await process_frame
	await process_frame
	_check(world.current_room.room_id == "room_3", "ExitToRoom3 should load room_3")
	_check(not _has_rigid_body(world.current_room), "INV-4: Room3 must contain zero RigidBody2D nodes")

	# Re-enter Room 2 to verify MoonButton1 stays locked on re-entry.
	world._transition_cooldown = 0.0
	var r3_exit_r2 = world.current_room.get_node("ExitToRoom2")
	r3_exit_r2._on_body_entered(player)
	await process_frame
	await process_frame
	var reloaded_moon2 = world.current_room.get_node("MoonButton1")
	var reloaded_block2 = world.current_room.get_node("StarBlock2")
	_check(reloaded_moon2.is_locked and reloaded_moon2.glow_poly.visible,
		"MoonButton1 must stay locked and lit on Room2 re-entry")
	_check(reloaded_block2.is_locked_on_button and reloaded_block2.global_position.distance_to(reloaded_moon2.global_position) < 0.5,
		"StarBlock2 must snap and stay pinned on MoonButton1 on Room2 re-entry")
	_check(world.current_room.get_node_or_null("MoonWall") == null,
		"MoonWall must remain gone on Room2 re-entry after MoonButton1 is locked")

	# Return to Room 3 for REQ-06 & REQ-07 checks.
	world._transition_cooldown = 0.0
	world.current_room.get_node("ExitToRoom3")._on_body_entered(player)
	await process_frame
	await process_frame
	var room3 = world.current_room
	var r3_hat = room3.get_node("WizardHat")
	var r3_block = room3.get_node("StarBlock1")
	var r3_moon_wall = room3.get_node_or_null("MoonWall")
	_check(r3_hat != null and is_equal_approx(r3_hat.windup_duration, 1.0),
		"WizardHat windup_duration must be 1.0s (REQ-06)")
	_check(r3_moon_wall != null and not r3_moon_wall.is_open,
		"Room3 MoonWall should block exit to Room4 before room_3:moon_1 is locked")
	await process_frame
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == Loc.tr_safe("ROOM3_HINT"),
		"RoomHud should show Room3 hint before room_3:moon_1 is locked")

	# 9. REQ-06: Telegraphed zap & StarBlock shield (no displacement, harmless dissipation).
	var zap_scene := load("res://scenes/boss/MagicZap.tscn") as PackedScene
	var shield_zap = zap_scene.instantiate()
	_check(shield_zap.collision_layer == 16 and shield_zap.collision_mask == 7,
		"MagicZap collision_layer/mask must be 16/7")
	var zap_reasons: Array[String] = []
	shield_zap.dissipated.connect(func(r: String) -> void: zap_reasons.append(r))
	room3.add_child(shield_zap)
	var block_pos_before: Vector2 = r3_block.global_position
	shield_zap.direction = -1
	shield_zap.global_position = Vector2(r3_block.global_position.x + 22.0, r3_block.global_position.y - 8.0)
	for _f in range(30):
		await physics_frame
		if not zap_reasons.is_empty():
			break
	var got_reason := zap_reasons[0] if not zap_reasons.is_empty() else ""
	_check(got_reason == "star_block",
		"MagicZap hitting StarBlock should dissipate with reason 'star_block' (got '%s')" % got_reason)
	_check(r3_block.global_position.distance_to(block_pos_before) < 0.5,
		"MagicZap hitting StarBlock must not displace the block")

	# Verify WizardHat pauses & Player ignores zap hits while input_enabled == false (UI overlay).
	player.set_input_enabled(false)
	var frozen_zaps: Array[bool] = []
	var on_frozen_zap := func(_z) -> void: frozen_zaps.append(true)
	r3_hat.zap_fired.connect(on_frozen_zap)
	r3_hat.phase = r3_hat.Phase.WINDUP
	r3_hat._timer = 0.02
	for _f in range(5):
		await physics_frame
	player.on_hit_by_zap()
	_check(frozen_zaps.is_empty() and not r3_hat.windup_glow.visible and r3_hat.phase == r3_hat.Phase.COOLDOWN,
		"WizardHat must pause and reset WINDUP->COOLDOWN while player input is disabled")
	_check(player.state == player.State.IDLE_RUN,
		"Player.on_hit_by_zap() must ignore hits while input_enabled == false")
	r3_hat.zap_fired.disconnect(on_frozen_zap)
	player.set_input_enabled(true)

	# Also verify WizardHat shows wind-up glow for ~1.0s (~60 frames at 60Hz) before firing MagicZap.
	r3_hat.initial_delay = 0.05
	r3_hat._timer = 0.05
	r3_hat.phase = r3_hat.Phase.COOLDOWN
	var timing := {"windup": -1, "fired": -1, "frame": 0}
	var saw_glow_visible := false
	r3_hat.windup_started.connect(func() -> void: timing["windup"] = timing["frame"])
	r3_hat.zap_fired.connect(func(_z) -> void: timing["fired"] = timing["frame"])
	for f in range(85):
		timing["frame"] = f
		await physics_frame
		if int(timing["windup"]) >= 0 and int(timing["fired"]) < 0 and r3_hat.windup_glow.visible:
			saw_glow_visible = true
		if int(timing["fired"]) >= 0:
			break
	_check(int(timing["windup"]) >= 0 and int(timing["fired"]) >= 0 and (int(timing["fired"]) - int(timing["windup"])) >= 55,
		"WizardHat should wait ~1.0s (~60 frames) between windup_started and zap_fired (windup=%d, fired=%d)" % [int(timing["windup"]), int(timing["fired"])])
	_check(saw_glow_visible and not r3_hat.windup_glow.visible,
		"WizardHat windup_glow must be visible during Phase.WINDUP and hidden after firing")
	r3_hat.active = false
	for z in get_nodes_in_group("magic_zap"):
		if is_instance_valid(z):
			z.queue_free()

	# 10. REQ-07: Room-entrance safe recovery + non-punishing zap hit -> 0.6s DIZZY_POOF -> teleport to room entrance spawn, locked buttons intact.
	var expected_entrance: Vector2 = room3.get_spawn_position("from_room_2")
	player.place_at(Vector2(180.0, 224.0))
	for _f in range(3):
		await physics_frame
	_check(room3.last_safe_position.distance_to(expected_entrance) < 1.0,
		"RoomBase.last_safe_position should stay pinned to the room entrance spawn (got %s, expected %s)" % [str(room3.last_safe_position), str(expected_entrance)])
	var safe_pos: Vector2 = room3.last_safe_position
	var hit_zap = zap_scene.instantiate()
	room3.add_child(hit_zap)
	hit_zap.direction = -1
	player.place_at(Vector2(260.0, 224.0))
	hit_zap.global_position = Vector2(player.global_position.x + 14.0, player.global_position.y - 8.0)
	for _f in range(20):
		await physics_frame
		if player.state == player.State.DIZZY_POOF:
			break
	_check(player.state == player.State.DIZZY_POOF,
		"MagicZap hitting Player should enter State.DIZZY_POOF")
	# Repeated hit during DIZZY_POOF is ignored.
	_check(not player.trigger_dizzy_poof(Vector2(999.0, 999.0)),
		"Repeated hits during DIZZY_POOF must be ignored")
	# Wait for 0.6s recovery (~36 physics frames at 60Hz; allow up to 50).
	for _f in range(50):
		await physics_frame
		if player.state == player.State.IDLE_RUN:
			break
	_check(player.state == player.State.IDLE_RUN, "Player should exit DIZZY_POOF back to IDLE_RUN after 0.6s")
	_check(player.global_position.distance_to(safe_pos) < 1.0,
		"DIZZY_POOF should teleport Player to RoomBase.last_safe_position (got %s, expected %s)" % [str(player.global_position), str(safe_pos)])
	_check(gs.is_moon_button_locked("room_2:moon_1"),
		"DIZZY_POOF must preserve GameState.locked_moon_buttons")

	# Lock Room 3 MoonButton1 and verify both WizardHat dismissal and MoonWall opening.
	var r3_moon = room3.get_node("MoonButton1")
	r3_block.global_position = r3_moon.global_position
	for _f in range(4):
		await physics_frame
	_check(r3_moon.is_locked and r3_hat.is_dismissed and r3_moon_wall.is_open,
		"Locking Room3 MoonButton1 must dismiss WizardHat and open Room3 MoonWall")
	await process_frame
	_check(not world.room_hud.is_banner_visible(), "RoomHud should hide Room3 hint after room_3:moon_1 is locked")

	# 11. REQ-08: Room 3 -> Room 4 transition, Unicorn plea bounds, elevation-mismatch soft-lock guard, and 3-MoonButton Unicorn rescue + Dash unlock.
	world._transition_cooldown = 0.0
	room3.get_node("ExitToRoom4")._on_body_entered(player)
	await process_frame
	await process_frame
	var room4 = world.current_room
	_check(room4 != null and room4.room_id == "room_4", "ExitToRoom4 should load Room4")
	_check(not _has_rigid_body(room4), "INV-4: Room4 must contain zero RigidBody2D nodes")
	_check(not gs.has_unicorn_dash, "has_unicorn_dash should be false before rescuing Unicorn")
	_check(not room4.wizard_hat.is_dismissed and not room4.unicorn_cage.is_freed,
		"Room4 should start with active WizardHat and caged Unicorn")
	var plea_rect: Rect2 = room4.unicorn_cage.plea_panel.get_global_rect()
	_check(plea_rect.position.x >= 0.0 and plea_rect.end.x <= 640.0 and plea_rect.position.y >= 0.0,
		"UnicornCage plea bubble must fit inside Room4 bounds 0..640 (got %s)" % str(plea_rect))

	# INV-4 / REQ-04 soft-lock guard: upper-platform StarBlock3 (home_position.y=160) must NOT lock ground-floor MoonButton1 (y=224).
	var r4_sb3 = room4.get_node("StarBlock3")
	var r4_mb1 = room4.get_node("MoonButton1")
	r4_sb3.global_position = r4_mb1.global_position
	for _f in range(4):
		await physics_frame
	_check(not r4_mb1.is_locked and not r4_sb3.is_locked_on_button,
		"Upper-platform StarBlock3 must not lock ground-floor MoonButton1 (soft-lock prevention)")
	room4.reset_unpinned_blocks()
	await physics_frame
	_check(r4_sb3.global_position.distance_to(r4_sb3.home_position) < 0.5,
		"Reset Chime must return unpinned StarBlock3 back to its upper pedestal")

	var unlocked_abilities: Array[String] = []
	var on_ability := func(id: String) -> void: unlocked_abilities.append(id)
	gs.ability_unlocked.connect(on_ability)

	# Lock all 3 Room 4 MoonButtons with their StarBlocks.
	for i in range(1, 4):
		var sb = room4.get_node("StarBlock%d" % i)
		var mb = room4.get_node("MoonButton%d" % i)
		sb.global_position = mb.global_position
	for _f in range(6):
		await physics_frame
	await process_frame
	for i in range(1, 4):
		var sb = room4.get_node("StarBlock%d" % i)
		var mb = room4.get_node("MoonButton%d" % i)
		_check(mb.is_locked, "Room4 MoonButton%d should lock (sb.home=%s, sb.pos=%s, mb.pos=%s)" % [i, str(sb.home_position), str(sb.global_position), str(mb.global_position)])

	_check(room4.wizard_hat.is_dismissed, "Locking all 3 Room 4 MoonButtons should dismiss WizardHat")
	_check(room4.unicorn_cage.is_freed and not room4.unicorn_cage.cage_bars.visible,
		"Locking all 3 Room 4 MoonButtons should free UnicornCage")
	_check(gs.has_unicorn_dash == true, "Unicorn rescue must set GameState.has_unicorn_dash = true")
	_check(unlocked_abilities == ["unicorn_dash"],
		"Unicorn rescue must emit ability_unlocked('unicorn_dash') once (got %s)" % str(unlocked_abilities))
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("UNICORN_RESCUE_1"),
		"Unicorn rescue should open Hebrew rescue DialogueBox (got '%s')" % dbox.get_current_text())
	for _line in range(room4.RESCUE_DIALOGUE_KEYS.size()):
		dbox._unhandled_input(_action_event("interact", true))
	await process_frame
	if world.clue_popup != null and world.clue_popup.is_open():
		world.clue_popup._unhandled_input(_action_event("interact", true))
		await process_frame
	_check(not dbox.is_open() and player.input_enabled, "Finishing rescue dialogue should re-enable Player input")
	gs.ability_unlocked.disconnect(on_ability)

	# 12. REQ-08 acceptance criterion: Re-entering Room 4 stays rescued.
	world._transition_cooldown = 0.0
	room4.get_node("ExitToRoom3")._on_body_entered(player)
	await process_frame
	await process_frame
	world._transition_cooldown = 0.0
	world.current_room.get_node("ExitToRoom4")._on_body_entered(player)
	await process_frame
	await process_frame
	var reloaded_r4 = world.current_room
	_check(reloaded_r4.wizard_hat.is_dismissed and not reloaded_r4.wizard_hat.visible,
		"Re-entering Room 4 must keep WizardHat dismissed and hidden")
	_check(reloaded_r4.unicorn_cage.is_freed and not reloaded_r4.unicorn_cage.cage_bars.visible,
		"Re-entering Room 4 must keep UnicornCage open")
	_check(gs.has_unicorn_dash == true and not dbox.is_open(),
		"Re-entering Room 4 must keep has_unicorn_dash == true without replaying rescue dialogue")

	# 13. Unicorn Dash works after rescue and shatters Room 2 CrackedWall permanently.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	var r2_back = world.current_room
	var r2_cw = r2_back.get_node_or_null("CrackedWall")
	_check(r2_cw != null, "Room2 CrackedWall should still exist before dashing into it")
	# Dashing AWAY from CrackedWall while inside its TouchArea must NOT shatter it.
	player.place_at(Vector2(474.0, 224.0))
	player.facing = -1
	await physics_frame
	Input.action_press("dash")
	for _f in range(18):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
	_check(r2_cw != null and not r2_cw.is_shattered and not gs.shattered_walls.get("room_2:crystal_wall", false),
		"Dashing away from CrackedWall inside TouchArea must not shatter it behind Lily")

	# Wait for dash cooldown, then dash RIGHT into CrackedWall to shatter it permanently.
	for _f in range(25):
		await physics_frame
	player.place_at(Vector2(452.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	var entered_dash := false
	for _f in range(20):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
		if player.state == player.State.DASH:
			entered_dash = true
	_check(entered_dash, "Pressing dash after rescue should enter Player.State.DASH")
	_check(player.state != player.State.DASH and player.modulate == Color.WHITE and not player.dash_particles.emitting,
		"Player should exit State.DASH cleanly with restored modulate and stopped dash_particles")
	_check(gs.shattered_walls.get("room_2:crystal_wall", false) == true,
		"Unicorn Dash into Room2 CrackedWall must shatter it and record room_2:crystal_wall in GameState")

	# Verify Room 2 re-entry keeps room_2:crystal_wall gone.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	_check(world.current_room.get_node_or_null("CrackedWall") == null,
		"Re-entering Room 2 after shattering CrackedWall must keep it gone")

	# Mid-air Unicorn Dash (State.JUMP -> State.DASH) after cooldown expires.
	for _f in range(25):
		await physics_frame
	player.place_at(Vector2(200.0, 170.0))
	await physics_frame
	await physics_frame
	player.state = player.State.JUMP
	Input.action_press("dash")
	var entered_air_dash := false
	for _f in range(6):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
		if player.state == player.State.DASH:
			entered_air_dash = true
	_check(entered_air_dash, "Unicorn Dash should activate mid-air from State.JUMP")

	# 14. Reloaded Room 3 keeps WizardHat dismissed & MoonWall gone, and WingsChest unlocks & equips wings_fairy.
	world.load_room("res://scenes/world/Room3.tscn", "from_room_2")
	await process_frame
	_check(world.current_room.wizard_hat.is_dismissed and not world.current_room.wizard_hat.visible,
		"Re-entering Room 3 after locking room_3:moon_1 must keep WizardHat dismissed and hidden")
	_check(world.current_room.get_node_or_null("MoonWall") == null,
		"Re-entering Room 3 after locking room_3:moon_1 must keep MoonWall gone")
	var wings_chest = world.current_room.get_node_or_null("WingsChest")
	_check(wings_chest != null and is_equal_approx(wings_chest.position.y, 128.0),
		"Room3 should have WingsChest on the high dash-only platform (y=128)")
	if wings_chest != null:
		wings_chest.open_chest()
		await process_frame
		_check(gs.unlocked_outfits.has("wings_fairy"), "Opening WingsChest must unlock wings_fairy")
		_check(gs.set_equipped("back_id", "wings_fairy"), "wings_fairy must be equippable in back_id slot")
		_check(player.back_accessory.visible and player.back_accessory.texture != null,
			"Equipping wings_fairy must display the fairy wings texture on Player BackSocket")

	world.queue_free()
	await process_frame
