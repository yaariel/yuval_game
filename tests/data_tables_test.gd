extends "res://tests/test_suite.gd"
## Guards the data tables that new rooms, clues and progress fields are added to, so that a forgotten
## entry fails here instead of silently losing saves or progress.
## Game classes that touch autoloads are used untyped (see room_prompts_test.gd).
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/data_tables_test.gd


func _run_checks() -> void:
	_test_room_graph()
	_test_saved_fields()
	_test_damaged_save_values()
	_test_clue_catalog()
	await _test_room_exits()
	await _test_signs_are_bound()


func _test_room_graph() -> void:
	var ids := RoomGraph.get_all_room_ids()
	_check(ids.size() == RoomGraph.ROOMS.size() and ids.size() > 0, "RoomGraph must list every room exactly once")
	for id in ids:
		var info := RoomGraph.get_room(id)
		_check(info.get("room_id") == id, "RoomGraph entry '%s' must repeat its own id" % id)
		_check(RoomGraph.get_room_by_path(String(info["scene_path"])) == info, "%s must be found by its scene path" % id)
		_check(ResourceLoader.exists(String(info["scene_path"])), "%s: scene is missing" % id)
		_check(not RoomGraph.get_biome_title_key(String(info["biome"])).is_empty(), "%s: unknown biome" % id)
		for other: String in info["connections"]:
			_check(RoomGraph.ROOMS.has(other), "%s links to unknown room '%s'" % [id, other])


## Every progress variable must be saved, loaded and reset; only these are not progress of their own.
func _test_saved_fields() -> void:
	var not_saved: Array[String] = ["outfit_slots", "has_unicorn_dash", "has_pegasus_flight"]
	var gs := root.get_node("GameState")
	gs.reset_for_tests()
	var defaults: Dictionary = gs.to_save_dict()
	for property: Dictionary in gs.get_property_list():
		var name := String(property["name"])
		if not (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) or name.begins_with("_") or not_saved.has(name):
			continue
		_check(gs.SAVED_FIELDS.has(name), "GameState.%s is not in SAVED_FIELDS, so it is never saved or reset" % name)

	# Give every field a non-default value, then check that saving, resetting and loading all reach it.
	gs.unlock_ability("unicorn_dash")
	gs.unlock_outfit("crown_gold")
	gs.set_equipped("head_id", "crown_gold")
	gs.lock_moon_button("room_3:moon_1")
	gs.shatter_wall("room_2:wall")
	gs.open_chest("room_2:chest")
	gs.collect_clue("clue_straw_hat")
	gs.mark_room_visited("room_2")
	gs.mark_cutscene_seen("room_4", "intro")
	gs.current_room_id = "room_2"
	gs.current_room_path = RoomGraph.get_scene_path("room_2")
	gs.current_spawn_name = "from_room_1"
	for field: String in gs.SAVED_FIELDS:
		if gs.get(field) is bool:
			gs.set(field, true)
	var saved: Dictionary = gs.to_save_dict()
	for field: String in gs.SAVED_FIELDS:
		_check(saved[field] != defaults[field], "This test must give %s a non-default value" % field)
	gs.reset_for_tests()
	_check(gs.to_save_dict() == defaults, "A reset must restore every default")
	_check(gs.from_save_dict(JSON.parse_string(JSON.stringify(saved))), "The save must load")
	_check(gs.to_save_dict() == saved, "A save must survive JSON and loading unchanged")
	gs.reset_for_tests()


## Damaged saves are refused, or have the bad entries dropped, without a script error.
func _test_damaged_save_values() -> void:
	var gs := root.get_node("GameState")
	gs.reset_for_tests()
	var data: Dictionary = gs.to_save_dict()
	data["visited_rooms"] = ["room_1", 5.0, null, "room_1", ""]
	data["unlocked_outfits"] = [3.0, "crown_gold", "no_such_outfit"]
	data["equipped_outfit"] = {"head_id": 7.0, "palette_id": "crown_gold"}
	_check(gs.has_valid_field_types(data), "Bad entries inside a list must not reject the whole save")
	_check(gs.from_save_dict(data), "A save with bad entries must still load")
	_check(gs.visited_rooms == (["room_1"] as Array[String]), "Bad and repeated rooms must be dropped")
	_check(gs.unlocked_outfits.has("crown_gold") and not gs.unlocked_outfits.has("no_such_outfit"), "Only known outfits load")
	_check(gs.equipped_outfit == gs.DEFAULT_EQUIPPED_OUTFIT, "Bad equipped items must fall back to the defaults")
	data["current_spawn_name"] = 4.0
	_check(not gs.has_valid_field_types(data), "A field of the wrong type must be reported")
	gs.reset_for_tests()


## Every clue must be showable in the popup and the locket: no raw key or ID may reach the screen.
func _test_clue_catalog() -> void:
	for clue_id: String in ClueCatalog.CLUES:
		var clue := ClueCatalog.get_clue(clue_id)
		for field: String in ["title_key", "short_key"]:
			_check(Loc.tr_safe(clue[field]) != clue[field], "%s: %s has no translation" % [clue_id, field])
		var desc_key := String(clue["desc_key"])
		_check(desc_key.is_empty() or Loc.tr_safe(desc_key) != desc_key, "%s: desc_key has no translation" % clue_id)


## Every doorway and archway must lead to a listed room and an existing spawn marker.
func _test_room_exits() -> void:
	for room_id in RoomGraph.get_all_room_ids():
		var room := (load(RoomGraph.get_scene_path(room_id)) as PackedScene).instantiate()
		root.add_child(room)
		await process_frame
		for exit in room.get_room_exits():
			var target := RoomGraph.get_room_by_path(exit.target_room_path)
			var label := "%s/%s" % [room_id, room.get_path_to(exit)]
			# Cavern 4's doorway has no target while the rocks block it.
			if exit.target_room_path.is_empty() and room_id == "cavern_4":
				continue
			_check(not target.is_empty(), "%s leads to unlisted room '%s'" % [label, exit.target_room_path])
			if target.is_empty():
				continue
			var target_room := (load(exit.target_room_path) as PackedScene).instantiate()
			for spawn: String in [exit.target_spawn_name, exit.sky_spawn_name]:
				_check(spawn.is_empty() or target_room.has_node("Spawns/" + spawn), "%s leads to missing spawn '%s'" % [label, spawn])
			target_room.free()
		room.free()


## A sign without a World shows its prompt but never speaks.
func _test_signs_are_bound() -> void:
	var gs := root.get_node("GameState")
	gs.reset_for_tests()
	for flag: String in ["intro_played", "room2_tutorial_played", "cavern1_tutorial_played"]:
		gs.set(flag, true)
	var world = (load("res://scenes/world/World.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	var count := 0
	for room_id in RoomGraph.get_all_room_ids():
		world.load_room(RoomGraph.get_scene_path(room_id))
		await process_frame
		for sign_node in get_nodes_in_group("signpost"):
			count += 1
			world.dialogue_box.close()
			sign_node.trigger_read()
			_check(world.dialogue_box.is_open(), "%s/%s does not open its dialogue" % [room_id, sign_node.name])
	_check(count >= 7, "Only %d signs were found" % count)
	world.free()
	gs.reset_for_tests()
