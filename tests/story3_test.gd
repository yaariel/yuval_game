extends SceneTree
## Headless verification test for Story 3:
## Pre-unlock Room 2 shimmer + visible SunflowerChest, Room 4 Dash -> Gold Clue #1 -> CluePopup -> Z/K prompt,
## Room 4 -> Room 5 Dash Practice (air-dash gap, puff-cloud catch, practice wall, Crystal Caverns sign,
## one-way Fairy Arch -> Room 1 lit arch), Room 2 backtrack smash & chest persistence, Mirror live equip,
## SfxPlayer CC0 clips, and CREDITS.md asset scan.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/story3_test.gd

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
		print("STORY3 OK")
		quit(0)
	else:
		printerr("STORY3 FAILED (%d failures)" % _failures.size())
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


func _list_asset_files(dir_path: String) -> Array[String]:
	var result: Array[String] = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return result
	d.list_dir_begin()
	var fname := d.get_next()
	while not fname.is_empty():
		if not d.current_is_dir():
			if not fname.ends_with(".import") and not fname.ends_with(".uid"):
				result.append(fname)
		fname = d.get_next()
	d.list_dir_end()
	return result


func _run_checks() -> void:
	var gs := root.get_node_or_null("GameState")
	var sfx := root.get_node_or_null("SfxPlayer")
	_check(gs != null, "GameState autoload not found")
	_check(sfx != null, "SfxPlayer autoload not found")
	if gs == null or sfx == null:
		return
	gs.reset_for_tests()

	# 1. INV-2: InputMap retains strictly the 9 contracted custom actions.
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

	# 2. INV-3: All Story 3 Hebrew Nikud localization keys resolve cleanly.
	var s3_keys := [
		"OUTFIT_OUTFIT_SUNFLOWER", "CHEST_SUNFLOWER_FOUND", "UNICORN_CLUE_1",
		"CLUE_SUNFLOWER_TITLE", "CLUE_SUNFLOWER_DESC", "CLUE_PROGRESS",
		"DASH_PROMPT_WALL", "FAIRY_ARCH_PROMPT",
		"UNICORN_FEED_PROMPT", "UNICORN_FEED_THANKS",
	]
	for k in s3_keys:
		var val := Loc.tr_safe(k)
		_check(val != k and not val.is_empty(), "INV-3: Missing Hebrew translation for '%s'" % k)

	# 3. INV-5: SfxPlayer resolves & plays all 9 CC0 SFX clips, and CREDITS.md logs every non-sidecar asset.
	var required_sfx := [
		"jump", "dash", "wall_shimmer", "wall_shatter",
		"chime", "chest_open", "dizzy_poof", "zap", "teleport", "crunch_bite",
	]
	for sfx_key in required_sfx:
		_check(sfx.has_sfx(sfx_key), "INV-5: SfxPlayer missing CC0 audio asset for '%s'" % sfx_key)
		_check(sfx.play(sfx_key), "SfxPlayer.play('%s') should succeed" % sfx_key)

	var credits_text := FileAccess.get_file_as_string("res://CREDITS.md")
	_check(not credits_text.is_empty(), "INV-5: CREDITS.md must exist and be readable")
	for sub in ["sprites", "audio", "fonts"]:
		var files := _list_asset_files("res://assets/" + sub)
		_check(not files.is_empty(), "INV-5: Expected non-empty assets/%s directory" % sub)
		for fname in files:
			_check(credits_text.contains(fname),
				"INV-5: Asset 'assets/%s/%s' must be logged in CREDITS.md" % [sub, fname])

	# 4. Boot World in Room 1 (verify dormant Fairy Arch landmark).
	gs.intro_played = true
	gs.room2_tutorial_played = true
	gs.cavern1_tutorial_played = true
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
	var clue_popup = world.clue_popup
	var panel = world.dress_up_panel
	_check(clue_popup != null and clue_popup.root.layout_direction == Control.LAYOUT_DIRECTION_LOCALE,
		"CluePopup must use LAYOUT_DIRECTION_LOCALE")

	# Verify Room 1 Fairy Arch starts dormant and has no return RoomExit.
	var r1 = world.current_room
	_check(r1.get_node_or_null("Spawns/from_fairy_arch") != null, "Room1 must have Spawns/from_fairy_arch")
	var r1_arch_glow = r1.get_node_or_null("FairyArchLandmark/ArchPortalGlow")
	var r1_arch_sparkles = r1.get_node_or_null("FairyArchLandmark/ArchSparkles")
	_check(r1_arch_glow != null and not r1_arch_glow.visible and r1_arch_sparkles != null and not r1_arch_sparkles.emitting,
		"Room1 FairyArchLandmark should start dormant before Room 5 shortcut is used")
	# Pressing locket_map (M/Tab) now opens PauseMenu (Phase 2 Story 1) without opening CluePopup/Dialogue/DressUp.
	Input.parse_input_event(_action_event("locket_map", true))
	Input.flush_buffered_events()
	await process_frame
	_check(world.pause_menu.is_open() and not clue_popup.is_open() and not dbox.is_open() and not panel.is_open(),
		"locket_map must open PauseMenu without opening CluePopup/DialogueBox/DressUpPanel")
	world.pause_menu.close()
	await process_frame
	await process_frame

	# 5. REQ-09-F1: Room 2 pre-unlock CrackedWall shimmer (no SFX spam) + visible SunflowerChest behind wall.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	var room2 = world.current_room
	var r2_cw = room2.get_node_or_null("CrackedWall")
	var r2_chest = room2.get_node_or_null("SunflowerChest")
	_check(r2_cw != null, "Room2 should have CrackedWall")
	_check(r2_chest != null and r2_chest.chest_id == "room_2:sunflower_chest" and r2_chest.reward_outfit_id == "outfit_sunflower",
		"Room2 should have visible SunflowerChest (room_2:sunflower_chest -> outfit_sunflower)")
	_check(r2_chest != null and r2_chest.position.x > r2_cw.position.x and is_equal_approx(r2_chest.position.y, 224.0),
		"SunflowerChest must sit visibly inside the glowing alcove behind CrackedWall")

	var sfx_before_shimmer: int = sfx.play_count
	r2_cw._on_touch_entered(player)
	await process_frame
	_check(r2_cw.is_shimmering and sfx.last_played == "wall_shimmer" and sfx.play_count == sfx_before_shimmer + 1,
		"Pre-unlock CrackedWall touch should play shimmer and wall_shimmer SFX once")
	# Re-touching while is_shimmering must NOT spam wall_shimmer SFX.
	r2_cw._on_touch_entered(player)
	_check(sfx.play_count == sfx_before_shimmer + 1,
		"Re-touching CrackedWall while is_shimmering must not spam wall_shimmer SFX")
	r2_cw._on_touch_exited(player)
	# Dash ignored while has_unicorn_dash == false.
	Input.action_press("dash")
	await physics_frame
	Input.action_release("dash")
	_check(player.state != player.State.DASH, "dash must be ignored before Unicorn rescue")

	# 6. REQ-10: Room 4 Unicorn rescue (Dash first -> golden UNICORN_CLUE_1 -> CluePopup 1/3 -> Z/K prompt).
	world.load_room("res://scenes/world/Room4.tscn", "from_room_3")
	await process_frame
	await process_frame
	var room4 = world.current_room
	var rear_wall = room4.get_node_or_null("RearCrackedWall")
	_check(rear_wall != null and rear_wall.wall_id == "room_4:rear_crystal_wall",
		"Room4 should have RearCrackedWall (room_4:rear_crystal_wall)")
	_check(room4.dash_prompt_root != null and not room4.dash_prompt_root.visible,
		"Room4 DashPromptRoot must start hidden before Unicorn rescue")

	# Lock all 3 Room 4 MoonButtons.
	for i in range(1, 4):
		var sb = room4.get_node("StarBlock%d" % i)
		var mb = room4.get_node("MoonButton%d" % i)
		sb.global_position = mb.global_position
	for _f in range(6):
		await physics_frame
	await process_frame

	_check(gs.has_unicorn_dash == true, "Unicorn rescue must grant Unicorn Dash first")
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("UNICORN_RESCUE_1"),
		"Rescue dialogue should start with UNICORN_RESCUE_1")
	_check(not room4.dash_prompt_root.visible, "DashPromptRoot must stay hidden during rescue dialogue")
	# Advance to the 4th line (UNICORN_CLUE_1) and verify gold highlight + chime SFX.
	for _step in range(3):
		dbox._unhandled_input(_action_event("interact", true))
	_check(dbox.get_current_text() == Loc.tr_safe("UNICORN_CLUE_1"),
		"4th rescue dialogue line must be UNICORN_CLUE_1")
	var clue_color: Color = dbox.text_label.get_theme_color("font_color")
	_check(clue_color.is_equal_approx(dbox.CLUE_TEXT_COLOR),
		"UNICORN_CLUE_1 must render in gold CLUE_TEXT_COLOR (got %s)" % str(clue_color))
	_check(sfx.last_played == "chime", "Showing UNICORN_CLUE_1 should play chime SFX")

	# Advance past last line -> records clue_sunflower_necklace (1/3) and opens CluePopup!
	dbox._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(not dbox.is_open(), "DialogueBox should close after UNICORN_CLUE_1")
	_check(gs.has_clue("clue_sunflower_necklace") and gs.collected_clues.size() == 1 and gs.TOTAL_CLUES == 3,
		"GameState must record clue_sunflower_necklace (1/3)")
	_check(not gs.collect_clue("clue_sunflower_necklace"), "GameState.collect_clue must be idempotent")
	_check(clue_popup.is_open() and clue_popup.clue_icon.texture != null,
		"CluePopup must open with sunflower_necklace illustration")
	_check(clue_popup.progress_label.text.contains("1/3"),
		"CluePopup progress_label should show 1/3 (got '%s')" % clue_popup.progress_label.text)
	var menu_hint: Label = clue_popup.menu_hint_label
	var close_hint: Label = clue_popup.hint_label
	_check(menu_hint.is_visible_in_tree() and menu_hint.text == Loc.tr_safe("CLUE_MENU_HINT") and menu_hint.text.contains("צ")
		and close_hint.text == Loc.tr_safe("UI_DONE") and menu_hint.get_index() == close_hint.get_index() - 1,
		"REQ-34, REQ-34-F1, REQ-34-F2: Sunflower popup must show CLUE_MENU_HINT right above its close prompt")
	await process_frame
	await process_frame
	var popup_panel: Control = clue_popup.get_node("Root/Center/Panel")
	_check(Rect2(Vector2.ZERO, Vector2(480, 270)).encloses(popup_panel.get_global_rect()),
		"REQ-36-F3: Sunflower popup must fit the 480x270 screen (got %s)" % str(popup_panel.get_global_rect()))
	_check(not player.input_enabled, "Player input must stay locked while CluePopup is open")
	_check(not room4.dash_prompt_root.visible, "DashPromptRoot must stay hidden while CluePopup is open")

	# Close CluePopup -> re-enables player input and reveals floating Z/K prompt next to RearCrackedWall!
	clue_popup._unhandled_input(_action_event("interact", true))
	await process_frame
	await process_frame
	_check(not clue_popup.is_open() and player.input_enabled,
		"Closing CluePopup should re-enable player input")
	_check(room4.dash_prompt_root.visible,
		"Floating Z/K DashPromptRoot must appear after CluePopup closes")
	# Approaching RearCrackedWall while DashPromptRoot is visible must NOT show overlapping CrackedWall hint bubble.
	rear_wall._on_touch_entered(player)
	await process_frame
	_check(not rear_wall.prompt_root.visible and room4.dash_prompt_root.visible,
		"RearCrackedWall.prompt_root must stay hidden while Room4 DashPromptRoot is visible")
	rear_wall._on_touch_exited(player)

	# Freed Unicorn is interactable: feeding plays crunch_bite SFX and opens "Yummy! Thanks!" dialogue.
	var unicorn_cage = room4.get_node("UnicornCage")
	unicorn_cage.feeder.enter(player)
	await process_frame
	_check(unicorn_cage.feed_prompt_root.visible, "Freed Unicorn should show feed prompt when Lily stands nearby")
	unicorn_cage.feeder._unhandled_input(_action_event("interact", true))
	await process_frame
	_check(sfx.last_played == "crunch_bite", "Feeding the Unicorn should play crunch_bite SFX")
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("UNICORN_FEED_THANKS"),
		"Feeding the Unicorn should open Hebrew 'Yummy! Thanks!' dialogue")
	dbox._unhandled_input(_action_event("interact", true))
	unicorn_cage.feeder.exit(player)
	await process_frame
	await process_frame
	_check(not dbox.is_open() and player.input_enabled, "Closing Unicorn feed dialogue should re-enable player input")

	# 7. REQ-09: Smash Room 4 RearCrackedWall -> enter Room 5 -> puff-cloud catch -> air-dash gap -> practice wall -> sign -> Fairy Arch -> Room 1.
	player.place_at(Vector2(600.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for _f in range(18):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
	await process_frame
	_check(gs.shattered_walls.get("room_4:rear_crystal_wall", false) == true,
		"Unicorn Dash must shatter Room4 RearCrackedWall")
	_check(not room4.dash_prompt_root.visible,
		"DashPromptRoot must hide once room_4:rear_crystal_wall is shattered")

	# Transition to Room 5 via ExitToRoom5.
	world._transition_cooldown = 0.0
	room4.get_node("ExitToRoom5")._on_body_entered(player)
	await process_frame
	await process_frame
	var room5 = world.current_room
	_check(room5 != null and room5.room_id == "room_5", "ExitToRoom5 should load Room5")
	_check(not _has_rigid_body(room5), "INV-4: Room5 must contain zero RigidBody2D nodes")

	# Fall into wide gap -> PuffCloudCatch triggers gentle DIZZY_POOF back to safe_ledge (INV-1).
	var safe_ledge: Vector2 = room5.get_spawn_position("safe_ledge")
	var caught := []
	room5.puff_cloud_caught.connect(func() -> void: caught.append(true))
	player.place_at(Vector2(224.0, 252.0))
	for _f in range(8):
		await physics_frame
		if player.state == player.State.DIZZY_POOF:
			break
	_check(player.state == player.State.DIZZY_POOF and caught.size() == 1,
		"INV-1: Falling into Room 5 wide gap must trigger PuffCloudCatch DIZZY_POOF")
	for _f in range(50):
		await physics_frame
		if player.state == player.State.IDLE_RUN:
			break
	_check(player.global_position.distance_to(safe_ledge) < 2.0,
		"PuffCloudCatch must return Lily gently to Spawns/safe_ledge (got %s, expected %s)" % [str(player.global_position), str(safe_ledge)])

	# Clear the wide gap with jump + air-dash!
	for _f in range(25):
		await physics_frame
	player.place_at(Vector2(160.0, 224.0))
	player.facing = 1
	for _f in range(3):
		await physics_frame
	Input.action_press("move_right")
	Input.parse_input_event(_action_event("jump", true))
	Input.flush_buffered_events()
	var air_dashed := false
	for f in range(55):
		await physics_frame
		if f == 12:
			Input.parse_input_event(_action_event("dash", true))
			Input.flush_buffered_events()
			air_dashed = true
		if f == 14:
			Input.parse_input_event(_action_event("dash", false))
			Input.flush_buffered_events()
		if f > 20 and player.is_on_floor() and player.global_position.x >= 272.0:
			break
	Input.action_release("move_right")
	Input.parse_input_event(_action_event("jump", false))
	Input.flush_buffered_events()
	_check(air_dashed and player.is_on_floor() and player.global_position.x >= 272.0,
		"Jump + air-dash should cleanly clear Room 5's wide gap onto x>=272 (got x=%.1f, floor=%s)" % [player.global_position.x, str(player.is_on_floor())])

	# Smash Room 5 PracticeWall1.
	for _f in range(25):
		await physics_frame
	player.place_at(Vector2(344.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for _f in range(18):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
	_check(gs.shattered_walls.get("room_5:practice_wall_1", false) == true,
		"Unicorn Dash must smash Room5 PracticeWall1")

	# Room 5 layout: PracticeWall2 sits left of the elevated interactive FairyArchVisual (no CrystalCavernsSign).
	var pw2 = room5.get_node("PracticeWall2")
	var farch = room5.get_node("FairyArchVisual")
	_check(room5.get_node_or_null("CrystalCavernsSign") == null, "Room5 should no longer have CrystalCavernsSign")
	_check(pw2.position.x < farch.position.x,
		"Room5 layout must place PracticeWall2 left of FairyArchVisual (pw2=%.1f, arch=%.1f)" % [pw2.position.x, farch.position.x])

	_check(not gs.fairy_arch_unlocked, "Room 5 FairyArch must start locked")
	# Interact at FairyArchVisual -> sets fairy_arch_unlocked, plays teleport SFX, returns to Room 1 lit arch!
	world._transition_cooldown = 0.0
	room5.arch_zone.enter(player)
	room5.arch_zone._unhandled_input(_action_event("interact", true))
	await process_frame
	await process_frame
	_check(gs.fairy_arch_unlocked == true, "Interacting with Room 5 FairyArch must set fairy_arch_unlocked = true")
	_check(sfx.last_played == "teleport", "Room 5 FairyArch should play teleport SFX")
	_check(world.current_room.room_id == "room_1", "Room 5 FairyArch must return Lily to Room 1")
	var lit_r1 = world.current_room
	var lit_glow = lit_r1.get_node("FairyArchLandmark/ArchPortalGlow")
	var lit_sparkles = lit_r1.get_node("FairyArchLandmark/ArchSparkles")
	_check(lit_r1.get_node("FairyArchLandmark").visible and lit_glow.visible and lit_sparkles.emitting,
		"Room 1 FairyArchLandmark must appear and illuminate once fairy_arch_unlocked is true")
	var r1_arch_spawn: Vector2 = lit_r1.get_spawn_position("from_fairy_arch")
	_check(player.global_position.distance_to(r1_arch_spawn) < 2.0,
		"Player must spawn at Room 1 Spawns/from_fairy_arch")

	# 8. REQ-09 & REQ-10: Room 2 backtrack smash, open SunflowerChest, re-enter persistence, and Room 1 Mirror live equip.
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	await process_frame
	var r2_bt = world.current_room
	var bt_cw = r2_bt.get_node("CrackedWall")
	var bt_chest = r2_bt.get_node("SunflowerChest")
	# Wait for any dash cooldown, then dash right into CrackedWall.
	for _f in range(25):
		await physics_frame
	player.place_at(Vector2(452.0, 224.0))
	player.facing = 1
	await physics_frame
	Input.action_press("dash")
	for _f in range(18):
		await physics_frame
		if _f == 1:
			Input.action_release("dash")
	_check(gs.shattered_walls.get("room_2:crystal_wall", false) == true,
		"Unicorn Dash must shatter Room2 CrackedWall")
	_check(sfx.last_played == "wall_shatter", "Shattering CrackedWall should play wall_shatter SFX")

	# Open visible SunflowerChest behind wall.
	bt_chest.interact_zone.enter(player)
	bt_chest.interact_zone._unhandled_input(_action_event("interact", true))
	_check(bt_chest.is_opened() and gs.unlocked_outfits.has("outfit_sunflower"),
		"Opening Room2 SunflowerChest must unlock outfit_sunflower")
	_check(sfx.last_played == "chest_open", "Opening SunflowerChest should play chest_open SFX")
	_check(dbox.is_open() and dbox.get_current_text() == Loc.tr_safe("CHEST_SUNFLOWER_FOUND"),
		"Opening SunflowerChest should show Hebrew CHEST_SUNFLOWER_FOUND dialogue")
	dbox._unhandled_input(_action_event("interact", true))
	bt_chest.interact_zone.exit(player)
	await process_frame

	# Leave & re-enter Room 2 -> wall remains absent, chest remains opened.
	world.load_room("res://scenes/world/Room1.tscn", "from_room_2")
	await process_frame
	world.load_room("res://scenes/world/Room2.tscn", "from_room_1")
	await process_frame
	_check(world.current_room.get_node_or_null("CrackedWall") == null,
		"Re-entering Room2 must keep room_2:crystal_wall shattered")
	var reloaded_chest = world.current_room.get_node("SunflowerChest")
	_check(reloaded_chest.is_opened(), "Re-entering Room2 must keep SunflowerChest opened")

	# Return to Room 1 Mirror and equip outfit_sunflower live (AD-4).
	world.load_room("res://scenes/world/Room1.tscn", "from_room_2")
	await process_frame
	var mirror = world.current_room.get_node("DressUpMirror")
	mirror.interact_zone.enter(player)
	mirror.interact_zone._unhandled_input(_action_event("interact", true))
	_check(panel.is_open(), "Room1 DressUpMirror should open DressUpPanel")
	var equipped_btn: Button = null
	for btn in panel._option_buttons.get("head_id", []):
		var b := btn as Button
		if String(b.get_meta("outfit_id", "")) == "outfit_sunflower":
			b.pressed.emit()
			equipped_btn = b
			break
	_check(equipped_btn != null and equipped_btn.button_pressed,
		"DressUpPanel should show and equip outfit_sunflower in head_id slot")
	_check(sfx.last_played == "chime", "Equipping outfit_sunflower at Mirror should play chime SFX")
	var head_acc := player.get_node("HeadSocket/Accessory") as Sprite2D
	_check(head_acc.visible and head_acc.texture == load("res://assets/sprites/sunflower_wreath.png"),
		"AD-4: Equipping outfit_sunflower must update Player HeadSocket/Accessory live to sunflower_wreath.png")
	panel._unhandled_input(_action_event("interact", true))
	mirror.interact_zone.exit(player)

	world.queue_free()
	await process_frame
