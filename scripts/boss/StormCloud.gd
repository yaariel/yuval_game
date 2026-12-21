@tool
class_name StormCloud
extends Node2D
## Shared puffy purple storm cloud (REQ-24, REQ-24-F1, REQ-24-F2), drawn in code at the 16x16 scale (INV-5).
## Used behind Cavern 4's CavernStormHat and over each CeilingSpotlight. `darkness` (0..1) blends the cloud
## from light purple to dark storm purple (spotlights raise it while a strike is telegraphed).
## Drawn as whole-pixel cells (about 32x14) centred on the origin so it stays crisp pixel art.

const IDLE_DARKNESS := 0.0
const TELEGRAPH_DARKNESS := 0.8

const LIGHT_BODY := Color(0.72, 0.6, 0.92, 1.0)
const DARK_BODY := Color(0.3, 0.18, 0.46, 1.0)
const LIGHT_SHADE := Color(0.56, 0.44, 0.8, 1.0)
const DARK_SHADE := Color(0.2, 0.11, 0.32, 1.0)
const LIGHT_HIGHLIGHT := Color(0.88, 0.8, 1.0, 1.0)
const DARK_HIGHLIGHT := Color(0.46, 0.32, 0.64, 1.0)

## Puffs as (centre x, centre y, radius) in pixel cells; their union forms the cloud silhouette.
const PUFFS: Array[Vector3i] = [
	Vector3i(-10, 2, 5),
	Vector3i(-3, -1, 6),
	Vector3i(5, 0, 6),
	Vector3i(11, 3, 4),
]
const BOTTOM_Y := 6 ## Flat cloud base (cells below this row are cut off).

@export_range(0.0, 1.0) var darkness: float = 0.0:
	set(value):
		var v := clampf(value, 0.0, 1.0)
		if is_equal_approx(darkness, v):
			return
		darkness = v
		queue_redraw()


## Returns the pixel cells for each layer: "body", "shade" (lower rim) and "highlight" (upper rim).
static func get_cells() -> Dictionary:
	var body: Array[Vector2i] = []
	var shade: Array[Vector2i] = []
	var highlight: Array[Vector2i] = []
	for y in range(-8, BOTTOM_Y + 1):
		for x in range(-16, 16):
			if not _inside(x, y):
				continue
			var c := Vector2i(x, y)
			if not _inside(x, y + 1) or y >= BOTTOM_Y - 1:
				shade.append(c)
			elif not _inside(x, y - 1) and y < 2:
				highlight.append(c)
			else:
				body.append(c)
	return {"body": body, "shade": shade, "highlight": highlight}


static func _inside(x: int, y: int) -> bool:
	if y > BOTTOM_Y:
		return false
	for p in PUFFS:
		var dx := x - p.x
		var dy := y - p.y
		if dx * dx + dy * dy <= p.z * p.z:
			return true
	return false


func _draw() -> void:
	var cells := get_cells()
	_draw_cells(cells["body"], LIGHT_BODY.lerp(DARK_BODY, darkness))
	_draw_cells(cells["shade"], LIGHT_SHADE.lerp(DARK_SHADE, darkness))
	_draw_cells(cells["highlight"], LIGHT_HIGHLIGHT.lerp(DARK_HIGHLIGHT, darkness))


func _draw_cells(cells: Array, color: Color) -> void:
	for c in cells:
		draw_rect(Rect2(Vector2(c), Vector2.ONE), color)
