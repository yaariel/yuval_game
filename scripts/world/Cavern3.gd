class_name Cavern3
extends RoomBase
## Crystal Caverns 3: Star & Sun Crossing (REQ-07, REQ-09, REQ-10, REQ-10-F1, INV-4).
## Combines a StarBlock -> MoonButton light-clearing circuit (passing through a one-way ledge),
## a MoonWall + CrystalMirror -> SunCrystal -> SunDoor gate that is R-proof by construction,
## and a spoiler-free Cavern 4 preview arch at the right boundary.

signal preview_sign_read

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var preview_sign: Signpost = $Cavern4PreviewSign


func _ready() -> void:
	_build_tile_layers()
	if preview_sign != null:
		preview_sign.interacted.connect(_on_preview_sign_interacted)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	if preview_sign != null:
		preview_sign.bind_world(world)


func read_preview_sign() -> void:
	if preview_sign != null:
		preview_sign.trigger_read()


func _on_preview_sign_interacted() -> void:
	preview_sign_read.emit()


func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		_place_cavern_shell(solid_tiles, 43, true, false)

		# Lintel above MoonWall (col 29, rows 1..10); rows 11..13 occupied by MoonWall.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(29, y), 0, TILE_CAVERN_MID)

		# SunDoorC3 divider wall at col 33 with always-open right-side one-way return ledges.
		_place_sun_door_return_wall(solid_tiles, one_way_ledges, 33, 35, 37, 34, 36)

	if one_way_was_empty:
		# Step-up ledge to reach the StarBlock / MoonButton one-way bridge (row 10 => y=160).
		_place_one_way_ledge(one_way_ledges, 7, 9, 12)
		# One-way bridge crossed vertically by CrossingEmitter (col 15): StarBlock blocks beam until pinned on MoonButton1!
		_place_one_way_ledge(one_way_ledges, 10, 22, 10)
