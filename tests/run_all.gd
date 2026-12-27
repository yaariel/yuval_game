extends SceneTree
## Runs every tests/*_test.gd suite, each in its own headless Godot, and exits 1 if any fails.
## A script error also counts as a failure, even when the suite itself reports OK.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_all.gd
## Only some suites: add `-- <part of the name>...`, e.g. `-- story3 smoke`.


func _initialize() -> void:
	var filters := OS.get_cmdline_user_args()
	var failed: Array[String] = []
	var count := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not file.ends_with("_test.gd") or not _matches(file, filters):
			continue
		count += 1
		var started := Time.get_ticks_msec()
		var passed := _run_suite(file)
		print("%s  %s  (%.0fs)" % ["PASS" if passed else "FAIL", file, (Time.get_ticks_msec() - started) / 1000.0])
		if not passed:
			failed.append(file)
	if count == 0:
		printerr("No suite matches %s" % str(filters))
	elif failed.is_empty():
		print("ALL %d SUITES OK" % count)
	else:
		printerr("%d of %d suites failed: %s" % [failed.size(), count, ", ".join(failed)])
	quit(0 if count > 0 and failed.is_empty() else 1)


func _matches(file: String, filters: PackedStringArray) -> bool:
	if filters.is_empty():
		return true
	for part in filters:
		if file.contains(part):
			return true
	return false


func _run_suite(file: String) -> bool:
	var output: Array = []
	var args := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/" + file]
	var exit_code := OS.execute(OS.get_executable_path(), args, output, true)
	var text := "".join(output)
	var passed := (
		exit_code == 0
		and text.contains(file.get_basename() + " OK")
		and not text.contains("SCRIPT ERROR")
	)
	if not passed:
		print(text)
	return passed
