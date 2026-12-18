class_name TileKit
extends RefCounted
## Shared, cached 16x16 TileSets and tile-painting helpers for every room (INV-5).
## Glade rooms and Crystal Caverns share the glade atlas for solid tiles; caverns swap in a
## generated crystal-glass atlas for one-way ledges, and pink cloud platforms use their own atlas.

const GLADE_TEXTURE := preload("res://assets/sprites/glade_tiles.png")
const PINK_CLOUD_TEXTURE := preload("res://assets/sprites/pink_cloud_tiles.png")
const TILE_SIZE := Vector2i(16, 16)

## Physics layer bits (see project.godot [layer_names]).
const LAYER_WORLD := 1 << 0
const LAYER_ONE_WAY := 1 << 6

## Glade atlas, row 3: one-way ledge (left / mid / right).
const LEDGE_LEFT := Vector2i(13, 3)
const LEDGE_MID := Vector2i(14, 3)
const LEDGE_RIGHT := Vector2i(15, 3)
## Glade atlas, row 4: grass top.
const GRASS_LEFT := Vector2i(13, 4)
const GRASS_MID := Vector2i(14, 4)
const GRASS_RIGHT := Vector2i(15, 4)
## Glade atlas, row 5: dirt fill, also used for walls and lintels.
const DIRT_LEFT := Vector2i(13, 5)
const DIRT_MID := Vector2i(14, 5)
const DIRT_RIGHT := Vector2i(15, 5)
## Glade atlas, row 6: deep earth (bottom edge).
const EARTH_LEFT := Vector2i(13, 6)
const EARTH_MID := Vector2i(14, 6)
const EARTH_RIGHT := Vector2i(15, 6)
## Three-tile strip atlases (crystal glass, pink cloud): left / mid / right.
const STRIP_LEFT := Vector2i(0, 0)
const STRIP_MID := Vector2i(1, 0)
const STRIP_RIGHT := Vector2i(2, 0)

const _SOLID_COORDS: Array[Vector2i] = [
	GRASS_LEFT, GRASS_MID, GRASS_RIGHT,
	DIRT_LEFT, DIRT_MID, DIRT_RIGHT,
	EARTH_LEFT, EARTH_MID, EARTH_RIGHT,
]
const _LEDGE_COORDS: Array[Vector2i] = [LEDGE_LEFT, LEDGE_MID, LEDGE_RIGHT]
const _STRIP_COORDS: Array[Vector2i] = [STRIP_LEFT, STRIP_MID, STRIP_RIGHT]

const _CAVERN_SOLID_TINT := Color(0.58, 0.66, 0.98, 1.0)
const _CAVERN_EXTRA_SOLID_TINT := Color(0.52, 0.6, 0.92, 1.0)

static var _cache: Dictionary = {}


# --- Layer setup ------------------------------------------------------------------------------

## Attaches the glade solid / one-way tilesets to any layer that has none yet.
static func ensure_glade_tilesets(solid_layer: TileMapLayer, one_way_layer: TileMapLayer, extra_solid_layer: TileMapLayer = null) -> void:
	_ensure_tileset(solid_layer, glade_solid_tileset())
	_ensure_tileset(one_way_layer, glade_one_way_tileset())
	_ensure_tileset(extra_solid_layer, glade_solid_tileset())


## Crystal Caverns: glade solids tinted crystal-indigo, plus translucent crystal-glass one-way
## ledges so light pass-through reads clearly (REQ-07, INV-5).
static func ensure_cavern_tilesets(solid_layer: TileMapLayer, one_way_layer: TileMapLayer, extra_solid_layer: TileMapLayer = null) -> void:
	_ensure_tileset(solid_layer, glade_solid_tileset())
	_ensure_tileset(one_way_layer, cavern_glass_tileset())
	_ensure_tileset(extra_solid_layer, glade_solid_tileset())
	if solid_layer != null:
		solid_layer.modulate = _CAVERN_SOLID_TINT
	if one_way_layer != null:
		one_way_layer.modulate = Color.WHITE
		one_way_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if extra_solid_layer != null:
		extra_solid_layer.modulate = _CAVERN_EXTRA_SOLID_TINT


## Walkable one-way Pinkish Cloud Platforms (REQ-15, INV-5), nearest-neighbour filtered.
static func ensure_pink_cloud_tileset(cloud_layer: TileMapLayer) -> void:
	if cloud_layer == null:
		return
	_ensure_tileset(cloud_layer, pink_cloud_tileset())
	cloud_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func _ensure_tileset(layer: TileMapLayer, tile_set: TileSet) -> void:
	if layer != null and layer.tile_set == null:
		layer.tile_set = tile_set


# --- Painting ---------------------------------------------------------------------------------

## Places a 3-row solid floor span (grass top + dirt fill + deep earth) with rounded ends.
static func place_floor_span(layer: TileMapLayer, x_start: int, x_end: int, top_row: int = 14) -> void:
	_place_row(layer, x_start, x_end, top_row, GRASS_LEFT, GRASS_MID, GRASS_RIGHT)
	_place_row(layer, x_start, x_end, top_row + 1, DIRT_LEFT, DIRT_MID, DIRT_RIGHT)
	for x in range(x_start, x_end + 1):
		layer.set_cell(Vector2i(x, top_row + 2), 0, EARTH_MID)


## Places a single-row solid grass-top platform or bridge.
static func place_solid_platform(layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	_place_row(layer, x_start, x_end, row_y, GRASS_LEFT, GRASS_MID, GRASS_RIGHT)


## Places a one-way jump-up ledge, using the crystal-glass strip when the layer has that tileset.
static func place_one_way_ledge(layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	if _uses_strip_atlas(layer):
		_place_row(layer, x_start, x_end, row_y, STRIP_LEFT, STRIP_MID, STRIP_RIGHT)
	else:
		_place_row(layer, x_start, x_end, row_y, LEDGE_LEFT, LEDGE_MID, LEDGE_RIGHT)


## Places a left/mid/right pink cloud platform span.
static func place_pink_cloud_platform(layer: TileMapLayer, x_start: int, x_end: int, row_y: int) -> void:
	_place_row(layer, x_start, x_end, row_y, STRIP_LEFT, STRIP_MID, STRIP_RIGHT)


## Fills column `col` from `row_start` up to (not including) `row_end` with `atlas` (walls, lintels).
static func fill_column(layer: TileMapLayer, col: int, row_start: int, row_end: int, atlas: Vector2i = DIRT_MID) -> void:
	for y in range(row_start, row_end):
		layer.set_cell(Vector2i(col, y), 0, atlas)


## Crystal Caverns room shell: floor, ceiling, and left/right doorway lintels or sealed walls.
static func place_cavern_shell(layer: TileMapLayer, width_cols: int, open_left: bool = true, open_right: bool = true) -> void:
	place_floor_span(layer, 0, width_cols - 1, 14)
	for x in range(0, width_cols):
		layer.set_cell(Vector2i(x, 0), 0, DIRT_MID)
	fill_column(layer, 0, 1, 11 if open_left else 14, DIRT_LEFT)
	fill_column(layer, width_cols - 1, 1, 11 if open_right else 14, DIRT_RIGHT)


## SunDoor divider wall (open rows 5..7 for the one-way return drop) plus its 2-step return ledges.
static func place_sun_door_return_wall(
	solid_layer: TileMapLayer,
	one_way_layer: TileMapLayer,
	wall_col: int,
	lower_start_col: int,
	lower_end_col: int,
	upper_start_col: int,
	upper_end_col: int,
) -> void:
	fill_column(solid_layer, wall_col, 1, 5)
	fill_column(solid_layer, wall_col, 8, 11)
	place_one_way_ledge(one_way_layer, lower_start_col, lower_end_col, 11)
	place_one_way_ledge(one_way_layer, upper_start_col, upper_end_col, 8)


static func _place_row(layer: TileMapLayer, x_start: int, x_end: int, row_y: int, left: Vector2i, mid: Vector2i, right: Vector2i) -> void:
	for x in range(x_start, x_end + 1):
		var atlas := mid
		if x == x_start:
			atlas = left
		elif x == x_end:
			atlas = right
		layer.set_cell(Vector2i(x, row_y), 0, atlas)


static func _uses_strip_atlas(layer: TileMapLayer) -> bool:
	if layer.tile_set == null or not layer.tile_set.has_source(0):
		return false
	var src := layer.tile_set.get_source(0) as TileSetAtlasSource
	return src != null and src.has_tile(STRIP_LEFT)


# --- TileSet factories (cached) ---------------------------------------------------------------

## Full-tile solid glade TileSet on the world layer.
static func glade_solid_tileset() -> TileSet:
	return _cached("glade_solid", func() -> TileSet:
		return _build_tileset(GLADE_TEXTURE, _SOLID_COORDS, LAYER_WORLD, false))


## Glade one-way ledge TileSet on the one_way layer.
static func glade_one_way_tileset() -> TileSet:
	return _cached("glade_one_way", func() -> TileSet:
		return _build_tileset(GLADE_TEXTURE, _LEDGE_COORDS, LAYER_ONE_WAY, true))


## Pink cloud one-way platform TileSet on the one_way layer.
static func pink_cloud_tileset() -> TileSet:
	return _cached("pink_cloud", func() -> TileSet:
		return _build_tileset(PINK_CLOUD_TEXTURE, _STRIP_COORDS, LAYER_ONE_WAY, true))


## Translucent crystal-glass one-way bridge TileSet used in Crystal Caverns (REQ-07, INV-5).
static func cavern_glass_tileset() -> TileSet:
	return _cached("cavern_glass", func() -> TileSet:
		return _build_tileset(_create_cavern_glass_texture(), _STRIP_COORDS, LAYER_ONE_WAY, true))


static func _cached(key: String, build: Callable) -> TileSet:
	if not _cache.has(key):
		_cache[key] = build.call()
	return _cache[key] as TileSet


## One physics layer, one atlas source; each tile gets a full-tile box, or the top half as a
## one-way collision polygon.
static func _build_tileset(texture: Texture2D, coords: Array[Vector2i], layer_bits: int, one_way: bool) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = TILE_SIZE
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, layer_bits)
	ts.set_physics_layer_collision_mask(0, 0)

	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = TILE_SIZE
	ts.add_source(source, 0)

	var bottom := 0.0 if one_way else 8.0
	var poly := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, bottom),
		Vector2(-8, bottom),
	])
	for coord in coords:
		source.create_tile(coord)
		var data := source.get_tile_data(coord, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, poly)
		if one_way:
			data.set_collision_polygon_one_way(0, 0, true)
	return ts


static func _create_cavern_glass_texture() -> Texture2D:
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

	return ImageTexture.create_from_image(img)
