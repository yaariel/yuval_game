class_name Cavern5
extends RoomBase
## Crystal Caverns 5: Skylight Ascent Shaft (REQ-15). A vertical one-way-ledge climb that teaches
## Double Jump & Glide (96px steps need the mid-air second jump) up the blasted skylight, ending at
## ExitToRoom1Sky which lands Lily on Room 1's walkable Pinkish Cloud Platform.

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var hint_sign: Signpost = get_node_or_null("FlightHintSign") as Signpost


func _ready() -> void:
	_build_tile_layers()


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if hint_sign != null:
		hint_sign.bind_world(world)


func _build_tile_layers() -> void:
	_ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		# The floor has a hole (cols 12..18) that ExitToCavern4 spans completely: dropping through it
		# returns Lily to Cavern 4's skylight. Side walls and the ceiling gap (row -15, cols 12..18, spanned
		# by ExitToRoom1Sky) are otherwise sealed.
		_place_floor_span(solid_tiles, 0, 11, 14)
		_place_floor_span(solid_tiles, 19, 29, 14)
		for y in range(-14, 14):
			solid_tiles.set_cell(Vector2i(0, y), 0, TILE_CAVERN_LEFT)
			solid_tiles.set_cell(Vector2i(29, y), 0, TILE_CAVERN_RIGHT)
		for x in range(0, 30):
			if x < 12 or x > 18:
				solid_tiles.set_cell(Vector2i(x, -15), 0, TILE_CAVERN_MID)

	if one_way_was_empty:
		# Two single-jump steps (48px), then three 96px steps that need Double Jump, then a final 48px step.
		_place_one_way_ledge(one_way_ledges, 4, 8, 11)
		_place_one_way_ledge(one_way_ledges, 12, 16, 8)
		_place_one_way_ledge(one_way_ledges, 20, 24, 2)
		_place_one_way_ledge(one_way_ledges, 12, 16, -4)
		_place_one_way_ledge(one_way_ledges, 4, 8, -10)
		_place_one_way_ledge(one_way_ledges, 12, 18, -12)
