class_name Cavern4
extends BossRoom
## Crystal Caverns 4: Pegasus Grand Chamber (REQ-11..REQ-13, INV-1, INV-4).
## Three beams must strike the PegasusAltar facets together while a skylight CavernStormHat zaps downward:
## Wing 1 (CrackedWall + Mirror -> `→`), Wing 2 (StarBlock -> MoonButton -> MoonWall + Mirror -> `←`) and the
## Crown Terrace prism (`↑` under the dais). The second beam triggers a text-free rage pan and arms the
## Beam-3-only ceiling spotlights; the third beam banishes the Hat, unlocks pegasus_flight and Clue #2.
## Hazards (lightning, ripples, spotlights) only ever move while Lily is NOT frozen; dialogue only appears
## while they are frozen (entry pan / victory). Every hit is a non-punishing dizzy_poof.
## Rescue flow (intro gating, ability, victory dialogue, clue): BossRoom.

signal beam_count_changed(count: int)
signal escalation_started
signal victory_started

const INTRO_KEYS: Array[String] = ["CAVERN4_INTRO"]
const VICTORY_KEYS: Array[String] = ["CAVERN4_VICTORY"]
## Camera-pan holds sized for a young player to take in each shot (REQ-25, REQ-25-F1, REQ-25-F2).
const ENTRY_ALTAR_HOLD := 1.0
const ENTRY_HAT_HOLD := 1.5
const RAGE_HOLD := 2.5
## How long the spotlight storm clouds take to roll in once the rage pan frames them (REQ-24-F4).
const RAGE_CLOUD_ROLL_IN := 0.8

var _escalated: bool = false
var _victory_started: bool = false
var _spotlights_active: bool = false
var _rescue_steps_built: bool = false
var _exit_target_path: String = ""

## Seconds the rescue rainbow beam takes to shoot from the altar up to the Hat.
const BEAM_SHOOT_TIME := 0.35

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var altar: PegasusAltar = $PegasusAltar
@onready var storm_hat: CavernStormHat = $CavernStormHat
@onready var spotlights_root: Node2D = $Spotlights
@onready var exit_to_cavern5: RoomExit = $ExitToCavern5
@onready var skylight_glow: RainbowBeam = get_node_or_null("SkylightGlow") as RainbowBeam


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
		altar.pegasus_fed.connect(_show_line.bind("PEGASUS_FEED_THANKS"))
	_init_rescue_state()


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


func on_room_entered(world: World, player: Player) -> void:
	var safe_pos := get_spawn_position("safe_ledge")
	if safe_pos != Vector2.ZERO:
		last_safe_position = safe_pos
	super.on_room_entered(world, player)


func _play_intro() -> void:
	var altar_pos := altar.global_position if altar != null else Vector2(400.0, 156.0)
	var hat_pos := storm_hat.global_position if storm_hat != null else Vector2(400.0, -84.0)
	play_camera_pan([
		{"target": altar_pos, "duration": 0.9, "hold": ENTRY_ALTAR_HOLD},
		{"target": hat_pos, "duration": 0.9, "hold": ENTRY_HAT_HOLD},
	], _show_intro_line, 0.6)


func _show_intro_line() -> void:
	if _world != null:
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
	# Raised target: the camera clamps at the top bounds, so the ceiling clouds stay in frame while they roll in.
	var target := demo_light.global_position + Vector2(0.0, 120.0) if demo_light != null else Vector2(520.0, 30.0)
	var started := play_camera_pan([
		{"target": target, "duration": 0.5, "hold": RAGE_HOLD, "callback": _on_rage_framed},
	], _activate_spotlights, 0.5)
	if not started:
		_on_rage_framed()


## Rage-pan step callback: the camera has arrived, so roll the clouds in on screen and play the demo strike.
func _on_rage_framed() -> void:
	for light in get_spotlights():
		light.roll_in_cloud(RAGE_CLOUD_ROLL_IN)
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
		{"target": hat_pos, "duration": 0.8, "hold": 1.5, "callback": _blast_hat},
	], _finish_victory, 0.6)
	if not started:
		_blast_hat()


## The freed Pegasus's rainbow beam shoots up from the altar and zaps the Hat out of the skylight.
func _blast_hat() -> void:
	if altar != null:
		altar.set_rescued(true)
	SfxPlayer.play("chime")
	if skylight_glow == null:
		_zap_hat()
		return
	skylight_glow.shoot(BEAM_SHOOT_TIME).finished.connect(_zap_hat, CONNECT_ONE_SHOT)


func _zap_hat() -> void:
	if storm_hat != null:
		storm_hat.dismiss(false)


func _finish_victory() -> void:
	_open_skylight_exit()
	_complete_rescue(VICTORY_KEYS)


func _on_rescue_finished() -> void:
	if SaveManager.auto_save_enabled:
		SaveManager.save_autosave()


func _apply_rescued_state() -> void:
	_victory_started = true
	if storm_hat != null:
		storm_hat.dismiss(true)
	MagicZap.dissipate_all(get_tree(), "rescued")
	if altar != null:
		altar.set_rescued(true)
	if skylight_glow != null:
		skylight_glow.show_full()
	_deactivate_spotlights()
	_open_skylight_exit()


## Builds the rainbow-step one-way ledges from Crown Terrace up to the skylight and arms ExitToCavern5.
func _open_skylight_exit() -> void:
	if not _rescue_steps_built:
		_rescue_steps_built = true
		TileKit.place_one_way_ledge(one_way_ledges, 28, 32, -1)
		TileKit.place_one_way_ledge(one_way_ledges, 23, 27, -4)
	if exit_to_cavern5 != null:
		exit_to_cavern5.target_room_path = _exit_target_path
		exit_to_cavern5.reset_trigger()


func is_skylight_exit_open() -> bool:
	return exit_to_cavern5 != null and not exit_to_cavern5.target_room_path.is_empty()


# --- Tiles ------------------------------------------------------------------------------------

func _build_tile_layers() -> void:
	TileKit.ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		TileKit.place_floor_span(solid_tiles, 0, 49, 14)
		# Tall ceiling at row -7 (y=-112) with a 4-tile skylight over the altar (cols 23..26).
		for x in range(0, 50):
			if x < 23 or x > 26:
				solid_tiles.set_cell(Vector2i(x, -7), 0, TileKit.DIRT_MID)
		# Left wall (rows 11..13 stay open as the doorway from Cavern 3), sealed right wall.
		TileKit.fill_column(solid_tiles, 0, -6, 11, TileKit.DIRT_LEFT)
		TileKit.fill_column(solid_tiles, 49, -6, 14, TileKit.DIRT_RIGHT)
		# Lintels above Wing 1's CrackedWall (col 10) and Wing 2's MoonWall (col 39); rows 11..13 are the walls.
		TileKit.fill_column(solid_tiles, 10, -6, 11)
		TileKit.fill_column(solid_tiles, 39, -6, 11)

	if one_way_was_empty:
		# Safe ledge for non-punishing dizzy-poof recovery (cols 2..4, row 8 => y=128).
		TileKit.place_one_way_ledge(one_way_ledges, 2, 4, 8)
		# Crown Terrace stairs: row 11 (y=176) -> row 8 (y=128) -> row 5 (y=80) -> Crown Terrace row 2 (y=32).
		TileKit.place_one_way_ledge(one_way_ledges, 27, 29, 11)
		TileKit.place_one_way_ledge(one_way_ledges, 31, 34, 8)
		TileKit.place_one_way_ledge(one_way_ledges, 28, 31, 5)
		TileKit.place_one_way_ledge(one_way_ledges, 30, 37, 2)
		# Rainbow steps (rows -1 and -4) are only added once the Pegasus is rescued (_open_skylight_exit).
