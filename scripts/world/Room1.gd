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

var _world: Node = null
var _player_at_arch: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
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


func _sync_fairy_arch() -> void:
	var lit := GameState.fairy_arch_unlocked
	if fairy_arch_glow != null:
		fairy_arch_glow.visible = lit
	if fairy_arch_sparkles != null:
		fairy_arch_sparkles.emitting = lit


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world
	_sync_fairy_arch()
	if not GameState.intro_played and world.has_method("show_dialogue"):
		GameState.intro_played = true
		player.set_input_enabled(false)
		world.call_deferred("show_dialogue", INTRO_KEYS)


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
	if not GameState.fairy_arch_unlocked or _world == null or not _world.has_method("request_transition"):
		return false
	if _world.request_transition("res://scenes/world/Room5.tscn", "from_fairy_arch"):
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
	_ensure_glade_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		# Main glade floor: cols 0..39, grass top at row 14 (y=224), dirt at rows 15..16.
		_place_floor_span(solid_tiles, 0, 39, 14)

		# Full-height left border wall (col 0, rows 0..13) and right archway lintel (col 39, rows 0..10).
		# Rows 11..13 at col 39 stay open as the doorway into Room 2.
		for y in range(0, 14):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# One-way jump-up ledges (layer 7) for testing forgiving platforming (REQ-02).
		_place_one_way_ledge(one_way_ledges, 17, 21, 11)
		_place_one_way_ledge(one_way_ledges, 23, 27, 8)
		_place_one_way_ledge(one_way_ledges, 30, 34, 11)
