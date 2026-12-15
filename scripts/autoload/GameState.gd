extends Node
## Single in-memory source of truth for cross-room progression (arch seam contract 2, AD-1).
## No room script stores cross-room progression locally. Disk persistence is deferred to Phase 2.

signal outfit_changed(equipped: Dictionary)
signal ability_unlocked(ability_id: String)
signal moon_button_locked(button_key: String)
signal clue_collected(clue_id: String)

## Which equipped_outfit slot each known outfit/accessory ID belongs to.
## Later stories add their IDs here (e.g. S3 Outfit #1).
const OUTFIT_SLOTS := {
	"palette_pink": "palette_id",
	"palette_lavender": "palette_id",
	"palette_gold": "palette_id",
	"palette_turquoise": "palette_id",
	"head_none": "head_id",
	"crown_gold": "head_id",
	"outfit_sunflower": "head_id",
	"back_none": "back_id",
	"wings_fairy": "back_id",
	"trail_none": "trail_id",
	"trail_stars": "trail_id",
}

## Total mandatory creature-granted parent memory clues across the game (1 per creature).
const TOTAL_CLUES: int = 3

## Slot order used by the Dress-Up panel.
const SLOT_ORDER: Array[String] = ["palette_id", "head_id", "back_id", "trail_id"]

## Unlocks the `dash` input permanently for the session (written by S2 Room4 rescue).
var has_unicorn_dash: bool = false
## "<room_id>:<button_id>" -> true. Reset Chime never clears this map.
var locked_moon_buttons: Dictionary = {}
## "<room_id>:<wall_id>" -> true. Shattered walls stay open on re-entry.
var shattered_walls: Dictionary = {}
## "<room_id>:<chest_id>" -> true. Opened treasure chests stay open on re-entry.
var opened_chests: Dictionary = {}
## Stable outfit/accessory IDs the player may equip.
var unlocked_outfits: Array[String] = [
	"palette_pink",
	"palette_lavender",
	"palette_gold",
	"palette_turquoise",
	"head_none",
	"back_none",
	"trail_none",
]
## Keys: palette_id, head_id, back_id, trail_id.
var equipped_outfit: Dictionary = {
	"palette_id": "palette_pink",
	"head_id": "head_none",
	"back_id": "back_none",
	"trail_id": "trail_none",
}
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


## Equips `id` into `slot`. Locked, unknown, or wrong-slot IDs are ignored (returns false).
## Emits `outfit_changed` only when the equipped outfit actually changes.
func set_equipped(slot: String, id: String) -> bool:
	if not equipped_outfit.has(slot):
		return false
	if not unlocked_outfits.has(id):
		return false
	if OUTFIT_SLOTS.get(id, "") != slot:
		return false
	if equipped_outfit[slot] == id:
		return true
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


## Unlocks a session ability (Phase 1: "unicorn_dash").
## Idempotent: duplicate calls are no-ops and do not re-emit `ability_unlocked`.
func unlock_ability(ability_id: String) -> bool:
	if ability_id == "unicorn_dash":
		if has_unicorn_dash:
			return false
		has_unicorn_dash = true
		ability_unlocked.emit(ability_id)
		return true
	return false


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
	has_unicorn_dash = false
	locked_moon_buttons.clear()
	shattered_walls.clear()
	opened_chests.clear()
	unlocked_outfits = [
		"palette_pink",
		"palette_lavender",
		"palette_gold",
		"palette_turquoise",
		"head_none",
		"back_none",
		"trail_none",
	]
	equipped_outfit = {
		"palette_id": "palette_pink",
		"head_id": "head_none",
		"back_id": "back_none",
		"trail_id": "trail_none",
	}
	collected_clues.clear()
	current_room_id = ""
	intro_played = false
	room2_tutorial_played = false
	fairy_arch_unlocked = false
