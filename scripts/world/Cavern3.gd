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
	if sign_prompt_root != null:
		sign_prompt_root.visible = _player_at_sign != null and _player_at_sign.input_enabled and _player_at_sign.state == Player.State.IDLE_RUN


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_sign == null or not _player_at_sign.input_enabled or _player_at_sign.state != Player.State.IDLE_RUN:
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
		# Main cavern floor (cols 0..42 => x=0..688, top y=224).
		_place_floor_span(solid_tiles, 0, 42, 14)

		# Solid cavern ceiling (row 0, cols 0..42).
		for x in range(0, 43):
			solid_tiles.set_cell(Vector2i(x, 0), 0, Vector2i(14, 5))

		# Left doorway lintel into Cavern 2 (col 0, rows 1..10); rows 11..13 open.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Lintel above MoonWall (col 29, rows 1..10); rows 11..13 occupied by MoonWall.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(29, y), 0, Vector2i(14, 5))

		# SunDoorC3 divider wall at col 33 (x=528..544):
		# rows 1..4 solid, rows 5..7 open for right-to-left one-way return drop,
		# rows 8..10 solid lintel above SunDoorC3 (rows 11..13 occupied by SunDoorC3).
		for y in range(1, 5):
			solid_tiles.set_cell(Vector2i(33, y), 0, Vector2i(14, 5))
		for y in range(8, 11):
			solid_tiles.set_cell(Vector2i(33, y), 0, Vector2i(14, 5))

		# Sealed right preview boundary wall (col 42, rows 1..13) awaiting Story 3 Cavern 4.
		for y in range(1, 14):
			solid_tiles.set_cell(Vector2i(42, y), 0, Vector2i(15, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# Step-up ledge to reach the StarBlock / MoonButton one-way bridge (row 10 => y=160).
		_place_one_way_ledge(one_way_ledges, 7, 9, 12)
		# One-way bridge crossed vertically by CrossingEmitter (col 15): StarBlock blocks beam until pinned on MoonButton1!
		_place_one_way_ledge(one_way_ledges, 10, 22, 10)

		# Always-open right-side one-way step-ups behind SunDoorC3 (return path to left).
		_place_one_way_ledge(one_way_ledges, 35, 37, 11)
		_place_one_way_ledge(one_way_ledges, 34, 36, 8)
