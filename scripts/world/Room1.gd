class_name Room1
extends RoomBase
## Room 1: Sunlit Glade — cozy intro dialogue, Enchanted Lake & Castle vista,
## forgiving jump ledges, Dress-Up Mirror, and right doorway to Room 2 (REQ-01, REQ-02, REQ-11).

const INTRO_KEYS: Array[String] = [
	"INTRO_1",
	"INTRO_2",
	"INTRO_3",
	"INTRO_4",
	"INTRO_5",
	"INTRO_6",
]

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var fairy_arch_glow: Polygon2D = get_node_or_null("FairyArchLandmark/ArchPortalGlow") as Polygon2D
@onready var fairy_arch_sparkles: CPUParticles2D = get_node_or_null("FairyArchLandmark/ArchSparkles") as CPUParticles2D


func _ready() -> void:
	_build_tile_layers()
	_sync_fairy_arch()


func _sync_fairy_arch() -> void:
	var lit := GameState.fairy_arch_unlocked
	if fairy_arch_glow != null:
		fairy_arch_glow.visible = lit
	if fairy_arch_sparkles != null:
		fairy_arch_sparkles.emitting = lit


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	if not GameState.intro_played and world.has_method("show_dialogue"):
		GameState.intro_played = true
		player.set_input_enabled(false)
		world.call_deferred("show_dialogue", INTRO_KEYS)


func _build_tile_layers() -> void:
	_ensure_glade_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		# Main glade floor: cols 0..39, grass top at row 14 (y=224), dirt at rows 15..16.
		_place_floor_span(solid_tiles, 0, 39, 14)

		# Full-height left border wall (col 0, rows 0..13) and right archway lintel (col 39, rows 0..10).
		# Rows 11..13 at col 39 stay open as the doorway into Room 2.
		for y in range(0, 14):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# One-way jump-up ledges (layer 7) for testing forgiving platforming (REQ-02).
		_place_one_way_ledge(one_way_ledges, 17, 21, 11)
		_place_one_way_ledge(one_way_ledges, 23, 27, 8)
		_place_one_way_ledge(one_way_ledges, 30, 34, 11)
