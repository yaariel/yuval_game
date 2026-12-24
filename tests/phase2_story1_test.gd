extends SceneTree
## Headless integration test for Phase 2 Story 1:
## Save slots, Pause Menu Locket and Map, HUD banner, Grounded Reset Chime, and Room 4 boss pan.
## Covers REQ-01, REQ-01-F1, REQ-02, REQ-02-F1, REQ-03, REQ-03-F1, REQ-04, REQ-05, REQ-06, REQ-06-F1, INV-1..INV-5.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/phase2_story1_test.gd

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
		print("PHASE2 STORY1 OK")
		quit(0)
	else:
		printerr("PHASE2 STORY1 FAILED (%d failures)" % _failures.size())
		quit(1)


func _action_event(action_name: String, pressed: bool = true) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = pressed
	return ev


func _run_checks() -> void:
	var gs := root.get_node_or_null("GameState")
	var sm := root.get_node_or_null("SaveManager")
	_check(gs != null, "GameState autoload must exist")
	_check(sm != null, "SaveManager autoload must exist")
	if gs == null or sm == null:
		return

	# Isolate test saves so real user saves are never touched.
	# Probe write access and fall back to a project-local .godot temp dir if user:// is sandbox-restricted.
	sm.saves_dir = "user://test_saves_s1/"
	sm.ensure_saves_dir()
	var probe_path: String = sm.get_slot_path("autosave") + ".probe"
	var probe := FileAccess.open(probe_path, FileAccess.WRITE)
	if probe != null:
		probe.close()
		DirAccess.remove_absolute(probe_path)
	else:
		sm.saves_dir = ProjectSettings.globalize_path("res://.godot/test_saves_s1/")
		sm.ensure_saves_dir()
	sm.clear_all_saves()
	sm.auto_save_enabled = true
	gs.reset_for_tests()

	# REQ-33-F3: saves from before the rename are copied, never moved or overwritten.
	var mig_base := ProjectSettings.globalize_path(sm.saves_dir).path_join("legacy_test")
	var mig_from := mig_base.path_join("old")
	var mig_to := mig_base.path_join("new")
	DirAccess.make_dir_recursive_absolute(mig_from)
	var fixtures_ok := true
	for slot_file: String in ["autosave.json", "slot_1.json", "slot_2.json.bak"]:
		var f := FileAccess.open(mig_from.path_join(slot_file), FileAccess.WRITE)
		if f == null:
			fixtures_ok = false
			continue
		f.store_string("{\"legacy\": \"%s\"}" % slot_file)
		f.close()
	_check(fixtures_ok, "REQ-33-F3: The legacy save fixtures must be writable")
	_check(sm.migrate_legacy_saves(mig_from, mig_to) == 3
		and FileAccess.get_file_as_string(mig_to.path_join("slot_1.json")) == "{\"legacy\": \"slot_1.json\"}"
		and FileAccess.file_exists(mig_to.path_join("slot_2.json.bak"))
		and not FileAccess.file_exists(mig_to.path_join("slot_2.json")),
		"REQ-33-F3: Legacy saves must be copied into an empty saves folder")
	_check(FileAccess.file_exists(mig_from.path_join("autosave.json")) and FileAccess.file_exists(mig_from.path_join("slot_1.json")),
		"REQ-33-F3: The legacy saves must stay in place")
	var newer := FileAccess.open(mig_to.path_join("slot_1.json"), FileAccess.WRITE)
	if newer != null:
		newer.store_string("{\"newer\": true}")
		newer.close()
	_check(sm.migrate_legacy_saves(mig_from, mig_to) == 0
		and FileAccess.get_file_as_string(mig_to.path_join("slot_1.json")) == "{\"newer\": true}",
		"REQ-33-F3: The copy must do nothing once the saves folder holds a slot file")
	_check(sm.migrate_legacy_saves(mig_base.path_join("missing"), mig_base.path_join("other")) == 0
		and not DirAccess.dir_exists_absolute(mig_base.path_join("other")),
		"REQ-33-F3: A missing legacy folder must change nothing")
	for d: String in [mig_from, mig_to]:
		for slot_file: String in ["autosave.json", "slot_1.json", "slot_2.json", "slot_2.json.bak"]:
			DirAccess.remove_absolute(d.path_join(slot_file))
		DirAccess.remove_absolute(d)
	DirAccess.remove_absolute(mig_base)

	# 1. INV-2: InputMap remains strictly the 9 custom actions.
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
		"INV-2: InputMap custom actions changed: got %s" % str(custom_actions))

	# 2. INV-3: All new vocalized Hebrew Nikud keys resolve cleanly.
	var s1_keys := [
		"GAME_TITLE", "TITLE_SUBTITLE", "TITLE_CONTINUE", "TITLE_LOAD_SLOTS", "TITLE_NEW_GAME",
		"TITLE_NEW_GAME_CONFIRM_TITLE", "TITLE_NEW_GAME_CONFIRM_BODY", "TITLE_CONFIRM_YES", "TITLE_CONFIRM_CANCEL",
		"PAUSE_TITLE", "PAUSE_RESUME", "PAUSE_TAB_LOCKET", "PAUSE_TAB_MAP", "PAUSE_TAB_SAVES", "PAUSE_HINT",
		"LOCKET_EMPTY_SLOT", "LOCKET_CLUE_1_SHORT", "LOCKET_CLUE_2_SHORT", "LOCKET_CLUE_3_SHORT",
		"MAP_CURRENT_MARKER", "MAP_ROOM_1", "MAP_ROOM_2", "MAP_ROOM_3", "MAP_ROOM_4", "MAP_ROOM_5", "MAP_ROOM_6",
		"SAVE_SLOT_AUTOSAVE", "SAVE_SLOT_1", "SAVE_SLOT_2", "SAVE_EMPTY", "SAVE_BTN_SAVE", "SAVE_BTN_LOAD",
		"SAVE_SUCCESS_NOTICE", "SAVE_ERR_MISSING", "SAVE_ERR_CORRUPT", "SAVE_ERR_VERSION", "SAVE_ERR_WRITE",
	]
	for k in s1_keys:
		var val := Loc.tr_safe(k)
		_check(val != k and not val.is_empty(), "INV-3: Missing Hebrew translation for '%s'" % k)

	# Boot World into Room1.
	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	var world = world_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	# Dismiss Room1 intro if open.
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame

	_check(world.current_room != null and world.current_room.room_id == "room_1", "World should boot into Room1 in headless")
	_check(gs.has_visited_room("room_1"), "Entering Room1 must record room_1 in GameState.visited_rooms")
	_check(sm.has_valid_save(sm.SLOT_AUTOSAVE), "REQ-01: Room load should create autosave.json")

	# 3. REQ-01: Auto-save & manual slot round-trip.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame

	gs.unlock_outfit("crown_gold")
	gs.set_equipped("head_id", "crown_gold")
	gs.set_equipped("palette_id", "palette_gold")
	gs.lock_moon_button("room_2:moon_1")
	gs.shatter_wall("room_2:crystal_wall")
	gs.unlock_ability("unicorn_dash")
	gs.collect_clue("clue_sunflower_necklace")
	gs.mark_cutscene_seen("room_4", "intro")
	if world.clue_popup.is_open():
		world.clue_popup.close()
		await process_frame

	_check(sm.save_slot(sm.SLOT_MANUAL_1), "REQ-01: Saving slot_1 should succeed")
	_check(sm.has_valid_save(sm.SLOT_AUTOSAVE) and sm.has_valid_save(sm.SLOT_MANUAL_1),
		"REQ-01: Both autosave and slot_1 should be valid")

	# Reset in-memory state and reload slot_1.
	sm.run_without_autosave(gs.reset_for_tests)
	_check(not gs.has_unicorn_dash and not gs.is_moon_button_locked("room_2:moon_1"),
		"In-memory GameState should be cleared before reload test")
	_check(sm.load_slot(sm.SLOT_MANUAL_1), "REQ-01: Loading slot_1 should succeed")
	_check(gs.current_room_id == "room_2" and gs.current_room_path == "res://scenes/world/Room2.tscn",
		"REQ-01: slot_1 must restore current_room_id and current_room_path")
	_check(gs.current_spawn_name == "from_room_1", "REQ-01: slot_1 must restore current_spawn_name")
	_check(gs.equipped_outfit.get("head_id") == "crown_gold" and gs.equipped_outfit.get("palette_id") == "palette_gold",
		"REQ-01: slot_1 must restore unlocked and equipped outfits")
	_check(gs.is_moon_button_locked("room_2:moon_1") and gs.is_wall_shattered("room_2:crystal_wall"),
		"REQ-01: slot_1 must restore locked switches and shattered walls")
	_check(gs.has_unicorn_dash and gs.has_clue("clue_sunflower_necklace"),
		"REQ-01: slot_1 must restore abilities and collected clues")
	_check(gs.has_visited_room("room_1") and gs.has_visited_room("room_2"),
		"REQ-01: slot_1 must restore visited_rooms")
	_check(gs.has_seen_cutscene("room_4", "intro"), "REQ-01: slot_1 must restore seen_cutscenes")
	_check(not gs.has_treasure_compass, "REQ-03: has_treasure_compass must remain false in Story 1")

	# 4. REQ-01-F1: Corrupt JSON & unknown version rejected cleanly without mutating GameState.
	var corrupt_path: String = sm.get_slot_path(sm.SLOT_MANUAL_2)
	var cf := FileAccess.open(corrupt_path, FileAccess.WRITE)
	cf.store_string("{not valid json!!!")
	cf.close()

	world.open_pause_menu()
	await process_frame
	var slot2_row = world.pause_menu.saves_list.get_child(2)
	var slot2_lbl: Label = slot2_row.get_child(0) as Label
	_check(slot2_lbl != null and slot2_lbl.text.contains(Loc.tr_safe("SAVE_ERR_CORRUPT")),
		"REQ-01-F1: PauseMenu corrupt slot row must display SAVE_ERR_CORRUPT (got '%s')" % (slot2_lbl.text if slot2_lbl != null else ""))
	var loaded_corrupt: bool = sm.load_slot(sm.SLOT_MANUAL_2)
	_check(not loaded_corrupt, "REQ-01-F1: Corrupt JSON load must return false")
	_check(gs.current_room_id == "room_2" and gs.has_unicorn_dash,
		"REQ-01-F1: Active GameState must remain intact after corrupt load")
	_check(world.pause_menu.notice_label.visible and world.pause_menu.notice_label.text == Loc.tr_safe("SAVE_ERR_CORRUPT"),
		"REQ-01-F1: PauseMenu must display vocalized Hebrew corrupt-save notice (got '%s')" % world.pause_menu.notice_label.text)

	# Unknown version check.
	var vf := FileAccess.open(corrupt_path, FileAccess.WRITE)
	vf.store_string(JSON.stringify({"version": 999, "current_room_path": "res://scenes/world/Room1.tscn"}))
	vf.close()
	var loaded_bad_ver: bool = sm.load_slot(sm.SLOT_MANUAL_2)
	_check(not loaded_bad_ver, "REQ-01-F1: Unknown save version must return false")
	_check(world.pause_menu.notice_label.text == Loc.tr_safe("SAVE_ERR_VERSION"),
		"REQ-01-F1: Unknown version should display SAVE_ERR_VERSION notice")
	world.pause_menu.close()
	await process_frame

	# 5. REQ-02 & REQ-02-F1: TitleOverlay Continue, Load Slot, disabled empty slots, and New Game overwrite guard.
	sm.delete_slot(sm.SLOT_MANUAL_2)
	world.open_title_overlay()
	await process_frame
	_check(world.title_overlay.is_open(), "TitleOverlay should open")
	_check(not world.player.input_enabled, "REQ-03-F1: TitleOverlay must disable player input")
	_check(not world.room_hud.is_banner_visible(), "REQ-05: RoomHud must hide while TitleOverlay is open")
	_check(not world.title_overlay.continue_button.disabled, "REQ-02: Continue must be enabled when valid saves exist")
	var slot2_btn = world.title_overlay.get_slot_button(sm.SLOT_MANUAL_2)
	_check(slot2_btn != null and slot2_btn.disabled, "REQ-02: Empty slot_2 load button must be disabled")

	# New Game overwrite guard -> Cancel preserves autosave, Confirm resets to Room 1.
	world.title_overlay.press_new_game()
	await process_frame
	_check(world.title_overlay.is_confirm_open(),
		"REQ-02-F1: Choosing New Game with existing autosave must show confirmation prompt")
	world.title_overlay.cancel_new_game()
	await process_frame
	_check(not world.title_overlay.is_confirm_open() and world.title_overlay.is_open(),
		"REQ-02-F1: Cancelling New Game must return cleanly to Title actions")
	_check(sm.has_valid_save(sm.SLOT_AUTOSAVE), "REQ-02-F1: Cancel must preserve autosave")

	# Test Continue loads newest valid save (Room 2).
	world.title_overlay.press_continue()
	await process_frame
	await process_frame
	_check(not world.title_overlay.is_open() and world.current_room.room_id == "room_2",
		"REQ-02: Continue should close TitleOverlay and restore saved Room2")

	# Test New Game Confirm resets state and starts Room 1.
	world.open_title_overlay()
	await process_frame
	world.title_overlay.press_new_game()
	await process_frame
	world.title_overlay.confirm_new_game()
	await process_frame
	await process_frame
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame
	_check(not world.title_overlay.is_open() and world.current_room.room_id == "room_1",
		"REQ-02-F1: Confirming New Game must start a fresh Room1 session")
	_check(not gs.has_unicorn_dash and gs.collected_clues.is_empty(),
		"REQ-02-F1: Confirming New Game must clear progression")

	# 6. REQ-04: Grounded-only Reset Chime in Room 2.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
		await process_frame
	var room2 = world.current_room
	var sb1 = room2.get_node("StarBlock1")
	var sb1_home: Vector2 = sb1.home_position
	sb1.global_position = sb1_home + Vector2(-40.0, 0.0)
	# Place Lily mid-air (above floor) and press reset_chime.
	world.player.place_at(Vector2(140.0, 150.0))
	world.player.velocity = Vector2(0.0, -50.0)
	await physics_frame
	await physics_frame
	_check(not world.player.is_on_floor(), "Precondition: Player should be airborne")
	room2._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	_check(sb1.global_position.distance_to(sb1_home) > 20.0,
		"REQ-04: Mid-air Reset Chime must be ignored (block must stay displaced)")

	# Land Lily on the floor and press reset_chime.
	world.player.place_at(Vector2(140.0, 224.0))
	for _f in range(5):
		await physics_frame
	_check(world.player.is_on_floor(), "Precondition: Player should be grounded")
	room2._unhandled_input(_action_event("reset_chime", true))
	await physics_frame
	_check(sb1.global_position.distance_to(sb1_home) < 1.0,
		"REQ-04: Grounded Reset Chime must reset unpinned StarBlock to its home pedestal")

	# 7. REQ-05: Screen-space top HUD banner stays inside 480x270 while walking across wide rooms & updates dynamically.
	world.player.place_at(Vector2(560.0, 224.0))
	await process_frame
	_check(world.room_hud.is_banner_visible(), "REQ-05: RoomHud should remain visible at far right of Room2")
	var hud_rect: Rect2 = world.room_hud.get_banner_rect()
	_check(hud_rect.position.x >= 0.0 and hud_rect.end.x <= 480.0 and hud_rect.position.y >= 0.0 and hud_rect.end.y <= 270.0,
		"REQ-05: RoomHud banner rect must stay pinned inside 480x270 viewport (got %s)" % str(hud_rect))

	world.load_room("res://scenes/world/Room3.tscn", "from_room_2")
	await process_frame
	await process_frame
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == Loc.tr_safe("ROOM3_HINT"),
		"REQ-05: Room3 should display ROOM3_HINT in RoomHud")
	gs.lock_moon_button("room_3:moon_1")
	await process_frame
	_check(not world.room_hud.is_banner_visible(),
		"REQ-05: Room3 banner must hide dynamically when room_3:moon_1 locks")

	world.load_room("res://scenes/world/Room5.tscn", "from_room_4")
	await process_frame
	await process_frame
	_check(not world.room_hud.is_banner_visible(),
		"REQ-05: Room5 shows no RoomHud banner (it covered the sky lane)")

	world.load_room("res://scenes/world/Room6.tscn", "from_room_3")
	await process_frame
	await process_frame
	_check(world.room_hud.is_banner_visible() and world.room_hud.get_banner_text() == Loc.tr_safe("ROOM6_BANNER"),
		"REQ-05: Room6 should display ROOM6_BANNER in RoomHud")

	# 8. REQ-06 & REQ-06-F1: Room 4 first-entry silent boss camera pan + repeat-entry skip.
	# Ensure room_4:intro is NOT seen and 0 Room 4 buttons are locked.
	gs.seen_cutscenes.erase("room_4:intro")
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3")
	await process_frame
	var room4 = world.current_room
	_check(room4.is_camera_pan_active(), "REQ-06: First entry into Room4 must start boss intro camera pan")
	_check(not world.player.input_enabled, "REQ-06: Player input and WizardHat hazards must freeze during Room4 intro pan")
	_check(not world.dialogue_box.is_open(), "REQ-06: Room4 intro pan must show zero text/dialogue")
	_check(gs.has_seen_cutscene("room_4", "intro"), "REQ-06: Room4 intro pan must mark 'room_4:intro' seen")

	# Verify WizardHat does not fire during pan and camera center stays inside camera_bounds while framing WizardHat & UnicornCage.
	var pan_zaps: Array[bool] = []
	var on_pan_zap := func(_z) -> void: pan_zaps.append(true)
	room4.wizard_hat.zap_fired.connect(on_pan_zap)
	room4.wizard_hat.phase = room4.wizard_hat.Phase.WINDUP
	room4.wizard_hat._timer = 0.02
	var base_cam_center: Vector2 = room4._clamp_camera_center(world.player.camera.global_position)
	var max_pan_center_x: float = base_cam_center.x
	for _f in range(70):
		await physics_frame
		var cur_center_x: float = base_cam_center.x + world.player.camera.offset.x
		if cur_center_x > max_pan_center_x:
			max_pan_center_x = cur_center_x
	_check(pan_zaps.is_empty(), "REQ-06: WizardHat must stay frozen during Room4 intro pan")
	_check(max_pan_center_x >= 480.0 and max_pan_center_x <= 496.5,
		"REQ-06: Camera pan center X must stay inside camera_bounds [240..496] (got %.1f)" % max_pan_center_x)
	var view_left: float = max_pan_center_x - 240.0
	var view_right: float = max_pan_center_x + 240.0
	_check(room4.wizard_hat.global_position.x >= view_left and room4.wizard_hat.global_position.x <= view_right,
		"REQ-06: Camera pan must frame WizardHat (x=%.1f in [%.1f..%.1f])" % [room4.wizard_hat.global_position.x, view_left, view_right])
	_check(room4.unicorn_cage.global_position.x >= view_left and room4.unicorn_cage.global_position.x <= view_right,
		"REQ-06: Camera pan must frame UnicornCage (x=%.1f in [%.1f..%.1f])" % [room4.unicorn_cage.global_position.x, view_left, view_right])
	room4.wizard_hat.zap_fired.disconnect(on_pan_zap)

	# Wait for pan to finish (or cancel cleanly if testing timeout).
	for _f in range(300):
		await physics_frame
		if not room4.is_camera_pan_active():
			break
	_check(not room4.is_camera_pan_active(), "REQ-06: Room4 intro pan should finish and return to Lily")
	_check(world.player.camera.offset.length() < 0.5, "REQ-06: Camera offset must reset to ZERO after pan")
	_check(world.player.input_enabled, "REQ-06: Player input must be restored after intro pan completes")

	# REQ-06-F1: Re-entering Room4 skips intro pan immediately.
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3")
	await process_frame
	var room4_repeat = world.current_room
	_check(not room4_repeat.is_camera_pan_active() and world.player.input_enabled,
		"REQ-06-F1: Repeat entry into Room4 with room_4:intro seen must skip intro pan")

	# Also verify mid-progress (1 button locked, even if seen_cutscenes cleared) skips intro pan.
	gs.seen_cutscenes.erase("room_4:intro")
	gs.lock_moon_button("room_4:moon_1")
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3")
	await process_frame
	var room4_mid = world.current_room
	_check(not room4_mid.is_camera_pan_active() and world.player.input_enabled,
		"REQ-06-F1: Entering Room4 with any button locked must skip intro pan")

	# 9. REQ-03 & REQ-03-F1: PauseMenu via Esc and locket_map (M/Tab) in active Room4, Locket, Map, 0 chest icons, hazard freeze.
	gs.collect_clue("clue_sunflower_necklace")
	if world.clue_popup.is_open():
		world.clue_popup.close()
		await process_frame
		await process_frame

	# Place Lily mid-air and open PauseMenu to verify gravity/movement are completely frozen.
	world.player.place_at(Vector2(140.0, 150.0))
	world.player.velocity = Vector2(40.0, -30.0)
	var midair_pos: Vector2 = world.player.global_position
	world._unhandled_input(_action_event("locket_map", true))
	await process_frame
	_check(world.pause_menu.is_open(), "REQ-03: Pressing locket_map (M/Tab) must open PauseMenu")
	_check(not world.player.input_enabled and not world.player.is_physics_processing() and world.player.is_frozen_in_tree(self),
		"REQ-03-F1: PauseMenu must disable player input, pause player physics, and freeze active Room4 hazards")
	for _f in range(10):
		await physics_frame
	_check(world.player.global_position.distance_to(midair_pos) < 0.01,
		"REQ-03-F1: Player position must stay completely frozen mid-air while PauseMenu is open (moved from %s to %s)" % [str(midair_pos), str(world.player.global_position)])

	var locket_slots: Array = world.pause_menu.get_locket_slot_states()
	_check(locket_slots.size() == 3, "REQ-03: Memory Locket must display 3 slots")
	_check(bool(locket_slots[0]["collected"]) and bool(locket_slots[0]["has_texture"]),
		"REQ-03: Locket slot 1 must display collected Clue #1 with sunflower_necklace texture")
	_check(not bool(locket_slots[1]["collected"]) and not bool(locket_slots[2]["collected"]),
		"REQ-03: Locket slots 2 and 3 must show empty state before Phase 2/3 clues")

	var map_rooms: Array = world.pause_menu.get_displayed_map_rooms()
	_check(map_rooms.has("room_1") and map_rooms.has("room_2") and map_rooms.has("room_3") and map_rooms.has("room_4"),
		"REQ-03: PauseMenu map must display visited Glade rooms (got %s)" % str(map_rooms))
	_check(world.pause_menu.get_displayed_chest_icon_count() == 0,
		"REQ-03: PauseMenu map must display 0 chest icons while has_treasure_compass == false")

	# Manual save from PauseMenu.
	_check(world.pause_menu.save_to_slot(sm.SLOT_MANUAL_2), "REQ-03: Saving to slot_2 from PauseMenu should succeed")
	_check(sm.has_valid_save(sm.SLOT_MANUAL_2), "REQ-03: slot_2.json should exist and be valid")

	# Close PauseMenu via Esc (ui_cancel) through _input() while a button has focus.
	world.pause_menu._input(_action_event("ui_cancel", true))
	await process_frame
	await process_frame
	_check(not world.pause_menu.is_open() and world.player.input_enabled and world.player.is_physics_processing(),
		"REQ-03: Pressing Esc must close PauseMenu and restore player input and physics")

	# 10. PauseMenu exclusion guards against DressUpPanel, DialogueBox, CluePopup, TitleOverlay, DIZZY_POOF, and airborne StarBlock freeze.
	world.open_dress_up()
	await process_frame
	world._unhandled_input(_action_event("locket_map", true))
	world._unhandled_input(_action_event("ui_cancel", true))
	_check(world.dress_up_panel.is_open() and not world.pause_menu.is_open(),
		"PauseMenu must not open over DressUpPanel (closet interface)")
	world.dress_up_panel.close()
	await process_frame
	await process_frame

	var callback_fired: Array[bool] = []
	var dlg_keys: Array[String] = ["ROOM2_TUTORIAL_1"]
	world.show_dialogue(dlg_keys, func() -> void: callback_fired.append(true))
	await process_frame
	world._unhandled_input(_action_event("locket_map", true))
	world._unhandled_input(_action_event("ui_cancel", true))
	_check(world.dialogue_box.is_open() and not world.pause_menu.is_open(),
		"PauseMenu must not open over DialogueBox (tutorial/cutscene text)")
	# Opening TitleOverlay while DialogueBox has a callback must NOT fire the callback.
	world.open_title_overlay()
	await process_frame
	_check(callback_fired.is_empty() and not world.clue_popup.is_open(),
		"open_title_overlay must suppress active dialogue completion callbacks")
	world._unhandled_input(_action_event("locket_map", true))
	_check(world.title_overlay.is_open() and not world.pause_menu.is_open(),
		"PauseMenu must not open over TitleOverlay")

	# End-to-end manual slot load from TitleOverlay (slot_2 -> Room4) and PauseMenu (slot_1 -> Room2).
	world.title_overlay.press_load_slot(sm.SLOT_MANUAL_2)
	await process_frame
	await process_frame
	_check(not world.title_overlay.is_open() and world.current_room.room_id == "room_4" and world.player.input_enabled and world.player.is_physics_processing(),
		"TitleOverlay press_load_slot(slot_2) must close overlay, load Room4, and restore input/physics")

	# Verify airborne StarBlock stays frozen while PauseMenu is open.
	var r4_sb = world.current_room.get_node_or_null("StarBlock2")
	if r4_sb != null:
		r4_sb.global_position = Vector2(320.0, 140.0)
		var sb_before: Vector2 = r4_sb.global_position
		world.open_pause_menu()
		await process_frame
		for _f in range(8):
			await physics_frame
		_check(r4_sb.global_position.distance_to(sb_before) < 0.01,
			"StarBlock must stay frozen mid-air while PauseMenu is open")
		# Load slot_1 (Room2) from PauseMenu end-to-end.
		world.pause_menu.request_load_slot(sm.SLOT_MANUAL_1)
		await process_frame
		await process_frame
		if world.dialogue_box.is_open():
			world.dialogue_box.close()
			await process_frame
			await process_frame
		_check(not world.pause_menu.is_open() and world.current_room.room_id == "room_2" and world.player.input_enabled and world.player.is_physics_processing(),
			"PauseMenu request_load_slot(slot_1) must close PauseMenu, load Room2, and restore input/physics")

	# Verify PauseMenu does not open during DIZZY_POOF.
	world.player.state = world.player.State.DIZZY_POOF
	world._unhandled_input(_action_event("locket_map", true))
	_check(not world.pause_menu.is_open(), "PauseMenu must not open during Player.State.DIZZY_POOF")
	world.player.state = world.player.State.IDLE_RUN

	# Verify signal-driven autosave actually persists progression mutations (flush deferred autosave).
	gs.unlock_outfit("outfit_sunflower")
	gs.shatter_wall("room_2:auto_test_wall")
	await process_frame
	await process_frame
	sm.run_without_autosave(gs.reset_for_tests)
	_check(sm.load_slot(sm.SLOT_AUTOSAVE), "Signal-driven autosave must be loadable")
	_check(gs.is_wall_shattered("room_2:auto_test_wall") and gs.unlocked_outfits.has("outfit_sunflower"),
		"Signal-driven autosave must persist mid-room progression mutations")

	# Verify fractional version (1.5) and non-room resource path are rejected cleanly.
	var bad_path: String = sm.get_slot_path(sm.SLOT_MANUAL_2)
	var bf := FileAccess.open(bad_path, FileAccess.WRITE)
	bf.store_string(JSON.stringify({"version": 1.5, "current_room_path": "res://scenes/world/Room1.tscn"}))
	bf.close()
	_check(not sm.load_slot(sm.SLOT_MANUAL_2) and sm.last_error_key == "SAVE_ERR_VERSION",
		"Fractional version 1.5 must be rejected with SAVE_ERR_VERSION")
	var bf2 := FileAccess.open(bad_path, FileAccess.WRITE)
	bf2.store_string(JSON.stringify({"version": 1, "current_room_path": "res://assets/sprites/sunflower_necklace.png"}))
	bf2.close()
	_check(not sm.load_slot(sm.SLOT_MANUAL_2) and sm.last_error_key == "SAVE_ERR_CORRUPT",
		"Non-room resource path must be rejected with SAVE_ERR_CORRUPT")

	# 11. Regression checks: live DressUpController visual sync, newest-slot timestamp ordering, .bak recovery,
	# non-numeric updated_unix resilience, and rescued Room 4 missing-clue recovery.
	sm.run_without_autosave(gs.reset_for_new_game)
	_check(not world.player.head_accessory.visible,
		"reset_for_new_game must clear Lily's live HeadSocket accessory via outfit_changed")
	_check(sm.load_slot(sm.SLOT_MANUAL_1), "Reloading slot_1 with crown_gold should succeed")
	_check(world.player.head_accessory.visible,
		"from_save_dict must re-apply crown_gold to Lily's live HeadSocket via outfit_changed")

	# Write autosave (room_1, ts=1000) and slot_1 (room_2, ts=2000) and verify get_newest_valid_slot picks slot_1.
	var auto_file := FileAccess.open(sm.get_slot_path(sm.SLOT_AUTOSAVE), FileAccess.WRITE)
	auto_file.store_string(JSON.stringify({"version": 1, "current_room_path": "res://scenes/world/Room1.tscn", "current_room_id": "room_1", "updated_unix": 1000}))
	auto_file.close()
	var s1_file := FileAccess.open(sm.get_slot_path(sm.SLOT_MANUAL_1), FileAccess.WRITE)
	s1_file.store_string(JSON.stringify({"version": 1, "current_room_path": "res://scenes/world/Room2.tscn", "current_room_id": "room_2", "updated_unix": 2000}))
	s1_file.close()
	var s2_file := FileAccess.open(sm.get_slot_path(sm.SLOT_MANUAL_2), FileAccess.WRITE)
	s2_file.store_string(JSON.stringify({"version": 1, "current_room_path": "res://scenes/world/Room1.tscn", "updated_unix": null}))
	s2_file.close()
	_check(sm.get_slot_metadata(sm.SLOT_MANUAL_2)["updated_unix"] == 0,
		"Non-numeric updated_unix must default safely to 0 without crashing")
	_check(sm.get_newest_valid_slot() == sm.SLOT_MANUAL_1,
		"get_newest_valid_slot must pick the slot with the highest updated_unix (slot_1)")

	# Verify .bak recovery when primary slot file is missing.
	var s1_path: String = sm.get_slot_path(sm.SLOT_MANUAL_1)
	DirAccess.rename_absolute(s1_path, s1_path + ".bak")
	_check(sm.has_valid_save(sm.SLOT_MANUAL_1), "read_slot_data must recover from .bak when primary save is missing")

	# Verify entering rescued Room 4 without Clue #1 auto-collects clue_sunflower_necklace after room setup.
	sm.run_without_autosave(gs.reset_for_tests)
	gs.unlock_ability("unicorn_dash")
	gs.mark_cutscene_seen("room_4", "intro")
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3", false)
	await process_frame
	_check(gs.has_clue("clue_sunflower_necklace"),
		"Entering a rescued Room4 without Clue #1 must auto-collect clue_sunflower_necklace")
	if world.clue_popup.is_open():
		world.clue_popup.close()
		await process_frame

	# Cleanup test saves and world.
	sm.clear_all_saves()
	world.queue_free()
	await process_frame
