extends SceneTree
## Headless smoke test for Story 1 (Godot foundation, Hebrew Nikud UI, Room 1, Dress-Up Mirror).
## Covers all rows of the Story 1 I/O & Edge-Case Matrix.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd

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
		print("SMOKE OK")
		quit(0)
	else:
		printerr("SMOKE FAILED (%d failures)" % _failures.size())
		quit(1)


func _press_action_event(action_name: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	return ev


func _run_checks() -> void:
	# 1. Seam 3 / INV-2: Exactly the 9 contracted custom actions exist (4 move_* + 5 core actions).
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
		"InputMap custom actions mismatch: got %s, expected %s" % [str(custom_actions), str(expected_actions)])

	# 2. REQ-01 & REQ-01-F1: Missing key returns raw key; all contracted Hebrew keys resolve to Hebrew (INV-3).
	# Note: GameState._ready() sets locale to "he" at startup without manual test override.
	_check(TranslationServer.get_locale().begins_with("he"),
		"Expected startup locale to be Hebrew ('he'), got '%s'" % TranslationServer.get_locale())
	_check(Loc.tr_safe("MISSING_KEY") == "MISSING_KEY",
		"Loc.tr_safe('MISSING_KEY') returned '%s'" % Loc.tr_safe("MISSING_KEY"))
	var intro1 := Loc.tr_safe("INTRO_1")
	_check(intro1 != "INTRO_1" and intro1.contains("שָׁלוֹם"),
		"Expected Hebrew Nikud for INTRO_1, got '%s'" % intro1)
	# REQ-33, REQ-33-F2: no game text and no window title names Lily.
	var csv := FileAccess.open("res://localization/strings.csv", FileAccess.READ)
	_check(csv != null, "REQ-33: localization/strings.csv must be readable")
	if csv != null:
		var header := csv.get_csv_line()
		var he_col := header.find("he")
		var named: Array[String] = []
		while not csv.eof_reached():
			var row := csv.get_csv_line()
			if he_col >= 0 and row.size() > he_col and (row[he_col].contains("לִילִי") or row[he_col].contains("לילי")):
				named.append(row[0])
		csv.close()
		_check(he_col >= 0 and named.is_empty(), "REQ-33: No Hebrew string may name Lily, found in %s" % str(named))
	var app_name := String(ProjectSettings.get_setting("application/config/name"))
	_check(app_name == "Journey to the Land of Magic" and not app_name.to_lower().contains("lily"),
		"REQ-33-F2: The window title must be 'Journey to the Land of Magic', got '%s'" % app_name)
	var all_ui_keys := [
		"INTRO_1", "INTRO_2", "INTRO_3", "INTRO_4", "INTRO_5", "INTRO_6",
		"UI_CONTINUE", "UI_DONE", "MIRROR_PROMPT", "DRESSUP_TITLE",
		"DRESSUP_SLOT_PALETTE", "DRESSUP_SLOT_HEAD", "DRESSUP_SLOT_BACK", "DRESSUP_SLOT_TRAIL",
		"CHEST_PROMPT", "CHEST_CROWN_FOUND",
	]
	for k in all_ui_keys:
		var v := Loc.tr_safe(k)
		_check(v != k and not v.is_empty(), "Expected Hebrew translation for key '%s', got '%s'" % [k, v])

	# 3. Seam 2: GameState autoload members, starter outfits, outfit_changed signal, locked/unknown ignored.
	var gs := root.get_node_or_null("GameState")
	_check(gs != null, "GameState autoload not found")
	if gs != null:
		for outfit_id in gs.outfit_slots.keys():
			var okey := "OUTFIT_" + String(outfit_id).to_upper()
			_check(Loc.tr_safe(okey) != okey, "Expected Hebrew translation for outfit key '%s'" % okey)
		_check(gs.has_unicorn_dash == false, "has_unicorn_dash should default to false")
		_check(gs.equipped_outfit.get("palette_id") == "palette_pink", "default palette should be palette_pink")
		var emitted_equipped: Array[Dictionary] = []
		var on_changed := func(eq: Dictionary) -> void:
			emitted_equipped.append(eq)
		gs.outfit_changed.connect(on_changed)

		var ok_locked: bool = gs.set_equipped("head_id", "crown_gold")
		_check(not ok_locked, "crown_gold should be locked until found in the Room1 chest")
		var ok_trail_locked: bool = gs.set_equipped("trail_id", "trail_stars")
		_check(not ok_trail_locked, "trail_stars should be locked until earned in Room6 Star Shrine")
		var ok_known: bool = gs.set_equipped("palette_id", "palette_lavender")
		_check(ok_known, "set_equipped('palette_id', 'palette_lavender') should succeed")
		_check(emitted_equipped.size() == 1, "outfit_changed should emit once on change, got %d" % emitted_equipped.size())
		_check(gs.equipped_outfit.get("palette_id") == "palette_lavender", "equipped palette_id should be palette_lavender")

		var ok_unknown: bool = gs.set_equipped("head_id", "nonexistent_hat")
		_check(not ok_unknown, "unknown outfit ID should be ignored")
		var ok_wrong_slot: bool = gs.set_equipped("palette_id", "head_none")
		_check(not ok_wrong_slot, "wrong-slot outfit ID should be ignored")
		_check(emitted_equipped.size() == 1, "ignored set_equipped calls must not emit outfit_changed")

		gs.outfit_changed.disconnect(on_changed)
		gs.set_equipped("palette_id", "palette_pink")

	# 4. World.tscn instantiates cleanly with Room1, Player, DialogueBox, and DressUpPanel.
	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	_check(world_scene != null, "Failed to load res://scenes/world/World.tscn")
	if world_scene == null:
		return

	var world := world_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	var room = world.current_room
	_check(room != null and room.room_id == "room_1", "World should load Room1 on ready")
	_check(gs != null and gs.current_room_id == "room_1", "GameState.current_room_id should be 'room_1'")

	var player = world.player
	_check(player != null and player.is_in_group("player"), "World should have Player")
	if player != null:
		_check(player.collision_layer == 2, "Player collision_layer should be 2")
		_check(player.collision_mask == 101, "Player collision_mask should be 101 (layers 1,3,6,7)")

	# 5. REQ-01 Matrix row: Entering Room 1 opens DialogueBox with vocalized Hebrew RTL; interact advances & closes.
	var dbox = world.dialogue_box
	_check(dbox != null and dbox.root.layout_direction == Control.LAYOUT_DIRECTION_LOCALE,
		"DialogueBox root must use LAYOUT_DIRECTION_LOCALE")
	_check(dbox.is_open(), "Entering Room 1 should open intro DialogueBox")
	_check(not player.input_enabled, "Player input should be frozen while DialogueBox is open")

	# Behavioral input-freeze check while DialogueBox is open.
	var frozen_pos: Vector2 = player.global_position
	Input.action_press("move_right")
	Input.parse_input_event(_press_action_event("jump"))
	Input.flush_buffered_events()
	for _f in range(3):
		await physics_frame
	Input.action_release("move_right")
	var rel_frozen_jump := InputEventAction.new()
	rel_frozen_jump.action = "jump"
	rel_frozen_jump.pressed = false
	Input.parse_input_event(rel_frozen_jump)
	Input.flush_buffered_events()
	_check(player.global_position.distance_to(frozen_pos) < 0.5 and player.state == player.State.IDLE_RUN,
		"Player should not move or jump while input_enabled is false")
	var initial_mirror = room.get_node("DressUpMirror")
	initial_mirror.interact_zone.enter(player)
	initial_mirror.interact_zone._unhandled_input(_press_action_event("interact"))
	_check(not world.dress_up_panel.is_open(), "DressUpMirror should ignore interact while input_enabled is false")
	initial_mirror.interact_zone.exit(player)

	for i in range(room.INTRO_KEYS.size()):
		var expected_line := Loc.tr_safe(room.INTRO_KEYS[i])
		var expected_hint := Loc.tr_safe("UI_DONE" if i == room.INTRO_KEYS.size() - 1 else "UI_CONTINUE")
		_check(dbox.get_current_text() == expected_line,
			"Intro line %d mismatch: got '%s', expected '%s'" % [i + 1, dbox.get_current_text(), expected_line])
		_check(dbox.hint_label.text == expected_hint,
			"Intro line %d hint mismatch: got '%s', expected '%s'" % [i + 1, dbox.hint_label.text, expected_hint])
		dbox._unhandled_input(_press_action_event("interact"))
	_check(not dbox.is_open(), "Advancing all intro lines via interact should close DialogueBox")
	await process_frame
	_check(player.input_enabled, "Player input should re-enable after DialogueBox closes")
	_check(gs != null and gs.intro_played == true, "GameState.intro_played should be true after Room1 entry")

	# 6. REQ-01-F1 Matrix row: DialogueBox requesting missing key shows raw key without crash or blank box.
	var missing_keys: Array[String] = ["MISSING_KEY"]
	dbox.show_lines(missing_keys)
	_check(dbox.is_open() and dbox.get_current_text() == "MISSING_KEY",
		"DialogueBox should show raw MISSING_KEY, got '%s'" % dbox.get_current_text())
	dbox.close()
	await process_frame

	# 7. Room1 TileMapLayer collision layers, DressUpMirror, & CrownChest checks (seam 4).
	var mirror = null
	var chest = null
	if room != null:
		var solid: TileMapLayer = room.get_node("SolidTiles")
		var one_way: TileMapLayer = room.get_node("OneWayLedges")
		_check(not solid.get_used_cells().is_empty(), "Room1 SolidTiles should have floor tiles")
		_check(not one_way.get_used_cells().is_empty(), "Room1 OneWayLedges should have ledge tiles")
		_check(solid.tile_set.get_physics_layer_collision_layer(0) == 1, "SolidTiles should be on layer 1 (world)")
		_check(one_way.tile_set.get_physics_layer_collision_layer(0) == 64, "OneWayLedges should be on layer 7 (one_way)")
		mirror = room.get_node("DressUpMirror")
		_check(mirror != null and mirror.collision_layer == 8 and mirror.collision_mask == 2,
			"DressUpMirror should be on layer 4 (8) detecting player layer 2 (2)")
		chest = room.get_node("CrownChest")
		_check(chest != null and chest.collision_layer == 8 and chest.collision_mask == 2,
			"CrownChest should be on layer 4 (8) detecting player layer 2 (2)")

	# 7b. Opening CrownChest on top platform unlocks crown_gold and shows Hebrew reward dialogue.
	if chest != null and player != null:
		_check(not chest.is_opened(), "CrownChest should start closed")
		chest.interact_zone.enter(player)
		chest.interact_zone._unhandled_input(_press_action_event("interact"))
		_check(chest.is_opened(), "Interacting with CrownChest should open it")
		_check(gs.opened_chests.get("room_1:crown_chest", false) == true, "GameState should record opened chest")
		_check(gs.unlocked_outfits.has("crown_gold"), "Opening CrownChest should unlock crown_gold")
		_check(dbox.is_open() and dbox.get_current_text().contains("כֶּתֶר"),
			"Opening CrownChest should show Hebrew reward dialogue, got '%s'" % dbox.get_current_text())
		dbox._unhandled_input(_press_action_event("interact"))
		chest.interact_zone.exit(player)
		await process_frame
		_check(not dbox.is_open() and player.input_enabled, "Closing chest dialogue should re-enable player input")

	# 7c. Room re-entry persistence: reloading Room1 must not replay intro or close CrownChest.
	world.load_room("res://scenes/world/Room1.tscn", "start")
	await process_frame
	await process_frame
	room = world.current_room
	mirror = room.get_node("DressUpMirror")
	var reloaded_chest = room.get_node("CrownChest")
	_check(not dbox.is_open(), "Reloading Room1 must not replay intro DialogueBox")
	_check(reloaded_chest != null and reloaded_chest.is_opened(),
		"Reloaded CrownChest should remain opened via GameState.opened_chests")
	_check(reloaded_chest.open_visual.visible and not reloaded_chest.closed_visual.visible,
		"Reloaded CrownChest should render open visuals")
	reloaded_chest.interact_zone.enter(player)
	reloaded_chest.interact_zone._unhandled_input(_press_action_event("interact"))
	_check(not dbox.is_open(), "Interacting with already-opened CrownChest must not re-open DialogueBox")
	reloaded_chest.interact_zone.exit(player)

	# 8. REQ-11 Matrix row: interact inside DressUpMirror opens DressUpPanel; clicking option buttons equips & unequips live; interact closes.
	var panel = world.dress_up_panel
	_check(panel != null and panel.root.layout_direction == Control.LAYOUT_DIRECTION_LTR and panel.panel.layout_direction == Control.LAYOUT_DIRECTION_LOCALE,
		"DressUpPanel Root must stay LTR (docking panel right of Lily) while Panel uses LAYOUT_DIRECTION_LOCALE")
	if mirror != null and player != null:
		mirror.interact_zone.enter(player)
		mirror.interact_zone._unhandled_input(_press_action_event("interact"))
		_check(panel.is_open(), "Pressing interact inside DressUpMirror should open DressUpPanel")
		_check(not player.input_enabled, "Player input should be frozen while DressUpPanel is open")
		_check(panel.title_label.text == Loc.tr_safe("DRESSUP_TITLE"), "DressUpPanel title_label should render DRESSUP_TITLE")
		_check(panel.done_button.text == Loc.tr_safe("UI_DONE"), "DressUpPanel done_button should render UI_DONE")
		_check(panel.slots_container.get_child_count() == 2,
			"DressUpPanel should skip single-option back_id & trail_id and show 2 slots before unlocking trail_stars, got %d" % panel.slots_container.get_child_count())

		# Unlock trail_stars and reopen panel to keep live SparkleTrail smoke coverage.
		panel.close()
		await process_frame
		gs.unlock_outfit("trail_stars")
		mirror.interact_zone._unhandled_input(_press_action_event("interact"))
		_check(panel.slots_container.get_child_count() == 3,
			"DressUpPanel should show 3 slots after unlocking trail_stars, got %d" % panel.slots_container.get_child_count())

		var click_option := func(slot: String, id: String) -> Button:
			for btn in panel._option_buttons.get(slot, []):
				var b := btn as Button
				if String(b.get_meta("outfit_id", "")) == id:
					b.pressed.emit()
					return b
			return null

		var b_lav: Button = click_option.call("palette_id", "palette_lavender")
		var b_crown: Button = click_option.call("head_id", "crown_gold")
		var b_stars: Button = click_option.call("trail_id", "trail_stars")
		_check(b_lav != null and b_lav.button_pressed and b_lav.text == Loc.tr_safe("OUTFIT_PALETTE_LAVENDER"),
			"Clicking palette_lavender button should toggle it pressed and display Hebrew label")
		_check(b_crown != null and b_crown.button_pressed and b_crown.text == Loc.tr_safe("OUTFIT_CROWN_GOLD"),
			"Clicking crown_gold button should toggle it pressed and display Hebrew label")
		_check(b_stars != null and b_stars.button_pressed and b_stars.text == Loc.tr_safe("OUTFIT_TRAIL_STARS"),
			"Clicking trail_stars button should toggle it pressed and display Hebrew label")

		var mat := player.sprite.material as ShaderMaterial
		var expected_lav := Color("d9b8ff")
		var actual_hair: Vector3 = mat.get_shader_parameter("hair_main")
		_check(actual_hair.distance_to(Vector3(expected_lav.r, expected_lav.g, expected_lav.b)) < 0.01,
			"Palette shader hair_main should update live to lavender")
		var head_acc := player.get_node("HeadSocket/Accessory") as Sprite2D
		var trail := player.get_node("SparkleTrail") as GPUParticles2D
		_check(head_acc.visible and head_acc.texture != null, "HeadSocket/Accessory should show crown_gold")
		_check(trail.visible and trail.emitting, "SparkleTrail should emit for trail_stars")

		# Verify DressUpPanel's live character preview rig updates in real time alongside Player.
		var preview_sprite := panel.preview_rig.get_node("Sprite2D") as Sprite2D
		var preview_mat := preview_sprite.material as ShaderMaterial
		var preview_hair: Vector3 = preview_mat.get_shader_parameter("hair_main")
		var preview_head := panel.preview_rig.get_node("HeadSocket/Accessory") as Sprite2D
		var preview_back := panel.preview_rig.get_node("BackSocket/Accessory") as Sprite2D
		var preview_trail := panel.preview_rig.get_node("SparkleTrail") as GPUParticles2D
		_check(preview_sprite.visible and preview_hair.distance_to(Vector3(expected_lav.r, expected_lav.g, expected_lav.b)) < 0.01,
			"DressUpPanel live preview sprite should update hair_main to lavender in real time")
		_check(preview_head.visible and preview_head.texture != null,
			"DressUpPanel live preview HeadSocket/Accessory should show crown_gold in real time")
		_check(preview_back.z_index >= 0 and preview_trail.z_index >= 0,
			"DressUpPanel preview BackSocket/Accessory and SparkleTrail must not use negative z_index behind PreviewFrame")
		_check(preview_trail.visible and preview_trail.emitting,
			"DressUpPanel live preview SparkleTrail should emit for trail_stars in real time")

		# Unequip crown and sparkle trail via panel buttons.
		click_option.call("head_id", "head_none")
		click_option.call("trail_id", "trail_none")
		_check(not head_acc.visible and head_acc.texture == null, "Unequipping head_none should hide crown")
		_check(not trail.visible and not trail.emitting, "Unequipping trail_none should stop SparkleTrail")

		# Close DressUpPanel via interact input (not direct panel.close()).
		panel._unhandled_input(_press_action_event("interact"))
		mirror.interact_zone.exit(player)
		_check(not panel.is_open(), "Pressing interact should close DressUpPanel")
		await process_frame
		_check(player.input_enabled, "Player input should re-enable after DressUpPanel closes")

	# 9. REQ-02 Matrix row (Coyote jump): jump pressed shortly after leaving a ledge makes Player jump.
	if player != null:
		player.place_at(Vector2(100, 224))
		for _f in range(4):
			await physics_frame
		_check(player.is_on_floor(), "Player should be grounded on Room1 floor before coyote jump test")
		# Move player off the ground (simulating walking off a ledge) while coyote timer is still active.
		player.global_position = Vector2(100, 180)
		await physics_frame # leaves floor, coyote timer ticks down slightly but remains > 0
		_check(not player.is_on_floor(), "Player should be airborne during coyote window")
		Input.parse_input_event(_press_action_event("jump"))
		Input.flush_buffered_events()
		var coyote_jumped := false
		for _f in range(3):
			await physics_frame
			if player.velocity.y < 0.0 and player.state == player.State.JUMP:
				coyote_jumped = true
				break
		var rel_ev := InputEventAction.new()
		rel_ev.action = "jump"
		rel_ev.pressed = false
		Input.parse_input_event(rel_ev)
		Input.flush_buffered_events()
		_check(coyote_jumped,
			"Coyote jump should launch player upward (velocity.y=%.1f)" % player.velocity.y)

	# 10. REQ-02 Matrix row (Jump buffer): jump pressed shortly before landing triggers jump on landing.
	if player != null:
		player.place_at(Vector2(100, 208)) # 16 px above floor (y=224), _coyote_timer == 0
		player.velocity = Vector2(0, 140)
		Input.parse_input_event(_press_action_event("jump"))
		Input.flush_buffered_events()
		await physics_frame # buffers jump while still airborne
		var rel_ev2 := InputEventAction.new()
		rel_ev2.action = "jump"
		rel_ev2.pressed = false
		Input.parse_input_event(rel_ev2)
		Input.flush_buffered_events()
		var jumped_on_landing := false
		for _f in range(12):
			await physics_frame
			if player.velocity.y < -100.0 and player.state == player.State.JUMP:
				jumped_on_landing = true
				break
		_check(jumped_on_landing, "Jump buffer should trigger jump upon landing on floor")

	# 10b. REQ-02: Horizontal movement (move_right / move_left), facing/accessory flip_h, and short-hop jump cut.
	if player != null:
		player.place_at(Vector2(100, 224))
		for _f in range(3):
			await physics_frame
		var start_x: float = player.global_position.x
		Input.action_press("move_right")
		for _f in range(6):
			await physics_frame
		Input.action_release("move_right")
		var right_x: float = player.global_position.x
		_check(right_x > start_x + 2.0 and player.facing == 1 and not player.sprite.flip_h and not player.head_accessory.flip_h,
			"move_right should move right with facing=1 and flip_h=false")

		player.velocity = Vector2.ZERO
		Input.action_press("move_left")
		for _f in range(8):
			await physics_frame
		Input.action_release("move_left")
		_check(player.global_position.x < right_x - 2.0 and player.facing == -1 and player.sprite.flip_h and player.head_accessory.flip_h,
			"move_left should move left with facing=-1 and flip_h=true on sprite & head_accessory")

		# Short-hop jump cut: releasing jump while ascending reduces upward velocity.
		player.place_at(Vector2(100, 224))
		for _f in range(3):
			await physics_frame
		Input.parse_input_event(_press_action_event("jump"))
		Input.flush_buffered_events()
		for _f in range(4):
			await physics_frame
			if player.velocity.y < -200.0:
				break
		var pre_cut_vy: float = player.velocity.y
		var rel_hop := InputEventAction.new()
		rel_hop.action = "jump"
		rel_hop.pressed = false
		Input.parse_input_event(rel_hop)
		Input.flush_buffered_events()
		for _f in range(3):
			await physics_frame
			if player.velocity.y > pre_cut_vy * 0.75:
				break
		_check(pre_cut_vy < -200.0 and player.velocity.y > pre_cut_vy * 0.75,
			"Early jump release should cut upward velocity (pre=%.1f, post=%.1f)" % [pre_cut_vy, player.velocity.y])

	# 10c. REQ-02: Jumping upward through OneWayLedges and landing on top.
	if player != null:
		player.place_at(Vector2(304, 224)) # directly below first one-way ledge (cols 17..21, y=176)
		for _f in range(3):
			await physics_frame
		Input.parse_input_event(_press_action_event("jump"))
		Input.flush_buffered_events()
		var landed_on_ledge := false
		for _f in range(45):
			await physics_frame
			if player.is_on_floor() and player.global_position.y < 185.0 and player.global_position.y > 165.0:
				landed_on_ledge = true
				break
		var rel_ledge := InputEventAction.new()
		rel_ledge.action = "jump"
		rel_ledge.pressed = false
		Input.parse_input_event(rel_ledge)
		Input.flush_buffered_events()
		_check(landed_on_ledge,
			"Player should jump through OneWayLedges from below and land near y=176 (got y=%.1f)" % player.global_position.y)

	# 11. INV-2 Matrix row: Reserved actions (dash, reset_chime, locket_map) do nothing without error.
	if player != null:
		player.place_at(Vector2(100, 224))
		for _f in range(3):
			await physics_frame
		var pos_before: Vector2 = player.global_position
		for reserved in ["dash", "reset_chime", "locket_map"]:
			Input.action_press(reserved)
			await physics_frame
			Input.action_release(reserved)
		_check(player.global_position.distance_to(pos_before) < 0.5 and player.state == player.State.IDLE_RUN,
			"Reserved actions should do nothing in Story 1")

	# 12. RoomExit seam-5 scene, discovery, input_enabled gating, and one-shot signal check.
	var exit_scene := load("res://scenes/objects/RoomExit.tscn") as PackedScene
	_check(exit_scene != null, "Failed to load res://scenes/objects/RoomExit.tscn")
	if exit_scene != null:
		var exit_inst := exit_scene.instantiate() as Area2D
		_check(exit_inst.collision_layer == 8 and exit_inst.collision_mask == 2,
			"RoomExit should be on layer 4 (8) detecting player layer 2 (2)")
		exit_inst.target_room_path = "res://scenes/world/Room1.tscn"
		exit_inst.target_spawn_name = "start"
		room.add_child(exit_inst)
		_check(room.get_room_exits().has(exit_inst), "RoomBase.get_room_exits() should discover RoomExit child")
		var transitions: Array = []
		exit_inst.transition_requested.connect(func(p: String, s: String) -> void: transitions.append([p, s]))
		player.set_input_enabled(false)
		exit_inst._on_body_entered(player)
		_check(transitions.is_empty(), "RoomExit should not fire while player.input_enabled is false")
		player.set_input_enabled(true)
		exit_inst._on_body_entered(player)
		exit_inst._on_body_entered(player)
		_check(transitions.size() == 1 and transitions[0][0] == "res://scenes/world/Room1.tscn",
			"RoomExit should emit transition_requested exactly once when enabled")
		room.remove_child(exit_inst)
		exit_inst.free()

	world.queue_free()
	await process_frame
