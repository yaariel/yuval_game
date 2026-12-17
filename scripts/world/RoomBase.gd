class_name RoomBase
extends Node2D
## Base class for Room1..Room5 (arch seam contract 5, AD-1).
## Each room provides named Marker2D nodes under Spawns/, optional RoomExit areas,
## shared glade tileset helpers, Reset Chime handling (REQ-04), and safe-ledge tracking (REQ-07).

signal reset_chime_triggered(reset_count: int)
signal banner_changed(banner_key: String)
signal camera_pan_finished

const GLADE_TILES := preload("res://assets/sprites/glade_tiles.png")
const PINK_CLOUD_TILES := preload("res://assets/sprites/pink_cloud_tiles.png")
const TILE_SIZE := Vector2i(16, 16)
const VIEWPORT_SIZE := Vector2(480.0, 270.0)

static var _glade_tileset_cache: Dictionary = {}

@export var room_id: String = ""
@export var camera_bounds: Rect2i = Rect2i(0, 0, 640, 270)
@export var default_spawn_name: String = "start"
@export var banner_key: String = ""

## Set to the room's entry spawn by World.load_room() for non-punishing hazard recovery (AD-6).
var last_safe_position: Vector2 = Vector2.ZERO
var _active_player: Player = null
var _camera_pan_tween: Tween = null
var _camera_pan_active: bool = false
var _camera_pan_on_complete: Callable = Callable()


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


func _exit_tree() -> void:
	cancel_camera_pan(false)


func get_active_banner_key() -> String:
	return banner_key


func is_camera_pan_active() -> bool:
	return _camera_pan_active


## Smoothly pans the player's Camera2D across world waypoints while freezing player & room hazards (REQ-06, AD-9).
## Each waypoint is either a Vector2 or a Dictionary: {target: Vector2, duration: float, hold: float, callback: Callable}.
func play_camera_pan(waypoints: Array, on_complete: Callable = Callable(), return_duration: float = 0.55) -> bool:
	var p := _get_active_player()
	if p == null or p.camera == null or waypoints.is_empty():
		if on_complete.is_valid():
			on_complete.call()
		return false

	cancel_camera_pan(false)
	_camera_pan_active = true
	_camera_pan_on_complete = on_complete
	p.set_input_enabled(false)
	p.velocity = Vector2.ZERO
	p.set_physics_process(false)

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	_camera_pan_tween = tween

	var base_center := _clamp_camera_center(p.camera.global_position)
	for wp in waypoints:
		var target_pos := p.global_position
		var duration := 0.7
		var hold := 0.6
		var step_cb := Callable()
		if wp is Vector2:
			target_pos = wp as Vector2
		elif wp is Dictionary:
			var d := wp as Dictionary
			target_pos = d.get("target", p.global_position) as Vector2
			duration = float(d.get("duration", 0.7))
			hold = float(d.get("hold", 0.6))
			var raw_cb = d.get("callback", Callable())
			if raw_cb is Callable:
				step_cb = raw_cb as Callable

		var clamped_center := _clamp_camera_center(target_pos)
		var target_offset := clamped_center - base_center
		tween.tween_property(p.camera, "offset", target_offset, maxf(duration, 0.01))
		if step_cb.is_valid():
			tween.tween_callback(step_cb)
		if hold > 0.0:
			tween.tween_interval(hold)

	tween.tween_property(p.camera, "offset", Vector2.ZERO, maxf(return_duration, 0.01))
	tween.tween_callback(_finish_camera_pan)
	return true


func cancel_camera_pan(restore_input: bool = true) -> void:
	if _camera_pan_tween != null and _camera_pan_tween.is_valid():
		_camera_pan_tween.kill()
	_camera_pan_tween = null
	_camera_pan_on_complete = Callable()
	var was_active := _camera_pan_active
	_camera_pan_active = false
	var p := _get_active_player()
	if p != null:
		if p.camera != null:
			p.camera.offset = Vector2.ZERO
		if was_active and restore_input:
			p.set_physics_process(true)
			p.set_input_enabled(true)


func _finish_camera_pan() -> void:
	var cb := _camera_pan_on_complete
	_camera_pan_on_complete = Callable()
	_camera_pan_tween = null
	_camera_pan_active = false
	var p := _get_active_player()
	if p != null and p.camera != null:
		p.camera.offset = Vector2.ZERO
	if cb.is_valid():
		cb.call()
	if camera_pan_finished.get_connections().is_empty():
		if p != null:
			p.set_physics_process(true)
			p.set_input_enabled(true)
	else:
		camera_pan_finished.emit()


func _clamp_camera_center(world_pos: Vector2) -> Vector2:
	var half_vp := VIEWPORT_SIZE * 0.5
	var min_x := float(camera_bounds.position.x) + half_vp.x
	var max_x := float(camera_bounds.end.x) - half_vp.x
	var min_y := float(camera_bounds.position.y) + half_vp.y
	var max_y := float(camera_bounds.end.y) - half_vp.y
	var cx := float(camera_bounds.position.x + camera_bounds.end.x) * 0.5 if min_x > max_x else clampf(world_pos.x, min_x, max_x)
	var cy := float(camera_bounds.position.y + camera_bounds.end.y) * 0.5 if min_y > max_y else clampf(world_pos.y, min_y, max_y)
	return Vector2(cx, cy)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("reset_chime") or event.is_echo():
		return
	var p := _get_active_player()
	if p == null or not p.input_enabled or p.state == Player.State.DIZZY_POOF or p.state == Player.State.DASH or not p.is_on_floor():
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
	var tree := get_tree()
	if tree == null:
		return null
	var players := tree.get_nodes_in_group("player")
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


const TILE_CAVERN_LEFT := Vector2i(13, 5)
const TILE_CAVERN_MID := Vector2i(14, 5)
const TILE_CAVERN_RIGHT := Vector2i(15, 5)


## Shared helper for Crystal Caverns rooms: reuses 16x16 solid collisions with a crystal-indigo palette
## and gives one-way ledges a translucent crystal-glass grate tileset so light pass-through reads clearly (REQ-07, INV-5).
func _ensure_cavern_tilesets(solid_layer: TileMapLayer, one_way_layer: TileMapLayer, extra_solid_layer: TileMapLayer = null) -> void:
	if solid_layer != null and solid_layer.tile_set == null:
		solid_layer.tile_set = _create_glade_tileset(1, false)
	if one_way_layer != null and one_way_layer.tile_set == null:
		one_way_layer.tile_set = _create_cavern_one_way_tileset(64)
	if extra_solid_layer != null and extra_solid_layer.tile_set == null:
		extra_solid_layer.tile_set = _create_glade_tileset(1, false)
	if solid_layer != null:
		solid_layer.modulate = Color(0.58, 0.66, 0.98, 1.0)
	if one_way_layer != null:
		one_way_layer.modulate = Color.WHITE
		one_way_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if extra_solid_layer != null:
		extra_solid_layer.modulate = Color(0.52, 0.6, 0.92, 1.0)


## Shared builder for a Crystal Caverns room shell: floor, ceiling, and left/right doorway lintels or sealed walls.
func _place_cavern_shell(solid_layer: TileMapLayer, width_cols: int, open_left: bool = true, open_right: bool = true) -> void:
	_place_floor_span(solid_layer, 0, width_cols - 1, 14)
	for x in range(0, width_cols):
		solid_layer.set_cell(Vector2i(x, 0), 0, TILE_CAVERN_MID)
	var left_end := 11 if open_left else 14
	for y in range(1, left_end):
		solid_layer.set_cell(Vector2i(0, y), 0, TILE_CAVERN_LEFT)
	var right_end := 11 if open_right else 14
	for y in range(1, right_end):
		solid_layer.set_cell(Vector2i(width_cols - 1, y), 0, TILE_CAVERN_RIGHT)


## Shared builder for a SunDoor divider wall (open rows 5..7 for one-way return drop) plus its 2-step return ledges.
func _place_sun_door_return_wall(solid_layer: TileMapLayer, one_way_layer: TileMapLayer, wall_col: int, lower_start_col: int, lower_end_col: int, upper_start_col: int, upper_end_col: int) -> void:
	for y in range(1, 5):
		solid_layer.set_cell(Vector2i(wall_col, y), 0, TILE_CAVERN_MID)
	for y in range(8, 11):
		solid_layer.set_cell(Vector2i(wall_col, y), 0, TILE_CAVERN_MID)
	_place_one_way_ledge(one_way_layer, lower_start_col, lower_end_col, 11)
	_place_one_way_ledge(one_way_layer, upper_start_col, upper_end_col, 8)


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
	var use_glass_atlas := false
	if one_way_layer.tile_set != null and one_way_layer.tile_set.has_source(0):
		var src := one_way_layer.tile_set.get_source(0) as TileSetAtlasSource
		if src != null and src.has_tile(Vector2i(0, 0)):
			use_glass_atlas = true
	var left_atlas := Vector2i(0, 0) if use_glass_atlas else Vector2i(13, 3)
	var mid_atlas := Vector2i(1, 0) if use_glass_atlas else Vector2i(14, 3)
	var right_atlas := Vector2i(2, 0) if use_glass_atlas else Vector2i(15, 3)
	for x in range(x_start, x_end + 1):
		var atlas := mid_atlas
		if x == x_start:
			atlas = left_atlas
		elif x == x_end:
			atlas = right_atlas
		one_way_layer.set_cell(Vector2i(x, row_y), 0, atlas)


## Shared helper for walkable one-way Pinkish Cloud Platforms (REQ-15, INV-5). Layer bit 64 (one_way),
## nearest-neighbour filtered; reused by Phase 3 Cloudy Peaks. Distant parallax clouds stay white/blue.
func _ensure_pink_cloud_tileset(cloud_layer: TileMapLayer) -> void:
	if cloud_layer == null:
		return
	if cloud_layer.tile_set == null:
		cloud_layer.tile_set = _create_pink_cloud_tileset(64)
	cloud_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Places a left/mid/right pink cloud platform span on a pink-cloud TileMapLayer.
func _place_pink_cloud_platform(cloud_layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	for x in range(x_start, x_end + 1):
		var atlas := Vector2i(1, 0)
		if x == x_start:
			atlas = Vector2i(0, 0)
		elif x == x_end:
			atlas = Vector2i(2, 0)
		cloud_layer.set_cell(Vector2i(x, row_y), 0, atlas)


func _create_pink_cloud_tileset(collision_layer_bits: int) -> TileSet:
	var cache_key := "pink_cloud_%d" % collision_layer_bits
	if _glade_tileset_cache.has(cache_key):
		return _glade_tileset_cache[cache_key] as TileSet

	var ts := TileSet.new()
	ts.tile_size = TILE_SIZE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, collision_layer_bits)
	ts.set_physics_layer_collision_mask(0, 0)

	var source := TileSetAtlasSource.new()
	source.texture = PINK_CLOUD_TILES
	source.texture_region_size = TILE_SIZE
	ts.add_source(source, 0)

	var poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, 0),
		Vector2(-8, 0),
	])
	for coord in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]:
		source.create_tile(coord)
		var data := source.get_tile_data(coord, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, poly)
		data.set_collision_polygon_one_way(0, 0, true)

	_glade_tileset_cache[cache_key] = ts
	return ts


## Shared helper for creating (and caching) the 16x16 translucent crystal-glass one-way bridge TileSet
## used in Crystal Caverns so players immediately read one-way ledges as light-permeable (REQ-07, INV-5).
func _create_cavern_one_way_tileset(collision_layer_bits: int) -> TileSet:
	var cache_key := "cavern_glass_%d" % collision_layer_bits
	if _glade_tileset_cache.has(cache_key):
		return _glade_tileset_cache[cache_key] as TileSet

	var img := Image.create(48, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var rim_top := Color(0.92, 0.98, 1.0, 0.92)
	var rim_bevel := Color(0.62, 0.88, 1.0, 0.78)
	var glass_pane := Color(0.52, 0.82, 1.0, 0.22)
	var grate_post := Color(0.76, 0.93, 1.0, 0.56)
	var glint := Color(0.96, 0.99, 1.0, 0.62)
	var rim_bottom := Color(0.50, 0.76, 0.98, 0.54)
	var under_glint := Color(0.76, 0.92, 1.0, 0.48)

	for tile_idx in range(3):
		var ox := tile_idx * 16
		var x_min := 1 if tile_idx == 0 else 0
		var x_max := 14 if tile_idx == 2 else 15
		for lx in range(x_min, x_max + 1):
			var px := ox + lx
			var is_end_cap := (tile_idx == 0 and lx == 1) or (tile_idx == 2 and lx == 14)
			img.set_pixel(px, 0, rim_top)
			img.set_pixel(px, 1, rim_top if is_end_cap else rim_bevel)
			for ly in range(2, 6):
				if is_end_cap:
					img.set_pixel(px, ly, rim_bevel)
				elif lx % 4 == 0:
					img.set_pixel(px, ly, grate_post)
				elif (lx + ly) % 7 == 0:
					img.set_pixel(px, ly, glint)
				else:
					img.set_pixel(px, ly, glass_pane)
			img.set_pixel(px, 6, rim_bevel if is_end_cap else rim_bottom)
			if lx % 4 == 0 or is_end_cap:
				img.set_pixel(px, 7, under_glint)

	var tex := ImageTexture.create_from_image(img)
	var ts := TileSet.new()
	ts.tile_size = TILE_SIZE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, collision_layer_bits)
	ts.set_physics_layer_collision_mask(0, 0)

	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = TILE_SIZE
	ts.add_source(source, 0)

	var poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, 0),
		Vector2(-8, 0),
	])
	for coord in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]:
		source.create_tile(coord)
		var data := source.get_tile_data(coord, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, poly)
		data.set_collision_polygon_one_way(0, 0, true)

	_glade_tileset_cache[cache_key] = ts
	return ts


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


## Shared single-source helper for world-space AABB of a RectangleShape2D CollisionShape2D.
static func get_rect_shape_bounds(shape_node: CollisionShape2D, fallback: Rect2) -> Rect2:
	if shape_node != null and shape_node.shape is RectangleShape2D:
		var size := (shape_node.shape as RectangleShape2D).size
		return Rect2(shape_node.global_position - size * 0.5, size)
	return fallback
