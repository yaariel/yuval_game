class_name BossRoom
extends RoomBase
## Shared rescue lifecycle for creature boss rooms (Room4 Unicorn, Cavern4 Pegasus, and later bosses).
##
## A subclass supplies its puzzle and visuals; BossRoom owns the common flow:
##   1. `_ready()` -> `_init_rescue_state()`: if the rescue already happened (ability owned), the
##      subclass restores its post-rescue look via `_apply_rescued_state()`.
##   2. First entry plays the intro once (`_should_play_intro()` / `_play_intro()`). It is marked as the
##      "<room_id>:intro" cutscene when its dialogue closes, so quitting partway replays it.
##      Re-entering an already rescued room grants a missing clue.
##   3. The puzzle calls `_complete_rescue(dialogue_keys)`: unlocks `rescue_ability_id`, emits `rescued`,
##      plays the rescue dialogue with Lily frozen, then grants `rescue_clue_id` and calls `_on_rescue_finished()`.

signal rescued

## GameState ability unlocked by freeing this room's creature (e.g. "unicorn_dash").
@export var rescue_ability_id: String = ""
## Parent memory clue granted after the rescue dialogue (e.g. "clue_sunflower_necklace").
@export var rescue_clue_id: String = ""

var _rescued: bool = false
var _awaiting_rescue_dialogue: bool = false


func is_rescued() -> bool:
	return _rescued


## True while the rescue dialogue is queued or showing (the clue is not granted yet).
func is_awaiting_rescue_dialogue() -> bool:
	return _awaiting_rescue_dialogue


## Call from the subclass `_ready()` after its nodes and tiles are set up.
func _init_rescue_state() -> void:
	if _is_already_rescued():
		_rescued = true
		_apply_rescued_state()


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if _rescued:
		if not rescue_clue_id.is_empty() and not GameState.has_clue(rescue_clue_id):
			GameState.collect_clue(rescue_clue_id)
		return
	if _should_play_intro():
		_play_intro()


## Shows the creature's plea at the end of the intro and marks the intro seen when it closes.
func _show_intro_dialogue(keys: Array[String]) -> void:
	if _world != null:
		_world.show_dialogue(keys, _finish_intro)
	else:
		_finish_intro()


func _finish_intro() -> void:
	_finish_one_time_scene(GameState.mark_cutscene_seen.bind(room_id, "intro"))


## Unlocks the ability and plays the rescue dialogue; the clue follows when the dialogue ends.
## `deferred` queues the dialogue for the next idle frame (use it when called from inside a signal chain).
func _complete_rescue(dialogue_keys: Array[String], deferred: bool = false) -> void:
	_rescued = true
	GameState.unlock_ability(rescue_ability_id)
	rescued.emit()
	if _world == null:
		_finish_rescue_dialogue()
		return
	_awaiting_rescue_dialogue = true
	if deferred:
		# show_dialogue() freezes Lily itself; freeze her now so she can't move during the queued frame.
		var p := _get_active_player()
		if p != null:
			p.set_input_enabled(false)
		_world.show_dialogue.call_deferred(dialogue_keys, _finish_rescue_dialogue)
	else:
		_world.show_dialogue(dialogue_keys, _finish_rescue_dialogue)


func _finish_rescue_dialogue() -> void:
	_awaiting_rescue_dialogue = false
	if not rescue_clue_id.is_empty():
		GameState.collect_clue(rescue_clue_id)
	_on_rescue_finished()


## Shows a single dialogue line (e.g. the creature's "thanks" after being fed) if a World is bound.
func _show_line(key: String) -> void:
	if _world != null:
		var lines: Array[String] = [key]
		_world.show_dialogue(lines)


# --- Virtual hooks ----------------------------------------------------------------------------

## Whether the rescue already happened before this room instance loaded.
func _is_already_rescued() -> bool:
	return GameState.has_ability(rescue_ability_id)


## Restores the post-rescue look instantly (boss dismissed, creature free, exits open).
func _apply_rescued_state() -> void:
	pass


## Whether to play the one-time intro on this entry (already gated on not rescued).
func _should_play_intro() -> bool:
	return not GameState.has_seen_cutscene(room_id, "intro")


## Plays the intro (typically a camera pan ending in `_show_intro_dialogue()`, which marks it seen).
func _play_intro() -> void:
	_finish_intro()


## Called after the clue is granted at the end of the rescue dialogue.
func _on_rescue_finished() -> void:
	pass
