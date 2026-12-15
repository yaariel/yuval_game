class_name Room4
extends RoomBase
## Room 4: Wizard's Enchanted Hat Boss Room — Unicorn Rescue (REQ-06, REQ-07, REQ-08, INV-1).
## Locking all 3 MoonButtons dismisses WizardHat in a cartoon puff of smoke, frees the Unicorn,
## plays Hebrew rescue dialogue, and unlocks GameState.has_unicorn_dash.

signal unicorn_rescued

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
const CLUE_ID := "clue_sunflower_necklace"
const REAR_WALL_ID := "room_4:rear_crystal_wall"

var _world: Node = null
var _rescued: bool = false
var _awaiting_rescue_dialogue: bool = false

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var wizard_hat: WizardHat = $WizardHat
@onready var unicorn_cage: UnicornCage = $UnicornCage
@onready var rear_cracked_wall: CrackedWall = get_node_or_null("RearCrackedWall") as CrackedWall
@onready var dash_prompt_root: Control = get_node_or_null("DashPromptRoot") as Control
@onready var dash_prompt_panel: PanelContainer = get_node_or_null("DashPromptRoot/PromptPanel") as PanelContainer
@onready var dash_prompt_label: Label = get_node_or_null("DashPromptRoot/PromptPanel/PromptLabel") as Label


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(dash_prompt_root, dash_prompt_panel, dash_prompt_label, "DASH_PROMPT_WALL", false)
	GameState.moon_button_locked.connect(_on_moon_button_locked)
	if unicorn_cage != null:
		unicorn_cage.unicorn_fed.connect(_on_unicorn_fed)
	if GameState.has_unicorn_dash or _all_buttons_locked():
		_rescued = true
		if wizard_hat != null:
			wizard_hat.dismiss(true)
		if unicorn_cage != null:
			unicorn_cage.free_unicorn(true)


func _process(_delta: float) -> void:
	if dash_prompt_root == null:
		return
	var wall_intact := not GameState.is_wall_shattered(REAR_WALL_ID)
	var p := _get_active_player()
	var can_show := (
		GameState.has_unicorn_dash
		and GameState.has_clue(CLUE_ID)
		and wall_intact
		and not _awaiting_rescue_dialogue
		and (p == null or p.input_enabled)
	)
	dash_prompt_root.visible = can_show


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world
	if _rescued and not GameState.has_clue(CLUE_ID):
		GameState.collect_clue(CLUE_ID)
		return
	if _should_play_intro_pan():
		GameState.mark_cutscene_seen(room_id, "intro")
		var target := Vector2(534.0, 176.0)
		if wizard_hat != null and unicorn_cage != null:
			target = (wizard_hat.global_position + unicorn_cage.global_position) * 0.5 + Vector2(0.0, -32.0)
		play_camera_pan([{"target": target, "duration": 0.85, "hold": 0.8}], Callable(), 0.65)


func _should_play_intro_pan() -> bool:
	if _rescued:
		return false
	if GameState.has_seen_cutscene(room_id, "intro"):
		return false
	if _any_button_locked():
		return false
	return true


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
	_rescued = true
	if wizard_hat != null:
		wizard_hat.dismiss(false)
	else:
		MagicZap.dissipate_all(get_tree(), "dismissed")
	if unicorn_cage != null:
		unicorn_cage.free_unicorn(false)
	GameState.unlock_ability("unicorn_dash")
	unicorn_rescued.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var p := _get_active_player()
		if p != null:
			p.set_input_enabled(false)
		_awaiting_rescue_dialogue = true
		_world.call_deferred("show_dialogue", RESCUE_DIALOGUE_KEYS, _on_rescue_dialogue_finished)
	else:
		GameState.collect_clue(CLUE_ID)


func _on_rescue_dialogue_finished() -> void:
	_awaiting_rescue_dialogue = false
	GameState.collect_clue(CLUE_ID)


func _on_unicorn_fed() -> void:
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["UNICORN_FEED_THANKS"]
		_world.show_dialogue(lines)


func _build_tile_layers() -> void:
	_ensure_glade_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		_place_floor_span(solid_tiles, 0, 45, 14)

		# Full-height left doorway lintel (col 0, rows 0..10).
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
		# Rear cave lintel above RearCrackedWall (cols 39..45, rows 0..10); rows 11..13 open into Room 5.
		for x in range(39, 46):
			for y in range(0, 11):
				var wall_atlas := Vector2i(14, 5)
				if x == 39:
					wall_atlas = Vector2i(13, 5)
				elif x == 45:
					wall_atlas = Vector2i(15, 5)
				solid_tiles.set_cell(Vector2i(x, y), 0, wall_atlas)

	if one_way_ledges.get_used_cells().is_empty():
		# Forgiving one-way step-up ledge and elevated platform for MoonButton3 + StarBlock3 (cols 12..25, row 10 => top y=160).
		_place_one_way_ledge(one_way_ledges, 7, 10, 12)
		_place_one_way_ledge(one_way_ledges, 12, 25, 10)
