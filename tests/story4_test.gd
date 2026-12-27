extends SceneTree
## Headless integration test for Story 4: Optional Star Shrine mastery trial & earned Star Sparkle Trail.
## Covers REQ-13, REQ-13-F1, REQ-13-F2, REQ-14, REQ-14-F1, REQ-14-F2, REQ-15, REQ-15-F1, INV-1..INV-5.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story4_test.gd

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
		print("STORY4 OK")
		quit(0)
	else:
		printerr("STORY4 FAILED (%d failures)" % _failures.size())
		quit(1)


func _press_action_event(action_name: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	return ev


func _find_rigid_bodies(node: Node, out: Array[Node]) -> void:
	if node is RigidBody2D:
		out.append(node)
	for child in node.get_children():
		_find_rigid_bodies(child, out)


func _wait_cooldown(world: Node) -> void:
	for _f in range(18):
		await physics_frame


func _run_checks() -> void:
	var gs := root.get_node_or_null("GameState")
	_check(gs != null, "GameState autoload missing")
	if gs == null:
		return
	gs.reset_for_tests()

	# 1. INV-2: Strictly the 9 contracted custom InputMap actions.
	var expected_actions := [
		"move_left", "move_right", "move_up", "move_down",
		"jump", "interact", "dash", "reset_chime", "locket_map",
	]
	expected_actions.sort()
	var custom_actions: Array[String] = []
	for action in InputMap.get_actions():
		var name_str := String(action)
		if not name_str.begins_with("ui_"):
			custom_actions.append(name_str)
	custom_actions.sort()
	_check(custom_actions == expected_actions,
		"INV-2 InputMap mismatch: got %s" % str(custom_actions))

	# 2. INV-3 & REQ-14-F2: All Story 4 Hebrew keys resolve cleanly and contain ZERO Unicorn mention.
	var story4_keys := [
		"ROOM3_HINT",
		"SHRINE_ENTER_PROMPT",
		"SHRINE_OPTIONAL_BADGE",
		"SHRINE_RETURN_PROMPT",
		"ROOM6_BANNER",
		"SHRINE_SIGN_PROMPT",
		"SHRINE_SIGN_TEXT",
		"CHEST_TRAIL_STARS_FOUND",
	]
	var forbidden_substrings := ["חד-הקרן", "חַד-הַקֶּרֶן", "חד קרן", "דְּהִירָה", "דהירה", "unicorn", "Unicorn"]
	for k in story4_keys:
		var val := Loc.tr_safe(k)
		_check(val != k and not val.is_empty(), "Missing Hebrew translation for '%s'" % k)
		for bad in forbidden_substrings:
			_check(not val.contains(bad), "Forbidden Unicorn/Dash text '%s' found in key '%s': '%s'" % [bad, k, val])

	# 3. REQ-15-F1: Fresh session excludes trail_stars and rejects direct equip.
	_check(not gs.unlocked_outfits.has("trail_stars"),
		"Fresh GameState.unlocked_outfits must exclude trail_stars")
	_check(not gs.set_equipped("trail_id", "trail_stars"),
		"set_equipped('trail_id', 'trail_stars') must return false before unlocking")

	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	_check(world_scene != null, "Failed to load World.tscn")
	if world_scene == null:
		return
	var world := world_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	# Dismiss Room 1 intro and verify DressUpPanel hides trail_id row at startup.
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame
	var mirror = world.current_room.get_node("DressUpMirror")
	mirror.interact_zone.enter(world.player)
	mirror.interact_zone._unhandled_input(_press_action_event("interact"))
	_check(world.dress_up_panel.is_open(), "Room 1 DressUpMirror should open DressUpPanel")
	_check(not world.dress_up_panel._option_buttons.has("trail_id"),
		"DressUpPanel must hide single-option trail_id row at startup")
	world.dress_up_panel.close()
	mirror.interact_zone.exit(world.player)
	await process_frame

	# 4. REQ-13-F1 & REQ-13-F2: Room 3 unbanished Shrine guard & untouched Story 2 coordinates.
	world.load_room("res://scenes/world/Room3.tscn", "from_room_2")
	await process_frame
	await process_frame
	await _wait_cooldown(world)
	var room3 = world.current_room
	_check(room3 != null and room3.room_id == "room_3", "Expected Room3 to load")
	_check(room3.get_node("StarBlock1").position == Vector2(136, 224), "Room3 StarBlock1 position changed")
	_check(room3.get_node("MoonButton1").position == Vector2(408, 224), "Room3 MoonButton1 position changed")
	_check(room3.get_node("WizardHat").position == Vector2(512, 224), "Room3 WizardHat position changed")
	_check(room3.get_node("MoonWall").position == Vector2(568, 224), "Room3 MoonWall position changed")
	_check(room3.get_node("WingsChest").position == Vector2(304, 128), "Room3 WingsChest position changed")

	# REQ-13-F1: Sealed MoonWall + col 35 stone lintel physically prevent Lily from walking/jumping to x>=568.
	_check(not room3.get_node("MoonWall").is_open, "Room3 MoonWall must start closed before room_3:moon_1 locks")
	world.player.place_at(Vector2(544, 224))
	for _f in range(3):
		await physics_frame
	Input.action_press("move_right")
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	for _f in range(30):
		await physics_frame
	Input.action_release("move_right")
	var rel_jump_r3 := InputEventAction.new()
	rel_jump_r3.action = "jump"
	rel_jump_r3.pressed = false
	Input.parse_input_event(rel_jump_r3)
	Input.flush_buffered_events()
	_check(world.player.global_position.x < 568.0,
		"REQ-13-F1: Sealed MoonWall + stone lintel must block Lily before x=568, got x=%.1f" % world.player.global_position.x)

	var arch3: Area2D = room3.get_node("StarShrineArch")
	var arch3_prompt: Control = room3.get_node("StarShrineArch/PromptRoot")
	var exit4: Area2D = room3.get_node("ExitToRoom4")
	_check(arch3 != null and arch3.position == Vector2(624, 224), "StarShrineArch should be at (624, 224)")
	_check(room3.shrine_badge_label.text == "אֶתְגַּר רְשׁוּת",
		"Room3 outside StarShrineArch badge mismatch: '%s'" % room3.shrine_badge_label.text)
	_check(exit4 != null and absf(exit4.position.x - arch3.position.x) >= 96.0,
		"StarShrineArch and ExitToRoom4 should have clear separation (>=96px)")
	room3.shrine_zone.enter(world.player)
	await process_frame
	_check(not arch3_prompt.visible, "StarShrineArch prompt must remain hidden while room_3:moon_1 is unlocked")
	root.push_input(_press_action_event("interact"))
	await process_frame
	await process_frame
	_check(world.current_room.room_id == "room_3",
		"Pressing interact at StarShrineArch while WizardHat is active must not transition")
	_check(not room3.enter_star_shrine(),
		"Direct enter_star_shrine() must return false while room_3:moon_1 is unlocked")
	room3.shrine_zone.exit(world.player)

	# 5. REQ-13 & REQ-14-F1: Post-banishment Shrine entry (interact-only, no auto-teleport) & anytime return.
	gs.lock_moon_button("room_3:moon_1")
	await process_frame
	await process_frame
	_check(room3.wizard_hat.is_dismissed, "Locking room_3:moon_1 should banish Room 3 WizardHat")

	# Walk past StarShrineArch without pressing interact -> must NOT auto-teleport.
	world.player.place_at(Vector2(624, 224))
	room3.shrine_zone.enter(world.player)
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "room_3", "Walking past StarShrineArch must not auto-teleport")
	_check(arch3_prompt.visible, "StarShrineArch prompt should show after room_3:moon_1 locks")
	_check(room3.shrine_prompt_label.text == "הֵיכַל הַכּוֹכָבִים (ק)",
		"Unexpected StarShrineArch prompt text: '%s'" % room3.shrine_prompt_label.text)

	# Press interact to enter Room 6.
	root.push_input(_press_action_event("interact"))
	await process_frame
	await process_frame
	await _wait_cooldown(world)
	var room6 = world.current_room
	_check(room6 != null and room6.room_id == "room_6", "Interacting at StarShrineArch should load Room6")
	_check(world.player.global_position.distance_to(Vector2(64, 224)) < 2.0,
		"Player should spawn at Room6 from_room_3 (64, 224), got %s" % str(world.player.global_position))

	# Test anytime return arch (interact-only, no auto-teleport).
	var ret_arch: Area2D = room6.get_node("ReturnArch")
	var ret_prompt: Control = room6.get_node("ReturnArch/PromptRoot")
	world.player.place_at(Vector2(36, 224))
	room6.return_zone.enter(world.player)
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "room_6", "Walking into ReturnArch must not auto-teleport")
	_check(ret_prompt.visible and room6.return_prompt_label.text == "חֲזָרָה לַשְּׁבִיל (ק)",
		"ReturnArch prompt mismatch: '%s'" % room6.return_prompt_label.text)

	root.push_input(_press_action_event("interact"))
	await process_frame
	await process_frame
	await _wait_cooldown(world)
	_check(world.current_room.room_id == "room_3", "Interacting at ReturnArch should return to Room3")
	_check(world.player.global_position.distance_to(Vector2(624, 224)) < 2.0,
		"Returning from Room6 should place Lily at from_room_6 (624, 224), got %s" % str(world.player.global_position))

	# Re-enter Room 6 for the full mastery trial.
	world.load_room("res://scenes/world/Room6.tscn", "from_room_3")
	await process_frame
	await process_frame
	await _wait_cooldown(world)
	room6 = world.current_room
	_check(room6 != null and room6.room_id == "room_6", "Expected Room6 reload")

	# 6. REQ-14-F2: Top bar banner, interior ShrineSign dialogue, non-overlapping interactables, zero RigidBody2D.
	var rigid_bodies: Array[Node] = []
	_find_rigid_bodies(room6, rigid_bodies)
	_check(rigid_bodies.is_empty(), "INV-4: Room6 must contain zero RigidBody2D nodes")
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == "הֵיכַל הַכּוֹכָבִים (ר מַחֲזִיר קֻבִּיּוֹת)",
		"Room6 banner text mismatch: '%s'" % world.room_hud.get_banner_text())

	var shrine_sign: Area2D = room6.get_node("ShrineSign")
	_check(absf(shrine_sign.position.x - room6.get_node("ReturnArch").position.x) >= 64.0,
		"ShrineSign and ReturnArch must be spaced clear so prompts never overlap")
	room6.shrine_sign.interact_zone.enter(world.player)
	await process_frame
	_check(room6.shrine_sign.prompt_root.visible, "ShrineSign prompt should appear when player approaches")
	root.push_input(_press_action_event("interact"))
	await process_frame
	_check(world.dialogue_box.is_open(), "Interacting at ShrineSign should open DialogueBox")
	_check(world.dialogue_box.get_current_text() == "זֶהוּ מִבְחַן רְשׁוּת לְאַלוּפוֹת קֻבִּיּוֹת הַכּוֹכָב! תָּמִיד אֶפְשָׁר לַחְזֹר לַשְּׁבִיל וּלְנַסּוֹת שׁוּב אַחַר כָּךְ.",
		"ShrineSign dialogue mismatch: '%s'" % world.dialogue_box.get_current_text())
	world.dialogue_box.close()
	room6.shrine_sign.interact_zone.exit(world.player)
	await process_frame

	# 7. REQ-14: Two-block drop-and-chime-recall puzzle with has_unicorn_dash == false.
	_check(gs.has_unicorn_dash == false, "Room6 puzzle test must run with has_unicorn_dash == false")
	var block_a = room6.get_node("StarBlockA")
	var block_b = room6.get_node("StarBlockB")
	var hat6 = room6.get_node("WizardHat")
	var wall1 = room6.get_node("MoonWall1")
	var wall2 = room6.get_node("MoonWall2")
	_check(block_a is CharacterBody2D and block_b is CharacterBody2D, "INV-4: StarBlocks must be CharacterBody2D")

	# 7a. Closed MoonWall1 must block WizardHat MagicZaps (dissipating as 'world' before crossing x=320).
	var wall_zap_reasons: Array[String] = []
	var wall_zap_scene := load("res://scenes/boss/MagicZap.tscn") as PackedScene
	var wall_zap = wall_zap_scene.instantiate()
	wall_zap.dissipated.connect(func(r: String) -> void: wall_zap_reasons.append(r))
	room6.add_child(wall_zap)
	wall_zap.direction = -1
	wall_zap.global_position = Vector2(356, 86)
	for _f in range(30):
		await physics_frame
		if not wall_zap_reasons.is_empty():
			break
	_check(wall_zap_reasons.size() == 1 and wall_zap_reasons[0] == "world",
		"Closed MoonWall1 must block MagicZap with reason 'world', got %s" % str(wall_zap_reasons))

	# 7b. Bare jump from floor (y=224) cannot reach Mid Ledge (y=160).
	world.player.place_at(Vector2(288, 224))
	for _f in range(3):
		await physics_frame
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	var min_y_bare := 224.0
	for _f in range(25):
		await physics_frame
		min_y_bare = minf(min_y_bare, world.player.global_position.y)
	var rel_j := InputEventAction.new()
	rel_j.action = "jump"
	rel_j.pressed = false
	Input.parse_input_event(rel_j)
	Input.flush_buffered_events()
	_check(min_y_bare > 160.0,
		"Bare jump from floor (y=224) must not reach Mid Ledge (y=160); reached y=%.1f" % min_y_bare)

	# 7b. Drop Block B off Upper Bridge (x=176, y=96) to floor (y=224), verify it lands on floor.
	block_b.global_position = Vector2(160, 96)
	for _f in range(45):
		await physics_frame
	_check(absf(block_b.global_position.y - 224.0) < 2.0,
		"Dropped StarBlockB should land on floor y=224, got y=%.1f" % block_b.global_position.y)

	# Adjacent StarBlockB on floor yields interact priority over ShrineSign and ReturnArch (and hides their prompts).
	block_b.global_position = Vector2(122, 224)
	world.player.place_at(Vector2(108, 224))
	room6.shrine_sign.interact_zone.enter(world.player)
	await physics_frame
	await process_frame
	_check(not room6.shrine_sign.prompt_root.visible, "ShrineSign prompt should hide when adjacent to unpinned StarBlockB")
	root.push_input(_press_action_event("interact"))
	await process_frame
	_check(not world.dialogue_box.is_open(), "Pressing interact next to StarBlockB at ShrineSign must not open sign dialogue")
	room6.shrine_sign.interact_zone.exit(world.player)

	block_b.global_position = Vector2(50, 224)
	world.player.place_at(Vector2(36, 224))
	await physics_frame
	await physics_frame
	room6.return_zone.enter(world.player)
	await process_frame
	_check(not room6.return_prompt_root.visible, "ReturnArch prompt should hide when adjacent to unpinned StarBlockB")
	root.push_input(_press_action_event("interact"))
	await process_frame
	await process_frame
	_check(world.current_room.room_id == "room_6", "Pressing interact next to StarBlockB at ReturnArch must not warp out of Room 6")
	room6.return_zone.exit(world.player)

	# Slide dropped Block B next to Mid Ledge and verify jump from on top of Block B (y=208) reaches y<=160.
	block_b.global_position = Vector2(288, 224)
	world.player.place_at(Vector2(288, 208))
	for _f in range(4):
		await physics_frame
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	var min_y_boosted := 208.0
	for _f in range(25):
		await physics_frame
		min_y_boosted = minf(min_y_boosted, world.player.global_position.y)
	Input.parse_input_event(rel_j)
	Input.flush_buffered_events()
	_check(min_y_boosted <= 160.0,
		"Jumping from dropped StarBlockB (y=208) should reach Mid Ledge (y=160); reached y=%.1f" % min_y_boosted)

	# 7b-2. Star-Ride mechanic: standing on displaced unpinned StarBlockA under Upper Bridge (exact 32px headroom)
	# warps Lily deterministically onto ResetPedestalA (352, 144) with zero leftover velocity and teleport SFX.
	var ride_events: Array = []
	world.player.star_ride_performed.connect(func(from_p: Vector2, to_p: Vector2) -> void:
		ride_events.append([from_p, to_p])
	)
	block_a.global_position = Vector2(304, 224)
	world.player.place_at(Vector2(304, 208))
	for _f in range(4):
		await physics_frame
	_check(world.player.get_standing_star_block() == block_a,
		"Player standing on StarBlockA should detect StarBlockA as floor collider")
	var sfx_node := root.get_node("SfxPlayer")
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(ride_events.size() == 1, "Star-Ride should emit star_ride_performed once, got %d" % ride_events.size())
	_check(world.player.global_position.distance_to(Vector2(352, 144)) < 2.0,
		"Star-Ride on StarBlockA should land Lily cleanly at (352, 144), got %s" % str(world.player.global_position))
	_check(sfx_node.last_played == "teleport", "Star-Ride should play teleport SFX, got '%s'" % sfx_node.last_played)
	for _f in range(6):
		await physics_frame
	_check(world.player.global_position.distance_to(Vector2(352, 144)) < 2.0 and world.player.velocity.length() < 1.0,
		"After Star-Ride under Upper Bridge (48px headroom), Lily must stay stable at (352, 144), got pos=%s vel=%s" % [str(world.player.global_position), str(world.player.velocity)])

	# Standing on a StarBlock that is already on its pedestal must NOT trigger Star-Ride.
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(ride_events.size() == 1, "Resetting while standing on an already-home StarBlock must not trigger Star-Ride")

	# Verify Lily is NOT stuck under Upper Bridge after Star-Riding onto ResetPedestalA: walking right must move freely!
	Input.action_press("move_right")
	for _f in range(12):
		await physics_frame
	Input.action_release("move_right")
	await physics_frame
	_check(world.player.global_position.x > 362.0,
		"Lily must be able to walk freely off ResetPedestalA after Star-Ride (not wedged under Upper Bridge), ended at %s" % str(world.player.global_position))

	# Mid-air above a displaced StarBlock must NOT trigger Star-Ride.
	block_b.global_position = Vector2(260, 224)
	world.player.place_at(Vector2(260, 192))
	await physics_frame
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(ride_events.size() == 1, "Mid-air reset above a displaced StarBlock must not trigger Star-Ride")

	# 7c. Slide Block A onto MoonButton1 (464, 160) -> locks room_6:moon_1 and opens MoonWall1.
	block_a.global_position = Vector2(464, 160)
	for _f in range(4):
		await physics_frame
	_check(gs.is_moon_button_locked("room_6:moon_1"), "Sliding StarBlockA onto MoonButton1 should lock room_6:moon_1")
	_check(block_a.is_locked_on_button, "StarBlockA should be pinned on MoonButton1")
	_check(wall1.is_open, "MoonWall1 should open when room_6:moon_1 locks")

	# Standing on a LOCKED StarBlock must NOT trigger Star-Ride when pressing Reset Chime.
	world.player.place_at(Vector2(464, 144))
	for _f in range(4):
		await physics_frame
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(ride_events.size() == 1 and world.player.global_position.distance_to(Vector2(464, 144)) < 2.0,
		"Standing on locked StarBlockA must not trigger Star-Ride, got pos=%s" % str(world.player.global_position))

	# 7d. Press reset_chime (ר): recalls unpinned Block B to Upper Bridge (224, 96), keeps Block A pinned!
	world.player.place_at(Vector2(200, 96))
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(block_b.global_position.distance_to(Vector2(224, 96)) < 2.0,
		"Reset Chime should recall unpinned StarBlockB to (224, 96), got %s" % str(block_b.global_position))
	_check(block_a.is_locked_on_button and block_a.global_position.distance_to(Vector2(464, 160)) < 2.0,
		"Reset Chime must keep StarBlockA pinned on MoonButton1")
	_check(gs.is_moon_button_locked("room_6:moon_1"), "Reset Chime must never unlock room_6:moon_1")

	# Repeated reset_chime press is safe and never soft-locks.
	room6._unhandled_input(_press_action_event("reset_chime"))
	await physics_frame
	_check(gs.is_moon_button_locked("room_6:moon_1"), "Repeated Reset Chime must preserve room_6:moon_1")

	# 7d-2. Pressing R while pushing a block adjacent to its pedestal must NOT re-grab the reset block behind Lily.
	block_b.global_position = Vector2(252, 96)
	world.player.place_at(Vector2(238, 96))
	for _f in range(3):
		await physics_frame
	Input.action_press("interact")
	Input.action_press("move_right")
	for _f in range(4):
		await physics_frame
	_check(world.player.state == world.player.State.PUSH_PULL,
		"Player should be in PUSH_PULL before pressing Reset Chime")
	room6._unhandled_input(_press_action_event("reset_chime"))
	for _f in range(8):
		await physics_frame
	_check(world.player.state != world.player.State.PUSH_PULL,
		"Pressing Reset Chime while holding interact must not re-grab the reset StarBlock behind Lily")
	_check(block_b.global_position.distance_to(Vector2(224, 96)) < 2.0,
		"Reset StarBlockB must remain on its pedestal (224, 96) instead of being pulled/pushed behind Lily, got %s" % str(block_b.global_position))
	Input.action_release("move_right")
	Input.action_release("interact")
	await physics_frame

	# 7e. LowCeilingTiles (x=336..432) blocks jumping over zaps without Block B, and zap hit uses dizzy_poof without clearing moon_1.
	world.player.place_at(Vector2(380, 96))
	for _f in range(3):
		await physics_frame
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	var min_y_under_ceiling := 96.0
	for _f in range(15):
		await physics_frame
		min_y_under_ceiling = minf(min_y_under_ceiling, world.player.global_position.y)
	Input.parse_input_event(rel_j)
	Input.flush_buffered_events()
	_check(min_y_under_ceiling >= 87.0,
		"LowCeiling (y=72 at x=380) should cap Lily's jump feet at y>=88 (head at y=72), got y=%.1f" % min_y_under_ceiling)

	# Zap hit triggers dizzy_poof recovery back to safe spawn without clearing room_6:moon_1 (INV-1, AD-6).
	world.player.place_at(Vector2(390, 96))
	hat6._spawn_zap()
	var hit_poof := false
	for _f in range(90):
		await physics_frame
		if world.player.state == world.player.State.DIZZY_POOF:
			hit_poof = true
			break
	_check(hit_poof, "Unshielded MagicZap hit under LowCeiling should trigger DIZZY_POOF")
	for _f in range(50):
		await physics_frame
		if world.player.state != world.player.State.DIZZY_POOF:
			break
	_check(gs.is_moon_button_locked("room_6:moon_1"),
		"DIZZY_POOF recovery must preserve locked room_6:moon_1")

	# 7f. Physically push StarBlockB under LowCeilingTiles (x=336..432) onto MoonButton2 (464, 96) -> banishes WizardHat & opens MoonWall2.
	block_b.global_position = Vector2(328, 96)
	world.player.place_at(Vector2(314, 96))
	for _f in range(4):
		await physics_frame
	Input.action_press("interact")
	Input.action_press("move_right")
	for _f in range(180):
		await physics_frame
		if gs.is_moon_button_locked("room_6:moon_2"):
			break
	Input.action_release("move_right")
	Input.action_release("interact")
	await physics_frame
	_check(gs.is_moon_button_locked("room_6:moon_2"),
		"Physically pushing StarBlockB under LowCeilingTiles onto MoonButton2 should lock room_6:moon_2 (block_b=%s, player=%s)" % [str(block_b.global_position), str(world.player.global_position)])
	_check(block_b.is_locked_on_button, "StarBlockB should be pinned on MoonButton2")
	_check(hat6.is_dismissed, "Locking room_6:moon_2 should banish Room 6 WizardHat")
	_check(wall2.is_open, "MoonWall2 should open when room_6:moon_2 locks")

	# 8. REQ-15: Walk + jump over locked StarBlockB from left of MoonButton2 (442, 96) to reach StarTrailChest (584, 96).
	var chest6 = room6.get_node("StarTrailChest")
	_check(chest6 != null and not chest6.is_opened(), "StarTrailChest should start closed")
	world.player.place_at(Vector2(442, 96))
	for _f in range(4):
		await physics_frame
	Input.action_press("move_right")
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	var reached_chest := false
	for f in range(140):
		await physics_frame
		if f == 12:
			Input.parse_input_event(rel_j)
			Input.flush_buffered_events()
		if world.player.global_position.x >= 576.0 and absf(world.player.global_position.y - 96.0) < 4.0:
			reached_chest = true
			break
	Input.action_release("move_right")
	Input.parse_input_event(rel_j)
	Input.flush_buffered_events()
	_check(reached_chest,
		"Lily should climb over locked StarBlockB via real physics walk+jump to reach StarTrailChest (x=584, y=96), ended at %s" % str(world.player.global_position))
	chest6.interact_zone.enter(world.player)
	chest6.interact_zone._unhandled_input(_press_action_event("interact"))
	await process_frame
	_check(chest6.is_opened(), "Interacting at StarTrailChest should open it")
	_check(gs.unlocked_outfits.has("trail_stars"), "Opening StarTrailChest should unlock trail_stars")
	_check(gs.opened_chests.get("room_6:star_trail_chest", false) == true, "GameState should persist opened StarTrailChest")
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == "פָּתַרְתְּ אֶת מִבְחַן הַכּוֹכָבִים! קִבַּלְתְּ שֹׁבֶל כּוֹכָבִים מְנַצְנֵץ לְמַרְאַת הַקְּסָמִים!",
		"StarTrailChest dialogue mismatch: '%s'" % world.dialogue_box.get_current_text())
	world.dialogue_box.close()
	chest6.interact_zone.exit(world.player)
	await process_frame

	# Reload Room 6 -> chest remains opened, WizardHat remains dismissed, buttons stay locked, MoonWalls stay gone.
	world.load_room("res://scenes/world/Room6.tscn", "from_room_3")
	await process_frame
	await process_frame
	_check(world.current_room.get_node("StarTrailChest").is_opened(), "Reloaded StarTrailChest should remain opened")
	_check(world.current_room.get_node("WizardHat").is_dismissed, "Reloaded Room6 WizardHat should remain dismissed")
	_check(world.current_room.get_node("MoonButton1").is_locked and world.current_room.get_node("MoonButton2").is_locked,
		"Reloaded Room6 MoonButton1 and MoonButton2 should remain locked")
	_check(world.current_room.get_node_or_null("MoonWall1") == null and world.current_room.get_node_or_null("MoonWall2") == null,
		"Reloaded Room6 MoonWall1 and MoonWall2 should remain gone")

	# Return to Room 1 Dress-Up Mirror -> trail_id row is now visible and equips SparkleTrail live.
	world.load_room("res://scenes/world/Room1.tscn", "start")
	await process_frame
	await process_frame
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame
	var mirror1 = world.current_room.get_node("DressUpMirror")
	mirror1.interact_zone.enter(world.player)
	mirror1.interact_zone._unhandled_input(_press_action_event("interact"))
	_check(world.dress_up_panel.is_open(), "Room 1 DressUpPanel should open")
	_check(world.dress_up_panel._option_buttons.has("trail_id"),
		"DressUpPanel should show trail_id row after earning trail_stars")

	var clicked_stars := false
	for btn in world.dress_up_panel._option_buttons.get("trail_id", []):
		var b := btn as Button
		if String(b.get_meta("outfit_id", "")) == "trail_stars":
			b.pressed.emit()
			clicked_stars = true
			break
	_check(clicked_stars, "Should find and click trail_stars button in DressUpPanel")
	var trail := world.player.get_node("SparkleTrail") as GPUParticles2D
	_check(gs.equipped_outfit.get("trail_id") == "trail_stars" and trail.visible and trail.emitting,
		"Equipping trail_stars at Mirror should activate SparkleTrail live on Player")

	world.dress_up_panel.close()
	mirror1.interact_zone.exit(world.player)
	world.queue_free()
	await process_frame
