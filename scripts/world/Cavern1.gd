class_name Cavern1
extends RoomBase
## Crystal Caverns 1: Crystal Threshold (REQ-07, REQ-08, REQ-09, REQ-10, REQ-10-F1).
## Introduces pass-through rainbow beams (across a one-way ledge and entry walkway),
## a high ceiling flight-tease chest, and the first Unicorn-Dash CrystalMirror -> SunCrystal -> SunDoor circuit.

const TUTORIAL_DIALOGUE_KEYS: Array[String] = ["CAVERN1_TUTORIAL_1"]

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var tutorial_sign: Signpost = $TutorialSign


func _ready() -> void:
	_build_tile_layers()
	if tutorial_sign != null:
		tutorial_sign.dialogue_keys = TUTORIAL_DIALOGUE_KEYS


func on_room_entered(world: World, player: Player) -> void:
	super.on_room_entered(world, player)
	# Reaching the caverns lights Room 1's fairy arch back to Room 5.
	GameState.fairy_arch_unlocked = true
	if tutorial_sign != null:
		tutorial_sign.bind_world(world)
	if not GameState.cavern1_tutorial_played and world != null:
		GameState.cavern1_tutorial_played = true
		player.set_input_enabled(false)
		world.show_dialogue.call_deferred(TUTORIAL_DIALOGUE_KEYS)


func _build_tile_layers() -> void:
	TileKit.ensure_cavern_tilesets(solid_tiles, one_way_ledges)
	var one_way_was_empty := one_way_ledges.get_used_cells().is_empty()

	if solid_tiles.get_used_cells().is_empty():
		TileKit.place_cavern_shell(solid_tiles, 40, true, true)

		# Low 1-tile crystal plinth (col 13, row 13 => x=208..224) stops Mirror1's initial `/` reflection
		# inside the room so from_room_5 spawn (x=40) stays shimmer-free until Lily walks into EntryEmitter.
		solid_tiles.set_cell(Vector2i(13, 13), 0, TileKit.DIRT_MID)

		# High ceiling flight-tease chest alcove (row 5 => y=80, cols 11..15 => x=176..256).
		# 144px above floor (96px above entry one-way ledge) — unreachable until Double Jump & Glide.
		TileKit.place_solid_platform(solid_tiles, 11, 15, 5)

		# SunDoor1 divider wall at col 31 with always-open right-side one-way return ledges.
		TileKit.place_sun_door_return_wall(solid_tiles, one_way_ledges, 31, 33, 36, 32, 35)

	if one_way_was_empty:
		# Crystal-glass one-way ledge crossed vertically by PuzzleEmitter (col 18) above Mirror1,
		# demonstrating pass-through light on the single purposeful puzzle beam (REQ-07).
		TileKit.place_one_way_ledge(one_way_ledges, 16, 20, 11)
