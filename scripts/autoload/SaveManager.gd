extends Node
## JSON persistence autoload for autosave and two manual slots (REQ-01, REQ-01-F1).
## Stores schema v1 JSON files under saves_dir (default: user://saves/).

signal save_completed(slot_name: String)
signal load_failed(slot_name: String, error_key: String)

const SAVE_VERSION: int = 1
const SLOT_AUTOSAVE := "autosave"
const SLOT_MANUAL_1 := "slot_1"
const SLOT_MANUAL_2 := "slot_2"
const VALID_SLOTS: Array[String] = [SLOT_AUTOSAVE, SLOT_MANUAL_1, SLOT_MANUAL_2]
## The user:// folder name before the game's rename (REQ-33-F3).
const LEGACY_USER_DIR_NAME := "Lily's Magical Adventure"

## Directory where save JSON files are written. Configurable for isolated headless tests.
var saves_dir: String = "user://saves/"
## Enabled once active gameplay begins (paused while TitleOverlay is open).
var auto_save_enabled: bool = true
## Last localization error key from a failed load_slot() call.
var last_error_key: String = ""

var _suppress_autosave: bool = false
var _autosave_pending: bool = false
var _autosave_generation: int = 0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		saves_dir = "user://headless_saves/"
		auto_save_enabled = false
	else:
		# Godot names user:// after config/name; saves from before the rename live in the sibling folder (REQ-33-F3).
		var legacy_dir := OS.get_user_data_dir().get_base_dir().path_join(LEGACY_USER_DIR_NAME).path_join("saves")
		migrate_legacy_saves(legacy_dir, ProjectSettings.globalize_path(saves_dir))
	_connect_game_state_signals()


## Copies slot files (and their `.bak`, which read_slot_data restores) from from_dir into to_dir
## when to_dir holds none. Never deletes or overwrites. Returns the number of files copied.
func migrate_legacy_saves(from_dir: String, to_dir: String) -> int:
	if from_dir.simplify_path() == to_dir.simplify_path() or not DirAccess.dir_exists_absolute(from_dir):
		return 0
	var names: Array[String] = []
	for slot in VALID_SLOTS:
		names.append(slot + ".json")
		names.append(slot + ".json.bak")
	for file_name in names:
		if FileAccess.file_exists(to_dir.path_join(file_name)):
			return 0
	var copied := 0
	for file_name in names:
		var src := from_dir.path_join(file_name)
		if not FileAccess.file_exists(src):
			continue
		if copied == 0 and DirAccess.make_dir_recursive_absolute(to_dir) != OK:
			push_warning("SaveManager: could not create '%s' for legacy saves" % to_dir)
			return 0
		if DirAccess.copy_absolute(src, to_dir.path_join(file_name)) == OK:
			copied += 1
		else:
			push_warning("SaveManager: could not copy legacy save '%s'" % src)
	return copied


func _connect_game_state_signals() -> void:
	if GameState == null:
		return
	GameState.ability_unlocked.connect(_on_progression_changed)
	GameState.moon_button_locked.connect(_on_progression_changed)
	GameState.clue_collected.connect(_on_progression_changed)
	GameState.wall_shattered.connect(_on_progression_changed)
	GameState.chest_opened.connect(_on_progression_changed)
	GameState.outfit_changed.connect(_on_progression_changed)


func cancel_pending_autosave() -> void:
	_autosave_pending = false
	_autosave_generation += 1


func _on_progression_changed(_arg: Variant = null) -> void:
	if not auto_save_enabled or _suppress_autosave:
		return
	if _autosave_pending:
		return
	_autosave_pending = true
	var gen := _autosave_generation
	_flush_deferred_autosave.call_deferred(gen)


func _flush_deferred_autosave(gen: int) -> void:
	if gen != _autosave_generation:
		return
	_autosave_pending = false
	save_autosave()


func get_slot_path(slot_name: String) -> String:
	var dir_path := saves_dir
	if not dir_path.ends_with("/"):
		dir_path += "/"
	return dir_path + slot_name + ".json"


func ensure_saves_dir() -> Error:
	var dir_path := saves_dir.trim_suffix("/")
	if dir_path.is_empty():
		return ERR_INVALID_PARAMETER
	return DirAccess.make_dir_recursive_absolute(dir_path)


func save_autosave() -> bool:
	if not auto_save_enabled or _suppress_autosave:
		return false
	if GameState == null or GameState.current_room_path.is_empty():
		return false
	return save_slot(SLOT_AUTOSAVE)


func save_slot(slot_name: String) -> bool:
	if not VALID_SLOTS.has(slot_name):
		push_warning("SaveManager: unknown save slot '%s'" % slot_name)
		return false
	if GameState == null or RoomGraph.get_room_by_path(GameState.current_room_path).is_empty():
		return false

	var err := ensure_saves_dir()
	if err != OK:
		push_warning("SaveManager: failed to create saves directory '%s' (err=%d)" % [saves_dir, err])
		return false

	var payload: Dictionary = GameState.to_save_dict()
	payload["version"] = SAVE_VERSION
	payload["updated_unix"] = int(Time.get_unix_time_from_system())
	payload["slot_name"] = slot_name

	var json_text := JSON.stringify(payload, "\t")
	var target_path := get_slot_path(slot_name)
	var tmp_path := target_path + ".tmp"

	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_warning("SaveManager: could not open '%s' for writing" % tmp_path)
		return false
	f.store_string(json_text)
	f.flush()
	f.close()

	var backup_path := target_path + ".bak"
	var had_backup := false
	if FileAccess.file_exists(target_path):
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(backup_path)
		had_backup = (DirAccess.rename_absolute(target_path, backup_path) == OK)
	var rename_err := DirAccess.rename_absolute(tmp_path, target_path)
	if rename_err != OK:
		# Fallback to direct write if atomic rename fails on host filesystem.
		var df := FileAccess.open(target_path, FileAccess.WRITE)
		if df == null:
			if had_backup and not FileAccess.file_exists(target_path):
				DirAccess.rename_absolute(backup_path, target_path)
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(tmp_path)
			push_warning("SaveManager: failed to write '%s' (rename_err=%d)" % [target_path, rename_err])
			return false
		df.store_string(json_text)
		df.flush()
		df.close()
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
	if had_backup and FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)

	last_error_key = ""
	save_completed.emit(slot_name)
	return true


func read_slot_data(slot_name: String) -> Dictionary:
	if not VALID_SLOTS.has(slot_name):
		return {"ok": false, "error_key": "SAVE_ERR_MISSING", "exists": false}

	var path := get_slot_path(slot_name)
	var backup_path := path + ".bak"
	if not FileAccess.file_exists(path) and FileAccess.file_exists(backup_path):
		DirAccess.rename_absolute(backup_path, path)
	if not FileAccess.file_exists(path):
		return {"ok": false, "error_key": "SAVE_ERR_MISSING", "exists": false}

	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}
	var raw := f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(raw) != OK:
		return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}

	var data: Dictionary = parsed as Dictionary
	if not data.has("version") or not (data["version"] is int or data["version"] is float):
		return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}
	if not is_equal_approx(float(data["version"]), float(SAVE_VERSION)):
		return {"ok": false, "error_key": "SAVE_ERR_VERSION", "exists": true}

	var room_path := String(data.get("current_room_path", ""))
	if (
		room_path.is_empty()
		or not room_path.ends_with(".tscn")
		or RoomGraph.get_room_by_path(room_path).is_empty()
		or not ResourceLoader.exists(room_path, "PackedScene")
	):
		return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}

	for dict_key in ["unlocked_abilities", "locked_moon_buttons", "shattered_walls", "opened_chests", "equipped_outfit", "seen_cutscenes"]:
		if data.has(dict_key) and not (data[dict_key] is Dictionary):
			return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}
	for arr_key in ["unlocked_outfits", "collected_clues", "visited_rooms"]:
		if data.has(arr_key) and not (data[arr_key] is Array):
			return {"ok": false, "error_key": "SAVE_ERR_CORRUPT", "exists": true}

	return {"ok": true, "data": data, "exists": true, "error_key": ""}


func load_slot(slot_name: String) -> bool:
	var result := read_slot_data(slot_name)
	if not bool(result.get("ok", false)):
		var err_key := String(result.get("error_key", "SAVE_ERR_CORRUPT"))
		last_error_key = err_key
		push_warning("SaveManager: rejected load for '%s' (%s)" % [slot_name, err_key])
		load_failed.emit(slot_name, err_key)
		return false

	cancel_pending_autosave()
	_suppress_autosave = true
	var applied := GameState.from_save_dict(result["data"] as Dictionary)
	_suppress_autosave = false
	if not applied:
		last_error_key = "SAVE_ERR_CORRUPT"
		push_warning("SaveManager: failed to apply save data for '%s'" % slot_name)
		load_failed.emit(slot_name, last_error_key)
		return false

	last_error_key = ""
	return true


func has_valid_save(slot_name: String) -> bool:
	return bool(read_slot_data(slot_name).get("ok", false))


func get_slot_metadata(slot_name: String) -> Dictionary:
	var result := read_slot_data(slot_name)
	var exists := bool(result.get("exists", false))
	var valid := bool(result.get("ok", false))
	var meta := {
		"slot": slot_name,
		"exists": exists,
		"valid": valid,
		"corrupt": exists and not valid,
		"room_id": "",
		"room_path": "",
		"updated_unix": 0,
		"clues_count": 0,
		"error_key": String(result.get("error_key", "")),
	}
	if valid:
		var data: Dictionary = result["data"] as Dictionary
		meta["room_id"] = String(data.get("current_room_id", ""))
		meta["room_path"] = String(data.get("current_room_path", ""))
		var raw_ts = data.get("updated_unix", 0)
		meta["updated_unix"] = int(raw_ts) if (raw_ts is int or raw_ts is float) else 0
		var clues = data.get("collected_clues", [])
		meta["clues_count"] = clues.size() if clues is Array else 0
	return meta


func list_slots_metadata() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for slot in VALID_SLOTS:
		items.append(get_slot_metadata(slot))
	return items


func get_newest_valid_slot() -> String:
	var best_slot := ""
	var best_time := -1
	for slot in VALID_SLOTS:
		var meta := get_slot_metadata(slot)
		if bool(meta.get("valid", false)):
			var ts := int(meta.get("updated_unix", 0))
			if best_slot.is_empty() or ts > best_time:
				best_time = ts
				best_slot = slot
	return best_slot


func delete_slot(slot_name: String) -> bool:
	if not VALID_SLOTS.has(slot_name):
		return false
	var path := get_slot_path(slot_name)
	var removed := false
	for candidate in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(candidate):
			if DirAccess.remove_absolute(candidate) == OK and candidate == path:
				removed = true
	return removed


func clear_all_saves() -> void:
	for slot in VALID_SLOTS:
		delete_slot(slot)


func run_without_autosave(fn: Callable) -> void:
	cancel_pending_autosave()
	var prev := _suppress_autosave
	_suppress_autosave = true
	if fn.is_valid():
		fn.call()
	_suppress_autosave = prev
