class_name SteamGreyboxRoom
extends RoomBase
## Shared builder for the Phase 3 greybox rooms: carves tiles out of solid rock and places the parts in
## code. Throwaway: the real Cloudy Peaks rooms are built after the playtest. Not reachable from the game.

signal goal_reached

const TILE := 16.0

var grid_size := Vector2i.ZERO
var open_rects: Array[Rect2i] = []
## Each pipe: {points: PackedVector2Array, flows: Callable -> bool}. Drawn over the rock with moving puffs.
var pipes: Array[Dictionary] = []
var _pipe_layer: Node2D = null
var _time: float = 0.0


## Virtual: set grid_size / open_rects and add the parts.
func _build() -> void:
	pass


func _ready() -> void:
	_build()
	camera_bounds = Rect2i(Vector2i.ZERO, grid_size * int(TILE))
	_build_tiles()
	_pipe_layer = Node2D.new()
	_pipe_layer.z_index = 1
	_pipe_layer.draw.connect(_draw_pipes)
	add_child(_pipe_layer)


func _build_tiles() -> void:
	var size := Vector2(camera_bounds.size)
	var sky := Polygon2D.new()
	sky.color = Color(0.5, 0.3, 0.42)
	sky.polygon = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	sky.z_index = -30
	add_child(sky)
	var solid := TileMapLayer.new()
	var one_way := TileMapLayer.new()
	solid.modulate = Color(1.5, 0.95, 1.05)
	add_child(solid)
	add_child(one_way)
	TileKit.ensure_cavern_tilesets(solid, one_way)
	for x in range(grid_size.x):
		for y in range(grid_size.y):
			var cell := Vector2i(x, y)
			if not _is_open(cell):
				solid.set_cell(cell, 0, TileKit.GRASS_MID if _is_open(cell + Vector2i.UP) else TileKit.DIRT_MID)


func _is_open(cell: Vector2i) -> bool:
	for r in open_rects:
		if r.has_point(cell):
			return true
	return false


func add_spawn(pos: Vector2) -> void:
	var spawns := Node2D.new()
	spawns.name = "Spawns"
	var marker := Marker2D.new()
	marker.name = "start"
	marker.position = pos
	spawns.add_child(marker)
	add_child(spawns)


func add_vent(pos: Vector2, heights: Array, leaks: Array[SteamLeak] = [], crusted := false) -> SteamVent:
	var vent := SteamVent.new()
	vent.position = pos
	vent.heights = PackedFloat32Array(heights)
	vent.leaks = leaks
	vent.is_crusted = crusted
	vent.z_index = 1
	add_child(vent)
	return vent


func add_leak(pos: Vector2) -> SteamLeak:
	var leak := SteamLeak.new()
	leak.position = pos
	leak.z_index = 3
	add_child(leak)
	return leak


func add_block(pos: Vector2) -> StarBlock:
	var pedestal: Node2D = preload("res://scenes/objects/ResetPedestal.tscn").instantiate()
	pedestal.position = pos
	add_child(pedestal)
	var block: StarBlock = preload("res://scenes/objects/StarBlock.tscn").instantiate()
	block.position = pos
	add_child(block)
	return block


## A star (the goal) or a doorway: `on_touch` runs when Lily walks into it.
func add_touch_zone(pos: Vector2, is_star: bool, on_touch: Callable) -> void:
	var area := Area2D.new()
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 24)
	shape.shape = rect
	shape.position = Vector2(0, -12)
	area.add_child(shape)
	var look := Polygon2D.new()
	if is_star:
		look.color = Color(1, 0.9, 0.4)
		look.position = Vector2(0, -14)
		look.scale = Vector2(2, 2)
		look.polygon = PackedVector2Array([Vector2(0, -5), Vector2(1.5, -1.5), Vector2(5, -1.5), Vector2(2.2, 0.8), Vector2(3.2, 4.5), Vector2(0, 2.2), Vector2(-3.2, 4.5), Vector2(-2.2, 0.8), Vector2(-5, -1.5), Vector2(-1.5, -1.5)])
	else:
		look.color = Color(0.65, 0.56, 0.96)
		look.polygon = PackedVector2Array([Vector2(-12, 0), Vector2(-12, -30), Vector2(0, -40), Vector2(12, -30), Vector2(12, 0)])
	area.add_child(look)
	add_child(area)
	area.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			on_touch.call_deferred()
	)


## Puff clouds instead of a floor, as in Room 5: falling in makes Lily dizzy and puts her back at `safe_pos`.
func add_puff_clouds(area_rect: Rect2, safe_pos: Vector2) -> void:
	var area := Area2D.new()
	area.position = area_rect.position
	area.collision_layer = 0
	area.collision_mask = 2
	area.z_index = 5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = area_rect.size
	shape.shape = rect
	shape.position = area_rect.size * 0.5
	area.add_child(shape)
	area.draw.connect(func() -> void:
		area.draw_rect(Rect2(0, 14, area_rect.size.x, area_rect.size.y - 14), Color(0.97, 0.95, 1))
		var x := 12.0
		while x < area_rect.size.x:
			area.draw_circle(Vector2(x, 14.0 + 3.0 * sin(x)), 12.0, Color(1, 0.98, 1))
			x += 14.5
	)
	add_child(area)
	area.body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			(body as Player).trigger_dizzy_poof(safe_pos)
	)


func add_pipe(points: Array, flows: Callable) -> void:
	pipes.append({"points": PackedVector2Array(points), "flows": flows})


func _process(delta: float) -> void:
	_time += delta
	_pipe_layer.queue_redraw()


func _draw_pipes() -> void:
	for pipe in pipes:
		var points: PackedVector2Array = pipe["points"]
		_pipe_layer.draw_polyline(points, Color(0.25, 0.1, 0.18), 10.0)
		_pipe_layer.draw_polyline(points, Color(0.62, 0.36, 0.44), 6.0)
		if not pipe["flows"].call():
			continue
		var length := 0.0
		for i in range(1, points.size()):
			length += points[i - 1].distance_to(points[i])
		var at := fposmod(_time * 60.0, 14.0)
		while at < length:
			_pipe_layer.draw_circle(_point_along(points, at), 2.5, Color(1, 1, 1, 0.9))
			at += 14.0


func _point_along(points: PackedVector2Array, distance: float) -> Vector2:
	for i in range(1, points.size()):
		var step := points[i - 1].distance_to(points[i])
		if distance <= step:
			return points[i - 1].lerp(points[i], distance / step)
		distance -= step
	return points[points.size() - 1]


## The magma that heats a pipe: always out of reach, inside the rock.
func add_magma(pos: Vector2) -> void:
	for look: Array in [[16.0, Color(1, 0.45, 0.2, 0.5)], [10.0, Color(1, 0.65, 0.25)], [5.0, Color(1, 0.92, 0.6)]]:
		var blob := Polygon2D.new()
		var ring := PackedVector2Array()
		for i in range(16):
			ring.append(Vector2.from_angle(TAU * float(i) / 16.0) * float(look[0]) * Vector2(1.4, 0.7))
		blob.polygon = ring
		blob.color = look[1]
		blob.position = pos
		blob.z_index = 2
		add_child(blob)
