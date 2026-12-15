class_name RoomBase
extends Node2D
## Base class for Room1..Room5 (arch seam contract 5, AD-1).
## Each room provides named Marker2D nodes under Spawns/, optional RoomExit areas,
## shared glade tileset helpers, Reset Chime handling (REQ-04), and safe-ledge tracking (REQ-07).

signal reset_chime_triggered(reset_count: int)

const GLADE_TILES := preload("res://assets/sprites/glade_tiles.png")
const TILE_SIZE := Vector2i(16, 16)

static var _glade_tileset_cache: Dictionary = {}

@export var room_id: String = ""
@export var camera_bounds: Rect2i = Rect2i(0, 0, 640, 270)
@export var default_spawn_name: String = "start"

## Set to the room's entry spawn by World.load_room() for non-punishing hazard recovery (AD-6).
var last_safe_position: Vector2 = Vector2.ZERO
var _active_player: Player = null


func get_spawn_position(spawn_name: String) -> Vector2:
	var spawns := get_node_or_null("Spawns")
	if spawns == null:
		return Vector2.ZERO
	var marker: Marker2D = spawns.get_node_or_null(spawn_name) as Marker2D if not spawn_name.is_empty() else null
	if marker == null and not spawn_name.is_empty():
		push_warning("RoomBase '%s': spawn marker '%s' not found; falling back to default" % [room_id, spawn_name])
	if marker == null and not default_spawn_name.is_empty():
		marker = spawns.get_node_or_null(default_spawn_name) as Marker2D
	if marker == null:
		for child in spawns.get_children():
			if child is Marker2D:
				marker = child
				break
	if marker == null:
		return Vector2.ZERO
	return marker.global_position if is_inside_tree() else (spawns.position + marker.position)


func get_room_exits() -> Array[RoomExit]:
	var exits: Array[RoomExit] = []
	_collect_exits(self, exits)
	return exits


func _collect_exits(node: Node, exits: Array[RoomExit]) -> void:
	for child in node.get_children():
		if child is RoomExit:
			exits.append(child)
		_collect_exits(child, exits)


func get_star_blocks() -> Array[Node]:
	var blocks: Array[Node] = []
	_collect_star_blocks(self, blocks)
	return blocks


func _collect_star_blocks(node: Node, blocks: Array[Node]) -> void:
	for child in node.get_children():
		if child.is_in_group("star_block"):
			blocks.append(child)
		_collect_star_blocks(child, blocks)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("reset_chime") or event.is_echo():
		return
	var p := _get_active_player()
	if p == null or not p.input_enabled or p.state == Player.State.DIZZY_POOF:
		return
	var blocks := get_star_blocks()
	if blocks.is_empty():
		return
	get_viewport().set_input_as_handled()
	reset_unpinned_blocks()


## Resets every unpinned StarBlock in this room to its home_position without touching locked buttons (REQ-04).
## If Lily is standing on an unpinned StarBlock that has moved away from its pedestal,
## she performs a deterministic Star-Ride onto that block's pedestal.
func reset_unpinned_blocks() -> int:
	var p := _get_active_player()
	var ride_block: StarBlock = null
	if p != null and p.has_method("get_standing_star_block"):
		ride_block = p.get_standing_star_block()
	if p != null and p.has_method("release_grabbed_block"):
		p.release_grabbed_block(true)
	var count := 0
	var did_star_ride := false
	var ride_target := Vector2.ZERO
	for block in get_star_blocks():
		if block.has_method("reset_to_home"):
			var was_displaced := (
				block is StarBlock
				and (block as StarBlock).global_position.distance_squared_to((block as StarBlock).home_position) > 4.0
			)
			if block.reset_to_home():
				count += 1
				if block == ride_block and was_displaced:
					did_star_ride = true
					ride_target = (block as StarBlock).home_position + Vector2(0.0, -16.0)
	if did_star_ride and p != null and p.has_method("star_ride_to"):
		p.star_ride_to(ride_target)
	if count > 0:
		SfxPlayer.play("chime")
		if did_star_ride:
			SfxPlayer.play("teleport", -6.0)
	reset_chime_triggered.emit(count)
	return count


func _get_active_player() -> Player:
	if _active_player != null and is_instance_valid(_active_player):
		return _active_player
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is Player:
		_active_player = players[0] as Player
		return _active_player
	return null


## Virtual hook called by World right after placing the player in this room.
func on_room_entered(_world: Node, player: Player) -> void:
	_active_player = player


## Shared helper for ensuring solid & one-way glade tilesets are attached (cached per layer/mode).
func _ensure_glade_tilesets(solid_layer: TileMapLayer, one_way_layer: TileMapLayer, extra_solid_layer: TileMapLayer = null) -> void:
	if solid_layer != null and solid_layer.tile_set == null:
		solid_layer.tile_set = _create_glade_tileset(1, false)
	if one_way_layer != null and one_way_layer.tile_set == null:
		one_way_layer.tile_set = _create_glade_tileset(64, true)
	if extra_solid_layer != null and extra_solid_layer.tile_set == null:
		extra_solid_layer.tile_set = _create_glade_tileset(1, false)


## Shared helper for placing a 3-row solid glade floor span (grass top + dirt fill + deep earth).
func _place_floor_span(solid_layer: TileMapLayer, x_start: int, x_end: int, top_row: int = 14) -> void:
	for x in range(x_start, x_end + 1):
		var top_atlas := Vector2i(14, 4)
		var fill_atlas := Vector2i(14, 5)
		if x == x_start:
			top_atlas = Vector2i(13, 4)
			fill_atlas = Vector2i(13, 5)
		elif x == x_end:
			top_atlas = Vector2i(15, 4)
			fill_atlas = Vector2i(15, 5)
		solid_layer.set_cell(Vector2i(x, top_row), 0, top_atlas)
		solid_layer.set_cell(Vector2i(x, top_row + 1), 0, fill_atlas)
		solid_layer.set_cell(Vector2i(x, top_row + 2), 0, Vector2i(14, 6))


## Shared helper for placing a single-row solid grass-top platform/bridge.
func _place_solid_platform(solid_layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	for x in range(x_start, x_end + 1):
		var atlas := Vector2i(14, 4)
		if x == x_start:
			atlas = Vector2i(13, 4)
		elif x == x_end:
			atlas = Vector2i(15, 4)
		solid_layer.set_cell(Vector2i(x, row_y), 0, atlas)


## Shared helper for placing a one-way jump-up ledge on a TileMapLayer (layer 7).
func _place_one_way_ledge(one_way_layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	for x in range(x_start, x_end + 1):
		var atlas := Vector2i(14, 3)
		if x == x_start:
			atlas = Vector2i(13, 3)
		elif x == x_end:
			atlas = Vector2i(15, 3)
		one_way_layer.set_cell(Vector2i(x, row_y), 0, atlas)


## Shared helper for creating (and caching) the 16x16 Sunlit Glade TileSet used across Rooms 1-6 (INV-5).
func _create_glade_tileset(collision_layer_bits: int, is_one_way: bool) -> TileSet:
	var cache_key := "%d_%s" % [collision_layer_bits, str(is_one_way)]
	if _glade_tileset_cache.has(cache_key):
		return _glade_tileset_cache[cache_key] as TileSet

	var ts := TileSet.new()
	ts.tile_size = TILE_SIZE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, collision_layer_bits)
	ts.set_physics_layer_collision_mask(0, 0)

	var source := TileSetAtlasSource.new()
	source.texture = GLADE_TILES
	source.texture_region_size = TILE_SIZE
	ts.add_source(source, 0)

	var poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, 0 if is_one_way else 8),
		Vector2(-8, 0 if is_one_way else 8),
	])

	var coords_to_create: Array[Vector2i] = []
	if is_one_way:
		coords_to_create = [Vector2i(13, 3), Vector2i(14, 3), Vector2i(15, 3)]
	else:
		coords_to_create = [
			Vector2i(13, 4), Vector2i(14, 4), Vector2i(15, 4),
			Vector2i(13, 5), Vector2i(14, 5), Vector2i(15, 5),
			Vector2i(13, 6), Vector2i(14, 6), Vector2i(15, 6),
		]

	for coord in coords_to_create:
		source.create_tile(coord)
		var data := source.get_tile_data(coord, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, poly)
		if is_one_way:
			data.set_collision_polygon_one_way(0, 0, true)

	_glade_tileset_cache[cache_key] = ts
	return ts
