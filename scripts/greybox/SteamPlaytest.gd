class_name SteamPlaytest
extends Node2D
## Plays the Phase 3 greybox rooms on their own, with all abilities and without touching any save.
## Run with: Godot_v4.7.2-stable_win64_console.exe --path . res://scenes/greybox/SteamPlaytest.tscn
## Keys 1 and 2 jump to (or restart) a room. Reaching the star moves on to the other room.

var room: SteamGreyboxRoom = null
var room_index: int = 0

@onready var player: Player = $Player


func _ready() -> void:
	SaveManager.auto_save_enabled = false
	SaveManager.saves_dir = "user://greybox_saves/"
	GameState.has_unicorn_dash = true
	GameState.has_pegasus_flight = true
	load_room(0)


func load_room(index: int) -> void:
	if room != null:
		room.cancel_camera_pan()
		remove_child(room)
		room.queue_free()
	room_index = index
	room = SteamGreyboxFirstLeak.new() if index == 0 else SteamGreyboxMastery.new()
	room.goal_reached.connect(func() -> void: load_room(1 - room_index), CONNECT_ONE_SHOT)
	if room is SteamGreyboxMastery:
		(room as SteamGreyboxMastery).restart_requested.connect(load_room.bind(1), CONNECT_ONE_SHOT)
	# Lily moves before the room enters the tree, so she never touches its zones at her old position.
	player.place_at(Vector2(-1000, -1000))
	add_child(room)
	player.place_at(room.get_spawn_position("start"))
	player.set_camera_limits(room.camera_bounds)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		match (event as InputEventKey).physical_keycode:
			KEY_1:
				load_room(0)
			KEY_2:
				load_room(1)
