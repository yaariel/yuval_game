class_name World
extends Node2D
## Root scene switcher (AD-1, arch seam contract 5).
## Loads one RoomBase scene at a time, places Player at a named Spawns/ marker,
## and coordinates room-level UI overlays (DialogueBox, DressUpPanel).

@export_file("*.tscn") var initial_room_path: String = "res://scenes/world/Room1.tscn"
@export var initial_spawn_name: String = "start"

var current_room: RoomBase = null
var _loading_room: bool = false
var _transitioning: bool = false
var _transition_cooldown: float = 0.0
var _dialogue_on_finished: Callable = Callable()

@export var transition_cooldown_duration: float = 0.2

@onready var room_container: Node2D = $RoomContainer
@onready var player: Player = $Player
@onready var dialogue_box: DialogueBox = $DialogueBox
@onready var dress_up_panel: DressUpPanel = $DressUpPanel
@onready var clue_popup: CluePopup = $CluePopup


func _ready() -> void:
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	dress_up_panel.closed.connect(_on_overlay_closed)
	clue_popup.closed.connect(_on_overlay_closed)
	GameState.clue_collected.connect(_on_clue_collected)
	player.hit_by_zap.connect(_on_player_hit_by_zap)
	if not initial_room_path.is_empty():
		load_room(initial_room_path, initial_spawn_name)


func _physics_process(delta: float) -> void:
	if _transition_cooldown > 0.0:
		_transition_cooldown = maxf(_transition_cooldown - delta, 0.0)


func load_room(room_path: String, spawn_name: String = "start") -> void:
	var packed := load(room_path) as PackedScene
	if packed == null:
		_transitioning = false
		player.set_input_enabled(true)
		push_error("World: failed to load room scene at %s" % room_path)
		return

	var instance := packed.instantiate()
	if not (instance is RoomBase):
		_transitioning = false
		player.set_input_enabled(true)
		push_error("World: room %s does not inherit RoomBase" % room_path)
		if instance != null:
			instance.queue_free()
		return

	_loading_room = true
	_dialogue_on_finished = Callable()
	if dialogue_box.is_open():
		dialogue_box.close()
	if dress_up_panel.is_open():
		dress_up_panel.close()
	if clue_popup.is_open():
		clue_popup.close()
	_loading_room = false

	if current_room != null:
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

	# Refresh exact world spawn position once in tree.
	spawn_pos = current_room.get_spawn_position(spawn_name)
	player.place_at(spawn_pos)
	player.set_input_enabled(true)
	current_room.last_safe_position = spawn_pos
	player.set_camera_limits(current_room.camera_bounds)

	for exit in current_room.get_room_exits():
		exit.transition_requested.connect(_on_transition_requested.bind(exit))

	_connect_mirrors(current_room)
	_connect_chests(current_room)
	_transitioning = false
	_transition_cooldown = transition_cooldown_duration
	current_room.on_room_entered(self, player)


func show_dialogue(keys: Array[String], on_finished: Callable = Callable()) -> void:
	if keys.is_empty():
		return
	if dress_up_panel.is_open():
		dress_up_panel.close()
	_dialogue_on_finished = on_finished
	player.set_input_enabled(false)
	dialogue_box.show_lines(keys)


func request_transition(target_room_path: String, target_spawn_name: String) -> bool:
	if _transitioning or _transition_cooldown > 0.0:
		return false
	_on_transition_requested(target_room_path, target_spawn_name, null)
	return true


func open_dress_up() -> void:
	if dialogue_box.is_open() or dress_up_panel.is_open() or clue_popup.is_open():
		return
	player.set_input_enabled(false)
	dress_up_panel.open()


func _on_clue_collected(clue_id: String) -> void:
	if dress_up_panel.is_open():
		dress_up_panel.close()
	player.set_input_enabled(false)
	clue_popup.show_clue(clue_id)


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
	call_deferred("_unlock_player_input")


func _unlock_player_input() -> void:
	if _transitioning or _loading_room:
		return
	if not dialogue_box.is_open() and not dress_up_panel.is_open() and not clue_popup.is_open():
		player.set_input_enabled(true)


func _on_player_hit_by_zap() -> void:
	if current_room == null:
		return
	player.trigger_dizzy_poof(current_room.last_safe_position)
