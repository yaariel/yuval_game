class_name Room2
extends RoomBase
## Room 2: Star Block Tutorial & Cracked Crystal Cave preview (REQ-03, REQ-04, REQ-05).
## Teaches pushing/pulling StarBlocks, Reset Chime (R), locking a permanent MoonButton,
## shows the CrackedWall sealing the lower-right cave (leading to Room 5 in Story 3),
## and guides Lily up platforms over the cave roof to the top-right exit into Room 3.

const TUTORIAL_DIALOGUE_KEYS: Array[String] = [
	"ROOM2_TUTORIAL_1",
	"ROOM2_TUTORIAL_2",
]

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var pink_cloud_tiles: TileMapLayer = get_node_or_null("PinkCloudTiles") as TileMapLayer
@onready var tutorial_sign: Signpost = $TutorialSign


func _ready() -> void:
	_build_tile_layers()
	if tutorial_sign != null:
		tutorial_sign.dialogue_keys = TUTORIAL_DIALOGUE_KEYS


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	if tutorial_sign != null:
		tutorial_sign.bind_world(world)
	if not GameState.room2_tutorial_played and world != null:
		GameState.room2_tutorial_played = true
		player.set_input_enabled(false)
		world.show_dialogue.call_deferred(TUTORIAL_DIALOGUE_KEYS)


func _build_tile_layers() -> void:
	TileKit.ensure_glade_tilesets(solid_tiles, one_way_ledges)
	TileKit.ensure_pink_cloud_tileset(pink_cloud_tiles)

	if solid_tiles.get_used_cells().is_empty():
		# Main glade floor: cols 0..39, grass top at row 14 (y=224). Left side is open to Room 1.
		TileKit.place_floor_span(solid_tiles, 0, 39, 14)

		# Lower-right cave roof (cols 30..39 => x=480..640, row 10 => y=160..176).
		# CrackedWall stands directly beneath col 30 at x=488, y=176..224 so it cannot be jumped over.
		TileKit.place_solid_platform(solid_tiles, 30, 39, 10)

		# Cave back wall (col 39, rows 11..13) seals the alcove; top-right above cave roof is open to Room 3.
		TileKit.fill_column(solid_tiles, 39, 11, 14, TileKit.DIRT_RIGHT)

		# Upper stone arch directly above MoonWall (col 35, rows 3..6 => y=48..112) so it cannot be jumped over:
		# its top stays 39px above the 87 peak from StarBlock2 pushed onto the roof at MoonButton1.
		TileKit.fill_column(solid_tiles, 35, 3, 7)

	if one_way_ledges.get_used_cells().is_empty():
		# High one-way ledge (cols 21..29 => x=336..480, y=160, 64px above floor) — too tall for a floor jump (~57px),
		# so Lily pushes StarBlock1 underneath and uses it as a stepping platform to reach the upper MoonButton/MoonWall puzzle.
		TileKit.place_one_way_ledge(one_way_ledges, 21, 29, 10)
		one_way_ledges.set_cell(Vector2i(29, 10), 0, TileKit.LEDGE_MID)

	if pink_cloud_tiles != null and pink_cloud_tiles.get_used_cells().is_empty():
		# Sky lane (REQ-15). On-ramp row 4 (y=64), the lowest cloud: 96px above the y=160 ledge/roof
		# and 80px above StarBlock2's top (y=144).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 22, 27, 4)
		# Mid cloud (y=-32).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 18, 26, -2)
		# Chest cloud (y=-128) holding CloudyPeaksChest: 80px above the arrival cloud and 96px above the mid
		# cloud, out of single-jump reach (~57px) but within Double Jump reach (~110px).
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 26, 30, -8)
		# Arrival cloud (y=-48) at the right edge: sky_from_room_3 spawn.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 31, 39, -3)
		# Exit cloud (y=-48) at the left edge: sky_from_room_1 spawn, leads into Room 1's sky.
		TileKit.place_pink_cloud_platform(pink_cloud_tiles, 0, 13, -3)
