extends SceneTree
## Phase 2 Story 4 headless integration + real-physics test suite: the optional Star-Ride Prism Vault.
## Covers REQ-16, REQ-16-F1, REQ-16-F2, REQ-16-F3, INV-1, INV-3, INV-4, INV-5, INV-6.
## REQ-17 / OKR-1 (the kid playtest) is human-run: this suite only checks that the results template
## exists. It never fills in or asserts playtest scores.
## Constants are read through instances (room.BUTTON_KEY), not class names: this SceneTree script
## compiles before the autoloads exist.

const C3_PATH := "res://scenes/world/Cavern3.tscn"
const C6_PATH := "res://scenes/world/Cavern6.tscn"
const P1 := Vector2(168, 128)
const P2 := Vector2(440, 128)
const PIT_FOOT := Vector2(184, 384)
const LOWER_FLOOR_Y := 384.0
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
	await _test_stranded_low(world, player, gs)
	await _test_beam_gate_and_airlock(world, player, gs)
	await _test_relock_visit(world, player, gs)
	await _test_reward_equips(world, player, gs)

	_release_all()
	world.queue_free()
	await process_frame
	_finish()


# --- Static contracts: strings, credits, map node, layers, catalog, playtest template -------------

func _test_static_contracts() -> void:
	# INV-3: every new player-facing string is a vocalized-Hebrew CSV key.
	for k: String in ["MAP_ROOM_CAVERN_6", "VAULT_ENTER_PROMPT", "VAULT_RETURN_PROMPT", "VAULT_SIGN_OPTIONAL",
			"OUTFIT_TRAIL_PRISM", "CHEST_TRAIL_PRISM_FOUND"]:
		var text: String = Loc.tr_safe(k)
		_check(not text.is_empty() and text != k, "INV-3: Missing Hebrew translation for key '%s'" % k)
		_check(_has_nikud(text), "INV-3: '%s' must carry nikud (got '%s')" % [k, text])
	# Never: no riddle text explaining Star-Ride on the vault sign.
	var sign_text: String = Loc.tr_safe("VAULT_SIGN_OPTIONAL")
	_check(not sign_text.contains("(ר)") and not sign_text.contains("רְכִיבַת"),
		"REQ-16: VAULT_SIGN_OPTIONAL must not explain Star-Ride or the ר key")
	_check(sign_text.contains("רְשׁוּת"), "REQ-16-F3: VAULT_SIGN_OPTIONAL must say the trial is optional (רְשׁוּת)")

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
	var button = (load("res://scenes/objects/MoonButton.tscn") as PackedScene).instantiate()
	_check(is_equal_approx(float(button.max_home_offset_y), 24.0), "MoonButton.max_home_offset_y must default to 24")
	button.free()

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
	_check(player.global_position.distance_to(Vector2(56, 128)) < 2.0, "REQ-16-F3: Lily must arrive at (56,128) (got %s)" % str(player.global_position))
	world.open_pause_menu()
	await process_frame
	_check(world.pause_menu.get_displayed_map_rooms().has("cavern_6"), "REQ-16-F3: The pause map must show cavern_6")
	await _close_modals(world)

	# The entry sign says (vocalized) that the trial is optional.
	var c6 = world.current_room
	player.place_at(Vector2(88, 128))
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
	_check(c6.room_id == "cavern_6" and c6.camera_bounds == Rect2i(0, 0, 480, 432),
		"Cavern6 must be room cavern_6 with camera_bounds Rect2i(0,0,480,432)")
	_check(not _has_rigid_body(c6), "INV-4: Cavern6 must contain zero RigidBody2D")
	_check(not _has_hazard(c6), "INV-1: Cavern6 must contain no hazards")
	var tiles: TileMapLayer = c6.solid_tiles
	# Pit shaft (col 11) and chute 2 (col 27) are 1 tile wide and >= 160px tall.
	var shaft_ok := true
	for row in range(8, 18):
		if tiles.get_cell_source_id(Vector2i(11, row)) != -1 or tiles.get_cell_source_id(Vector2i(10, row)) == -1 \
				or tiles.get_cell_source_id(Vector2i(12, row)) == -1:
			shaft_ok = false
	_check(shaft_ok, "REQ-16-F1: The pit shaft must be a 1-tile column (col 11, rows 8-17) between solid walls")
	var chute_ok := true
	for row in range(8, 18):
		if tiles.get_cell_source_id(Vector2i(27, row)) != -1 or tiles.get_cell_source_id(Vector2i(26, row)) == -1 and row > 8 \
				or tiles.get_cell_source_id(Vector2i(28, row)) == -1 and row > 8:
			chute_ok = false
	_check(chute_ok, "INV-6: Chute 2 must be a 1-tile column (col 27, rows 8-17)")
	var pit_floor_row := 8
	while pit_floor_row < 27 and tiles.get_cell_source_id(Vector2i(11, pit_floor_row)) == -1:
		pit_floor_row += 1
	var chute_floor_row := 11
	while chute_floor_row < 27 and tiles.get_cell_source_id(Vector2i(27, chute_floor_row)) == -1:
		chute_floor_row += 1
	_check(pit_floor_row * 16 - 128 >= 160, "AD-11: The pit must be >= 160px deep (first solid row %d)" % pit_floor_row)
	_check(chute_floor_row * 16 - 176 >= 160, "AD-11: Chute 2 below door A must be >= 160px deep (first solid row %d)" % chute_floor_row)
	# Sealed chamber and treasure room: solid floor row 8 (except door A at col 27), ceiling row 2.
	var sealed_ok := true
	for col in range(17, 29):
		if col != 27 and tiles.get_cell_source_id(Vector2i(col, 8)) == -1:
			sealed_ok = false
		if tiles.get_cell_source_id(Vector2i(col, 2)) == -1:
			sealed_ok = false
	for row in [3, 4]:
		if tiles.get_cell_source_id(Vector2i(23, row)) == -1:
			sealed_ok = false
	_check(sealed_ok, "INV-6: Sealed chamber + treasure room must have solid floor row 8, ceiling row 2 and col 23 rows 3-4")
	var door_a = c6.get_node("SunDoorA")
	var door_b = c6.get_node("SunDoorB")
	_check(door_a.position == Vector2(440, 176) and door_b.position == Vector2(376, 128),
		"Cavern6 doors must sit at A (440,176) and B (376,128)")
	_check(door_a.is_solid_blocking() and door_b.is_solid_blocking(), "Both SunDoors must start closed")
	_check(c6.get_node("MoonButton").max_home_offset_y == 400.0 and c6.get_node("MoonButton").button_key == c6.BUTTON_KEY,
		"Cavern6 MoonButton must use key cavern_6:prism_moon and max_home_offset_y 400")
	_check(c6.get_node("MirrorM").angle_state == 1, "Mirror M must start at `\\`")
	# Both Star-Ride pedestals have >= 48px headroom above the block's top.
	for p in [P1, P2]:
		var ceiling := _ceiling_above(c6, p + Vector2(0, -17))
		_check((p.y - 16.0) - ceiling >= 48.0, "Pedestal at %s must have >= 48px headroom (ceiling y=%.1f)" % [str(p), ceiling])
	# Three return arches whose prompts stay on screen.
	var bounds := Rect2(c6.camera_bounds)
	for arch_name in ["EntryArch", "LowerArch", "TreasureArch"]:
		var arch = c6.get_node_or_null(arch_name)
		_check(arch != null, "Cavern6 must have %s" % arch_name)
		if arch != null:
			var ctl: Control = arch.get_node("PromptRoot")
			_check(bounds.encloses(Rect2(ctl.global_position, ctl.size)), "Cavern6 %s prompt must stay inside camera_bounds" % arch_name)
			_check((arch.get_node("PromptRoot/PromptPanel/PromptLabel") as Label).text == Loc.tr_safe("VAULT_RETURN_PROMPT"),
				"Cavern6 %s must use VAULT_RETURN_PROMPT" % arch_name)
	_check(c6.get_node("EntryArch").position == Vector2(40, 128) and c6.get_node("LowerArch").position == Vector2(40, 384)
		and c6.get_node("TreasureArch").position == Vector2(296, 128), "Cavern6 return arches must sit at (40,128), (40,384), (296,128)")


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
	player.place_at(Vector2(152, 128))
	player.facing = 1
	await _step_physics(3)
	Input.action_press("interact")
	Input.action_press("move_right")
	for _i in range(120):
		await physics_frame
		if block.global_position.y > 136.0:
			break
	Input.action_release("interact")
	# Step into the open mouth, then let go so Lily drops straight down the shaft after the block.
	for _i in range(60):
		await physics_frame
		if player.global_position.x > 182.0:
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


## Unicorn-Dashes into Mirror M from the given side (-1: from the west, moving right; 1: from the east).
func _dash_mirror(c6, player, from_side: int) -> void:
	var mirror = c6.get_node("MirrorM")
	player.place_at(Vector2(mirror.global_position.x + 32.0 * from_side, LOWER_FLOOR_Y))
	player.facing = -from_side
	await _step_physics(4)
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	await _step_physics(18)


# --- REQ-16-F1: plugged lip ---------------------------------------------------------------------

func _test_plugged_lip(world, player) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	_check(block.global_position.distance_to(P1) < 0.5 and block.home_position == P1, "Block 1 must start on P1 (168,128)")
	_check(block.collision_mask == 357, "Cavern6 Block 1 must collide with block_stop (mask 357)")
	var lip = c6.get_node("PitLip")
	var stop = c6.get_node("BlockStop1")
	_check(lip.collision_layer == 1 and stop.collision_layer == 256 and (player.collision_mask & 256) == 0,
		"PitLip must be world (1); BlockStop1 must be block_stop (256) and ignored by Lily")
	var limit := 176.0 - 5.0 + 0.2 # Lily's right edge never passes Block 1's east face / the mouth.

	# Walk east from the spawn into Block 1.
	player.place_at(Vector2(56, 128))
	await _step_physics(3)
	await _walk(player, "move_right", 90)
	_check(player.global_position.x < 160.0 and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: Walking east must stop at Block 1 (x=%.1f)" % player.global_position.x)
	# Jump / air-dash / double jump / glide east from the corridor floor and from on top of Block 1.
	for stand in [Vector2(140, 128), Vector2(168, 112)]:
		var res := await _flight_attempt(world, player, stand, 1)
		_check(res["on_start"], "REQ-16-F1: Lily must start grounded at %s" % str(stand))
		_check(float(res["max_x"]) <= limit and float(res["max_y"]) <= 128.5,
			"REQ-16-F1: Flight east from %s must never get past Block 1 into the pit (max_x=%.1f, max_y=%.1f)" % [str(stand), res["max_x"], res["max_y"]])
		_check(block.global_position.distance_to(P1) < 0.5, "REQ-16-F1: Block 1 must stay on P1 after flight from %s" % str(stand))
	# Grounded Unicorn Dash east into Block 1.
	player.place_at(Vector2(120, 128))
	player.facing = 1
	await _step_physics(3)
	Input.action_press("dash")
	await _step_physics(2)
	Input.action_release("dash")
	await _step_physics(20)
	_check(player.global_position.x < 160.0 and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: A grounded dash east must stop at Block 1 (x=%.1f)" % player.global_position.x)
	# Walk east on top of Block 1: the lip stops her head.
	player.place_at(Vector2(166, 112))
	await _step_physics(3)
	await _walk(player, "move_right", 40)
	_check(player.global_position.x <= limit and player.global_position.y <= 112.5,
		"REQ-16-F1: Walking east on Block 1 must be stopped by PitLip (pos=%s)" % str(player.global_position))

	# Pull Block 1 west: it does not move, Lily keeps her grip and does not drift.
	player.place_at(Vector2(152, 128))
	player.facing = 1
	await _step_physics(3)
	Input.action_press("interact")
	await _step_physics(3)
	var grip_x: float = player.global_position.x
	_check(player.state == player.State.PUSH_PULL, "REQ-16-F1: Lily must grab Block 1 from the west")
	Input.action_press("move_left")
	await _step_physics(45)
	_check(block.global_position.distance_to(P1) < 0.5, "REQ-16-F1: Pulling west must leave Block 1 on P1 (got %s)" % str(block.global_position))
	_check(absf(player.global_position.x - grip_x) < 0.5 and player.state == player.State.PUSH_PULL,
		"REQ-16-F1: Lily must keep her grip without drifting (x %.2f -> %.2f, state=%d)" % [grip_x, player.global_position.x, player.state])
	_release_all()
	await _step_physics(4)


# --- REQ-16-F1: pit tutorial --------------------------------------------------------------------

func _test_pit_tutorial(world, player) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "REQ-16-F1: Pushing Block 1 east must drop it to the pit foot %s (got %s)" % [str(PIT_FOOT), str(block.global_position)])
	_check(player.is_on_floor() and absf(player.global_position.y - 368.0) < 1.5 and player.get_standing_star_block() == block,
		"REQ-16-F1: Lily must drop onto Block 1 at the pit foot (pos=%s)" % str(player.global_position))

	# Double Jump + Glide + Air-Dash from the block top never climbs back up the shaft.
	var stand: Vector2 = player.global_position
	var res := await _flight_attempt(world, player, stand, 0)
	_check(float(res["min_y"]) > 288.0 - 40.0 and float(res["min_y"]) > 128.0 + 100.0,
		"REQ-16-F1: Flight from the pit foot must not climb back to the mouth (min_y=%.1f)" % res["min_y"])

	# Mid-air ר does nothing.
	player.place_at(stand)
	await _step_physics(4)
	Input.action_press("jump")
	await _step_physics(8)
	_check(not player.is_on_floor(), "Lily must be airborne for the mid-air ר check")
	await _grounded_reset(c6)
	_check(block.global_position.distance_to(PIT_FOOT) < 1.5 and player.global_position.y > 250.0,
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
	await _walk(player, "move_right", 40)
	_check(player.global_position.x <= 171.2 and block.global_position.distance_to(P1) < 0.5,
		"REQ-16-F1: After the Star-Ride the mouth must be plugged again (x=%.1f)" % player.global_position.x)


# --- INV-4: stranded low, then the lower return arch -------------------------------------------

func _test_stranded_low(world, player, gs) -> void:
	var c6 = world.current_room
	var block = c6.get_node("StarBlock1")
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "INV-4 setup: Block 1 must drop to the pit foot again")
	await _walk(player, "move_left", 30)
	_check(player.is_on_floor() and absf(player.global_position.y - LOWER_FLOOR_Y) < 1.0 and player.get_standing_star_block() == null,
		"INV-4 setup: Lily must stand on the lower floor off the block (pos=%s)" % str(player.global_position))
	await _grounded_reset(c6)
	_check(block.global_position.distance_to(P1) < 0.5 and absf(player.global_position.y - LOWER_FLOOR_Y) < 1.0,
		"INV-4: ר off the block must send Block 1 to P1 and leave Lily low")
	# Walk to the lower-floor return arch and press ק.
	await _walk(player, "move_left", 120, func() -> bool: return c6.get_usable_arch() == c6.get_node("LowerArch"))
	await process_frame
	_check(c6.get_node("LowerArch/PromptRoot").visible, "INV-4: LowerArch prompt must show when Lily stands in it")
	await _press_room_interact(world, c6)
	_check(world.current_room.room_id == "cavern_3" and gs.current_spawn_name == "from_cavern_6"
		and player.global_position.distance_to(Vector2(568, 224)) < 2.0,
		"INV-4 / REQ-16-F3: LowerArch must load Cavern 3 at from_cavern_6 (room=%s, pos=%s)" % [world.current_room.room_id, str(player.global_position)])
	# Back into the vault for the airlock.
	await _press_room_interact(world, world.current_room)
	_check(world.current_room.room_id == "cavern_6", "Re-entering the vault from Cavern 3 must load cavern_6")


# --- REQ-16 / REQ-16-F2 / INV-6: beam gate, drop the twin, wrong order, sealed airlock -----------

func _test_beam_gate_and_airlock(world, player, gs) -> void:
	var c6 = world.current_room
	var block1 = c6.get_node("StarBlock1")
	var block2 = c6.get_node("StarBlock2")
	var button = c6.get_node("MoonButton")
	var mirror = c6.get_node("MirrorM")
	var crystal_a = c6.get_node("CrystalA")
	var crystal_b = c6.get_node("CrystalB")
	var door_a = c6.get_node("SunDoorA")
	var door_b = c6.get_node("SunDoorB")
	_check(not crystal_a.is_lit and not crystal_b.is_lit, "REQ-16: Before the lock the MoonWall must keep both crystals dark")

	# INV-6 before anything opens: flight from the lower floor under chute 2 cannot reach the chamber.
	var res := await _flight_attempt(world, player, Vector2(440, LOWER_FLOOR_Y), 0)
	_check(res["on_start"] and float(res["min_y"]) > 176.0, "INV-6: Flight under closed door A must not enter chute 2 (min_y=%.1f)" % res["min_y"])

	# Push Block 1 into the pit, step off east, push it west onto the lower Moon Button.
	var dropped := await _push_block1_into_pit(c6, player)
	_check(dropped, "REQ-16 setup: Block 1 must reach the pit foot")
	await _walk(player, "move_right", 25)
	await _walk(player, "move_left", 40, func() -> bool: return player.has_adjacent_star_block())
	Input.action_press("move_left")
	Input.action_press("interact")
	for _i in range(220):
		await physics_frame
		if button.is_locked:
			break
	_release_all()
	await _step_physics(10)
	_check(button.is_locked and block1.is_locked_on_button and gs.is_moon_button_locked(c6.BUTTON_KEY)
		and block1.global_position.distance_to(Vector2(104, 384)) < 0.5,
		"REQ-16: Pushing Block 1 onto the lower Moon Button must lock it (block=%s)" % str(block1.global_position))
	await _step_physics(40)
	_check(crystal_b.is_lit and not crystal_a.is_lit and door_b.is_open and door_a.is_solid_blocking(),
		"REQ-16: The lock must open the MoonWall; `\\` lights B (door B open), door A stays closed (A=%s B=%s)" % [crystal_a.is_lit, crystal_b.is_lit])
	_check(block2.global_position.distance_to(P2) < 0.5, "REQ-16: Block 2 must still rest on P2 over closed door A")

	# INV-6: flight from under the open pit cannot climb back; flight under chute 2 still blocked.
	res = await _flight_attempt(world, player, Vector2(184, LOWER_FLOOR_Y), 0)
	_check(float(res["min_y"]) > 200.0, "INV-6: Flight up the empty pit must not reach the mouth (min_y=%.1f)" % res["min_y"])

	# Drop the twin: dash-flip M to `/`.
	await _dash_mirror(c6, player, -1)
	_check(mirror.angle_state == 0, "REQ-16-F2: Dashing Mirror M must flip it to `/`")
	_check(crystal_a.is_lit and not crystal_b.is_lit and door_a.is_open and not door_b.is_open,
		"REQ-16-F2: `/` must light A (door A open) and close door B")
	for _i in range(120):
		await physics_frame
		if block2.is_on_floor() and block2.global_position.y > 380.0:
			break
	_check(block2.global_position.distance_to(Vector2(440, LOWER_FLOOR_Y)) < 1.0,
		"REQ-16-F2: Block 2 must fall down chute 2 to the lower floor (got %s)" % str(block2.global_position))

	# INV-6 with door A open: Double Jump + Glide + Air-Dash from Block 2 cannot reach the chamber.
	res = await _flight_attempt(world, player, Vector2(440, 368), 0)
	_check(res["on_start"] and float(res["min_y"]) > 176.0,
		"INV-6: Flight from Block 2 under open door A must not reach the chamber (min_y=%.1f)" % res["min_y"])
	res = await _flight_attempt(world, player, Vector2(424, LOWER_FLOOR_Y), 1)
	_check(float(res["min_y"]) > 176.0, "INV-6: Flight from the lower floor toward chute 2 must not reach the chamber (min_y=%.1f)" % res["min_y"])

	# Wrong order (a): Block 2 cannot be pushed onto the used button: Mirror M stops it, and the used
	# button refuses it even when it touches the button.
	player.place_at(Vector2(456, LOWER_FLOOR_Y))
	await _step_physics(4)
	await _walk(player, "move_left", 20, func() -> bool: return player.has_adjacent_star_block())
	Input.action_press("move_left")
	Input.action_press("interact")
	await _step_physics(200)
	_release_all()
	await _step_physics(4)
	_check(block2.global_position.x >= 343.5 and block2.global_position.x <= 346.0 and not block2.is_locked_on_button,
		"REQ-16-F2: Mirror M must stop Block 2 from being pushed west to the button (x=%.1f)" % block2.global_position.x)
	block2.global_position = Vector2(124, LOWER_FLOOR_Y)
	await _step_physics(4)
	button._on_body_entered(block2)
	button._physics_process(1.0 / 60.0)
	_check(not block2.is_locked_on_button and block1.is_locked_on_button, "REQ-16-F2: The used button must not lock Block 2")

	# Wrong order (b): back at `\`, ר off the block sends Block 2 to P2; `/` drops it again.
	await _dash_mirror(c6, player, 1)
	_check(mirror.angle_state == 1 and door_a.is_solid_blocking() and door_b.is_open, "REQ-16-F2: Flipping back to `\\` must close A and open B")
	player.place_at(Vector2(300, LOWER_FLOOR_Y))
	await _step_physics(4)
	await _grounded_reset(c6)
	await _step_physics(20)
	_check(block2.global_position.distance_to(P2) < 0.5 and block1.is_locked_on_button
		and absf(player.global_position.y - LOWER_FLOOR_Y) < 1.0,
		"REQ-16-F2: ר off the block must send Block 2 back onto P2 and keep Block 1 locked (block2=%s)" % str(block2.global_position))
	await _dash_mirror(c6, player, -1)
	for _i in range(120):
		await physics_frame
		if block2.is_on_floor() and block2.global_position.y > 380.0:
			break
	_check(mirror.angle_state == 0 and block2.global_position.distance_to(Vector2(440, LOWER_FLOOR_Y)) < 1.0,
		"REQ-16-F2: Flipping to `/` must drop Block 2 again (got %s)" % str(block2.global_position))
	await _dash_mirror(c6, player, 1)
	_check(mirror.angle_state == 1 and door_a.is_solid_blocking() and door_b.is_open, "REQ-16: `\\` seals door A and opens door B")

	# Sealed airlock: stand on Block 2, grounded ר Star-Rides Lily onto P2 inside the sealed chamber.
	player.place_at(Vector2(440, 368))
	await _step_physics(4)
	_check(player.get_standing_star_block() == block2, "Lily must stand on Block 2 before the airlock ר")
	await _grounded_reset(c6)
	await _step_physics(10)
	_check(block2.global_position.distance_to(P2) < 0.5 and player.global_position.distance_to(P2 + Vector2(0, -16)) < 1.0
		and player.is_on_floor() and door_a.is_solid_blocking(),
		"REQ-16: Grounded ר on Block 2 must Star-Ride Lily onto P2 in the sealed chamber (lily=%s, block2=%s)" % [str(player.global_position), str(block2.global_position)])
	var headroom: float = (P2.y - 16.0) - _ceiling_above(c6, P2 + Vector2(0, -17))
	_check(headroom >= 48.0, "REQ-16: P2 must have >= 48px headroom (got %.1f)" % headroom)
	# Walk west through door B to the chest and open it.
	var chest = c6.get_node("PrismChest")
	await _walk(player, "move_left", 160, func() -> bool: return player.global_position.x < 350.0)
	_check(absf(player.global_position.y - 128.0) < 1.0 and player.global_position.x < 368.0,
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


# --- Later visit with the lock saved: empty pit is safe, entry arch works --------------------------

func _test_relock_visit(world, player, gs) -> void:
	await _press_room_interact(world, world.current_room)
	var c6 = world.current_room
	_check(c6.room_id == "cavern_6", "Re-entering the solved vault must load cavern_6")
	await _step_physics(4)
	var block1 = c6.get_node("StarBlock1")
	_check(block1.is_locked_on_button and block1.global_position.distance_to(Vector2(104, 384)) < 0.5,
		"Design: with the lock saved, Block 1 must stay pinned on the lower Moon Button")
	var wall = c6.get_node_or_null("MoonWall")
	_check(wall == null or wall.is_open or wall.is_queued_for_deletion(), "Design: with the lock saved, the MoonWall must stay open")
	# The empty pit drops Lily safely to the lower floor.
	await _walk(player, "move_right", 220, func() -> bool: return player.is_on_floor() and player.global_position.y > 380.0)
	_check(player.is_on_floor() and absf(player.global_position.y - LOWER_FLOOR_Y) < 1.0,
		"INV-4: With the pit empty, walking east must drop Lily to the lower floor (pos=%s)" % str(player.global_position))
	# Entry arch from the upper corridor.
	await _enter_room(world, C6_PATH, "from_cavern_3")
	c6 = world.current_room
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
