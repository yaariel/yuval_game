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
	if dash_prompt_root != null:
		dash_prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if dash_prompt_panel != null:
			dash_prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if dash_prompt_label != null:
			dash_prompt_label.text = Loc.tr_safe("DASH_PROMPT_WALL")
		dash_prompt_root.visible = false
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
	var wall_intact := not bool(GameState.shattered_walls.get(REAR_WALL_ID, false))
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
	_rescued = true
	for zap in get_tree().get_nodes_in_group("magic_zap"):
		if is_instance_valid(zap):
			if zap is MagicZap:
				(zap as MagicZap)._dissipate("dismissed")
			else:
				zap.queue_free()
	if wizard_hat != null:
		wizard_hat.dismiss(false)
	if unicorn_cage != null:
		unicorn_cage.free_unicorn(false)
	GameState.unlock_ability("unicorn_dash")
	unicorn_rescued.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var p := _get_active_player()
		if p != null:
			p.set_input_enabled(false)
		_awaiting_rescue_dialogue = true
		var dbox := _world.get_node_or_null("DialogueBox") as DialogueBox
		if dbox != null and not dbox.dialogue_finished.is_connected(_on_rescue_dialogue_finished):
			dbox.dialogue_finished.connect(_on_rescue_dialogue_finished, CONNECT_ONE_SHOT)
		_world.call_deferred("show_dialogue", RESCUE_DIALOGUE_KEYS)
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
	if solid_tiles.tile_set == null:
		solid_tiles.tile_set = _create_glade_tileset(1, false)
	if one_way_ledges.tile_set == null:
		one_way_ledges.tile_set = _create_glade_tileset(64, true)

	if solid_tiles.get_used_cells().is_empty():
		for x in range(0, 46):
			var top_atlas := Vector2i(14, 4)
			var fill_atlas := Vector2i(14, 5)
			if x == 0:
				top_atlas = Vector2i(13, 4)
				fill_atlas = Vector2i(13, 5)
			elif x == 45:
				top_atlas = Vector2i(15, 4)
				fill_atlas = Vector2i(15, 5)
			solid_tiles.set_cell(Vector2i(x, 14), 0, top_atlas)
			solid_tiles.set_cell(Vector2i(x, 15), 0, fill_atlas)
			solid_tiles.set_cell(Vector2i(x, 16), 0, Vector2i(14, 6))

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
