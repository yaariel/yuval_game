extends "res://tests/test_suite.gd"
## Loads every room and checks each world prompt: it must fit inside the room's camera bounds, and no two
## prompts that Lily can trigger from the same spot may cover each other.
## Movable StarBlocks are checked where they start.
## Game classes are used untyped: naming them here would compile them before the autoloads exist.
## Run with: Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/room_prompts_test.gd

const PROMPT_SUFFIXES: Array[String] = ["PromptRoot", "BadgeRoot"]
## Lily's collision box: prompts share a trigger spot when she can touch both areas at once.
const LILY_SIZE := Vector2(10.0, 16.0)


func _run_checks() -> void:
	var gs := root.get_node("GameState")
	gs.reset_for_tests()
	gs.unlock_ability("unicorn_dash")
	gs.unlock_ability("pegasus_flight")
	gs.fairy_arch_unlocked = true
	var total := 0
	for room_id in RoomGraph.get_all_room_ids():
		var room := (load(RoomGraph.get_scene_path(room_id)) as PackedScene).instantiate()
		root.add_child(room)
		await process_frame
		await process_frame
		var prompts := _find_prompts(room)
		_check(not prompts.is_empty(), "%s: no prompts found; did the node names change?" % room_id)
		total += prompts.size()
		_check_room(room, prompts)
		room.free()
	print("checked %d prompts" % total)


func _check_room(room, prompts: Array[Control]) -> void:
	for i in range(prompts.size()):
		var prompt := prompts[i]
		var rect := _drawn_rect(prompt)
		_check(Rect2(room.camera_bounds).encloses(rect),
			"%s: %s %s leaves the camera bounds %s" % [room.room_id, room.get_path_to(prompt), rect, room.camera_bounds])
		for j in range(i):
			if rect.intersects(_drawn_rect(prompts[j])) and _can_show_together(prompt, prompts[j]):
				_check(false, "%s: %s covers %s while Lily can trigger both" % [
					room.room_id, room.get_path_to(prompt), room.get_path_to(prompts[j])])


## Every prompt this room can show (some objects have theirs switched off or left empty).
func _find_prompts(room: Node) -> Array[Control]:
	var result: Array[Control] = []
	for node in room.find_children("*Root", "Control", true, false):
		var named_prompt := PROMPT_SUFFIXES.any(func(s: String) -> bool: return String(node.name).ends_with(s))
		if not named_prompt or node.get_parent().get("show_prompt") == false:
			continue
		var labels := node.find_children("*", "Label", true, false)
		if not labels.is_empty() and not (labels[0] as Label).text.is_empty():
			result.append(node as Control)
	return result


## Text wider than the root makes its panel grow evenly on both sides.
func _drawn_rect(prompt: Control) -> Rect2:
	var rect := prompt.get_global_rect()
	var needed := (prompt.get_child(0) as Control).get_combined_minimum_size()
	var extra := (needed - rect.size).max(Vector2.ZERO)
	return Rect2(rect.position - extra * 0.5, rect.size + extra)


func _can_show_together(a: Control, b: Control) -> bool:
	if _yields_to_block(a, b) or _yields_to_block(b, a):
		return false
	var area_a := _trigger_area(a)
	var area_b := _trigger_area(b)
	# No area of its own (optional badges, Room 4's dash hint): it can show wherever Lily is.
	if area_a == null or area_b == null:
		return true
	return _touch_spots(area_a).intersects(_touch_spots(area_b))


## The InteractZone driving this prompt, or null.
func _zone_of(prompt: Control) -> Node:
	for zone in root.find_children("*", "InteractZone", true, false):
		if zone.prompt_root == prompt:
			return zone
	return null


func _yields_to_block(prompt: Control, other: Control) -> bool:
	var zone := _zone_of(prompt)
	return zone != null and zone.yields_to_star_blocks and other.get_parent().is_in_group("star_block")


func _trigger_area(prompt: Control) -> Area2D:
	var zone := _zone_of(prompt)
	if zone != null:
		return zone.area
	for property in ["prompt_area", "touch_area", "hint_area"]:
		var area = prompt.get_parent().get(property)
		if area is Area2D:
			return area
	return null


## Top-left corners of Lily's box from which she touches the area.
func _touch_spots(area: Area2D) -> Rect2:
	var shape := area.find_children("*", "CollisionShape2D", true, false)[0] as CollisionShape2D
	var rect := shape.global_transform * shape.shape.get_rect()
	return rect.grow_individual(LILY_SIZE.x, LILY_SIZE.y, 0.0, 0.0)
