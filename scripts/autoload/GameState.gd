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

## Total mandatory creature-granted parent memory clues across the game (1 per creature).
const TOTAL_CLUES: int = 3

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
	return {
		"current_room_path": current_room_path,
		"current_room_id": current_room_id,
		"current_spawn_name": current_spawn_name,
		"unlocked_abilities": unlocked_abilities.duplicate(),
		"locked_moon_buttons": locked_moon_buttons.duplicate(),
		"shattered_walls": shattered_walls.duplicate(),
		"opened_chests": opened_chests.duplicate(),
		"unlocked_outfits": unlocked_outfits.duplicate(),
		"equipped_outfit": equipped_outfit.duplicate(),
		"collected_clues": collected_clues.duplicate(),
		"visited_rooms": visited_rooms.duplicate(),
		"seen_cutscenes": seen_cutscenes.duplicate(),
		"intro_played": intro_played,
		"room2_tutorial_played": room2_tutorial_played,
		"cavern1_tutorial_played": cavern1_tutorial_played,
		"fairy_arch_unlocked": fairy_arch_unlocked,
		"glade_hat_flight_played": glade_hat_flight_played,
		"has_treasure_compass": has_treasure_compass,
	}


## Restores cross-room progression from a validated save Dictionary.
## Emits outfit_changed so Lily's live wardrobe visuals sync immediately.
func from_save_dict(data: Dictionary) -> bool:
	if data.is_empty():
		return false

	var next_abilities: Dictionary = {}
	var raw_abilities = data.get("unlocked_abilities", {})
	if raw_abilities is Dictionary:
		for ability_id in raw_abilities.keys():
			var key := String(ability_id)
			var val = raw_abilities[ability_id]
			if KNOWN_ABILITIES.has(key) and val is bool and val:
				next_abilities[key] = true

	var next_buttons := _sanitize_bool_dict(data.get("locked_moon_buttons", {}))
	var next_walls := _sanitize_bool_dict(data.get("shattered_walls", {}))
	var next_chests := _sanitize_bool_dict(data.get("opened_chests", {}))
	var next_cutscenes := _sanitize_bool_dict(data.get("seen_cutscenes", {}))

	var next_outfits: Array[String] = DEFAULT_UNLOCKED_OUTFITS.duplicate()
	var raw_outfits = data.get("unlocked_outfits", [])
	if raw_outfits is Array:
		for item in raw_outfits:
			var oid := String(item)
			if outfit_slots.has(oid) and not next_outfits.has(oid):
				next_outfits.append(oid)

	var next_equipped: Dictionary = DEFAULT_EQUIPPED_OUTFIT.duplicate()
	var raw_equipped = data.get("equipped_outfit", {})
	if raw_equipped is Dictionary:
		for slot in SLOT_ORDER:
			var eq_id := String(raw_equipped.get(slot, DEFAULT_EQUIPPED_OUTFIT[slot]))
			if next_outfits.has(eq_id) and outfit_slots.get(eq_id, "") == slot:
				next_equipped[slot] = eq_id

	var next_clues: Array[String] = []
	var raw_clues = data.get("collected_clues", [])
	if raw_clues is Array:
		for item in raw_clues:
			var cid := String(item)
			if not cid.is_empty() and not next_clues.has(cid):
				next_clues.append(cid)

	var next_visited: Array[String] = []
	var raw_visited = data.get("visited_rooms", [])
	if raw_visited is Array:
		for item in raw_visited:
			var rid := String(item)
			if not rid.is_empty() and not next_visited.has(rid):
				next_visited.append(rid)

	current_room_path = String(data.get("current_room_path", ""))
	current_room_id = String(data.get("current_room_id", ""))
	var room_info := RoomGraph.get_room_by_path(current_room_path)
	if not room_info.is_empty():
		current_room_id = String(room_info.get("room_id", current_room_id))
	current_spawn_name = String(data.get("current_spawn_name", "start"))
	if current_spawn_name.is_empty():
		current_spawn_name = "start"
	unlocked_abilities = next_abilities
	locked_moon_buttons = next_buttons
	shattered_walls = next_walls
	opened_chests = next_chests
	unlocked_outfits = next_outfits
	equipped_outfit = next_equipped
	collected_clues = next_clues
	visited_rooms = next_visited
	seen_cutscenes = next_cutscenes
	intro_played = bool(data.get("intro_played", false))
	room2_tutorial_played = bool(data.get("room2_tutorial_played", false))
	cavern1_tutorial_played = bool(data.get("cavern1_tutorial_played", next_visited.has("cavern_1")))
	fairy_arch_unlocked = bool(data.get("fairy_arch_unlocked", false))
	glade_hat_flight_played = bool(data.get("glade_hat_flight_played", false))
	has_treasure_compass = bool(data.get("has_treasure_compass", false))

	outfit_changed.emit(equipped_outfit.duplicate())
	return true


func _sanitize_bool_dict(raw: Variant) -> Dictionary:
	var result: Dictionary = {}
	if raw is Dictionary:
		for k in raw.keys():
			var key := String(k)
			var val = raw[k]
			if not key.is_empty() and val is bool and val:
				result[key] = true
	return result


## Resets all in-memory progression for a brand-new game and updates live wardrobe visuals.
func reset_for_new_game() -> void:
	reset_for_tests()
	outfit_changed.emit(equipped_outfit.duplicate())


## Resets all in-memory progression to a fresh session (for headless tests).
func reset_for_tests() -> void:
	unlocked_abilities.clear()
	locked_moon_buttons.clear()
	shattered_walls.clear()
	opened_chests.clear()
	unlocked_outfits = DEFAULT_UNLOCKED_OUTFITS.duplicate()
	equipped_outfit = DEFAULT_EQUIPPED_OUTFIT.duplicate()
	collected_clues.clear()
	current_room_id = ""
	current_room_path = ""
	current_spawn_name = "start"
	visited_rooms.clear()
	seen_cutscenes.clear()
	intro_played = false
	room2_tutorial_played = false
	cavern1_tutorial_played = false
	fairy_arch_unlocked = false
	glade_hat_flight_played = false
	has_treasure_compass = false
