@tool
class_name SunSymbol
extends Node2D
## Shared disk-with-8-rays sun symbol (REQ-22, REQ-22-F3), drawn in code at the 16x16 scale (INV-5).
## Used by SunCrystal (lights up while the crystal is lit) and SunDoor (always unlit / dark).
## Drawn as whole-pixel cells on a 13x13 grid so it stays crisp pixel art at any stretch factor.

const UNLIT_COLOR := Color(0.6, 0.47, 0.24, 1.0)
const LIT_COLOR := Color(1.0, 0.84, 0.26, 1.0)
const LIT_CORE_COLOR := Color(1.0, 0.98, 0.8, 1.0)
const HALO_COLOR := Color(1.0, 0.9, 0.46, 0.35)
const HALF_SIZE := 6 ## Grid spans -6..6 cells (13px footprint).

@export var lit: bool = false:
	set(value):
		if lit == value:
			return
		lit = value
		queue_redraw()


## Returns the pixel cells (offsets from the centre cell) for each layer of the symbol.
static func get_cells() -> Dictionary:
	var disk: Array[Vector2i] = []
	var core: Array[Vector2i] = []
	var rays: Array[Vector2i] = []
	var halo: Array[Vector2i] = []
	for y in range(-HALF_SIZE, HALF_SIZE + 1):
		for x in range(-HALF_SIZE, HALF_SIZE + 1):
			var c := Vector2i(x, y)
			var d2 := x * x + y * y
			var on_axis := (x == 0 and absi(y) >= 4) or (y == 0 and absi(x) >= 4)
			var on_diag := absi(x) == absi(y) and absi(x) >= 3 and absi(x) <= 4
			if d2 <= 6:
				disk.append(c)
				if d2 <= 1:
					core.append(c)
			elif on_axis or on_diag:
				rays.append(c)
			elif d2 <= 12:
				halo.append(c)
	return {"disk": disk, "core": core, "rays": rays, "halo": halo}


func _draw() -> void:
	var cells := get_cells()
	var body := LIT_COLOR if lit else UNLIT_COLOR
	if lit:
		_draw_cells(cells["halo"], HALO_COLOR)
	_draw_cells(cells["rays"], body)
	_draw_cells(cells["disk"], body)
	if lit:
		_draw_cells(cells["core"], LIT_CORE_COLOR)


func _draw_cells(cells: Array, color: Color) -> void:
	for c in cells:
		draw_rect(Rect2(Vector2(c), Vector2.ONE), color)
