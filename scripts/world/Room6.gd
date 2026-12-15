class_name Room6
extends RoomBase
## Room 6: Shrine of Stars — Optional Mastery Trial (REQ-14, REQ-15, INV-1, INV-3, INV-4).
## Soft-lock-proof, Unicorn-Dash-free two-block drop-and-chime-recall puzzle:
## 1) Climb one-way steps to Upper Bridge, push StarBlockB off left edge to floor (y=224).
## 2) Stand on dropped StarBlockB (y=208) to jump onto Mid Ledge (y=160), slide StarBlockA
##    onto room_6:moon_1 to open MoonWall1.
## 3) Climb back to Upper Bridge, press Reset Chime (ר) to recall unpinned StarBlockB while
##    StarBlockA stays pinned, then shield-push StarBlockB under the low ceiling past WizardHat
##    onto room_6:moon_2 to banish WizardHat, open MoonWall2, and claim StarTrailChest (trail_stars).

signal sign_read
signal return_arch_entered

const BUTTON_1_KEY := "room_6:moon_1"
const BUTTON_2_KEY := "room_6:moon_2"
const RETURN_ROOM_PATH := "res://scenes/world/Room3.tscn"
const RETURN_SPAWN_NAME := "from_room_6"

var _world: Node = null
var _player_at_return: Player = null
var _player_at_sign: Player = null

@onready var solid_tiles: TileMapLayer = $SolidTiles
@onready var one_way_ledges: TileMapLayer = $OneWayLedges
@onready var low_ceiling_tiles: TileMapLayer = $LowCeilingTiles
@onready var wizard_hat: WizardHat = $WizardHat
@onready var return_arch: Area2D = $ReturnArch
@onready var return_prompt_root: Control = $ReturnArch/PromptRoot
@onready var return_prompt_panel: PanelContainer = $ReturnArch/PromptRoot/PromptPanel
@onready var return_prompt_label: Label = $ReturnArch/PromptRoot/PromptPanel/PromptLabel
@onready var shrine_sign: Area2D = $ShrineSign
@onready var sign_prompt_root: Control = $ShrineSign/PromptRoot
@onready var sign_prompt_panel: PanelContainer = $ShrineSign/PromptRoot/PromptPanel
@onready var sign_prompt_label: Label = $ShrineSign/PromptRoot/PromptPanel/PromptLabel
@onready var banner_root: Control = $BannerRoot
@onready var banner_panel: PanelContainer = $BannerRoot/BannerPanel
@onready var banner_label: Label = $BannerRoot/BannerPanel/BannerLabel


func _ready() -> void:
	_build_tile_layers()
	Loc.configure_world_prompt(banner_root, banner_panel, banner_label, "ROOM6_BANNER", true)
	Loc.configure_world_prompt(return_prompt_root, return_prompt_panel, return_prompt_label, "SHRINE_RETURN_PROMPT", false)
	Loc.configure_world_prompt(sign_prompt_root, sign_prompt_panel, sign_prompt_label, "SHRINE_SIGN_PROMPT", false)
	if return_arch != null:
		return_arch.body_entered.connect(_on_return_body_entered)
		return_arch.body_exited.connect(_on_return_body_exited)
	if shrine_sign != null:
		shrine_sign.body_entered.connect(_on_sign_body_entered)
		shrine_sign.body_exited.connect(_on_sign_body_exited)
	GameState.moon_button_locked.connect(_on_moon_button_locked)
	if GameState.is_moon_button_locked(BUTTON_2_KEY) and wizard_hat != null:
		wizard_hat.dismiss(true)


func on_room_entered(world: Node, player: Player) -> void:
	super.on_room_entered(world, player)
	_world = world


func _can_use_shrine_interactable(p: Player) -> bool:
	if p == null or not p.input_enabled or p.state != Player.State.IDLE_RUN:
		return false
	if p.has_adjacent_star_block():
		return false
	return true


func _process(_delta: float) -> void:
	var p := _get_active_player()
	var active_play := (p == null or p.input_enabled)
	if banner_root != null:
		banner_root.visible = active_play
	if return_prompt_root != null:
		return_prompt_root.visible = _can_use_shrine_interactable(_player_at_return)
	if sign_prompt_root != null:
		sign_prompt_root.visible = _can_use_shrine_interactable(_player_at_sign)


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if not event.is_action_pressed("interact") or event.is_echo():
		return
	if _can_use_shrine_interactable(_player_at_return):
		get_viewport().set_input_as_handled()
		return_to_glade()
		return
	if _can_use_shrine_interactable(_player_at_sign):
		get_viewport().set_input_as_handled()
		read_shrine_sign()


func return_to_glade() -> bool:
	if _world != null and _world.has_method("request_transition"):
		if _world.request_transition(RETURN_ROOM_PATH, RETURN_SPAWN_NAME):
			SfxPlayer.play("teleport")
			return_arch_entered.emit()
			return true
	return false


func read_shrine_sign() -> void:
	sign_read.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["SHRINE_SIGN_TEXT"]
		_world.show_dialogue(lines)


func _on_moon_button_locked(button_key: String) -> void:
	if button_key == BUTTON_2_KEY and wizard_hat != null and not wizard_hat.is_dismissed:
		wizard_hat.dismiss(false)


func _on_return_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_return = body as Player
		if return_prompt_root != null:
			return_prompt_root.visible = _can_use_shrine_interactable(_player_at_return)


func _on_return_body_exited(body: Node2D) -> void:
	if body == _player_at_return:
		_player_at_return = null
		if return_prompt_root != null:
			return_prompt_root.visible = false


func _on_sign_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_at_sign = body as Player
		if sign_prompt_root != null:
			sign_prompt_root.visible = _can_use_shrine_interactable(_player_at_sign)


func _on_sign_body_exited(body: Node2D) -> void:
	if body == _player_at_sign:
		_player_at_sign = null
		if sign_prompt_root != null:
			sign_prompt_root.visible = false


func _build_tile_layers() -> void:
	_ensure_glade_tilesets(solid_tiles, one_way_ledges, low_ceiling_tiles)

	if solid_tiles.get_used_cells().is_empty():
		# Main floor across room width (cols 0..39, row 14 => y=224).
		_place_floor_span(solid_tiles, 0, 39, 14)

		# Sealed outer left & right sanctuary walls (cols 0 and 39, rows 0..13).
		for y in range(0, 14):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

		# Upper Bridge (cols 11..38 => x=176..624, row 6 => y=96, leaving 48px headroom above Mid Ledge y=160).
		_place_solid_platform(solid_tiles, 11, 38, 6)

		# Stone lintels above MoonWall1 (col 19..20, rows 0..2 => y=0..48) and MoonWall2 (col 34, rows 0..2).
		for y in range(0, 3):
			solid_tiles.set_cell(Vector2i(19, y), 0, Vector2i(14, 5))
			solid_tiles.set_cell(Vector2i(20, y), 0, Vector2i(14, 5))
			solid_tiles.set_cell(Vector2i(34, y), 0, Vector2i(14, 5))

	if low_ceiling_tiles != null and low_ceiling_tiles.get_used_cells().is_empty():
		# Plain dirt low ceiling over the zap corridor (cols 21..26 => x=336..432, rows 0..4 at y=-8 => bottom y=72,
		# 24px headroom above Upper Bridge y=96), stopping before MoonButton2 (x=464) so Lily can climb over StarBlockB.
		for x in range(21, 27):
			for y in range(0, 5):
				var atlas := Vector2i(14, 5)
				if y == 4:
					if x == 21:
						atlas = Vector2i(13, 6)
					elif x == 26:
						atlas = Vector2i(15, 6)
					else:
						atlas = Vector2i(14, 6)
				elif x == 26:
					atlas = Vector2i(15, 5)
				low_ceiling_tiles.set_cell(Vector2i(x, y), 0, atlas)

	if one_way_ledges.get_used_cells().is_empty():
		# One-way stepping ledges on the left (cols 6..8 => x=96..144) leaving cols 9..10 (x=144..176)
		# completely clear as a drop shaft for StarBlockB off the Upper Bridge (x=176).
		_place_one_way_ledge(one_way_ledges, 6, 8, 12)
		_place_one_way_ledge(one_way_ledges, 6, 8, 10)
		_place_one_way_ledge(one_way_ledges, 6, 8, 8)
		# Mid Ledge (cols 19..31 => x=304..512, row 10 => y=160, 64px above floor) as a one-way platform
		# matching all other elevated platforms in the game (StarBlock also collides with layer 7).
		_place_one_way_ledge(one_way_ledges, 19, 31, 10)
