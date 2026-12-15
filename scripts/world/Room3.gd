class_name Room3
extends RoomBase
## Room 3: Block-Shielding Corridor (REQ-06, REQ-07).
## Introduces a stationary WizardHat firing slow telegraphed horizontal MagicZaps.
## Lily pushes a StarBlock ahead as a shield to lock room_3:moon_1 and dismiss the hat.

const BUTTON_KEY := "room_3:moon_1"
const SHRINE_ROOM_PATH := "res://scenes/world/Room6.tscn"
const SHRINE_SPAWN_NAME := "from_room_3"

var _world: Node = null
var _player_at_shrine: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var wizard_hat: WizardHat = $WizardHat
@onready var hint_root: Control = $HintRoot
@onready var hint_panel: PanelContainer = $HintRoot/HintPanel
@onready var hint_label: Label = $HintRoot/HintPanel/HintLabel
@onready var star_shrine_arch: Area2D = $StarShrineArch
@onready var shrine_badge_root: Control = $StarShrineArch/OptionalBadgeRoot
@onready var shrine_badge_panel: PanelContainer = $StarShrineArch/OptionalBadgeRoot/OptionalBadgePanel
@onready var shrine_badge_label: Label = $StarShrineArch/OptionalBadgeRoot/OptionalBadgePanel/OptionalBadgeLabel
@onready var shrine_prompt_root: Control = $StarShrineArch/PromptRoot
@onready var shrine_prompt_panel: PanelContainer = $StarShrineArch/PromptRoot/PromptPanel
@onready var shrine_prompt_label: Label = $StarShrineArch/PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	_build_tile_layers()
	if hint_root != null:
		hint_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if hint_panel != null:
			hint_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		hint_label.text = Loc.tr_safe("ROOM3_HINT")
	if shrine_badge_root != null:
		shrine_badge_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if shrine_badge_panel != null:
			shrine_badge_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if shrine_badge_label != null:
			shrine_badge_label.text = Loc.tr_safe("SHRINE_OPTIONAL_BADGE")
	if shrine_prompt_root != null:
		shrine_prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if shrine_prompt_panel != null:
			shrine_prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if shrine_prompt_label != null:
			shrine_prompt_label.text = Loc.tr_safe("SHRINE_ENTER_PROMPT")
		shrine_prompt_root.visible = false
	if star_shrine_arch != null:
		star_shrine_arch.body_entered.connect(_on_shrine_body_entered)
		star_shrine_arch.body_exited.connect(_on_shrine_body_exited)
	GameState.moon_button_locked.connect(_on_moon_button_locked)
	if GameState.is_moon_button_locked(BUTTON_KEY) and wizard_hat != null:
		wizard_hat.dismiss(true)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world


func _process(_delta: float) -> void:
	var p := _get_active_player()
	var hat_banished := GameState.is_moon_button_locked(BUTTON_KEY)
	if hint_root != null:
		hint_root.visible = (not hat_banished) and (p == null or p.input_enabled)
	if shrine_badge_root != null:
		shrine_badge_root.visible = (p == null or p.input_enabled)
	if shrine_prompt_root != null:
		shrine_prompt_root.visible = hat_banished and _player_at_shrine != null and _player_at_shrine.input_enabled and _player_at_shrine.state == Player.State.IDLE_RUN


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_shrine == null or not _player_at_shrine.input_enabled or _player_at_shrine.state != Player.State.IDLE_RUN:
		return
	if not GameState.is_moon_button_locked(BUTTON_KEY):
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		enter_star_shrine()


func enter_star_shrine() -> bool:
	if not GameState.is_moon_button_locked(BUTTON_KEY):
		return false
	if _world != null and _world.has_method("_on_transition_requested"):
		if _world._transitioning or _world._transition_cooldown > 0.0:
			return false
		SfxPlayer.play("teleport")
		_world._on_transition_requested(SHRINE_ROOM_PATH, SHRINE_SPAWN_NAME, null)
		return true
	return false


func _on_shrine_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_shrine = body as Player
		if shrine_prompt_root != null:
			shrine_prompt_root.visible = GameState.is_moon_button_locked(BUTTON_KEY) and _player_at_shrine.input_enabled and _player_at_shrine.state == Player.State.IDLE_RUN


func _on_shrine_body_exited(body: Node2D) -> void:
	if body == _player_at_shrine:
		_player_at_shrine = null
		if shrine_prompt_root != null:
			shrine_prompt_root.visible = false


func _on_moon_button_locked(button_key: String) -> void:
	if button_key == BUTTON_KEY and wizard_hat != null and not wizard_hat.is_dismissed:
		for zap in get_tree().get_nodes_in_group("magic_zap"):
			if is_instance_valid(zap):
				if zap is MagicZap:
					(zap as MagicZap)._dissipate("dismissed")
				else:
					zap.queue_free()
		wizard_hat.dismiss(false)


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

		# Left & right doorway lintels (cols 0 & 45, rows 0..10); rows 11..13 open for doorways.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
			solid_tiles.set_cell(Vector2i(45, y), 0, Vector2i(15, 5))

		# Stone arch directly above MoonWall (col 35, rows 0..10 => y=0..176) so it cannot be jumped over.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(35, y), 0, Vector2i(14, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# Stepping ledges on the left up to the high dash-launch platform (y=224 -> 192 -> 160 -> 128).
		_place_one_way_ledge(one_way_ledges, 2, 4, 12)
		_place_one_way_ledge(one_way_ledges, 2, 4, 10)
		_place_one_way_ledge(one_way_ledges, 5, 8, 8)
		# High treasure platform across a 112px Unicorn-Dash-only gap (cols 16..21, y=128).
		_place_one_way_ledge(one_way_ledges, 16, 21, 8)
