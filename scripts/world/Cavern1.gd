class_name Cavern1
extends RoomBase
## Crystal Caverns 1: Crystal Threshold (REQ-07, REQ-08, REQ-09, REQ-10, REQ-10-F1).
## Introduces pass-through rainbow beams (across a one-way ledge and entry walkway),
## a high ceiling flight-tease chest, and the first Unicorn-Dash CrystalMirror -> SunCrystal -> SunDoor circuit.

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges


func _ready() -> void:
	_build_tile_layers()


func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		# Main cavern floor (cols 0..39 => x=0..640, top y=224).
		_place_floor_span(solid_tiles, 0, 39, 14)

		# Solid cavern ceiling (row 0, cols 0..39).
		for x in range(0, 40):
			solid_tiles.set_cell(Vector2i(x, 0), 0, Vector2i(14, 5))

		# Left doorway lintel into Room 5 (col 0, rows 1..10); rows 11..13 open.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Right doorway lintel into Cavern 2 (col 39, rows 1..10); rows 11..13 open.
		for y in range(1, 11):
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

		# High ceiling flight-tease chest alcove (row 5 => y=80, cols 11..15 => x=176..256).
		# 144px above floor (96px above entry one-way ledge) — unreachable until Double Jump & Glide.
		_place_solid_platform(solid_tiles, 11, 15, 5)

		# SunDoor1 divider wall at col 31 (x=496..512):
		# rows 1..4 solid above return passage, rows 5..7 open for right-to-left one-way return drop,
		# rows 8..10 solid lintel above SunDoor1 (rows 11..13 occupied by SunDoor1).
		for y in range(1, 5):
			solid_tiles.set_cell(Vector2i(31, y), 0, Vector2i(14, 5))
		for y in range(8, 11):
			solid_tiles.set_cell(Vector2i(31, y), 0, Vector2i(14, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# Entry one-way ledge crossed vertically by EntryEmitter (col 7) to demonstrate pass-through.
		_place_one_way_ledge(one_way_ledges, 5, 9, 11)

		# Always-open right-side one-way step-ups behind SunDoor1 (return path to left).
		_place_one_way_ledge(one_way_ledges, 33, 36, 11)
		_place_one_way_ledge(one_way_ledges, 32, 35, 8)
