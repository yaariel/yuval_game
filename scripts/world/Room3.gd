class_name Room3
extends RoomBase
## Room 3: Block-Shielding Corridor (REQ-06, REQ-07).
## Introduces a stationary WizardHat firing slow telegraphed horizontal MagicZaps.
## Lily pushes a StarBlock ahead as a shield to lock room_3:moon_1 and dismiss the hat.

const BUTTON_KEY := "room_3:moon_1"
const SHRINE_ROOM_ID := "room_6"
const SHRINE_SPAWN_NAME := "from_room_3"

var _player_at_shrine: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var pink_cloud_tiles: TileMapLayer = get_node_or_null("PinkCloudTiles") as TileMapLayer
@onready var wizard_hat: WizardHat = $WizardHat
@onready var star_shrine_arch: Area2D = $StarShrineArch
@onready var shrine_badge_root: Control = $StarShrineArch/OptionalBadgeRoot
@onready var shrine_badge_panel: PanelContainer = $StarShrineArch/OptionalBadgeRoot/OptionalBadgePanel
@onready var shrine_badge_label: Label = $StarShrineArch/OptionalBadgeRoot/OptionalBadgePanel/OptionalBadgeLabel
@onready var shrine_prompt_root: Control = $StarShrineArch/PromptRoot
@onready var shrine_prompt_panel: PanelContainer = $StarShrineArch/PromptRoot/PromptPanel
@onready var shrine_prompt_label: Label = $StarShrineArch/PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(shrine_badge_root, shrine_badge_panel, shrine_badge_label, "SHRINE_OPTIONAL_BADGE", true)
	Loc.configure_world_prompt(shrine_prompt_root, shrine_prompt_panel, shrine_prompt_label, "SHRINE_ENTER_PROMPT", false)
	if star_shrine_arch != null:
		star_shrine_arch.body_entered.connect(_on_shrine_body_entered)
		star_shrine_arch.body_exited.connect(_on_shrine_body_exited)
	GameState.moon_button_locked.connect(_on_moon_button_locked)
	if GameState.is_moon_button_locked(BUTTON_KEY) and wizard_hat != null:
		wizard_hat.dismiss(true)


func get_active_banner_key() -> String:
	if GameState.is_moon_button_locked(BUTTON_KEY):
		return ""
	return banner_key


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)


func _process(_delta: float) -> void:
	var p := _get_active_player()
	var hat_banished := GameState.is_moon_button_locked(BUTTON_KEY)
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
	if _world != null:
		if _world.request_transition(RoomGraph.get_scene_path(SHRINE_ROOM_ID), SHRINE_SPAWN_NAME):
			SfxPlayer.play("teleport")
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
	if button_key == BUTTON_KEY:
		if wizard_hat != null and not wizard_hat.is_dismissed:
			wizard_hat.dismiss(false)
		banner_changed.emit(get_active_banner_key())


func _build_tile_layers() -> void:
	TileKit.ensure_glade_tilesets(solid_tiles, one_way_ledges)
	TileKit.ensure_pink_cloud_tileset(pink_cloud_tiles)

	if solid_tiles.get_used_cells().is_empty():
		TileKit.place_floor_span(solid_tiles, 0, 45, 14)

		# Stone arch directly above MoonWall (col 35, rows 7..10 => y=112..176) so it cannot be jumped over:
		# its top stays 39px above the 151 peak from StarBlock1 pushed to the MoonWall.
		TileKit.fill_column(solid_tiles, 35, 7, 11)

	if one_way_ledges.get_used_cells().is_empty():
		# Stepping ledges on the left up to the high dash-launch platform (y=224 -> 192 -> 160 -> 128).
		TileKit.place_one_way_ledge(one_way_ledges, 2, 4, 12)
		TileKit.place_one_way_ledge(one_way_ledges, 2, 4, 10)
		TileKit.place_one_way_ledge(one_way_ledges, 5, 8, 8)
		# High treasure platform across a 112px Unicorn-Dash-only gap (cols 16..21, y=128).
		TileKit.place_one_way_ledge(one_way_ledges, 16, 21, 8)

	if pink_cloud_tiles != null and pink_cloud_tiles.get_used_cells().is_empty():
		# Sky lane (REQ-15). On-ramp row 2 (y=32), the lowest cloud: 96px above the y=128 ledges.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 15, 20, 2)
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 11, 19, -3)
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 22, 32, -2)
		# Arrival cloud (y=-48) at the right edge: sky_from_room_4 spawn.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 37, 45, -3)
		# Exit cloud (y=-32) at the left edge: sky_from_room_2 spawn, leads into Room 2's sky.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 0, 7, -2)
