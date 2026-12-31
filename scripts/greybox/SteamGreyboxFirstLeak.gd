class_name SteamGreyboxFirstLeak
extends SteamGreyboxRoom
## Greybox 1. Left to right and upward:
## 1) A gap with two working vents in it and no floor: puff clouds at the bottom send a dizzy Lily back to the
##    start ledge, like Room 5. The far ledge is 128px up, beyond double jump (110px). The first plume is
##    short and only carries her on to the second, which is tall enough for the far ledge, and there is nowhere in the gap to stand or get stuck.
## 2) A sleeping bird on a weak vent, a leak before it, and a Star Block. Plugging the leak lifts the bird
##    and opens the way to the star, 160px up.

var first_vent: SteamVent = null
var second_vent: SteamVent = null
var bird_vent: SteamVent = null
var leak: SteamLeak = null
var block: StarBlock = null
var bird: Node2D = null


func _build() -> void:
	grid_size = Vector2i(68, 34)
	open_rects = [
		Rect2i(1, 10, 11, 15), # Start ledge, floor y=400.
		Rect2i(12, 1, 22, 32), # The gap. The rock at y=528 only catches a stray block; Lily never gets there.
		Rect2i(34, 1, 22, 16), # Leak floor, y=272.
		Rect2i(56, 1, 11, 6), # Goal ledge, y=112.
	]
	add_spawn(Vector2(56, 400))
	first_vent = add_vent(Vector2(288, 492), [192.0])
	second_vent = add_vent(Vector2(432, 492), [324.0])
	add_puff_clouds(Rect2(192, 484, 352, 60), Vector2(160, 400))
	leak = add_leak(Vector2(712, 272))
	bird_vent = add_vent(Vector2(832, 272), [10.0, 230.0], [leak])
	block = add_block(Vector2(600, 272))
	add_touch_zone(Vector2(1016, 112), true, goal_reached.emit)
	add_magma(Vector2(150, 510))
	add_pipe([Vector2(160, 510), Vector2(432, 510), Vector2(432, 496)], func() -> bool: return true)
	add_magma(Vector2(656, 330))
	add_pipe([Vector2(662, 322), Vector2(662, 288), Vector2(712, 288)], func() -> bool: return true)
	add_pipe([Vector2(712, 288), Vector2(832, 288), Vector2(832, 276)], func() -> bool: return leak.is_plugged)
	_add_bird()


func _add_bird() -> void:
	bird = Node2D.new()
	bird.z_index = 4
	for part: Array in [
		[Color(0.45, 0.7, 0.95), [Vector2(-9, -3), Vector2(-6, -10), Vector2(4, -11), Vector2(9, -5), Vector2(5, 0), Vector2(-5, 0)]],
		[Color(1, 0.75, 0.3), [Vector2(8, -7), Vector2(13, -5), Vector2(8, -4)]],
		[Color(0.15, 0.15, 0.3), [Vector2(3, -7), Vector2(7, -7), Vector2(7, -6), Vector2(3, -6)]],
	]:
		var look := Polygon2D.new()
		look.color = part[0]
		look.polygon = PackedVector2Array(part[1])
		bird.add_child(look)
	bird.position = bird_vent.position
	add_child(bird)


func _process(delta: float) -> void:
	super._process(delta)
	bird.position = bird_vent.position + Vector2(0, -bird_vent.current_height + sin(_time * 2.0) * 2.0)
