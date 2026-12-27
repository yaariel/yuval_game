class_name RoomBase
extends Node2D
## Base class for Room1..Room5 (arch seam contract 5, AD-1).
## Each room provides named Marker2D nodes under Spawns/, optional RoomExit areas,
## camera pans, Reset Chime handling (REQ-04), and safe-ledge tracking (REQ-07).

signal reset_chime_triggered(reset_count: int)
signal banner_changed(banner_key: String)
signal camera_pan_finished

@export var room_id: String = ""
@export var camera_bounds: Rect2i = Rect2i(0, 0, 640, 270)
@export var default_spawn_name: String = "start"
@export var banner_key: String = ""

## Set to the room's entry spawn by World.load_room() for non-punishing hazard recovery (AD-6).
var last_safe_position: Vector2 = Vector2.ZERO
## The World that loaded this room; set in on_room_entered(). Null when a room runs standalone (tests).
var _world: World = null
var _active_player: Player = null
var _camera_pan_tween: Tween = null
var _camera_pan_active: bool = false
var _camera_pan_on_complete: Callable = Callable()
var _camera_shake_tween: Tween = null
## The jolt the shake has currently added on top of `camera.offset` (removed again when the shake ends).
var _camera_shake_jolt: Vector2 = Vector2.ZERO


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


func get_star_blocks() -> Array[StarBlock]:
	var blocks: Array[StarBlock] = []
	_collect_star_blocks(self, blocks)
	return blocks


func _collect_star_blocks(node: Node, blocks: Array[StarBlock]) -> void:
	for child in node.get_children():
		if child is StarBlock:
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


## Short screen shake (REQ-29-F0): snaps random jolts of `strength` px (fading out) onto `camera.offset`,
## then takes them off again. The offset is used because, unlike `position`, it is not clamped by the
## camera limits: the rocks land with the view pressed against the room's left edge, where a position
## shake would barely show. Each jolt is added on top of whatever offset play_camera_pan holds, and only
## the jolt is removed, so a running pan keeps its framing.
func shake_camera(strength: float = 3.0, duration: float = 0.35) -> bool:
	var p := _get_active_player()
	if p == null or p.camera == null:
		return false
	_stop_camera_shake()
	var tween := create_tween()
	_camera_shake_tween = tween
	var steps := maxi(int(round(duration / 0.05)), 2)
	var step_time := duration / float(steps + 1)
	for i in range(steps):
		var fade := 1.0 - float(i) / float(steps)
		# Full-size jolt in a random direction, fading out, so every shake reads as a real impact.
		var jolt := (Vector2.from_angle(randf() * TAU) * strength * fade).round()
		# Keep every jolt visible: at least 1px.
		if jolt == Vector2.ZERO:
			jolt = Vector2(1.0, 0.0)
		tween.tween_callback(_set_camera_shake_jolt.bind(jolt))
		tween.tween_interval(step_time)
	tween.tween_callback(_on_camera_shake_finished)
	return true


func _set_camera_shake_jolt(jolt: Vector2) -> void:
	var p := _get_active_player()
	if p == null or p.camera == null:
		_camera_shake_jolt = Vector2.ZERO
		return
	p.camera.offset += jolt - _camera_shake_jolt
	_camera_shake_jolt = jolt


func _on_camera_shake_finished() -> void:
	_camera_shake_tween = null
	_set_camera_shake_jolt(Vector2.ZERO)


func is_camera_shaking() -> bool:
	return _camera_shake_tween != null and _camera_shake_tween.is_valid()


## The jolt the shake is adding to the camera offset right now (zero when not shaking).
func get_camera_shake_jolt() -> Vector2:
	return _camera_shake_jolt


func _stop_camera_shake() -> void:
	if _camera_shake_tween != null and _camera_shake_tween.is_valid():
		_camera_shake_tween.kill()
	_camera_shake_tween = null
	_set_camera_shake_jolt(Vector2.ZERO)


func cancel_camera_pan(restore_input: bool = true) -> void:
	if is_camera_shaking():
		_stop_camera_shake()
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


## Design-resolution viewport size from project settings (display/window/size/viewport_*).
static func _get_viewport_size() -> Vector2:
	return Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", 480)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", 270)),
	)


func _clamp_camera_center(world_pos: Vector2) -> Vector2:
	var half_vp := _get_viewport_size() * 0.5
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
	if p == null or not p.input_enabled or p.state == Player.State.DIZZY_POOF or p.state == Player.State.DASH or not (p.is_on_floor() or p.is_wedged()):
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
	if p != null:
		ride_block = p.get_standing_star_block()
		p.release_grabbed_block(true)
	var count := 0
	var did_star_ride := false
	var ride_target := Vector2.ZERO
	for block in get_star_blocks():
		var was_displaced := block.global_position.distance_squared_to(block.home_position) > 4.0
		if block.reset_to_home():
			count += 1
			if block == ride_block and was_displaced:
				did_star_ride = true
				ride_target = block.home_position + Vector2(0.0, -16.0)
	if did_star_ride and p != null:
		p.star_ride_to(ride_target)
	if count > 0:
		SfxPlayer.play("chime")
		if did_star_ride:
			SfxPlayer.play("teleport", -6.0)
	reset_chime_triggered.emit(count)
	return count


func _get_active_player() -> Player:
	if _active_player == null or not is_instance_valid(_active_player):
		_active_player = Player.find_in_tree(get_tree())
	return _active_player


## Virtual hook called by World right after placing the player in this room.
## Overrides must call super so `_world` and the active player are recorded.
func on_room_entered(world: World, player: Player) -> void:
	_world = world
	_active_player = player


## Shifts a world prompt that would leave the room's camera bounds back inside, with a small margin.
func clamp_prompt_inside_bounds(prompt_root: Control, margin: float = 4.0) -> void:
	if prompt_root == null:
		return
	var bounds := Rect2(camera_bounds).grow(-margin)
	var rect := prompt_root.get_global_rect()
	var shift := (bounds.position - rect.position).max(Vector2.ZERO) + (bounds.end - rect.end).min(Vector2.ZERO)
	prompt_root.position += shift


## Shows a single dialogue line (e.g. a creature's "thanks" after being fed) if a World is bound.
func show_line(key: String) -> void:
	if _world != null:
		var lines: Array[String] = [key]
		_world.show_dialogue(lines)


## Plays a one-time dialogue (room intro, tutorial). `mark_seen` runs, and the game autosaves, only once
## the last page closes: quitting or loading partway leaves the scene unseen, so it plays again.
func _play_one_time_dialogue(keys: Array[String], mark_seen: Callable) -> void:
	var p := _get_active_player()
	if p != null:
		p.set_input_enabled(false)
	_world.show_dialogue.call_deferred(keys, _finish_one_time_scene.bind(mark_seen))


func _finish_one_time_scene(mark_seen: Callable) -> void:
	mark_seen.call()
	SaveManager.save_autosave()


## Shared single-source helper for world-space AABB of a RectangleShape2D CollisionShape2D.
static func get_rect_shape_bounds(shape_node: CollisionShape2D, fallback: Rect2) -> Rect2:
	if shape_node != null and shape_node.shape is RectangleShape2D:
		var size := (shape_node.shape as RectangleShape2D).size
		return Rect2(shape_node.global_position - size * 0.5, size)
	return fallback
