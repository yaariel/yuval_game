class_name Cavern5
extends RoomBase
## Crystal Caverns 5: Skylight Ascent Shaft (REQ-15). A vertical one-way-ledge climb that teaches
## Double Jump & Glide (96px steps need the mid-air second jump) up the blasted skylight, ending at
## ExitToRoom5Sky which lands Lily on Room 5's walkable Pinkish Cloud Platform, the start of the glade sky lane.

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var hint_sign: Signpost = get_node_or_null("FlightHintSign") as Signpost
@onready var pegasus_beam: RainbowBeam = get_node_or_null("CavernBackdrop/PegasusBeam") as RainbowBeam


func _ready() -> void:
	_build_tile_layers()
	# Pegasus's rainbow runs up the shaft only until he has gone outside to Room 5's clouds.
	if pegasus_beam != null:
		pegasus_beam.visible = not GameState.glade_hat_flight_played


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if hint_sign != null:
		hint_sign.bind_world(world)


func _build_tile_layers() -> void:
	TileKit.ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		# The floor has a hole (cols 12..18) that ExitToCavern4 spans completely: dropping through it
		# returns Lily to Cavern 4's skylight. Side walls and the ceiling gap (row -15, cols 12..18, spanned
		# by ExitToRoom5Sky) are otherwise sealed.
		TileKit.place_floor_span(solid_tiles, 0, 11, 14)
		TileKit.place_floor_span(solid_tiles, 19, 29, 14)
		TileKit.fill_column(solid_tiles, 0, -14, 14, TileKit.DIRT_LEFT)
		TileKit.fill_column(solid_tiles, 29, -14, 14, TileKit.DIRT_RIGHT)
		for x in range(0, 30):
			if x < 12 or x > 18:
				solid_tiles.set_cell(Vector2i(x, -15), 0, TileKit.DIRT_MID)

	if one_way_was_empty:
		# Two single-jump steps (48px), then three 96px steps that need Double Jump, then a final 48px step.
		TileKit.place_one_way_ledge(one_way_ledges, 4, 8, 11)
		TileKit.place_one_way_ledge(one_way_ledges, 12, 16, 8)
		TileKit.place_one_way_ledge(one_way_ledges, 20, 24, 2)
		TileKit.place_one_way_ledge(one_way_ledges, 12, 16, -4)
		TileKit.place_one_way_ledge(one_way_ledges, 4, 8, -10)
		TileKit.place_one_way_ledge(one_way_ledges, 12, 18, -12)
