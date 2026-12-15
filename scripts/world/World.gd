class_name World
extends Node2D
## Root scene switcher (AD-1, arch seam contract 5).
## Loads one RoomBase scene at a time, places Player at a named Spawns/ marker,
## and coordinates room-level HUD and modal UI overlays (RoomHud, DialogueBox,
## DressUpPanel, CluePopup, PauseMenu, TitleOverlay).

@export_file("*.tscn") var initial_room_path: String = "res://scenes/world/Room1.tscn"
@export var initial_spawn_name: String = "start"
@export var transition_cooldown_duration: float = 0.2
@export var show_title_on_ready: bool = true

var current_room: RoomBase = null
var _loading_room: bool = false
var _transitioning: bool = false
var _transition_cooldown: float = 0.0
var _dialogue_on_finished: Callable = Callable()

@onready var room_container: Node2D = $RoomContainer
@onready var player: Player = $Player
@onready var room_hud: RoomHud = $RoomHud
@onready var dialogue_box: DialogueBox = $DialogueBox
@onready var dress_up_panel: DressUpPanel = $DressUpPanel
@onready var clue_popup: CluePopup = $CluePopup
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var title_overlay: TitleOverlay = $TitleOverlay


func _ready() -> void:
	add_to_group("world")
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	dress_up_panel.closed.connect(_on_overlay_closed)
	clue_popup.closed.connect(_on_overlay_closed)
	pause_menu.closed.connect(_on_overlay_closed)
	pause_menu.load_slot_requested.connect(_on_load_slot_requested)
	title_overlay.continue_requested.connect(_on_load_slot_requested)
	title_overlay.load_slot_requested.connect(_on_load_slot_requested)
	title_overlay.new_game_requested.connect(_on_new_game_requested)
	GameState.clue_collected.connect(_on_clue_collected)
	SaveManager.load_failed.connect(_on_save_load_failed)
	player.hit_by_zap.connect(_on_player_hit_by_zap)

	var auto_open_title := show_title_on_ready and DisplayServer.get_name() != "headless"
	if auto_open_title:
		open_title_overlay()
	elif not initial_room_path.is_empty():
		load_room(initial_room_path, initial_spawn_name)


func _physics_process(delta: float) -> void:
	if _transition_cooldown > 0.0:
		_transition_cooldown = maxf(_transition_cooldown - delta, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed("ui_cancel") or event.is_action_pressed("locket_map")) or event.is_echo():
		return
	if _transitioning or _loading_room:
		return
	if _is_any_modal_open():
		return
	if current_room != null and current_room.is_camera_pan_active():
		return
	if player == null or not player.input_enabled:
		return
	if player.state == Player.State.DIZZY_POOF or player.state == Player.State.DASH:
		return
	get_viewport().set_input_as_handled()
	open_pause_menu()


func load_room(room_path: String, spawn_name: String = "start", should_autosave: bool = true) -> bool:
	var packed := load(room_path) as PackedScene
	if packed == null:
		_transitioning = false
		_unlock_player_input()
		push_error("World: failed to load room scene at %s" % room_path)
		return false

	var instance := packed.instantiate()
	if not (instance is RoomBase):
		_transitioning = false
		_unlock_player_input()
		push_error("World: room %s does not inherit RoomBase" % room_path)
		if instance != null:
			instance.queue_free()
		return false

	_loading_room = true
	_dialogue_on_finished = Callable()
	if dialogue_box.is_open():
		dialogue_box.close()
	if dress_up_panel.is_open():
		dress_up_panel.close()
	if clue_popup.is_open():
		clue_popup.close()
	if pause_menu.is_open():
		pause_menu.close()
	_loading_room = false

	if current_room != null:
		current_room.cancel_camera_pan(false)
		room_container.remove_child(current_room)
		current_room.queue_free()
		current_room = null

	# Place Lily at the new room's spawn position BEFORE adding the new room to the tree,
	# so its RoomExit areas never overlap her old room coordinates on entry.
	var spawn_pos := (instance as RoomBase).get_spawn_position(spawn_name)
	player.place_at(spawn_pos)

	current_room = instance
	room_container.add_child(current_room)
	GameState.current_room_id = current_room.room_id
	GameState.current_room_path = room_path
	GameState.current_spawn_name = spawn_name if not spawn_name.is_empty() else current_room.default_spawn_name
	GameState.mark_room_visited(current_room.room_id)

	# Refresh exact world spawn position once in tree.
	spawn_pos = current_room.get_spawn_position(spawn_name)
	player.place_at(spawn_pos)
	player.visible = true
	var pause_or_title := pause_menu.is_open() or title_overlay.is_open()
	player.set_physics_process(not pause_or_title)
	player.set_input_enabled(not _is_any_modal_open())
	current_room.last_safe_position = spawn_pos
	player.set_camera_limits(current_room.camera_bounds)

	for exit in current_room.get_room_exits():
		exit.transition_requested.connect(_on_transition_requested.bind(exit))

	current_room.banner_changed.connect(_on_room_banner_changed)
	current_room.camera_pan_finished.connect(_unlock_player_input)
	room_hud.set_banner_key(current_room.get_active_banner_key())
	_sync_room_hud_visibility()

	_connect_mirrors(current_room)
	_connect_chests(current_room)
	_transitioning = false
	_transition_cooldown = transition_cooldown_duration
	current_room.on_room_entered(self, player)
	_sync_room_hud_visibility()

	if should_autosave and not title_overlay.is_open():
		SaveManager.save_autosave()
	return true


func show_dialogue(keys: Array[String], on_finished: Callable = Callable()) -> void:
	if keys.is_empty() or title_overlay.is_open():
		return
	if dress_up_panel.is_open():
		dress_up_panel.close()
	if clue_popup.is_open():
		clue_popup.close()
	if pause_menu.is_open():
		pause_menu.close()
	_dialogue_on_finished = on_finished
	player.set_input_enabled(false)
	dialogue_box.show_lines(keys)
	_sync_room_hud_visibility()


func request_transition(target_room_path: String, target_spawn_name: String) -> bool:
	if _transitioning or _transition_cooldown > 0.0:
		return false
	_on_transition_requested(target_room_path, target_spawn_name, null)
	return true


func open_dress_up() -> void:
	if _is_any_modal_open():
		return
	player.set_input_enabled(false)
	dress_up_panel.open()
	_sync_room_hud_visibility()


func open_pause_menu() -> void:
	if _is_any_modal_open():
		return
	player.set_input_enabled(false)
	player.set_physics_process(false)
	pause_menu.open()
	_sync_room_hud_visibility()


func open_title_overlay() -> void:
	SaveManager.auto_save_enabled = false
	SaveManager.cancel_pending_autosave()
	_loading_room = true
	_dialogue_on_finished = Callable()
	if current_room != null:
		current_room.cancel_camera_pan(false)
	if pause_menu.is_open():
		pause_menu.close()
	if dress_up_panel.is_open():
		dress_up_panel.close()
	if dialogue_box.is_open():
		dialogue_box.close()
	if clue_popup.is_open():
		clue_popup.close()
	_loading_room = false
	player.set_input_enabled(false)
	player.set_physics_process(false)
	if current_room == null:
		player.visible = false
	title_overlay.open()
	_sync_room_hud_visibility()


static func is_paused_in_tree(tree: SceneTree) -> bool:
	if tree == null:
		return false
	for node in tree.get_nodes_in_group("world"):
		if node is World:
			var w := node as World
			return w.pause_menu.is_open() or w.title_overlay.is_open()
	return false


func _is_any_modal_open() -> bool:
	return (
		dialogue_box.is_open()
		or dress_up_panel.is_open()
		or clue_popup.is_open()
		or pause_menu.is_open()
		or title_overlay.is_open()
	)


func _sync_room_hud_visibility() -> void:
	if room_hud != null:
		var pan_active := current_room != null and current_room.is_camera_pan_active()
		room_hud.set_modal_hidden(_is_any_modal_open() or pan_active)


func _on_room_banner_changed(banner_key: String) -> void:
	if room_hud != null:
		room_hud.set_banner_key(banner_key)
		_sync_room_hud_visibility()


func _on_clue_collected(clue_id: String) -> void:
	if title_overlay.is_open():
		return
	var prev_loading := _loading_room
	_loading_room = true
	_dialogue_on_finished = Callable()
	if dress_up_panel.is_open():
		dress_up_panel.close()
	if dialogue_box.is_open():
		dialogue_box.close()
	if pause_menu.is_open():
		pause_menu.close()
	_loading_room = prev_loading
	player.set_input_enabled(false)
	clue_popup.show_clue(clue_id)
	_sync_room_hud_visibility()


func _on_new_game_requested() -> void:
	SaveManager.run_without_autosave(GameState.reset_for_new_game)
	title_overlay.close()
	SaveManager.auto_save_enabled = true
	load_room(initial_room_path, initial_spawn_name, true)


func _on_load_slot_requested(slot_name: String) -> void:
	if not SaveManager.load_slot(slot_name):
		return
	var target_path := GameState.current_room_path
	if target_path.is_empty():
		target_path = initial_room_path
	var target_spawn := GameState.current_spawn_name
	if target_spawn.is_empty():
		target_spawn = initial_spawn_name
	if title_overlay.is_open():
		title_overlay.close()
	SaveManager.auto_save_enabled = true
	if not load_room(target_path, target_spawn, false) and current_room == null:
		open_title_overlay()
		title_overlay.show_notice("SAVE_ERR_CORRUPT", true)


func _on_save_load_failed(_slot_name: String, error_key: String) -> void:
	if title_overlay.is_open():
		title_overlay.refresh()
		title_overlay.show_notice(error_key, true)
	elif pause_menu.is_open():
		pause_menu.refresh()
		pause_menu.show_notice(error_key, true)


func _connect_mirrors(node: Node) -> void:
	for child in node.get_children():
		if child is DressUpMirror:
			child.mirror_interacted.connect(open_dress_up)
		_connect_mirrors(child)


func _connect_chests(node: Node) -> void:
	for child in node.get_children():
		if child is TreasureChest:
			child.chest_opened.connect(_on_chest_opened)
		_connect_chests(child)


func _on_chest_opened(dialogue_key: String) -> void:
	show_dialogue([dialogue_key])


func _on_transition_requested(target_room_path: String, target_spawn_name: String, exit: RoomExit = null) -> void:
	if _transitioning or _transition_cooldown > 0.0:
		if exit != null:
			exit.reset_trigger()
		return
	_transitioning = true
	player.set_input_enabled(false)
	call_deferred("load_room", target_room_path, target_spawn_name)


func _on_dialogue_finished() -> void:
	var cb := _dialogue_on_finished
	_dialogue_on_finished = Callable()
	if not _loading_room and cb.is_valid():
		cb.call()
	_on_overlay_closed()


func _on_overlay_closed() -> void:
	if _loading_room:
		return
	_sync_room_hud_visibility()
	call_deferred("_unlock_player_input")


func _unlock_player_input() -> void:
	if _transitioning or _loading_room:
		return
	_sync_room_hud_visibility()
	var pan_active := current_room != null and current_room.is_camera_pan_active()
	if not pause_menu.is_open() and not title_overlay.is_open() and not pan_active:
		player.set_physics_process(true)
	if not _is_any_modal_open() and not pan_active:
		player.set_input_enabled(true)


func _on_player_hit_by_zap() -> void:
	if current_room == null:
		return
	player.trigger_dizzy_poof(current_room.last_safe_position)
