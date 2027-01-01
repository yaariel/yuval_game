extends Node
## Single in-memory source of truth for cross-room progression (arch seam contract 2, AD-1).
## No room script stores cross-room progression locally. Persisted via SaveManager autoload.

signal outfit_changed(equipped: Dictionary)
signal ability_unlocked(ability_id: String)
signal moon_button_locked(button_key: String)
signal clue_collected(clue_id: String)
signal wall_shattered(wall_id: String)
signal chest_opened(chest_id: String)
signal room_visited(room_id: String)

## Slot order used by the Dress-Up panel.
const SLOT_ORDER: Array[String] = ["palette_id", "head_id", "back_id", "trail_id"]

## Valid session abilities (Phase 1: unicorn_dash; Phase 2: pegasus_flight).
const KNOWN_ABILITIES: Array[String] = ["unicorn_dash", "pegasus_flight"]

const DEFAULT_UNLOCKED_OUTFITS: Array[String] = [
	"palette_pink",
	"palette_lavender",
	"palette_gold",
	"palette_turquoise",
	"head_none",
	"back_none",
	"trail_none",
]

const DEFAULT_EQUIPPED_OUTFIT := {
	"palette_id": "palette_pink",
	"head_id": "head_none",
	"back_id": "back_none",
	"trail_id": "trail_none",
}

## Every field that is saved, loaded and reset. To add one, declare the variable with its default value and
## list it here; its type also decides how loaded data is checked. Dictionaries hold "id" -> true flags and
## arrays hold unique IDs unless _sanitize_field() says otherwise. Loaded in this order.
const SAVED_FIELDS: Array[String] = [
	"current_room_path",
	"current_room_id",
	"current_spawn_name",
	"unlocked_abilities",
	"locked_moon_buttons",
	"shattered_walls",
	"opened_chests",
	"unlocked_outfits", # Before equipped_outfit: only unlocked outfits can be equipped.
	"equipped_outfit",
	"collected_clues",
	"visited_rooms",
	"seen_cutscenes",
	"intro_played",
	"room2_tutorial_played",
	"cavern1_tutorial_played",
	"fairy_arch_unlocked",
	"glade_hat_flight_played",
	"has_treasure_compass",
]

## Which equipped_outfit slot each known outfit/accessory ID belongs to (derived from OutfitCatalog).
var outfit_slots: Dictionary = OutfitCatalog.build_slot_map()

## Unlocked ability IDs ("unicorn_dash", etc.) -> true.
var unlocked_abilities: Dictionary = {}
## Convenience accessor for Phase 1's Unicorn Dash ability.
var has_unicorn_dash: bool:
	get:
		return has_ability("unicorn_dash")
	set(value):
		_set_ability_flag("unicorn_dash", value)
## Convenience accessor for Phase 2's Pegasus Double Jump & Glide ability.
var has_pegasus_flight: bool:
	get:
		return has_ability("pegasus_flight")
	set(value):
		_set_ability_flag("pegasus_flight", value)
## "<room_id>:<button_id>" -> true. Reset Chime never clears this map.
var locked_moon_buttons: Dictionary = {}
## "<room_id>:<wall_id>" -> true. Shattered walls stay open on re-entry.
var shattered_walls: Dictionary = {}
## "<room_id>:<chest_id>" -> true. Opened treasure chests stay open on re-entry.
var opened_chests: Dictionary = {}
## Stable outfit/accessory IDs the player may equip.
var unlocked_outfits: Array[String] = DEFAULT_UNLOCKED_OUTFITS.duplicate()
## Keys: palette_id, head_id, back_id, trail_id.
var equipped_outfit: Dictionary = DEFAULT_EQUIPPED_OUTFIT.duplicate()
## Clue IDs (Phase 1: "clue_sunflower_necklace").
var collected_clues: Array[String] = []
## Active room key ("room_1".."room_6", "cavern_1".."cavern_6").
var current_room_id: String = ""
## Active room scene path ("res://scenes/world/Room1.tscn", etc.) for save restoration.
var current_room_path: String = ""
## Entry spawn marker restored on load so Lily never spawns mid-hazard.
var current_spawn_name: String = "start"
## Visited room IDs in discovery order (drives PauseMenu World Map).
var visited_rooms: Array[String] = []
## "<room_id>:<cutscene_id>" -> true (e.g. "room_4:intro").
var seen_cutscenes: Dictionary = {}
## Whether Room 1's opening intro dialogue has already been shown this session.
var intro_played: bool = false
## Whether Room 2's Star Block tutorial dialogue has already been shown this session.
var room2_tutorial_played: bool = false
## Whether Cavern 1's mirror tutorial dialogue has already been shown.
var cavern1_tutorial_played: bool = false
## Whether Room 5's one-way Fairy Arch shortcut to Room 1 has been activated.
var fairy_arch_unlocked: bool = false
## Whether the hat's flight off Room 5's sky landing has played (REQ-26-F1).
var glade_hat_flight_played: bool = false
## Reserved for Phase 3 Mermaid; while false, PauseMenu map omits unopened chest markers.
var has_treasure_compass: bool = false

## Saved field -> its declared default value.
var _field_defaults: Dictionary = {}


func _init() -> void:
	for field in SAVED_FIELDS:
		_field_defaults[field] = _copy_value(get(field))


func _ready() -> void:
	# Ensure Hebrew locale is active in exported builds regardless of OS locale (INV-3).
	TranslationServer.set_locale("he")


## Equips `id` into `slot`. Locked, unknown, wrong-slot, or already-equipped IDs return false.
## Emits `outfit_changed` only when the equipped outfit actually changes.
func set_equipped(slot: String, id: String) -> bool:
	if not equipped_outfit.has(slot):
		return false
	if not unlocked_outfits.has(id):
		return false
	if outfit_slots.get(id, "") != slot:
		return false
	if equipped_outfit[slot] == id:
		return false
	equipped_outfit[slot] = id
	outfit_changed.emit(equipped_outfit.duplicate())
	return true


## Unlocks a known outfit/accessory ID for the session. Returns true if newly unlocked.
func unlock_outfit(id: String) -> bool:
	if not outfit_slots.has(id):
		return false
	if unlocked_outfits.has(id):
		return false
	unlocked_outfits.append(id)
	return true


## Unlocked IDs that belong to `slot`, in unlock order.
func get_unlocked_for_slot(slot: String) -> Array[String]:
	var result: Array[String] = []
	for id in unlocked_outfits:
		if outfit_slots.get(id, "") == slot:
			result.append(id)
	return result


## Permanently locks a Moon Button key ("<room_id>:<button_id>").
## Idempotent: duplicate calls are no-ops and do not re-emit `moon_button_locked`.
func lock_moon_button(key: String) -> bool:
	if key.is_empty():
		return false
	if locked_moon_buttons.get(key, false):
		return false
	locked_moon_buttons[key] = true
	moon_button_locked.emit(key)
	return true


## Returns true if the given Moon Button key is already locked.
func is_moon_button_locked(key: String) -> bool:
	return bool(locked_moon_buttons.get(key, false))


## Returns true if the given session ability has been unlocked.
func has_ability(ability_id: String) -> bool:
	return bool(unlocked_abilities.get(ability_id, false))


## Unlocks a known session ability (Phase 1: "unicorn_dash").
## Idempotent: duplicate calls are no-ops and do not re-emit `ability_unlocked`.
func unlock_ability(ability_id: String) -> bool:
	if not KNOWN_ABILITIES.has(ability_id):
		return false
	if has_ability(ability_id):
		return false
	unlocked_abilities[ability_id] = true
	ability_unlocked.emit(ability_id)
	return true


## Raw ability toggle behind the has_* convenience properties; does not emit ability_unlocked.
func _set_ability_flag(ability_id: String, value: bool) -> void:
	if value:
		unlocked_abilities[ability_id] = true
	else:
		unlocked_abilities.erase(ability_id)


## Permanently records a shattered cracked wall. Idempotent.
func shatter_wall(wall_id: String) -> bool:
	if wall_id.is_empty() or bool(shattered_walls.get(wall_id, false)):
		return false
	shattered_walls[wall_id] = true
	wall_shattered.emit(wall_id)
	return true


## Returns true if the given cracked wall has already been shattered.
func is_wall_shattered(wall_id: String) -> bool:
	return bool(shattered_walls.get(wall_id, false))


## Permanently records an opened treasure chest. Idempotent.
func open_chest(chest_id: String) -> bool:
	if chest_id.is_empty() or bool(opened_chests.get(chest_id, false)):
		return false
	opened_chests[chest_id] = true
	chest_opened.emit(chest_id)
	return true


## Returns true if the given treasure chest has already been opened.
func is_chest_opened(chest_id: String) -> bool:
	return bool(opened_chests.get(chest_id, false))


## Records a parent memory clue (Phase 1: "clue_sunflower_necklace").
## Idempotent: duplicate calls are no-ops and do not re-emit `clue_collected`.
func collect_clue(clue_id: String) -> bool:
	if clue_id.is_empty():
		return false
	if collected_clues.has(clue_id):
		return false
	collected_clues.append(clue_id)
	clue_collected.emit(clue_id)
	return true


## Returns true if the given parent memory clue has been collected.
func has_clue(clue_id: String) -> bool:
	return collected_clues.has(clue_id)


## Records a visited room ID idempotently. Returns true if newly visited.
func mark_room_visited(room_id: String) -> bool:
	if room_id.is_empty():
		return false
	if visited_rooms.has(room_id):
		return false
	visited_rooms.append(room_id)
	room_visited.emit(room_id)
	return true


## Returns true if the given room ID has been visited.
func has_visited_room(room_id: String) -> bool:
	return visited_rooms.has(room_id)


## Marks a room cutscene ("<room_id>:<cutscene_id>") as seen. Idempotent.
func mark_cutscene_seen(room_id: String, cutscene_id: String) -> bool:
	if room_id.is_empty() or cutscene_id.is_empty():
		return false
	var key := "%s:%s" % [room_id, cutscene_id]
	if bool(seen_cutscenes.get(key, false)):
		return false
	seen_cutscenes[key] = true
	return true


## Returns true if the given room cutscene has already been seen.
func has_seen_cutscene(room_id: String, cutscene_id: String) -> bool:
	if room_id.is_empty() or cutscene_id.is_empty():
		return false
	var key := "%s:%s" % [room_id, cutscene_id]
	return bool(seen_cutscenes.get(key, false))


## Serializes all cross-room progression into a JSON-friendly Dictionary.
func to_save_dict() -> Dictionary:
	var data: Dictionary = {}
	for field in SAVED_FIELDS:
		data[field] = _copy_value(get(field))
	return data


## True when every saved field present in `data` has the right type (missing fields are fine: older saves).
func has_valid_field_types(data: Dictionary) -> bool:
	for field in SAVED_FIELDS:
		if data.has(field) and typeof(data[field]) != typeof(_field_defaults[field]):
			return false
	return true


## Restores cross-room progression from a validated save Dictionary. Missing fields get their default.
## Emits outfit_changed so Lily's live wardrobe visuals sync immediately.
func from_save_dict(data: Dictionary) -> bool:
	if data.is_empty():
		return false
	for field in SAVED_FIELDS:
		set(field, _sanitize_field(field, data.get(field)))

	var room_info := RoomGraph.get_room_by_path(current_room_path)
	if not room_info.is_empty():
		current_room_id = String(room_info.get("room_id", current_room_id))
	if current_spawn_name.is_empty():
		current_spawn_name = String(_field_defaults["current_spawn_name"])
	# Saves older than this flag: whoever has been in Cavern 1 has seen its tutorial.
	if not data.has("cavern1_tutorial_played"):
		cavern1_tutorial_played = has_visited_room("cavern_1")

	outfit_changed.emit(equipped_outfit.duplicate())
	return true


## The loaded value cleaned up for `field`, or its default when it is missing or has the wrong type.
func _sanitize_field(field: String, raw: Variant) -> Variant:
	var default: Variant = _field_defaults[field]
	if typeof(raw) != typeof(default):
		return _copy_value(default)
	match field:
		"unlocked_abilities":
			return _sanitize_flags(raw, KNOWN_ABILITIES)
		"unlocked_outfits":
			return _sanitize_ids(raw, outfit_slots.keys(), DEFAULT_UNLOCKED_OUTFITS)
		"equipped_outfit":
			return _sanitize_equipped(raw)
	if raw is Dictionary:
		return _sanitize_flags(raw)
	if raw is Array:
		return _sanitize_ids(raw)
	return raw


## Keeps the "id" -> true entries whose ID is in `known_ids` (any ID when empty).
func _sanitize_flags(raw: Dictionary, known_ids: Array = []) -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in raw:
		if _is_valid_id(key, known_ids) and raw[key] is bool and raw[key]:
			result[key] = true
	return result


## `base` followed by every new ID that is in `known_ids` (any ID when empty).
func _sanitize_ids(raw: Array, known_ids: Array = [], base: Array[String] = []) -> Array[String]:
	var result: Array[String] = base.duplicate()
	for id: Variant in raw:
		if _is_valid_id(id, known_ids) and not result.has(id):
			result.append(id)
	return result


func _is_valid_id(id: Variant, known_ids: Array) -> bool:
	return id is String and not id.is_empty() and (known_ids.is_empty() or known_ids.has(id))


## Default outfit, with each slot's saved item where that item is unlocked and fits the slot.
func _sanitize_equipped(raw: Dictionary) -> Dictionary:
	var result := DEFAULT_EQUIPPED_OUTFIT.duplicate()
	for slot in SLOT_ORDER:
		var id: Variant = raw.get(slot)
		if id is String and unlocked_outfits.has(id) and outfit_slots.get(id, "") == slot:
			result[slot] = id
	return result


func _copy_value(value: Variant) -> Variant:
	return value.duplicate() if value is Dictionary or value is Array else value


## Resets all in-memory progression for a brand-new game and updates live wardrobe visuals.
func reset_for_new_game() -> void:
	_reset_fields()
	outfit_changed.emit(equipped_outfit.duplicate())


## Resets all in-memory progression to a fresh session without notifying anyone (for headless tests).
func reset_for_tests() -> void:
	_reset_fields()


func _reset_fields() -> void:
	for field in SAVED_FIELDS:
		set(field, _copy_value(_field_defaults[field]))
