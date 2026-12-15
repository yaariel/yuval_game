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
	if banner_root != null:
		banner_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if banner_panel != null:
			banner_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if banner_label != null:
			banner_label.text = Loc.tr_safe("ROOM6_BANNER")
	if return_prompt_root != null:
		return_prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if return_prompt_panel != null:
			return_prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if return_prompt_label != null:
			return_prompt_label.text = Loc.tr_safe("SHRINE_RETURN_PROMPT")
		return_prompt_root.visible = false
	if sign_prompt_root != null:
		sign_prompt_root.layout_direction = Control.LAYOUT_DIRECTION_LTR
		if sign_prompt_panel != null:
			sign_prompt_panel.layout_direction = Control.LAYOUT_DIRECTION_LOCALE
		if sign_prompt_label != null:
			sign_prompt_label.text = Loc.tr_safe("SHRINE_SIGN_PROMPT")
		sign_prompt_root.visible = false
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
	if p.has_method("_find_adjacent_star_block") and p._find_adjacent_star_block()[0] != null:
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
	if _world != null and _world.has_method("_on_transition_requested"):
		if _world._transitioning or _world._transition_cooldown > 0.0:
			return false
		SfxPlayer.play("teleport")
		return_arch_entered.emit()
		_world._on_transition_requested(RETURN_ROOM_PATH, RETURN_SPAWN_NAME, null)
		return true
	return false


func read_shrine_sign() -> void:
	sign_read.emit()
	if _world != null and _world.has_method("show_dialogue"):
		var lines: Array[String] = ["SHRINE_SIGN_TEXT"]
		_world.show_dialogue(lines)


func _on_moon_button_locked(button_key: String) -> void:
	if button_key == BUTTON_2_KEY and wizard_hat != null and not wizard_hat.is_dismissed:
		for zap in get_tree().get_nodes_in_group("magic_zap"):
			if is_instance_valid(zap):
				if zap is MagicZap:
					(zap as MagicZap)._dissipate("dismissed")
				else:
					zap.queue_free()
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
	if solid_tiles.tile_set == null:
		solid_tiles.tile_set = _create_glade_tileset(1, false)
	if one_way_ledges.tile_set == null:
		one_way_ledges.tile_set = _create_glade_tileset(64, true)
	if low_ceiling_tiles != null and low_ceiling_tiles.tile_set == null:
		low_ceiling_tiles.tile_set = _create_glade_tileset(1, false)

	if solid_tiles.get_used_cells().is_empty():
		# Main floor across room width (cols 0..39, row 14 => y=224).
		for x in range(0, 40):
			var top_atlas := Vector2i(14, 4)
			var fill_atlas := Vector2i(14, 5)
			if x == 0:
				top_atlas = Vector2i(13, 4)
				fill_atlas = Vector2i(13, 5)
			elif x == 39:
				top_atlas = Vector2i(15, 4)
				fill_atlas = Vector2i(15, 5)
			solid_tiles.set_cell(Vector2i(x, 14), 0, top_atlas)
			solid_tiles.set_cell(Vector2i(x, 15), 0, fill_atlas)
			solid_tiles.set_cell(Vector2i(x, 16), 0, Vector2i(14, 6))

		# Sealed outer left & right sanctuary walls (cols 0 and 39, rows 0..13).
		for y in range(0, 14):
			solid_tiles.set_cell(Vector2i(0, y), 0, Vector2i(13, 5))
			solid_tiles.set_cell(Vector2i(39, y), 0, Vector2i(15, 5))

		# Upper Bridge (cols 11..38 => x=176..624, row 6 => y=96, leaving 48px headroom above Mid Ledge y=160).
		for x in range(11, 39):
			var bridge_atlas := Vector2i(14, 4)
			if x == 11:
				bridge_atlas = Vector2i(13, 4)
			elif x == 38:
				bridge_atlas = Vector2i(15, 4)
			solid_tiles.set_cell(Vector2i(x, 6), 0, bridge_atlas)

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
