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
@onready var hint_root: Control = $HintRoot
@onready var hint_panel: PanelContainer = $HintRoot/HintPanel
@onready var hint_label: Label = $HintRoot/HintPanel/HintLabel


func _ready() -> void:
	_build_tile_layers()
	if hint_root != null:
		hint_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if hint_panel != null:
			hint_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		hint_label.text = Loc.tr_safe("ROOM2_HINT")


func _process(_delta: float) -> void:
	if hint_root != null:
		var p := _get_active_player()
		hint_root.visible = (p == null or p.input_enabled)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	if not GameState.room2_tutorial_played and world != null and world.has_method("show_dialogue"):
		GameState.room2_tutorial_played = true
		player.set_input_enabled(false)
		world.call_deferred("show_dialogue", TUTORIAL_DIALOGUE_KEYS)


func _build_tile_layers() -> void:
	if solid_tiles.tile_set == null:
		solid_tiles.tile_set = _create_glade_tileset(1, false)
	if one_way_ledges.tile_set == null:
		one_way_ledges.tile_set = _create_glade_tileset(64, true)

	if solid_tiles.get_used_cells().is_empty():
		# Main glade floor: cols 0..39, grass top at row 14 (y=224).
		for x in range(0, 40):
			var top_atlas := Vector2i(14, 4)
			var fill_atlas := Vector2i(14, 5)
			if x == 0:
				top_atlas = Vector2i(13, 4)
				fill_atlas = Vector2i(13, 5)
			elif x == 39:
				top_atlas = Vector2i(15, 4)
				fill_atlas = Vector2i(15, 5)
			solid_tiles.set_cell(Vector2i(x, 14), 0, top_atlas)
			solid_tiles.set_cell(Vector2i(x, 15), 0, fill_atlas)
			solid_tiles.set_cell(Vector2i(x, 16), 0, Vector2i(14, 6))

		# Left doorway lintel (col 0, rows 0..10); rows 11..13 open for ExitToRoom1.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Lower-right cave roof (cols 30..39 => x=480..640, row 10 => y=160..176).
		# CrackedWall stands directly beneath col 30 at x=488, y=176..224 so it cannot be jumped over.
		for x in range(30, 40):
			var atlas := Vector2i(14, 4)
			if x == 30:
				atlas = Vector2i(13, 4)
			elif x == 39:
				atlas = Vector2i(15, 4)
			solid_tiles.set_cell(Vector2i(x, 10), 0, atlas)

		# Cave back wall (col 39, rows 11..13) seals the alcove until Story 3 connects Room 5.
		for y in range(11, 14):
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

		# Top-right doorway lintel (col 39, rows 0..6); rows 7..9 (y=112..160) open for ExitToRoom3.
		for y in range(0, 7):
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

		# Upper stone arch directly above MoonWall (col 35, rows 0..6 => y=0..112) so it cannot be jumped over.
		for y in range(0, 7):
			solid_tiles.set_cell(Vector2i(35, y), 0, Vector2i(14, 5))

	if one_way_ledges.get_used_cells().is_empty():
		# High one-way ledge (cols 21..29 => x=336..480, y=160, 64px above floor) — too tall for a floor jump (~57px),
		# so Lily pushes StarBlock1 underneath and uses it as a stepping platform to reach the upper MoonButton/MoonWall puzzle.
		_place_one_way_ledge(one_way_ledges, 21, 29, 10)
		one_way_ledges.set_cell(Vector2i(29, 10), 0, Vector2i(14, 3))
