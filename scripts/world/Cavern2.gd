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

	if solid_tiles.get_used_cells().is_empty():
		# Main cavern floor (cols 0..44 => x=0..720, top y=224).
		_place_floor_span(solid_tiles, 0, 44, 14)

		# Solid cavern ceiling (row 0, cols 0..44).
		for x in range(0, 45):
			solid_tiles.set_cell(Vector2i(x, 0), 0, Vector2i(14, 5))

		# Left doorway lintel into Cavern 1 (col 0, rows 1..10); rows 11..13 open.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Right doorway lintel into Cavern 3 (col 44, rows 1..10); rows 11..13 open.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(44, y), 0, Vector2i(15, 5))

		# Lintel above Cavern2CrackedWall (col 10, rows 1..10); rows 11..13 occupied by CrackedWall.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(10, y), 0, Vector2i(14, 5))

		# Upper mid-cavern chest balcony (row 8 => y=128, cols 20..33 => x=320..544).
		# Cols 34..35 stay open as an always-open one-way drop back down to the main hall (y=224).
		_place_solid_platform(solid_tiles, 20, 33, 8)

		# Lintel above SunDoorChest on upper balcony (col 26, rows 1..4); rows 5..7 occupied by SunDoorChest.
		for y in range(1, 5):
			solid_tiles.set_cell(Vector2i(26, y), 0, Vector2i(14, 5))

		# SunDoorExit divider wall at col 38 (x=608..624):
		# rows 1..4 solid, rows 5..7 open for right-to-left one-way return drop,
		# rows 8..10 solid lintel above SunDoorExit (rows 11..13 occupied by SunDoorExit).
		for y in range(1, 5):
			solid_tiles.set_cell(Vector2i(38, y), 0, Vector2i(14, 5))
		for y in range(8, 11):
			solid_tiles.set_cell(Vector2i(38, y), 0, Vector2i(14, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# Step-up ledge to reach MirrorToggle (row 11) and upper chest balcony (row 8).
		_place_one_way_ledge(one_way_ledges, 13, 17, 12)
		_place_one_way_ledge(one_way_ledges, 13, 16, 9)

		# Always-open right-side one-way step-ups behind SunDoorExit (return path to left).
		_place_one_way_ledge(one_way_ledges, 40, 42, 11)
		_place_one_way_ledge(one_way_ledges, 39, 41, 8)
