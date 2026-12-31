class_name SteamGreyboxMastery
extends SteamGreyboxRoom
## Greybox 2, the mastery room. One pipe: magma -> leak -> lower vent -> crust -> upper vent.
## Lily starts in the upper hall with the block; the star is 144px up, and the upper vent is still blocked.
## 1) Push the block down the shaft (240px, no climbing back) and drop after it.
## 2) Plug the leak: the lower vent blows a full gust, high enough to dash through the crust.
##    That opens the upper vent.
## 3) The only way back up is to stand on the plug and press ר. The Star-Ride takes her home and reopens
##    the leak, so the upper vent blows only a half gust (128px). Half gust + double jump reaches the star.
## Pressing ר while off the block leaves her below: the doorway starts the room over.

const CRUST_ID := "greybox:steam_crust"

signal restart_requested

var leak: SteamLeak = null
var lower_vent: SteamVent = null
var upper_vent: SteamVent = null
var block: StarBlock = null
var crust: CrackedWall = null


func _build() -> void:
	grid_size = Vector2i(36, 32)
	open_rects = [
		Rect2i(1, 1, 25, 13), # Upper hall, floor y=224.
		Rect2i(26, 1, 8, 4), # Star ledge, y=80.
		Rect2i(11, 14, 2, 12), # The shaft down.
		Rect2i(3, 26, 22, 3), # Lower hall, floor y=464.
		Rect2i(21, 16, 4, 10), # Chimney over the lower vent.
		Rect2i(25, 16, 1, 3), # The crust's niche.
	]
	add_spawn(Vector2(48, 224))
	block = add_block(Vector2(120, 224))
	leak = add_leak(Vector2(272, 464))
	lower_vent = add_vent(Vector2(368, 464), [48.0, 190.0], [leak])
	upper_vent = add_vent(Vector2(344, 224), [128.0, 190.0], [leak], true)
	GameState.shattered_walls.erase(CRUST_ID)
	crust = preload("res://scenes/objects/CrackedWall.tscn").instantiate()
	crust.wall_id = CRUST_ID
	crust.hint_key = ""
	crust.position = Vector2(408, 304)
	crust.modulate = Color(1.0, 0.75, 0.7)
	add_child(crust)
	crust.shattered.connect(_on_crust_shattered)
	add_touch_zone(Vector2(512, 80), true, goal_reached.emit)
	add_touch_zone(Vector2(64, 464), false, restart_requested.emit)
	add_magma(Vector2(232, 492))
	add_pipe([Vector2(238, 482), Vector2(272, 480)], func() -> bool: return true)
	add_pipe([Vector2(368, 480), Vector2(368, 468)], func() -> bool: return true)
	add_pipe([Vector2(272, 480), Vector2(368, 480), Vector2(424, 480), Vector2(424, 280)], func() -> bool: return true)
	add_pipe([Vector2(424, 280), Vector2(424, 238), Vector2(344, 238), Vector2(344, 228)], func() -> bool: return not upper_vent.is_crusted)


## Shows what the crust was blocking.
func _on_crust_shattered(_wall_id: String) -> void:
	play_camera_pan([{"target": upper_vent.global_position, "duration": 0.8, "hold": 1.2, "callback": upper_vent.open}])
