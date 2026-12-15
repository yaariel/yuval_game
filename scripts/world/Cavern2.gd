class_name Cavern2
extends RoomBase
## Crystal Caverns 2: Shattered Prism Hall (REQ-08, REQ-09, REQ-10, REQ-10-F1).
## Combines a beam-blocking CrackedWall, a two-SunDoor CrystalMirror toggle with always-open
## one-way return drops, and the mid-cavern Crystal Palette dress-up reward chest.

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges


func _ready() -> void:
	_build_tile_layers()


func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		_place_cavern_shell(solid_tiles, 45, true, true)

		# Lintel above Cavern2CrackedWall (col 10, rows 1..10); rows 11..13 occupied by CrackedWall.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(10, y), 0, TILE_CAVERN_MID)

		# Upper mid-cavern chest balcony (row 8 => y=128, cols 20..33 => x=320..544).
		# Cols 34..35 stay open as an always-open one-way drop back down to the main hall (y=224).
		_place_solid_platform(solid_tiles, 20, 33, 8)

		# Lintel above SunDoorChest on upper balcony (col 26, rows 1..4); rows 5..7 occupied by SunDoorChest.
		for y in range(1, 5):
			solid_tiles.set_cell(Vector2i(26, y), 0, TILE_CAVERN_MID)

		# Solid ceiling baffle (col 36, rows 1..9) prevents jumping/air-dashing horizontally from the
		# upper balcony (row 8) into SunDoorExit's return gap (col 38, rows 5..7), while leaving
		# col 37 open for dropping from the return gap and rows 10..13 open along the main hall floor.
		for y in range(1, 10):
			solid_tiles.set_cell(Vector2i(36, y), 0, TILE_CAVERN_MID)

		# SunDoorExit divider wall at col 38 with always-open right-side one-way return ledges.
		_place_sun_door_return_wall(solid_tiles, one_way_ledges, 38, 40, 42, 39, 41)

	if one_way_was_empty:
		# Step-up ledges to reach MirrorToggle (row 11) and upper chest balcony (row 8).
		_place_one_way_ledge(one_way_ledges, 13, 17, 12)
		_place_one_way_ledge(one_way_ledges, 13, 16, 9)
