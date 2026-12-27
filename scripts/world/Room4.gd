class_name Room4
extends BossRoom
## Room 4: Wizard's Enchanted Hat Boss Room — Unicorn Rescue (REQ-06, REQ-07, REQ-08, INV-1).
## Locking all 3 MoonButtons dismisses WizardHat in a cartoon puff of smoke, frees the Unicorn,
## plays Hebrew rescue dialogue, and unlocks unicorn_dash (rescue flow: BossRoom).

const REQUIRED_BUTTONS: Array[String] = [
	"room_4:moon_1",
	"room_4:moon_2",
	"room_4:moon_3",
]

const RESCUE_DIALOGUE_KEYS: Array[String] = [
	"UNICORN_RESCUE_1",
	"UNICORN_RESCUE_2",
	"UNICORN_RESCUE_3",
	"UNICORN_CLUE_1",
]
const REAR_WALL_ID := "room_4:rear_crystal_wall"
## Intro reveal hold: a little longer than before, still shorter than Cavern 4's hat hold (REQ-25-F3).
const INTRO_HOLD := 1.2

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var pink_cloud_tiles: TileMapLayer = get_node_or_null("PinkCloudTiles") as TileMapLayer
@onready var wizard_hat: WizardHat = $WizardHat
@onready var unicorn_cage: UnicornCage = $UnicornCage
@onready var dash_prompt_root: Control = get_node_or_null("DashPromptRoot") as Control
@onready var dash_prompt_panel: PanelContainer = get_node_or_null("DashPromptRoot/PromptPanel") as PanelContainer
@onready var dash_prompt_label: Label = get_node_or_null("DashPromptRoot/PromptPanel/PromptLabel") as Label


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(dash_prompt_root, dash_prompt_panel, dash_prompt_label, "DASH_PROMPT_WALL", false)
	GameState.moon_button_locked.connect(_on_moon_button_locked)
	if unicorn_cage != null:
		unicorn_cage.unicorn_fed.connect(_show_line.bind("UNICORN_FEED_THANKS"))
	_init_rescue_state()


func _process(_delta: float) -> void:
	if dash_prompt_root == null:
		return
	var wall_intact := not GameState.is_wall_shattered(REAR_WALL_ID)
	var p := _get_active_player()
	var can_show := (
		GameState.has_unicorn_dash
		and GameState.has_clue(rescue_clue_id)
		and wall_intact
		and not is_awaiting_rescue_dialogue()
		and (p == null or p.input_enabled)
	)
	dash_prompt_root.visible = can_show


func _is_already_rescued() -> bool:
	return super._is_already_rescued() or _all_buttons_locked()


func _apply_rescued_state() -> void:
	if wizard_hat != null:
		wizard_hat.dismiss(true)
	if unicorn_cage != null:
		unicorn_cage.free_unicorn(true)


func _should_play_intro() -> bool:
	return super._should_play_intro() and not _any_button_locked()


func _play_intro() -> void:
	var target := Vector2(534.0, 176.0)
	if wizard_hat != null and unicorn_cage != null:
		target = (wizard_hat.global_position + unicorn_cage.global_position) * 0.5 + Vector2(0.0, -32.0)
	play_camera_pan([{"target": target, "duration": 0.85, "hold": INTRO_HOLD}], _show_intro_line, 0.65)


## The Unicorn's plea is a dialogue page after the pan, like Pegasus's intro in Cavern 4.
func _show_intro_line() -> void:
	var lines: Array[String] = ["UNICORN_PLEA"]
	_show_intro_dialogue(lines)


func _any_button_locked() -> bool:
	for key in REQUIRED_BUTTONS:
		if GameState.is_moon_button_locked(key):
			return true
	return false


func _all_buttons_locked() -> bool:
	for key in REQUIRED_BUTTONS:
		if not GameState.is_moon_button_locked(key):
			return false
	return true


func _on_moon_button_locked(_button_key: String) -> void:
	if _rescued:
		return
	if _all_buttons_locked():
		_trigger_unicorn_rescue()


func _trigger_unicorn_rescue() -> void:
	cancel_camera_pan(false)
	if wizard_hat != null:
		wizard_hat.dismiss(false)
	else:
		MagicZap.dissipate_all(get_tree(), "dismissed")
	if unicorn_cage != null:
		unicorn_cage.free_unicorn(false)
	# Deferred: this runs inside the moon_button_locked signal chain.
	_complete_rescue(RESCUE_DIALOGUE_KEYS, true)


func _build_tile_layers() -> void:
	TileKit.ensure_glade_tilesets(solid_tiles, one_way_ledges)
	TileKit.ensure_pink_cloud_tileset(pink_cloud_tiles)

	if solid_tiles.get_used_cells().is_empty():
		TileKit.place_floor_span(solid_tiles, 0, 45, 14)

		# Rear cave lintel above RearCrackedWall (cols 39..45, rows 7..10, top y=112: 39px above the 151 peak
		# from a Star Block beside the wall); rows 11..13 open into Room 5.
		for x in range(39, 46):
			for y in range(7, 11):
				var wall_atlas := TileKit.DIRT_MID
				if x == 39:
					wall_atlas = TileKit.DIRT_LEFT
				elif x == 45:
					wall_atlas = TileKit.DIRT_RIGHT
				solid_tiles.set_cell(Vector2i(x, y), 0, wall_atlas)

	if one_way_ledges.get_used_cells().is_empty():
		# Forgiving one-way step-up ledge and elevated platform for MoonButton3 + StarBlock3 (cols 12..25, row 10 => top y=160).
		TileKit.place_one_way_ledge(one_way_ledges, 7, 10, 12)
		TileKit.place_one_way_ledge(one_way_ledges, 12, 25, 10)

	if pink_cloud_tiles != null and pink_cloud_tiles.get_used_cells().is_empty():
		# Sky lane (REQ-15). On-ramp row 4 (y=64), the lowest cloud: 96px above the y=160 ledge
		# and 80px above StarBlock3's top (y=144).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 14, 20, 4)
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 12, 19, -2)
		# Cloud (y=-64) holding GladeCanopyChest.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 24, 31, -4)
		# Arrival cloud (y=-64) at the right edge: sky_from_room_5 spawn.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 36, 44, -4)
		# Exit cloud (y=-48) at the left edge: sky_from_room_3 spawn, leads into Room 3's sky.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 0, 7, -3)
