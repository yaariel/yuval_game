class_name Cavern4
extends RoomBase
## Crystal Caverns 4: Pegasus Grand Chamber (REQ-11..REQ-13, INV-1, INV-4).
## Three beams must strike the PegasusAltar facets together while a skylight CavernStormHat zaps downward:
## Wing 1 (CrackedWall + Mirror -> `→`), Wing 2 (StarBlock -> MoonButton -> MoonWall + Mirror -> `←`) and the
## Crown Terrace prism (`↑` under the dais). The second beam triggers a text-free rage pan and arms the
## Beam-3-only ceiling spotlights; the third beam banishes the Hat, unlocks pegasus_flight and Clue #2.
## Hazards (lightning, ripples, spotlights) only ever move while Lily is NOT frozen; dialogue only appears
## while they are frozen (entry pan / victory). Every hit is a non-punishing dizzy_poof.

signal beam_count_changed(count: int)
signal escalation_started
signal victory_started
signal pegasus_rescued

const CLUE_ID := "clue_straw_hat"
const ABILITY_ID := "pegasus_flight"
const INTRO_KEYS: Array[String] = ["CAVERN4_INTRO"]
const VICTORY_KEYS: Array[String] = ["CAVERN4_VICTORY"]

var _world: Node = null
var _rescued: bool = false
var _escalated: bool = false
var _victory_started: bool = false
var _spotlights_active: bool = false
var _rescue_steps_built: bool = false
var _exit_target_path: String = ""

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var altar: PegasusAltar = $PegasusAltar
@onready var storm_hat: CavernStormHat = $CavernStormHat
@onready var spotlights_root: Node2D = $Spotlights
@onready var exit_to_cavern5: RoomExit = $ExitToCavern5
@onready var skylight_glow: Node2D = get_node_or_null("SkylightGlow") as Node2D


func _ready() -> void:
	_build_tile_layers()
	if exit_to_cavern5 != null:
		_exit_target_path = exit_to_cavern5.target_room_path
		exit_to_cavern5.target_room_path = ""
	if skylight_glow != null:
		skylight_glow.visible = false
	if altar != null:
		altar.lit_count_changed.connect(_on_lit_count_changed)
		altar.escalation_reached.connect(_on_escalation_reached)
		altar.all_beams_converged.connect(_on_all_beams_converged)
		altar.pegasus_fed.connect(_on_pegasus_fed)
	if _is_already_rescued():
		_apply_rescued_state()


func _is_already_rescued() -> bool:
	return GameState.has_pegasus_flight


func is_rescued() -> bool:
	return _rescued


func is_escalated() -> bool:
	return _escalated


func are_spotlights_active() -> bool:
	return _spotlights_active


func get_lit_beam_count() -> int:
	return altar.get_lit_count() if altar != null else 0


func get_spotlights() -> Array[CeilingSpotlight]:
	var result: Array[CeilingSpotlight] = []
	if spotlights_root != null:
		for child in spotlights_root.get_children():
			if child is CeilingSpotlight:
				result.append(child)
	return result


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world
	var safe_pos := get_spawn_position("safe_ledge")
	if safe_pos != Vector2.ZERO:
		last_safe_position = safe_pos
	if _rescued:
		if not GameState.has_clue(CLUE_ID):
			GameState.collect_clue(CLUE_ID)
		return
	if not GameState.has_seen_cutscene(room_id, "intro"):
		GameState.mark_cutscene_seen(room_id, "intro")
		_play_intro_pan()


func _play_intro_pan() -> void:
	var altar_pos := altar.global_position if altar != null else Vector2(400.0, 156.0)
	var hat_pos := storm_hat.global_position if storm_hat != null else Vector2(400.0, -84.0)
	play_camera_pan([
		{"target": altar_pos, "duration": 0.9, "hold": 0.5},
		{"target": hat_pos, "duration": 0.9, "hold": 0.8},
	], _show_intro_line, 0.6)


func _show_intro_line() -> void:
	if _world != null and _world.has_method("show_dialogue"):
		_world.show_dialogue(INTRO_KEYS)


# --- Beam bookkeeping -------------------------------------------------------------------------

func _on_lit_count_changed(count: int) -> void:
	beam_count_changed.emit(count)


func _on_escalation_reached() -> void:
	if _escalated or _rescued or _victory_started:
		return
	_escalated = true
	escalation_started.emit()
	var demo_light := _get_demo_spotlight()
	var target := demo_light.global_position + Vector2(0.0, 150.0) if demo_light != null else Vector2(520.0, 60.0)
	var started := play_camera_pan([
		{"target": target, "duration": 0.5, "hold": 1.5, "callback": _play_demo_strike},
	], _activate_spotlights, 0.5)
	if not started:
		_play_demo_strike()


func _get_demo_spotlight() -> CeilingSpotlight:
	var lights := get_spotlights()
	if lights.is_empty():
		return null
	return lights[lights.size() / 2]


func _play_demo_strike() -> void:
	var demo_light := _get_demo_spotlight()
	if demo_light != null:
		demo_light.demo_strike()


func _activate_spotlights() -> void:
	if _rescued or _victory_started:
		return
	_spotlights_active = true
	var delay := 0.0
	for light in get_spotlights():
		light.initial_delay = 0.6 + delay
		light.activate()
		delay += 0.9


func _deactivate_spotlights() -> void:
	_spotlights_active = false
	for light in get_spotlights():
		light.deactivate()


func _on_all_beams_converged() -> void:
	if _victory_started or _rescued:
		return
	if is_camera_pan_active():
		camera_pan_finished.connect(_start_victory, CONNECT_ONE_SHOT)
		return
	_start_victory()


func _start_victory() -> void:
	if _victory_started or _rescued:
		return
	_victory_started = true
	victory_started.emit()
	_deactivate_spotlights()
	if storm_hat != null:
		storm_hat.active = false
	MagicZap.dissipate_all(get_tree(), "victory")
	var altar_pos := altar.global_position if altar != null else Vector2(400.0, 156.0)
	var hat_pos := storm_hat.global_position if storm_hat != null else Vector2(400.0, -84.0)
	var started := play_camera_pan([
		{"target": altar_pos, "duration": 0.5, "hold": 0.4},
		{"target": hat_pos, "duration": 0.8, "hold": 1.0, "callback": _blast_hat},
	], _finish_victory, 0.6)
	if not started:
		_blast_hat()


func _blast_hat() -> void:
	if storm_hat != null:
		storm_hat.dismiss(false)
	if altar != null:
		altar.set_rescued(true)
	if skylight_glow != null:
		skylight_glow.visible = true
	SfxPlayer.play("chime")


func _finish_victory() -> void:
	_rescued = true
	_open_skylight_exit()
	GameState.unlock_ability(ABILITY_ID)
	pegasus_rescued.emit()
	if _world != null and _world.has_method("show_dialogue"):
		_world.show_dialogue(VICTORY_KEYS, _on_victory_dialogue_finished)
	else:
		_on_victory_dialogue_finished()


func _on_victory_dialogue_finished() -> void:
	GameState.collect_clue(CLUE_ID)
	if SaveManager.auto_save_enabled:
		SaveManager.save_autosave()


func _on_pegasus_fed() -> void:
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["PEGASUS_FEED_THANKS"]
		_world.show_dialogue(lines)


func _apply_rescued_state() -> void:
	_rescued = true
	_victory_started = true
	if storm_hat != null:
		storm_hat.dismiss(true)
	MagicZap.dissipate_all(get_tree(), "rescued")
	if altar != null:
		altar.set_rescued(true)
	if skylight_glow != null:
		skylight_glow.visible = true
	_deactivate_spotlights()
	_open_skylight_exit()


## Builds the rainbow-step one-way ledges from Crown Terrace up to the skylight and arms ExitToCavern5.
func _open_skylight_exit() -> void:
	if not _rescue_steps_built:
		_rescue_steps_built = true
		_place_one_way_ledge(one_way_ledges, 28, 32, -1)
		_place_one_way_ledge(one_way_ledges, 23, 27, -4)
	if exit_to_cavern5 != null:
		exit_to_cavern5.target_room_path = _exit_target_path
		exit_to_cavern5.reset_trigger()


func is_skylight_exit_open() -> bool:
	return exit_to_cavern5 != null and not exit_to_cavern5.target_room_path.is_empty()


# --- Tiles ------------------------------------------------------------------------------------

func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		_place_floor_span(solid_tiles, 0, 49, 14)
		# Tall ceiling at row -7 (y=-112) with a 4-tile skylight over the altar (cols 23..26).
		for x in range(0, 50):
			if x < 23 or x > 26:
				solid_tiles.set_cell(Vector2i(x, -7), 0, TILE_CAVERN_MID)
		# Left wall (rows 11..13 stay open as the doorway from Cavern 3), sealed right wall.
		for y in range(-6, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, TILE_CAVERN_LEFT)
		for y in range(-6, 14):
			solid_tiles.set_cell(Vector2i(49, y), 0, TILE_CAVERN_RIGHT)
		# Lintels above Wing 1's CrackedWall (col 10) and Wing 2's MoonWall (col 39); rows 11..13 are the walls.
		for y in range(-6, 11):
			solid_tiles.set_cell(Vector2i(10, y), 0, TILE_CAVERN_MID)
			solid_tiles.set_cell(Vector2i(39, y), 0, TILE_CAVERN_MID)

	if one_way_was_empty:
		# Safe ledge for non-punishing dizzy-poof recovery (cols 2..4, row 8 => y=128).
		_place_one_way_ledge(one_way_ledges, 2, 4, 8)
		# Crown Terrace stairs: row 11 (y=176) -> row 8 (y=128) -> row 5 (y=80) -> Crown Terrace row 2 (y=32).
		_place_one_way_ledge(one_way_ledges, 27, 29, 11)
		_place_one_way_ledge(one_way_ledges, 31, 34, 8)
		_place_one_way_ledge(one_way_ledges, 28, 31, 5)
		_place_one_way_ledge(one_way_ledges, 30, 37, 2)
		# Rainbow steps (rows -1 and -4) are only added once the Pegasus is rescued (_open_skylight_exit).
