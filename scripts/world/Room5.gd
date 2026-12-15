class_name Room5
extends RoomBase
## Room 5: Dash Practice & Crystal Caverns Entry (REQ-09, INV-1, INV-3).
## Entry from Room 4 on the left, wide air-dash gap over a soft puff-cloud catch,
## practice CrackedWalls, a vocalized Hebrew "Crystal Caverns coming soon" sign,
## and a sparkling one-way Fairy Arch looping back to Room 1.

signal puff_cloud_caught
signal sign_read
signal fairy_arch_entered

var _world: Node = null
var _player_at_sign: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var puff_cloud_catch: Area2D = $PuffCloudCatch
@onready var crystal_sign: Area2D = $CrystalCavernsSign
@onready var sign_prompt_root: Control = $CrystalCavernsSign/PromptRoot
@onready var sign_prompt_panel: PanelContainer = $CrystalCavernsSign/PromptRoot/PromptPanel
@onready var sign_prompt_label: Label = $CrystalCavernsSign/PromptRoot/PromptPanel/PromptLabel
@onready var fairy_arch_exit: RoomExit = $FairyArchExit
@onready var arch_prompt_root: Control = $FairyArchVisual/PromptRoot
@onready var arch_prompt_panel: PanelContainer = $FairyArchVisual/PromptRoot/PromptPanel
@onready var arch_prompt_label: Label = $FairyArchVisual/PromptRoot/PromptPanel/PromptLabel
@onready var banner_root: Control = $BannerRoot
@onready var banner_panel: PanelContainer = $BannerRoot/BannerPanel
@onready var banner_label: Label = $BannerRoot/BannerPanel/BannerLabel


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(banner_root, banner_panel, banner_label, "ROOM5_BANNER", true)
	Loc.configure_world_prompt(sign_prompt_root, sign_prompt_panel, sign_prompt_label, "CRYSTAL_CAVERNS_SIGN_PROMPT", false)
	Loc.configure_world_prompt(arch_prompt_root, arch_prompt_panel, arch_prompt_label, "FAIRY_ARCH_PROMPT", true)
	if puff_cloud_catch != null:
		puff_cloud_catch.body_entered.connect(_on_puff_cloud_body_entered)
	if crystal_sign != null:
		crystal_sign.body_entered.connect(_on_sign_body_entered)
		crystal_sign.body_exited.connect(_on_sign_body_exited)
	if fairy_arch_exit != null:
		fairy_arch_exit.transition_requested.connect(_on_fairy_arch_transition)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world


func _process(_delta: float) -> void:
	var p := _get_active_player()
	var active_play := (p == null or p.input_enabled)
	if banner_root != null:
		banner_root.visible = active_play
	if sign_prompt_root != null:
		sign_prompt_root.visible = _player_at_sign != null and _player_at_sign.input_enabled and _player_at_sign.state == Player.State.IDLE_RUN


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if _player_at_sign == null or not _player_at_sign.input_enabled or _player_at_sign.state != Player.State.IDLE_RUN:
		return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		read_crystal_sign()


func read_crystal_sign() -> void:
	sign_read.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["CRYSTAL_CAVERNS_COMING_SOON"]
		_world.show_dialogue(lines)


func _on_puff_cloud_body_entered(body: Node2D) -> void:
	if body is Player:
		var p := body as Player
		var safe_pos := get_spawn_position("safe_ledge")
		if p.trigger_dizzy_poof(safe_pos):
			puff_cloud_caught.emit()


func _on_sign_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_sign = body as Player


func _on_sign_body_exited(body: Node2D) -> void:
	if body == _player_at_sign:
		_player_at_sign = null


func _on_fairy_arch_transition(_target_room_path: String, _target_spawn_name: String) -> void:
	GameState.fairy_arch_unlocked = true
	SfxPlayer.play("teleport")
	fairy_arch_entered.emit()


func _build_tile_layers() -> void:
	_ensure_glade_tilesets(solid_tiles, one_way_ledges)

	if solid_tiles.get_used_cells().is_empty():
		# Left starting ledge (cols 0..10 => x=0..176).
		_place_floor_span(solid_tiles, 0, 10, 14)

		# Wide air-dash gap: cols 11..16 (x=176..272, 96px tile gap / ~86px edge-to-edge).
		# Landing + practice + Crystal Caverns threshold (cols 17..49 => x=272..800).
		_place_floor_span(solid_tiles, 17, 49, 14)

		# Left doorway lintel (col 0, rows 0..10); rows 11..13 open for ExitToRoom4.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))

		# Stone lintels directly above PracticeWall1 (col 23..24) & PracticeWall2 (col 31..32) so Lily dashes through.
		for y in range(0, 11):
			solid_tiles.set_cell(Vector2i(23, y), 0, Vector2i(14, 5))
			solid_tiles.set_cell(Vector2i(31, y), 0, Vector2i(14, 5))

		# Sealed right Crystal Caverns boundary wall (col 49, rows 0..13).
		for y in range(0, 14):
			solid_tiles.set_cell(Vector2i(49, y), 0, Vector2i(15, 5))
