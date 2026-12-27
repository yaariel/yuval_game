extends SceneTree
## Headless regression test: a one-time scene (room intro, tutorial, boss intro) that is interrupted by
## loading the autosave must play again, and must stay seen once it has finished.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/one_time_scenes_test.gd

## [room path, spawn, whether a camera pan comes before the dialogue]
const SCENES: Array = [
	["res://scenes/world/Room1.tscn", "start", false],
	["res://scenes/world/Room2.tscn", "from_room_1", false],
	["res://scenes/world/Cavern1.tscn", "from_room_5", false],
	["res://scenes/world/Room4.tscn", "from_room_3", true],
	["res://scenes/world/Cavern4.tscn", "from_cavern_3", true],
]

var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")
	sm.saves_dir = "user://test_saves_one_time/"
	sm.clear_all_saves()
	sm.auto_save_enabled = true
	gs.reset_for_tests()
	var world = (load("res://scenes/world/World.tscn") as PackedScene).instantiate()
	world.initial_room_path = ""
	root.add_child(world)
	await process_frame
	for scene in SCENES:
		await _test_scene(world, gs, sm, scene[0], scene[1], scene[2])
	world.queue_free()
	await process_frame
	sm.clear_all_saves()
	if _failures.is_empty():
		print("ONE TIME SCENES OK")
		quit(0)
	else:
		printerr("ONE TIME SCENES FAILED (%d failures)" % _failures.size())
		quit(1)


func _test_scene(world, gs, sm, path: String, spawn: String, has_pan: bool) -> void:
	var label := path.get_file().get_basename()
	gs.reset_for_tests()
	world.load_room(path, spawn)
	await _settle()

	if has_pan:
		_check(world.current_room.is_camera_pan_active(), "%s: first entry must start the intro pan" % label)
		await _reload(world, sm)
		_check(world.current_room.is_camera_pan_active(), "%s: reloading mid-pan must replay the intro" % label)
		await _finish_pan(world)

	_check(world.dialogue_box.is_open(), "%s: first entry must reach its dialogue" % label)
	var first_line: String = world.dialogue_box.get_current_text()
	await _reload(world, sm)
	if has_pan:
		_check(world.current_room.is_camera_pan_active(), "%s: reloading mid-dialogue must replay the pan" % label)
		await _finish_pan(world)
	_check(world.dialogue_box.is_open() and world.dialogue_box.get_current_text() == first_line,
		"%s: reloading mid-dialogue must replay the dialogue from its first page" % label)

	while world.dialogue_box.is_open():
		world.dialogue_box.advance()
	await _settle()
	_check(world.player.input_enabled, "%s: Lily must be free once the scene ends" % label)
	# No room change or manual save in between: finishing the scene must itself write the autosave.
	await _reload(world, sm)
	_check(not world.dialogue_box.is_open() and not world.current_room.is_camera_pan_active()
		and world.player.input_enabled, "%s: a finished scene must not replay after a reload" % label)


func _reload(world, sm) -> void:
	world._on_load_slot_requested(sm.SLOT_AUTOSAVE)
	await _settle()


func _finish_pan(world) -> void:
	world.current_room._camera_pan_tween.custom_step(60.0)
	await _settle()


func _settle() -> void:
	for _i in range(3):
		await process_frame
