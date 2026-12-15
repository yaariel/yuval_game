class_name Cavern3
extends RoomBase
## Crystal Caverns 3: Star & Sun Crossing (REQ-07, REQ-09, REQ-10, REQ-10-F1, INV-4).
## Combines a StarBlock -> MoonButton light-clearing circuit (passing through a one-way ledge),
## a MoonWall + CrystalMirror -> SunCrystal -> SunDoor gate that is R-proof by construction,
## and a spoiler-free Cavern 4 preview arch at the right boundary.

signal preview_sign_read

var _world: Node = null
var _player_at_sign: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var preview_sign: Area2D = $Cavern4PreviewSign
@onready var sign_prompt_root: Control = $Cavern4PreviewSign/PromptRoot
@onready var sign_prompt_panel: PanelContainer = $Cavern4PreviewSign/PromptRoot/PromptPanel
@onready var sign_prompt_label: Label = $Cavern4PreviewSign/PromptRoot/PromptPanel/PromptLabel


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(sign_prompt_root, sign_prompt_panel, sign_prompt_label, "CAVERN4_PREVIEW_PROMPT", false)
	if preview_sign != null:
		preview_sign.body_entered.connect(_on_sign_body_entered)
		preview_sign.body_exited.connect(_on_sign_body_exited)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world


func _process(_delta: float) -> void:
	if _player_at_sign != null and not is_instance_valid(_player_at_sign):
		_player_at_sign = null
	if sign_prompt_root != null:
		sign_prompt_root.visible = _is_player_ready_for_sign(_player_at_sign)


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_sign != null and not is_instance_valid(_player_at_sign):
		_player_at_sign = null
	if not _is_player_ready_for_sign(_player_at_sign):
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		read_preview_sign()


func read_preview_sign() -> void:
	preview_sign_read.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["CAVERN4_PREVIEW_SIGN"]
		_world.show_dialogue(lines)


func _on_sign_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_sign = body as Player


func _on_sign_body_exited(body: Node2D) -> void:
	if body == _player_at_sign:
		_player_at_sign = null


func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		_place_cavern_shell(solid_tiles, 43, true, false)

		# Lintel above MoonWall (col 29, rows 1..10); rows 11..13 occupied by MoonWall.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(29, y), 0, TILE_CAVERN_MID)

		# SunDoorC3 divider wall at col 33 with always-open right-side one-way return ledges.
		_place_sun_door_return_wall(solid_tiles, one_way_ledges, 33, 35, 37, 34, 36)

	if one_way_ledges.get_used_cells().size() <= 6:
		# Step-up ledge to reach the StarBlock / MoonButton one-way bridge (row 10 => y=160).
		_place_one_way_ledge(one_way_ledges, 7, 9, 12)
		# One-way bridge crossed vertically by CrossingEmitter (col 15): StarBlock blocks beam until pinned on MoonButton1!
		_place_one_way_ledge(one_way_ledges, 10, 22, 10)
