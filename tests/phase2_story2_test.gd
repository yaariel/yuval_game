extends SceneTree
## Phase 2 Story 2 headless integration + real-physics test suite.
## Covers REQ-07, REQ-07-F1, REQ-08, REQ-08-F1, REQ-09, REQ-09-F1, REQ-10, REQ-10-F1, and INV-1..INV-5.

var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)


func _action_event(action: String, pressed: bool) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	return ev


func _has_rigid_body(node: Node) -> bool:
	if node is RigidBody2D:
		return true
	for child in node.get_children():
		if _has_rigid_body(child):
			return true
	return false


func _has_wizard_hat(node: Node) -> bool:
	if node.name.contains("WizardHat") or node.is_in_group("wizard_hat"):
		return true
	var scr = node.get_script()
	if scr != null and String(scr.resource_path).ends_with("WizardHat.gd"):
		return true
	for child in node.get_children():
		if _has_wizard_hat(child):
			return true
	return false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var gs = root.get_node_or_null("GameState")
	var sfx = root.get_node_or_null("SfxPlayer")
	var sm = root.get_node_or_null("SaveManager")
	_check(gs != null and sfx != null and sm != null, "Autoloads GameState, SfxPlayer, SaveManager must exist")
	if gs == null or sfx == null or sm == null:
		_finish()
		return

	sm.auto_save_enabled = false
	gs.reset_for_tests()

	# 1. Verify project.godot layer 8 (light_device) and 5-button / 9-action ceiling (INV-2).
	_check(String(ProjectSettings.get_setting("layer_names/2d_physics/layer_8", "")) == "light_device",
		"project.godot must define 2d_physics/layer_8 = 'light_device'")
	var custom_actions := []
	for a in InputMap.get_actions():
		var s := String(a)
		if not s.begins_with("ui_"):
			custom_actions.append(s)
	_check(custom_actions.size() == 9,
		"INV-2: Custom InputMap must remain strictly 9 actions, got %d" % custom_actions.size())

	# 2. Verify all new vocalized Hebrew localization keys resolve cleanly (INV-3) and are spoiler-free.
	var new_keys := [
		"CAVERN1_BANNER", "CAVERN2_BANNER", "CAVERN3_BANNER",
		"CAVERN4_PREVIEW_PROMPT", "CAVERN4_PREVIEW_SIGN",
		"MAP_BIOME_CAVERNS", "MAP_ROOM_CAVERN_1", "MAP_ROOM_CAVERN_2", "MAP_ROOM_CAVERN_3",
		"OUTFIT_PALETTE_CRYSTAL", "OUTFIT_PALETTE_AURORA",
		"CHEST_CRYSTAL_FOUND", "CHEST_AURORA_FOUND",
	]
	for k in new_keys:
		var text := Loc.tr_safe(k)
		_check(not text.is_empty() and text != k, "INV-3: Missing Hebrew translation for key '%s'" % k)
		_check(not text.contains("פגסוס") and not text.contains("פֶּגָסוּס") and not text.contains("קוסם") and not text.contains("קוֹסֵם"),
			"Story 2 signage must not contain Pegasus/WizardHat spoilers in '%s': %s" % [k, text])

	# 3. Standalone unit/physics tests for REQ-07-F1 (5-bounce cap), REQ-09 (multi-emitter ref-counting),
	#    and REQ-09-F1 (doorway overlap safety for StarBlock).
	await _test_five_bounce_loop_and_multi_emitter()

	# 4. Boot World in Room 5 with Unicorn Dash unlocked to test full Room 5 -> Cavern 1 -> Cavern 2 -> Cavern 3 flow.
	gs.reset_for_tests()
	gs.intro_played = true
	gs.room2_tutorial_played = true
	gs.cavern1_tutorial_played = true
	gs.unlock_ability("unicorn_dash")

	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	_check(world_scene != null, "Failed to load World.tscn")
	if world_scene == null:
		_finish()
		return
	var world = world_scene.instantiate()
	world.show_title_on_ready = false
	world.initial_room_path = "res://scenes/world/Room5.tscn"
	world.initial_spawn_name = "from_room_4"
	root.add_child(world)
	await process_frame
	await process_frame
	await physics_frame

	var player = world.player
	_check(player.collision_layer == 2 and player.collision_mask == 101,
		"Player collision_layer (2) and collision_mask (101) must remain unchanged")
	_check(world.current_room.room_id == "room_5", "Expected initial room_5")

	# REQ-10: Room 5 has no signpost; elevated Fairy Arch is interactive (ק) rather than automatic.
	var room5 = world.current_room
	_check(room5.get_node_or_null("CrystalCavernsSign") == null,
		"Room5 CrystalCavernsSign should be removed")

	var fairy_prompt = room5.get_node("FairyArchVisual/PromptRoot")
	var r5_bounds: Rect2 = Rect2(room5.camera_bounds)
	var fp_rect := Rect2(fairy_prompt.global_position, fairy_prompt.size)
	_check(r5_bounds.encloses(fp_rect),
		"Room5 FairyArchVisual/PromptRoot %s must stay inside camera_bounds %s" % [str(fp_rect), str(r5_bounds)])
	_check(not fairy_prompt.visible, "Room5 FairyArchVisual/PromptRoot must start hidden until Lily stands at the arch")

	# Verify Lily can jump up Room 5's one-way ledges (row 12 -> row 10) to the elevated Fairy Arch:
	# touching the arch does NOT auto-teleport; it reveals PromptRoot and pressing interact (ק) teleports to room_1!
	world._transition_cooldown = 0.0
	player.place_at(Vector2(656.0, 224.0))
	await physics_frame
	Input.action_press("jump")
	for _r5j1 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _r5s1 in range(18):
		await physics_frame
	_check(player.global_position.y <= 194.0 and player.is_on_floor(),
		"Room5: Lily must reach FairyArch step-up ledge row 12 (y=%.1f)" % player.global_position.y)
	Input.action_press("move_right")
	Input.action_press("jump")
	for _r5j2 in range(42):
		await physics_frame
		if _r5j2 == 26:
			Input.action_release("jump")
		if player.global_position.x >= 722.0 and player.is_on_floor():
			break
	Input.action_release("jump")
	Input.action_release("move_right")
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame
	_check(world.current_room.room_id == "room_5",
		"Room5: Standing at interactive Fairy Arch must NOT auto-teleport before interact is pressed")
	_check(fairy_prompt.visible,
		"Room5: Standing at elevated Fairy Arch must show PromptRoot")
	room5._unhandled_input(_action_event("interact", true))
	await process_frame
	await process_frame
	_check(world.current_room.room_id == "room_1",
		"Room5: Pressing interact at elevated Fairy Arch must transition to room_1 (got %s)" % world.current_room.room_id)

	# Verify Room 1's lit Fairy Arch portal returns Lily to Room 5 on `interact` (ק)!
	var r1_room = world.current_room
	var r1_arch_prompt = r1_room.get_node("FairyArchLandmark/PromptRoot")
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame
	_check(r1_arch_prompt.visible, "Room1 lit FairyArchLandmark must show return prompt when Lily stands at it")
	# Story 5 / REQ-19-F3: Room 1's Dress-Up Mirror keeps its own MIRROR_PROMPT (ק) key.
	var r1_dress_mirror = r1_room.get_node("DressUpMirror")
	_check(r1_dress_mirror.prompt_label.text == Loc.tr_safe("MIRROR_PROMPT")
		and r1_dress_mirror.prompt_label.text != Loc.tr_safe("CRYSTAL_MIRROR_PROMPT"),
		"REQ-19-F3: Room1 DressUpMirror must keep MIRROR_PROMPT (got '%s')" % r1_dress_mirror.prompt_label.text)
	world._transition_cooldown = 0.0
	r1_room._unhandled_input(_action_event("interact", true))
	await process_frame
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "room_5" and player.global_position.distance_to(world.current_room.get_spawn_position("from_fairy_arch")) < 2.0,
		"Room1 FairyArchLandmark interact must teleport Lily back to Room5 Spawns/from_fairy_arch (room=%s, pos=%s)" % [world.current_room.room_id, str(player.global_position)])
	room5 = world.current_room
	var exit_to_c1 = room5.get_node_or_null("ExitToCavern1")
	_check(exit_to_c1 != null, "Room5 must have ExitToCavern1")
	world._transition_cooldown = 0.0
	player.place_at(Vector2(620.0, 224.0))
	player.facing = 1
	Input.action_press("move_right")
	for _walk_f in range(130):
		await physics_frame
		if world.current_room.room_id != "room_5":
			break
	Input.action_release("move_right")
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame

	# === CAVERN 1 ===
	_check(world.current_room.room_id == "cavern_1", "Exiting Room5 rightwards must load cavern_1")
	var c1 = world.current_room
	_check(not _has_rigid_body(c1), "INV-4: Cavern1 must contain zero RigidBody2D")
	_check(not _has_wizard_hat(c1), "Cavern1 must contain zero WizardHat spoilers")
	_check(world.room_hud.get_banner_text() == Loc.tr_safe("CAVERN1_BANNER"), "RoomHud must show CAVERN1_BANNER")

	# REQ-07: Cavern 1 uses a single purposeful PuzzleEmitter that passes through the crystal-glass
	# one-way ledge (row 11, y=176) to Mirror1 (296, 216) and reflects left to the plinth (x=224).
	# Initial spawn (from_room_5 at x=40) stays shimmer-free; walking into the reflected beam shimmers Lily without blocking.
	_check(c1.get_node_or_null("EntryEmitter") == null, "Cavern1 should use a single unified PuzzleEmitter")
	_check(not player.is_beam_shimmering() and player.modulate == Color.WHITE,
		"Cavern1: Entry spawn from_room_5 must start shimmer-free (modulate=%s)" % str(player.modulate))
	var puzzle_emitter = c1.get_node("PuzzleEmitter")
	_check(puzzle_emitter.beam_points.size() >= 3 and puzzle_emitter.bounce_count == 1,
		"REQ-07: PuzzleEmitter must pass through OneWayLedges (y=176) to reach Mirror1 and reflect (pts=%d, bounces=%d)" % [puzzle_emitter.beam_points.size(), puzzle_emitter.bounce_count])
	var puzzle_end: Vector2 = puzzle_emitter.beam_points[puzzle_emitter.beam_points.size() - 1]
	_check(puzzle_end.x >= 208.0 and absf(puzzle_end.y - 216.0) < 2.0,
		"Cavern1: PuzzleEmitter initial reflection must stop inside Cavern1 at plinth (got end=%s)" % str(puzzle_end))

	# Stand inside PuzzleEmitter's horizontal reflection (x=256, y=224) -> shimmer activates, beam stays unbroken to plinth!
	player.place_at(Vector2(256.0, 224.0))
	await physics_frame
	await physics_frame
	_check(player.is_beam_shimmering() and player.modulate != Color.WHITE,
		"REQ-07: Standing inside PuzzleEmitter beam must enable Lily's visual shimmer tint")
	var puzzle_end_with_player: Vector2 = puzzle_emitter.beam_points[puzzle_emitter.beam_points.size() - 1]
	_check(absf(puzzle_end_with_player.x - puzzle_end.x) < 2.0 and absf(puzzle_end_with_player.y - 216.0) < 2.0,
		"REQ-07: PuzzleEmitter beam must pass unbroken through Lily to plinth (got end=%s)" % str(puzzle_end_with_player))

	# Stand on the crystal-glass one-way ledge (row 11, y=176) off the vertical beam -> shimmer clears and modulate returns to Color.WHITE.
	player.place_at(Vector2(268.0, 176.0))
	await physics_frame
	await physics_frame
	_check(not player.is_beam_shimmering() and player.modulate == Color.WHITE,
		"REQ-07: Leaving beam must clear Lily's visual shimmer and restore Color.WHITE")

	# REQ-10: FlightTeaseChest sits high on ceiling alcove (y=80), unreachable by single jump from y=176 ledge (~57px).
	var tease_chest = c1.get_node("FlightTeaseChest")
	_check(tease_chest != null and tease_chest.global_position.y <= 84.0,
		"REQ-10: Cavern1 FlightTeaseChest must sit on high ceiling alcove (y<=84)")

	# REQ-08-F1: Walking into Mirror1 or pressing interact does NOT move or flip it.
	var mirror1 = c1.get_node("Mirror1")
	var m1_start_pos: Vector2 = mirror1.global_position
	var m1_start_angle: int = mirror1.angle_state
	_check(m1_start_angle == 0, "Cavern1 Mirror1 should start at `/` (0)")
	var sun_crystal1 = c1.get_node("SunCrystal1")
	var sun_door1 = c1.get_node("SunDoor1")
	_check(not sun_crystal1.is_lit and not sun_door1.is_open, "Cavern1 SunDoor1 must start closed")

	player.place_at(Vector2(276.0, 224.0))
	player.facing = 1
	Input.action_press("move_right")
	Input.action_press("interact")
	for _i in range(15):
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("interact")
	_check(mirror1.global_position == m1_start_pos and mirror1.angle_state == m1_start_angle,
		"REQ-08-F1: Walking/interacting with CrystalMirror must never move or flip it")

	# REQ-08: Standing on top of Mirror1 and dashing horizontally must NOT flip it or abort the dash.
	var angle_before_top_dash: int = mirror1.angle_state
	player.place_at(Vector2(mirror1.global_position.x, mirror1.global_position.y - 8.0))
	player.facing = 1
	await physics_frame
	await physics_frame
	_check(player.is_on_floor(), "Lily should stand solidly on top of Mirror1 before horizontal dash")
	Input.action_press("dash")
	for f in range(12):
		await physics_frame
		if f == 1:
			Input.action_release("dash")
	_check(mirror1.angle_state == angle_before_top_dash,
		"REQ-08: Dashing horizontally from on top of CrystalMirror must not flip it")
	_check(player.global_position.x > mirror1.global_position.x + 12.0,
		"REQ-08: Dashing horizontally from on top of CrystalMirror must not abort dash (player.x=%.1f)" % player.global_position.x)

	# REQ-08 & REQ-09: Unicorn-Dash into Mirror1 flips it once, plays chime, bounce-stops Lily,
	# and lights SunCrystal1 -> opens SunDoor1!
	sfx.last_played = ""
	player.place_at(Vector2(268.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f in range(14):
		await physics_frame
		if f == 1:
			Input.action_release("dash")
	_check(mirror1.angle_state == 1,
		"REQ-08: Unicorn Dash into Mirror1 must flip angle_state to `\\` (1) exactly once")
	_check(not mirror1.try_flip_from_dash(player._dash_id),
		"REQ-08: Duplicate dash_id must not double-flip CrystalMirror")
	_check(sfx.last_played == "chime", "REQ-08: Flipping CrystalMirror must play chime SFX")
	_check(player.global_position.x < mirror1.global_position.x,
		"REQ-08: Lily must bounce-stop cleanly without overshooting Mirror1 (player.x=%.1f, mirror.x=%.1f)" % [player.global_position.x, mirror1.global_position.x])
	_check(is_zero_approx(player.velocity.x),
		"REQ-08: Bounce-stop must zero Lily's horizontal velocity, got %.2f" % player.velocity.x)
	await physics_frame
	_check(sun_crystal1.is_lit and sun_door1.is_open,
		"REQ-09: Routing beam onto SunCrystal1 must immediately open SunDoor1")
	await _test_story5_cavern1_readability(world, player, mirror1, puzzle_emitter, sun_crystal1, sun_door1)

	# Verify a second Unicorn Dash after cooldown toggles Mirror1 back to `/` (0), then dash once more to re-open.
	player.place_at(Vector2(268.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f2 in range(14):
		await physics_frame
		if f2 == 1:
			Input.action_release("dash")
	_check(mirror1.angle_state == 0, "REQ-08: Second Unicorn Dash must toggle Mirror1 back to `/` (0)")
	player.place_at(Vector2(268.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f3 in range(14):
		await physics_frame
		if f3 == 1:
			Input.action_release("dash")
	await physics_frame
	_check(mirror1.angle_state == 1 and sun_door1.is_open, "REQ-08: Third Unicorn Dash must re-open SunDoor1")

	# REQ-09-F1: Stand Lily inside open SunDoor1 doorway and cut the beam -> SunDoor1 must NOT entomb her!
	player.place_at(Vector2(sun_door1.global_position.x, 224.0))
	await physics_frame
	mirror1.angle_state = 0
	await physics_frame
	await physics_frame
	_check(not sun_crystal1.is_lit, "Flipping Mirror1 away must unlight SunCrystal1")
	_check(sun_door1.is_pending_close() and not sun_door1.is_solid_blocking(),
		"REQ-09-F1: SunDoor1 must defer solid re-enable while Lily occupies doorway")
	# Re-lighting SunCrystal1 while in _pending_close must cancel pending close and keep door open after Lily leaves.
	mirror1.angle_state = 1
	await physics_frame
	await physics_frame
	_check(not sun_door1.is_pending_close() and sun_door1.is_open,
		"REQ-09-F1: Re-lighting SunCrystal1 during pending close must cancel pending close")
	player.place_at(Vector2(sun_door1.global_position.x + 32.0, 224.0))
	await physics_frame
	await physics_frame
	_check(sun_door1.is_open and not sun_door1.is_solid_blocking(),
		"REQ-09-F1: SunDoor1 must stay open after Lily exits when re-lit")
	# Now re-enter doorway, cut beam, and exit -> SunDoor1 snaps shut cleanly!
	player.place_at(Vector2(sun_door1.global_position.x, 224.0))
	await physics_frame
	mirror1.angle_state = 0
	await physics_frame
	await physics_frame
	player.place_at(Vector2(sun_door1.global_position.x + 32.0, 224.0))
	await physics_frame
	await physics_frame
	_check(not sun_door1.is_open and sun_door1.is_solid_blocking(),
		"REQ-09-F1: SunDoor1 must snap shut once Lily leaves doorway")

	# REQ-10-F1: Press grounded R behind closed SunDoor1 and verify real-physics walkable return over one-way ledges.
	c1._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	player.place_at(Vector2(560.0, 224.0))
	await physics_frame
	# Jump onto right-side one-way ledge row 11 (y=176), then row 8 (y=128), then walk left through col 31 drop to x < 496.
	Input.action_press("jump")
	for _j1 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _s1 in range(20):
		await physics_frame
	_check(player.global_position.y <= 178.0 and player.is_on_floor(),
		"REQ-10-F1: Lily must reach Cavern1 return ledge row 11 (y=%.1f, floor=%s)" % [player.global_position.y, str(player.is_on_floor())])
	Input.action_press("jump")
	for _j2 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _s2 in range(20):
		await physics_frame
	_check(player.global_position.y <= 130.0 and player.is_on_floor(),
		"REQ-10-F1: Lily must reach Cavern1 return ledge row 8 (y=%.1f, floor=%s)" % [player.global_position.y, str(player.is_on_floor())])
	Input.action_press("move_left")
	for _wl in range(60):
		await physics_frame
	Input.action_release("move_left")
	for _drop in range(30):
		await physics_frame
	_check(player.global_position.x < sun_door1.global_position.x - 16.0 and player.is_on_floor(),
		"REQ-10-F1: Real-physics return behind closed Cavern1 SunDoor1 must reach main hall left of door (x=%.1f)" % player.global_position.x)

	# Advance to Cavern 2.
	world._transition_cooldown = 0.0
	c1.get_node("ExitToCavern2")._on_body_entered(player)
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame

	# === CAVERN 2 ===
	_check(world.current_room.room_id == "cavern_2", "Exiting Cavern1 rightwards must load cavern_2")
	var c2 = world.current_room
	_check(not _has_rigid_body(c2), "INV-4: Cavern2 must contain zero RigidBody2D")
	_check(not _has_wizard_hat(c2), "Cavern2 must contain zero WizardHat spoilers")
	var c2_door_chest = c2.get_node("SunDoorChest")
	var c2_door_exit = c2.get_node("SunDoorExit")
	_check(not c2_door_chest.is_open and not c2_door_exit.is_open,
		"Cavern2 CrackedWall must block HallEmitter so both SunDoors start closed")

	# Dash through Cavern2CrackedWall -> beam hits MirrorToggle (/) -> UpperMirror (\), which reflects left
	# until Lily climbs onto the upper balcony and dashes UpperMirror to `/`!
	player.place_at(Vector2(136.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f in range(16):
		await physics_frame
		if f == 1:
			Input.action_release("dash")
	await physics_frame
	await physics_frame
	_check(gs.is_wall_shattered("cavern_2:prism_wall"), "Cavern2CrackedWall must shatter and persist in GameState")
	_check(not c2_door_chest.is_open and not c2_door_exit.is_open,
		"Shattering Cavern2CrackedWall must keep SunDoorChest closed until UpperMirror is dashed")

	# REQ-10: Climb Cavern 2 step-up ledges (row 12 -> row 9 -> row 8 balcony across UpperMirror)
	# via real physics, dash UpperMirror from the balcony to open SunDoorChest, walk to MidCavernChest,
	# and press interact to unlock palette_crystal!
	var mid_chest = c2.get_node("MidCavernChest")
	var c2_upper_mirror = c2.get_node("UpperMirror")
	player.place_at(Vector2(232.0, 224.0))
	player.facing = 1
	await physics_frame
	# Jump onto row 12 ledge (y=192).
	Input.action_press("jump")
	for _c2_j1 in range(24):
		await physics_frame
	Input.action_release("jump")
	for _c2_s1 in range(18):
		await physics_frame
	_check(player.global_position.y <= 194.0 and player.is_on_floor(),
		"REQ-10: Lily must reach Cavern2 row 12 ledge via real-physics jump (y=%.1f)" % player.global_position.y)
	# Jump onto row 9 ledge (y=144).
	Input.action_press("jump")
	for _c2_j2 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _c2_s2 in range(20):
		await physics_frame
	_check(player.global_position.y <= 146.0 and player.is_on_floor(),
		"REQ-10: Lily must reach Cavern2 row 9 ledge via real-physics jump (y=%.1f)" % player.global_position.y)
	# Walk to the right edge of row 9 (x~266), jump up, and air-dash right into UpperMirror (296, 120)
	# to flip it to `/` and open SunDoorChest!
	player.facing = 1
	Input.action_press("move_right")
	for _um_walk in range(30):
		await physics_frame
		if player.global_position.x >= 264.0:
			break
	Input.action_release("move_right")
	Input.action_press("jump")
	for _um_j in range(18):
		await physics_frame
		if _um_j == 4:
			Input.action_release("jump")
			Input.action_press("dash")
		elif _um_j == 6:
			Input.action_release("dash")
	for _um_land in range(30):
		await physics_frame
		if player.is_on_floor():
			break
	await physics_frame
	_check(c2_upper_mirror.angle_state == 0 and c2_door_chest.is_open and not c2_door_exit.is_open,
		"Air-dashing Cavern2 UpperMirror to `/` must open SunDoorChest while SunDoorExit stays closed")
	# Now climb/jump right across UpperMirror onto row 8 balcony (y=128) and walk through open SunDoorChest to MidCavernChest.
	if player.global_position.y > 146.0:
		player.place_at(Vector2(240.0, 144.0))
		await physics_frame
	Input.action_press("move_right")
	Input.action_press("jump")
	for _c2_j3 in range(24):
		await physics_frame
	Input.action_release("jump")
	for _c2_walk in range(135):
		await physics_frame
		if player.global_position.x >= 486.0 and absf(player.global_position.y - 128.0) < 2.0:
			break
	Input.action_release("move_right")
	for _c2_settle_chest in range(10):
		await physics_frame
	_check(player.global_position.x >= 470.0 and absf(player.global_position.y - 128.0) < 2.0 and player.is_on_floor(),
		"REQ-10: Lily must reach Cavern2 MidCavernChest on upper balcony via real-physics platforming (pos=%s)" % str(player.global_position))
	mid_chest._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(gs.is_chest_opened("cavern_2:crystal_palette_chest"), "MidCavernChest must persist opened in GameState")
	_check(gs.unlocked_outfits.has("palette_crystal"), "MidCavernChest must unlock palette_crystal")
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame

	# REQ-10-F1 + baffle guard: Behind Cavern2 SunDoorChest, press grounded R and attempt to jump + air-dash
	# right off the balcony toward SunDoorExit's return gap -> solid col 36 baffle must block sequence-break
	# and drop Lily cleanly onto the main hall floor (y=224, left of SunDoorExit).
	c2._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	Input.action_press("move_right")
	for _c2_drop in range(38):
		await physics_frame
		if _c2_drop == 22:
			Input.action_press("jump")
		elif _c2_drop == 28:
			Input.action_release("jump")
			Input.action_press("dash")
		elif _c2_drop == 30:
			Input.action_release("dash")
	Input.action_release("move_right")
	for _c2_settle in range(60):
		await physics_frame
		if player.is_on_floor():
			break
	_check(absf(player.global_position.y - 224.0) < 2.0 and player.global_position.x < c2_door_exit.global_position.x - 16.0 and player.is_on_floor(),
		"REQ-10-F1: Cavern2 balcony baffle must prevent skipping SunDoorExit and drop Lily to main hall (pos=%s)" % str(player.global_position))

	# Verify dashing AWAY while flush against a CrystalMirror does NOT flip it behind Lily.
	var c2_toggle = c2.get_node("MirrorToggle")
	player.place_at(Vector2(280.0, 192.0))
	player.facing = -1
	await physics_frame
	Input.action_press("dash")
	for _away_f in range(10):
		await physics_frame
		if _away_f == 1:
			Input.action_release("dash")
	await physics_frame
	_check(c2_toggle.angle_state == 0 and player.global_position.x < 260.0,
		"Dashing away from flush CrystalMirror must not flip it behind Lily (angle=%d, x=%.1f)" % [c2_toggle.angle_state, player.global_position.x])

	# Dash MirrorToggle head-on on the one-way ledge -> toggles beam down to LowerMirror (`/` initially),
	# closing SunDoorChest while SunDoorExit stays closed until LowerMirror is dashed to `\`.
	var c2_lower_mirror = c2.get_node("LowerMirror")
	# Story 5: LowerMirror's prompt panel must sit clear above MirrorToggle and inside Cavern2 camera_bounds.
	var c2_lower_prompt: Rect2 = c2_lower_mirror.get_node("PromptRoot/PromptPanel").get_global_rect()
	var c2_toggle_rect := Rect2(c2.get_node("MirrorToggle").global_position - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
	_check(not c2_lower_prompt.intersects(c2_toggle_rect) and Rect2(c2.camera_bounds).encloses(c2_lower_prompt),
		"Story 5: Cavern2 LowerMirror prompt %s must not cover MirrorToggle %s and must stay in camera_bounds" % [str(c2_lower_prompt), str(c2_toggle_rect)])
	player.place_at(Vector2(268.0, 192.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f in range(14):
		await physics_frame
		if f == 1:
			Input.action_release("dash")
	await physics_frame
	await physics_frame
	_check(not c2_door_chest.is_open and not c2_door_exit.is_open,
		"Flipping Cavern2 MirrorToggle must close SunDoorChest while SunDoorExit waits for LowerMirror")

	# Dash LowerMirror head-on on the main floor -> flips to `\` -> lights SunCrystalExit -> opens SunDoorExit!
	player.place_at(Vector2(268.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for _lm_f in range(14):
		await physics_frame
		if _lm_f == 1:
			Input.action_release("dash")
	await physics_frame
	await physics_frame
	_check(c2_lower_mirror.angle_state == 1 and not c2_door_chest.is_open and c2_door_exit.is_open,
		"Flipping Cavern2 LowerMirror to `\\` must open SunDoorExit while SunDoorChest stays closed")

	# REQ-10-F1: Behind Cavern2 SunDoorExit (even after flipping beam away so door closes), grounded R + real-physics return over ledges works!
	c2_toggle.angle_state = 0
	await physics_frame
	await physics_frame
	_check(not c2_door_exit.is_open, "Cavern2 SunDoorExit should close when MirrorToggle flips back")
	player.place_at(Vector2(656.0, 224.0))
	await physics_frame
	c2._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	Input.action_press("jump")
	for _j1 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _s1 in range(20):
		await physics_frame
	_check(player.global_position.y <= 178.0 and player.is_on_floor(),
		"REQ-10-F1: Lily must reach Cavern2 exit return ledge row 11 (y=%.1f)" % player.global_position.y)
	Input.action_press("jump")
	for _j2 in range(28):
		await physics_frame
	Input.action_release("jump")
	for _s2 in range(20):
		await physics_frame
	_check(player.global_position.y <= 130.0 and player.is_on_floor(),
		"REQ-10-F1: Lily must reach Cavern2 exit return ledge row 8 (y=%.1f)" % player.global_position.y)
	Input.action_press("move_left")
	for _wl in range(55):
		await physics_frame
	Input.action_release("move_left")
	for _drop in range(30):
		await physics_frame
	_check(player.global_position.x < c2_door_exit.global_position.x - 16.0 and player.is_on_floor(),
		"REQ-10-F1: Real-physics return behind closed Cavern2 SunDoorExit must reach main hall left of door (x=%.1f)" % player.global_position.x)

	# Advance to Cavern 3.
	world._transition_cooldown = 0.0
	c2.get_node("ExitToCavern3")._on_body_entered(player)
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame

	# === CAVERN 3 ===
	_check(world.current_room.room_id == "cavern_3", "Exiting Cavern2 rightwards must load cavern_3")
	var c3 = world.current_room
	_check(not _has_rigid_body(c3), "INV-4: Cavern3 must contain zero RigidBody2D")
	_check(not _has_wizard_hat(c3), "Cavern3 must contain zero WizardHat spoilers")
	var c3_emitter = c3.get_node("CrossingEmitter")
	var c3_block = c3.get_node("StarBlock1")
	var c3_button = c3.get_node("MoonButton1")
	var c3_mirror = c3.get_node("MirrorC3")
	var c3_door = c3.get_node("SunDoorC3")
	var c3_crystal = c3.get_node("SunCrystalC3")

	# Initially StarBlock1 blocks CrossingEmitter's vertical beam at y=144..160!
	var c3_end: Vector2 = c3_emitter.beam_points[c3_emitter.beam_points.size() - 1]
	_check(c3_end.y <= 150.0,
		"REQ-07/REQ-10: Cavern3 StarBlock1 must block CrossingEmitter vertical beam (got end y=%.1f)" % c3_end.y)
	_check(not c3_door.is_open, "Cavern3 SunDoorC3 must start closed")

	# REQ-07: Verify closed MoonWall1 blocks CrossingEmitter's reflected beam before MoonButton1 locks!
	c3_block.global_position = Vector2(200.0, 160.0)
	c3_mirror.angle_state = 1
	await physics_frame
	await physics_frame
	var mw_end: Vector2 = c3_emitter.beam_points[c3_emitter.beam_points.size() - 1]
	_check(mw_end.x <= 472.0 and not c3_crystal.is_lit and not c3_door.is_open,
		"REQ-07: Closed MoonWall1 must block CrossingEmitter beam before MoonButton1 locks (end_x=%.1f)" % mw_end.x)
	c3_mirror.angle_state = 0
	c3_block.global_position = Vector2(248.0, 160.0)
	await physics_frame
	await physics_frame

	# Climb Cavern 3 step-up ledges (row 12 -> row 10) via real physics and push StarBlock1 onto MoonButton1!
	player.place_at(Vector2(128.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("jump")
	for _c3_j1 in range(24):
		await physics_frame
	Input.action_release("jump")
	for _c3_s1 in range(18):
		await physics_frame
	_check(player.global_position.y <= 194.0 and player.is_on_floor(),
		"REQ-10: Lily must reach Cavern3 row 12 step-up ledge via real-physics jump (y=%.1f)" % player.global_position.y)
	Input.action_press("move_right")
	Input.action_press("jump")
	for _c3_j2 in range(26):
		await physics_frame
	Input.action_release("jump")
	for _c3_s2 in range(25):
		await physics_frame
		if player.global_position.x >= 184.0 and player.is_on_floor():
			break
	Input.action_release("move_right")
	for _c3_settle_top in range(8):
		await physics_frame
	_check(absf(player.global_position.y - 160.0) < 2.0 and player.is_on_floor(),
		"REQ-10: Lily must reach Cavern3 row 10 one-way bridge via real-physics platforming (pos=%s)" % str(player.global_position))
	# Walk right until adjacent to StarBlock1, then hold interact + move_right to push it onto MoonButton1!
	Input.action_press("move_right")
	for _c3_approach in range(60):
		await physics_frame
		if player.has_adjacent_star_block():
			break
	Input.action_press("interact")
	for _c3_push in range(140):
		await physics_frame
		if c3_button.is_locked:
			break
	Input.action_release("move_right")
	Input.action_release("interact")
	await physics_frame
	await physics_frame
	_check(c3_button.is_locked and gs.is_moon_button_locked("cavern_3:beam_clear_moon"),
		"REQ-10: Pushing StarBlock1 onto MoonButton1 via real physics must permanently lock cavern_3:beam_clear_moon")
	await physics_frame
	var c3_end_cleared: Vector2 = c3_emitter.beam_points[c3_emitter.beam_points.size() - 1]
	_check(c3_emitter.bounce_count == 1 and absf(c3_end_cleared.y - 216.0) < 2.0,
		"REQ-07/REQ-10: Clearing StarBlock1 must let beam pass through OneWayLedges to MirrorC3 (bounces=%d, end_y=%.1f)" % [c3_emitter.bounce_count, c3_end_cleared.y])

	# Dash MirrorC3 to `\` -> lights SunCrystalC3 -> opens SunDoorC3!
	player.place_at(Vector2(220.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for f in range(14):
		await physics_frame
		if f == 1:
			Input.action_release("dash")
	await physics_frame
	await physics_frame
	_check(c3_mirror.angle_state == 1, "Dashing MirrorC3 must flip it to `\\`")
	_check(c3_crystal.is_lit and c3_door.is_open, "Flipping MirrorC3 after MoonButton1 lock must open SunDoorC3")

	# REQ-10-F1: Walk Lily behind SunDoorC3 and press grounded R -> pinned StarBlock1 stays locked, SunDoorC3 stays open!
	player.place_at(Vector2(576.0, 224.0))
	await physics_frame
	_check(player.is_on_floor(), "Lily must be grounded behind SunDoorC3 before pressing R")
	c3._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	await physics_frame
	_check(c3_block.is_locked_on_button and c3_door.is_open,
		"REQ-10-F1: Grounded R behind Cavern3 SunDoorC3 must keep StarBlock1 pinned and SunDoorC3 open")

	# REQ-10: Walk Lily to Cavern4PreviewSign -> PromptRoot becomes visible inside camera_bounds,
	# and pressing interact opens spoiler-free Hebrew preview dialogue.
	var c3_prompt = c3.get_node("Cavern4PreviewSign/PromptRoot")
	var c3_bounds: Rect2 = Rect2(c3.camera_bounds)
	var c3_prompt_rect := Rect2(c3_prompt.global_position, c3_prompt.size)
	_check(c3_bounds.encloses(c3_prompt_rect),
		"Cavern4PreviewSign/PromptRoot %s must stay inside Cavern3 camera_bounds %s" % [str(c3_prompt_rect), str(c3_bounds)])
	player.place_at(Vector2(604.0, 224.0))
	await physics_frame
	await physics_frame
	await process_frame
	await process_frame
	_check(c3_prompt.visible, "REQ-10: Cavern4PreviewSign prompt must appear when Lily stands at sign")
	c3.get_node("Cavern4PreviewSign")._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("CAVERN4_PREVIEW_SIGN"),
		"REQ-10: Pressing interact at Cavern4PreviewSign must display spoiler-free CAVERN4_PREVIEW_SIGN")
	world.dialogue_box.close()
	await process_frame

	# REQ-10: PauseMenu World Map registers cavern_1, cavern_2, cavern_3 with 0 chest icons and displays MAP_BIOME_CAVERNS.
	world.open_pause_menu()
	await process_frame
	var map_rooms: Array = world.pause_menu.get_displayed_map_rooms()
	_check(map_rooms.has("cavern_1") and map_rooms.has("cavern_2") and map_rooms.has("cavern_3"),
		"REQ-10: PauseMenu map must display cavern_1, cavern_2, cavern_3; got %s" % str(map_rooms))
	_check(world.pause_menu.get_displayed_chest_icon_count() == 0,
		"PauseMenu map must show 0 chest icons while has_treasure_compass == false")
	_check(world.pause_menu.map_current_label.text.contains(Loc.tr_safe("MAP_BIOME_CAVERNS")),
		"PauseMenu current room label must display MAP_BIOME_CAVERNS in Crystal Caverns; got '%s'" % world.pause_menu.map_current_label.text)
	world.pause_menu.close()
	await process_frame

	# Backtracking exits: Cavern3 -> Cavern2 -> Cavern1 -> Room5 (verifies from_cavern_* spawns and no bounce-back / arch hijack).
	world._transition_cooldown = 0.0
	c3.get_node("ExitToCavern2")._on_body_entered(player)
	await process_frame
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "cavern_2" and player.global_position.distance_to(world.current_room.get_spawn_position("from_cavern_3")) < 2.0,
		"Cavern3 ExitToCavern2 must return Lily to Cavern2 Spawns/from_cavern_3")
	world._transition_cooldown = 0.0
	world.current_room.get_node("ExitToCavern1")._on_body_entered(player)
	await process_frame
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "cavern_1" and player.global_position.distance_to(world.current_room.get_spawn_position("from_cavern_2")) < 2.0,
		"Cavern2 ExitToCavern1 must return Lily to Cavern1 Spawns/from_cavern_2")
	world._transition_cooldown = 0.0
	world.current_room.get_node("ExitToRoom5")._on_body_entered(player)
	await process_frame
	await process_frame
	await physics_frame
	_check(world.current_room.room_id == "room_5" and player.global_position.distance_to(world.current_room.get_spawn_position("from_cavern_1")) < 2.0,
		"Cavern1 ExitToRoom5 must return Lily to Room5 Spawns/from_cavern_1 without bounce-back")
	Input.action_press("move_left")
	for _back_f in range(60):
		await physics_frame
	Input.action_release("move_left")
	_check(world.current_room.room_id == "room_5" and player.global_position.x < 700.0,
		"Walking left from Room5 from_cavern_1 past elevated FairyArchExit must stay in room_5 (room=%s, x=%.1f)" % [world.current_room.room_id, player.global_position.x])

	# REQ-10: Mid-cavern outfit (palette_crystal) equips cleanly via Room 1 Dress-Up Mirror.
	_check(gs.set_equipped("palette_id", "palette_crystal"),
		"REQ-10: Unlocked palette_crystal from Cavern2 must equip cleanly in GameState")
	_check(gs.equipped_outfit["palette_id"] == "palette_crystal",
		"REQ-10: palette_crystal should now be active in equipped_outfit")

	# REQ-10: Reload Cavern 2 & Cavern 3 to verify persisted shattered_walls, opened_chests, locked_moon_buttons.
	world.load_room("res://scenes/world/Cavern2.tscn", "from_cavern_1", false)
	await process_frame
	await process_frame
	_check(world.current_room.get_node_or_null("Cavern2CrackedWall") == null,
		"Reloaded Cavern2 must keep shattered Cavern2CrackedWall gone")
	_check(world.current_room.get_node("MidCavernChest").is_opened(),
		"Reloaded Cavern2 must keep MidCavernChest opened")

	world.load_room("res://scenes/world/Cavern3.tscn", "from_cavern_2", false)
	await process_frame
	await process_frame
	_check(world.current_room.get_node("MoonButton1").is_locked,
		"Reloaded Cavern3 must keep MoonButton1 locked")
	_check(world.current_room.get_node_or_null("MoonWall1") == null,
		"Reloaded Cavern3 must keep MoonWall1 gone")

	# Story 5 / REQ-19-F2: Standing on the floor under a floating Cavern 4 mirror shows no prompt.
	await _test_story5_cavern4_floating_mirrors(world, player, gs)

	# Story 6: ceiling sunbeams in Caverns 1-3, the Cavern 1 mirror tutorial and re-readable signs.
	await _test_story6_ceiling_beams(world, gs)
	await _test_story6_cavern1_tutorial(world, player, gs)
	await _test_story6_tutorial_signs(world, player)
	_test_story6_save_flag(gs)
	_test_story6_sign_prompts()

	world.queue_free()
	await process_frame
	_finish()


func _test_five_bounce_loop_and_multi_emitter() -> void:
	var arena := Node2D.new()
	root.add_child(arena)

	var emitter_scene := load("res://scenes/objects/LightEmitter.tscn") as PackedScene
	var mirror_scene := load("res://scenes/objects/CrystalMirror.tscn") as PackedScene
	var crystal_scene := load("res://scenes/objects/SunCrystal.tscn") as PackedScene
	var door_scene := load("res://scenes/objects/SunDoor.tscn") as PackedScene
	var block_scene := load("res://scenes/objects/StarBlock.tscn") as PackedScene

	# Closed 4-mirror rectangle loop:
	# M1(140, 100, `\`, 1): Right -> Down
	# M2(140, 180, `/`, 0): Down -> Left
	# M3(60, 180, `\`, 1): Left -> Up
	# M4(60, 100, `/`, 0): Up -> Right -> back to M1!
	var m1 = mirror_scene.instantiate()
	m1.position = Vector2(140, 100)
	m1.angle_state = 1
	arena.add_child(m1)

	var m2 = mirror_scene.instantiate()
	m2.position = Vector2(140, 180)
	m2.angle_state = 0
	arena.add_child(m2)

	var m3 = mirror_scene.instantiate()
	m3.position = Vector2(60, 180)
	m3.angle_state = 1
	arena.add_child(m3)

	var m4 = mirror_scene.instantiate()
	m4.position = Vector2(60, 100)
	m4.angle_state = 0
	arena.add_child(m4)

	var loop_emitter = emitter_scene.instantiate()
	loop_emitter.position = Vector2(100, 100)
	loop_emitter.direction = Vector2i.RIGHT
	arena.add_child(loop_emitter)

	await physics_frame
	await physics_frame
	_check(loop_emitter.bounce_count == 5,
		"REQ-07-F1: Closed 4-mirror loop must cap at MAX_BOUNCES (5), got %d" % loop_emitter.bounce_count)
	_check(loop_emitter.get_segment_count() == 6,
		"REQ-07-F1: Closed 4-mirror loop must draw 6 segments max, got %d" % loop_emitter.get_segment_count())
	# Story 5 / REQ-21, REQ-21-F1: on a multi-bounce beam, pulses lie on the path, in order,
	# and at least one pulse sits on every segment including the last.
	var loop_pts: PackedVector2Array = loop_emitter.beam_points
	var loop_pulses: PackedVector2Array = loop_emitter.get_pulse_points()
	var seg_hits: Array[int] = []
	seg_hits.resize(maxi(loop_pts.size() - 1, 0))
	seg_hits.fill(0)
	var seg_i := 0
	var all_on_path := loop_pulses.size() > 0
	for lp in loop_pulses:
		while seg_i < loop_pts.size() - 1 and Geometry2D.get_closest_point_to_segment(lp, loop_pts[seg_i], loop_pts[seg_i + 1]).distance_to(lp) > 0.5:
			seg_i += 1
		if seg_i >= loop_pts.size() - 1:
			all_on_path = false
			break
		seg_hits[seg_i] += 1
	_check(all_on_path, "REQ-21: Loop beam pulses must lie on the path in order from the emitter")
	_check(not seg_hits.is_empty() and not seg_hits.has(0),
		"REQ-21-F1: Every segment of a 5-bounce beam (incl. the last) must carry a pulse, got %s" % str(seg_hits))

	# Multi-emitter SunCrystal ref-counting (REQ-09) + StarBlock doorway non-entombment (REQ-09-F1).
	var crystal = crystal_scene.instantiate()
	crystal.position = Vector2(300, 100)
	arena.add_child(crystal)

	var door = door_scene.instantiate()
	door.position = Vector2(360, 120)
	arena.add_child(door)
	door.bind_crystal(crystal)

	var e_a = emitter_scene.instantiate()
	e_a.position = Vector2(240, 100)
	e_a.direction = Vector2i.RIGHT
	arena.add_child(e_a)

	var e_b = emitter_scene.instantiate()
	e_b.position = Vector2(300, 40)
	e_b.direction = Vector2i.DOWN
	arena.add_child(e_b)

	await physics_frame
	await physics_frame
	_check(crystal.is_lit and crystal.get_lit_emitter_count() == 2 and door.is_open,
		"REQ-09: Two emitters lighting SunCrystal must report count 2 and open SunDoor")
	_check(crystal.sun_symbol.lit and not door.get_node("DoorVisual/SunSymbol").lit,
		"REQ-22-F1: Lit SunCrystal must light its SunSymbol while the SunDoor sun stays dark")

	e_a.active = false
	await physics_frame
	await physics_frame
	_check(crystal.is_lit and crystal.get_lit_emitter_count() == 1 and door.is_open,
		"REQ-09: Turning off 1 of 2 emitters must keep SunCrystal lit and SunDoor open")

	# Place a StarBlock inside the open SunDoor doorway and turn off the second emitter.
	var sb = block_scene.instantiate()
	sb.position = Vector2(360, 120)
	sb.is_locked_on_button = true
	arena.add_child(sb)
	await physics_frame

	e_b.active = false
	await physics_frame
	await physics_frame
	_check(not crystal.is_lit, "Turning off last emitter must unlight SunCrystal")
	_check(not crystal.sun_symbol.lit and not door.get_node("DoorVisual/SunSymbol").lit,
		"REQ-22-F2: Unlit SunCrystal must return its SunSymbol to dark; SunDoor sun stays dark")
	_check(door.is_pending_close() and not door.is_solid_blocking(),
		"REQ-09-F1: SunDoor must defer closing while StarBlock occupies doorway")

	sb.position = Vector2(420, 120)
	await physics_frame
	await physics_frame
	_check(not door.is_open and door.is_solid_blocking(),
		"REQ-09-F1: SunDoor must close cleanly once StarBlock clears doorway")

	# REQ-07: Verify a closed SunDoor blocks a LightEmitter beam from reaching a SunCrystal behind it.
	var behind_crystal = crystal_scene.instantiate()
	behind_crystal.position = Vector2(420, 100)
	arena.add_child(behind_crystal)

	var door_blocker_emitter = emitter_scene.instantiate()
	door_blocker_emitter.position = Vector2(320, 100)
	door_blocker_emitter.direction = Vector2i.RIGHT
	arena.add_child(door_blocker_emitter)

	await physics_frame
	await physics_frame
	var door_beam_end: Vector2 = door_blocker_emitter.beam_points[door_blocker_emitter.beam_points.size() - 1]
	_check(door_beam_end.x <= door.position.x + 2.0 and not behind_crystal.is_lit,
		"REQ-07: Closed SunDoor must block rainbow beam from reaching SunCrystal behind it (end_x=%.1f)" % door_beam_end.x)

	arena.queue_free()
	await process_frame


## Polyline distance from beam_points[0] to `p` (which must lie on the path), or -1.0 if off-path.
func _beam_path_distance(points: PackedVector2Array, p: Vector2) -> float:
	# Picks the nearest segment (later one on ties) so points just past a bounce corner count as reflected.
	var acc := 0.0
	var best_gap := 0.5
	var best := -1.0
	for i in range(points.size() - 1):
		var a := points[i]
		var b := points[i + 1]
		var closest := Geometry2D.get_closest_point_to_segment(p, a, b)
		var gap := closest.distance_to(p)
		if gap <= best_gap:
			best_gap = gap
			best = acc + a.distance_to(closest)
		acc += a.distance_to(b)
	return best


func _is_purple(c: Color) -> bool:
	return c.r > c.g + 0.12 and c.b > c.g + 0.12


func _collect_polygon_colors(node: Node, out: Array) -> void:
	if node is Polygon2D:
		out.append((node as Polygon2D).color)
	for child in node.get_children():
		_collect_polygon_colors(child, out)


## Story 5 (REQ-19, REQ-19-F1, REQ-19-F2, REQ-21, REQ-21-F1, REQ-22, REQ-22-F1, REQ-22-F3) in Cavern 1.
## Leaves Mirror1 angle, SunCrystal1 and SunDoor1 exactly as found.
func _test_story5_cavern1_readability(world, player, mirror1, emitter, crystal, door) -> void:
	var angle_before: int = mirror1.angle_state

	# REQ-19 / REQ-19-F1: silver look, no purple anywhere, static highlight (no timed nodes).
	_check(mirror1.collision_layer == 129, "REQ-19: CrystalMirror must stay solid on collision_layer 129")
	var mirror_colors: Array = []
	_collect_polygon_colors(mirror1, mirror_colors)
	var purple_found := false
	for c in mirror_colors:
		if _is_purple(c):
			purple_found = true
	_check(not purple_found and mirror1.get_node_or_null("MirrorBlade/Frame") != null
		and mirror1.get_node_or_null("MirrorBlade/Highlight") != null
		and mirror1.get_node_or_null("MirrorBlade/PrismGlint") == null,
		"REQ-19-F1: CrystalMirror must be silver (Frame + Highlight) with no purple polygons")

	# REQ-19-F2: Walking into Mirror1 stops Lily and shows CRYSTAL_MIRROR_PROMPT (ז/ל), its own key.
	player.place_at(Vector2(276.0, 224.0))
	player.facing = 1
	Input.action_press("move_right")
	for _w in range(15):
		await physics_frame
	await process_frame
	_check(player.global_position.x < mirror1.global_position.x - 8.0,
		"REQ-19-F2: Solid Mirror1 must stop Lily (player.x=%.1f)" % player.global_position.x)
	_check(mirror1.prompt_root.visible,
		"REQ-19-F2: CRYSTAL_MIRROR_PROMPT must show while Lily is pressed against Mirror1")
	_check(mirror1.prompt_label.text == Loc.tr_safe("CRYSTAL_MIRROR_PROMPT")
		and not mirror1.prompt_label.text.is_empty()
		and mirror1.prompt_label.text != "CRYSTAL_MIRROR_PROMPT"
		and mirror1.prompt_label.text != Loc.tr_safe("MIRROR_PROMPT"),
		"REQ-19-F2/F3 + INV-3: Mirror1 prompt must use its own CRYSTAL_MIRROR_PROMPT key (got '%s')" % mirror1.prompt_label.text)
	player.set_input_enabled(false)
	await process_frame
	_check(not mirror1.prompt_root.visible, "REQ-19-F2: Mirror prompt must hide while input is disabled")
	player.set_input_enabled(true)
	await process_frame
	_check(mirror1.prompt_root.visible, "REQ-19-F2: Mirror prompt must return once input is re-enabled")
	Input.action_release("move_right")

	# Standing on top of Mirror1 is off the mirror's own rows -> no prompt.
	player.place_at(Vector2(mirror1.global_position.x, mirror1.global_position.y - 8.0))
	# Area overlap state settles a couple of physics frames after a teleport.
	for _top_f in range(4):
		await physics_frame
	await process_frame
	_check(not mirror1.prompt_root.visible, "REQ-19-F2: Standing on top of Mirror1 must not show its prompt (pos=%s)" % str(player.global_position))
	player.place_at(Vector2(232.0, 224.0))
	for _away_f in range(4):
		await physics_frame
	await process_frame
	_check(not mirror1.prompt_root.visible, "REQ-19-F2: Prompt must hide once Lily walks away from Mirror1")

	# REQ-22 / REQ-22-F1 / REQ-22-F3: lit crystal sun, dark door sun, warm door frame.
	_check(crystal.is_lit and crystal.sun_symbol.lit, "REQ-22-F1: Lit SunCrystal1 must light its SunSymbol")
	var door_sun = door.get_node_or_null("DoorVisual/SunSymbol")
	_check(door_sun != null and String(door_sun.get_script().resource_path).ends_with("SunSymbol.gd") and not door_sun.lit,
		"REQ-22-F1: SunDoor1 must show the shared SunSymbol and keep it dark")
	_check(door.get_node_or_null("DoorVisual/SunEmblem") == null and crystal.get_node_or_null("CrystalOuter") == null,
		"REQ-22: Old SunEmblem / CrystalOuter visuals must be replaced by SunSymbol")
	var frame_color: Color = door.get_node("DoorVisual/Frame").color
	_check(frame_color.r > frame_color.b + 0.1 and not _is_purple(frame_color),
		"REQ-22-F3: SunDoor frame must be warm stone or gold (got %s)" % str(frame_color))

	# REQ-21 / REQ-21-F1: pulses lie on the beam, move away from the emitter, and cross the bounce.
	var pts: PackedVector2Array = emitter.beam_points
	_check(emitter.bounce_count == 1 and pts.size() >= 3, "REQ-21: Cavern1 PuzzleEmitter must have one bounce for pulse checks")
	var first_seg_len := pts[0].distance_to(pts[1])
	var pulses_before: PackedVector2Array = emitter.get_pulse_points()
	_check(pulses_before.size() >= 3, "REQ-21: Live beam must show direction pulses (got %d)" % pulses_before.size())
	var on_path := true
	var after_bounce := 0
	var prev_d := -1.0
	for pp in pulses_before:
		var d := _beam_path_distance(pts, pp)
		if d < 0.0 or d <= prev_d:
			on_path = false
		prev_d = d
		if d > first_seg_len + 0.5:
			after_bounce += 1
	_check(on_path, "REQ-21: Every pulse must lie on the beam path, ordered from the emitter outward")
	_check(after_bounce >= 1, "REQ-21-F1: Pulses must continue along the reflected segment after the bounce")
	var lead_before := _beam_path_distance(pts, pulses_before[0]) if pulses_before.size() > 0 else 0.0
	emitter.advance_pulses(0.1)
	var pulses_after: PackedVector2Array = emitter.get_pulse_points()
	var lead_after := _beam_path_distance(pts, pulses_after[0]) if pulses_after.size() > 0 else 0.0
	var moved := fposmod(lead_after - lead_before, emitter.PULSE_SPACING)
	_check(absf(moved - emitter.PULSE_SPEED * 0.1) < 0.6,
		"REQ-21: Pulses must move away from the emitter at PULSE_SPEED (moved %.2f px)" % moved)
	# Advance a pulse sitting just before the mirror across the bounce.
	var crossed := false
	for _step in range(int(ceil(emitter.PULSE_SPACING / (emitter.PULSE_SPEED * 0.05))) + 1):
		var before: PackedVector2Array = emitter.get_pulse_points()
		var near_mirror := -1.0
		for bp in before:
			var bd := _beam_path_distance(pts, bp)
			if bd <= first_seg_len and bd > first_seg_len - emitter.PULSE_SPEED * 0.05:
				near_mirror = bd
		emitter.advance_pulses(0.05)
		if near_mirror >= 0.0:
			for ap in emitter.get_pulse_points():
				var ad := _beam_path_distance(pts, ap)
				if ad > first_seg_len and absf(ad - (near_mirror + emitter.PULSE_SPEED * 0.05)) < 0.6:
					crossed = true
			break
	_check(crossed, "REQ-21-F1: A pulse must travel across the mirror bounce onto the reflected segment")

	# Frozen while the world is paused.
	world.open_pause_menu()
	await process_frame
	var paused_before: PackedVector2Array = emitter.get_pulse_points()
	emitter.advance_pulses(0.25)
	for _pf in range(3):
		await process_frame
	_check(emitter.get_pulse_points() == paused_before, "REQ-21: Pulses must freeze while the world is paused")
	world.pause_menu.close()
	await process_frame

	# No pulses on an inactive emitter.
	emitter.active = false
	emitter.trace_beam()
	_check(emitter.get_pulse_points().is_empty(), "REQ-21: Inactive emitter must show no pulses")
	emitter.active = true
	await physics_frame
	await physics_frame
	_check(mirror1.angle_state == angle_before and crystal.is_lit and door.is_open,
		"Story 5 checks must leave Mirror1, SunCrystal1 and SunDoor1 unchanged")


## REQ-19-F2: Lily on the floor beneath Cavern 4's floating UnderAltarPrism / ChuteMirror sees no prompt.
func _test_story5_cavern4_floating_mirrors(world, player, gs) -> void:
	gs.mark_cutscene_seen("cavern_4", "intro")
	world.load_room("res://scenes/world/Cavern4.tscn", "from_cavern_3", false)
	await process_frame
	await process_frame
	await physics_frame
	var c4 = world.current_room
	_check(c4 != null and c4.room_id == "cavern_4", "Story 5: Expected Cavern4 for floating-mirror prompt checks")
	if c4 == null or c4.room_id != "cavern_4":
		return
	for mirror_name in ["UnderAltarPrism", "ChuteMirror"]:
		var m = c4.get_node(mirror_name)
		player.place_at(Vector2(m.global_position.x, 224.0))
		for _below_f in range(4):
			await physics_frame
		await process_frame
		_check(player.is_on_floor() and absf(player.global_position.y - 224.0) <= 2.0,
			"REQ-19-F2: Lily must stand on the floor under floating %s (on_floor=%s, y=%.1f)" % [mirror_name, str(player.is_on_floor()), player.global_position.y])
		_check(player.input_enabled and not m.touch_area.overlaps_body(player) and not m.prompt_root.visible,
			"REQ-19-F2: Lily below floating %s must not see its prompt (input=%s, visible=%s, y=%.1f)" % [mirror_name, str(player.input_enabled), str(m.prompt_root.visible), player.global_position.y])



func _collect_emitters(node: Node, out: Array) -> void:
	if node.has_method("trace_beam") and "beam_points" in node:
		out.append(node)
	for child in node.get_children():
		_collect_emitters(child, out)


func _story6_load(world, path: String, spawn: String) -> Node:
	world.load_room(path, spawn, false)
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame
	return world.current_room


## Advances the world's dialogue box page by page and returns the localized texts it showed.
func _story6_read_pages(world) -> Array[String]:
	var dbox = world.dialogue_box
	var texts: Array[String] = []
	for _page in range(8):
		if not dbox.is_open():
			break
		texts.append(dbox.get_current_text())
		dbox.advance()
	await process_frame
	return texts


func _story6_texts(keys: Array) -> Array[String]:
	var out: Array[String] = []
	for k in keys:
		out.append(Loc.tr_safe(String(k)))
	return out


## REQ-18 / REQ-18-F1: every LightEmitter in Caverns 1-3 sits against the ceiling and points down;
## Cavern 2's beam turns right at HallTurnMirror and stops on the unbroken Cavern2CrackedWall.
func _test_story6_ceiling_beams(world, gs) -> void:
	var paths := {
		"cavern_1": ["res://scenes/world/Cavern1.tscn", "from_room_5"],
		"cavern_2": ["res://scenes/world/Cavern2.tscn", "from_cavern_1"],
		"cavern_3": ["res://scenes/world/Cavern3.tscn", "from_cavern_2"],
	}
	var wall_id := "cavern_2:prism_wall"
	var wall_was_shattered: bool = gs.is_wall_shattered(wall_id)
	gs.shattered_walls.erase(wall_id)
	for rid in paths.keys():
		var room = await _story6_load(world, paths[rid][0], paths[rid][1])
		_check(room != null and room.room_id == rid, "Story 6: expected %s to load" % rid)
		if room == null:
			continue
		var emitters: Array = []
		_collect_emitters(room, emitters)
		_check(not emitters.is_empty(), "Story 6: %s must contain a LightEmitter" % rid)
		for e in emitters:
			_check(e.global_position.y <= 32.0 and e.direction == Vector2i(0, 1),
				"REQ-18: %s %s must sit at the ceiling (y<=32) pointing down (pos=%s, dir=%s)" % [rid, e.name, str(e.global_position), str(e.direction)])
		if rid == "cavern_2":
			var hall = room.get_node("HallEmitter")
			var turn = room.get_node("HallTurnMirror")
			var wall = room.get_node_or_null("Cavern2CrackedWall")
			hall.trace_beam()
			var pts: PackedVector2Array = hall.beam_points
			_check(pts.size() == 3 and pts[1].distance_to(turn.global_position) < 1.0,
				"REQ-18-F1: Cavern2 HallEmitter's first bounce must be HallTurnMirror at %s (points=%s)" % [str(turn.global_position), str(pts)])
			if pts.size() == 3 and wall != null:
				_check(is_equal_approx(pts[2].y, 184.0) and pts[2].x > turn.global_position.x and pts[2].x <= wall.global_position.x,
					"REQ-18-F1: Cavern2 beam must run right at y=184 and stop on Cavern2CrackedWall (end=%s)" % str(pts[2]))
			_check(wall != null and not room.get_node("SunDoorChest").is_open and not room.get_node("SunDoorExit").is_open,
				"REQ-18-F1: with the wall unbroken both Cavern2 SunDoors must start closed")
			# REQ-18-F2: flipping HallTurnMirror sends the beam left; one more dash flips it back.
			turn.try_flip_from_dash(9001)
			hall.trace_beam()
			var flipped_pts: PackedVector2Array = hall.beam_points
			_check(turn.angle_state == 0 and flipped_pts.size() >= 3 and flipped_pts[1].distance_to(turn.global_position) < 1.0
				and is_equal_approx(flipped_pts[2].y, 184.0) and flipped_pts[2].x < turn.global_position.x,
				"REQ-18-F2: flipped HallTurnMirror must send the beam left (points=%s)" % str(flipped_pts))
			turn.try_flip_from_dash(9002)
			hall.trace_beam()
			var back_pts: PackedVector2Array = hall.beam_points
			_check(turn.angle_state == 1 and back_pts.size() == 3 and is_equal_approx(back_pts[2].y, 184.0)
				and back_pts[2].x > turn.global_position.x and wall != null and back_pts[2].x <= wall.global_position.x,
				"REQ-18-F2: a second flip must send the beam right at y=184 to the wall again (points=%s)" % str(back_pts))
			# Lily stands under the turning mirror without touching it.
			var p = world.player
			p.place_at(Vector2(turn.global_position.x, 224.0))
			for _f in range(4):
				await physics_frame
			_check(p.is_on_floor() and absf(p.global_position.y - 224.0) <= 2.0,
				"REQ-18-F1: Lily must walk on the floor under HallTurnMirror (y=%.1f)" % p.global_position.y)
	if wall_was_shattered:
		gs.shattered_walls[wall_id] = true


## REQ-23 / REQ-23-F1 / REQ-23-F2: Cavern 1's mirror tutorial plays once, then never again.
func _test_story6_cavern1_tutorial(world, player, gs) -> void:
	world.load_room("res://scenes/world/Cavern2.tscn", "from_cavern_1", false)
	await process_frame
	gs.cavern1_tutorial_played = false
	world.load_room("res://scenes/world/Cavern1.tscn", "from_room_5", false)
	await process_frame
	await process_frame
	var dbox = world.dialogue_box
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("CAVERN1_TUTORIAL_1"),
		"REQ-23: first Cavern1 entry must open CAVERN1_TUTORIAL_1")
	_check(not player.input_enabled, "REQ-23: Lily's input must be disabled while the Cavern1 tutorial is open")
	_check(gs.cavern1_tutorial_played, "REQ-23: entering Cavern1 must set cavern1_tutorial_played")
	var pages = await _story6_read_pages(world)
	await process_frame
	_check(pages == _story6_texts(["CAVERN1_TUTORIAL_1"]), "REQ-23: Cavern1 tutorial must be exactly one page, got %s" % str(pages))
	_check(not dbox.is_open() and player.input_enabled, "REQ-23: closing the Cavern1 tutorial must return input")
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == Loc.tr_safe("CAVERN1_BANNER"),
		"REQ-23-F2: CAVERN1_BANNER must show after the tutorial closes")
	await _story6_load(world, "res://scenes/world/Cavern1.tscn", "from_room_5")
	_check(not dbox.is_open() and player.input_enabled, "REQ-23-F1: re-entering Cavern1 must skip the tutorial")


## REQ-27 / REQ-27-F1 / REQ-27-F2: tutorial signs replay their room's tutorial keys; single-page signs stay single.
func _test_story6_tutorial_signs(world, player) -> void:
	var cases := [
		["res://scenes/world/Room2.tscn", "from_room_1", ["ROOM2_TUTORIAL_1", "ROOM2_TUTORIAL_2"], "StarBlock1"],
		["res://scenes/world/Cavern1.tscn", "from_room_5", ["CAVERN1_TUTORIAL_1"], "Mirror1"],
	]
	for c in cases:
		var room = await _story6_load(world, c[0], c[1])
		var sign_node = room.get_node_or_null("TutorialSign")
		_check(sign_node != null and sign_node.has_method("get_dialogue_lines"), "REQ-27: %s must have a TutorialSign Signpost" % room.room_id)
		if not (sign_node != null and sign_node.has_method("get_dialogue_lines")):
			continue
		var spawn_x: float = room.get_spawn_position(c[1]).x
		var first_x: float = room.get_node(c[3]).global_position.x
		_check(sign_node.global_position.x > spawn_x and sign_node.global_position.x < first_x,
			"REQ-27-F2: %s TutorialSign (x=%.0f) must stand between spawn x=%.0f and %s x=%.0f" % [room.room_id, sign_node.global_position.x, spawn_x, c[3], first_x])
		_check(sign_node.dialogue_keys == room.TUTORIAL_DIALOGUE_KEYS and Array(room.TUTORIAL_DIALOGUE_KEYS) == c[2],
			"REQ-27-F1: %s sign keys must equal TUTORIAL_DIALOGUE_KEYS %s" % [room.room_id, str(c[2])])
		# Real interact press while standing at the sign.
		player.place_at(Vector2(sign_node.global_position.x, 224.0))
		for _f in range(4):
			await physics_frame
		await process_frame
		_check(sign_node.prompt_root.visible, "REQ-27: %s sign prompt must show while Lily stands at it" % room.room_id)
		var sign_prompt_rect: Rect2 = sign_node.prompt_root.get_global_rect()
		_check(Rect2(room.camera_bounds).encloses(sign_prompt_rect),
			"REQ-27: %s TutorialSign prompt %s must stay inside camera_bounds %s" % [room.room_id, str(sign_prompt_rect), str(room.camera_bounds)])
		sign_node._unhandled_input(_action_event("interact", true))
		await process_frame
		var pages = await _story6_read_pages(world)
		_check(pages == _story6_texts(c[2]), "REQ-27: %s sign must play %s in order, got %s" % [room.room_id, str(c[2]), str(pages)])
		await process_frame
		_check(not world.dialogue_box.is_open() and player.input_enabled, "REQ-27: %s sign dialogue must close and return input" % room.room_id)

	var c3 = await _story6_load(world, "res://scenes/world/Cavern3.tscn", "from_cavern_2")
	c3.read_preview_sign()
	await process_frame
	var preview_pages = await _story6_read_pages(world)
	_check(preview_pages == _story6_texts(["CAVERN4_PREVIEW_SIGN"]),
		"REQ-27: Cavern3 preview sign must still play one page, got %s" % str(preview_pages))


## REQ-23-F1: the flag survives a save round-trip; old saves fall back to "has visited Cavern 1".
func _test_story6_save_flag(gs) -> void:
	gs.cavern1_tutorial_played = true
	var data: Dictionary = gs.to_save_dict()
	_check(data.get("cavern1_tutorial_played", false) == true, "REQ-23-F1: to_save_dict must store cavern1_tutorial_played")
	gs.cavern1_tutorial_played = false
	_check(gs.from_save_dict(data.duplicate(true)) and gs.cavern1_tutorial_played, "REQ-23-F1: save round-trip must keep cavern1_tutorial_played")
	var old_visited: Dictionary = data.duplicate(true)
	old_visited.erase("cavern1_tutorial_played")
	var visited: Array = old_visited.get("visited_rooms", [])
	if not visited.has("cavern_1"):
		visited.append("cavern_1")
	old_visited["visited_rooms"] = visited
	gs.cavern1_tutorial_played = false
	_check(gs.from_save_dict(old_visited) and gs.cavern1_tutorial_played,
		"REQ-23-F1: an old save that visited cavern_1 must skip the tutorial")
	var old_fresh: Dictionary = data.duplicate(true)
	old_fresh.erase("cavern1_tutorial_played")
	var fresh_visited: Array = []
	for rid in old_fresh.get("visited_rooms", []):
		if String(rid) != "cavern_1":
			fresh_visited.append(rid)
	old_fresh["visited_rooms"] = fresh_visited
	gs.cavern1_tutorial_played = true
	_check(gs.from_save_dict(old_fresh) and not gs.cavern1_tutorial_played,
		"REQ-23-F1: an old save that never visited cavern_1 must still show the tutorial")
	gs.from_save_dict(data.duplicate(true))


## INV-3: plain signs share SIGN_PROMPT; the Pier and Cavern 3 preview keep their own prompts.
func _test_story6_sign_prompts() -> void:
	var shared := Loc.tr_safe("SIGN_PROMPT")
	_check(shared == "שֶׁלֶט (ק)", "INV-3: SIGN_PROMPT must read 'שֶׁלֶט (ק)', got '%s'" % shared)
	for gone in ["CAVERN5_HINT_PROMPT", "CLOUDY_PEAKS_PROMPT"]:
		_check(Loc.tr_safe(gone) == gone or Loc.tr_safe(gone).is_empty(), "INV-3: old prompt key %s must be deleted" % gone)
	var cases := [
		["res://scenes/world/Room2.tscn", "TutorialSign", "SIGN_PROMPT"],
		["res://scenes/world/Cavern1.tscn", "TutorialSign", "SIGN_PROMPT"],
		["res://scenes/world/Cavern5.tscn", "FlightHintSign", "SIGN_PROMPT"],
		["res://scenes/world/Room1.tscn", "CloudyPeaksSign", "SIGN_PROMPT"],
		["res://scenes/world/Room1.tscn", "FlowerPier", "FLOWER_PIER_PROMPT"],
		["res://scenes/world/Cavern3.tscn", "Cavern4PreviewSign", "CAVERN4_PREVIEW_PROMPT"],
	]
	for c in cases:
		var room: Node = (load(c[0]) as PackedScene).instantiate()
		root.add_child(room)
		var sign_node = room.get_node_or_null(c[1])
		_check(sign_node != null and sign_node.has_method("get_dialogue_lines"), "INV-3: %s must contain Signpost %s" % [c[0], c[1]])
		if sign_node != null and sign_node.has_method("get_dialogue_lines"):
			_check(sign_node.get_prompt_key() == c[2] and sign_node.prompt_label.text == Loc.tr_safe(c[2]),
				"INV-3: %s prompt must be %s, got key '%s' text '%s'" % [c[1], c[2], sign_node.get_prompt_key(), sign_node.prompt_label.text])
		root.remove_child(room)
		room.free()


func _finish() -> void:
	if _failures.is_empty():
		print("PHASE2 STORY2 OK")
		quit(0)
	else:
		printerr("PHASE2 STORY2 FAILED (%d failures)" % _failures.size())
		quit(1)
