class_name Room1
extends RoomBase
## Room 1: Sunlit Glade — cozy intro dialogue, Enchanted Lake & Castle vista,
## forgiving jump ledges, Dress-Up Mirror, and right doorway to Room 2 (REQ-01, REQ-02, REQ-11).

const INTRO_KEYS: Array[String] = [
	"INTRO_1",
	"INTRO_2",
	"INTRO_3",
	"INTRO_4",
	"INTRO_5",
	"INTRO_6",
]

var _player_at_arch: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var pink_cloud_tiles: TileMapLayer = get_node_or_null("PinkCloudTiles") as TileMapLayer
@onready var cloudy_peaks_sign: Signpost = get_node_or_null("CloudyPeaksSign") as Signpost
@onready var flower_pier: Signpost = get_node_or_null("FlowerPier") as Signpost
@onready var fairy_arch_glow: Polygon2D = get_node_or_null("FairyArchLandmark/ArchPortalGlow") as Polygon2D
@onready var fairy_arch_sparkles: CPUParticles2D = get_node_or_null("FairyArchLandmark/ArchSparkles") as CPUParticles2D
@onready var fairy_arch_return_area: Area2D = get_node_or_null("FairyArchLandmark/ReturnArea") as Area2D
@onready var fairy_arch_prompt_root: Control = get_node_or_null("FairyArchLandmark/PromptRoot") as Control
@onready var fairy_arch_prompt_panel: PanelContainer = get_node_or_null("FairyArchLandmark/PromptRoot/PromptPanel") as PanelContainer
@onready var fairy_arch_prompt_label: Label = get_node_or_null("FairyArchLandmark/PromptRoot/PromptPanel/PromptLabel") as Label


func _ready() -> void:
	_build_tile_layers()
	_sync_fairy_arch()
	Loc.configure_world_prompt(fairy_arch_prompt_root, fairy_arch_prompt_panel, fairy_arch_prompt_label, "FAIRY_ARCH_RETURN_PROMPT", false)
	if fairy_arch_return_area != null:
		fairy_arch_return_area.body_entered.connect(_on_arch_return_entered)
		fairy_arch_return_area.body_exited.connect(_on_arch_return_exited)
	_hide_signpost_art(flower_pier)
	_clamp_sign_prompt_inside_bounds(flower_pier)
	_clamp_sign_prompt_inside_bounds(cloudy_peaks_sign)


## The pier's own visuals are the dock; the signpost stays as an invisible interaction trigger.
func _hide_signpost_art(sign_node: Signpost) -> void:
	if sign_node == null:
		return
	for part in ["Post", "Board", "Emblem"]:
		var node := sign_node.get_node_or_null(part) as CanvasItem
		if node != null:
			node.visible = false


func _clamp_sign_prompt_inside_bounds(sign_node: Signpost) -> void:
	if sign_node == null or sign_node.prompt_root == null:
		return
	var pr := sign_node.prompt_root
	var left_world := sign_node.global_position.x + pr.offset_left
	if left_world < float(camera_bounds.position.x) + 4.0:
		var shift := (float(camera_bounds.position.x) + 4.0) - left_world
		pr.offset_left += shift
		pr.offset_right += shift
	var top_world := sign_node.global_position.y + pr.offset_top
	if top_world < float(camera_bounds.position.y) + 4.0:
		var shift_y := (float(camera_bounds.position.y) + 4.0) - top_world
		pr.offset_top += shift_y
		pr.offset_bottom += shift_y


func _sync_fairy_arch() -> void:
	var lit := GameState.fairy_arch_unlocked
	# The whole arch stays hidden until Cavern 1 or Room 5's fairy arch unlocks it.
	var landmark := get_node_or_null("FairyArchLandmark") as Node2D
	if landmark != null:
		landmark.visible = lit
	if fairy_arch_glow != null:
		fairy_arch_glow.visible = lit
	if fairy_arch_sparkles != null:
		fairy_arch_sparkles.emitting = lit


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	_sync_fairy_arch()
	if cloudy_peaks_sign != null:
		cloudy_peaks_sign.bind_world(world)
	if flower_pier != null:
		flower_pier.bind_world(world)
	if not GameState.intro_played and world != null:
		GameState.intro_played = true
		player.set_input_enabled(false)
		world.show_dialogue.call_deferred(INTRO_KEYS)


func _process(_delta: float) -> void:
	if _player_at_arch != null and not is_instance_valid(_player_at_arch):
		_player_at_arch = null
	if fairy_arch_prompt_root != null:
		fairy_arch_prompt_root.visible = _can_use_fairy_arch_return()


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_arch != null and not is_instance_valid(_player_at_arch):
		_player_at_arch = null
	if not _can_use_fairy_arch_return():
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		use_fairy_arch_return()


func use_fairy_arch_return() -> bool:
	if not GameState.fairy_arch_unlocked or _world == null:
		return false
	if _world.request_transition(RoomGraph.get_scene_path("room_5"), "from_fairy_arch"):
		SfxPlayer.play("teleport")
		return true
	return false


func _can_use_fairy_arch_return() -> bool:
	return (
		GameState.fairy_arch_unlocked
		and _player_at_arch != null
		and is_instance_valid(_player_at_arch)
		and _player_at_arch.input_enabled
		and _player_at_arch.state == Player.State.IDLE_RUN
		and not World.is_paused_in_tree(get_tree())
	)


func _on_arch_return_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_arch = body as Player


func _on_arch_return_exited(body: Node2D) -> void:
	if body == _player_at_arch:
		_player_at_arch = null


func _build_tile_layers() -> void:
	TileKit.ensure_glade_tilesets(solid_tiles, one_way_ledges)
	TileKit.ensure_pink_cloud_tileset(pink_cloud_tiles)

	if solid_tiles.get_used_cells().is_empty():
		# Main glade floor: cols 0..39, grass top at row 14 (y=224), dirt at rows 15..16.
		TileKit.place_floor_span(solid_tiles, 0, 39, 14)

		# Full-height left border wall (col 0, rows -12..13); right side is open to Room 2.
		TileKit.fill_column(solid_tiles, 0, -12, 14, TileKit.DIRT_LEFT)

	if one_way_ledges.get_used_cells().is_empty():
		# One-way jump-up ledges (layer 7) for testing forgiving platforming (REQ-02).
		TileKit.place_one_way_ledge(one_way_ledges, 17, 21, 11)
		TileKit.place_one_way_ledge(one_way_ledges, 23, 27, 8)
		TileKit.place_one_way_ledge(one_way_ledges, 30, 34, 11)

	if pink_cloud_tiles != null and pink_cloud_tiles.get_used_cells().is_empty():
		# Lowest pink cloud at row 2 (y=32), 96px above row 8 (y=128) ledge:
		# unreachable without Double Jump (REQ-15-F1) and reachable in 2 seconds once flight unlocks (REQ-15).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 22, 28, 2)
		# Right upper pink cloud (row -4 => y=-64): end of the sky lane from Room 2 (sky_from_room_2 spawn).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 31, 39, -4)
		# Mid-left stepping pink cloud (row -4 => y=-64) toward Cloudy Peaks.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 12, 18, -4)
		# Center-high canopy cloud (row -9 => y=-144).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 22, 27, -9)
		# Top-left Cloudy Peaks vista terrace (row -9 => y=-144): CloudyPeaksSign, the sky lane's last cloud.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 2, 10, -9)
