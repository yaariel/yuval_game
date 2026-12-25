extends SceneTree
## Phase 2 Story 3 headless integration + real-physics test suite.
## Covers REQ-11, REQ-11-F1, REQ-12, REQ-12-F1, REQ-13, REQ-14, REQ-14-F1, REQ-15, REQ-15-F1, and INV-1..INV-5.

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


func _has_non_degenerate_polygon(poly: Polygon2D) -> bool:
	if poly == null or poly.polygon.size() < 3:
		return false
	var min_pt := poly.polygon[0]
	var max_pt := poly.polygon[0]
	for pt in poly.polygon:
		min_pt = Vector2(minf(min_pt.x, pt.x), minf(min_pt.y, pt.y))
		max_pt = Vector2(maxf(max_pt.x, pt.x), maxf(max_pt.y, pt.y))
	return (max_pt.x - min_pt.x) > 1.0 and (max_pt.y - min_pt.y) > 1.0


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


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

	# 1. INV-2: Strictly 9 custom InputMap actions (Double Jump & Glide share `jump`).
	var custom_actions := []
	for a in InputMap.get_actions():
		var s := String(a)
		if not s.begins_with("ui_"):
			custom_actions.append(s)
	_check(custom_actions.size() == 9,
		"INV-2: Custom InputMap must remain strictly 9 actions, got %d" % custom_actions.size())

	# 2. INV-3: All Story 3 vocalized Hebrew keys resolve cleanly.
	var new_keys := [
		"MAP_ROOM_CAVERN_4", "MAP_ROOM_CAVERN_5",
		"CAVERN4_INTRO", "CAVERN4_INTRO_2", "CAVERN4_VICTORY", "CAVERN4_VICTORY_2",
		"CLUE_STRAW_HAT_TITLE", "CLUE_STRAW_HAT_DESC",
		"SIGN_PROMPT", "CAVERN5_HINT_SIGN",
		"CLOUDY_PEAKS_SIGN",
		"FLOWER_PIER_PROMPT", "FLOWER_PIER_SIGN",
		"OUTFIT_WINGS_PEGASUS", "OUTFIT_CLOUD_BOW",
		"CHEST_WINGS_PEGASUS_FOUND", "CHEST_CLOUD_BOW_FOUND",
		"PEGASUS_CLUE_1", "PEGASUS_ONWARD", "CAVERN4_ROCKS_HINT", "SKY_ARCH_PROMPT",
	]
	for k: String in new_keys:
		var text: String = Loc.tr_safe(k)
		_check(not text.is_empty() and text != k, "INV-3: Missing Hebrew translation for key '%s'" % k)

	# 3. INV-5: Story 3 assets exist, load cleanly, and are logged in CREDITS.md.
	var required_assets := [
		"res://assets/sprites/pegasus.png",
		"res://assets/sprites/straw_hat_clue.png",
		"res://assets/sprites/pink_cloud_tiles.png",
		"res://assets/sprites/wings_pegasus.png",
		"res://assets/sprites/cloud_bow.png",
		"res://assets/audio/flutter.mp3",
	]
	var credits_text := FileAccess.get_file_as_string("res://CREDITS.md")
	for asset_path: String in required_assets:
		_check(ResourceLoader.exists(asset_path), "INV-5: Asset missing: %s" % asset_path)
		var filename: String = asset_path.get_file()
		_check(credits_text.contains(filename), "INV-5: Asset '%s' must be logged in CREDITS.md" % filename)
	_check(sfx.has_sfx("flutter"), "INV-5: SfxPlayer must resolve 'flutter' audio clip")

	# 4. OutfitCatalog & CluePopup / PauseMenu registration.
	var outfit_catalog = load("res://scripts/player/OutfitCatalog.gd")
	var clue_popup_script = load("res://scripts/ui/CluePopup.gd")
	var pause_menu_script = load("res://scripts/ui/PauseMenu.gd")
	_check(not outfit_catalog.get_item("wings_pegasus").is_empty(), "OutfitCatalog must define wings_pegasus")
	_check(not outfit_catalog.get_item("cloud_bow").is_empty(), "OutfitCatalog must define cloud_bow")
	_check(clue_popup_script.CLUE_DATA.has("clue_straw_hat"), "CluePopup must register clue_straw_hat")
	_check(pause_menu_script.LOCKET_SLOTS[1]["clue_id"] == "clue_straw_hat" and pause_menu_script.LOCKET_SLOTS[1]["texture"] != null,
		"PauseMenu LOCKET_SLOTS[1] must preload straw_hat_clue.png")

	# 5. Boot World in Cavern 3 with Unicorn Dash unlocked to verify Cavern 3 -> Cavern 4 -> Cavern 5 -> Room 1.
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
	world.initial_room_path = "res://scenes/world/Cavern3.tscn"
	world.initial_spawn_name = "from_cavern_2"
	root.add_child(world)
	await process_frame
	await process_frame
	await physics_frame

	var player = world.player
	_check(player.collision_layer == 2 and player.collision_mask == 101,
		"Player collision_layer (2) and collision_mask (101) must remain unchanged")

	# Verify Cavern 3 opens its right exit into Cavern 4.
	_check(world.current_room.room_id == "cavern_3", "Expected initial cavern_3")
	var c3_exit = world.current_room.get_node_or_null("ExitToCavern4")
	_check(c3_exit != null and c3_exit.target_room_path == "res://scenes/world/Cavern4.tscn",
		"Cavern3 must have ExitToCavern4 targeting Cavern4.tscn")

	# 6. REQ-14 pre-flight baseline: Double Jump & Glide disabled while has_pegasus_flight == false.
	await _test_preflight_disabled(player, gs)

	# 7. REQ-15-F1: Room 1 pre-flight cloud illusion (y=32 unreachable from y=128 without flight, zero head-bonk).
	await _test_room1_preflight_cloud_illusion(world, player)

	# 8. REQ-11, REQ-11-F1, REQ-12, REQ-12-F1, REQ-13: Full Cavern 4 Pegasus 3-beam encounter.
	await _test_cavern4_pegasus_boss(world, player, gs)

	# 9. REQ-14 & REQ-14-F1: Double Jump, Glide, and single Air-Dash cap with pegasus_flight unlocked.
	await _test_flight_and_air_dash_cap(player, gs)

	# 10. REQ-15: Cavern 1 high chest reachability with Double Jump.
	await _test_cavern1_high_chest(world, player)

	# 11. REQ-15: Cavern 5 skylight shaft -> Room 5 landing cloud and return arch, lane chests in Rooms 4/2,
	# Room 1's Cloudy Peaks terrace and Flower Pier, Pause Map.
	await _test_cavern5_and_room5_landing(world, player)

	# 12. Story 7 (REQ-24, REQ-24-F1..F6, REQ-25, REQ-25-F1..F4): storm clouds, bolts and longer pans.
	await _test_story7_storm_clouds_and_pans(world, player, gs)

	# 13. Story 8 (REQ-15, REQ-15-F2..F5, REQ-26, REQ-26-F1..F3): glade sky lane, sky doorways, hat flight.
	await _test_story8_glade_sky_lane(world, player, gs, sm)

	# 14. Story 9 (REQ-28..REQ-31): victory talk order, fallen rocks, button sky arch, Pegasus on the clouds.
	await _test_story9_after_pegasus(world, player, gs)

	# 15. Cavern 4 ceiling emitters: each beam drops from the ceiling onto a turn mirror below it.
	await _test_cavern4_ceiling_emitters(world, gs)

	world.queue_free()
	await process_frame
	_finish()


func _test_preflight_disabled(player, gs) -> void:
	_check(not gs.has_pegasus_flight, "pegasus_flight must start locked")
	player.place_at(Vector2(100.0, 224.0))
	await _step_physics(2)
	# Jump and hold jump while falling -> must NOT cap fall speed at 55 or double jump.
	Input.action_press("jump")
	await _step_physics(14)
	Input.action_release("jump")
	await _step_physics(4)
	# Tap jump mid-air: must NOT fire double jump.
	var vy_before: float = player.velocity.y
	Input.action_press("jump")
	await _step_physics(2)
	_check(player.velocity.y >= vy_before - 10.0,
		"REQ-14: Mid-air jump must NOT trigger Double Jump while pegasus_flight is locked (before=%.1f, after=%.1f)" % [vy_before, player.velocity.y])
	# Keep holding jump while falling -> velocity.y must exceed glide_fall_speed (55).
	var max_fall := 0.0
	for _i in range(28):
		await physics_frame
		max_fall = maxf(max_fall, player.velocity.y)
		if player.is_on_floor():
			break
	Input.action_release("jump")
	_check(max_fall > 100.0,
		"REQ-14: Holding jump while falling must NOT glide while pegasus_flight is locked (max_fall=%.1f)" % max_fall)


func _test_room1_preflight_cloud_illusion(world, player) -> void:
	world.load_room("res://scenes/world/Room1.tscn", "start")
	await process_frame
	await process_frame
	await physics_frame
	var r1 = world.current_room
	_check(r1.room_id == "room_1", "Expected room_1 for REQ-15-F1 check")
	_check(not _has_rigid_body(r1), "INV-4: Room1 must contain zero RigidBody2D")
	_check(r1.camera_bounds == Rect2i(0, -192, 640, 462),
		"REQ-15: Room1 camera_bounds must expand to Rect2i(0, -192, 640, 462), got %s" % str(r1.camera_bounds))
	# Ground coordinates untouched.
	var mirror := r1.get_node_or_null("DressUpMirror") as Node2D
	var arch := r1.get_node_or_null("FairyArchLandmark") as Node2D
	_check(mirror != null and mirror.position == Vector2(168, 224), "REQ-15: Room1 DressUpMirror position must stay (168, 224)")
	_check(arch != null and arch.position == Vector2(236, 224), "REQ-15: Room1 FairyArchLandmark position must stay (236, 224)")
	_check(r1.get_spawn_position("start") == Vector2(72, 224), "REQ-15: Room1 start spawn must stay (72, 224)")

	# Stand on row 8 ledge (y=128) beneath lowest pink cloud (row 2 => y=32).
	player.place_at(Vector2(400.0, 128.0))
	await _step_physics(4)
	_check(player.is_on_floor() and absf(player.global_position.y - 128.0) < 2.0,
		"REQ-15-F1: Lily must stand on y=128 ledge (y=%.1f)" % player.global_position.y)
	# Full jump + air-dash at peak: must NOT reach y=32 cloud!
	Input.action_press("jump")
	var min_y: float = player.global_position.y
	for i in range(36):
		await physics_frame
		min_y = minf(min_y, player.global_position.y)
		if i == 16:
			Input.action_press("dash")
		elif i == 18:
			Input.action_release("dash")
	Input.action_release("jump")
	await physics_frame
	await process_frame
	await physics_frame
	_check(min_y > 55.0,
		"REQ-15-F1: Pre-flight jump + air-dash from y=128 must peak well below y=32 pink cloud (min_y=%.1f)" % min_y)

	# Verify one-way cloud underside produces zero head-bonk: jump upward from y=64 straight through y=32 cloud!
	player.place_at(Vector2(400.0, 64.0))
	player.velocity = Vector2(0.0, -320.0)
	var passed_through := false
	for _i in range(20):
		await physics_frame
		if player.global_position.y < 24.0:
			passed_through = true
			break
	_check(passed_through,
		"REQ-15-F1: Ascending through PinkCloudTiles underside must have zero head-bonk collision (y=%.1f)" % player.global_position.y)


func _test_cavern4_pegasus_boss(world, player, gs) -> void:
	world.load_room("res://scenes/world/Cavern4.tscn", "from_cavern_3")
	await process_frame
	await process_frame
	await physics_frame

	var c4 = world.current_room
	_check(c4 != null and c4.room_id == "cavern_4", "Expected Cavern4 room")
	if c4 == null:
		return
	_check(not _has_rigid_body(c4), "INV-4: Cavern4 must contain zero RigidBody2D")
	_check(not c4.is_skylight_exit_open(), "REQ-13: ExitToCavern5 must remain closed until Pegasus is rescued")

	# REQ-11 & REQ-12-F1: First entry triggers frozen-hazard entry pan, then paused intro dialogue.
	_check(c4.is_camera_pan_active(), "REQ-11: First entry into Cavern4 must start entry camera pan")
	_check(not player.input_enabled, "REQ-11: Hazards must be frozen during Cavern4 entry pan")
	var initial_strikes: int = c4.storm_hat.strike_count
	await _step_physics(10)
	_check(c4.storm_hat.strike_count == initial_strikes,
		"REQ-11: CavernStormHat must not strike while entry pan freezes hazards")

	var deadline := Time.get_ticks_msec() + 8000
	while not world.dialogue_box.is_open() and Time.get_ticks_msec() < deadline:
		await process_frame
	_check(world.dialogue_box.is_open(), "REQ-11: Cavern4 entry pan must hand off to paused CAVERN4_INTRO dialogue")
	_check(not player.input_enabled, "REQ-12-F1: Hazards must remain frozen while intro dialogue is open")
	# REQ-32, REQ-32-F1, REQ-32-F2, REQ-32-F8: Pegasus's plea, then his ask to light the crystals, default colour.
	for intro_key: String in ["CAVERN4_INTRO", "CAVERN4_INTRO_2"]:
		_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe(intro_key),
			"REQ-32: The intro must show %s next (got '%s')" % [intro_key, world.dialogue_box.get_current_text()])
		_check(world.dialogue_box.text_label.get_theme_color("font_color") != world.dialogue_box.CLUE_TEXT_COLOR,
			"REQ-32-F8: %s must use the default dialogue colour" % intro_key)
		await _check_frozen_while_reading(player, c4, "%s page" % intro_key)
		if intro_key == "CAVERN4_INTRO":
			world.dialogue_box.advance()
			await process_frame
	world.dialogue_box.close()
	await process_frame
	await physics_frame
	_check(not world.dialogue_box.is_open() and player.input_enabled,
		"REQ-12-F1: Closing intro dialogue must unfreeze Lily and close dialogue box")

	# REQ-11: Verify StarBlock shields GroundRipple and ripple polygons are non-degenerate.
	var shielded_reasons: Array[String] = []
	var ripple_poly_checks: Array = []
	c4.storm_hat.bolt_struck.connect(func(ripples: Array) -> void:
		for r in ripples:
			if r != null:
				var rv: Node = r.get_node_or_null("RippleVisual")
				if rv != null:
					for child in rv.get_children():
						if child is Polygon2D:
							ripple_poly_checks.append(_has_non_degenerate_polygon(child as Polygon2D))
				if r.has_signal("dissipated"):
					r.dissipated.connect(func(reason: String) -> void:
						shielded_reasons.append(reason)
					)
	, CONNECT_ONE_SHOT)
	c4.storm_hat._do_strike()
	await _step_physics(45)
	_check(not ripple_poly_checks.is_empty() and not ripple_poly_checks.has(false),
		"GroundRipple visual polygons must have non-degenerate Vector2 vertices (checks=%s)" % str(ripple_poly_checks))
	_check(shielded_reasons.has("star_block"),
		"REQ-11: Wing2StarBlock must shield rightward GroundRipple (reasons=%s)" % str(shielded_reasons))

	# REQ-11: Solve Wing 1 (shatter CrackedWall + Dash-flip Wing1Mirror -> LeftFacet lit = 1/3).
	var w1_wall = c4.get_node("Wing1CrackedWall")
	var w1_mirror = c4.get_node("Wing1Mirror")
	w1_wall.shatter()
	w1_mirror.try_flip_from_dash(101)
	await _step_physics(4)
	_check(c4.altar.left_facet.is_lit, "REQ-11: Wing 1 beam must light PegasusAltar.LeftFacet")
	_check(c4.get_lit_beam_count() == 1, "REQ-11: Lit beam count must be 1 after Wing 1 (got %d)" % c4.get_lit_beam_count())
	_check(not c4.are_spotlights_active(), "REQ-12: Ceiling spotlights must NOT activate before Beam 2 connects")

	# REQ-11-F1: Non-punishing dizzy_poof on lightning/ripple/spotlight hit preserves shattered wall & lit beam.
	var poof_events: Array = []
	player.dizzy_poof_started.connect(func() -> void: poof_events.append(true), CONNECT_ONE_SHOT)
	player.place_at(Vector2(400.0, 224.0))
	await physics_frame
	player.on_hit_by_zap()
	_check(not poof_events.is_empty() and player.state == player.State.DIZZY_POOF,
		"REQ-11-F1: Boss hazard hit must enter non-punishing DIZZY_POOF")
	_check(not player.trigger_dizzy_poof(Vector2(36.0, 224.0)),
		"REQ-11-F1: Duplicate hits while already in DIZZY_POOF must be ignored")
	await _step_physics(44)
	_check(player.state != player.State.DIZZY_POOF, "REQ-11-F1: DIZZY_POOF must finish and return Lily to the entrance")
	_check(player.global_position.distance_to(Vector2(36.0, 224.0)) < 12.0,
		"REQ-11-F1: Dizzy-poof must return Lily to Cavern4's entrance spawn (got %s)" % str(player.global_position))
	_check(gs.is_wall_shattered("cavern_4:wing1_wall") and c4.altar.left_facet.is_lit,
		"REQ-11-F1: Shattered walls and lit beams must remain intact after dizzy-poof")

	# REQ-12 & REQ-12-F1: Solve Wing 2 (lock Wing2StarBlock on Wing2MoonButton -> opens MoonWall + flip Wing2Mirror -> 2/3).
	var w2_block = c4.get_node("Wing2StarBlock")
	var w2_button = c4.get_node("Wing2MoonButton")
	var w2_mirror = c4.get_node("Wing2Mirror")
	w2_block.global_position = w2_button.global_position
	await _step_physics(4)
	_check(gs.is_moon_button_locked("cavern_4:wing2_moon"), "REQ-11: Wing2MoonButton must lock when StarBlock reaches it")
	w2_mirror.try_flip_from_dash(102)
	await _step_physics(4)
	_check(c4.altar.right_facet.is_lit and c4.get_lit_beam_count() == 2,
		"REQ-11: Wing 2 beam must light RightFacet with LeftFacet still lit (count=%d)" % c4.get_lit_beam_count())
	_check(c4.is_escalated(), "REQ-12: Second beam (2/3) must trigger storm escalation")
	_check(c4.is_camera_pan_active() and not player.input_enabled,
		"REQ-12: Beam-2 escalation must freeze hazards for rage camera pan")
	_check(not world.dialogue_box.is_open(), "REQ-12-F1: Beam-2 rage pan must be completely text-free")

	# Wait for the 3.5s rage pan (0.5s move + 2.5s hold + 0.5s return) + demo spotlight to complete and activate live spotlights.
	deadline = Time.get_ticks_msec() + 6500
	var saw_dialogue_during_rage := false
	while not c4.are_spotlights_active() and Time.get_ticks_msec() < deadline:
		await process_frame
		if world.dialogue_box.is_open():
			saw_dialogue_during_rage = true
	_check(not saw_dialogue_during_rage, "REQ-12-F1: Zero dialogue during Beam-2 rage pan")
	_check(c4.are_spotlights_active(), "REQ-12: Ceiling spotlights must activate after Beam-2 rage pan")
	_check(not world.dialogue_box.is_open(), "REQ-12-F1: Dialogue must stay closed while active spotlights run")

	# REQ-11-F1: Verify spotlight polygons are non-degenerate and strike triggers non-punishing dizzy_poof.
	var first_light = c4.get_spotlights()[0]
	_check(_has_non_degenerate_polygon(first_light.get_node_or_null("Lamp") as Polygon2D)
		and _has_non_degenerate_polygon(first_light.get_node_or_null("Column") as Polygon2D),
		"CeilingSpotlight Lamp and Column polygons must have non-degenerate Vector2 vertices")
	player.place_at(Vector2(first_light.global_position.x, 224.0))
	first_light.phase = first_light.Phase.STRIKE
	first_light._timer = 0.3
	await _step_physics(2)
	_check(player.state == player.State.DIZZY_POOF,
		"REQ-11-F1: Active CeilingSpotlight strike must trigger dizzy_poof")
	await _step_physics(44)
	_check(gs.is_moon_button_locked("cavern_4:wing2_moon") and c4.get_lit_beam_count() == 2,
		"REQ-11-F1: Locked MoonButton and 2 lit beams must survive spotlight dizzy_poof")

	# REQ-13: Flip CrownMirror on Crown Terrace -> Beam 3 hits BottomFacet (3/3) -> Victory!
	var crown_mirror = c4.get_node("CrownMirror")
	crown_mirror.try_flip_from_dash(103)
	await _step_physics(4)
	_check(c4.altar.bottom_facet.is_lit and c4.get_lit_beam_count() == 3,
		"REQ-13: Beam 3 must light BottomFacet simultaneously with Left & Right (count=%d)" % c4.get_lit_beam_count())

	# Wait for the victory pan (~6.4s: altar, Hat blast, Cavern 3 doorway + falling rocks) to open the talk.
	# REQ-29, REQ-29-F0: sample that the doorway is framed while the rocks fall and that they shake the camera.
	var cam_rest: Vector2 = player.camera.position
	var rocks = c4.fallen_rocks
	var saw_rocks_falling := false
	var rocks_fall_framed := true
	var saw_shake := false
	var max_shake := 0.0
	var landed_count := [0]
	var shake_after_land := [false]
	# What the screen shows: the viewport's canvas origin when the rocks land, compared while shaking.
	var view_at_land := [Vector2.ZERO]
	rocks.landed.connect(func() -> void:
		landed_count[0] += 1
		shake_after_land[0] = c4.is_camera_shaking()
		view_at_land[0] = player.get_viewport().get_canvas_transform().origin - c4.get_camera_shake_jolt()
	)
	_check(not rocks.is_blocking() and c4.exit_to_cavern3.target_room_path == "res://scenes/world/Cavern3.tscn",
		"REQ-29-F1: Before the rescue the Cavern 3 doorway must be open (no rocks, ExitToCavern3 live)")
	deadline = Time.get_ticks_msec() + 9000
	while not c4.is_rescued() and Time.get_ticks_msec() < deadline:
		if rocks.is_falling():
			saw_rocks_falling = true
			var view := _camera_view_rect(player)
			if not view.has_point(rocks.global_position):
				rocks_fall_framed = false
		if c4.is_camera_shaking() and landed_count[0] > 0:
			saw_shake = true
			max_shake = maxf(max_shake, (player.get_viewport().get_canvas_transform().origin - view_at_land[0]).length())
		await process_frame
	_check(c4.is_rescued(), "REQ-13: Pegasus must be marked rescued after victory pan")
	_check(saw_rocks_falling and rocks_fall_framed,
		"REQ-29-F0: The victory pan must frame the Cavern 3 doorway while the rocks fall (seen=%s, framed=%s)" % [str(saw_rocks_falling), str(rocks_fall_framed)])
	_check(landed_count[0] == 1 and shake_after_land[0] and saw_shake and max_shake >= 4.0 and max_shake <= 7.0 * 1.5 + 0.01,
		"REQ-29-F0: The rocks landing must visibly shake the screen, by up to about 7px, even against the room's left edge (landed=%d, shake=%s, max=%.2f)" % [landed_count[0], str(saw_shake), max_shake])
	_check(player.camera.position == cam_rest and not c4.is_camera_shaking() and player.camera.offset == Vector2.ZERO,
		"REQ-29-F0: After the pan the camera must be back at rest (position=%s, rest=%s)" % [str(player.camera.position), str(cam_rest)])
	_check(rocks.is_blocking() and c4.is_doorway_blocked() and c4.exit_to_cavern3.target_room_path.is_empty(),
		"REQ-29: After the victory pan the rocks must block the Cavern 3 doorway and ExitToCavern3 must be off")
	_check(c4.storm_hat.is_dismissed, "REQ-13: CavernStormHat must be blasted out skylight and dismissed")
	_check(not c4.are_spotlights_active(), "REQ-13: Spotlights must deactivate on victory")
	_check(c4.is_skylight_exit_open(), "REQ-13: ExitToCavern5 must open after rescue")
	_check(c4.skylight_glow is RainbowBeam and c4.skylight_glow.visible and is_equal_approx(c4.skylight_glow.extent, 1.0)
		and c4.skylight_glow.get_band_count() >= 6,
		"Visual: The rescue rainbow beam must have shot up to full height")
	_check(gs.has_pegasus_flight, "REQ-13: Victory must unlock pegasus_flight ability")

	await process_frame
	await process_frame
	# REQ-32-F3, REQ-32-F8: Pegasus's two victory pages first, in the default colour, no clue yet.
	for victory_key: String in ["CAVERN4_VICTORY", "CAVERN4_VICTORY_2"]:
		_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe(victory_key),
			"REQ-32-F3: The victory must show %s next (got '%s')" % [victory_key, world.dialogue_box.get_current_text()])
		_check(world.dialogue_box.text_label.get_theme_color("font_color") != world.dialogue_box.CLUE_TEXT_COLOR,
			"REQ-32-F8: %s must use the default dialogue colour" % victory_key)
		_check(not gs.has_clue("clue_straw_hat") and not world.clue_popup.is_open(), "REQ-28-F5: No clue before the clue line closes")
		await _check_frozen_while_reading(player, c4, "%s page" % victory_key)
		world.dialogue_box.advance()
		await process_frame
	# REQ-28-F2, REQ-28-F2a: Pegasus's clue line, in the yellow clue colour.
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_CLUE_1"),
		"REQ-28-F2, REQ-32-F3: The third victory page must be PEGASUS_CLUE_1")
	var clue_color: Color = world.dialogue_box.text_label.get_theme_color("font_color")
	_check(clue_color == world.dialogue_box.CLUE_TEXT_COLOR,
		"REQ-28-F2a: PEGASUS_CLUE_1 must render in DialogueBox.CLUE_TEXT_COLOR (got %s)" % str(clue_color))
	_check(not gs.has_clue("clue_straw_hat") and not world.clue_popup.is_open(), "REQ-28-F5: Still no clue while the clue line is open")
	# REQ-28-F7: arrows and jump do nothing while a page is open; no hazard fires.
	await _check_frozen_while_reading(player, c4, "PEGASUS_CLUE_1 page")
	world.dialogue_box.advance()
	await process_frame
	await process_frame
	_check(gs.has_clue("clue_straw_hat"), "REQ-13, REQ-28-F5: Closing the clue line must collect Clue #2 (clue_straw_hat)")
	_check(world.clue_popup.is_open() and world.clue_popup.current_clue_id == "clue_straw_hat",
		"REQ-13: CluePopup must display clue_straw_hat")
	var menu_hint: Label = world.clue_popup.menu_hint_label
	var close_hint: Label = world.clue_popup.hint_label
	_check(menu_hint.is_visible_in_tree() and menu_hint.text == Loc.tr_safe("CLUE_MENU_HINT") and menu_hint.text.contains("צ")
		and close_hint.text == Loc.tr_safe("UI_DONE") and menu_hint.get_index() == close_hint.get_index() - 1,
		"REQ-34, REQ-34-F1, REQ-34-F2: Straw-hat popup must show CLUE_MENU_HINT right above its close prompt")
	var popup_panel: Control = world.clue_popup.get_node("Root/Center/Panel")
	_check(Rect2(Vector2.ZERO, Vector2(480, 270)).encloses(popup_panel.get_global_rect()),
		"REQ-36-F3: Straw-hat popup must fit the 480x270 screen (got %s)" % str(popup_panel.get_global_rect()))
	_check(not world.dialogue_box.is_open(), "REQ-28-F5a: The onward line must wait for the popup")
	await _check_frozen_while_reading(player, c4, "Clue #2 popup")
	world.clue_popup.close()
	await process_frame
	await process_frame
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_ONWARD"),
		"REQ-28-F5a: Closing the Clue #2 popup must show PEGASUS_ONWARD")
	_check(not player.input_enabled, "REQ-28-F7: Lily must stay frozen from the popup into the onward line")
	await _check_frozen_while_reading(player, c4, "PEGASUS_ONWARD page")
	world.dialogue_box.advance()
	await process_frame
	await process_frame
	_check(not world.dialogue_box.is_open() and player.input_enabled, "REQ-28: Closing the onward line must unfreeze Lily")

	# REQ-13 reload check: reloading Cavern 4 skips boss hazards, keeps exit open, and backfills missing clue.
	gs.collected_clues.erase("clue_straw_hat")
	# REQ-32-F9: go through a real save and load, not only a room re-entry.
	var save_mgr = root.get_node("SaveManager")
	var saved: bool = save_mgr.save_slot("slot_2")
	var loaded: bool = save_mgr.load_slot("slot_2")
	save_mgr.delete_slot("slot_2")
	_check(saved and loaded, "REQ-32-F9: The rescued state must round-trip through a manual save slot")
	world.load_room("res://scenes/world/Cavern4.tscn", "from_cavern_3")
	await process_frame
	await process_frame
	await physics_frame
	var c4_reloaded = world.current_room
	_check(c4_reloaded.is_rescued() and c4_reloaded.storm_hat.is_dismissed and c4_reloaded.is_skylight_exit_open(),
		"REQ-13: Reloading Cavern4 after rescue must skip boss hazards and keep Cavern5 exit open")
	_check(not c4_reloaded.is_camera_pan_active(), "REQ-13, REQ-32-F9: Reloading Cavern4 after rescue must start no pan (neither intro nor victory)")
	_check(not world.dialogue_box.is_open(), "REQ-32-F9: Loading a save of a rescued Cavern4 must skip both victory pages")
	_check(c4_reloaded.is_doorway_blocked() and c4_reloaded.fallen_rocks.is_blocking() and not c4_reloaded.altar.is_away(),
		"REQ-29-F3: Reloading Cavern4 before the Room 5 landing must keep the rocks and Pegasus on the dais")
	_check(gs.has_clue("clue_straw_hat"), "REQ-13: Reloading Cavern4 with pegasus_flight must backfill missing clue_straw_hat")
	if world.clue_popup.is_open():
		world.clue_popup.close()
		await process_frame

	# PegasusAltar one-way platform and feeding interaction (like UnicornCage).
	var altar = c4_reloaded.altar
	var dais_platform = altar.get_node_or_null("DaisPlatform") as StaticBody2D
	var dais_shape = dais_platform.get_node_or_null("CollisionShape2D") as CollisionShape2D if dais_platform != null else null
	_check(dais_platform != null and dais_shape != null and dais_shape.one_way_collision,
		"PegasusAltar must have a one-way DaisPlatform StaticBody2D")
	player.place_at(altar.global_position + Vector2(0.0, -14.0))
	await _step_physics(8)
	_check(player.is_on_floor() and player.global_position.y < altar.global_position.y,
		"Lily must be able to stand on top of PegasusAltar's one-way platform (y=%s)" % str(player.global_position.y))

	var sfx = root.get_node("SfxPlayer")
	altar._on_interact_body_entered(player)
	await process_frame
	_check(altar.feed_prompt_root.visible, "Rescued Pegasus should show feed prompt when Lily stands nearby")
	altar._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(sfx.last_played == "crunch_bite", "Feeding Pegasus should play crunch_bite SFX")
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_FEED_THANKS"),
		"Feeding Pegasus should open Hebrew 'Yummy! Thanks!' dialogue")
	altar._on_interact_body_exited(player)
	world.dialogue_box.close()
	await process_frame
	await process_frame
	_check(not world.dialogue_box.is_open() and player.input_enabled,
		"Closing Pegasus feed dialogue should re-enable player input")


func _test_flight_and_air_dash_cap(player, gs) -> void:
	_check(gs.has_pegasus_flight, "Expected pegasus_flight unlocked for REQ-14 tests")
	player.place_at(Vector2(100.0, 224.0))
	await _step_physics(4)

	# Single jump -> hold jump descending -> verify glide caps fall speed around 55 px/s.
	Input.action_press("jump")
	await _step_physics(16)
	var max_glide_vy := 0.0
	var saw_glide := false
	for _i in range(30):
		await physics_frame
		if player.velocity.y > 0.0:
			max_glide_vy = maxf(max_glide_vy, player.velocity.y)
			if player._flight.is_gliding:
				saw_glide = true
	_check(saw_glide and max_glide_vy <= 56.0,
		"REQ-14: Held descent with pegasus_flight must glide at <= 55 px/s (saw_glide=%s, max_vy=%.1f)" % [str(saw_glide), max_glide_vy])

	# Release & tap jump mid-air (out of glide) -> fires Double Jump and cancels glide!
	Input.action_release("jump")
	await process_frame
	await physics_frame
	Input.action_press("jump")
	await _step_physics(2)
	_check(player.velocity.y <= -260.0 and not player._flight.is_gliding,
		"REQ-14: Mid-air jump tap out of glide must fire Double Jump (~-310 px/s) and cancel glide (vy=%.1f)" % player.velocity.y)
	Input.action_release("jump")
	await process_frame
	await _step_physics(4)
	# Second mid-air jump tap before landing must be rejected.
	var vy_mid: float = player.velocity.y
	Input.action_press("jump")
	await _step_physics(2)
	Input.action_release("jump")
	await process_frame
	_check(player.velocity.y >= vy_mid - 5.0,
		"REQ-14: Second mid-air Double Jump before landing must be rejected")

	# Measure full Double Jump vertical reach from floor (~114px).
	player.place_at(Vector2(100.0, 224.0))
	await _step_physics(3)
	Input.action_press("jump")
	var peak_y := 224.0
	for _i in range(18):
		await physics_frame
		peak_y = minf(peak_y, player.global_position.y)
	Input.action_release("jump")
	await process_frame
	await physics_frame
	Input.action_press("jump")
	for _i in range(24):
		await physics_frame
		peak_y = minf(peak_y, player.global_position.y)
	Input.action_release("jump")
	await process_frame
	var total_reach := 224.0 - peak_y
	_check(total_reach >= 100.0,
		"REQ-14: Double Jump total vertical reach must be >= 100px (~114px), got %.1fpx" % total_reach)

	# REQ-14-F1: Air-dash, then Double Jump without landing, then press dash again -> rejected!
	player.place_at(Vector2(100.0, 224.0))
	await _step_physics(3)
	Input.action_press("jump")
	await _step_physics(8)
	Input.action_release("jump")
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	_check(player.state == player.State.DASH, "REQ-14-F1: First Air-Dash should start")
	await _step_physics(16)
	Input.action_press("jump")
	await _step_physics(2)
	_check(player.velocity.y < -200.0, "REQ-14-F1: Double Jump should fire after Air-Dash")
	await _step_physics(8)
	Input.action_release("jump")
	player._dash_cooldown_timer = 0.0
	_check(not player.is_on_floor(), "REQ-14-F1: Player should still be airborne for second air-dash check")
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	_check(player.state != player.State.DASH,
		"REQ-14-F1: Second Air-Dash after Double Jump without landing must be rejected")


func _test_cavern1_high_chest(world, player) -> void:
	world.load_room("res://scenes/world/Cavern1.tscn", "from_room_5")
	await process_frame
	await process_frame
	await physics_frame
	var c1 = world.current_room
	var chest = c1.get_node_or_null("FlightTeaseChest")
	_check(chest != null, "REQ-15: Cavern1 FlightTeaseChest must exist")
	if chest == null:
		return
	# From one-way ledge (row 11 => y=176, cols 16..20), jump + Double Jump up past the solid alcove edge (col 15 => x=256), then steer left onto y=80!
	player.place_at(Vector2(268.0, 176.0))
	await _step_physics(4)
	Input.action_press("jump")
	await _step_physics(16)
	Input.action_release("jump")
	await physics_frame
	await process_frame
	await physics_frame
	Input.action_press("jump")
	var reached_chest_ledge := false
	for i in range(48):
		await physics_frame
		if player.global_position.y < 92.0:
			Input.action_press("move_left")
		if i == 18:
			Input.action_release("jump")
		if player.is_on_floor() and player.global_position.y <= 82.0:
			reached_chest_ledge = true
			break
	Input.action_release("jump")
	Input.action_release("move_left")
	await physics_frame
	await process_frame
	_check(reached_chest_ledge,
		"REQ-15: Cavern1 FlightTeaseChest ledge (y=80) must be reachable with Double Jump (y=%.1f)" % player.global_position.y)


func _test_cavern5_and_room5_landing(world, player) -> void:
	var gs = root.get_node("GameState")
	# Pegasus hasn't gone outside yet, so his rainbow still runs up the shaft.
	gs.glade_hat_flight_played = false
	world.load_room("res://scenes/world/Cavern5.tscn", "from_cavern_4")
	await process_frame
	await process_frame
	await physics_frame
	var c5 = world.current_room
	_check(c5.room_id == "cavern_5", "Expected Cavern5 room")
	_check(not _has_rigid_body(c5), "INV-4: Cavern5 must contain zero RigidBody2D")
	var c5_beam = c5.get_node_or_null("CavernBackdrop/PegasusBeam")
	_check(c5_beam is RainbowBeam and c5_beam.visible and is_equal_approx(c5_beam.global_position.x, 248.0)
		and c5_beam.base_y >= float(c5.camera_bounds.end.y),
		"Visual: Cavern5 must continue the Pegasus rainbow beam up from the floor hole (x=248) in its backdrop")
	var sky_exit = c5.get_node_or_null("ExitToRoom5Sky")
	_check(sky_exit != null and sky_exit.target_room_path == "res://scenes/world/Room5.tscn" and sky_exit.target_spawn_name == "from_cavern_5",
		"REQ-15: Cavern5 ExitToRoom5Sky must target Room5.tscn spawn from_cavern_5")
	_check(c5.get_node_or_null("ExitToRoom1Sky") == null and c5.get_node_or_null("Spawns/from_room_5") != null
		and c5.get_node_or_null("Spawns/from_room_1") == null,
		"REQ-15-F7: Cavern5 must name its skylight exit ExitToRoom5Sky and its return spawn from_room_5")

	# Transition out of Cavern 5 skylight into Room 5 -> lands directly on a walkable Pinkish Cloud!
	# The hat flight is covered by the Story 8 checks; here it has already played.
	gs.glade_hat_flight_played = true
	world.load_room("res://scenes/world/Room5.tscn", "from_cavern_5")
	await process_frame
	await process_frame
	await _step_physics(6)
	var r5 = world.current_room
	_check(r5.room_id == "room_5", "REQ-15: Cavern5 skylight must exit into Room5")
	_check(player.is_on_floor() and absf(player.global_position.y - (-32.0)) < 2.0,
		"REQ-15: Exiting Cavern5 must land Lily directly on walkable Pinkish Cloud at y=-32 (y=%.1f, floor=%s)" % [player.global_position.y, str(player.is_on_floor())])
	_check(r5.pink_cloud_tiles != null
		and r5.pink_cloud_tiles.get_cell_source_id(r5.pink_cloud_tiles.local_to_map(player.global_position + Vector2(0.0, 1.0))) != -1,
		"REQ-15: Room5 skylight landing must be a PinkCloudTiles cell")
	_check(player.input_enabled and r5.get_fleeing_hat() == null, "REQ-26-F1: No hat and input on once the flight has played")
	var r5_arch_exit = r5.get_node_or_null("ExitToCavern5")
	_check(r5.get_node_or_null("SkyReturnArch") != null and r5_arch_exit != null
		and r5_arch_exit.target_room_path == "res://scenes/world/Cavern5.tscn" and r5_arch_exit.target_spawn_name == "from_room_5"
		and not r5_arch_exit.ignore_height and r5_arch_exit.requires_interact,
		"REQ-15-F7, REQ-30: Room5 must hold SkyReturnArch + ExitToCavern5 (Cavern5.tscn / from_room_5, ignore_height = false, requires_interact)")
	_check(r5.get_node("SkyReturnArch").visible and r5.is_sky_arch_open(), "Room5's sky arch must show and work once Pegasus is free")
	# Before Pegasus is free, the sky arch is invisible and intangible.
	gs.has_pegasus_flight = false
	world.load_room("res://scenes/world/Room5.tscn", "from_cavern_5", false)
	await process_frame
	await process_frame
	await _step_physics(4)
	var r5_locked = world.current_room
	player.place_at(r5_locked.exit_to_cavern5.global_position + Vector2(0.0, 24.0))
	await _step_physics(4)
	_check(not r5_locked.get_node("SkyReturnArch").visible and not r5_locked.is_sky_arch_open()
		and not r5_locked.sky_arch_prompt_root.visible,
		"Room5's sky arch and its prompt must be hidden until Pegasus is free")
	# Sent through the viewport, so the disabled exit gets it only if its gate is broken.
	world._transition_cooldown = 0.0
	root.push_input(_action_event("interact", true))
	var left_locked_r5 := false
	for _f in range(10):
		await physics_frame
		await process_frame
		if world.current_room != r5_locked:
			left_locked_r5 = true
			break
	root.push_input(_action_event("interact", false))
	_check(not left_locked_r5, "ק at Room5's locked sky arch must not leave Room 5")
	gs.has_pegasus_flight = true

	# Room 1 keeps its canopy but no longer holds the return arch or the moved chests.
	world.load_room("res://scenes/world/Room1.tscn", "start")
	await process_frame
	await process_frame
	await _step_physics(4)
	var r1 = world.current_room
	_check(r1.room_id == "room_1", "Expected room_1 for the canopy checks")
	_check(r1.get_node_or_null("SkyReturnArch") == null and r1.get_node_or_null("ExitToCavern5") == null
		and r1.get_node_or_null("Spawns/from_cavern_5") == null,
		"REQ-15-F7: Room1 must have no SkyReturnArch, ExitToCavern5 or from_cavern_5 spawn")
	_check(r1.get_node_or_null("GladeCanopyChest") == null and r1.get_node_or_null("CloudyPeaksChest") == null,
		"REQ-15-F8: GladeCanopyChest and CloudyPeaksChest must have moved out of Room1")
	_check(r1.pink_cloud_tiles.get_cell_source_id(Vector2i(31, -4)) != -1 and r1.pink_cloud_tiles.get_cell_source_id(Vector2i(39, -4)) != -1,
		"REQ-15: Room1 right pink cloud must span cols 31..39 at row -4")

	# Verify Double Jump from Room 1's y=128 ledge reaches the lowest Pinkish Cloud (y=32)!
	player.place_at(Vector2(400.0, 128.0))
	await _step_physics(4)
	Input.action_press("jump")
	await _step_physics(17)
	Input.action_release("jump")
	await process_frame
	await physics_frame
	Input.action_press("jump")
	var landed_pink_cloud := false
	for i in range(40):
		await physics_frame
		if i == 16:
			Input.action_release("jump")
		if player.is_on_floor() and absf(player.global_position.y - 32.0) < 2.0:
			landed_pink_cloud = true
			break
	Input.action_release("jump")
	await process_frame
	_check(landed_pink_cloud,
		"REQ-15: With pegasus_flight, Double Jump from y=128 ledge must land on Room1's lowest pink cloud y=32 (y=%.1f)" % player.global_position.y)

	# REQ-15-F6: Cloudy Peaks terrace (the lane's last cloud) holds CloudyPeaksSign; FlowerPier stays.
	var peaks_sign = r1.get_node_or_null("CloudyPeaksSign")
	var flower_pier = r1.get_node_or_null("FlowerPier")
	_check(peaks_sign != null and flower_pier != null,
		"REQ-15: Room1 must include CloudyPeaksSign and FlowerPier")
	if peaks_sign != null:
		_check(r1.pink_cloud_tiles.get_cell_source_id(r1.pink_cloud_tiles.local_to_map(peaks_sign.global_position + Vector2(0.0, 1.0))) != -1
			and is_equal_approx(peaks_sign.global_position.y, -144.0),
			"REQ-15-F6: CloudyPeaksSign must stand on the y=-144 Cloudy Peaks terrace cloud")

	# Verify world prompts stay inside Room1 camera_bounds!
	var r1_bounds := Rect2(r1.camera_bounds)
	for s_node in [peaks_sign, flower_pier]:
		if s_node != null and s_node.prompt_root != null:
			var pr: Control = s_node.prompt_root
			var rect := Rect2(pr.global_position, pr.size)
			_check(r1_bounds.encloses(rect),
				"Room1 prompt %s rect %s must stay inside camera_bounds %s" % [s_node.name, str(rect), str(r1_bounds)])

	# Inspect CloudyPeaksSign and FlowerPier -> verify dialogues open cleanly.
	peaks_sign.trigger_read()
	await process_frame
	_check(world.dialogue_box.is_open(), "REQ-15: CloudyPeaksSign must open dialogue")
	world.dialogue_box.close()
	await process_frame

	flower_pier.trigger_read()
	await process_frame
	_check(world.dialogue_box.is_open(), "REQ-15: FlowerPier must open sea-helper hint dialogue")
	world.dialogue_box.close()
	await process_frame

	# REQ-15-F8: moved chests keep their ids, rewards and dialogue.
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3")
	await process_frame
	await process_frame
	await physics_frame
	var canopy_chest = world.current_room.get_node_or_null("GladeCanopyChest")
	_check(canopy_chest != null and canopy_chest.chest_id == "room_1:pegasus_wings_chest"
		and canopy_chest.reward_outfit_id == "wings_pegasus" and canopy_chest.dialogue_key == "CHEST_WINGS_PEGASUS_FOUND"
		and canopy_chest.position == Vector2(440, -64),
		"REQ-15-F8: Room4 GladeCanopyChest must keep id/reward/dialogue at (440, -64)")
	if canopy_chest != null:
		_check(world.current_room.pink_cloud_tiles.get_cell_source_id(world.current_room.pink_cloud_tiles.local_to_map(canopy_chest.global_position + Vector2(0.0, 1.0))) != -1,
			"REQ-15-F8: GladeCanopyChest must sit on a Room4 lane cloud")
		canopy_chest.open_chest()
		await process_frame
		_check(gs.is_chest_opened("room_1:pegasus_wings_chest") and gs.unlocked_outfits.has("wings_pegasus"),
			"REQ-15-F8: Opening GladeCanopyChest must record its id and unlock wings_pegasus")
		_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("CHEST_WINGS_PEGASUS_FOUND"),
			"REQ-15-F8: GladeCanopyChest must show CHEST_WINGS_PEGASUS_FOUND")
		world.dialogue_box.close()
		await process_frame

	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	await physics_frame
	var peaks_chest = world.current_room.get_node_or_null("CloudyPeaksChest")
	_check(peaks_chest != null and peaks_chest.chest_id == "room_1:cloud_bow_chest"
		and peaks_chest.reward_outfit_id == "cloud_bow" and peaks_chest.dialogue_key == "CHEST_CLOUD_BOW_FOUND"
		and peaks_chest.position == Vector2(456, -128),
		"REQ-15-F8: Room2 CloudyPeaksChest must keep id/reward/dialogue at (456, -128)")
	if peaks_chest != null:
		_check(world.current_room.pink_cloud_tiles.get_cell_source_id(world.current_room.pink_cloud_tiles.local_to_map(peaks_chest.global_position + Vector2(0.0, 1.0))) != -1,
			"REQ-15-F8: CloudyPeaksChest must sit on a Room2 lane cloud")
		peaks_chest.open_chest()
		await process_frame
		_check(gs.is_chest_opened("room_1:cloud_bow_chest") and gs.unlocked_outfits.has("cloud_bow"),
			"REQ-15-F8: Opening CloudyPeaksChest must record its id and unlock cloud_bow")
		_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("CHEST_CLOUD_BOW_FOUND"),
			"REQ-15-F8: CloudyPeaksChest must show CHEST_CLOUD_BOW_FOUND")
		world.dialogue_box.close()
		await process_frame
	# The chest cloud (y=-128) needs a Double Jump from a cloud: a single jump from the arrival cloud
	# (y=-48) falls short, and a Double Jump drifting left lands on it.
	_check(gs.has_pegasus_flight, "Room2 chest-cloud reach checks need pegasus_flight")
	var r2_single: Dictionary = await _physics_jump(world, player, Vector2(504.0, -48.0), -1, false, false)
	_check(r2_single["on_start"] and r2_single["min_y"] > -128.0 and not is_equal_approx(r2_single["landed_y"], -128.0),
		"Room2 chest cloud must be out of single-jump reach from the arrival cloud (min_y=%.1f, landed=%.1f)" % [r2_single["min_y"], r2_single["landed_y"]])
	var r2_mid: Dictionary = await _physics_jump(world, player, Vector2(424.0, -32.0), 0, false, false)
	_check(r2_mid["on_start"] and r2_mid["min_y"] > -128.0,
		"Room2 chest cloud must be out of single-jump reach from the mid cloud (min_y=%.1f)" % r2_mid["min_y"])
	# Double Jump straight up from the mid cloud's right end (x 416..432 lies under the chest cloud): the 96px case.
	var r2_mid_double: Dictionary = await _physics_jump(world, player, Vector2(424.0, -32.0), 0, false, true)
	_check(r2_mid_double["on_start"] and absf(r2_mid_double["landed_y"] - (-128.0)) < 2.0,
		"Room2 chest cloud must be reachable with a Double Jump from the mid cloud (landed=%.1f)" % r2_mid_double["landed_y"])
	# Double Jump from the arrival cloud, steering left only until Lily is over the chest cloud's middle.
	player.place_at(Vector2(504.0, -48.0))
	await _step_physics(4)
	Input.action_press("move_left")
	Input.action_press("jump")
	var arrival_landed_y := INF
	for i in range(70):
		await physics_frame
		if player.global_position.x <= 460.0:
			Input.action_release("move_left")
		if i == 17:
			Input.action_release("jump")
		elif i == 19:
			Input.action_press("jump")
		elif i == 34:
			Input.action_release("jump")
		if i > 22 and player.is_on_floor():
			arrival_landed_y = player.global_position.y
			break
	Input.action_release("jump")
	Input.action_release("move_left")
	await physics_frame
	_check(absf(arrival_landed_y - (-128.0)) < 2.0 and player.global_position.x > 424.0 and player.global_position.x < 488.0,
		"Room2 chest cloud must be reachable with a Double Jump from the arrival cloud (landed y=%.1f x=%.1f)" % [arrival_landed_y, player.global_position.x])
	# An old save that already opened the chest keeps it open in its new room.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	var reloaded_chest = world.current_room.get_node_or_null("CloudyPeaksChest")
	_check(reloaded_chest != null and reloaded_chest.is_opened(), "REQ-15-F8: An already-opened CloudyPeaksChest must stay open")

	# Pause Menu World Map & Locket check: cavern_4, cavern_5 and room_5 displayed on map, Clue #2 in Locket.
	world.pause_menu.open()
	await process_frame
	var map_rooms: Array[String] = world.pause_menu.get_displayed_map_rooms()
	_check(map_rooms.has("cavern_4") and map_rooms.has("cavern_5") and map_rooms.has("room_5"),
		"REQ-15: PauseMenu World Map must show visited cavern_4, cavern_5 and room_5 (got %s)" % str(map_rooms))
	var locket_states: Array[Dictionary] = world.pause_menu.get_locket_slot_states()
	_check(locket_states.size() >= 2 and bool(locket_states[1].get("collected", false)) and bool(locket_states[1].get("has_texture", false)),
		"REQ-13: PauseMenu Locket slot 2 must display collected clue_straw_hat with texture")
	world.pause_menu.close()
	await process_frame

	# REQ-15-F9: map links cavern_5 <-> room_5, no room_1 sky link, room count unchanged.
	var graph = load("res://scripts/world/RoomGraph.gd")
	var c5_links: Array = graph.get_room("cavern_5").get("connections", [])
	var r5_links: Array = graph.get_room("room_5").get("connections", [])
	var r1_links: Array = graph.get_room("room_1").get("connections", [])
	_check(c5_links.has("room_5") and r5_links.has("cavern_5") and not c5_links.has("room_1") and not r1_links.has("cavern_5"),
		"REQ-15-F9: RoomGraph must link cavern_5 <-> room_5 and drop the room_1 sky link (c5=%s, r5=%s, r1=%s)" % [str(c5_links), str(r5_links), str(r1_links)])
	_check(graph.get_all_room_ids().size() == 12 and graph.ROOMS.size() == 12,
		"REQ-15-F9: RoomGraph room count must be 12 (Story 4 adds cavern_6)")


# --- Story 7: Cavern 4 storm clouds, lightning bolts and longer boss pans ------------------------
# Constants are read through instances (c4.ENTRY_HAT_HOLD), not class names: this SceneTree script
# compiles before the autoloads exist.

func _camera_view_rect(player) -> Rect2:
	var cam: Camera2D = player.camera
	var size: Vector2 = cam.get_viewport_rect().size / cam.zoom
	return Rect2(cam.get_screen_center_position() - size * 0.5, size)


func _test_story7_storm_clouds_and_pans(world, player, gs) -> void:
	gs.reset_for_tests()
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
	world.load_room("res://scenes/world/Cavern4.tscn", "from_cavern_3")
	var entry_start := Time.get_ticks_msec()
	await process_frame
	await process_frame
	await physics_frame

	var c4 = world.current_room
	_check(c4 != null and c4.room_id == "cavern_4" and not c4.is_rescued(), "Story7: expected a fresh Cavern4")
	if c4 == null:
		return

	# REQ-25 constants: altar 1.0s, hat 1.5s, rage 2.5s, and Room4 0.8 < 1.2 < hat hold.
	_check(is_equal_approx(c4.ENTRY_ALTAR_HOLD, 1.0) and is_equal_approx(c4.ENTRY_HAT_HOLD, 1.5)
		and is_equal_approx(c4.RAGE_HOLD, 2.5),
		"REQ-25: Cavern4 holds must be altar 1.0 / hat 1.5 / rage 2.5 (got %.2f / %.2f / %.2f)"
		% [c4.ENTRY_ALTAR_HOLD, c4.ENTRY_HAT_HOLD, c4.RAGE_HOLD])
	var room4_scene := load("res://scenes/world/Room4.tscn") as PackedScene
	var room4_probe = room4_scene.instantiate()
	var room4_hold: float = room4_probe.INTRO_HOLD
	room4_probe.free()
	_check(is_equal_approx(room4_hold, 1.2) and room4_hold > 0.8 and room4_hold < c4.ENTRY_HAT_HOLD,
		"REQ-25-F3: Room4 intro hold must be 1.2s, between 0.8s and the Cavern4 hat hold (got %.2f)" % room4_hold)

	# REQ-24: hat cloud visible, drawn below HatVisual.
	var hat = c4.storm_hat
	var hat_cloud = hat.get_node_or_null("StormCloud")
	var hat_visual = hat.get_node_or_null("HatVisual")
	_check(hat_cloud != null and "darkness" in hat_cloud and hat_cloud.is_visible_in_tree(),
		"REQ-24: CavernStormHat/StormCloud must be visible while the hat is present")
	if hat_cloud != null and hat_visual != null:
		_check(hat_cloud.z_index < hat_visual.z_index and hat_cloud.get_index() < hat_visual.get_index(),
			"REQ-24: Hat StormCloud must draw behind HatVisual (z %d vs %d)" % [hat_cloud.z_index, hat_visual.z_index])

	# REQ-24-F1: spotlight clouds hidden before escalation.
	var lights: Array = c4.get_spotlights()
	_check(lights.size() == 3, "Story7: Cavern4 must have three ceiling spotlights (got %d)" % lights.size())
	var all_hidden := true
	for light in lights:
		if light.get_cloud() == null or light.get_bolt() == null or light.get_cloud().visible or light.get_bolt().visible:
			all_hidden = false
	_check(all_hidden, "REQ-24-F1: Spotlight clouds and bolts must exist and stay hidden before escalation")

	# REQ-25, REQ-25-F1, REQ-25-F4: entry pan length, frozen input and hat strikes on every sampled frame.
	_check(c4.is_camera_pan_active(), "REQ-25: Fresh Cavern4 entry must start the entry pan")
	var entry_strikes: int = hat.strike_count
	var entry_frozen := true
	var entry_deadline := entry_start + 8000
	while c4.is_camera_pan_active() and Time.get_ticks_msec() < entry_deadline:
		if player.input_enabled or hat.strike_count != entry_strikes:
			entry_frozen = false
		await process_frame
	var entry_ms := Time.get_ticks_msec() - entry_start
	_check(not c4.is_camera_pan_active(), "REQ-25: Cavern4 entry pan must finish")
	_check(entry_ms >= int((0.9 + 1.0 + 0.9 + 1.5) * 1000.0),
		"REQ-25-F1: Entry pan must last >= 4.3s (took %d ms)" % entry_ms)
	_check(entry_frozen, "REQ-25-F4: Input must stay disabled and the hat must not strike during the entry pan")
	await process_frame
	await process_frame
	_check(world.dialogue_box.is_open(), "REQ-25: Intro dialogue must follow the entry pan")
	world.dialogue_box.close()
	await process_frame
	await physics_frame

	# Solve Wing 1 and Wing 2 to reach the Beam-2 rage pan.
	player.place_at(Vector2(36.0, 224.0))
	c4.get_node("Wing1CrackedWall").shatter()
	c4.get_node("Wing1Mirror").try_flip_from_dash(201)
	await _step_physics(4)
	var w2_block = c4.get_node("Wing2StarBlock")
	w2_block.global_position = c4.get_node("Wing2MoonButton").global_position
	await _step_physics(4)
	_check(not c4.is_escalated(), "Story7: Escalation must not start before Beam 2")
	for light in lights:
		_check(not light.get_cloud().visible, "REQ-24-F1: Spotlight clouds must stay hidden before Beam 2")
	c4.get_node("Wing2Mirror").try_flip_from_dash(202)
	var rage_start := Time.get_ticks_msec()
	await process_frame
	_check(c4.is_escalated() and c4.is_camera_pan_active(), "REQ-25-F2: Beam 2 must start the rage pan")

	# REQ-24-F1, REQ-24-F4, REQ-24-F5, REQ-25-F2, REQ-25-F4: sample every frame of the rage pan.
	var demo_light = c4._get_demo_spotlight()
	var rage_strikes: int = hat.strike_count
	var rage_frozen := true
	var rage_dialogue := false
	var clouds_framed := true
	var framed_samples := 0
	var mid_roll_samples := 0
	var mid_roll_framed := true
	var cloud_before_arrival := false
	var saw_demo_bolt := false
	var bolt_outside_strike := false
	var demo_poofed := false
	var rage_deadline := rage_start + 6500
	while c4.is_camera_pan_active() and Time.get_ticks_msec() < rage_deadline:
		if player.input_enabled or hat.strike_count != rage_strikes:
			rage_frozen = false
		if world.dialogue_box.is_open():
			rage_dialogue = true
		if player.state == player.State.DIZZY_POOF:
			demo_poofed = true
		var elapsed := Time.get_ticks_msec() - rage_start
		var view := _camera_view_rect(player)
		for light in lights:
			var cl = light.get_cloud()
			var cy: float = cl.global_position.y
			var in_view: bool = cy >= view.position.y and cy <= view.end.y
			# Before the 0.5s camera move arrives, the clouds must not be shown yet.
			if elapsed < 450 and cl.visible:
				cloud_before_arrival = true
			# Mid roll-in (fading in): the cloud must already be on screen.
			if cl.visible and cl.modulate.a > 0.0 and cl.modulate.a < 1.0:
				mid_roll_samples += 1
				if not in_view:
					mid_roll_framed = false
			# Rest of the hold, after the 0.8s roll-in and before the 0.5s return.
			if elapsed > 1450 and elapsed < 2900:
				framed_samples += 1
				if not cl.visible or not in_view:
					clouds_framed = false
			if light.get_bolt().visible != (light.phase == light.Phase.STRIKE):
				bolt_outside_strike = true
		if demo_light != null and demo_light.get_bolt().visible:
			saw_demo_bolt = true
		await process_frame
	var rage_ms := Time.get_ticks_msec() - rage_start
	_check(not c4.is_camera_pan_active(), "REQ-25-F2: Rage pan must finish")
	_check(rage_ms >= int((0.5 + 2.5) * 1000.0), "REQ-25-F2: Rage pan must last >= 3.0s (took %d ms)" % rage_ms)
	_check(rage_frozen, "REQ-25-F4: Input must stay disabled and the hat must not strike during the rage pan")
	_check(not rage_dialogue, "REQ-25-F2: Zero dialogue during the rage pan")
	_check(not cloud_before_arrival, "REQ-24-F4: Spotlight clouds must stay hidden until the rage pan's camera arrives")
	_check(mid_roll_samples > 0 and mid_roll_framed,
		"REQ-24-F4: The cloud roll-in must play inside the camera view (mid-roll-in samples=%d)" % mid_roll_samples)
	_check(framed_samples > 0 and clouds_framed,
		"REQ-24-F4: Spotlight clouds must be visible and inside the camera view during the rage hold (samples=%d)" % framed_samples)
	_check(saw_demo_bolt, "REQ-24-F5: The demo strike must show its Bolt")
	_check(not bolt_outside_strike, "REQ-24-F3: A Bolt must be visible exactly while its spotlight is in STRIKE")
	_check(not demo_poofed, "INV-1: The demo strike must not hit Lily")
	await process_frame
	_check(c4.are_spotlights_active(), "REQ-25-F2: Spotlights must activate after the rage pan")
	_check(not world.dialogue_box.is_open(), "REQ-25-F2: No dialogue after the rage pan")
	var clouds_full := true
	for light in lights:
		var cl = light.get_cloud()
		if not cl.visible or not is_equal_approx(cl.modulate.a, 1.0) or not is_equal_approx(cl.position.y, 4.0):
			clouds_full = false
	_check(clouds_full, "REQ-24-F1: Spotlight clouds must be fully rolled in (alpha 1, y 4) after the rage pan")
	var lamps_hidden := true
	var column_below_cloud := true
	for light in lights:
		var lamp = light.get_node_or_null("Lamp")
		if lamp == null or lamp.visible:
			lamps_hidden = false
		var cloud_base: float = light.get_cloud().position.y + 10.0
		if light.get_column_rect().position.y - light.global_position.y < cloud_base - 0.01:
			column_below_cloud = false
	_check(lamps_hidden, "REQ-24-F1: Spotlight lamps must hide while their storm cloud is showing")
	_check(column_below_cloud, "REQ-24-F1: Spotlight columns must start at the cloud's base, not inside it")

	# Keep the hat and other lights out of the way for deterministic bolt checks.
	hat.active = false
	await physics_frame
	var light0 = lights[0]
	var cloud0 = light0.get_cloud()
	var bolt0 = light0.get_bolt()

	# REQ-24-F2: telegraph darkens the cloud; cooldown returns it to idle.
	light0.phase = light0.Phase.TELEGRAPH
	light0._timer = 0.5
	light0._apply_visuals()
	_check(cloud0.darkness > cloud0.IDLE_DARKNESS and is_equal_approx(cloud0.darkness, cloud0.TELEGRAPH_DARKNESS),
		"REQ-24-F2: Telegraph must raise the spotlight cloud's darkness (got %.2f)" % cloud0.darkness)
	_check(not bolt0.visible, "REQ-24-F3: Bolt must stay hidden during TELEGRAPH")
	light0.phase = light0.Phase.COOLDOWN
	light0._timer = 2.0
	light0._apply_visuals()
	_check(is_equal_approx(cloud0.darkness, cloud0.IDLE_DARKNESS), "REQ-24-F2: Cooldown must return the cloud to idle darkness")

	# REQ-24-F3: normal strike that misses still shows the bolt.
	player.place_at(Vector2(36.0, 224.0))
	await _step_physics(2)
	light0.phase = light0.Phase.STRIKE
	light0._timer = 0.3
	light0._apply_visuals()
	await _step_physics(2)
	_check(bolt0.visible and player.state != player.State.DIZZY_POOF,
		"REQ-24-F3: A missed strike must still show the Bolt")
	var bolt_ok: bool = bolt0.points.size() >= 3
	for pt in bolt0.points:
		if pt.y < 12.0 - 0.01 or pt.y > light0.column_height + 0.01 or absf(pt.x) > light0.column_half_width:
			bolt_ok = false
	_check(bolt_ok, "REQ-24-F3: Bolt zigzag must run inside the spotlight column")
	await _step_physics(30)
	_check(light0.phase != light0.Phase.STRIKE and not bolt0.visible, "REQ-24-F3: Bolt must hide when the strike ends")

	# REQ-24-F5: demo strike shows the bolt.
	light0.demo_strike()
	var demo_bolt_seen := false
	for _f in range(120):
		await physics_frame
		if bolt0.visible:
			demo_bolt_seen = true
		if light0.phase == light0.Phase.COOLDOWN or light0.phase == light0.Phase.IDLE:
			if demo_bolt_seen:
				break
	_check(demo_bolt_seen, "REQ-24-F5: demo_strike() must show the Bolt")

	# REQ-24-F6, INV-1: a strike that hits Lily causes only DIZZY_POOF.
	player.place_at(Vector2(light0.global_position.x, 224.0))
	await _step_physics(2)
	light0.phase = light0.Phase.STRIKE
	light0._timer = 0.3
	light0._apply_visuals()
	await _step_physics(2)
	_check(player.state == player.State.DIZZY_POOF and bolt0.visible,
		"REQ-24-F6: A spotlight strike hit must show the Bolt and cause DIZZY_POOF")
	await _step_physics(44)
	_check(player.state != player.State.DIZZY_POOF and gs.is_moon_button_locked("cavern_4:wing2_moon")
		and c4.get_lit_beam_count() == 2,
		"REQ-24-F6: After the poof, the locked button and two lit beams must survive")

	# deactivate() hides spotlight clouds; dismissing the hat hides its cloud.
	for light in lights:
		light.deactivate()
	var clouds_gone := true
	for light in lights:
		if light.get_cloud().visible or light.get_bolt().visible:
			clouds_gone = false
	_check(clouds_gone, "REQ-24-F1: deactivate() must hide spotlight clouds and bolts")
	hat.dismiss(true)
	_check(hat_cloud != null and not hat_cloud.is_visible_in_tree(), "REQ-24: Hat cloud must hide when the hat is dismissed")


# --- Story 8: glade sky lane from Cavern 5 above Room 5 back to Room 1 ----------------------------
# Constants are read through instances (r5.HAT_FLIGHT_DURATION, exit.SKY_ABOVE_Y), not class names.

func _load_and_settle(world, path: String, spawn: String) -> void:
	world.load_room(path, spawn)
	await process_frame
	await process_frame
	await _step_physics(4)


func _story8_setup(gs) -> void:
	gs.reset_for_tests()
	gs.intro_played = true
	gs.room2_tutorial_played = true
	gs.cavern1_tutorial_played = true
	gs.unlock_ability("unicorn_dash")
	gs.unlock_ability("pegasus_flight")
	gs.collect_clue("clue_sunflower_necklace")
	gs.collect_clue("clue_straw_hat")


func _close_open_modals(world) -> void:
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
	if world.clue_popup.is_open():
		world.clue_popup.close()
	await process_frame
	await process_frame


## Jump (with an optional air-dash at the peak) from `stand`, optionally holding `move_dir`.
## Returns {min_y, max_x, min_x, room_id}; stops early once Lily lands back on a floor.
func _physics_jump(world, player, stand: Vector2, move_dir: int, dash: bool, double_jump: bool) -> Dictionary:
	player.place_at(stand)
	await _step_physics(4)
	var start_room: String = world.current_room.room_id
	var on_start: bool = player.is_on_floor() and absf(player.global_position.y - stand.y) < 2.0
	var move_action := "move_right" if move_dir > 0 else "move_left"
	if move_dir != 0:
		Input.action_press(move_action)
	Input.action_press("jump")
	var min_y: float = player.global_position.y
	var max_x: float = player.global_position.x
	var min_x: float = player.global_position.x
	var landed_y := INF
	for i in range(70):
		await physics_frame
		if world.current_room == null or world.current_room.room_id != start_room:
			break
		min_y = minf(min_y, player.global_position.y)
		max_x = maxf(max_x, player.global_position.x)
		min_x = minf(min_x, player.global_position.x)
		if i == 17:
			Input.action_release("jump")
			if dash:
				Input.action_press("dash")
		elif i == 19:
			if dash:
				Input.action_release("dash")
			if double_jump:
				Input.action_press("jump")
		elif i == 34 and double_jump:
			Input.action_release("jump")
		if i > 22 and player.is_on_floor():
			landed_y = player.global_position.y
			break
	Input.action_release("jump")
	Input.action_release("dash")
	Input.action_release("move_left")
	Input.action_release("move_right")
	await process_frame
	await physics_frame
	return {
		"on_start": on_start,
		"min_y": min_y,
		"max_x": max_x,
		"min_x": min_x,
		"landed_y": landed_y,
		"room_id": world.current_room.room_id if world.current_room != null else "",
	}


func _lowest_cloud_top(room) -> float:
	var lowest := -INF
	if room.pink_cloud_tiles == null:
		return lowest
	for cell: Vector2i in room.pink_cloud_tiles.get_used_cells():
		lowest = maxf(lowest, float(cell.y * 16))
	return lowest


func _on_pink_cloud(room, pos: Vector2) -> bool:
	var tiles: TileMapLayer = room.get_node_or_null("PinkCloudTiles") as TileMapLayer
	if tiles == null:
		return false
	return tiles.get_cell_source_id(tiles.local_to_map(tiles.to_local(pos + Vector2(0.0, 1.0)))) != -1


func _test_story8_glade_sky_lane(world, player, gs, sm) -> void:
	await _close_open_modals(world)
	_story8_setup(gs)

	# --- REQ-15, REQ-26, REQ-26-F2, REQ-26-F3: first skylight exit plays the hat flight ---------------
	await _load_and_settle(world, "res://scenes/world/Cavern5.tscn", "from_room_5")
	await _close_open_modals(world)
	_check(world.current_room.room_id == "cavern_5" and player.global_position.distance_to(world.current_room.get_spawn_position("from_room_5")) < 24.0,
		"REQ-15-F7: Cavern5 from_room_5 spawn must place Lily in Cavern 5")
	await _step_physics(20)
	var sky_exit = world.current_room.get_node("ExitToRoom5Sky")
	sm.auto_save_enabled = true
	player.place_at(sky_exit.global_position + Vector2(0.0, 4.0))
	var arrived := false
	for _f in range(20):
		await physics_frame
		await process_frame
		if world.current_room != null and world.current_room.room_id == "room_5":
			arrived = true
			break
	sm.auto_save_enabled = false
	var r5 = world.current_room
	_check(arrived, "REQ-15: Entering Cavern5/ExitToRoom5Sky must load Room5")
	if not arrived:
		return
	var autosave_result: Dictionary = sm.read_slot_data("autosave")
	var autosave: Dictionary = autosave_result.get("data", {})
	_check(bool(autosave_result.get("ok", false)), "REQ-26-F1: The landing autosave must be written and readable")
	sm.delete_slot("autosave")
	_check(gs.glade_hat_flight_played and bool(autosave.get("glade_hat_flight_played", false))
		and String(autosave.get("current_spawn_name", "")) == "from_cavern_5",
		"REQ-26-F1: The flag must be set before the landing autosave (flag=%s, save=%s)" % [str(gs.glade_hat_flight_played), str(autosave.get("glade_hat_flight_played"))])
	var hat = r5.get_fleeing_hat()
	_check(hat != null and hat.get_node_or_null("HatVisual/GoldBand") != null and hat.get_node_or_null("StormCloud") == null,
		"REQ-26: First skylight landing must spawn the FleeingHat with the unicorn-fight WizardHat model (no storm cloud)")
	_check(r5._hat_flight_progress(0.5) < 0.5 and is_equal_approx(r5._hat_flight_progress(1.0), 1.0)
		and r5._hat_flight_progress(1.0) - r5._hat_flight_progress(0.9) > 10.0 * r5._hat_flight_progress(0.1),
		"REQ-26: The hat must speed up sharply as it flies (progress curve is a strong ease-in)")
	if hat != null:
		await process_frame
		await process_frame
		var start_view := _camera_view_rect(player)
		_check(absf(hat.global_position.x - start_view.get_center().x) < 8.0,
			"REQ-26: The hat must start in the horizontal middle of the screen (hat x %.1f, view centre %.1f)" % [hat.global_position.x, start_view.get_center().x])
	_check(not player.input_enabled and r5.is_camera_pan_active(), "REQ-26-F2: Input must be off while the hat flies")
	_check(is_equal_approx(r5.HAT_FLIGHT_DURATION, 2.5), "REQ-26-F2: HAT_FLIGHT_DURATION must be 2.5s")
	var hat_labels := 0
	if hat != null:
		for n in hat.find_children("*", "Label", true, false):
			hat_labels += 1
		for n in hat.find_children("*", "RichTextLabel", true, false):
			hat_labels += 1
	_check(hat_labels == 0, "INV-3: The FleeingHat must carry no player-facing text")
	var flight_start := Time.get_ticks_msec()
	var input_frozen := true
	var dialogue_seen := false
	var hat_left_view := false
	var hat_moved_left := true
	var last_hat_x: float = hat.global_position.x if hat != null else 0.0
	var paused_once := false
	var landed_on_cloud := false
	var deadline := flight_start + 6000
	while r5.is_camera_pan_active() and Time.get_ticks_msec() < deadline:
		var elapsed := Time.get_ticks_msec() - flight_start
		if not paused_once and elapsed > 700:
			paused_once = true
			world.open_pause_menu()
			await process_frame
			await process_frame
			world.pause_menu.close()
			await process_frame
		if player.input_enabled:
			input_frozen = false
		if world.dialogue_box.is_open():
			dialogue_seen = true
		var h = r5.get_fleeing_hat()
		if h != null:
			if h.global_position.x > last_hat_x + 0.01:
				hat_moved_left = false
			last_hat_x = h.global_position.x
			var view := _camera_view_rect(player)
			if h.global_position.x + 32.0 < view.position.x:
				hat_left_view = true
		await process_frame
	var flight_ms := Time.get_ticks_msec() - flight_start
	await process_frame
	await process_frame
	_check(not r5.is_camera_pan_active(), "REQ-26-F2: The hat-flight hold must finish")
	_check(flight_ms >= 2300, "REQ-26-F2: The hat flight must hold input for about 2.5s (took %d ms)" % flight_ms)
	_check(input_frozen, "REQ-26-F2: Input must stay off for the whole flight, including across a pause")
	_check(paused_once, "REQ-26-F2: The pause check must have run during the flight")
	_check(hat_moved_left and hat_left_view, "REQ-26-F3: The hat must fly left until it is outside the camera view")
	_check(r5.get_fleeing_hat() == null, "REQ-26-F3: The hat must be freed after the flight")
	_check(player.input_enabled, "REQ-26-F3: Input must return when the flight ends")
	_check(not dialogue_seen and not world.dialogue_box.is_open(), "INV-3: No dialogue may appear during the hat flight")
	await _step_physics(4)
	landed_on_cloud = player.is_on_floor() and _on_pink_cloud(r5, player.global_position)
	_check(landed_on_cloud, "REQ-15: Lily must stand on Room5's landing cloud after the flight (pos=%s)" % str(player.global_position))

	# REQ-30-F1: walking into the return arch on the landing cloud keeps Lily in Room 5 ...
	await _step_physics(16)
	Input.action_press("move_right")
	var left_room5 := false
	var r5_arch = r5.get_node("ExitToCavern5")
	var reached_arch := false
	for _f in range(90):
		await physics_frame
		await process_frame
		if not is_instance_valid(world.current_room) or world.current_room.room_id != "room_5":
			left_room5 = true
			break
		if r5_arch.overlaps_body(player):
			reached_arch = true
	Input.action_release("move_right")
	_check(reached_arch and not left_room5, "REQ-30-F1: Walking through Room5's SkyReturnArch must keep Lily in Room 5")
	# ... and pressing ק while standing in it goes back to Cavern 5 at from_room_5 (REQ-30).
	player.place_at(Vector2(r5_arch.global_position.x, -32.0))
	await _step_physics(4)
	await process_frame
	_check(r5_arch.can_interact() and r5.sky_arch_prompt_root.visible, "REQ-30-F2: Standing in the sky arch must show its prompt")
	r5_arch._unhandled_input(_action_event("interact", true))
	var back_in_c5 := false
	for _f in range(10):
		await physics_frame
		await process_frame
		if is_instance_valid(world.current_room) and world.current_room.room_id == "cavern_5":
			back_in_c5 = true
			break
	_check(back_in_c5 and gs.current_spawn_name == "from_room_5",
		"REQ-30, REQ-15-F7: ק in Room5's SkyReturnArch must load Cavern5 at from_room_5 (spawn=%s)" % gs.current_spawn_name)
	await _step_physics(4)
	_check(player.is_on_floor() and absf(player.global_position.y - (-192.0)) < 2.0,
		"REQ-15-F7: Cavern5 from_room_5 must stand Lily on the top ledge (pos=%s)" % str(player.global_position))

	# --- REQ-26-F1: landing again, or reloading that autosave, shows no hat --------------------------
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_cavern_5")
	_check(world.current_room.get_fleeing_hat() == null and player.input_enabled and not world.current_room.is_camera_pan_active(),
		"REQ-26-F1: A repeat skylight landing must show no hat and keep input on")
	gs.reset_for_tests()
	_check(not gs.glade_hat_flight_played, "REQ-26-F1: reset_for_tests must clear glade_hat_flight_played")
	_check(gs.from_save_dict(autosave), "REQ-26-F1: The landing autosave must load")
	_check(gs.glade_hat_flight_played, "REQ-26-F1: Loading the landing autosave must restore glade_hat_flight_played")
	await _load_and_settle(world, String(autosave.get("current_room_path", "")), String(autosave.get("current_spawn_name", "")))
	_check(world.current_room.room_id == "room_5" and world.current_room.get_fleeing_hat() == null and player.input_enabled,
		"REQ-26-F1: Loading the landing autosave must show no hat and keep input on")
	var legacy := autosave.duplicate()
	legacy.erase("glade_hat_flight_played")
	gs.from_save_dict(legacy)
	_check(not gs.glade_hat_flight_played, "REQ-26-F1: Saves without the key must load glade_hat_flight_played = false")
	await _close_open_modals(world)
	_story8_setup(gs)
	gs.glade_hat_flight_played = true

	# --- REQ-15-F2: sky doorways land on the next room's edge cloud; ground warps stay unchanged ------
	var warps := [
		["res://scenes/world/Room1.tscn", "from_room_2", "ExitToRoom2", "sky_from_room_1"],
		["res://scenes/world/Room2.tscn", "from_room_1", "ExitToRoom1", "sky_from_room_2"],
		["res://scenes/world/Room2.tscn", "from_room_1", "ExitToRoom3", "sky_from_room_2"],
		["res://scenes/world/Room3.tscn", "from_room_2", "ExitToRoom2", "sky_from_room_3"],
		["res://scenes/world/Room3.tscn", "from_room_2", "ExitToRoom4", "sky_from_room_3"],
		["res://scenes/world/Room4.tscn", "from_room_3", "ExitToRoom3", "sky_from_room_4"],
		["res://scenes/world/Room4.tscn", "from_room_3", "ExitToRoom5", "sky_from_room_4"],
		["res://scenes/world/Room5.tscn", "from_room_4", "ExitToRoom4", "sky_from_room_5"],
	]
	for w in warps:
		await _load_and_settle(world, w[0], w[1])
		await _close_open_modals(world)
		var room = world.current_room
		var room_name: String = room.room_id
		var room_iid: int = room.get_instance_id()
		var exit = room.get_node_or_null(w[2])
		_check(exit != null and exit.sky_spawn_name == w[3] and exit.ignore_height,
			"REQ-15-F2: %s/%s must keep ignore_height and use sky_spawn_name '%s'" % [room_name, w[2], w[3]])
		if exit == null:
			continue
		var probe := Node2D.new()
		room.add_child(probe)
		probe.position = Vector2(exit.position.x, 40.0)
		var ground_spawn: String = exit._spawn_for(probe)
		probe.position = Vector2(exit.position.x, exit.SKY_ABOVE_Y - 1.0)
		var sky_spawn: String = exit._spawn_for(probe)
		probe.free()
		_check(ground_spawn == exit.target_spawn_name and sky_spawn == w[3],
			"REQ-15-F2: %s/%s must use '%s' at y>=0 and '%s' above (got '%s' / '%s')" % [room_name, w[2], exit.target_spawn_name, w[3], ground_spawn, sky_spawn])
		await _step_physics(20)
		var target_path: String = exit.target_room_path
		player.place_at(Vector2(exit.global_position.x, -40.0))
		var moved := false
		for _f in range(20):
			await physics_frame
			await process_frame
			if is_instance_valid(world.current_room) and world.current_room.get_instance_id() != room_iid:
				moved = true
				break
		_check(moved and gs.current_room_path == target_path and gs.current_spawn_name == w[3],
			"REQ-15-F2: Crossing %s/%s above y=0 must load %s at '%s' (got %s / %s)" % [room_name, w[2], target_path, w[3], gs.current_room_path, gs.current_spawn_name])
		if not moved:
			continue
		var target = world.current_room
		var marker = target.get_node_or_null("Spawns/" + String(w[3]))
		_check(marker != null and _on_pink_cloud(target, marker.global_position),
			"REQ-15-F2: %s spawn '%s' must sit on a PinkCloudTiles cell" % [target.room_id, w[3]])
		await _step_physics(6)
		_check(player.is_on_floor() and marker != null and absf(player.global_position.y - marker.global_position.y) < 2.0,
			"REQ-15-F2: Lily must stand on the %s edge cloud after the sky warp (pos=%s)" % [target.room_id, str(player.global_position)])
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_room_4")
	var r5_cavern_exit = world.current_room.get_node_or_null("ExitToCavern1")
	_check(r5_cavern_exit != null and r5_cavern_exit.sky_spawn_name.is_empty() and r5_cavern_exit.ignore_height,
		"REQ-15-F2: Room5/ExitToCavern1 must stay full-height with no sky spawn")
	var c5_landing = world.current_room.get_node_or_null("Spawns/from_cavern_5")
	_check(c5_landing != null and _on_pink_cloud(world.current_room, c5_landing.global_position),
		"REQ-15: Room5 from_cavern_5 must sit on a PinkCloudTiles cell")

	# --- REQ-15-F3, REQ-15-F4, REQ-15-F5: pre-flight reach vs. the lowest cloud, then the on-ramp ------
	# [room, spawn, tallest pre-flight stand point, expected lowest cloud top]
	var reach := [
		["res://scenes/world/Room2.tscn", "from_room_1", Vector2(424, 144), 64.0],
		["res://scenes/world/Room3.tscn", "from_room_2", Vector2(300, 128), 32.0],
		["res://scenes/world/Room4.tscn", "from_room_3", Vector2(248, 144), 64.0],
		["res://scenes/world/Room5.tscn", "from_room_4", Vector2(720, 160), 64.0],
	]
	for r in reach:
		await _load_and_settle(world, r[0], r[1])
		await _close_open_modals(world)
		var room = world.current_room
		var lowest := _lowest_cloud_top(room)
		_check(is_equal_approx(lowest, r[3]), "REQ-15-F3: %s lowest cloud top must be y=%.0f (got %.0f)" % [room.room_id, r[3], lowest])
		_check(r[2].y - lowest >= 80.0, "REQ-15-F3: %s lowest cloud must be >= 80px above the tallest pre-flight surface" % room.room_id)
		gs.has_pegasus_flight = false
		var pre: Dictionary = await _physics_jump(world, player, r[2], 0, true, true)
		_check(pre["on_start"], "REQ-15-F3: Lily must stand on %s's tallest pre-flight surface at %s" % [room.room_id, str(r[2])])
		_check(pre["min_y"] > lowest, "REQ-15-F3, REQ-15-F4: %s pre-flight jump + air-dash must stay below the lowest cloud top %.0f (min_y=%.1f)" % [room.room_id, lowest, pre["min_y"]])
		gs.has_pegasus_flight = true
		var post: Dictionary = await _physics_jump(world, player, r[2], 0, false, true)
		_check(absf(float(post["landed_y"]) - lowest) < 2.0 and _on_pink_cloud(room, player.global_position),
			"REQ-15-F5: %s Double Jump at the peak must land on the on-ramp cloud y=%.0f (landed_y=%s, pos=%s)" % [room.room_id, lowest, str(post["landed_y"]), str(player.global_position)])

	# --- Lowered columns: a pre-flight jump from the peak surface beside each stays on the near side ---
	gs.has_pegasus_flight = false
	# [room, spawn, block name or "", block position, stand point, move dir, air-dash, near-side limit x]
	var columns := [
		["res://scenes/world/Room2.tscn", "from_room_1", "StarBlock2", Vector2(544, 160), Vector2(544, 144), 1, true, 560.0],
		["res://scenes/world/Room3.tscn", "from_room_2", "StarBlock1", Vector2(552, 224), Vector2(552, 208), 1, true, 560.0],
		["res://scenes/world/Room4.tscn", "from_room_3", "StarBlock2", Vector2(616, 224), Vector2(616, 208), 1, false, 624.0],
		["res://scenes/world/Room5.tscn", "from_room_4", "", Vector2.ZERO, Vector2(350, 224), 1, false, 368.0],
		["res://scenes/world/Room5.tscn", "from_room_4", "", Vector2.ZERO, Vector2(478, 224), 1, false, 496.0],
		# Col 49 is Room 5's full-height right border wall: touching its face from the y=160 ledge may take the
		# full-height ExitToCavern1 at its ground spawn, but Lily must never get past the wall.
		["res://scenes/world/Room5.tscn", "from_room_4", "", Vector2.ZERO, Vector2(764, 160), 1, false, 784.0],
	]
	var col49_doorway_ok := {"cavern_1": "from_room_5"}
	for c in columns:
		await _load_and_settle(world, c[0], c[1])
		await _close_open_modals(world)
		var room = world.current_room
		var room_name: String = room.room_id
		if not String(c[2]).is_empty():
			var block = room.get_node(String(c[2]))
			block.global_position = c[3]
			await _step_physics(4)
		var res: Dictionary = await _physics_jump(world, player, c[4], c[5], c[6], false)
		_check(res["on_start"], "Story8 columns: Lily must start on the peak surface in %s at %s" % [room_name, str(c[4])])
		var same_room: bool = res["room_id"] == room_name
		if not same_room and float(c[7]) == 784.0 and col49_doorway_ok.get(res["room_id"], "") == gs.current_spawn_name:
			same_room = true
		_check(same_room and float(res["max_x"]) < float(c[7]),
			"Story8 columns: %s jump from %s must stay on the near side of the column at x=%.0f (max_x=%.1f, room=%s)"
			% [room_name, str(c[4]), c[7], res["max_x"], res["room_id"]])
	gs.has_pegasus_flight = true

	# Room 5's col 49 wall rises to the sky top, so no lane cloud at y<0 can reach ExitToCavern1.
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_room_4")
	var r5_tiles: TileMapLayer = world.current_room.solid_tiles
	var col49_solid := true
	for row in range(-12, 11):
		if r5_tiles.get_cell_source_id(Vector2i(49, row)) == -1:
			col49_solid = false
	var doorway_open := true
	for row in range(11, 14):
		if r5_tiles.get_cell_source_id(Vector2i(49, row)) != -1:
			doorway_open = false
	_check(col49_solid and doorway_open, "Story8: Room5 col 49 must be solid at rows -12..10 with rows 11..13 open for ExitToCavern1")
	# With flight, a double jump right off the landing cloud stays in Room 5's sky.
	var sky_res: Dictionary = await _physics_jump(world, player, Vector2(744, -32), 1, false, true)
	_check(sky_res["on_start"] and sky_res["room_id"] == "room_5" and float(sky_res["max_x"]) < 784.0,
		"Story8: A flight jump right off Room5's landing cloud must stay in room_5 (max_x=%.1f, room=%s)" % [sky_res["max_x"], sky_res["room_id"]])
	await _close_open_modals(world)


# --- Story 9: after the Pegasus fight ------------------------------------------------------------

## REQ-28-F7: while a victory page or the clue popup is open, arrows and jump leave Lily in place and no
## zap, ripple or spotlight fires.
func _check_frozen_while_reading(player, c4, label: String) -> void:
	var pos: Vector2 = player.global_position
	var strikes: int = c4.storm_hat.strike_count
	Input.action_press("move_right")
	Input.action_press("jump")
	await _step_physics(12)
	Input.action_release("move_right")
	Input.action_release("jump")
	await _step_physics(2)
	var spot_striking := false
	for light in c4.get_spotlights():
		if light.phase == light.Phase.STRIKE or light.phase == light.Phase.TELEGRAPH:
			spot_striking = true
	_check(not player.input_enabled and player.global_position.distance_to(pos) < 0.5,
		"REQ-28-F7: Lily must not move while the %s is open (moved %.2f)" % [label, player.global_position.distance_to(pos)])
	_check(c4.storm_hat.strike_count == strikes and not spot_striking and not c4.are_spotlights_active(),
		"REQ-28-F7: No zap, ripple or spotlight may fire while the %s is open" % label)


func _story9_load_cavern4(world, gs) -> Node:
	gs.mark_cutscene_seen("cavern_4", "intro")
	await _load_and_settle(world, "res://scenes/world/Cavern4.tscn", "from_cavern_3")
	await _close_open_modals(world)
	return world.current_room


## Walks Lily left from where she stands; returns true if she reached Cavern 3.
func _story9_walk_left(world, player, frames: int) -> bool:
	Input.action_press("move_left")
	var reached := false
	for _f in range(frames):
		await physics_frame
		await process_frame
		if is_instance_valid(world.current_room) and world.current_room.room_id == "cavern_3":
			reached = true
			break
	Input.action_release("move_left")
	await _step_physics(2)
	return reached


## Cavern 4's three emitters each sit in one opened tile of the top ceiling row (row -7, y=-104) pointing down; each beam's first
## bounce is the turn mirror straight below it, which sends it on the old horizontal run.
func _test_cavern4_ceiling_emitters(world, gs) -> void:
	var c4 = await _story9_load_cavern4(world, gs)
	var cases := [
		["Wing1Emitter", "Wing1TurnMirror", Vector2(1, 0)],
		["Wing2Emitter", "Wing2TurnMirror", Vector2(-1, 0)],
		["CrownEmitter", "CrownTurnMirror", Vector2(1, 0)],
	]
	for c in cases:
		var e = c4.get_node(c[0])
		var m = c4.get_node(c[1])
		var col := int(floor(e.global_position.x / 16.0))
		var gap_open: bool = (is_equal_approx(fmod(e.global_position.x, 16.0), 8.0)
			and c4.solid_tiles.get_cell_source_id(Vector2i(col, -7)) == -1
			and c4.solid_tiles.get_cell_source_id(Vector2i(col - 1, -7)) != -1
			and c4.solid_tiles.get_cell_source_id(Vector2i(col + 1, -7)) != -1
			and c4.solid_tiles.get_cell_source_id(Vector2i(col, -8)) != -1)
		_check(is_equal_approx(e.global_position.y, -104.0) and e.direction == Vector2i(0, 1) and gap_open,
			"Cavern4 %s must sit in its own opened top-row ceiling tile, sealed above, pointing down (pos=%s, dir=%s, gap=%s)" % [c[0], str(e.global_position), str(e.direction), str(gap_open)])
		_check(is_equal_approx(e.global_position.x, m.global_position.x),
			"Cavern4 %s must sit directly above %s" % [c[0], c[1]])
		var was_active: bool = e.active
		e.active = true
		e.trace_beam()
		var pts: PackedVector2Array = e.beam_points
		var ok: bool = pts.size() >= 3 and pts[1].distance_to(m.global_position) < 1.0
		if ok:
			ok = (pts[2] - pts[1]).normalized().distance_to(c[2]) < 0.01
		_check(ok, "Cavern4 %s beam must drop onto %s and turn %s (points=%s)" % [c[0], c[1], str(c[2]), str(pts)])
		e.active = was_active
		e.trace_beam()


	# The crown beam starts left of the skylight shaft, crosses the lightning column (x=400) and still
	# reaches CrownMirror on Crown Terrace; Crown Terrace's stair landing stays clear of mirrors.
	var crown = c4.get_node("CrownEmitter")
	var crown_turn = c4.get_node("CrownTurnMirror")
	var crown_mirror = c4.get_node("CrownMirror")
	crown.trace_beam()
	var cp: PackedVector2Array = crown.beam_points
	_check(crown_turn.global_position.x < 368.0 and cp.size() >= 3 and cp[1].x < 400.0
		and cp[2].distance_to(crown_mirror.global_position) < 1.0,
		"Cavern4: the crown beam must cross the shaft at x=400 into CrownMirror (points=%s)" % str(cp))


func _rainbow_step_cells_present(c4) -> bool:
	for x in range(28, 33):
		if c4.one_way_ledges.get_cell_source_id(Vector2i(x, -1)) == -1:
			return false
	for x in range(23, 28):
		if c4.one_way_ledges.get_cell_source_id(Vector2i(x, -4)) == -1:
			return false
	return true


func _test_story9_after_pegasus(world, player, gs) -> void:
	await _close_open_modals(world)

	# --- REQ-29-F1: before the rescue the Cavern 3 doorway is open ------------------------------------
	gs.reset_for_tests()
	gs.intro_played = true
	gs.room2_tutorial_played = true
	gs.cavern1_tutorial_played = true
	gs.unlock_ability("unicorn_dash")
	gs.collect_clue("clue_sunflower_necklace")
	var c4 = await _story9_load_cavern4(world, gs)
	_check(not c4.is_rescued() and not c4.fallen_rocks.is_blocking() and not c4.fallen_rocks.visible
		and c4.exit_to_cavern3.target_room_path == "res://scenes/world/Cavern3.tscn",
		"REQ-29-F1: Before the rescue Cavern4 must show no rocks and keep ExitToCavern3 live")
	_check(await _story9_walk_left(world, player, 90), "REQ-29-F1: Before the rescue, walking left must reach Cavern 3")

	# --- REQ-29-F5..F8, REQ-29-F3: rescued, not yet landed above Room 5 --------------------------------
	gs.unlock_ability("pegasus_flight")
	gs.collect_clue("clue_straw_hat")
	gs.glade_hat_flight_played = false
	c4 = await _story9_load_cavern4(world, gs)
	_check(c4.is_rescued() and c4.is_doorway_blocked() and c4.fallen_rocks.is_blocking() and c4.fallen_rocks.visible
		and c4.exit_to_cavern3.target_room_path.is_empty(),
		"REQ-29-F3: Rescued but not landed above Room 5: rocks solid and ExitToCavern3 off")
	_check(not world.dialogue_box.is_open(), "REQ-28-F6, REQ-32-F9: Re-entering a rescued Cavern4 must skip the victory talk")
	# REQ-28-F5a guard: if the room unloads while the Clue #2 popup is open, the onward line must not appear.
	world.clue_popup.show_clue("clue_straw_hat")
	c4._on_rescue_finished()
	world.load_room("res://scenes/world/Cavern3.tscn", "from_cavern_4", false)
	for _f in range(4):
		await process_frame
	_check(not world.clue_popup.is_open() and not (world.dialogue_box.is_open()
		and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_ONWARD")),
		"REQ-28-F5a: Unloading Cavern4 while the Clue #2 popup is open must not show PEGASUS_ONWARD")
	await _close_open_modals(world)
	c4 = await _story9_load_cavern4(world, gs)
	var rocks = c4.fallen_rocks
	var rock_bounds: Rect2 = c4.get_rect_shape_bounds(rocks.collision_shape, Rect2())
	_check(rocks.collision_layer == 1 and rock_bounds.position.x <= 0.5 and is_equal_approx(rock_bounds.end.x, 28.0)
		and is_equal_approx(rock_bounds.position.y, 176.0) and is_equal_approx(rock_bounds.end.y, 224.0),
		"REQ-29: FallenRocks must be a layer-1 body filling the doorway x 0..28, y 176..224 (got %s)" % str(rock_bounds))
	_check(not rocks.has_method("shatter") and rocks.get_node_or_null("CrackLine1") == null and rocks.get_node_or_null("CrystalBody") == null,
		"REQ-29-F6: FallenRocks must not reuse CrackedWall or crystal-wall parts")
	_check(player.global_position.x - 5.0 > rock_bounds.end.x,
		"REQ-29-F5..F8: Lily arriving from Cavern 3 must spawn right of the rocks (x=%.1f)" % player.global_position.x)
	# Hint next to the rocks (REQ-29-F7).
	player.place_at(Vector2(40.0, 224.0))
	await _step_physics(4)
	await process_frame
	_check(rocks.prompt_root.visible and rocks.prompt_label.text == Loc.tr_safe("CAVERN4_ROCKS_HINT"),
		"REQ-29-F7: Standing next to the rocks must show the CAVERN4_ROCKS_HINT prompt")
	var hint_rect: Rect2 = rocks.prompt_root.get_global_rect()
	_check(hint_rect.position.x >= rock_bounds.end.x - 8.0, "REQ-29-F7: The rocks hint must float to the right of the pile")
	# Walking left is blocked.
	_check(not await _story9_walk_left(world, player, 40) and player.global_position.x - 5.0 >= rock_bounds.end.x - 1.0,
		"REQ-29: Walking left into the rocks must stay in Cavern 4 (x=%.1f)" % player.global_position.x)
	# Unicorn Dash just stops (REQ-29-F8).
	player.place_at(Vector2(60.0, 224.0))
	await _step_physics(4)
	Input.action_press("move_left")
	await _step_physics(2)
	Input.action_press("dash")
	var saw_dash := false
	for _f in range(24):
		await physics_frame
		if player.state == player.State.DASH:
			saw_dash = true
	Input.action_release("dash")
	Input.action_release("move_left")
	await _step_physics(4)
	_check(saw_dash and world.current_room == c4 and rocks.is_blocking() and is_instance_valid(rocks)
		and player.global_position.x - 5.0 >= rock_bounds.end.x - 1.0,
		"REQ-29-F8: Dashing into the rocks must stop Lily and leave the rocks in place (dash=%s, x=%.1f)" % [str(saw_dash), player.global_position.x])
	# Grounded ר keeps the rainbow steps and the skylight exit (REQ-29-F5).
	_check(_rainbow_step_cells_present(c4) and c4.is_skylight_exit_open(), "REQ-29-F5: Rainbow steps must be up before ר")
	player.place_at(Vector2(60.0, 224.0))
	await _step_physics(4)
	c4._unhandled_input(_action_event("reset_chime", true))
	await _step_physics(4)
	_check(_rainbow_step_cells_present(c4) and c4.is_skylight_exit_open() and rocks.is_blocking(),
		"REQ-29-F5: Grounded ר must leave the rainbow steps, the skylight exit and the rocks in place")
	_check(not c4.altar.is_away() and c4.altar.pegasus_sprite.visible, "REQ-31-F3: Before the Room 5 landing Pegasus stays on the dais")

	# --- REQ-29-F0: the shake helper settles back to rest, also when the pan is cancelled --------------
	var cam_rest: Vector2 = player.camera.position
	var offset_rest: Vector2 = player.camera.offset
	_check(c4.shake_camera(3.0, 0.35), "REQ-29-F0: shake_camera must start with a camera")
	var shake_max := 0.0
	var t_end := Time.get_ticks_msec() + 900
	while Time.get_ticks_msec() < t_end:
		shake_max = maxf(shake_max, (player.camera.offset - offset_rest).length())
		await process_frame
	_check(shake_max >= 1.0 and not c4.is_camera_shaking() and player.camera.offset == offset_rest and player.camera.position == cam_rest,
		"REQ-29-F0: shake_camera must jolt the camera offset and settle back (max=%.2f, offset=%s)" % [shake_max, str(player.camera.offset)])
	# A shake on top of a held pan offset keeps the pan's framing when it ends.
	player.camera.offset = Vector2(-40.0, 8.0)
	c4.shake_camera(5.0, 0.2)
	await create_timer(0.5).timeout
	_check(player.camera.offset == Vector2(-40.0, 8.0) and c4.get_camera_shake_jolt() == Vector2.ZERO,
		"REQ-29-F0: a shake over a pan offset must hand the same offset back (offset=%s)" % str(player.camera.offset))
	player.camera.offset = offset_rest
	c4.shake_camera(3.0, 0.35)
	await process_frame
	await process_frame
	c4.cancel_camera_pan(false)
	_check(not c4.is_camera_shaking() and player.camera.offset == Vector2.ZERO and c4.get_camera_shake_jolt() == Vector2.ZERO
		and player.camera.position == cam_rest and player.camera.position_smoothing_enabled,
		"REQ-29-F0: Cancelling the pan must end the shake with the camera back at rest")

	# --- REQ-28-F5a: the onward line follows the popup, unless the room was unloaded meanwhile ---------
	player.set_input_enabled(false)
	world.clue_popup.show_clue("clue_straw_hat")
	c4._on_rescue_finished()
	world.clue_popup.close()
	await process_frame
	await process_frame
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_ONWARD") and not player.input_enabled,
		"REQ-28-F5a: Closing the Clue #2 popup must show PEGASUS_ONWARD with Lily frozen")
	await _close_open_modals(world)
	player.set_input_enabled(false)
	world.clue_popup.show_clue("clue_straw_hat")
	c4._on_rescue_finished()
	await _load_and_settle(world, "res://scenes/world/Cavern3.tscn", "from_cavern_4")
	await process_frame
	_check(not world.dialogue_box.is_open(), "REQ-28-F5a: The onward line must not show if Cavern4 was unloaded while the popup was open")
	await _close_open_modals(world)

	# --- REQ-31-F4: Room 5 shows no Pegasus before the first landing -----------------------------------
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_room_4")
	var r5 = world.current_room
	_check(r5.cloud_pegasus != null and not r5.cloud_pegasus.is_present() and not r5.cloud_pegasus.visible,
		"REQ-31-F4: Before the first landing above Room 5 there must be no Pegasus on the clouds")

	# --- REQ-31, REQ-29-F2: first landing above Room 5 ------------------------------------------------
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_cavern_5")
	r5 = world.current_room
	var deadline := Time.get_ticks_msec() + 4000
	while r5.is_camera_pan_active() and Time.get_ticks_msec() < deadline:
		await process_frame
	await _step_physics(4)
	var cp = r5.cloud_pegasus
	_check(gs.glade_hat_flight_played and cp.is_present() and cp.visible,
		"REQ-31: After the first landing above Room 5 Pegasus must stand on the clouds")
	var landing_y: float = r5.get_spawn_position("from_cavern_5").y
	_check(_on_pink_cloud(r5, cp.global_position) and is_equal_approx(cp.global_position.y, landing_y - 80.0),
		"REQ-31-F0: Pegasus must stand on a PinkCloudTiles cell 80px above the landing cloud (pos=%s)" % str(cp.global_position))
	_check(cp.get_rainbow_band_count() == 6 and cp.pegasus_sprite.visible, "REQ-31-F1: A six-band rainbow must arch around Pegasus")
	# The arch and feed prompts never overlap.
	var arch_rect: Rect2 = r5.sky_arch_prompt_root.get_global_rect()
	var feed_rect: Rect2 = cp.feed_prompt_root.get_global_rect()
	_check(not arch_rect.intersects(feed_rect), "REQ-31-F0: The sky-arch and feed prompts must not overlap (%s vs %s)" % [str(arch_rect), str(feed_rect)])
	# The arch prompt must not cover Pegasus himself: his sprite and the rainbow arch around him.
	var sprite_rect: Rect2 = cp.pegasus_sprite.get_rect()
	sprite_rect.position += cp.pegasus_sprite.global_position
	var rainbow_r: float = cp.RAINBOW_OUTER_RADIUS + 1.0
	var rainbow_rect := Rect2(cp.global_position + Vector2(-rainbow_r, -rainbow_r), Vector2(rainbow_r * 2.0, rainbow_r))
	_check(not arch_rect.intersects(sprite_rect.merge(rainbow_rect)),
		"REQ-31-F0: The sky-arch prompt must not cover Pegasus's sprite or rainbow (%s vs %s)" % [str(arch_rect), str(sprite_rect.merge(rainbow_rect))])
	# Lily on the landing cloud is clear of his feed area.
	player.place_at(Vector2(640.0, landing_y))
	await _step_physics(4)
	await process_frame
	_check(not cp.interact_area.overlaps_body(player) and not cp.feed_prompt_root.visible,
		"REQ-31-F0: Standing on the landing cloud must not show the feed prompt")
	# A jump + Double Jump up from the landing cloud reaches his cloud.
	var hop: Dictionary = await _physics_jump(world, player, Vector2(648.0, landing_y), 0, false, true)
	_check(absf(float(hop["landed_y"]) - (landing_y - 80.0)) < 2.0 and _on_pink_cloud(r5, player.global_position),
		"REQ-31-F0: Lily must reach Pegasus's cloud from the landing cloud (landed_y=%s)" % str(hop["landed_y"]))

	# --- REQ-31-F5: feeding him on the cloud ----------------------------------------------------------
	player.place_at(cp.global_position + Vector2(-10.0, 0.0))
	await _step_physics(4)
	await process_frame
	_check(cp.feed_prompt_root.visible and cp.feed_prompt_label.text == Loc.tr_safe("PEGASUS_FEED_PROMPT"),
		"REQ-31-F5: Standing by Pegasus on the cloud must show PEGASUS_FEED_PROMPT")
	_check(not r5.sky_arch_prompt_root.visible, "REQ-31-F0: The arch prompt must stay hidden at Pegasus's cloud")
	var sfx = root.get_node("SfxPlayer")
	cp._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(sfx.last_played == "crunch_bite" and world.dialogue_box.is_open()
		and world.dialogue_box.get_current_text() == Loc.tr_safe("PEGASUS_FEED_THANKS"),
		"REQ-31-F5: Feeding Pegasus on the cloud must crunch and show PEGASUS_FEED_THANKS")
	await _close_open_modals(world)

	# --- REQ-30-F1: falling into the sky arch from above stays in Room 5 ------------------------------
	var arch = r5.exit_to_cavern5
	player.place_at(Vector2(arch.global_position.x, -90.0))
	var fell_through := false
	var left_room := false
	for _f in range(40):
		await physics_frame
		await process_frame
		if not is_instance_valid(world.current_room) or world.current_room != r5:
			left_room = true
			break
		if arch.overlaps_body(player):
			fell_through = true
	_check(fell_through and not left_room, "REQ-30-F1: Falling into the sky arch must keep Lily in Room 5")
	await _step_physics(4)
	await process_frame
	_check(arch.can_interact() and r5.sky_arch_prompt_root.visible
		and r5.sky_arch_prompt_label.text == Loc.tr_safe("SKY_ARCH_PROMPT"),
		"REQ-30-F2: Standing in the sky arch must show SKY_ARCH_PROMPT")
	# Other keys do nothing; only ק goes.
	arch._unhandled_input(_action_event("jump", true))
	await process_frame
	_check(world.current_room == r5, "REQ-30: Only ק may take the sky arch")

	# --- REQ-31-F2: Pegasus stays on the clouds on return and reload ----------------------------------
	await _load_and_settle(world, "res://scenes/world/Room5.tscn", "from_room_4")
	_check(world.current_room.cloud_pegasus.is_present(), "REQ-31-F2: Returning to Room 5 must still show Pegasus on the clouds")
	var saved: Dictionary = gs.to_save_dict()
	gs.reset_for_tests()
	_check(gs.from_save_dict(saved) and gs.glade_hat_flight_played, "REQ-31-F2: The landing flag must survive a save/load")

	# --- REQ-29-F2, REQ-31-F3: Cavern 4 afterwards -----------------------------------------------------
	c4 = await _story9_load_cavern4(world, gs)
	_check(not c4.is_doorway_blocked() and not c4.fallen_rocks.is_blocking() and not c4.fallen_rocks.visible
		and c4.exit_to_cavern3.target_room_path == "res://scenes/world/Cavern3.tscn",
		"REQ-29-F2: After the first landing above Room 5, Cavern4's doorway must be open")
	_check(c4.altar.is_away() and not c4.altar.pegasus_sprite.visible and not c4.altar.rescued_aura.visible,
		"REQ-31-F3: After the landing, Cavern 4's dais must be empty")
	_check(c4.skylight_glow != null and not c4.skylight_glow.visible,
		"Visual: once Pegasus is outside, Cavern 4's skylight rainbow must be gone")
	c4.altar._on_interact_body_entered(player)
	await process_frame
	_check(not c4.altar.feed_prompt_root.visible, "REQ-31-F3: The empty dais must not offer feeding")
	c4.altar._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(not world.dialogue_box.is_open(), "REQ-31-F3: Pressing ק at the empty dais must do nothing")
	c4.altar._on_interact_body_exited(player)
	player.place_at(c4.get_spawn_position("from_cavern_3"))
	await _step_physics(4)
	_check(await _story9_walk_left(world, player, 90), "REQ-29-F2: With the rocks cleared, walking left must reach Cavern 3")

	# --- REQ-29-F4: an older save that already landed (made before this story) opens the doorway -------
	var legacy := saved.duplicate()
	legacy["current_room_path"] = "res://scenes/world/Cavern4.tscn"
	legacy["current_spawn_name"] = "from_cavern_3"
	gs.reset_for_tests()
	_check(gs.from_save_dict(legacy) and gs.glade_hat_flight_played and gs.has_pegasus_flight,
		"REQ-29-F4: The older landed save must load")
	c4 = await _story9_load_cavern4(world, gs)
	_check(not c4.is_doorway_blocked() and c4.exit_to_cavern3.target_room_path == "res://scenes/world/Cavern3.tscn" and c4.altar.is_away(),
		"REQ-29-F4: An older save with the landing done must show the doorway open and the dais empty")
	world.load_room("res://scenes/world/Cavern5.tscn", "from_cavern_4", false)
	await process_frame
	await process_frame
	var c5_after = world.current_room
	var c5_after_beam = c5_after.get_node_or_null("CavernBackdrop/PegasusBeam")
	_check(c5_after.room_id == "cavern_5" and c5_after_beam != null and not c5_after_beam.visible,
		"Visual: once Pegasus is outside, Cavern 5's rainbow up the shaft must be gone")
	await _close_open_modals(world)
	await _close_open_modals(world)


func _finish() -> void:
	if _failures.is_empty():
		print("PHASE2 STORY3 OK")
		quit(0)
	else:
		printerr("PHASE2 STORY3 FAILED with %d failure(s)." % _failures.size())
		quit(1)
