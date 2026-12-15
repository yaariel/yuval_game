extends Node
## Single in-memory source of truth for cross-room progression (arch seam contract 2, AD-1).
## No room script stores cross-room progression locally. Disk persistence is deferred to Phase 2.

signal outfit_changed(equipped: Dictionary)
signal ability_unlocked(ability_id: String)
signal moon_button_locked(button_key: String)
signal clue_collected(clue_id: String)
signal wall_shattered(wall_id: String)
signal chest_opened(chest_id: String)

## Total mandatory creature-granted parent memory clues across the game (1 per creature).
const TOTAL_CLUES: int = 3

## Slot order used by the Dress-Up panel.
const SLOT_ORDER: Array[String] = ["palette_id", "head_id", "back_id", "trail_id"]

## Valid session abilities (Phase 1: unicorn_dash; Phase 2+ appends new IDs here).
const KNOWN_ABILITIES: Array[String] = ["unicorn_dash"]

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
var OUTFIT_SLOTS: Dictionary = OutfitCatalog.build_slot_map()

## Unlocked ability IDs ("unicorn_dash", etc.) -> true.
var unlocked_abilities: Dictionary = {}
## Convenience accessor for Phase 1's Unicorn Dash ability.
var has_unicorn_dash: bool:
	get:
		return has_ability("unicorn_dash")
	set(value):
		if value:
			unlocked_abilities["unicorn_dash"] = true
		else:
			unlocked_abilities.erase("unicorn_dash")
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
## Active room key ("room_1".."room_6").
var current_room_id: String = ""
## Whether Room 1's opening intro dialogue has already been shown this session.
var intro_played: bool = false
## Whether Room 2's Star Block tutorial dialogue has already been shown this session.
var room2_tutorial_played: bool = false
## Whether Room 5's one-way Fairy Arch shortcut to Room 1 has been activated.
var fairy_arch_unlocked: bool = false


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
	if OUTFIT_SLOTS.get(id, "") != slot:
		return false
	if equipped_outfit[slot] == id:
		return false
	equipped_outfit[slot] = id
	outfit_changed.emit(equipped_outfit.duplicate())
	return true


## Unlocks a known outfit/accessory ID for the session. Returns true if newly unlocked.
func unlock_outfit(id: String) -> bool:
	if not OUTFIT_SLOTS.has(id):
		return false
	if unlocked_outfits.has(id):
		return false
	unlocked_outfits.append(id)
	return true


## Unlocked IDs that belong to `slot`, in unlock order.
func get_unlocked_for_slot(slot: String) -> Array[String]:
	var result: Array[String] = []
	for id in unlocked_outfits:
		if OUTFIT_SLOTS.get(id, "") == slot:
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
	intro_played = false
	room2_tutorial_played = false
	fairy_arch_unlocked = false
