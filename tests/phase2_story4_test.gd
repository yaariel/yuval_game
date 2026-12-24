extends SceneTree
## Phase 2 Story 4 headless integration + real-physics test suite: the optional Star-Ride Prism Vault.
## Covers REQ-16, REQ-16-F1, REQ-16-F2, REQ-16-F3, INV-1, INV-3, INV-4, INV-5, INV-6.
## REQ-17 / OKR-1 (the kid playtest) is human-run: this suite only checks that the results template
## exists. It never fills in or asserts playtest scores.
## Constants are read through instances (room.BUTTON_KEY), not class names: this SceneTree script
## compiles before the autoloads exist.

const C3_PATH := "res://scenes/world/Cavern3.tscn"
const C6_PATH := "res://scenes/world/Cavern6.tscn"
const P1 := Vector2(168, 336)
const FREE_TILE := Vector2(136, 336)
const TUNNEL_WEST := Vector2(152, 336)
const P2 := Vector2(296, 288)
const P3 := Vector2(440, 80)
const HALL_FLOOR_Y := 288.0
const BUTTON_POS := Vector2(328, 288)
const PIT_FOOT := Vector2(200, 496)
const PIT_FLOOR_Y := 496.0
const DOOR_POS := Vector2(232, 288)
const TREASURE_FLOOR_Y := 80.0
const CORRIDOR_FLOOR_Y := 288.0
const NIKUD_MIN := 0x0591
const NIKUD_MAX := 0x05C7

var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)


func _action_event(action: String, pressed: bool = true) -> InputEventAction:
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


func _has_hazard(node: Node) -> bool:
	if node is CollisionObject2D and ((node as CollisionObject2D).collision_layer & 16) != 0:
		return true
	if node.get_class() == "Node2D" and node.get_script() != null and String(node.get_script().resource_path).contains("/boss/"):
		return true
	for child in node.get_children():
		if _has_hazard(child):
			return true
	return false


func _has_nikud(text: String) -> bool:
	for i in range(text.length()):
		var c := text.unicode_at(i)
		if c >= NIKUD_MIN and c <= NIKUD_MAX:
			return true
	return false


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


func _release_all() -> void:
	for a in ["move_left", "move_right", "jump", "dash", "interact"]:
		Input.action_release(a)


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

	_test_static_contracts()

	gs.reset_for_tests()
	gs.intro_played = true
	gs.room2_tutorial_played = true
	gs.cavern1_tutorial_played = true
	gs.unlock_ability("unicorn_dash")
	gs.unlock_ability("pegasus_flight")

	var world_scene := load("res://scenes/world/World.tscn") as PackedScene
	_check(world_scene != null, "Failed to load World.tscn")
	if world_scene == null:
		_finish()
		return
	var world = world_scene.instantiate()
	world.show_title_on_ready = false
	world.initial_room_path = C3_PATH
	world.initial_spawn_name = "from_cavern_2"
	root.add_child(world)
	await process_frame
	await process_frame
	await physics_frame
	var player = world.player

	await _test_cavern3_vault_arch(world, player, gs)
	await _test_vault_layout(world, player)
	await _test_plugged_lip(world, player)
	await _test_pit_tutorial(world, player)
	await _test_pit_dead_end(world, player)
	await _test_mirror_opens_door(world, player, gs)
	await _test_airlock(world, player, gs)
	await _test_revisit(world, player, gs)
	await _test_reward_equips(world, player, gs)

	_release_all()
	world.queue_free()
	await process_frame
	_finish()


# --- Static contracts: strings, credits, map node, layers, catalog, playtest template -------------

func _test_static_contracts() -> void:
	# INV-3: every new player-facing string is a vocalized-Hebrew CSV key.
	for k: String in ["MAP_ROOM_CAVERN_6", "VAULT_ENTER_PROMPT", "VAULT_RETURN_PROMPT", "VAULT_SIGN_OPTIONAL",
			"OUTFIT_TRAIL_PRISM", "CHEST_TRAIL_PRISM_FOUND", "CLUE_MENU_HINT", "CAVERN6_BANNER"]:
		var text: String = Loc.tr_safe(k)
		_check(not text.is_empty() and text != k, "INV-3: Missing Hebrew translation for key '%s'" % k)
		_check(_has_nikud(text), "INV-3: '%s' must carry nikud (got '%s')" % [k, text])
	# Never: no riddle text explaining Star-Ride on the vault sign.
	var sign_text: String = Loc.tr_safe("VAULT_SIGN_OPTIONAL")
	_check(not sign_text.contains("(ר)") and not sign_text.contains("רְכִיבַת"),
		"REQ-16: VAULT_SIGN_OPTIONAL must not explain Star-Ride or the ר key")
	_check(sign_text.contains("רְשׁוּת"), "REQ-16-F3: VAULT_SIGN_OPTIONAL must say the trial is optional (רְשׁוּת)")

	# REQ-36, REQ-36-F1: the clue lines say the player reminds the speaker of a woman / a man once seen.
	var unicorn_line: String = Loc.tr_safe("UNICORN_CLUE_1")
	var pegasus_line: String = Loc.tr_safe("PEGASUS_CLUE_1")
	_check(unicorn_line.begins_with("אַתְּ מַזְכִּירָה לִי אִשָּׁה שֶׁרָאִיתִי פַּעַם") and unicorn_line.contains("שַׁרְשֶׁרֶת חַמָּנִיָּה"),
		"REQ-36: UNICORN_CLUE_1 must say you remind her of a woman in a sunflower necklace (got '%s')" % unicorn_line)
	_check(pegasus_line.begins_with("אַתְּ מַזְכִּירָה לִי אִישׁ שֶׁרָאִיתִי פַּעַם") and pegasus_line.contains("כּוֹבַע קַשׁ"),
		"REQ-36-F1: PEGASUS_CLUE_1 must say you remind him of a man in a straw hat (got '%s')" % pegasus_line)
	# REQ-35 Never: Room 6's banner is unchanged.
	_check(Loc.tr_safe("ROOM6_BANNER") == "הֵיכַל הַכּוֹכָבִים (ר מַחֲזִיר קֻבִּיּוֹת)", "Room 6's banner must stay unchanged")

	# INV-5: new visuals are listed in CREDITS.md.
	var credits := FileAccess.get_file_as_string("res://CREDITS.md")
	for row: String in ["| Vault arch |", "| `PitLip` |", "| `PrismChest` |", "| Rainbow Prism Trail |"]:
		_check(credits.contains(row), "INV-5: CREDITS.md must list %s" % row)

	# Map node and link (REQ-16-F3); Cavern 6 stays off the main path (Never: not required).
	var graph = load("res://scripts/world/RoomGraph.gd")
	var c6: Dictionary = graph.get_room("cavern_6")
	_check(c6.get("biome", "") == "caverns" and c6.get("title_key", "") == "MAP_ROOM_CAVERN_6"
		and c6.get("map_pos", Vector2.ZERO) == Vector2(7, 2) and c6.get("connections", []) == ["cavern_3"]
		and c6.get("scene_path", "") == C6_PATH,
		"REQ-16-F3: RoomGraph must define cavern_6 (caverns, MAP_ROOM_CAVERN_6, (7,2), [cavern_3]), got %s" % str(c6))
	_check(graph.get_room("cavern_3").get("connections", []).has("cavern_6") and graph.get_all_room_ids().has("cavern_6"),
		"REQ-16-F3: cavern_3 must link to cavern_6 and ROOM_ORDER must include it")
	_check(not graph.get_room("cavern_4").get("connections", []).has("cavern_6")
		and graph.get_room("cavern_3").get("connections", []).has("cavern_4"),
		"REQ-16-F3: Cavern 4 stays reached from Cavern 3 directly, never through Cavern 6")

	# Layer 9 block_stop; StarBlock mask 101 | 256; Lily mask unchanged.
	_check(String(ProjectSettings.get_setting("layer_names/2d_physics/layer_9", "")) == "block_stop",
		"project.godot must name 2d_physics/layer_9 = 'block_stop'")
	var block_scene := load("res://scenes/objects/StarBlock.tscn") as PackedScene
	var block = block_scene.instantiate()
	_check(block.collision_layer == 4 and block.collision_mask == 357,
		"StarBlock collision layer/mask must be 4/357 (got %d/%d)" % [block.collision_layer, block.collision_mask])
	block.free()

	# Reward catalog entry.
	var catalog = load("res://scripts/player/OutfitCatalog.gd")
	var prism: Dictionary = catalog.get_item("trail_prism")
	_check(prism.get("slot", "") == "trail_id" and bool(prism.get("trail", {}).get("rainbow", false)),
		"REQ-16-F3: OutfitCatalog must define trail_prism as a rainbow trail_id item")

	# REQ-17 / OKR-1: the HITL template exists with all 5 items. Scores are left to the human.
	var results_path := "res://_bmad-output/epic-crystal-caverns/phase2-playtest-results.md"
	var results := FileAccess.get_file_as_string(results_path)
	_check(not results.is_empty(), "REQ-17: %s must exist" % results_path)
	for n in range(1, 6):
		_check(results.contains("| %d |" % n), "REQ-17: playtest template must list checklist item %d" % n)
	_check(results.contains("REQ-20") and results.contains("OKR-1"),
		"REQ-17: playtest template must carry item 1's REQ-20 decision and the OKR-1 band")


# --- REQ-16-F3: Cavern 3 vault arch -------------------------------------------------------------

func _enter_room(world, path: String, spawn: String) -> void:
	world._transition_cooldown = 0.0
	world.load_room(path, spawn)
	await process_frame
	await process_frame
	await _step_physics(4)


func _close_modals(world) -> void:
	if world.dialogue_box.is_open():
		world.dialogue_box.close()
	if world.pause_menu.is_open():
		world.pause_menu.close()
	await process_frame
	await process_frame
	await physics_frame


## Presses `interact` through the room's own input handler and waits for the transition.
func _press_room_interact(world, room) -> void:
	world._transition_cooldown = 0.0
	room._unhandled_input(_action_event("interact"))
	await process_frame
	await process_frame
	await _step_physics(4)


func _test_cavern3_vault_arch(world, player, gs) -> void:
	var c3 = world.current_room
	_check(c3.room_id == "cavern_3", "Expected initial cavern_3")
	var arch = c3.get_node_or_null("VaultArch")
	_check(arch != null and arch.position == Vector2(568, 224), "REQ-16-F3: Cavern3 must have VaultArch at (568,224)")
	_check(c3.get_spawn_position("from_cavern_6") == Vector2(568, 224), "REQ-16-F3: Cavern3 must have spawn from_cavern_6 at (568,224)")
	# Main path untouched.
	_check(c3.get_node("SunDoorC3").position == Vector2(536, 224) and c3.get_node("StarBlock1").position == Vector2(248, 160)
		and c3.get_node("ExitToCavern4").target_room_path == "res://scenes/world/Cavern4.tscn",
		"REQ-16-F3: Cavern3 puzzle nodes and ExitToCavern4 must stay unchanged")
	_check(arch != null and arch.position.x > c3.get_node("SunDoorC3").position.x, "REQ-16-F3: VaultArch must sit east of SunDoorC3")

	# Before Cavern 3 is solved the arch does nothing, even if Lily stands in it.
	_check(not gs.is_moon_button_locked(c3.SOLVED_BUTTON_KEY), "Cavern 3 must start unsolved")
	player.place_at(Vector2(568, 224))
	await _step_physics(3)
	await process_frame
	_check(not c3.get_node("VaultArch/PromptRoot").visible, "REQ-16-F3: Vault prompt must stay hidden before Cavern 3 is solved")
	await _press_room_interact(world, c3)
	_check(world.current_room == c3 and not c3.use_vault_arch(),
		"REQ-16-F3: The vault arch must refuse entry before Cavern 3 is solved")

	# Solved: prompt shows, ק loads Cavern 6 at from_cavern_3 and the map shows cavern_6.
	gs.lock_moon_button(c3.SOLVED_BUTTON_KEY)
	await _enter_room(world, C3_PATH, "from_cavern_6")
	c3 = world.current_room
	await process_frame
	_check(c3.get_node("VaultArch/PromptRoot").visible and c3.get_node("VaultArch/OptionalBadgeRoot").visible,
		"REQ-16-F3: Vault prompt and optional badge must show once Cavern 3 is solved")
	var prompt_label: Label = c3.get_node("VaultArch/PromptRoot/PromptPanel/PromptLabel")
	var badge_label: Label = c3.get_node("VaultArch/OptionalBadgeRoot/OptionalBadgePanel/OptionalBadgeLabel")
	_check(prompt_label.text == Loc.tr_safe("VAULT_ENTER_PROMPT") and badge_label.text == Loc.tr_safe("SHRINE_OPTIONAL_BADGE"),
		"REQ-16-F3: Vault arch must use VAULT_ENTER_PROMPT and SHRINE_OPTIONAL_BADGE")
	var bounds := Rect2(c3.camera_bounds)
	for path in ["VaultArch/PromptRoot", "VaultArch/OptionalBadgeRoot"]:
		var ctl: Control = c3.get_node(path)
		_check(bounds.encloses(Rect2(ctl.global_position, ctl.size)), "Cavern3 %s must stay inside camera_bounds" % path)
	await _press_room_interact(world, c3)
	_check(world.current_room != null and world.current_room.room_id == "cavern_6" and gs.current_spawn_name == "from_cavern_3",
		"REQ-16-F3: ק at the solved vault arch must load cavern_6 at from_cavern_3")
	_check(player.global_position.distance_to(Vector2(56, 288)) < 2.0, "REQ-16-F3: Lily must arrive at (56,288) (got %s)" % str(player.global_position))
	world.open_pause_menu()
	await process_frame
	_check(world.pause_menu.get_displayed_map_rooms().has("cavern_6"), "REQ-16-F3: The pause map must show cavern_6")
	await _close_modals(world)

	# The entry sign says (vocalized) that the trial is optional.
	var c6 = world.current_room
	player.place_at(Vector2(88, 288))
	await _step_physics(2)
	await process_frame
	c6.get_node("VaultSign")._unhandled_input(_action_event("interact"))
	await process_frame
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("VAULT_SIGN_OPTIONAL"),
		"REQ-16-F3: The vault sign must show VAULT_SIGN_OPTIONAL")
	await _close_modals(world)


# --- Layout: grid, gates, headroom, return arches, combat-free -----------------------------------

func _ceiling_above(room, point: Vector2) -> float:
	var space: PhysicsDirectSpaceState2D = room.get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(point, point + Vector2(0, -400), 1)
	var hit := space.intersect_ray(q)
	return float(hit["position"].y) if not hit.is_empty() else -INF


func _test_vault_layout(world, player) -> void:
	var c6 = world.current_room
	_check(c6.room_id == "cavern_6" and c6.camera_bounds == Rect2i(0, 0, 480, 528),
		"Cavern6 must be room cavern_6 with camera_bounds Rect2i(0,0,480,528)")
	_check(not _has_rigid_body(c6), "INV-4: Cavern6 must contain zero RigidBody2D")
	_check(not _has_hazard(c6), "INV-1: Cavern6 must contain no hazards")
	_check(world.room_hud.get_banner_key() == "CAVERN6_BANNER" and world.room_hud.is_banner_visible()
		and world.room_hud.get_banner_text() == Loc.tr_safe("CAVERN6_BANNER") and _has_nikud(Loc.tr_safe("CAVERN6_BANNER")),
		"REQ-35: Cavern6 must show CAVERN6_BANNER in RoomHud")
	var tiles: TileMapLayer = c6.solid_tiles
	# The pit is a 1-tile shaft (col 12, rows 19-30) all the way down, between solid walls except
	# Mirror M's niche (col 13, row 29) and the cells under it down to the sensor (col 13, rows 30-31).
	var shaft_ok := true
	for row in range(19, 31):
		if tiles.get_cell_source_id(Vector2i(12, row)) != -1:
			shaft_ok = false
		if row >= 21 and tiles.get_cell_source_id(Vector2i(11, row)) == -1:
			shaft_ok = false
		if row < 29 and tiles.get_cell_source_id(Vector2i(13, row)) == -1:
			shaft_ok = false
	for cell in [Vector2i(12, 31), Vector2i(13, 32), Vector2i(13, 28), Vector2i(14, 28), Vector2i(15, 28),
			Vector2i(14, 30), Vector2i(16, 29), Vector2i(11, 18), Vector2i(12, 18)]:
		if tiles.get_cell_source_id(cell) == -1:
			shaft_ok = false
	_check(shaft_ok, "Design: The pit must be a sealed 1-tile shaft (col 12, rows 19-30) with only the mirror niche and sensor cells")
	var pit_floor_row := 19
	while pit_floor_row < 33 and tiles.get_cell_source_id(Vector2i(12, pit_floor_row)) == -1:
		pit_floor_row += 1
	_check(pit_floor_row * 16 - P1.y == 160, "AD-11: The pit must be 160px deep below the block level (first solid row %d)" % pit_floor_row)
	# The tunnel runs one tile on each side of P1 under a full ceiling tile (24px under the lips).
	_check(tiles.get_cell_source_id(Vector2i(11, 20)) == -1 and tiles.get_cell_source_id(Vector2i(11, 21)) != -1
		and tiles.get_cell_source_id(Vector2i(9, 20)) == -1 and tiles.get_cell_source_id(Vector2i(9, 21)) != -1
		and tiles.get_cell_source_id(Vector2i(9, 18)) != -1 and tiles.get_cell_source_id(Vector2i(11, 18)) != -1,
		"Design: The tunnel must run one floored, ceilinged tile on each side of P1")
	_check(c6.get_node("TunnelLip").position == Vector2(152, 308) and c6.get_node("PitLip").position == Vector2(192, 308),
		"Design: TunnelLip and PitLip keep the tunnel 24px tall on both sides of P1")
	# The hole (col 8) at the tunnel's west end is its only free tile, walled in at col 7.
	_check(tiles.get_cell_source_id(Vector2i(8, 20)) == -1 and tiles.get_cell_source_id(Vector2i(7, 20)) != -1
		and tiles.get_cell_source_id(Vector2i(7, 19)) != -1 and tiles.get_cell_source_id(Vector2i(8, 21)) != -1,
		"Design: The hole (col 8) is the tunnel's only free tile, walled in at col 7")
	_check(c6.one_way_ledges.get_cell_source_id(Vector2i(10, 18)) != -1 and c6.one_way_ledges.get_used_cells().size() == 1,
		"Design: One one-way ledge caps the gap above P1 (col 10, row 18)")
	# Mirror M two tiles above the pit floor (Lily's height on the block), light behind it, sensor below.
	_check(c6.get_node("MirrorM").position == Vector2(216, 472) and c6.get_node("PrismEmitter").position == Vector2(248, 472)
		and c6.get_node("PrismEmitter").direction == Vector2i(-1, 0) and c6.get_node("PrismCrystal").position == Vector2(216, 504),
		"Design: Mirror M at Lily's height (216,472), emitter one tile behind it shining west, sensor one tile under it (216,504)")
	# Gates: the corridor door starts closed; Mirror M starts at `\` (light up into the wall).
	var door = c6.get_node("SunDoor")
	_check(door.position == DOOR_POS and door.is_solid_blocking(), "Cavern6 SunDoor must start closed at %s" % str(DOOR_POS))
	await _step_physics(2)
	var beam: PackedVector2Array = c6.get_node("PrismEmitter").beam_points
	_check(c6.get_node("MirrorM").angle_state == 1 and not c6.get_node("PrismCrystal").is_lit
		and beam.size() >= 3 and beam[beam.size() - 1].y < 472.0,
		"Mirror M must start at `\\`, sending the light up, with the sensor dark (beam=%s)" % str(beam))
	# Airlock on the entrance level: hall floor = corridor floor; hatch A and inner door B start closed.
	_check(HALL_FLOOR_Y == DOOR_POS.y and tiles.get_cell_source_id(Vector2i(15, 18)) != -1
		and tiles.get_cell_source_id(Vector2i(15, 17)) == -1, "Design: The airlock hall floor is level with the corridor (y=288)")
	_check(c6.get_node("SunDoorA").position == Vector2(440, 128) and c6.get_node("SunDoorB").position == Vector2(392, 80)
		and c6.get_node("SunDoorA").is_solid_blocking() and c6.get_node("SunDoorB").is_solid_blocking(),
		"Cavern6 airlock doors must start closed at A (440,128) and B (392,80)")
	_check(c6.get_node("MirrorM2").angle_state == 1 and c6.BUTTON_KEY == "cavern_6:airlock_moon"
		and c6.get_node("MoonButton").button_key == c6.BUTTON_KEY and c6.get_node("MoonButton").position == BUTTON_POS
		and c6.get_node("StarBlock2").home_position == P2 and c6.get_node("ResetPedestal2").position == P2,
		"Mirror M2 must start at `\\`; Block 2 starts on its own pedestal; the button uses cavern_6:airlock_moon")
	# Chute 3 below door A is a 1-tile column 160px deep; the sealed chamber and treasure room are closed.
	var chute_ok := true
	for row in range(8, 12):
		if tiles.get_cell_source_id(Vector2i(27, row)) != -1 or tiles.get_cell_source_id(Vector2i(26, row)) == -1 \
				or tiles.get_cell_source_id(Vector2i(28, row)) == -1:
			chute_ok = false
	_check(chute_ok and HALL_FLOOR_Y - 128.0 >= 160.0, "INV-6: Chute 3 must be a 1-tile column >= 160px deep below door A")
	var sealed_ok := true
	for col in range(20, 29):
		if col != 27 and tiles.get_cell_source_id(Vector2i(col, 5)) == -1:
			sealed_ok = false
		if tiles.get_cell_source_id(Vector2i(col, 0)) == -1:
			sealed_ok = false
	for cell in [Vector2i(19, 2), Vector2i(19, 3), Vector2i(19, 4), Vector2i(24, 1), Vector2i(24, 5), Vector2i(24, 6),
			Vector2i(29, 3), Vector2i(26, 6), Vector2i(28, 6)]:
		if tiles.get_cell_source_id(cell) == -1:
			sealed_ok = false
	_check(sealed_ok, "INV-6: Sealed chamber + treasure room must have solid floor row 5, ceiling row 0 and walls")
	for block_name in ["StarBlock1", "StarBlock2", "StarBlock3"]:
		_check(not c6.get_node(block_name).show_prompt, "Design: %s hides its prompt in the vault" % block_name)
	_check(not c6.get_node("MirrorM2").show_prompt, "Design: Mirror M2 hides its prompt in the vault")
	# P1 has >= 48px headroom above the block's top.
	var ceiling := _ceiling_above(c6, P1 + Vector2(0, -17))
	_check((P1.y - 16.0) - ceiling >= 48.0, "P1 must have >= 48px headroom (ceiling y=%.1f)" % ceiling)
	# Two return arches whose prompts stay on screen, both above the pit.
	var bounds := Rect2(c6.camera_bounds)
	for arch_name in ["EntryArch", "TreasureArch"]:
		var arch = c6.get_node_or_null(arch_name)
		_check(arch != null, "Cavern6 must have %s" % arch_name)
		if arch != null:
			var ctl: Control = arch.get_node("PromptRoot")
			_check(bounds.encloses(Rect2(ctl.global_position, ctl.size)), "Cavern6 %s prompt must stay inside camera_bounds" % arch_name)
			_check((arch.get_node("PromptRoot/PromptPanel/PromptLabel") as Label).text == Loc.tr_safe("VAULT_RETURN_PROMPT"),
				"Cavern6 %s must use VAULT_RETURN_PROMPT" % arch_name)
	_check(c6.get_node("EntryArch").position == Vector2(40, 288) and c6.get_node("TreasureArch").position == Vector2(336, 80)
		and c6.get_node_or_null("LowerArch") == null,
		"Cavern6 return arches must sit at (40,288) and (336,80), with no lower arch")
	# No push/pull or mirror prompts in the vault.
	_check(not c6.get_node("StarBlock1").show_prompt and not c6.get_node("MirrorM").show_prompt,
		"Design: The vault hides the block and mirror prompts")


# --- Movement helpers ---------------------------------------------------------------------------

## Full flight attempt from `stand`: jump, air-dash at the peak, Double Jump, then Glide held until
## Lily lands. Returns the extremes Lily reached.
func _flight_attempt(world, player, stand: Vector2, move_dir: int) -> Dictionary:
	player.place_at(stand)
	await _step_physics(4)
	var on_start: bool = player.is_on_floor() and absf(player.global_position.y - stand.y) < 2.0
	var start_room = world.current_room
	var move_action := "move_right" if move_dir > 0 else "move_left"
	if move_dir != 0:
		Input.action_press(move_action)
	Input.action_press("jump")
	var out := {"on_start": on_start, "min_y": player.global_position.y, "max_y": player.global_position.y,
		"max_x": player.global_position.x, "min_x": player.global_position.x}
	for i in range(150):
		await physics_frame
		if world.current_room != start_room:
			break
		var pos: Vector2 = player.global_position
		out["min_y"] = minf(out["min_y"], pos.y)
		out["max_y"] = maxf(out["max_y"], pos.y)
		out["max_x"] = maxf(out["max_x"], pos.x)
		out["min_x"] = minf(out["min_x"], pos.x)
		if i == 14:
			Input.action_release("jump")
		elif i == 16:
			Input.action_press("dash")
		elif i == 18:
			Input.action_release("dash")
		elif i == 30:
			Input.action_press("jump")
		if i > 40 and player.is_on_floor():
			break
	_release_all()
	await _step_physics(4)
	out["end"] = player.global_position
	return out


func _walk(player, action: String, frames: int, stop: Callable = Callable()) -> void:
	Input.action_press(action)
	for _i in range(frames):
		await physics_frame
		if stop.is_valid() and stop.call():
			break
	Input.action_release(action)
	await _step_physics(6)


## Pushes Block 1 from P1 into the pit and lets Lily drop onto it at the pit foot.
func _push_block1_into_pit(c6, player) -> bool:
	var block = c6.get_node("StarBlock1")
	player.place_at(TUNNEL_WEST)
	player.facing = 1
	await _step_physics(3)
	Input.action_press("interact")
	Input.action_press("move_right")
	for _i in range(120):
		await physics_frame
		if block.global_position.y > P1.y + 8.0:
			break
	Input.action_release("interact")
	# Step into the open mouth, then let go so Lily drops straight down the shaft after the block.
	for _i in range(60):
		await physics_frame
		if player.global_position.x > PIT_FOOT.x - 2.0:
			break
	Input.action_release("move_right")
	for _i in range(200):
		await physics_frame
		if player.is_on_floor() and player.global_position.y > 300.0 and block.is_on_floor():
			break
	await _step_physics(6)
	return block.global_position.distance_to(PIT_FOOT) < 1.5


func _grounded_reset(room) -> void:
	room._unhandled_input(_action_event("reset_chime"))
	await _step_physics(4)


## Unicorn-Dashes east from on top of Block 1 at the pit foot into Mirror M.
func _dash_mirror(c6, player) -> void:
	player.place_at(PIT_FOOT + Vector2(0, -16))
	player.facing = 1
	await _step_physics(4)
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	await _step_physics(18)


# --- REQ-16-F1: plugged lip ---------------------------------------------------------------------

func _test_plugged_lip(world, player) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	_check(block.global_position.distance_to(P1) < 0.5 and block.home_position == P1, "Block 1 must start on P1 %s" % str(P1))
	_check(block.collision_mask == 357, "Cavern6 Block 1 must collide with block_stop (mask 357)")
	_check(c6.get_node("PitLip").collision_layer == 1 and c6.get_node_or_null("BlockStop1") == null,
		"PitLip must be world (1); no hidden block stop")
	var limit := 176.0 - 5.0 + 0.2 # Lily's right edge never passes Block 1's east face / the mouth.
	var door_limit := DOOR_POS.x - 8.0 - 5.0 + 0.2 # ...or the closed SunDoor's west face.

	# Walk east from the spawn: Lily drops down the hole and walks the tunnel up to Block 1.
	player.place_at(Vector2(56, 288))
	await _step_physics(3)
	await _walk(player, "move_right", 90)
	_check(player.global_position.x <= 160.0 - 5.0 + 0.2 and absf(player.global_position.y - P1.y) < 1.0
		and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: Walking east must drop Lily down the hole and stop her at Block 1 in the tunnel (pos=%s)" % str(player.global_position))
	# Jump / air-dash / double jump / glide east from the corridor and from the free tile.
	for stand in [Vector2(120, 288), FREE_TILE]:
		var res := await _flight_attempt(world, player, stand, 1)
		_check(res["on_start"], "REQ-16-F1: Lily must start grounded at %s" % str(stand))
		_check(float(res["max_x"]) <= door_limit and float(res["max_y"]) <= P1.y + 0.5,
			"REQ-16-F1: Flight east from %s must never drop into the pit or pass the closed door (max_x=%.1f, max_y=%.1f)" % [str(stand), res["max_x"], res["max_y"]])
		_check(block.global_position.distance_to(P1) < 0.5, "REQ-16-F1: Block 1 must stay on P1 after flight from %s" % str(stand))
	# Grounded Unicorn Dash east into Block 1.
	player.place_at(TUNNEL_WEST)
	player.facing = 1
	await _step_physics(3)
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	await _step_physics(20)
	_check(player.global_position.x < 160.0 and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: A grounded dash east must stop at Block 1 (x=%.1f)" % player.global_position.x)
	# Walk east on top of Block 1: the lip stops her head.
	player.place_at(P1 + Vector2(-2, -16))
	await _step_physics(3)
	await _walk(player, "move_right", 40)
	_check(player.global_position.x <= limit and player.global_position.y <= P1.y - 15.5,
		"REQ-16-F1: Walking east on Block 1 must be stopped by PitLip (pos=%s)" % str(player.global_position))
	# From the corridor, the one-way ledge over the gap holds Lily up: she cannot drop onto the block.
	player.place_at(Vector2(168, CORRIDOR_FLOOR_Y))
	await _step_physics(10)
	_check(player.is_on_floor() and absf(player.global_position.y - CORRIDOR_FLOOR_Y) < 1.0,
		"Design: The one-way ledge over P1 must hold Lily at the corridor floor (pos=%s)" % str(player.global_position))

	# Pull Block 1 west: the hole is the only free tile behind it, so it moves back at most one tile.
	player.place_at(TUNNEL_WEST)
	player.facing = 1
	await _step_physics(3)
	Input.action_press("interact")
	await _step_physics(3)
	_check(player.state == player.State.PUSH_PULL, "REQ-16-F1: Lily must grab Block 1 from the tunnel")
	var grip_gap: float = block.global_position.x - player.global_position.x
	Input.action_press("move_left")
	await _step_physics(45)
	_check(block.global_position.x >= P1.x - 22.5 and absf(block.global_position.y - P1.y) < 0.5,
		"REQ-16-F1: Pulling west must move Block 1 back at most one tile (got %s)" % str(block.global_position))
	# Kept pulling against the wall, the block must not creep toward Lily (playtest: it closed the gap
	# to exactly her width and wedged her above the hole floor).
	await _step_physics(240)
	_check(block.global_position.x - player.global_position.x >= grip_gap - 0.2,
		"INV-4: A long pull against the wall must not drag the block into Lily (gap %.2f -> %.2f)" % [grip_gap, block.global_position.x - player.global_position.x])
	_release_all()
	await _step_physics(4)
	# Every x where Lily (10px wide) fits between the wall (x=128) and the block's west face.
	var free_right: float = block.global_position.x - 8.0 - 5.0 - 0.2
	for drop_x in [133.2, (133.2 + free_right) * 0.5, free_right]:
		player.place_at(Vector2(drop_x, CORRIDOR_FLOOR_Y + 12.0))
		await _step_physics(40)
		_check(player.is_on_floor() and absf(player.global_position.y - P1.y) < 1.0,
			"INV-4: Dropping into the hole beside the pulled-back block must reach the hole floor (x=%.1f, pos=%s)" % [drop_x, str(player.global_position)])
	# Even if a block does pin Lily in the air, ר still works: it sends the block home and frees her.
	block.global_position.x = 146.07
	player.place_at(Vector2(133.5, CORRIDOR_FLOOR_Y + 12.0))
	await _step_physics(40)
	await _grounded_reset(c6)
	await _step_physics(30)
	# Perched on the block's corner she rides it home; otherwise the block goes home and she drops.
	var freed: bool = player.is_on_floor() and (absf(player.global_position.y - P1.y) < 1.0
		or player.global_position.distance_to(P1 + Vector2(0, -16)) < 1.0)
	_check(block.global_position.distance_to(P1) < 0.5 and freed,
		"INV-4: ר must free Lily pinned between the block and the wall (lily=%s, block=%s)" % [str(player.global_position), str(block.global_position)])
	# Pinned motionless in mid-air (held in place every frame), Lily counts as wedged and ר is accepted.
	block.global_position.x = 146.0
	var pin := Vector2(100, CORRIDOR_FLOOR_Y - 40.0)
	for _i in range(24):
		player.global_position = pin
		player.velocity = Vector2.ZERO
		await physics_frame
	var accepted := [false]
	var on_reset := func(_n: int) -> void: accepted[0] = true
	c6.reset_chime_triggered.connect(on_reset)
	_check(not player.is_on_floor() and player.is_wedged(), "INV-4: Lily held motionless in mid-air must count as wedged")
	c6._unhandled_input(_action_event("reset_chime"))
	c6.reset_chime_triggered.disconnect(on_reset)
	_check(accepted[0] and block.global_position.distance_to(P1) < 0.5, "INV-4: ר must work while Lily is wedged in the air")
	await _step_physics(30)
	_check(not player.is_wedged(), "INV-4: Lily must stop counting as wedged once she moves or lands")
	player.place_at(TUNNEL_WEST)
	player.facing = 1
	await _step_physics(3)
	Input.action_press("interact")
	Input.action_press("move_left")
	await _step_physics(45)
	_release_all()
	await _step_physics(4)
	# Pulled back, the block still bars the way: flight from the hole never reaches the pit or the door.
	var pulled_res := await _flight_attempt(world, player, FREE_TILE, 1)
	_check(float(pulled_res["max_x"]) <= door_limit and float(pulled_res["max_y"]) <= P1.y + 0.5,
		"REQ-16-F1: With Block 1 pulled back Lily still cannot skip it (max_x=%.1f, max_y=%.1f)" % [pulled_res["max_x"], pulled_res["max_y"]])
	# Off the block, ר sends it home as in every room.
	await _grounded_reset(c6)
	_check(block.global_position.distance_to(P1) < 0.5, "Grounded ר must send Block 1 back to P1 (got %s)" % str(block.global_position))


# --- REQ-16-F1: pit tutorial --------------------------------------------------------------------

func _test_pit_tutorial(world, player) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "REQ-16-F1: Pushing Block 1 east must drop it to the pit foot %s (got %s)" % [str(PIT_FOOT), str(block.global_position)])
	_check(player.is_on_floor() and absf(player.global_position.y - (PIT_FLOOR_Y - 16.0)) < 1.5 and player.get_standing_star_block() == block,
		"REQ-16-F1: Lily must drop onto Block 1 at the pit foot (pos=%s)" % str(player.global_position))

	# Double Jump + Glide + Air-Dash from the block top never climbs back up the shaft.
	var stand: Vector2 = player.global_position
	var res := await _flight_attempt(world, player, stand, 0)
	_check(float(res["min_y"]) > P1.y + 8.0,
		"REQ-16-F1: Flight from the pit foot must not climb back to the mouth (min_y=%.1f)" % res["min_y"])

	# Mid-air ר does nothing.
	player.place_at(stand)
	await _step_physics(4)
	Input.action_press("jump")
	await _step_physics(8)
	_check(not player.is_on_floor(), "Lily must be airborne for the mid-air ר check")
	await _grounded_reset(c6)
	_check(block.global_position.distance_to(PIT_FOOT) < 1.5 and player.global_position.y > P1.y + 40.0,
		"REQ-16-F1: Mid-air ר must not recall Block 1 or Star-Ride Lily (block=%s, lily=%s)" % [str(block.global_position), str(player.global_position)])
	Input.action_release("jump")
	for _i in range(60):
		await physics_frame
		if player.is_on_floor():
			break
	await _step_physics(4)

	# Grounded ר on the block Star-Rides Lily and Block 1 back to P1; the mouth is plugged again.
	player.place_at(stand)
	await _step_physics(4)
	_check(player.get_standing_star_block() == block, "Lily must stand on Block 1 before the grounded ר")
	await _grounded_reset(c6)
	await _step_physics(6)
	_check(block.global_position.distance_to(P1) < 0.5 and player.global_position.distance_to(P1 + Vector2(0, -16)) < 1.0
		and player.is_on_floor(),
		"REQ-16-F1: Grounded ר must Star-Ride Lily onto Block 1 at P1 (block=%s, lily=%s)" % [str(block.global_position), str(player.global_position)])
	var headroom: float = (P1.y - 16.0) - _ceiling_above(c6, P1 + Vector2(0, -17))
	_check(headroom >= 48.0, "REQ-16-F1: P1 must have >= 48px headroom after the Star-Ride (got %.1f)" % headroom)
	# She jumps up through the one-way ledge to the corridor.
	Input.action_press("jump")
	await _step_physics(12)
	Input.action_release("jump")
	for _i in range(60):
		await physics_frame
		if player.is_on_floor():
			break
	await _step_physics(4)
	_check(player.is_on_floor() and absf(player.global_position.y - CORRIDOR_FLOOR_Y) < 1.0,
		"Design: From Block 1 Lily must jump up through the one-way ledge to the corridor (pos=%s)" % str(player.global_position))
	player.place_at(P1 + Vector2(0, -16))
	await _step_physics(4)
	await _walk(player, "move_right", 40)
	_check(player.global_position.x <= 171.2 and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: After the Star-Ride the mouth must be plugged again (x=%.1f)" % player.global_position.x)


# --- Design: the pit is a dead end; ר works there only as a Star-Ride ----------------------------

func _test_pit_dead_end(world, player) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "Dead-end setup: Block 1 must drop to the pit foot again")
	_check(c6.get_usable_arch() == null, "Design: The pit has no usable arch")
	# Lily cannot step off the block: walking either way leaves her on it, beside the mirror.
	for action in ["move_left", "move_right"]:
		await _walk(player, action, 40)
		_check(player.is_on_floor() and player.get_standing_star_block() == block and absf(player.global_position.x - PIT_FOOT.x) < 4.0,
			"Design: Walking %s in the pit must leave Lily on the block (pos=%s)" % [action, str(player.global_position)])
	# Flight from the block never leaves the pit.
	var res := await _flight_attempt(world, player, PIT_FOOT + Vector2(0, -16), 0)
	_check(float(res["min_y"]) > P1.y + 8.0 and player.get_standing_star_block() == block,
		"Design: Flight from the block must stay in the pit (min_y=%.1f)" % res["min_y"])
	# ר rides her out.
	await _grounded_reset(c6)
	await _step_physics(6)
	_check(block.global_position.distance_to(P1) < 0.5 and player.global_position.distance_to(P1 + Vector2(0, -16)) < 1.0,
		"Design: ר on the block must Star-Ride Lily out of the pit (lily=%s)" % str(player.global_position))


# --- REQ-16 / REQ-16-F2: the mirror in the pit opens the door by the entrance ---------------------

func _test_mirror_opens_door(world, player, gs) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	var mirror = c6.get_node("MirrorM")
	var crystal = c6.get_node("PrismCrystal")
	var door = c6.get_node("SunDoor")
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "REQ-16 setup: Block 1 must reach the pit foot")
	_check(not crystal.is_lit and door.is_solid_blocking(), "REQ-16: Before the dash the crystal is dark and the door closed")
	await _dash_mirror(c6, player)
	await _step_physics(30)
	_check(mirror.angle_state == 0 and crystal.is_lit and door.is_open,
		"REQ-16-F2: Dashing into Mirror M must flip it to `/`, send the light down into the sensor and open the door (angle=%d lit=%s)" % [mirror.angle_state, crystal.is_lit])
	# Ride the block back up; the door stays open.
	_check(player.get_standing_star_block() == block, "Lily must stand on Block 1 before the ride out")
	await _grounded_reset(c6)
	await _step_physics(10)
	_check(player.global_position.distance_to(P1 + Vector2(0, -16)) < 1.0 and player.is_on_floor() and door.is_open,
		"REQ-16: Grounded ר must ride Lily onto P1 with the door still open (lily=%s)" % str(player.global_position))
	# Jump up through the one-way ledge, walk east through the open door and drop into the lower hall.
	Input.action_press("move_right")
	Input.action_press("jump")
	for i in range(360):
		await physics_frame
		if i == 12:
			Input.action_release("jump")
		if player.is_on_floor() and player.global_position.x > DOOR_POS.x + 24.0:
			break
	_release_all()
	await _step_physics(6)
	_check(player.is_on_floor() and absf(player.global_position.y - HALL_FLOOR_Y) < 1.0 and player.global_position.x > DOOR_POS.x + 8.0,
		"REQ-16: Lily must climb out through the ledge and walk through the open door into the hall on the same level (pos=%s)" % str(player.global_position))


# --- REQ-16 / REQ-16-F2 / INV-6: the two-block airlock ---------------------------------------------

## Unicorn-Dashes into Mirror M2 from the given side (-1: from the west, moving right; 1: from the east).
func _dash_mirror2(c6, player, from_side: int) -> void:
	var mirror = c6.get_node("MirrorM2")
	player.place_at(Vector2(mirror.global_position.x + 32.0 * from_side, HALL_FLOOR_Y))
	player.facing = -from_side
	await _step_physics(4)
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	await _step_physics(18)


func _wait_block3_landed(block3) -> void:
	for _i in range(120):
		await physics_frame
		if block3.is_on_floor() and block3.global_position.y > HALL_FLOOR_Y - 4.0:
			break


func _test_airlock(world, player, gs) -> void:
	var c6 = world.current_room
	var block2 = c6.get_node("StarBlock2")
	var block3 = c6.get_node("StarBlock3")
	var button = c6.get_node("MoonButton")
	var mirror = c6.get_node("MirrorM2")
	var crystal_a = c6.get_node("CrystalA")
	var crystal_b = c6.get_node("CrystalB")
	var door_a = c6.get_node("SunDoorA")
	var door_b = c6.get_node("SunDoorB")
	_check(not crystal_a.is_lit and not crystal_b.is_lit, "REQ-16: Before the lock the MoonWall must keep both crystals dark")
	var m2x: float = mirror.global_position.x
	_check(is_equal_approx(m2x - crystal_a.global_position.x, crystal_b.global_position.x - m2x)
		and is_equal_approx(crystal_a.global_position.y, crystal_b.global_position.y),
		"Visual: CrystalA and CrystalB must sit symmetrically either side of MirrorM2")
	_check(crystal_a.z_index < block3.z_index and crystal_b.z_index < block3.z_index,
		"Visual: Sun crystals must draw behind a StarBlock sharing their tile")
	_check(block3.global_position.distance_to(P3) < 0.5, "REQ-16: Block 3 must start on P3 over closed door A")
	# INV-4: the hall's way out is the way in, back west through the open SunDoor to the corridor.
	await _walk(player, "move_left", 60, func() -> bool: return player.global_position.x < DOOR_POS.x - 16.0)
	_check(player.global_position.x < DOOR_POS.x - 8.0 and absf(player.global_position.y - CORRIDOR_FLOOR_Y) < 1.0,
		"INV-4: Lily must walk from the hall back west through the open SunDoor (pos=%s)" % str(player.global_position))

	# INV-6 before anything opens: flight from under chute 3 cannot reach the chamber.
	var res := await _flight_attempt(world, player, Vector2(440, HALL_FLOOR_Y), 0)
	_check(res["on_start"] and float(res["min_y"]) > 128.0, "INV-6: Flight under closed door A must not enter chute 3 (min_y=%.1f)" % res["min_y"])

	# Push Block 2 east from its pedestal onto the Moon Button.
	_check(block2.global_position.distance_to(P2) < 0.5 and not block2.is_locked_on_button, "REQ-16: Block 2 must start on its pedestal P2")
	player.place_at(P2 + Vector2(-13, 0))
	player.facing = 1
	await _step_physics(4)
	Input.action_press("move_right")
	Input.action_press("interact")
	for _i in range(220):
		await physics_frame
		if button.is_locked:
			break
	_release_all()
	await _step_physics(10)
	_check(button.is_locked and block2.is_locked_on_button and gs.is_moon_button_locked(c6.BUTTON_KEY)
		and block2.global_position.distance_to(BUTTON_POS) < 0.5,
		"REQ-16: Pushing Block 2 east onto the hall Moon Button must lock it (block=%s)" % str(block2.global_position))
	await _step_physics(40)
	_check(crystal_b.is_lit and not crystal_a.is_lit and door_b.is_open and door_a.is_solid_blocking(),
		"REQ-16: The lock must open the MoonWall; `\\` lights B (door B open), door A stays closed (A=%s B=%s)" % [crystal_a.is_lit, crystal_b.is_lit])

	# Drop the twin: dash-flip M2 to `/`.
	await _dash_mirror2(c6, player, -1)
	_check(mirror.angle_state == 0, "REQ-16-F2: Dashing Mirror M2 must flip it to `/`")
	_check(crystal_a.is_lit and not crystal_b.is_lit and door_a.is_open and not door_b.is_open,
		"REQ-16-F2: `/` must light A (door A open) and close door B")
	await _wait_block3_landed(block3)
	_check(block3.global_position.distance_to(Vector2(440, HALL_FLOOR_Y)) < 1.0,
		"REQ-16-F2: Block 3 must fall down chute 3 to the hall floor (got %s)" % str(block3.global_position))

	# INV-6 with door A open: Double Jump + Glide + Air-Dash from Block 3 cannot reach the chamber.
	res = await _flight_attempt(world, player, Vector2(440, HALL_FLOOR_Y - 16.0), 0)
	_check(res["on_start"] and float(res["min_y"]) > 128.0,
		"INV-6: Flight from Block 3 under open door A must not reach the chamber (min_y=%.1f)" % res["min_y"])

	# Wrong block: the used button never takes Block 3 (its pedestal is far above the button).
	block3.global_position = BUTTON_POS + Vector2(-20, 0)
	await _step_physics(4)
	button._on_body_entered(block3)
	button._physics_process(1.0 / 60.0)
	_check(not block3.is_locked_on_button and block2.is_locked_on_button, "REQ-16-F2: The used button must not lock Block 3")

	# Back at `\`, ר off the block sends Block 3 to P3; `/` drops it again.
	await _dash_mirror2(c6, player, 1)
	_check(mirror.angle_state == 1 and door_a.is_solid_blocking() and door_b.is_open, "REQ-16-F2: Flipping back to `\\` must close A and open B")
	player.place_at(Vector2(424, HALL_FLOOR_Y))
	await _step_physics(4)
	await _grounded_reset(c6)
	await _step_physics(20)
	_check(block3.global_position.distance_to(P3) < 0.5 and block2.is_locked_on_button,
		"REQ-16-F2: ר off the block must send Block 3 back onto P3 and keep Block 2 locked (block3=%s)" % str(block3.global_position))
	# Standing under chute 3 when it opens: Block 3 rests on Lily's head instead of crushing her,
	# then finishes its fall once she steps aside.
	player.place_at(Vector2(440, HALL_FLOOR_Y))
	await _step_physics(4)
	mirror.try_flip_from_dash(9001)
	await _step_physics(90)
	_check(mirror.angle_state == 0 and door_a.is_open, "REQ-16-F2: Flipping to `/` must open door A again")
	_check(player.is_on_floor() and absf(player.global_position.y - HALL_FLOOR_Y) < 1.0
		and absf(block3.global_position.y - (HALL_FLOOR_Y - 16.0)) < 1.5,
		"INV-4: Block 3 must rest on Lily's head under the chute, not push her into the floor (lily=%s, block=%s)" % [str(player.global_position), str(block3.global_position)])
	await _walk(player, "move_left", 30)
	await _wait_block3_landed(block3)
	_check(block3.global_position.distance_to(Vector2(440, HALL_FLOOR_Y)) < 1.0 and absf(player.global_position.y - HALL_FLOOR_Y) < 1.0,
		"REQ-16-F2: Once Lily steps aside, Block 3 must finish falling to the hall floor (got %s)" % str(block3.global_position))
	await _dash_mirror2(c6, player, 1)
	_check(mirror.angle_state == 1 and door_a.is_solid_blocking() and door_b.is_open, "REQ-16: `\\` seals door A and opens door B")

	# Sealed airlock: stand on Block 3, grounded ר Star-Rides Lily onto P3 inside the sealed chamber.
	player.place_at(Vector2(440, HALL_FLOOR_Y - 16.0))
	await _step_physics(4)
	_check(player.get_standing_star_block() == block3, "Lily must stand on Block 3 before the airlock ר")
	await _grounded_reset(c6)
	await _step_physics(10)
	_check(block3.global_position.distance_to(P3) < 0.5 and player.global_position.distance_to(P3 + Vector2(0, -16)) < 1.0
		and player.is_on_floor() and door_a.is_solid_blocking(),
		"REQ-16: Grounded ר on Block 3 must Star-Ride Lily onto P3 in the sealed chamber (lily=%s)" % str(player.global_position))
	var headroom: float = (P3.y - 16.0) - _ceiling_above(c6, P3 + Vector2(0, -17))
	_check(headroom >= 48.0, "REQ-16: P3 must have >= 48px headroom (got %.1f)" % headroom)
	# Walk west through door B to the chest and open it.
	var chest = c6.get_node("PrismChest")
	await _walk(player, "move_left", 160, func() -> bool: return player.global_position.x < chest.global_position.x + 6.0)
	_check(absf(player.global_position.y - TREASURE_FLOOR_Y) < 1.0 and player.global_position.x < 384.0,
		"REQ-16: Lily must walk through open door B into the treasure room (pos=%s)" % str(player.global_position))
	await process_frame
	chest._unhandled_input(_action_event("interact"))
	await process_frame
	_check(chest.is_opened() and gs.unlocked_outfits.has("trail_prism") and gs.is_chest_opened("cavern_6:prism_chest"),
		"REQ-16: Opening PrismChest must unlock trail_prism")
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == Loc.tr_safe("CHEST_TRAIL_PRISM_FOUND"),
		"REQ-16: PrismChest must show CHEST_TRAIL_PRISM_FOUND")
	await _close_modals(world)

	# Leave through the treasure-room return arch.
	await _walk(player, "move_left", 120, func() -> bool: return c6.get_usable_arch() == c6.get_node("TreasureArch"))
	await _press_room_interact(world, c6)
	_check(world.current_room.room_id == "cavern_3" and gs.current_spawn_name == "from_cavern_6",
		"REQ-16-F3: TreasureArch must load Cavern 3 at from_cavern_6")


# --- Later visit: the puzzle resets, the entry arch works -----------------------------------------

func _test_revisit(world, player, gs) -> void:
	await _press_room_interact(world, world.current_room)
	var c6 = world.current_room
	_check(c6.room_id == "cavern_6", "Re-entering the vault must load cavern_6")
	await _step_physics(4)
	_check(c6.get_node("StarBlock1").global_position.distance_to(P1) < 0.5 and c6.get_node("SunDoor").is_solid_blocking()
		and c6.get_node("MirrorM").angle_state == 1 and c6.get_node("PrismChest").is_opened(),
		"Design: A later visit starts with Block 1 on P1, the door closed, M at `\\` and the chest opened")
	var wall = c6.get_node_or_null("MoonWall")
	_check(c6.get_node("StarBlock2").is_locked_on_button and c6.get_node("StarBlock2").global_position.distance_to(BUTTON_POS) < 0.5
		and (wall == null or wall.is_open or wall.is_queued_for_deletion()),
		"Design: With the lock saved, Block 2 stays pinned on the Moon Button and the MoonWall stays open")

	await _walk(player, "move_left", 60, func() -> bool: return c6.get_usable_arch() == c6.get_node("EntryArch"))
	await process_frame
	_check(c6.get_node("EntryArch/PromptRoot").visible, "REQ-16-F3: EntryArch prompt must show when Lily stands in it")
	await _press_room_interact(world, c6)
	_check(world.current_room.room_id == "cavern_3" and gs.current_spawn_name == "from_cavern_6",
		"REQ-16-F3: EntryArch must load Cavern 3 at from_cavern_6")


# --- REQ-16-F3: the reward equips live at Room 1's Dress-Up Mirror ---------------------------------

func _test_reward_equips(world, player, gs) -> void:
	await _enter_room(world, "res://scenes/world/Room1.tscn", "start")
	await _close_modals(world)
	var r1 = world.current_room
	var mirror = r1.get_node("DressUpMirror")
	player.place_at(mirror.global_position)
	await _step_physics(3)
	await process_frame
	mirror._unhandled_input(_action_event("interact"))
	await process_frame
	_check(world.dress_up_panel.is_open(), "REQ-16-F3: Room 1's Dress-Up Mirror must open the Dress-Up panel")
	var prism_btn: Button = null
	for btn in world.dress_up_panel._option_buttons.get("trail_id", []):
		if String(btn.get_meta("outfit_id", "")) == "trail_prism":
			prism_btn = btn
	_check(prism_btn != null and prism_btn.text == Loc.tr_safe("OUTFIT_TRAIL_PRISM"),
		"REQ-16-F3: The Dress-Up panel must offer trail_prism labelled OUTFIT_TRAIL_PRISM")
	if prism_btn != null:
		prism_btn.pressed.emit()
	await process_frame
	var controller = player.get_node("DressUpController")
	var trail: GPUParticles2D = player.get_node("SparkleTrail")
	_check(gs.equipped_outfit.get("trail_id", "") == "trail_prism" and controller.current_trail_id == "trail_prism"
		and trail.emitting and trail.visible, "REQ-16-F3: Equipping trail_prism must start Lily's live trail")
	var mat := trail.process_material as ParticleProcessMaterial
	var ramp := mat.color_ramp as GradientTexture1D if mat != null else null
	var hues := {}
	if ramp != null and ramp.gradient != null:
		for c in ramp.gradient.colors:
			if c.a > 0.5:
				hues[int(round(c.h * 12.0)) % 12] = true
	_check(hues.size() >= 5, "REQ-16-F3: The prism trail must be rainbow star particles (distinct hues=%d)" % hues.size())
	_check(trail.texture != null, "REQ-16-F3: The prism trail must use the star particle texture")
	world.dress_up_panel.close()
	await process_frame


func _finish() -> void:
	_release_all()
	if _failures.is_empty():
		print("PHASE2 STORY4 OK")
		quit(0)
	else:
		printerr("PHASE2 STORY4 FAILED with %d failure(s)." % _failures.size())
		quit(1)
