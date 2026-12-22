class_name RainbowBeam
extends Node2D
## A vertical rainbow light beam drawn in code: six translucent bands plus a soft white core,
## widening slightly toward its base. The lowest `fade_length` px fade to transparent so the beam
## dissolves into whatever glow sits at its base (the rescued Pegasus aura in Cavern 4).
## `shoot()` grows it upward from the base, accelerating like a zap.

const BAND_COLORS: Array[Color] = [
	Color(1.0, 0.45, 0.72),
	Color(1.0, 0.72, 0.32),
	Color(1.0, 0.95, 0.4),
	Color(0.48, 0.96, 0.62),
	Color(0.5, 0.78, 1.0),
	Color(0.82, 0.56, 1.0),
]
const CORE_COLOR := Color(1.0, 0.98, 0.94)

## Local y of the beam's top end and of its base (base is below, so larger).
@export var top_y: float = -112.0
@export var base_y: float = 140.0
@export var top_half_width: float = 16.0
@export var base_half_width: float = 20.0
## Height over which the base fades from transparent to full band opacity.
@export var fade_length: float = 40.0
@export var band_alpha: float = 0.55
@export var core_alpha: float = 0.3

## 0 = no beam, 1 = full height. Animated by shoot().
var extent: float = 1.0:
	set(value):
		extent = clampf(value, 0.0, 1.0)
		queue_redraw()

var _tween: Tween = null


func get_band_count() -> int:
	return BAND_COLORS.size()


## Shows the beam and grows it from the base to the top over `duration` seconds.
func shoot(duration: float = 0.3) -> Tween:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	visible = true
	extent = 0.0
	_tween = create_tween()
	_tween.tween_property(self, "extent", 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return _tween


## Shows the beam at full height at once (rescued revisit).
func show_full() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	extent = 1.0
	visible = true


func _half_width_at(y: float) -> float:
	var t := inverse_lerp(base_y, top_y, y)
	return lerpf(base_half_width, top_half_width, t)


func _draw() -> void:
	if extent <= 0.0:
		return
	var tip_y := lerpf(base_y, top_y, extent)
	var fade_top := maxf(base_y - fade_length, tip_y)
	var n := BAND_COLORS.size()
	for i in n:
		var c: Color = BAND_COLORS[i]
		_draw_strip(float(i) / n, float(i + 1) / n, tip_y, fade_top, c, band_alpha)
	_draw_strip(0.38, 0.62, tip_y, fade_top, CORE_COLOR, core_alpha)
	if extent < 1.0:
		# Bright head on the rising zap.
		var w := _half_width_at(tip_y)
		draw_circle(Vector2(0.0, tip_y), w * 0.75, Color(1.0, 0.96, 1.0, 0.22))
		draw_circle(Vector2(0.0, tip_y), w * 0.4, Color(1.0, 1.0, 1.0, 0.45))


## Draws one vertical strip between fractions u0..u1 of the beam's width: a faded section at the
## base (alpha 0 -> a) and a solid section from there up to the tip.
func _draw_strip(u0: float, u1: float, tip_y: float, fade_top: float, c: Color, a: float) -> void:
	var solid := Color(c, a)
	var clear := Color(c, 0.0)
	var fade_a := a * clampf((base_y - fade_top) / fade_length, 0.0, 1.0)
	var faded_top := Color(c, fade_a)
	_quad(u0, u1, base_y, fade_top, clear, faded_top)
	if fade_top > tip_y:
		_quad(u0, u1, fade_top, tip_y, solid, solid)


func _quad(u0: float, u1: float, y_low: float, y_high: float, c_low: Color, c_high: Color) -> void:
	var wl := _half_width_at(y_low)
	var wh := _half_width_at(y_high)
	var pts := PackedVector2Array([
		Vector2(lerpf(-wh, wh, u0), y_high),
		Vector2(lerpf(-wh, wh, u1), y_high),
		Vector2(lerpf(-wl, wl, u1), y_low),
		Vector2(lerpf(-wl, wl, u0), y_low),
	])
	draw_polygon(pts, PackedColorArray([c_high, c_high, c_low, c_low]))
