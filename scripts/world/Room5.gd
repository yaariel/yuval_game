class_name Room5
extends RoomBase
## Room 5: Dash Practice & Crystal Caverns Entry (REQ-09, INV-1, INV-3).
## Entry from Room 4 on the left, wide air-dash gap over a soft puff-cloud catch,
## practice CrackedWalls, an elevated interactive Fairy Arch portal to Room 1,
## and the right doorway into Crystal Caverns 1. Above it, the Cavern 5 skylight lands Lily on a pink sky
## cloud (with the arch back to Cavern 5) at the start of the glade sky lane to Room 1 (REQ-15, REQ-26).
## The sky arch only goes back to Cavern 5 on `interact` (REQ-30), and is hidden and disabled until Pegasus is free. Once Lily has first landed up here
## (`GameState.glade_hat_flight_played`), Pegasus stands in a small rainbow on his own cloud just above the
## landing cloud and can be fed there (REQ-31).

signal puff_cloud_caught
signal fairy_arch_entered

## How long the hat takes to fly off-screen on the first skylight landing; Lily is frozen meanwhile (REQ-26-F2).
const HAT_FLIGHT_DURATION := 2.5
const SKY_LANDING_SPAWN := "from_cavern_5"
## The hat starts at the horizontal middle of the screen, this far above Lily.
const HAT_START_HEIGHT := -40.0
const HAT_EXIT_MARGIN := 48.0
## Share of the flight that is constant speed; the rest is a cubic ease-in, so the hat launches slowly and whips off.
const HAT_START_SPEED_SHARE := 0.1

## The hat that flies off left on the first landing from Cavern 5's skylight (REQ-26).
@export var fleeing_hat_scene: PackedScene

var _player_at_arch: Player = null
var _fleeing_hat: Node2D = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var pink_cloud_tiles: TileMapLayer = get_node_or_null("PinkCloudTiles") as TileMapLayer
@onready var puff_cloud_catch: Area2D = $PuffCloudCatch
@onready var fairy_arch_area: Area2D = $FairyArchVisual/PortalArea
@onready var arch_prompt_root: Control = $FairyArchVisual/PromptRoot
@onready var arch_prompt_panel: PanelContainer = $FairyArchVisual/PromptRoot/PromptPanel
@onready var arch_prompt_label: Label = $FairyArchVisual/PromptRoot/PromptPanel/PromptLabel
@onready var exit_to_cavern5: RoomExit = get_node_or_null("ExitToCavern5") as RoomExit
@onready var sky_arch_prompt_root: Control = get_node_or_null("SkyReturnArch/PromptRoot") as Control
@onready var sky_arch_prompt_panel: PanelContainer = get_node_or_null("SkyReturnArch/PromptRoot/PromptPanel") as PanelContainer
@onready var sky_arch_prompt_label: Label = get_node_or_null("SkyReturnArch/PromptRoot/PromptPanel/PromptLabel") as Label
@onready var cloud_pegasus: CloudPegasus = get_node_or_null("CloudPegasus") as CloudPegasus
@onready var sky_return_arch: Node2D = get_node_or_null("SkyReturnArch") as Node2D


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(arch_prompt_root, arch_prompt_panel, arch_prompt_label, "FAIRY_ARCH_PROMPT", false)
	Loc.configure_world_prompt(sky_arch_prompt_root, sky_arch_prompt_panel, sky_arch_prompt_label, "SKY_ARCH_PROMPT", false)
	_sync_sky_arch()
	if cloud_pegasus != null:
		cloud_pegasus.pegasus_fed.connect(_on_pegasus_fed)
	_sync_cloud_pegasus()
	if puff_cloud_catch != null:
		puff_cloud_catch.body_entered.connect(_on_puff_cloud_body_entered)
	if fairy_arch_area != null:
		fairy_arch_area.body_entered.connect(_on_arch_body_entered)
		fairy_arch_area.body_exited.connect(_on_arch_body_exited)


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if GameState.current_spawn_name == SKY_LANDING_SPAWN and not GameState.glade_hat_flight_played:
		_play_hat_flight(player)
	_sync_cloud_pegasus()


## The sky arch to Cavern 5 is invisible and unusable until Pegasus is free, like Room 1's fairy arch.
## Pegasus is freed in Cavern 4, so Room 5 always reloads afterwards; syncing in _ready() is enough.
func _sync_sky_arch() -> void:
	var open := GameState.has_pegasus_flight
	if sky_return_arch != null:
		sky_return_arch.visible = open
	if exit_to_cavern5 != null:
		exit_to_cavern5.process_mode = Node.PROCESS_MODE_INHERIT if open else Node.PROCESS_MODE_DISABLED
		exit_to_cavern5.set_deferred("monitoring", open)


func is_sky_arch_open() -> bool:
	return exit_to_cavern5 != null and exit_to_cavern5.monitoring and GameState.has_pegasus_flight


## REQ-31, REQ-31-F2, REQ-31-F4: Pegasus is on his cloud once Lily has first landed above Room 5.
func _sync_cloud_pegasus() -> void:
	if cloud_pegasus != null:
		cloud_pegasus.set_present(GameState.glade_hat_flight_played)


func _on_pegasus_fed() -> void:
	if _world != null:
		var lines: Array[String] = ["PEGASUS_FEED_THANKS"]
		_world.show_dialogue(lines)


## REQ-26, REQ-26-F2, REQ-26-F3: the hat flies off left while a camera hold on Lily keeps input off.
## The flag is set first so the autosave written right after room entry already records it (REQ-26-F1).
func _play_hat_flight(player: Player) -> void:
	GameState.glade_hat_flight_played = true
	if player == null or fleeing_hat_scene == null:
		return
	var hat := fleeing_hat_scene.instantiate() as Node2D
	if hat == null:
		return
	add_child(hat)
	var view_center := _clamp_camera_center(player.global_position)
	hat.global_position = Vector2(view_center.x, player.global_position.y + HAT_START_HEIGHT)
	_fleeing_hat = hat
	play_camera_pan([{"target": player.global_position, "duration": 0.01, "hold": HAT_FLIGHT_DURATION}], Callable(), 0.01)
	var exit_x := view_center.x - _get_viewport_size().x * 0.5 - HAT_EXIT_MARGIN
	var start_x := hat.global_position.x
	var tween := hat.create_tween()
	tween.tween_method(func(t: float) -> void:
		hat.global_position.x = lerpf(start_x, exit_x, _hat_flight_progress(t)), 0.0, 1.0, HAT_FLIGHT_DURATION)
	tween.tween_callback(hat.queue_free)


## Strong speed-up: velocity runs from 0.1x to ~2.8x of the average across the flight.
func _hat_flight_progress(t: float) -> float:
	return HAT_START_SPEED_SHARE * t + (1.0 - HAT_START_SPEED_SHARE) * t * t * t


func get_fleeing_hat() -> Node2D:
	if _fleeing_hat != null and not is_instance_valid(_fleeing_hat):
		_fleeing_hat = null
	return _fleeing_hat


func _process(_delta: float) -> void:
	if _player_at_arch != null and not is_instance_valid(_player_at_arch):
		_player_at_arch = null
	if arch_prompt_root != null:
		arch_prompt_root.visible = _can_use_fairy_arch()
	if sky_arch_prompt_root != null:
		sky_arch_prompt_root.visible = is_sky_arch_open() and exit_to_cavern5.can_interact()


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_arch != null and not is_instance_valid(_player_at_arch):
		_player_at_arch = null
	if not _can_use_fairy_arch():
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		use_fairy_arch()


func use_fairy_arch() -> bool:
	if _world == null:
		return false
	if _world.request_transition(RoomGraph.get_scene_path("room_1"), "from_fairy_arch"):
		GameState.fairy_arch_unlocked = true
		SfxPlayer.play("teleport")
		fairy_arch_entered.emit()
		return true
	return false


func _can_use_fairy_arch() -> bool:
	return (
		_player_at_arch != null
		and is_instance_valid(_player_at_arch)
		and _player_at_arch.input_enabled
		and _player_at_arch.state == Player.State.IDLE_RUN
		and not World.is_paused_in_tree(get_tree())
	)


func _on_arch_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_arch = body as Player


func _on_arch_body_exited(body: Node2D) -> void:
	if body == _player_at_arch:
		_player_at_arch = null


func _on_puff_cloud_body_entered(body: Node2D) -> void:
	if body is Player:
		var p := body as Player
		var safe_pos := get_spawn_position("safe_ledge")
		if p.trigger_dizzy_poof(safe_pos):
			puff_cloud_caught.emit()


func _build_tile_layers() -> void:
	TileKit.ensure_glade_tilesets(solid_tiles, one_way_ledges)
	TileKit.ensure_pink_cloud_tileset(pink_cloud_tiles)

	if solid_tiles.get_used_cells().is_empty():
		# Left starting ledge (cols 0..10 => x=0..176).
		TileKit.place_floor_span(solid_tiles, 0, 10, 14)

		# Wide air-dash gap: cols 11..16 (x=176..272, 96px tile gap / ~86px edge-to-edge).
		# Landing + practice + Crystal Caverns threshold (cols 17..49 => x=272..800).
		TileKit.place_floor_span(solid_tiles, 17, 49, 14)

		# Stone lintels directly above PracticeWall1 (col 23..24) & PracticeWall2 (col 31..32) so Lily dashes through.
		# Rows 7..10 (top y=112): 55px above the 167 floor-jump peak, so neither wall can be jumped over before Pegasus.
		TileKit.fill_column(solid_tiles, 23, 7, 11)
		TileKit.fill_column(solid_tiles, 31, 7, 11)

		# Full-height right border wall (col 49, rows -12..10, like Room 1's left wall) so the sky lane can never
		# reach the full-height ExitToCavern1; rows 11..13 stay open for that doorway.
		TileKit.fill_column(solid_tiles, 49, -12, 11, TileKit.DIRT_RIGHT)

	if one_way_ledges.get_used_cells().is_empty():
		# Elevated one-way alcove for FairyArchExit (x=724, y=160) so main floor (y=224) stays clear to ExitToCavern1.
		TileKit.place_one_way_ledge(one_way_ledges, 40, 42, 12)
		TileKit.place_one_way_ledge(one_way_ledges, 43, 47, 10)

	if pink_cloud_tiles != null and pink_cloud_tiles.get_used_cells().is_empty():
		# Sky lane (REQ-15). On-ramp row 4 (y=64), the lowest cloud: 96px above the y=160 alcove ledge.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 42, 47, 4)
		# Skylight landing (y=-32): from_cavern_5 spawn, SkyReturnArch + ExitToCavern5.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 38, 46, -2)
		# Pegasus's cloud (cols 37..41, y=-112, REQ-31-F0): 80px above the landing, within Double Jump reach
		# (~110px), and high enough that the hat-flight cutscene doesn't crowd him. His feed area stays clear of
		# Lily on the landing cloud, and his prompt stays above the arch's.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 37, 41, -7)
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 26, 33, -3)
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 14, 21, -2)
		# Exit cloud (y=-48) at the left edge: sky_from_room_4 spawn, leads into Room 4's sky.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 0, 9, -3)
