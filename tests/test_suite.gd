extends SceneTree
## Base for every headless suite: override `_run_checks()` and call `_check()`; reporting, the exit code
## and the hang guard live here.
##
## Run every suite:  Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_all.gd
## Run one suite:    Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd

## A suite still running after this long is stuck (the slowest takes under two minutes).
const TIMEOUT_MSEC := 5 * 60 * 1000

var _failures: Array[String] = []


## Virtual: the suite's checks. May await.
func _run_checks() -> void:
	pass


func _initialize() -> void:
	_run_suite.call_deferred()


func _run_suite() -> void:
	await process_frame
	await _run_checks()
	_finish()


func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() > TIMEOUT_MSEC:
		_check(false, "Suite timed out")
		_finish()
		return true
	return false


func _finish() -> void:
	_release_all()
	var suite := String(get_script().resource_path).get_file().get_basename()
	if _failures.is_empty():
		print("%s OK" % suite)
		quit(0)
	else:
		printerr("%s FAILED (%d failures)" % [suite, _failures.size()])
		quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		printerr("FAIL: ", msg)


func _action_event(action: String, pressed: bool = true) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	return ev


## Lets go of every game action, so a held key never leaks into the next check.
func _release_all() -> void:
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			Input.action_release(action)


func _step_physics(frames: int) -> void:
	for _i in range(frames):
		await physics_frame


func _has_rigid_body(node: Node) -> bool:
	if node is RigidBody2D:
		return true
	for child in node.get_children():
		if _has_rigid_body(child):
			return true
	return false
