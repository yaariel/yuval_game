class_name Room5
extends RoomBase
## Room 5: Dash Practice & Crystal Caverns Entry (REQ-09, INV-1, INV-3).
## Entry from Room 4 on the left, wide air-dash gap over a soft puff-cloud catch,
## practice CrackedWalls, an elevated interactive Fairy Arch portal to Room 1,
## and the right doorway into Crystal Caverns 1.

signal puff_cloud_caught
signal fairy_arch_entered

var _world: Node = null
var _player_at_arch: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var puff_cloud_catch: Area2D = $PuffCloudCatch
@onready var fairy_arch_area: Area2D = $FairyArchVisual/PortalArea
@onready var arch_prompt_root: Control = $FairyArchVisual/PromptRoot
@onready var arch_prompt_panel: PanelContainer = $FairyArchVisual/PromptRoot/PromptPanel
@onready var arch_prompt_label: Label = $FairyArchVisual/PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(arch_prompt_root, arch_prompt_panel, arch_prompt_label, "FAIRY_ARCH_PROMPT", false)
	if puff_cloud_catch != null:
		puff_cloud_catch.body_entered.connect(_on_puff_cloud_body_entered)
	if fairy_arch_area != null:
		fairy_arch_area.body_entered.connect(_on_arch_body_entered)
		fairy_arch_area.body_exited.connect(_on_arch_body_exited)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world


func _process(_delta: float) -> void:
	if _player_at_arch != null and not is_instance_valid(_player_at_arch):
		_player_at_arch = null
	if arch_prompt_root != null:
		arch_prompt_root.visible = _can_use_fairy_arch()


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
	if _world == null or not _world.has_method("request_transition"):
		return false
	if _world.request_transition("res://scenes/world/Room1.tscn", "from_fairy_arch"):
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
	_ensure_glade_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		# Left starting ledge (cols 0..10 => x=0..176).
		_place_floor_span(solid_tiles, 0, 10, 14)

		# Wide air-dash gap: cols 11..16 (x=176..272, 96px tile gap / ~86px edge-to-edge).
		# Landing + practice + Crystal Caverns threshold (cols 17..49 => x=272..800).
		_place_floor_span(solid_tiles, 17, 49, 14)

		# Left doorway lintel (col 0, rows 0..10); rows 11..13 open for ExitToRoom4.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Stone lintels directly above PracticeWall1 (col 23..24) & PracticeWall2 (col 31..32) so Lily dashes through.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(23, y), 0, Vector2i(14, 5))
			solid_tiles.set_cell(Vector2i(31, y), 0, Vector2i(14, 5))

		# Right doorway lintel into Crystal Caverns 1 (col 49, rows 0..10); rows 11..13 open for ExitToCavern1.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(49, y), 0, Vector2i(15, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# Elevated one-way alcove for FairyArchExit (x=724, y=160) so main floor (y=224) stays clear to ExitToCavern1.
		_place_one_way_ledge(one_way_ledges, 40, 42, 12)
		_place_one_way_ledge(one_way_ledges, 43, 47, 10)
